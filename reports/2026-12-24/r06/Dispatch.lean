-- Cycle 6. Standard Lean 4.9.0. No external dependencies.
namespace Dispatch

-- Analyst variable Y is the question, X is the local record and B the remote one.
def Adequate {W X B M Y : Type} (x : W → X) (b : W → B)
    (q : W → Y) (enc : B → M) : Prop :=
  ∀ u v, x u = x v → enc (b u) = enc (b v) → q u = q v

def Conflict {W X B Y : Type} (x : W → X) (b : W → B)
    (q : W → Y) (i j : B) : Prop :=
  ∃ u v, b u = i ∧ b v = j ∧ x u = x v ∧ q u ≠ q v

theorem coloring {W X B M Y : Type} (x : W → X) (b : W → B)
    (q : W → Y) (enc : B → M) :
    Adequate x b q enc ↔ ∀ i j, Conflict x b q i j → enc i ≠ enc j := by
  constructor
  · rintro h i j ⟨u,v,rfl,rfl,hx,hq⟩ he
    exact hq (h u v hx he)
  · intro h u v hx he
    apply Classical.byContradiction
    intro ne
    exact h _ _ ⟨u,v,rfl,rfl,hx,ne⟩ he

theorem clique {W X B M Y I : Type} (x : W → X) (b : W → B)
    (q : W → Y) (enc : B → M) (V : I → B)
    (ok : Adequate x b q enc)
    (pairs : ∀ i j, i ≠ j → Conflict x b q (V i) (V j)) :
    ∀ i j, enc (V i) = enc (V j) → i = j := by
  intro i j h
  exact Classical.byContradiction (fun ne => (coloring x b q enc).mp ok _ _ (pairs i j ne) h)

-- Measured values and addresses are logically different.
theorem unlabelled {W I : Type} (ask : I → W → Bool)
    (u v : W) (i j : I) (diff : ask i u ≠ ask i v) (err : ask j u ≠ ask i u) :
    ask j u = ask i v := by
  cases a : ask i u <;> cases b : ask i v <;> cases c : ask j u <;> simp_all

-- A template indexed by a future growth scenario. The present record ignores that index.
theorem futureGap {Z G R Y : Type} (r : Z → R) (y : Z → G → Y)
    (z : Z) (g h : G) (ne : y z g ≠ y z h) :
    ¬ ∃ f : R → Y, ∀ a k, f (r a) = y a k := by
  rintro ⟨f,ok⟩
  exact ne ((ok z g).symm.trans (ok z h))

-- Hume-inspired reconstructions of contextual regularity.
structure Occasion where
  circumstance : Bool
  disclosure : Bool
def Regular (act : Occasion → Bool) : Prop :=
  ∀ u v : Occasion, u.circumstance = v.circumstance →
    u.disclosure = v.disclosure → act u = act v
def Invariant (act : Occasion → Bool) : Prop :=
  ∀ u v : Occasion, u.circumstance = v.circumstance → act u = act v
def contrary (u : Occasion) := !u.disclosure
def fixed (f : Bool → Bool) : Prop := ∃ p, f p = p
def publicAt (act : Occasion → Bool) (c : Bool) := fun p => act ⟨c,p⟩
theorem contextual : Regular contrary ∧ ¬ Invariant contrary := by
  constructor
  · intro u v _ e
    simp [contrary,e]
  · intro h
    have z := h ⟨false,true⟩ ⟨false,false⟩ rfl
    contradiction

theorem strong (act : Occasion → Bool) (h : Invariant act) (c : Bool) :
    fixed (publicAt act c) := by
  exact ⟨act ⟨c,false⟩,h ⟨c,act ⟨c,false⟩⟩ ⟨c,false⟩ rfl⟩
theorem noPublic (c : Bool) : ¬ fixed (publicAt contrary c) := by
  rintro ⟨p,h⟩
  cases p <;> contradiction
theorem fixedCriterion (f : Bool → Bool) :
    fixed f ↔ ¬ (f false = true ∧ f true = false) := by
  constructor
  · rintro ⟨p,h⟩ ⟨a,b⟩
    cases p <;> simp_all
  · intro h
    cases a : f false
    · exact ⟨false,a⟩
    · cases b : f true
      · exact False.elim (h ⟨a,b⟩)
      · exact ⟨true,b⟩
theorem notNecessary :
    (∀ c, fixed (publicAt Occasion.disclosure c)) ∧ ¬ Invariant Occasion.disclosure := by
  constructor
  · intro c
    exact ⟨false,rfl⟩
  · intro h
    have z := h ⟨false,true⟩ ⟨false,false⟩ rfl
    contradiction

-- Both conditional answers are identified iff both cells are covered for unrestricted maps.
def Covers (obs : Bool → Prop) :=
  ∀ (f g : Bool → Bool), (∀ x, obs x → f x = g x) → ∀ p, f p = g p
theorem table (obs : Bool → Prop) : Covers obs ↔ ∀ x, obs x := by
  constructor
  · intro h x
    apply Classical.byContradiction
    intro no
    have k := h (fun y => y == x) (fun _ => false) (by
      intro y hy
      have ne : y ≠ x := fun e => no (e ▸ hy)
      simp [ne]) x
    simp at k
  · intro h f g e p
    exact e p (h p)

#print axioms coloring
#print axioms clique
#print axioms unlabelled
#print axioms futureGap
#print axioms contextual
#print axioms strong
#print axioms noPublic
#print axioms fixedCriterion
#print axioms notNecessary
#print axioms table
end Dispatch
