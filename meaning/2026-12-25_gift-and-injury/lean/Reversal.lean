/- Written by readings-bench from readings.json. Do not edit. -/
set_option synthInstance.maxHeartbeats 0
set_option synthInstance.maxSize 4096
set_option maxRecDepth 100000
set_option maxHeartbeats 0
namespace Readings

/-- One act of opposition to the system. Each field is true or false of that act. -/
structure Case where
  /-- the opposition fights with the means of an earlier stage of the system (revolution, liberation, critique, an appeal to the real or to a goal) -/
  prior : Bool
  /-- the opposition follows the system's own logic -/
  own_logic : Bool
  /-- the opposition pushes the system's own logic to its limit -/
  to_limit : Bool
  /-- the opposition is of a higher logical type than the system -/
  higher : Bool
  /-- the opposition is a reversal: a gift or challenge given back to the system, which calls for a return -/
  reversal : Bool
  /-- the system has an answer to the opposition (it can compute it, negotiate it, give an equivalent for it) -/
  answerable : Bool
  /-- the system absorbs the opposition -/
  absorbed : Bool
  /-- the opposition undoes the system -/
  undoes : Bool

/-- Fixed, not varied. What the system absorbs does not undo it. Pushing the system's own logic to the limit is a way of following that logic. -/
def core (x : Case) : Prop := ((((x.absorbed = true) → (¬ (x.undoes = true)))) ∧ (((x.to_limit = true) → (x.own_logic = true))))
/-- it absorbs every opposition of an earlier kind -/
def A1 (x : Case) : Prop := ((x.prior = true) → (x.absorbed = true))
/-- it absorbs whatever follows its own logic -/
def A2 (x : Case) : Prop := ((x.own_logic = true) → (x.absorbed = true))
/-- it absorbs everything, without exception -/
def A3 (x : Case) : Prop := x.absorbed = true
/-- what the system can answer, it absorbs -/
def C1 (x : Case) : Prop := ((x.answerable = true) → (x.absorbed = true))
/-- it cannot answer a reversal -/
def S1 (x : Case) : Prop := ((x.reversal = true) → (¬ (x.answerable = true)))
/-- it can answer everything except a reversal -/
def S2 (x : Case) : Prop := ((x.answerable = true) ↔ (¬ (x.reversal = true)))
/-- it can answer everything, by force if need be -/
def S3 (x : Case) : Prop := x.answerable = true
/-- the symbolic obligation: what the system cannot answer undoes it -/
def U1 (x : Case) : Prop := ((¬ (x.answerable = true)) → (x.undoes = true))
/-- an opposition that undoes the system is of a higher logical type, and reversal alone is of a higher type -/
def H1 (x : Case) : Prop := ((((x.undoes = true) → (x.higher = true))) ∧ (((x.higher = true) ↔ (x.reversal = true))))
/-- it is a reversal: the system's principle turned back against it -/
def L1 (x : Case) : Prop := ((x.to_limit = true) → (x.reversal = true))
/-- an opposition of an earlier kind is not a reversal -/
def K1 (x : Case) : Prop := ((x.prior = true) → (¬ (x.reversal = true)))
/-- it cannot: the institutions leave no occasion for the challenge -/
def X1 (x : Case) : Prop := ¬ (x.reversal = true)

/-- an opposition of an earlier kind does not undo the system -/
theorem T1_follows_1 : ∀ x : Case, core x → A1 x → (x.prior = true) → (¬ (x.undoes = true)) := by
  intro ⟨v_prior, v_own_logic, v_to_limit, _, _, _, v_absorbed, v_undoes⟩
  simp only [core, A1]
  revert v_prior v_own_logic v_to_limit v_absorbed v_undoes
  decide

/-- and the condition of this part can occur -/
theorem T1_not_empty_1_1 : ∃ x : Case, core x ∧ A1 x ∧ (x.prior = true) :=
  ⟨⟨true, false, false, false, false, false, true, false⟩, by simp [core, A1]⟩

/-- an opposition of an earlier kind does not undo the system -/
theorem T1_follows_2 : ∀ x : Case, core x → A3 x → (x.prior = true) → (¬ (x.undoes = true)) := by
  intro ⟨v_prior, v_own_logic, v_to_limit, _, _, _, v_absorbed, v_undoes⟩
  simp only [core, A3]
  revert v_prior v_own_logic v_to_limit v_absorbed v_undoes
  decide

