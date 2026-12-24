-- Reading map and a hidden cause. See the accompanying report for textual limits.
namespace Readings
structure Case where
  context : Bool
  cue : Bool
  hidden : Bool
def Regular (a : Case → Bool) : Prop :=
  ∀ u v, u.context = v.context → u.cue = v.cue → a u = a v
def Coarse (a : Case → Bool) : Prop :=
  ∀ u v, u.context = v.context → a u = a v
theorem strict : Regular Case.cue ∧ ¬ Coarse Case.cue := by
  constructor
  · intro u v _ e
    exact e
  · intro h
    have z := h ⟨false,true,false⟩ ⟨false,false,false⟩ rfl
    contradiction
theorem hidden : ¬ Regular Case.hidden := by
  intro h
  have z := h ⟨false,true,false⟩ ⟨false,true,true⟩ rfl rfl
  contradiction
theorem branch (a : Case → Bool) (h : Regular a) (c p : Bool) :
    ∃ y, ∀ u : Case, u.context = c → u.cue = p → a u = y := by
  exact ⟨a ⟨c,p,false⟩,fun u h1 h2 => h u ⟨c,p,false⟩ h1 h2⟩
theorem feedback : Regular (fun u => !u.cue) ∧
    ¬ ∃ p : Bool, ∀ b, (!((Case.mk false p b).cue)) = p := by
  constructor
  · intro u v _ e
    exact congrArg Bool.not e
  · rintro ⟨p,h⟩
    have z := h false
    cases p <;> contradiction
#print axioms strict
#print axioms hidden
#print axioms branch
#print axioms feedback
end Readings
