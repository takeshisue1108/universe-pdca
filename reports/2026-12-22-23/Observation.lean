-- Observation, core Lean 4.9.0
namespace Observation
def Answers {W R Q : Type} (r : W → R) (q : W → Q) :=
  ∀ u v, r u = r v → q u = q v
def Inj {W R : Type} (r : W → R) := Answers r id
theorem coordinate {W I Y : Type} (r : W → I → Y) :
    Inj r ↔ ∀ u v, u ≠ v → ∃ i, r u i ≠ r v i := by
  constructor
  · intro h u v hn
    apply Classical.byContradiction
    intro he
    apply hn
    apply h
    funext i
    exact Classical.byContradiction (fun n => he ⟨i,n⟩)
  · intro h u v e
    apply Classical.byContradiction
    intro n
    obtain ⟨i,hi⟩ := h u v n
    exact hi (congrFun e i)
abbrev V (n : Nat) := Fin n → Bool
def zero (n : Nat) : V n := fun _ => false
def plus {n : Nat} (x y : V n) : V n := fun i => xor (x i) (y i)
theorem cancel {n : Nat} (x y : V n) : plus x y = zero n ↔ x = y := by
  constructor
  · intro h
    funext i
    have a : xor (x i) (y i) = false := congrFun h i
    cases hx : x i <;> cases hy : y i <;> simp_all
  · rintro rfl
    funext i
    exact Bool.xor_self _
-- No nontrivial relation on columns, expressed via the matrix action
def Independent {n m : Nat} (M : V n → V m) :=
  ∀ c, M c = zero m → c = zero n
theorem fullRank {n m : Nat} (M : V n → V m)
    (lin : ∀ x y, M (plus x y) = plus (M x) (M y)) :
    Inj M ↔ Independent M := by
  have z : M (zero n) = zero m := by
    have h := lin (zero n) (zero n)
    rw [(cancel _ _).mpr rfl, (cancel _ _).mpr rfl] at h
    exact h
  constructor
  · intro h c e
    exact h c (zero n) (e.trans z.symm)
  · intro h x y e
    apply (cancel x y).mp
    apply h
    rw [lin]
    exact (cancel _ _).mpr e

-- n distinct messages numbered below b require n <= b
theorem packing (n b : Nat) (f : Nat → Nat)
    (bd : ∀ i, i < n → f i < b)
    (sep : ∀ i j, i < n → j < n → f i = f j → i = j) : n ≤ b := by
  induction n generalizing b f with
  | zero => omega
  | succ n ih =>
    have last := bd n (by omega)
    let g := fun i => if f i = b-1 then f n else f i
    have aux : ∀ i, i < n → f i ≠ f n := by
      intro i hi e
      have := sep i n (by omega) (by omega) e
      omega
    have s : n ≤ b-1 := by
      apply ih (b-1) g
      · intro i hi
        have := bd i (by omega)
        have := aux i hi
        dsimp [g]
        split <;> omega
      · intro i j hi hj e
        apply sep i j (by omega) (by omega)
        have ai := aux i hi
        have aj := aux j hj
        dsimp [g] at e
        split at e <;> split at e <;> omega
    omega
theorem bits (n k : Nat) (f : Nat → Nat)
    (bd : ∀ i, i < n → f i < 2^k)
    (decode : Nat → Nat) (ok : ∀ i, i < n → decode (f i) = i) :
    n ≤ 2^k := by
  apply packing n _ f bd
  intro i j hi hj e
  exact (ok i hi).symm.trans ((congrArg decode e).trans (ok j hj))
theorem six (k : Nat) (h : 64 ≤ 2^k) : 6 ≤ k := by
  apply Classical.byContradiction
  intro hn
  have b : 2^k ≤ 2^5 := Nat.pow_le_pow_right (by decide) (by omega)
  omega

-- At velocities of magnitudes 1 and 2 a law may act differently.
structure Law where
  one : Bool
  two : Bool
  deriving DecidableEq
def disp (a : Law) := if a.one then (2 : Nat) else 0
theorem partialBridge (s t : Law) (h : s.one = t.one) : disp s = disp t := by
  simp [disp,h]
theorem strictGain : ∃ s t : Law, s.one = t.one ∧ s ≠ t := by
  exact ⟨⟨true,false⟩, ⟨true,true⟩, rfl, by decide⟩
theorem noBridge :
    ¬ Answers (fun w : Law × Law => w.2.one) (fun w => disp w.1) := by
  intro h
  have e := h (⟨true,false⟩,⟨true,false⟩) (⟨false,false⟩,⟨true,false⟩) rfl
  contradiction