/-- and the condition of this part can occur -/
theorem T1_not_empty_2_1 : ∃ x : Case, core x ∧ A3 x ∧ (x.prior = true) :=
  ⟨⟨true, false, false, false, false, false, true, false⟩, by simp [core, A3]⟩

/-- an opposition of an earlier kind does not undo the system -/
theorem T1_follows_3 : ∀ x : Case, H1 x → K1 x → (x.prior = true) → (¬ (x.undoes = true)) := by
  intro ⟨v_prior, _, _, v_higher, v_reversal, _, _, v_undoes⟩
  simp only [H1, K1]
  revert v_prior v_higher v_reversal v_undoes
  decide

/-- and the condition of this part can occur -/
theorem T1_not_empty_3_1 : ∃ x : Case, core x ∧ H1 x ∧ K1 x ∧ (x.prior = true) :=
  ⟨⟨true, false, false, false, false, false, false, false⟩, by simp [core, H1, K1]⟩

/-- an opposition of an earlier kind does not undo the system -/
theorem T1_follows_4 : ∀ x : Case, H1 x → X1 x → (x.prior = true) → (¬ (x.undoes = true)) := by
  intro ⟨v_prior, _, _, v_higher, v_reversal, _, _, v_undoes⟩
  simp only [H1, X1]
  revert v_prior v_higher v_reversal v_undoes
  decide

/-- and the condition of this part can occur -/
theorem T1_not_empty_4_1 : ∃ x : Case, core x ∧ H1 x ∧ X1 x ∧ (x.prior = true) :=
  ⟨⟨true, false, false, false, false, false, false, false⟩, by simp [core, H1, X1]⟩

/-- an opposition of an earlier kind does not undo the system -/
theorem T1_follows_5 : ∀ x : Case, core x → C1 x → S3 x → (x.prior = true) → (¬ (x.undoes = true)) := by
  intro ⟨v_prior, v_own_logic, v_to_limit, _, _, v_answerable, v_absorbed, v_undoes⟩
  simp only [core, C1, S3]
  revert v_prior v_own_logic v_to_limit v_answerable v_absorbed v_undoes
  decide

/-- and the condition of this part can occur -/
theorem T1_not_empty_5_1 : ∃ x : Case, core x ∧ C1 x ∧ S3 x ∧ (x.prior = true) :=
  ⟨⟨true, false, false, false, false, true, true, false⟩, by simp [core, C1, S3]⟩

/-- an opposition of an earlier kind does not undo the system -/
theorem T1_follows_6 : ∀ x : Case, core x → C1 x → S2 x → K1 x → (x.prior = true) → (¬ (x.undoes = true)) := by
  intro ⟨v_prior, v_own_logic, v_to_limit, _, v_reversal, v_answerable, v_absorbed, v_undoes⟩
  simp only [core, C1, S2, K1]
  revert v_prior v_own_logic v_to_limit v_reversal v_answerable v_absorbed v_undoes
  decide

/-- and the condition of this part can occur -/
theorem T1_not_empty_6_1 : ∃ x : Case, core x ∧ C1 x ∧ S2 x ∧ K1 x ∧ (x.prior = true) :=
  ⟨⟨true, false, false, false, false, true, true, false⟩, by simp [core, C1, S2, K1]⟩

/-- an opposition of an earlier kind does not undo the system -/
theorem T1_follows_7 : ∀ x : Case, core x → C1 x → S2 x → X1 x → (x.prior = true) → (¬ (x.undoes = true)) := by
  intro ⟨v_prior, v_own_logic, v_to_limit, _, v_reversal, v_answerable, v_absorbed, v_undoes⟩
  simp only [core, C1, S2, X1]
  revert v_prior v_own_logic v_to_limit v_reversal v_answerable v_absorbed v_undoes
  decide

/-- and the condition of this part can occur -/
theorem T1_not_empty_7_1 : ∃ x : Case, core x ∧ C1 x ∧ S2 x ∧ X1 x ∧ (x.prior = true) :=
  ⟨⟨true, false, false, false, false, true, true, false⟩, by simp [core, C1, S2, X1]⟩

/-- everything here is true and the claim is false -/
theorem T1_fails_1 : ∃ x : Case, core x ∧ A2 x ∧ C1 x ∧ S1 x ∧ S2 x ∧ U1 x ∧ H1 x ∧ L1 x ∧ (x.prior = true) ∧ (¬ (¬ (x.undoes = true))) :=
  ⟨⟨true, false, false, true, true, false, false, true⟩, by simp [core, A2, C1, S1, S2, U1, H1, L1]⟩

