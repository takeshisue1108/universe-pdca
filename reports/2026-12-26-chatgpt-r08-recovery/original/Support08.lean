-- Round 8. The predicates are interpretations supplied by the analyst.
theorem seed {I : Type} (A Low : I → Prop) (r : I → Nat)
    (h : ∀ i, A i → ¬ Low i ∨ ∃ j, A j ∧ r j < r i)
    (i : I) (hi : A i) : ∃ j, A j ∧ ¬ Low j := by
  suffices ∀ n : Nat, ∀ k, r k < n → A k → ∃ j, A j ∧ ¬ Low j from
    this (r i + 1) i (Nat.lt_succ_self _) hi
  intro n
  induction n with
  | zero => intro k hk; omega
  | succ n ih =>
    intro k hk ak
    rcases h k ak with stop | ⟨j, aj, hj⟩
    · exact ⟨k, ak, stop⟩
    · exact ih j (by omega) aj

theorem noCircle {I : Type} (A Low : I → Prop) (r : I → Nat)
    (h : ∀ i, A i → ¬ Low i ∨ ∃ j, A j ∧ r j < r i)
    (allLow : ∀ i, Low i) : ∀ i, ¬ A i := by
  intro i hi
  obtain ⟨j, _, hn⟩ := seed A Low r h i hi
  exact hn (allLow j)

theorem unranked : ∃ A Low : Bool → Prop,
    (∀ i, Low i) ∧ (∀ i, A i) ∧ (∀ i, A i → ¬ Low i ∨ ∃ j, A j ∧ j ≠ i) := by
  refine ⟨fun _ => True, fun _ => True, fun _ => trivial, fun _ => trivial, ?_⟩
  intro i _
  exact Or.inr ⟨!i, trivial, by cases i <;> decide⟩

-- A genuinely external warrant changes the conclusion even with rank zero.
theorem outside : ∃ A Low E : Unit → Prop, ∃ r : Unit → Nat,
    (∀ i, Low i) ∧ (∀ i, A i) ∧
    (∀ i, A i → ¬ Low i ∨ E i ∨ ∃ j, A j ∧ r j < r i) := by
  exact ⟨fun _ => True, fun _ => True, fun _ => True, fun _ => 0,
    fun _ => trivial, fun _ => trivial, fun _ _ => Or.inr (Or.inl trivial)⟩

theorem sameState {S T : Type} (f : S → T) (a b : S)
    (h : f a ≠ f b) : a ≠ b := by
  intro e
  exact h (congrArg f e)

theorem latest (L t : Nat) (h : 23 + 2*L ≤ t) (d : t+L ≤ 47) :
    L ≤ 8 ∧ (L = 8 → t = 39) := by omega
theorem twoReplies (L t : Nat) (h : 23 + 2*L ≤ t) (d : t+3*L ≤ 47) :
    L ≤ 4 := by omega
theorem preload (l : Nat) : 35+l+8 ≤ 47 ↔ l ≤ 4 := by omega

-- Cost c in hundredths. These are 200 times the Bayes risks.
def early (c : Nat) := min c 25 + min c 75
def prior (c : Nat) := 2 * min c 50
theorem improves (c : Nat) : early c < prior c ↔ 25 < c ∧ c < 75 := by
  unfold early prior
  omega
theorem fee (c : Nat) : early c + 5 < prior c ↔ 30 < c ∧ c < 70 := by
  unfold early prior
  omega
theorem perfect (c : Nat) (h : c ≤ 100) : c ≤ early c := by
  unfold early
  omega
#print axioms seed
#print axioms noCircle
#print axioms unranked
#print axioms outside
#print axioms sameState
#print axioms latest
#print axioms twoReplies
#print axioms preload
#print axioms improves
#print axioms fee
#print axioms perfect