theorem notWhole : ¬ Inj (fun a : Law => a.one) := by
  intro h
  obtain ⟨s,t,e,n⟩ := strictGain
  exact n (h s t e)
-- Two coincident changes can mislead any rule based only on a source.
def majority (a b c : Bool) := (a && b) || (b && c) || (a && c)
theorem oneException (x a b c : Bool)
    (h : (a=x ∧ b=x) ∨ (b=x ∧ c=x) ∨ (a=x ∧ c=x)) :
    majority a b c = x := by
  cases x <;> cases a <;> cases b <;> cases c <;> simp_all [majority]
def step {n : Nat} (F : V n → V n) (x : V n) : Nat → V n
  | 0 => x
  | t+1 => F (step F x t)
def trace {n : Nat} (F : V n → V n) (p : Fin n) (T : Nat) (x : V n) :
    V T := fun t => step F x t.val p
theorem observable {n : Nat} (F : V n → V n)
    (lin : ∀ x y, F (plus x y) = plus (F x) (F y)) (p : Fin n) (T : Nat) :
    Inj (trace F p T) ↔ Independent (trace F p T) := by
  have h : ∀ x y t, step F (plus x y) t = plus (step F x t) (step F y t) := by
    intro x y t
    induction t with
    | zero => rfl
    | succ t ih => simp only [step,ih,lin]
  apply fullRank
  intro x y
  funext t
  exact congrFun (h x y t.val) p
theorem five (k : Nat) (h : 5 ≤ 2^k) : 3 ≤ k := by
  apply Classical.byContradiction
  intro hn
  have b : 2^k ≤ 2^2 := Nat.pow_le_pow_right (by decide) (by omega)
  omega
def OneWay {W X Y : Type} (left : W → X) (right : W → Y)
    (k : Nat) (msg : Y → Nat) (read : X → Nat → W) :=
  ∀ w, msg (right w) < 2^k ∧ read (left w) (msg (right w)) = w
theorem lower {W X Y : Type} (left : W → X) (right : W → Y)
    (k : Nat) (msg : Y → Nat) (read : X → Nat → W)
    (ok : OneWay left right k msg read) (n : Nat) (w : Nat → W)
    (x : X) (same : ∀ i, i < n → left (w i) = x)
    (distinct : ∀ i j, i < n → j < n → w i = w j → i = j) :
    n ≤ 2^k := by
  apply packing n _ (fun i => msg (right (w i))) (fun i _ => (ok (w i)).1)
  intro i j hi hj e
  have a := (ok (w i)).2
  have b := (ok (w j)).2
  rw [same i hi, e] at a
  rw [same j hj] at b
  exact distinct i j hi hj (a.symm.trans b)
-- A correlated reachable set need not be a graph.
def pairRec (w : Bool × Bool) := (w.1, w.1 && w.2)
theorem correlationInsufficient :
    (∀ w, (pairRec w).2 = true → (pairRec w).1 = true) ∧
    ¬ Answers (fun w => (pairRec w).1) pairRec := by
  constructor
  · rintro ⟨a,b⟩
    simp [pairRec]
    exact fun ha _ => ha
  · intro h
    have e := h (true,true) (true,false) rfl
    contradiction
-- One query after a record: only separate pairs that disagree on q.
theorem adaptive {W R I Q : Type} (r : W → R) (q : W → Q)
    (ask : I → W → Bool) (plan : R → I) :
    Answers (fun w => (r w, ask (plan (r w)) w)) q ↔
    ∀ u v, r u = r v → q u ≠ q v →
      ask (plan (r u)) u ≠ ask (plan (r u)) v := by
  constructor
  · intro h u v e n a
    apply n
    apply h
    exact Prod.ext e (by simpa only [← e] using a)
  · intro h u v e
    have rEq := congrArg Prod.fst e
    have eq : r u = r v := rEq
    have ae : ask (plan (r u)) u = ask (plan (r v)) v := congrArg Prod.snd e
    rw [← eq] at ae
    exact Classical.byContradiction (fun n => h u v eq n ae)
#print axioms adaptive
#print axioms coordinate
#print axioms cancel
#print axioms fullRank
#print axioms packing
#print axioms bits
#print axioms six
#print axioms partialBridge
#print axioms strictGain
#print axioms noBridge
#print axioms notWhole
#print axioms oneException
#print axioms observable
#print axioms five
#print axioms lower
#print axioms correlationInsufficient
end Observation