/-- everything here is true and the claim is false -/
theorem T1_fails_2 : ∃ x : Case, core x ∧ A2 x ∧ S1 x ∧ S2 x ∧ S3 x ∧ U1 x ∧ L1 x ∧ K1 x ∧ X1 x ∧ (x.prior = true) ∧ (¬ (¬ (x.undoes = true))) :=
  ⟨⟨true, false, false, false, false, true, false, true⟩, by simp [core, A2, S1, S2, S3, U1, L1, K1, X1]⟩

/-- everything here is true and the claim is false -/
theorem T1_fails_3 : ∃ x : Case, A1 x ∧ A2 x ∧ A3 x ∧ C1 x ∧ S1 x ∧ S2 x ∧ S3 x ∧ U1 x ∧ L1 x ∧ K1 x ∧ X1 x ∧ (x.prior = true) ∧ (¬ (¬ (x.undoes = true))) :=
  ⟨⟨true, false, false, false, false, true, true, true⟩, by simp [A1, A2, A3, C1, S1, S2, S3, U1, L1, K1, X1]⟩

/-- everything here is true and the claim is false -/
theorem T1_fails_4 : ∃ x : Case, core x ∧ A2 x ∧ S3 x ∧ U1 x ∧ H1 x ∧ L1 x ∧ (x.prior = true) ∧ (¬ (¬ (x.undoes = true))) :=
  ⟨⟨true, false, false, true, true, true, false, true⟩, by simp [core, A2, S3, U1, H1, L1]⟩

/-- everything here is true and the claim is false -/
theorem T1_fails_5 : ∃ x : Case, A1 x ∧ A2 x ∧ A3 x ∧ C1 x ∧ S1 x ∧ S2 x ∧ U1 x ∧ H1 x ∧ L1 x ∧ (x.prior = true) ∧ (¬ (¬ (x.undoes = true))) :=
  ⟨⟨true, false, false, true, true, false, true, true⟩, by simp [A1, A2, A3, C1, S1, S2, U1, H1, L1]⟩

/-- everything here is true and the claim is false -/
theorem T1_fails_6 : ∃ x : Case, core x ∧ A2 x ∧ C1 x ∧ S1 x ∧ U1 x ∧ L1 x ∧ K1 x ∧ X1 x ∧ (x.prior = true) ∧ (¬ (¬ (x.undoes = true))) :=
  ⟨⟨true, false, false, false, false, false, false, true⟩, by simp [core, A2, C1, S1, U1, L1, K1, X1]⟩

/-- everything here is true and the claim is false -/
theorem T1_fails_7 : ∃ x : Case, A1 x ∧ A2 x ∧ A3 x ∧ C1 x ∧ S3 x ∧ U1 x ∧ H1 x ∧ L1 x ∧ (x.prior = true) ∧ (¬ (¬ (x.undoes = true))) :=
  ⟨⟨true, false, false, true, true, true, true, true⟩, by simp [A1, A2, A3, C1, S3, U1, H1, L1]⟩

/-- a reversal undoes the system -/
theorem T2_follows_1 : ∀ x : Case, S1 x → U1 x → (x.reversal = true) → (x.undoes = true) := by
  intro ⟨_, _, _, _, v_reversal, v_answerable, _, v_undoes⟩
  simp only [S1, U1]
  revert v_reversal v_answerable v_undoes
  decide

/-- and the condition of this part can occur -/
theorem T2_not_empty_1_1 : ∃ x : Case, core x ∧ S1 x ∧ U1 x ∧ (x.reversal = true) :=
  ⟨⟨false, false, false, false, true, false, false, true⟩, by simp [core, S1, U1]⟩

/-- a reversal undoes the system -/
theorem T2_follows_2 : ∀ x : Case, S2 x → U1 x → (x.reversal = true) → (x.undoes = true) := by
  intro ⟨_, _, _, _, v_reversal, v_answerable, _, v_undoes⟩
  simp only [S2, U1]
  revert v_reversal v_answerable v_undoes
  decide

/-- and the condition of this part can occur -/
theorem T2_not_empty_2_1 : ∃ x : Case, core x ∧ S2 x ∧ U1 x ∧ (x.reversal = true) :=
  ⟨⟨false, false, false, false, true, false, false, true⟩, by simp [core, S2, U1]⟩

/-- the condition of the claim, or of one part of it, can no longer occur -/
theorem T2_empty_1 : ∀ x : Case, X1 x → (x.reversal = true) → (False) := by
  intro ⟨_, _, _, _, v_reversal, _, _, _⟩
  simp only [X1]
  revert v_reversal
  decide

