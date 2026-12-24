-- Round 7. Lean 4.9.0, core only. "Identity of errors attests community of origin."
namespace Errors

/-- A family tree of copies. Node 0 is the archetype; every other node was copied from an earlier one. -/
structure Tree where
  parent : Nat → Nat
  earlier : ∀ n, 0 < n → parent n < n
/-- d is n itself or a source of n. -/
inductive Above (T : Tree) : Nat → Nat → Prop
  | refl (n) : Above T n n
  | up (d n) : 0 < n → Above T d (T.parent n) → Above T d n

variable {P R : Type}
/-- n introduces reading v at place p: it has v and its source has not. -/
def Introduces (T : Tree) (text : Nat → P → R) (n : Nat) (p : P) (v : R) : Prop :=
  0 < n ∧ text n p = v ∧ text (T.parent n) p ≠ v
/-- "Inconceivable that several copyists ... introduce exactly the same errors." -/
def NoCoincidence (T : Tree) (text : Nat → P → R) : Prop :=
  ∀ m n p v, Introduces T text m p v → Introduces T text n p v → m = n

theorem origin (T : Tree) (text : Nat → P → R) (p : P) (v : R) (root : text 0 p ≠ v) :
    ∀ k n, n ≤ k → text n p = v → ∃ d, Above T d n ∧ Introduces T text d p v := by
  intro k
  induction k with
  | zero =>
    intro n hn h
    have : n = 0 := by omega
    subst this
    exact absurd h root
  | succ k ih =>
    intro n hn h
    by_cases h0 : n = 0
    · subst h0; exact absurd h root
    · have pos : 0 < n := by omega
      by_cases hp : text (T.parent n) p = v
      · have := T.earlier n pos
        obtain ⟨d, a, i⟩ := ih (T.parent n) (by omega) hp
        exact ⟨d, Above.up d n pos a, i⟩
      · exact ⟨n, Above.refl n, pos, h, hp⟩

/-- The axiom holds if a mistake means a departure from the ARCHETYPE and no error arises twice:
    the two copies share a source below the archetype that already had the mistake. -/
theorem attests (T : Tree) (text : Nat → P → R) (nc : NoCoincidence T text) (p : P) (b c : Nat)
    (same : text b p = text c p) (mistake : text b p ≠ text 0 p) :
    ∃ d, 0 < d ∧ Above T d b ∧ Above T d c ∧ text d p = text b p := by
  have root : text 0 p ≠ text b p := fun h => mistake h.symm
  obtain ⟨d, ad, id⟩ := origin T text p (text b p) root b b (Nat.le_refl b) rfl
  obtain ⟨e, ae, ie⟩ := origin T text p (text b p) root c c (Nat.le_refl c) same.symm
  have := nc d e p _ id ie
  subst this
  exact ⟨d, id.1, ad, ae, id.2.1⟩

/-- Every pair of copies shares the archetype, so "some common source" says nothing. -/
theorem trivialSource (T : Tree) : ∀ k n, n ≤ k → Above T 0 n := by
  intro k
  induction k with
  | zero => intro n h; have : n = 0 := by omega
            subst this; exact Above.refl 0
  | succ k ih =>
    intro n h
    by_cases h0 : n = 0
    · subst h0; exact Above.refl 0
    · have := T.earlier n (by omega)
      exact Above.up 0 n (by omega) (ih _ (by omega))

/-- The authors' own wording: copies with the same mistake derive from "a copy containing those mistakes".
    This needs no notion of truth at all, but that copy may be the archetype (d = 0), so it shows no family. -/
theorem ownWording (T : Tree) (text : Nat → P → R) (nc : NoCoincidence T text) (p : P) (b c : Nat)
    (same : text b p = text c p) : ∃ d, Above T d b ∧ Above T d c ∧ text d p = text b p := by
  by_cases h : text b p = text 0 p
  · exact ⟨0, trivialSource T b b (Nat.le_refl b), trivialSource T c c (Nat.le_refl c), h.symm⟩
  · obtain ⟨d, _, x, y, z⟩ := attests T text nc p b c same h
    exact ⟨d, x, y, z⟩

