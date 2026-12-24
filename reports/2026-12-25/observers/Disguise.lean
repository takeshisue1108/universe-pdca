-- Round 7. Lean 4.9.0, core only.
-- A reading error has weight a, a correct reading weight b, so the error rate is a/(a+b).
namespace Disguise

def k (a b : Nat) (x y : Bool) : Nat := if x = y then b else a
/-- The copier's own flips: rate 2e(1-e), written with weights over (a+b)^2. -/
def d (a b : Nat) (x y : Bool) : Nat := if x = y then a*a + b*b else 2*(a*b)

def prod (w : Bool → Bool → Nat) : List Bool → List Bool → Nat
  | [], [] => 1
  | x::xs, y::ys => w x y * prod w xs ys
  | _, _ => 0

/-- All binary records of length n. -/
def all : Nat → List (List Bool)
  | 0 => [[]]
  | n+1 => (all n).map (List.cons false) ++ (all n).map (List.cons true)

def sum {α : Type} (l : List α) (f : α → Nat) : Nat := match l with
  | [] => 0
  | x::xs => f x + sum xs f

theorem sum_append {α : Type} (l m : List α) (f : α → Nat) : sum (l ++ m) f = sum l f + sum m f := by
  induction l with
  | nil => simp [sum]
  | cons x xs ih => simp [sum, ih, Nat.add_assoc]
theorem sum_map {α β : Type} (l : List α) (g : α → β) (f : β → Nat) : sum (l.map g) f = sum l (fun x => f (g x)) := by
  induction l with
  | nil => rfl
  | cons x xs ih => simp [sum, ih]
theorem sum_mul {α : Type} (l : List α) (c : Nat) (f : α → Nat) : sum l (fun x => c * f x) = c * sum l f := by
  induction l with
  | nil => simp [sum]
  | cons x xs ih => simp [sum, ih, Nat.mul_add]
theorem sum_congr {α : Type} (l : List α) (f g : α → Nat) (h : ∀ x, x ∈ l → f x = g x) : sum l f = sum l g := by
  induction l with
  | nil => rfl
  | cons x xs ih =>
    simp only [sum]
    rw [h x (List.mem_cons_self x xs), ih (fun y hy => h y (List.mem_cons_of_mem x hy))]

/-- Joint weight of two honest reports r, s of a uniformly distributed true record. -/
def honest (a b n : Nat) (r s : List Bool) : Nat := sum (all n) (fun x => prod (k a b) x r * prod (k a b) x s)
/-- Joint weight when s is a disguised copy of r. -/
def copied (a b n : Nat) (r s : List Bool) : Nat := sum (all n) (fun x => prod (k a b) x r * prod (d a b) r s)

theorem one (a b : Nat) (r s : Bool) :
    (k a b false r + k a b true r) * d a b r s = (a+b) * (k a b false r * k a b false s + k a b true r * k a b true s) := by
  cases r <;> cases s <;> simp [k, d, Nat.add_comm, Nat.mul_comm, Nat.mul_two]

theorem shuffle (p q u v : Nat) : (p*u)*(q*v) = (p*q)*(u*v) := by
  rw [Nat.mul_assoc, Nat.mul_assoc, Nat.mul_left_comm u q v]

theorem honest_step (a b n : Nat) (r s : Bool) (rs ss : List Bool) :
    honest a b (n+1) (r::rs) (s::ss) = (k a b false r * k a b false s + k a b true r * k a b true s) * honest a b n rs ss := by
  simp only [honest, all, sum_append, sum_map, prod, shuffle, sum_mul, Nat.add_mul]
theorem copied_step (a b n : Nat) (r s : Bool) (rs ss : List Bool) :
    copied a b (n+1) (r::rs) (s::ss) = ((k a b false r + k a b true r) * d a b r s) * copied a b n rs ss := by
  simp only [copied, all, sum_append, sum_map, prod, shuffle, sum_mul, Nat.add_mul]

/-- W11: for every record length and every pair of reports, the two joint weights agree up to the
    normalising factor (a+b)^n, which does not depend on the reports. -/
theorem undetectable (a b : Nat) : ∀ (n : Nat) (r s : List Bool), r.length = n → s.length = n →
    copied a b n r s = (a+b)^n * honest a b n r s := by
  intro n
  induction n with
  | zero =>
    intro r s hr hs
    cases r <;> cases s <;> simp_all [copied, honest, all, sum, prod]
  | succ n ih =>
    intro r s hr hs
    cases r with
    | nil => simp at hr
    | cons r rs => cases s with
      | nil => simp at hs
      | cons s ss =>
        rw [honest_step, copied_step, ih rs ss (by simpa using hr) (by simpa using hs), one, Nat.pow_succ]
        rw [shuffle, Nat.mul_comm (a+b) ((a+b)^n)]

theorem length_all (n : Nat) : ∀ x, x ∈ all n → x.length = n := by
  induction n with
  | zero => intro x h; simp [all] at h; simp [h]
  | succ n ih =>
    intro x h
    simp only [all, List.mem_append, List.mem_map] at h
    rcases h with ⟨y, hy, rfl⟩ | ⟨y, hy, rfl⟩ <;> simp [ih y hy]

/-- Hence every test that sees only the two reports accepts copies and honest pairs equally often. -/
theorem noTest (a b n : Nat) (test : List Bool → List Bool → Nat) :
    sum (all n) (fun r => sum (all n) (fun s => copied a b n r s * test r s))
      = (a+b)^n * sum (all n) (fun r => sum (all n) (fun s => honest a b n r s * test r s)) := by
  rw [← sum_mul]
  apply sum_congr
  intro r hr
  rw [← sum_mul]
  apply sum_congr
  intro s hs
  rw [undetectable a b n r s (length_all n r hr) (length_all n s hs), Nat.mul_assoc]

/-- A law breaks the disguise. Law: the cell never changes, so only 00 and 11 occur. Error rate 1/5. -/
def law : List (List Bool) := [[false,false],[true,true]]
def honestL (r s : List Bool) := sum law (fun x => prod (k 1 4) x r * prod (k 1 4) x s)
def copiedL (r s : List Bool) := sum law (fun x => prod (k 1 4) x r * prod (d 1 4) r s)
theorem lawHelps : copiedL [false,false] [false,false] ≠ 5^2 * honestL [false,false] [false,false] := by decide

#print axioms undetectable
#print axioms noTest
#print axioms lawHelps
end Disguise