/-- everything here is true and the claim is false -/
theorem T2_fails_1 : ∃ x : Case, core x ∧ A1 x ∧ A2 x ∧ A3 x ∧ C1 x ∧ S1 x ∧ S2 x ∧ H1 x ∧ L1 x ∧ K1 x ∧ (x.reversal = true) ∧ (¬ (x.undoes = true)) :=
  ⟨⟨false, false, false, true, true, false, true, false⟩, by simp [core, A1, A2, A3, C1, S1, S2, H1, L1, K1]⟩

/-- everything here is true and the claim is false -/
theorem T2_fails_2 : ∃ x : Case, core x ∧ A1 x ∧ A2 x ∧ A3 x ∧ C1 x ∧ S3 x ∧ U1 x ∧ H1 x ∧ L1 x ∧ K1 x ∧ (x.reversal = true) ∧ (¬ (x.undoes = true)) :=
  ⟨⟨false, false, false, true, true, true, true, false⟩, by simp [core, A1, A2, A3, C1, S3, U1, H1, L1, K1]⟩

/-- nothing but a reversal undoes the system -/
theorem T3_follows_1 : ∀ x : Case, H1 x → (¬ (x.reversal = true)) → (¬ (x.undoes = true)) := by
  intro ⟨_, _, _, v_higher, v_reversal, _, _, v_undoes⟩
  simp only [H1]
  revert v_higher v_reversal v_undoes
  decide

/-- and the condition of this part can occur -/
theorem T3_not_empty_1_1 : ∃ x : Case, core x ∧ H1 x ∧ (¬ (x.reversal = true)) :=
  ⟨⟨false, false, false, false, false, false, false, false⟩, by simp [core, H1]⟩

/-- nothing but a reversal undoes the system -/
theorem T3_follows_2 : ∀ x : Case, core x → A3 x → (¬ (x.reversal = true)) → (¬ (x.undoes = true)) := by
  intro ⟨_, v_own_logic, v_to_limit, _, v_reversal, _, v_absorbed, v_undoes⟩
  simp only [core, A3]
  revert v_own_logic v_to_limit v_reversal v_absorbed v_undoes
  decide

/-- and the condition of this part can occur -/
theorem T3_not_empty_2_1 : ∃ x : Case, core x ∧ A3 x ∧ (¬ (x.reversal = true)) :=
  ⟨⟨false, false, false, false, false, false, true, false⟩, by simp [core, A3]⟩

/-- nothing but a reversal undoes the system -/
theorem T3_follows_3 : ∀ x : Case, core x → C1 x → S2 x → (¬ (x.reversal = true)) → (¬ (x.undoes = true)) := by
  intro ⟨_, v_own_logic, v_to_limit, _, v_reversal, v_answerable, v_absorbed, v_undoes⟩
  simp only [core, C1, S2]
  revert v_own_logic v_to_limit v_reversal v_answerable v_absorbed v_undoes
  decide

/-- and the condition of this part can occur -/
theorem T3_not_empty_3_1 : ∃ x : Case, core x ∧ C1 x ∧ S2 x ∧ (¬ (x.reversal = true)) :=
  ⟨⟨false, false, false, false, false, true, true, false⟩, by simp [core, C1, S2]⟩

/-- nothing but a reversal undoes the system -/
theorem T3_follows_4 : ∀ x : Case, core x → C1 x → S3 x → (¬ (x.reversal = true)) → (¬ (x.undoes = true)) := by
  intro ⟨_, v_own_logic, v_to_limit, _, v_reversal, v_answerable, v_absorbed, v_undoes⟩
  simp only [core, C1, S3]
  revert v_own_logic v_to_limit v_reversal v_answerable v_absorbed v_undoes
  decide

/-- and the condition of this part can occur -/
theorem T3_not_empty_4_1 : ∃ x : Case, core x ∧ C1 x ∧ S3 x ∧ (¬ (x.reversal = true)) :=
  ⟨⟨false, false, false, false, false, true, true, false⟩, by simp [core, C1, S3]⟩

/-- everything here is true and the claim is false -/
theorem T3_fails_1 : ∃ x : Case, core x ∧ A1 x ∧ A2 x ∧ C1 x ∧ S1 x ∧ U1 x ∧ L1 x ∧ K1 x ∧ X1 x ∧ (¬ (x.reversal = true)) ∧ (¬ (¬ (x.undoes = true))) :=
  ⟨⟨false, false, false, false, false, false, false, true⟩, by simp [core, A1, A2, C1, S1, U1, L1, K1, X1]⟩

