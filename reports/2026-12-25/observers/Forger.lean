-- Round 7. Lean 4.9.0, core only. Why a good forger cannot be caught by any test.
-- H o, G o: weights of outcome o (everything the receiver sees) when the second witness is honest, or forged.
-- C o: weight of outcome o in the worlds where the forger's reconstruction is right. There the forged report is made
-- exactly as an honest one, so C lies below both H and G.
namespace Forger

def sum {α : Type} (l : List α) (f : α → Nat) : Nat := match l with
  | [] => 0
  | x::xs => f x + sum xs f

/-- Whatever the rule `accuse`, wrong verdicts (accused honest + missed forger) weigh at least the common part. -/
theorem floor {O : Type} (l : List O) (H G C : O → Nat) (accuse : O → Bool)
    (h : ∀ o, C o ≤ H o) (g : ∀ o, C o ≤ G o) :
    sum l C ≤ sum l (fun o => if accuse o then H o else G o) := by
  induction l with
  | nil => exact Nat.le_refl 0
  | cons o os ih =>
    have := h o
    have := g o
    simp only [sum]
    cases accuse o <;> simp <;> omega

/-- The bound is reached by the rule that accuses when the forged weight is larger, if C is the pointwise minimum. -/
theorem reached {O : Type} (l : List O) (H G : O → Nat) :
    sum l (fun o => if (decide (H o < G o)) then H o else G o) = sum l (fun o => Nat.min (H o) (G o)) := by
  induction l with
  | nil => rfl
  | cons o os ih =>
    simp only [sum, ih]
    congr 1
    by_cases q : H o < G o
    · simp [q, Nat.min_eq_left (Nat.le_of_lt q)]
    · simp [q, Nat.min_eq_right (Nat.le_of_not_lt q)]

/-- The perfect forger. J r s: weight of reports r, s from two honest witnesses, under ANY law, noise or record length.
    A forger who saw r answers s with chance J r s / (total J r). The pair (r, s) then has exactly the honest weight. -/
theorem perfect {R : Type} (l : List R) (J : R → R → Nat) (r s : R) (hs : s ∈ l) :
    (sum l (J r) * J r s) / sum l (J r) = J r s := by
  have le : ∀ m : List R, s ∈ m → J r s ≤ sum m (J r) := by
    intro m
    induction m with
    | nil => intro h; cases h
    | cons x xs ih =>
      intro h
      simp only [sum]
      cases h with
      | head => omega
      | tail _ h => have := ih h; omega
  have := le l hs
  by_cases z : sum l (J r) = 0
  · have : J r s = 0 := by omega
    simp [z, this]
  · exact Nat.mul_div_cancel_left _ (Nat.pos_of_ne_zero z)

#print axioms perfect
#print axioms floor
#print axioms reached
end Forger