/-- Star: every copy was made directly from the archetype. -/
def star : Tree := ⟨fun _ => 0, fun _ h => h⟩
theorem starAbove (d n : Nat) (h : Above star d n) : d = n ∨ d = 0 := by
  cases h with
  | refl => exact Or.inl rfl
  | up _ _ a =>
    cases a with
    | refl => exact Or.inr rfl
    | up _ q _ => exact absurd q (by simp [star])

/-- If a mistake means a departure from the TRUTH, the axiom fails: the archetype itself may be wrong.
    Copies 1 and 2 are faithful, share a mistake, never coincide in a new error, and are independent. -/
theorem truthReadingFails : ∃ (text : Nat → Unit → Bool) (truth : Unit → Bool),
    NoCoincidence star text ∧ text 1 () = text 2 () ∧ text 1 () ≠ truth () ∧
    ¬ ∃ d, 0 < d ∧ Above star d 1 ∧ Above star d 2 := by
  refine ⟨fun _ _ => false, fun _ => true, ?_, rfl, by decide, ?_⟩
  · intro m n p v hm _
    exact absurd hm.2.1 hm.2.2
  · rintro ⟨d, h0, h1, h2⟩
    have := starAbove d 1 h1
    have := starAbove d 2 h2
    omega

/-- Circle: the surviving copies do not say which reading is the mistake. Copies 2, 3, 4 read 0, 0, 1.
    Tree A: archetype 1, lost node 1 introduced 0 and is the source of 2 and 3.
    Tree B: archetype 0, all three copied directly, copy 4 alone erred.
    Same surviving texts, no coincident errors in either, but 2 and 3 are a family only in A. -/
def treeA : Tree := ⟨fun n => if n = 2 ∨ n = 3 then 1 else 0, by
  intro n h; show (if n = 2 ∨ n = 3 then 1 else 0) < n; split <;> omega⟩
def textA (n : Nat) (_ : Unit) : Nat := if n = 1 ∨ n = 2 ∨ n = 3 then 0 else 1
def textB (n : Nat) (_ : Unit) : Nat := if n = 4 then 1 else 0
theorem circle :
    (∀ n, n = 2 ∨ n = 3 ∨ n = 4 → textA n () = textB n ()) ∧
    NoCoincidence treeA textA ∧ NoCoincidence star textB ∧
    (∃ d, 0 < d ∧ Above treeA d 2 ∧ Above treeA d 3) ∧
    ¬ (∃ d, 0 < d ∧ Above star d 2 ∧ Above star d 3) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · rintro n (h | h | h) <;> subst h <;> rfl
  · have key : ∀ m v, Introduces treeA textA m () v → m = 1 := by
      intro m v h
      obtain ⟨_, h1, h2⟩ := h
      subst h1
      simp only [textA, treeA] at h2
      by_cases a : m = 1
      · exact a
      · by_cases b : m = 2 ∨ m = 3
        · exact absurd (by simp [b]) h2
        · have : ¬ (m = 1 ∨ m = 2 ∨ m = 3) := by omega
          exact absurd (by simp [a, b, this]) h2
    intro m n p v hm hn
    exact (key m v hm).trans (key n v hn).symm
  · have key : ∀ m v, Introduces star textB m () v → m = 4 := by
      intro m v h
      obtain ⟨_, h1, h2⟩ := h
      subst h1
      by_cases a : m = 4
      · exact a
      · exact absurd (by simp [textB, star, a]) h2
    intro m n p v hm hn
    exact (key m v hm).trans (key n v hn).symm
  · exact ⟨1, by decide, Above.up 1 2 (by decide) (Above.refl 1), Above.up 1 3 (by decide) (Above.refl 1)⟩
  · rintro ⟨d, h0, h1, h2⟩
    have := starAbove d 2 h1
    have := starAbove d 3 h2
    omega

/-- A corrected copy: 2 copies 1 but restores the archetype's reading. No mistake is left to compare. -/
theorem retouched : ∃ (T : Tree) (text : Nat → Unit → Bool),
    Above T 1 2 ∧ text 1 () ≠ text 0 () ∧ text 2 () = text 0 () :=
  ⟨⟨fun n => n-1, fun n h => by show n-1 < n; omega⟩, fun n _ => n == 1,
   Above.up 1 2 (by decide) (Above.refl 1), by decide, by decide⟩

#print axioms attests
#print axioms ownWording
#print axioms trivialSource
#print axioms truthReadingFails
#print axioms circle
#print axioms retouched
end Errors