/-- everything here is true and the claim is false -/
theorem T3_fails_2 : ∃ x : Case, core x ∧ A1 x ∧ A2 x ∧ S1 x ∧ S2 x ∧ S3 x ∧ U1 x ∧ L1 x ∧ K1 x ∧ X1 x ∧ (¬ (x.reversal = true)) ∧ (¬ (¬ (x.undoes = true))) :=
  ⟨⟨false, false, false, false, false, true, false, true⟩, by simp [core, A1, A2, S1, S2, S3, U1, L1, K1, X1]⟩

/-- everything here is true and the claim is false -/
theorem T3_fails_3 : ∃ x : Case, A1 x ∧ A2 x ∧ A3 x ∧ C1 x ∧ S1 x ∧ S2 x ∧ S3 x ∧ U1 x ∧ L1 x ∧ K1 x ∧ X1 x ∧ (¬ (x.reversal = true)) ∧ (¬ (¬ (x.undoes = true))) :=
  ⟨⟨false, false, false, false, false, true, true, true⟩, by simp [A1, A2, A3, C1, S1, S2, S3, U1, L1, K1, X1]⟩

/-- pushing the system's own logic to the limit undoes it -/
theorem T4_follows_1 : ∀ x : Case, S1 x → U1 x → L1 x → (x.to_limit = true) → (x.undoes = true) := by
  intro ⟨_, _, v_to_limit, _, v_reversal, v_answerable, _, v_undoes⟩
  simp only [S1, U1, L1]
  revert v_to_limit v_reversal v_answerable v_undoes
  decide

/-- and the condition of this part can occur -/
theorem T4_not_empty_1_1 : ∃ x : Case, core x ∧ S1 x ∧ U1 x ∧ L1 x ∧ (x.to_limit = true) :=
  ⟨⟨false, true, true, false, true, false, false, true⟩, by simp [core, S1, U1, L1]⟩

/-- pushing the system's own logic to the limit undoes it -/
theorem T4_follows_2 : ∀ x : Case, S2 x → U1 x → L1 x → (x.to_limit = true) → (x.undoes = true) := by
  intro ⟨_, _, v_to_limit, _, v_reversal, v_answerable, _, v_undoes⟩
  simp only [S2, U1, L1]
  revert v_to_limit v_reversal v_answerable v_undoes
  decide

/-- and the condition of this part can occur -/
theorem T4_not_empty_2_1 : ∃ x : Case, core x ∧ S2 x ∧ U1 x ∧ L1 x ∧ (x.to_limit = true) :=
  ⟨⟨false, true, true, false, true, false, false, true⟩, by simp [core, S2, U1, L1]⟩

/-- the condition of the claim, or of one part of it, can no longer occur -/
theorem T4_empty_1 : ∀ x : Case, L1 x → X1 x → (x.to_limit = true) → (False) := by
  intro ⟨_, _, v_to_limit, _, v_reversal, _, _, _⟩
  simp only [L1, X1]
  revert v_to_limit v_reversal
  decide

/-- everything here is true and the claim is false -/
theorem T4_fails_1 : ∃ x : Case, core x ∧ A1 x ∧ A2 x ∧ A3 x ∧ C1 x ∧ S1 x ∧ S2 x ∧ S3 x ∧ U1 x ∧ H1 x ∧ K1 x ∧ X1 x ∧ (x.to_limit = true) ∧ (¬ (x.undoes = true)) :=
  ⟨⟨false, true, true, false, false, true, true, false⟩, by simp [core, A1, A2, A3, C1, S1, S2, S3, U1, H1, K1, X1]⟩

/-- everything here is true and the claim is false -/
theorem T4_fails_2 : ∃ x : Case, core x ∧ A1 x ∧ A2 x ∧ A3 x ∧ C1 x ∧ S1 x ∧ S2 x ∧ H1 x ∧ L1 x ∧ K1 x ∧ (x.to_limit = true) ∧ (¬ (x.undoes = true)) :=
  ⟨⟨false, true, true, true, true, false, true, false⟩, by simp [core, A1, A2, A3, C1, S1, S2, H1, L1, K1]⟩

/-- everything here is true and the claim is false -/
theorem T4_fails_3 : ∃ x : Case, core x ∧ A1 x ∧ A2 x ∧ A3 x ∧ C1 x ∧ S3 x ∧ U1 x ∧ H1 x ∧ L1 x ∧ K1 x ∧ (x.to_limit = true) ∧ (¬ (x.undoes = true)) :=
  ⟨⟨false, true, true, true, true, true, true, false⟩, by simp [core, A1, A2, A3, C1, S3, U1, H1, L1, K1]⟩

