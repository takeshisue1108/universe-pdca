-- Lean 4.9.0, core only. Cycle 7.
namespace Timing

def EqObs {W X : Type} (f : W → W) (o : W → X) : Nat → W → W → Prop
  | 0, _, _ => True
  | t+1, x, y => o x = o y ∧ EqObs f o t (f x) (f y)

theorem plateau {W X : Type} (f : W → W) (o : W → X) (t : Nat)
    (h : ∀ x y, EqObs f o t x y → EqObs f o (t+1) x y) (d : Nat) :
    ∀ x y, EqObs f o (t+d) x y → EqObs f o (t+d+1) x y := by
  induction d with
  | zero => exact h
  | succ d ih =>
    intro x y e
    exact ⟨e.1, ih _ _ e.2⟩

theorem forever {W X : Type} (f : W → W) (o : W → X) (t : Nat)
    (h : ∀ x y, EqObs f o t x y → EqObs f o (t+1) x y) (d : Nat) :
    ∀ x y, EqObs f o t x y → EqObs f o (t+d) x y := by
  induction d with
  | zero => exact fun _ _ e => e
  | succ d ih => exact fun x y e => plateau f o t h d x y (ih x y e)

-- Finite pigeonhole principle on initial segments, adapted from our earlier check.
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

-- If old and new partitions both have n classes, a split would give n+1 labels.
theorem noSplit {W : Type} (n : Nat) (old new : W → Nat) (rep : Nat → W)
    (onto : ∀ i, i < n → old (rep i) = i)
    (bound : ∀ w, new w < n)
    (refines : ∀ u v, new u = new v → old u = old v)
    (x y : W) (same : old x = old y) : new x = new y := by
  have represented : ∀ z, ∃ i, i < n ∧ new (rep i) = new z := by
    intro z
    apply Classical.byContradiction
    intro hn
    let h := fun i => if i < n then new (rep i) else new z
    have bad : n+1 ≤ n := by
      apply packing (n+1) n h
      · intro i _
        dsimp [h]
        split <;> apply bound
      · intro i j hi hj eq
        dsimp [h] at eq
        split at eq <;> split at eq
        · rename_i a b
          exact (onto i a).symm.trans ((refines _ _ eq).trans (onto j b))
        · exact False.elim (hn ⟨i, by assumption, eq⟩)
        · exact False.elim (hn ⟨j, by assumption, eq.symm⟩)
        · omega
    omega
  obtain ⟨i,hi,ei⟩ := represented x
  obtain ⟨j,hj,ej⟩ := represented y
  have ij := (onto i hi).symm.trans ((refines _ _ ei).trans
    (same.trans ((refines _ _ ej).symm.trans (onto j hj))))
  subst j
  exact ei.symm.trans ej

-- For a fixed local record, the padded transcript (message plus answers)
-- is represented by an integer less than 2^(k+q).
theorem transcript (n k q : Nat) (send read : Nat → Nat)
    (cap : ∀ i, i < n → send i < 2^(k+q))
    (ok : ∀ i, i < n → read (send i) = i) : n ≤ 2^(k+q) := by
  apply packing n _ send cap
  intro i j hi hj e
  exact (ok i hi).symm.trans ((congrArg read e).trans (ok j hj))

theorem six (k : Nat) (h : 76 ≤ 2^(k+1)) : 6 ≤ k := by
  apply Classical.byContradiction
  intro h1
  have b : 2^(k+1) ≤ 2^6 := Nat.pow_le_pow_right (by decide) (by omega)
  omega

-- d paired histories plus s singleton histories occupy a local row.
-- If x pairs were merged, exactly d+x cells require a reading.
theorem mandatory (d s x m : Nat) (capacity : d+s ≤ m+x) :
    2*d + 2*(d+s-m) ≤ 2*(d+x) := by omega

def CanAsk {W : Type} (obs : Nat → W → Bool) (u v : W) (ready last : Nat) :=
  ∃ t, ready ≤ t ∧ t ≤ last ∧ obs t u ≠ obs t v
theorem earlier {W : Type} (obs : Nat → W → Bool) (u v : W) (s t last : Nat)
    (le : s ≤ t) (ok : CanAsk obs u v t last) : CanAsk obs u v s last := by
  obtain ⟨i,l,r,e⟩ := ok
  exact ⟨i,Nat.le_trans le l,r,e⟩

-- Humanities reconstruction. Facts on the record are not causal interventions.
structure Trial where
  value : Bool
  cue : Bool
  signal : Bool
def Tracks (f : Trial → Bool) := ∀ t, f t = t.value
def Blind (f : Trial → Bool) := ∀ x y : Trial,
    x.cue = y.cue → x.signal = y.signal → f x = f y
def Necessary (f : Trial → Bool) := ∀ x : Trial, f x = true → x.value = true
theorem weakOnly : Necessary (fun _ => false) ∧ ¬ Tracks (fun _ => false) := by
  constructor
  · intro t h
    contradiction
  · intro h
    have e := h ⟨true,false,false⟩
    contradiction
theorem matched (f : Trial → Bool) (x y : Trial) (c : x.cue = y.cue)
    (p : x.signal = y.signal) (change : f x ≠ f y) : ¬ Blind f := by
  intro h
  exact change (h x y c p)
theorem confounded : Blind Trial.signal ∧
    (∀ t : Trial, t.signal = t.value → Trial.signal t = t.value) :=
  ⟨fun _ _ _ h => h, fun _ h => h⟩

-- An announcement after action cannot enter this response function.
def reaction (early v p : Bool) := if early then !p else v
theorem release (early v : Bool) :
    (∃ p, reaction early v p = p) ↔ early = false := by
  cases early
  · exact ⟨fun _ => rfl, fun _ => ⟨v,rfl⟩⟩
  · constructor
    · rintro ⟨p,h⟩
      cases p <;> contradiction
    · intro h
      contradiction

theorem noBeliefInference : ¬ (∀ (f : Trial → Bool) (belief : Prop), Tracks f → belief) := by
  intro h
  exact h Trial.value False (fun _ => rfl)

#print axioms plateau
#print axioms forever
#print axioms packing
#print axioms noSplit
#print axioms transcript
#print axioms six
#print axioms mandatory
#print axioms earlier
#print axioms weakOnly
#print axioms matched
#print axioms confounded
#print axioms release
#print axioms noBeliefInference
end Timing
