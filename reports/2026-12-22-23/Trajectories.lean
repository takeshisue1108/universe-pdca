-- Trajectories / Lean 4.9.0. No Mathlib.
namespace Trajectories
def UniqueAt {S T : Type} (g : S → T) (x : S) : Prop :=
  ∀ y, g y = g x → y = x
def Sep {S T R : Type} (g : S → T) (o : T → R) (x : S) : Prop :=
  ∀ y, o (g y) = o (g x) → g y = g x
def Onto {S T : Type} (g : S → T) : Prop :=
  ∀ t, ∃ y, g y = t

theorem localRule {S T R : Type} (g : S → T) (o : T → R) (x : S) :
    UniqueAt (fun z => o (g z)) x ↔ UniqueAt g x ∧ Sep g o x := by
  constructor
  · intro h
    exact ⟨fun y e => h y (congrArg o e), fun y e => congrArg g (h y e)⟩
  · intro h y e
    exact h.1 y (h.2 y e)

theorem noSep {S R E : Type} (g : S → R × E) (onto : Onto g)
    (alt : ∀ e : E, ∃ d, d ≠ e) (x : S) : ¬ Sep g Prod.fst x := by
  obtain ⟨d, hd⟩ := alt (g x).2
  obtain ⟨y, hy⟩ := onto ((g x).1, d)
  intro sep
  have u : (g y).1 = (g x).1 := by rw [hy]
  have v := sep y u
  exact hd (congrArg Prod.snd (hy.symm.trans v))

theorem noPast {S R E : Type} (g : S → R × E) (onto : Onto g)
    (alt : ∀ e : E, ∃ d, d ≠ e) (x : S) :
    ¬ UniqueAt (fun y => (g y).1) x := by
  intro h
  exact noSep g onto alt x (((localRule g Prod.fst x).mp h).2)

def Answers {W O Q : Type} (r : W → O) (q : W → Q) : Prop :=
  ∀ u v, r u = r v → q u = q v
theorem obstruction {W O Q : Type} (r : W → O) (q : W → Q) (u v : W)
    (e : r u = r v) (n : q u ≠ q v) : ¬ Answers r q := by
  intro h
  exact n (h u v e)

abbrev State := Int × Int
def A (s : State) : State := (s.1+s.2, s.2)
def B (s : State) : State := (s.1+s.2, -s.2)
def Ai (s : State) : State := (s.1-s.2,s.2)
def Rev (f g : State → State) : Prop :=
  ∀ s, g (f s) = s ∧ f (g s) = s
theorem reversible : Rev A Ai ∧ Rev B B := by
  constructor <;> intro s <;> rcases s with ⟨x,v⟩ <;>
    simp [A,Ai,B] <;> omega
def Orbit (f : State → State) (p : Int → State) : Prop :=
  ∀ t, p (t+1) = f (p t)
theorem sameOrbit : Orbit A (fun _ => (0,0)) ∧ Orbit B (fun _ => (0,0)) := by
  constructor <;> intro _t <;> simp [A,B]
def effect (f : State → State) : Int := (f (f (0,1))).1
theorem different : effect A = 2 ∧ effect B = 0 := by decide
def turn (v : Int) : Int := if v = 1 ∨ v = -1 then v else -v
def C (s : State) : State := (s.1+s.2,turn s.2)
def Ci (s : State) : State := (s.1-turn s.2,turn s.2)
theorem twice (v : Int) : turn (turn v) = v := by
  unfold turn
  split <;> first | rfl | (split <;> omega)
theorem revC : Rev C Ci := by
  rintro ⟨x,v⟩
  simp [Rev,C,Ci,twice] <;> omega
theorem movingOrbit : Orbit A (fun t => (t,1)) ∧ Orbit C (fun t => (t,1)) := by
  constructor <;> intro t <;> simp [A,C,turn]
theorem movingDifference :
    (A (A (0,2))).1 = 4 ∧ (C (C (0,2))).1 = 0 := by decide

def rule (b : Bool) := if b then A else B
def data (_ : Bool) (_ : Int) : State := (0,0)
theorem fits : ∀ b, Orbit (rule b) (data b) := by
  intro b
  cases b
  · exact sameOrbit.2
  · exact sameOrbit.1
theorem cannotInfer : ¬ Answers data (fun b => effect (rule b)) := by
  apply obstruction data (fun b => effect (rule b)) true false rfl
  decide
theorem worst (z : Int) :
    1 ≤ z - effect B ∨ 1 ≤ effect A - z := by
  rw [different.1, different.2]
  omega
theorem withLabel :
    Answers (fun b => (data b, b)) (fun b => effect (rule b)) := by
  intro u v h
  exact congrArg (fun b => effect (rule b)) (congrArg Prod.snd h)

-- If the intervention is excluded, a restricted test is vacuous.
def Test (allowed : Prop) : Prop :=
  allowed → Answers data (fun b => effect (rule b))
theorem restricted (allowed : Prop) : Test allowed ↔ ¬ allowed :=
  ⟨fun h a => cannotInfer (h a), fun h a => False.elim (h a)⟩

-- Projection alone can suffice on a correlated reachable set.
theorem diagonal (x : Bool) :
    UniqueAt (fun y : Bool => ((y,y) : Bool × Bool).1) x :=
  fun _ h => h

-- The conditional cannot be strengthened to every record.
theorem arbitraryFails :
    UniqueAt (fun b : Bool => b) true ∧
    ¬ UniqueAt (fun _ : Bool => ()) true := by
  refine ⟨fun _ h => h, ?_⟩
  intro h
  exact Bool.false_ne_true (h false rfl)

#print axioms restricted
#print axioms diagonal
#print axioms arbitraryFails
#print axioms fits
#print axioms cannotInfer
#print axioms worst
#print axioms withLabel
#print axioms localRule
#print axioms noSep
#print axioms noPast
#print axioms obstruction
#print axioms reversible
#print axioms sameOrbit
#print axioms different
#print axioms twice
#print axioms revC
#print axioms movingOrbit
#print axioms movingDifference
end Trajectories