/-- graffiti turn the code against itself by its own logic and win -/
theorem c_graffiti_ruled_out_1 : ∀ x : Case, X1 x → (((((x.own_logic = true) ∧ (x.reversal = true))) ∧ (¬ (x.absorbed = true)))) → (False) := by
  intro ⟨_, v_own_logic, _, _, v_reversal, _, v_absorbed, _⟩
  simp only [X1]
  revert v_own_logic v_reversal v_absorbed
  decide

/-- graffiti turn the code against itself by its own logic and win -/
theorem c_graffiti_ruled_out_2 : ∀ x : Case, A2 x → (((((x.own_logic = true) ∧ (x.reversal = true))) ∧ (¬ (x.absorbed = true)))) → (False) := by
  intro ⟨_, v_own_logic, _, _, v_reversal, _, v_absorbed, _⟩
  simp only [A2]
  revert v_own_logic v_reversal v_absorbed
  decide

/-- graffiti turn the code against itself by its own logic and win -/
theorem c_graffiti_ruled_out_3 : ∀ x : Case, A3 x → (((((x.own_logic = true) ∧ (x.reversal = true))) ∧ (¬ (x.absorbed = true)))) → (False) := by
  intro ⟨_, v_own_logic, _, _, v_reversal, _, v_absorbed, _⟩
  simp only [A3]
  revert v_own_logic v_reversal v_absorbed
  decide

/-- graffiti turn the code against itself by its own logic and win -/
theorem c_graffiti_ruled_out_4 : ∀ x : Case, C1 x → S3 x → (((((x.own_logic = true) ∧ (x.reversal = true))) ∧ (¬ (x.absorbed = true)))) → (False) := by
  intro ⟨_, v_own_logic, _, _, v_reversal, v_answerable, v_absorbed, _⟩
  simp only [C1, S3]
  revert v_own_logic v_reversal v_answerable v_absorbed
  decide

/-- the maximum wage demand is a reversal that follows the system's own logic -/
theorem c_orbit_ruled_out_1 : ∀ x : Case, X1 x → (((x.own_logic = true) ∧ (x.reversal = true))) → (False) := by
  intro ⟨_, v_own_logic, _, _, v_reversal, _, _, _⟩
  simp only [X1]
  revert v_own_logic v_reversal
  decide

/-- the maximum wage demand is a reversal that follows the system's own logic -/
theorem c_orbit_ruled_out_2 : ∀ x : Case, core x → A3 x → S2 x → U1 x → (((x.own_logic = true) ∧ (x.reversal = true))) → (False) := by
  intro ⟨_, v_own_logic, v_to_limit, _, v_reversal, v_answerable, v_absorbed, v_undoes⟩
  simp only [core, A3, S2, U1]
  revert v_own_logic v_to_limit v_reversal v_answerable v_absorbed v_undoes
  decide

/-- the maximum wage demand is a reversal that follows the system's own logic -/
theorem c_orbit_ruled_out_3 : ∀ x : Case, core x → A2 x → S2 x → U1 x → (((x.own_logic = true) ∧ (x.reversal = true))) → (False) := by
  intro ⟨_, v_own_logic, v_to_limit, _, v_reversal, v_answerable, v_absorbed, v_undoes⟩
  simp only [core, A2, S2, U1]
  revert v_own_logic v_to_limit v_reversal v_answerable v_absorbed v_undoes
  decide

/-- the maximum wage demand is a reversal that follows the system's own logic -/
theorem c_orbit_ruled_out_4 : ∀ x : Case, core x → A3 x → S1 x → U1 x → (((x.own_logic = true) ∧ (x.reversal = true))) → (False) := by
  intro ⟨_, v_own_logic, v_to_limit, _, v_reversal, v_answerable, v_absorbed, v_undoes⟩
  simp only [core, A3, S1, U1]
  revert v_own_logic v_to_limit v_reversal v_answerable v_absorbed v_undoes
  decide

/-- the maximum wage demand is a reversal that follows the system's own logic -/
theorem c_orbit_ruled_out_5 : ∀ x : Case, core x → A2 x → S1 x → U1 x → (((x.own_logic = true) ∧ (x.reversal = true))) → (False) := by
  intro ⟨_, v_own_logic, v_to_limit, _, v_reversal, v_answerable, v_absorbed, v_undoes⟩
  simp only [core, A2, S1, U1]
  revert v_own_logic v_to_limit v_reversal v_answerable v_absorbed v_undoes
  decide

/-- the maximum wage demand is a challenge that capital can follow -/
theorem c_follow_ruled_out_1 : ∀ x : Case, S2 x → (((x.reversal = true) ∧ (x.answerable = true))) → (False) := by
  intro ⟨_, _, _, _, v_reversal, v_answerable, _, _⟩
  simp only [S2]
  revert v_reversal v_answerable
  decide

/-- the maximum wage demand is a challenge that capital can follow -/
theorem c_follow_ruled_out_2 : ∀ x : Case, X1 x → (((x.reversal = true) ∧ (x.answerable = true))) → (False) := by
  intro ⟨_, _, _, _, v_reversal, v_answerable, _, _⟩
  simp only [X1]
  revert v_reversal v_answerable
  decide

/-- the maximum wage demand is a challenge that capital can follow -/
theorem c_follow_ruled_out_3 : ∀ x : Case, S1 x → (((x.reversal = true) ∧ (x.answerable = true))) → (False) := by
  intro ⟨_, _, _, _, v_reversal, v_answerable, _, _⟩
  simp only [S1]
  revert v_reversal v_answerable
  decide

/-- strike for strike's sake copies the system's tautology and is subversive -/
theorem c_tautology_ruled_out_1 : ∀ x : Case, A2 x → (((x.own_logic = true) ∧ (¬ (x.absorbed = true)))) → (False) := by
  intro ⟨_, v_own_logic, _, _, _, _, v_absorbed, _⟩
  simp only [A2]
  revert v_own_logic v_absorbed
  decide

/-- strike for strike's sake copies the system's tautology and is subversive -/
theorem c_tautology_ruled_out_2 : ∀ x : Case, A3 x → (((x.own_logic = true) ∧ (¬ (x.absorbed = true)))) → (False) := by
  intro ⟨_, v_own_logic, _, _, _, _, v_absorbed, _⟩
  simp only [A3]
  revert v_own_logic v_absorbed
  decide

/-- strike for strike's sake copies the system's tautology and is subversive -/
theorem c_tautology_ruled_out_3 : ∀ x : Case, C1 x → S3 x → (((x.own_logic = true) ∧ (¬ (x.absorbed = true)))) → (False) := by
  intro ⟨_, v_own_logic, _, _, _, v_answerable, v_absorbed, _⟩
  simp only [C1, S3]
  revert v_own_logic v_answerable v_absorbed
  decide

/-- strike for strike's sake copies the system's tautology and is subversive -/
theorem c_tautology_ruled_out_4 : ∀ x : Case, C1 x → S2 x → X1 x → (((x.own_logic = true) ∧ (¬ (x.absorbed = true)))) → (False) := by
  intro ⟨_, v_own_logic, _, _, v_reversal, v_answerable, v_absorbed, _⟩
  simp only [C1, S2, X1]
  revert v_own_logic v_reversal v_answerable v_absorbed
  decide

/-- strike for strike's sake copies the system's tautology and is subversive -/
theorem c_tautology_ruled_out_5 : ∀ x : Case, C1 x → U1 x → H1 x → X1 x → (((x.own_logic = true) ∧ (¬ (x.absorbed = true)))) → (False) := by
  intro ⟨_, v_own_logic, _, v_higher, v_reversal, v_answerable, v_absorbed, v_undoes⟩
  simp only [C1, U1, H1, X1]
  revert v_own_logic v_higher v_reversal v_answerable v_absorbed v_undoes
  decide

/-- suicide and symbolic blackmail defeat power -/
theorem c_breach_ruled_out_1 : ∀ x : Case, X1 x → (((x.reversal = true) ∧ (x.undoes = true))) → (False) := by
  intro ⟨_, _, _, _, v_reversal, _, _, v_undoes⟩
  simp only [X1]
  revert v_reversal v_undoes
  decide

/-- suicide and symbolic blackmail defeat power -/
theorem c_breach_ruled_out_2 : ∀ x : Case, core x → A3 x → (((x.reversal = true) ∧ (x.undoes = true))) → (False) := by
  intro ⟨_, v_own_logic, v_to_limit, _, v_reversal, _, v_absorbed, v_undoes⟩
  simp only [core, A3]
  revert v_own_logic v_to_limit v_reversal v_absorbed v_undoes
  decide

/-- suicide and symbolic blackmail defeat power -/
theorem c_breach_ruled_out_3 : ∀ x : Case, core x → C1 x → S3 x → (((x.reversal = true) ∧ (x.undoes = true))) → (False) := by
  intro ⟨_, v_own_logic, v_to_limit, _, v_reversal, v_answerable, v_absorbed, v_undoes⟩
  simp only [core, C1, S3]
  revert v_own_logic v_to_limit v_reversal v_answerable v_absorbed v_undoes
  decide

/-- an uncodeable difference makes the system disintegrate -/
theorem c_uncodeable_ruled_out_1 : ∀ x : Case, S3 x → (((¬ (x.answerable = true)) ∧ (x.undoes = true))) → (False) := by
  intro ⟨_, _, _, _, _, v_answerable, _, v_undoes⟩
  simp only [S3]
  revert v_answerable v_undoes
  decide

/-- an uncodeable difference makes the system disintegrate -/
theorem c_uncodeable_ruled_out_2 : ∀ x : Case, H1 x → X1 x → (((¬ (x.answerable = true)) ∧ (x.undoes = true))) → (False) := by
  intro ⟨_, _, _, v_higher, v_reversal, v_answerable, _, v_undoes⟩
  simp only [H1, X1]
  revert v_higher v_reversal v_answerable v_undoes
  decide

/-- an uncodeable difference makes the system disintegrate -/
theorem c_uncodeable_ruled_out_3 : ∀ x : Case, core x → A3 x → (((¬ (x.answerable = true)) ∧ (x.undoes = true))) → (False) := by
  intro ⟨_, v_own_logic, v_to_limit, _, _, v_answerable, v_absorbed, v_undoes⟩
  simp only [core, A3]
  revert v_own_logic v_to_limit v_answerable v_absorbed v_undoes
  decide

/-- an uncodeable difference makes the system disintegrate -/
theorem c_uncodeable_ruled_out_4 : ∀ x : Case, S2 x → X1 x → (((¬ (x.answerable = true)) ∧ (x.undoes = true))) → (False) := by
  intro ⟨_, _, _, _, v_reversal, v_answerable, _, v_undoes⟩
  simp only [S2, X1]
  revert v_reversal v_answerable v_undoes
  decide

/-- hyperdependency: a parody of the mechanism, without possible response -/
theorem c_hyperdemand_ruled_out_1 : ∀ x : Case, S3 x → (((x.own_logic = true) ∧ (¬ (x.answerable = true)))) → (False) := by
  intro ⟨_, v_own_logic, _, _, _, v_answerable, _, _⟩
  simp only [S3]
  revert v_own_logic v_answerable
  decide

/-- hyperdependency: a parody of the mechanism, without possible response -/
theorem c_hyperdemand_ruled_out_2 : ∀ x : Case, S2 x → X1 x → (((x.own_logic = true) ∧ (¬ (x.answerable = true)))) → (False) := by
  intro ⟨_, v_own_logic, _, _, v_reversal, v_answerable, _, _⟩
  simp only [S2, X1]
  revert v_own_logic v_reversal v_answerable
  decide

/-- hyperdependency: a parody of the mechanism, without possible response -/
theorem c_hyperdemand_ruled_out_3 : ∀ x : Case, core x → A2 x → U1 x → (((x.own_logic = true) ∧ (¬ (x.answerable = true)))) → (False) := by
  intro ⟨_, v_own_logic, v_to_limit, _, _, v_answerable, v_absorbed, v_undoes⟩
  simp only [core, A2, U1]
  revert v_own_logic v_to_limit v_answerable v_absorbed v_undoes
  decide

/-- hyperdependency: a parody of the mechanism, without possible response -/
theorem c_hyperdemand_ruled_out_4 : ∀ x : Case, core x → A3 x → U1 x → (((x.own_logic = true) ∧ (¬ (x.answerable = true)))) → (False) := by
  intro ⟨_, v_own_logic, v_to_limit, _, _, v_answerable, v_absorbed, v_undoes⟩
  simp only [core, A3, U1]
  revert v_own_logic v_to_limit v_answerable v_absorbed v_undoes
  decide

/-- hyperdependency: a parody of the mechanism, without possible response -/
theorem c_hyperdemand_ruled_out_5 : ∀ x : Case, U1 x → H1 x → X1 x → (((x.own_logic = true) ∧ (¬ (x.answerable = true)))) → (False) := by
  intro ⟨_, v_own_logic, _, v_higher, v_reversal, v_answerable, _, v_undoes⟩
  simp only [U1, H1, X1]
  revert v_own_logic v_higher v_reversal v_answerable v_undoes
  decide

end Readings
