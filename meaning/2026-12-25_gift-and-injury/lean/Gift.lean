/- Written by readings-bench from readings.json. Do not edit. -/
set_option synthInstance.maxHeartbeats 0
set_option synthInstance.maxSize 4096
set_option maxRecDepth 100000
set_option maxHeartbeats 0
namespace Readings

/-- one benefit that a giver has conferred on a receiver, looked at after the receiver has done whatever he does about it -/
structure Case where
  /-- the receiver thinks himself the giver's equal -/
  equal : Bool
  /-- the receiver acknowledges the giver as his superior -/
  ack : Bool
  /-- the receiver has a prospect of giving back in deed as much as he got -/
  hope : Bool
  /-- the receiver accepts the benefit gladly and shows gratitude or honour for it -/
  thanks : Bool
  /-- the receiver gives back in deed as much as he got, or more -/
  back : Bool
  /-- the receiver gives back in deed more than he got -/
  more : Bool
  /-- the giver has a right to exact a return -/
  exact : Bool
  /-- the receiver secretly hates the giver -/
  hate : Bool
  /-- the receiver loves the giver on account of the benefit -/
  love : Bool
  /-- (Hobbes) the receiver is brought into a new thraldom, a new depression, by the obligation -/
  thrall : Bool
  /-- (Hobbes) a retribution, a requital, has been made for the benefit -/
  requited : Bool
  /-- (Aristotle) the receiver is, by this benefit, in the position of the inferior -/
  lower : Bool
  /-- (Aristotle) the receiver is still a debtor for this benefit -/
  owes_A : Bool
  /-- (Aristotle) the receiver has done what is asked of a good man -/
  decent : Bool
  /-- (Aquinas) the favour has been repaid -/
  repaid : Bool
  /-- (Aquinas) the receiver still owes a debt of gratitude for this favour -/
  owes_Q : Bool
  /-- (Baudrillard) the gift has been answered by a counter-gift -/
  answered : Bool
  /-- (Baudrillard) the giver holds power over the receiver through this gift -/
  power : Bool
  /-- (Nietzsche) the giver may make the receiver suffer as a creditor may his debtor -/
  creditor : Bool

/-- who gives back more gives back as much -/
def M1 (x : Case) : Prop := ((x.more = true) → (x.back = true))
/-- who gives back had a prospect of doing so -/
def M2 (x : Case) : Prop := ((x.back = true) → (x.hope = true))
/-- nobody both acknowledges the giver as superior and thinks himself his equal -/
def M3 (x : Case) : Prop := ¬ (((x.ack = true) ∧ (x.equal = true)))
/-- secret hatred is not love -/
def M4 (x : Case) : Prop := ¬ (((x.hate = true) ∧ (x.love = true)))
/-- every benefit does -/
def HT1 (x : Case) : Prop := x.thrall = true
/-- every benefit does, except from an acknowledged superior -/
def HT2 (x : Case) : Prop := ((x.thrall = true) ↔ (¬ (x.ack = true)))
/-- only one that cannot be requited, and not from an acknowledged superior -/
def HT3 (x : Case) : Prop := ((x.thrall = true) ↔ (((¬ (x.ack = true)) ∧ (¬ (x.hope = true)))))
/-- it is hateful -/
def HL1 (x : Case) : Prop := ((((x.thrall = true) ∧ (x.equal = true))) → (x.hate = true))
/-- leads to love -/
def HA1 (x : Case) : Prop := ((x.ack = true) → (x.love = true))
/-- leads to love when it is gladly accepted -/
def HA2 (x : Case) : Prop := ((((x.ack = true) ∧ (x.thanks = true))) → (x.love = true))
/-- leads to love, whoever the giver is -/
def HH1 (x : Case) : Prop := ((x.hope = true) → (x.love = true))
/-- glad acceptance is -/
def HR1 (x : Case) : Prop := ((x.thanks = true) → (x.requited = true))
/-- glad acceptance is, towards an acknowledged superior -/
def HR2 (x : Case) : Prop := ((((x.thanks = true) ∧ (x.ack = true))) → (x.requited = true))
/-- the receiver, unless he gives back more -/
def AL1 (x : Case) : Prop := ((x.lower = true) ↔ (¬ (x.more = true)))
/-- the receiver, unless he gives back as much -/
def AL2 (x : Case) : Prop := ((x.lower = true) ↔ (¬ (x.back = true)))
/-- the receiver, always -/
def AL3 (x : Case) : Prop := x.lower = true
/-- until he has given back as much -/
def AD1 (x : Case) : Prop := ((¬ (x.back = true)) → (x.owes_A = true))
/-- until he has given back as much or paid honour -/
def AD2 (x : Case) : Prop := ((x.owes_A = true) ↔ (((¬ (x.back = true)) ∧ (¬ (x.thanks = true)))))
/-- to pay honour as he is able -/
def AG1 (x : Case) : Prop := ((((¬ (x.hope = true)) ∧ (x.thanks = true))) → (x.decent = true))
/-- gladly receiving it does -/
def QR1 (x : Case) : Prop := ((x.thanks = true) → (x.repaid = true))
/-- the will to repay does, for one who cannot do it in deed -/
def QR2 (x : Case) : Prop := ((((¬ (x.hope = true)) ∧ (x.thanks = true))) → (x.repaid = true))
/-- only giving back more does, when that is possible -/
def QR3 (x : Case) : Prop := ((((x.hope = true) ∧ (x.repaid = true))) → (x.more = true))
/-- it is never used up -/
def QD1 (x : Case) : Prop := x.owes_Q = true
/-- repaying does not end it -/
def QD3 (x : Case) : Prop := ((x.repaid = true) → (x.owes_Q = true))
/-- repaying ends it -/
def QD2 (x : Case) : Prop := ((x.repaid = true) → (¬ (x.owes_Q = true)))
/-- giving that is not answered, and nothing else -/
def BP1 (x : Case) : Prop := ((x.power = true) ↔ (¬ (x.answered = true)))
/-- power lasts only as long as the gift is not answered -/
def BP2 (x : Case) : Prop := ((x.power = true) → (¬ (x.answered = true)))
/-- an unanswered gift gives power -/
def BP3 (x : Case) : Prop := ((¬ (x.answered = true)) → (x.power = true))
/-- giving back as much or more -/
def BA1 (x : Case) : Prop := ((x.answered = true) ↔ (x.back = true))
/-- only giving back more -/
def BA2 (x : Case) : Prop := ((x.answered = true) ↔ (x.more = true))
/-- nothing less than giving back as much -/
def BA3 (x : Case) : Prop := ((x.answered = true) → (x.back = true))
/-- gratitude is no right of the giver -/
def RE1 (x : Case) : Prop := ¬ (x.exact = true)
/-- a return by force is improper -/
def SE1 (x : Case) : Prop := ¬ (x.exact = true)
/-- among equals, a return by force is improper -/
def SE2 (x : Case) : Prop := ((x.equal = true) → (¬ (x.exact = true)))
/-- only under a claim that can be exacted and has not been paid -/
def NC1 (x : Case) : Prop := ((x.creditor = true) → (((x.exact = true) ∧ (¬ (x.back = true)))))
/-- to be the inferior is to be under power -/
def XP1 (x : Case) : Prop := ((x.lower = true) → (x.power = true))
/-- to be under power is to be the inferior -/
def XP2 (x : Case) : Prop := ((x.power = true) → (x.lower = true))
/-- they are the same -/
def XP3 (x : Case) : Prop := ((x.lower = true) ↔ (x.power = true))
/-- what repays also answers -/
def XR1 (x : Case) : Prop := ((x.repaid = true) → (x.answered = true))
/-- what answers also repays -/
def XR2 (x : Case) : Prop := ((x.answered = true) → (x.repaid = true))
/-- what is taken for retribution also answers -/
def XH1 (x : Case) : Prop := ((x.requited = true) → (x.answered = true))
/-- new thraldom makes an inferior -/
def XT1 (x : Case) : Prop := ((x.thrall = true) → (x.lower = true))
/-- an inferior who does not acknowledge it is in new thraldom -/
def XT2 (x : Case) : Prop := ((((x.lower = true) ∧ (¬ (x.ack = true)))) → (x.thrall = true))
/-- whoever still owes in Aristotle's sense owes in Aquinas's -/
def XO1 (x : Case) : Prop := ((x.owes_A = true) → (x.owes_Q = true))
/-- whoever owes in Aquinas's sense owes in Aristotle's -/
def XO2 (x : Case) : Prop := ((x.owes_Q = true) → (x.owes_A = true))

/-- an equal who cannot requite hates the giver -/
theorem C_H1_follows_1 : ∀ x : Case, M3 x → HT3 x → HL1 x → (((x.equal = true) ∧ (¬ (x.hope = true)))) → (x.hate = true) := by
  intro ⟨v_equal, v_ack, v_hope, _, _, _, _, v_hate, _, v_thrall, _, _, _, _, _, _, _, _, _⟩
  simp only [M3, HT3, HL1]
  revert v_equal v_ack v_hope v_hate v_thrall
  decide

/-- and the condition of this part can occur -/
theorem C_H1_not_empty_1_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ (((x.equal = true) ∧ (¬ (x.hope = true)))) :=
  ⟨⟨true, false, false, false, false, false, false, true, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, HT3, HL1]⟩

/-- an equal who cannot requite hates the giver -/
theorem C_H1_follows_2 : ∀ x : Case, M1 x → M2 x → M3 x → HL1 x → AL1 x → XT2 x → (((x.equal = true) ∧ (¬ (x.hope = true)))) → (x.hate = true) := by
  intro ⟨v_equal, v_ack, v_hope, _, v_back, v_more, _, v_hate, _, v_thrall, _, v_lower, _, _, _, _, _, _, _⟩
  simp only [M1, M2, M3, HL1, AL1, XT2]
  revert v_equal v_ack v_hope v_back v_more v_hate v_thrall v_lower
  decide

/-- and the condition of this part can occur -/
theorem C_H1_not_empty_2_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HL1 x ∧ AL1 x ∧ XT2 x ∧ (((x.equal = true) ∧ (¬ (x.hope = true)))) :=
  ⟨⟨true, false, false, false, false, false, false, true, false, true, false, true, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, HL1, AL1, XT2]⟩

/-- an equal who cannot requite hates the giver -/
theorem C_H1_follows_3 : ∀ x : Case, M2 x → M3 x → HL1 x → BP1 x → BA1 x → XP2 x → XT2 x → (((x.equal = true) ∧ (¬ (x.hope = true)))) → (x.hate = true) := by
  intro ⟨v_equal, v_ack, v_hope, _, v_back, _, _, v_hate, _, v_thrall, _, v_lower, _, _, _, _, v_answered, v_power, _⟩
  simp only [M2, M3, HL1, BP1, BA1, XP2, XT2]
  revert v_equal v_ack v_hope v_back v_hate v_thrall v_lower v_answered v_power
  decide

/-- and the condition of this part can occur -/
theorem C_H1_not_empty_3_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HL1 x ∧ BP1 x ∧ BA1 x ∧ XP2 x ∧ XT2 x ∧ (((x.equal = true) ∧ (¬ (x.hope = true)))) :=
  ⟨⟨true, false, false, false, false, false, false, true, false, true, false, true, false, false, false, false, false, true, false⟩, by simp [M1, M2, M3, M4, HL1, BP1, BA1, XP2, XT2]⟩

/-- an equal who cannot requite hates the giver -/
theorem C_H1_follows_4 : ∀ x : Case, M2 x → M3 x → HL1 x → BP1 x → BA1 x → XP3 x → XT2 x → (((x.equal = true) ∧ (¬ (x.hope = true)))) → (x.hate = true) := by
  intro ⟨v_equal, v_ack, v_hope, _, v_back, _, _, v_hate, _, v_thrall, _, v_lower, _, _, _, _, v_answered, v_power, _⟩
  simp only [M2, M3, HL1, BP1, BA1, XP3, XT2]
  revert v_equal v_ack v_hope v_back v_hate v_thrall v_lower v_answered v_power
  decide

/-- and the condition of this part can occur -/
theorem C_H1_not_empty_4_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HL1 x ∧ BP1 x ∧ BA1 x ∧ XP3 x ∧ XT2 x ∧ (((x.equal = true) ∧ (¬ (x.hope = true)))) :=
  ⟨⟨true, false, false, false, false, false, false, true, false, true, false, true, false, false, false, false, false, true, false⟩, by simp [M1, M2, M3, M4, HL1, BP1, BA1, XP3, XT2]⟩

/-- everything here is true and the claim is false -/
theorem C_H1_fails_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((x.equal = true) ∧ (¬ (x.hope = true)))) ∧ (¬ (x.hate = true)) :=
  ⟨⟨true, false, false, false, false, false, false, false, false, true, false, true, true, false, false, true, false, true, false⟩, by simp [M1, M2, M3, M4, HT3, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_H1_fails_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XO1 x ∧ XO2 x ∧ (((x.equal = true) ∧ (¬ (x.hope = true)))) ∧ (¬ (x.hate = true)) :=
  ⟨⟨true, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, false, true, false⟩, by simp [M1, M2, M3, M4, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_H1_fails_3 : ∃ x : Case, M1 x ∧ M2 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((x.equal = true) ∧ (¬ (x.hope = true)))) ∧ (¬ (x.hate = true)) :=
  ⟨⟨true, true, false, false, false, false, false, false, true, false, false, true, true, false, false, true, false, true, false⟩, by simp [M1, M2, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_H1_fails_4 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((x.equal = true) ∧ (¬ (x.hope = true)))) ∧ (¬ (x.hate = true)) :=
  ⟨⟨true, false, false, false, false, false, false, false, false, false, false, false, true, false, false, true, false, true, false⟩, by simp [M1, M2, M3, M4, HL1, HA1, HH1, HR2, AD1, AG1, QR2, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_H1_fails_5 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((x.equal = true) ∧ (¬ (x.hope = true)))) ∧ (¬ (x.hate = true)) :=
  ⟨⟨true, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, true, false, false⟩, by simp [M1, M2, M3, M4, HL1, HA1, HH1, HR2, AD1, AG1, QR2, QD3, BP1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_H1_fails_6 : ∃ x : Case, M1 x ∧ M3 x ∧ M4 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((x.equal = true) ∧ (¬ (x.hope = true)))) ∧ (¬ (x.hate = true)) :=
  ⟨⟨true, false, false, false, true, true, false, false, false, false, false, false, true, false, true, true, true, false, false⟩, by simp [M1, M3, M4, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_H1_fails_7 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((x.equal = true) ∧ (¬ (x.hope = true)))) ∧ (¬ (x.hate = true)) :=
  ⟨⟨true, false, false, false, false, true, false, false, false, false, false, false, true, false, false, true, false, true, false⟩, by simp [M2, M3, M4, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_H1_fails_8 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((x.equal = true) ∧ (¬ (x.hope = true)))) ∧ (¬ (x.hate = true)) :=
  ⟨⟨true, false, false, false, false, false, false, false, false, false, false, false, true, false, false, true, false, false, false⟩, by simp [M1, M2, M3, M4, HL1, HA1, HH1, HR2, AD1, AG1, QR2, QD3, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_H1_fails_9 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((x.equal = true) ∧ (¬ (x.hope = true)))) ∧ (¬ (x.hate = true)) :=
  ⟨⟨true, false, false, false, false, true, false, false, false, false, false, false, true, false, true, true, true, false, false⟩, by simp [M2, M3, M4, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BP1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_H1_fails_10 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((x.equal = true) ∧ (¬ (x.hope = true)))) ∧ (¬ (x.hate = true)) :=
  ⟨⟨true, false, false, false, false, true, false, false, false, false, false, false, true, false, false, true, false, false, false⟩, by simp [M2, M3, M4, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- a receiver who cannot give back stands below -/
theorem C_A1_follows_1 : ∀ x : Case, M1 x → M2 x → AL1 x → (¬ (x.hope = true)) → (x.lower = true) := by
  intro ⟨_, _, v_hope, _, v_back, v_more, _, _, _, _, _, v_lower, _, _, _, _, _, _, _⟩
  simp only [M1, M2, AL1]
  revert v_hope v_back v_more v_lower
  decide

/-- and the condition of this part can occur -/
theorem C_A1_not_empty_1_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ AL1 x ∧ (¬ (x.hope = true)) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, AL1]⟩

/-- a receiver who cannot give back stands below -/
theorem C_A1_follows_2 : ∀ x : Case, M2 x → BP1 x → BA1 x → XP2 x → (¬ (x.hope = true)) → (x.lower = true) := by
  intro ⟨_, _, v_hope, _, v_back, _, _, _, _, _, _, v_lower, _, _, _, _, v_answered, v_power, _⟩
  simp only [M2, BP1, BA1, XP2]
  revert v_hope v_back v_lower v_answered v_power
  decide

/-- and the condition of this part can occur -/
theorem C_A1_not_empty_2_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ BP1 x ∧ BA1 x ∧ XP2 x ∧ (¬ (x.hope = true)) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, false⟩, by simp [M1, M2, M3, M4, BP1, BA1, XP2]⟩

/-- a receiver who cannot give back stands below -/
theorem C_A1_follows_3 : ∀ x : Case, M2 x → BP1 x → BA1 x → XP3 x → (¬ (x.hope = true)) → (x.lower = true) := by
  intro ⟨_, _, v_hope, _, v_back, _, _, _, _, _, _, v_lower, _, _, _, _, v_answered, v_power, _⟩
  simp only [M2, BP1, BA1, XP3]
  revert v_hope v_back v_lower v_answered v_power
  decide

/-- and the condition of this part can occur -/
theorem C_A1_not_empty_3_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ BP1 x ∧ BA1 x ∧ XP3 x ∧ (¬ (x.hope = true)) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, false⟩, by simp [M1, M2, M3, M4, BP1, BA1, XP3]⟩

/-- everything here is true and the claim is false -/
theorem C_A1_fails_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (¬ (x.hope = true)) ∧ (¬ (x.lower = true)) :=
  ⟨⟨false, true, false, false, false, false, false, false, true, false, false, false, true, false, false, true, false, true, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AD1, AG1, QR2, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_A1_fails_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (¬ (x.hope = true)) ∧ (¬ (x.lower = true)) :=
  ⟨⟨false, true, false, false, false, false, false, false, true, false, false, false, true, false, true, true, true, false, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AD1, AG1, QR2, QD3, BP1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_A1_fails_3 : ∃ x : Case, M1 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (¬ (x.hope = true)) ∧ (¬ (x.lower = true)) :=
  ⟨⟨false, true, false, false, true, true, false, false, true, false, false, false, true, false, true, true, true, false, false⟩, by simp [M1, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_A1_fails_4 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (¬ (x.hope = true)) ∧ (¬ (x.lower = true)) :=
  ⟨⟨false, true, false, false, false, true, false, false, true, false, false, false, true, false, false, true, false, true, false⟩, by simp [M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_A1_fails_5 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (¬ (x.hope = true)) ∧ (¬ (x.lower = true)) :=
  ⟨⟨false, true, false, false, false, false, false, false, true, false, false, false, true, false, false, true, false, false, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AD1, AG1, QR2, QD3, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_A1_fails_6 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (¬ (x.hope = true)) ∧ (¬ (x.lower = true)) :=
  ⟨⟨false, true, false, false, false, true, false, false, true, false, false, false, true, false, true, true, true, false, false⟩, by simp [M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BP1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_A1_fails_7 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (¬ (x.hope = true)) ∧ (¬ (x.lower = true)) :=
  ⟨⟨false, true, false, false, false, true, false, false, true, false, false, false, true, false, false, true, false, false, false⟩, by simp [M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- who honours but cannot give back is a good man and still a debtor -/
theorem C_A2_follows_1 : ∀ x : Case, M2 x → AD1 x → AG1 x → (((¬ (x.hope = true)) ∧ (x.thanks = true))) → (((x.decent = true) ∧ (x.owes_A = true))) := by
  intro ⟨_, _, v_hope, v_thanks, v_back, _, _, _, _, _, _, _, v_owes_A, v_decent, _, _, _, _, _⟩
  simp only [M2, AD1, AG1]
  revert v_hope v_thanks v_back v_owes_A v_decent
  decide

/-- and the condition of this part can occur -/
theorem C_A2_not_empty_1_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ AD1 x ∧ AG1 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, false, false, false, true, true, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, AD1, AG1]⟩

/-- who honours but cannot give back is a good man and still a debtor -/
theorem C_A2_follows_2 : ∀ x : Case, AG1 x → QR2 x → QD3 x → XO2 x → (((¬ (x.hope = true)) ∧ (x.thanks = true))) → (((x.decent = true) ∧ (x.owes_A = true))) := by
  intro ⟨_, _, v_hope, v_thanks, _, _, _, _, _, _, _, _, v_owes_A, v_decent, v_repaid, v_owes_Q, _, _, _⟩
  simp only [AG1, QR2, QD3, XO2]
  revert v_hope v_thanks v_owes_A v_decent v_repaid v_owes_Q
  decide

/-- and the condition of this part can occur -/
theorem C_A2_not_empty_2_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, false, false, false, true, true, true, true, false, false, false⟩, by simp [M1, M2, M3, M4, AG1, QR2, QD3, XO2]⟩

/-- who honours but cannot give back is a good man and still a debtor -/
theorem C_A2_follows_3 : ∀ x : Case, AD1 x → AG1 x → QD3 x → BA1 x → XR2 x → XO2 x → (((¬ (x.hope = true)) ∧ (x.thanks = true))) → (((x.decent = true) ∧ (x.owes_A = true))) := by
  intro ⟨_, _, v_hope, v_thanks, v_back, _, _, _, _, _, _, _, v_owes_A, v_decent, v_repaid, v_owes_Q, v_answered, _, _⟩
  simp only [AD1, AG1, QD3, BA1, XR2, XO2]
  revert v_hope v_thanks v_back v_owes_A v_decent v_repaid v_owes_Q v_answered
  decide

/-- and the condition of this part can occur -/
theorem C_A2_not_empty_3_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ AD1 x ∧ AG1 x ∧ QD3 x ∧ BA1 x ∧ XR2 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, false, false, false, true, true, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, AD1, AG1, QD3, BA1, XR2, XO2]⟩

/-- the condition of the claim, or of one part of it, can no longer occur -/
theorem C_A2_empty_1 : ∀ x : Case, M2 x → QR2 x → BA1 x → XR1 x → (((¬ (x.hope = true)) ∧ (x.thanks = true))) → (False) := by
  intro ⟨_, _, v_hope, v_thanks, v_back, _, _, _, _, _, _, _, _, _, v_repaid, _, v_answered, _, _⟩
  simp only [M2, QR2, BA1, XR1]
  revert v_hope v_thanks v_back v_repaid v_answered
  decide

/-- the condition of the claim, or of one part of it, can no longer occur -/
theorem C_A2_empty_2 : ∀ x : Case, M1 x → M2 x → AL1 x → QR2 x → BP1 x → XP1 x → XR1 x → (((¬ (x.hope = true)) ∧ (x.thanks = true))) → (False) := by
  intro ⟨_, _, v_hope, v_thanks, v_back, v_more, _, _, _, _, _, v_lower, _, _, v_repaid, _, v_answered, v_power, _⟩
  simp only [M1, M2, AL1, QR2, BP1, XP1, XR1]
  revert v_hope v_thanks v_back v_more v_lower v_repaid v_answered v_power
  decide

/-- the condition of the claim, or of one part of it, can no longer occur -/
theorem C_A2_empty_3 : ∀ x : Case, M1 x → M2 x → AL1 x → QR2 x → BP1 x → XP3 x → XR1 x → (((¬ (x.hope = true)) ∧ (x.thanks = true))) → (False) := by
  intro ⟨_, _, v_hope, v_thanks, v_back, v_more, _, _, _, _, _, v_lower, _, _, v_repaid, _, v_answered, v_power, _⟩
  simp only [M1, M2, AL1, QR2, BP1, XP3, XR1]
  revert v_hope v_thanks v_back v_more v_lower v_repaid v_answered v_power
  decide

/-- everything here is true and the claim is false -/
theorem C_A2_fails_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.decent = true) ∧ (x.owes_A = true)))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, true, true, false, true, true, false, true, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, QR2, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_A2_fails_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.decent = true) ∧ (x.owes_A = true)))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, true, false, true, true, true, false, true, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AG1, QR2, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR2, XH1, XT1, XT2, XO1]⟩

/-- everything here is true and the claim is false -/
theorem C_A2_fails_3 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP2 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.decent = true) ∧ (x.owes_A = true)))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, true, true, false, true, true, true, false, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, QR2, QD3, BP1, RE1, SE2, NC1, XP2, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_A2_fails_4 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ QR2 x ∧ QD3 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.decent = true) ∧ (x.owes_A = true)))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, true, true, false, true, true, true, true, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, QR2, QD3, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_A2_fails_5 : ∃ x : Case, M1 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.decent = true) ∧ (x.owes_A = true)))) :=
  ⟨⟨false, true, false, true, true, true, false, false, true, false, true, false, false, true, true, true, true, false, false⟩, by simp [M1, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1]⟩

/-- everything here is true and the claim is false -/
theorem C_A2_fails_6 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AG1 x ∧ QR2 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.decent = true) ∧ (x.owes_A = true)))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, true, false, true, true, false, false, true, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AG1, QR2, BP1, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_A2_fails_7 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.decent = true) ∧ (x.owes_A = true)))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, true, true, false, false, true, false, true, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_A2_fails_8 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AG1 x ∧ QR2 x ∧ BP1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP2 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.decent = true) ∧ (x.owes_A = true)))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, true, false, true, true, false, true, false, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AG1, QR2, BP1, RE1, SE2, NC1, XP2, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_A2_fails_9 : ∃ x : Case, M1 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.decent = true) ∧ (x.owes_A = true)))) :=
  ⟨⟨false, true, false, true, true, true, false, false, true, false, true, false, false, true, true, false, true, false, false⟩, by simp [M1, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, BP1, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_A2_fails_10 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AG1 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.decent = true) ∧ (x.owes_A = true)))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, true, false, true, false, false, false, true, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AG1, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_A2_fails_11 : ∃ x : Case, M1 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.decent = true) ∧ (x.owes_A = true)))) :=
  ⟨⟨false, true, false, true, true, true, false, false, true, false, true, false, false, true, false, false, true, false, false⟩, by simp [M1, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_A2_fails_12 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP2 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.decent = true) ∧ (x.owes_A = true)))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, true, false, true, true, true, true, false, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AG1, QR2, QD3, BP1, RE1, SE2, NC1, XP2, XR1, XR2, XH1, XT1, XT2, XO1]⟩

/-- everything here is true and the claim is false -/
theorem C_A2_fails_13 : ∃ x : Case, M1 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.decent = true) ∧ (x.owes_A = true)))) :=
  ⟨⟨false, true, false, true, true, true, false, false, true, false, true, false, true, false, true, true, true, false, false⟩, by simp [M1, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, QR2, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_A2_fails_14 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.decent = true) ∧ (x.owes_A = true)))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, true, false, true, true, true, true, true, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AG1, QR2, QD3, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1]⟩

/-- everything here is true and the claim is false -/
theorem C_A2_fails_15 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AD1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.decent = true) ∧ (x.owes_A = true)))) :=
  ⟨⟨false, true, false, true, false, false, false, false, true, false, true, false, true, false, true, true, true, false, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AD1, QR2, QD3, BP1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_A2_fails_16 : ∃ x : Case, M1 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QD3 x ∧ BP1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.decent = true) ∧ (x.owes_A = true)))) :=
  ⟨⟨false, false, false, true, true, false, false, false, false, true, false, true, false, true, false, false, false, true, false⟩, by simp [M1, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QD3, BP1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_A2_fails_17 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.decent = true) ∧ (x.owes_A = true)))) :=
  ⟨⟨false, true, false, true, false, true, false, false, true, false, true, false, true, false, true, true, true, false, false⟩, by simp [M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, QR2, QD3, BP1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_A2_fails_18 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.decent = true) ∧ (x.owes_A = true)))) :=
  ⟨⟨false, true, false, true, false, false, false, false, true, false, true, false, false, true, true, true, true, false, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AG1, QR2, QD3, BP1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1]⟩

/-- everything here is true and the claim is false -/
theorem C_A2_fails_19 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AG1 x ∧ QR2 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.decent = true) ∧ (x.owes_A = true)))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, true, false, true, true, false, true, true, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AG1, QR2, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_A2_fails_20 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.decent = true) ∧ (x.owes_A = true)))) :=
  ⟨⟨false, true, false, true, false, true, false, false, true, false, true, false, false, true, true, true, true, false, false⟩, by simp [M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AG1, QR2, QD3, BP1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1]⟩

/-- everything here is true and the claim is false -/
theorem C_A2_fails_21 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AG1 x ∧ QR2 x ∧ BP1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.decent = true) ∧ (x.owes_A = true)))) :=
  ⟨⟨false, true, false, true, false, false, false, false, true, false, true, false, false, true, true, false, true, false, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AG1, QR2, BP1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_A2_fails_22 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AG1 x ∧ QR2 x ∧ BP1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.decent = true) ∧ (x.owes_A = true)))) :=
  ⟨⟨false, true, false, true, false, true, false, false, true, false, true, false, false, true, true, false, true, false, false⟩, by simp [M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AG1, QR2, BP1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- who is thankful and cannot give back has repaid -/
theorem C_Q1_follows_1 : ∀ x : Case, QR2 x → (((¬ (x.hope = true)) ∧ (x.thanks = true))) → (x.repaid = true) := by
  intro ⟨_, _, v_hope, v_thanks, _, _, _, _, _, _, _, _, _, _, v_repaid, _, _, _, _⟩
  simp only [QR2]
  revert v_hope v_thanks v_repaid
  decide

/-- and the condition of this part can occur -/
theorem C_Q1_not_empty_1_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ QR2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false⟩, by simp [M1, M2, M3, M4, QR2]⟩

/-- everything here is true and the claim is false -/
theorem C_Q1_fails_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (x.repaid = true)) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, true, true, true, false, true, false, true, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- a gift that cannot be returned gives power -/
theorem C_B1_follows_1 : ∀ x : Case, M2 x → BP1 x → BA1 x → (¬ (x.hope = true)) → (x.power = true) := by
  intro ⟨_, _, v_hope, _, v_back, _, _, _, _, _, _, _, _, _, _, _, v_answered, v_power, _⟩
  simp only [M2, BP1, BA1]
  revert v_hope v_back v_answered v_power
  decide

/-- and the condition of this part can occur -/
theorem C_B1_not_empty_1_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ BP1 x ∧ BA1 x ∧ (¬ (x.hope = true)) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false⟩, by simp [M1, M2, M3, M4, BP1, BA1]⟩

/-- a gift that cannot be returned gives power -/
theorem C_B1_follows_2 : ∀ x : Case, M1 x → M2 x → AL1 x → XP1 x → (¬ (x.hope = true)) → (x.power = true) := by
  intro ⟨_, _, v_hope, _, v_back, v_more, _, _, _, _, _, v_lower, _, _, _, _, _, v_power, _⟩
  simp only [M1, M2, AL1, XP1]
  revert v_hope v_back v_more v_lower v_power
  decide

/-- and the condition of this part can occur -/
theorem C_B1_not_empty_2_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ AL1 x ∧ XP1 x ∧ (¬ (x.hope = true)) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, false⟩, by simp [M1, M2, M3, M4, AL1, XP1]⟩

/-- a gift that cannot be returned gives power -/
theorem C_B1_follows_3 : ∀ x : Case, M1 x → M2 x → AL1 x → XP3 x → (¬ (x.hope = true)) → (x.power = true) := by
  intro ⟨_, _, v_hope, _, v_back, v_more, _, _, _, _, _, v_lower, _, _, _, _, _, v_power, _⟩
  simp only [M1, M2, AL1, XP3]
  revert v_hope v_back v_more v_lower v_power
  decide

/-- and the condition of this part can occur -/
theorem C_B1_not_empty_3_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ AL1 x ∧ XP3 x ∧ (¬ (x.hope = true)) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, false⟩, by simp [M1, M2, M3, M4, AL1, XP3]⟩

/-- everything here is true and the claim is false -/
theorem C_B1_fails_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP2 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (¬ (x.hope = true)) ∧ (¬ (x.power = true)) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, true, true, false, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BP1, RE1, SE2, NC1, XP2, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_B1_fails_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (¬ (x.hope = true)) ∧ (¬ (x.power = true)) :=
  ⟨⟨false, true, false, false, false, false, false, false, true, false, false, false, true, false, true, true, true, false, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AD1, AG1, QR2, QD3, BP1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_B1_fails_3 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP2 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (¬ (x.hope = true)) ∧ (¬ (x.power = true)) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, true, false, false, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BA1, RE1, SE2, NC1, XP2, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_B1_fails_4 : ∃ x : Case, M1 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (¬ (x.hope = true)) ∧ (¬ (x.power = true)) :=
  ⟨⟨false, true, false, false, true, true, false, false, true, false, false, false, true, false, true, true, true, false, false⟩, by simp [M1, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_B1_fails_5 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (¬ (x.hope = true)) ∧ (¬ (x.power = true)) :=
  ⟨⟨false, true, false, false, false, false, false, false, true, false, false, false, true, false, false, true, false, false, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AD1, AG1, QR2, QD3, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_B1_fails_6 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (¬ (x.hope = true)) ∧ (¬ (x.power = true)) :=
  ⟨⟨false, true, false, false, false, true, false, false, true, false, false, false, true, false, true, true, true, false, false⟩, by simp [M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BP1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_B1_fails_7 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (¬ (x.hope = true)) ∧ (¬ (x.power = true)) :=
  ⟨⟨false, true, false, false, false, true, false, false, true, false, false, false, true, false, false, true, false, false, false⟩, by simp [M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- giving back as much abolishes the power -/
theorem C_B2_follows_1 : ∀ x : Case, BP1 x → BA1 x → (x.back = true) → (¬ (x.power = true)) := by
  intro ⟨_, _, _, _, v_back, _, _, _, _, _, _, _, _, _, _, _, v_answered, v_power, _⟩
  simp only [BP1, BA1]
  revert v_back v_answered v_power
  decide

/-- and the condition of this part can occur -/
theorem C_B2_not_empty_1_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ BP1 x ∧ BA1 x ∧ (x.back = true) :=
  ⟨⟨false, false, true, false, true, false, false, false, false, false, false, false, false, false, false, false, true, false, false⟩, by simp [M1, M2, M3, M4, BP1, BA1]⟩

/-- everything here is true and the claim is false -/
theorem C_B2_fails_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (x.back = true) ∧ (¬ (¬ (x.power = true))) :=
  ⟨⟨false, true, true, false, true, false, false, false, true, false, false, true, false, false, false, false, false, true, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BP1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem C_B2_fails_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (x.back = true) ∧ (¬ (¬ (x.power = true))) :=
  ⟨⟨false, true, true, false, true, false, false, false, true, false, false, true, true, false, true, true, true, true, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- thanks free a receiver who cannot give back -/
theorem G1_follows_1 : ∀ x : Case, QR2 x → BP1 x → XP1 x → XR1 x → (((¬ (x.hope = true)) ∧ (x.thanks = true))) → (((¬ (x.power = true)) ∧ (¬ (x.lower = true)))) := by
  intro ⟨_, _, v_hope, v_thanks, _, _, _, _, _, _, _, v_lower, _, _, v_repaid, _, v_answered, v_power, _⟩
  simp only [QR2, BP1, XP1, XR1]
  revert v_hope v_thanks v_lower v_repaid v_answered v_power
  decide

/-- and the condition of this part can occur -/
theorem G1_not_empty_1_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ QR2 x ∧ BP1 x ∧ XP1 x ∧ XR1 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, false, false, false, false, false, true, false, true, false, false⟩, by simp [M1, M2, M3, M4, QR2, BP1, XP1, XR1]⟩

/-- thanks free a receiver who cannot give back -/
theorem G1_follows_2 : ∀ x : Case, QR2 x → BP1 x → XP3 x → XR1 x → (((¬ (x.hope = true)) ∧ (x.thanks = true))) → (((¬ (x.power = true)) ∧ (¬ (x.lower = true)))) := by
  intro ⟨_, _, v_hope, v_thanks, _, _, _, _, _, _, _, v_lower, _, _, v_repaid, _, v_answered, v_power, _⟩
  simp only [QR2, BP1, XP3, XR1]
  revert v_hope v_thanks v_lower v_repaid v_answered v_power
  decide

/-- and the condition of this part can occur -/
theorem G1_not_empty_2_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ QR2 x ∧ BP1 x ∧ XP3 x ∧ XR1 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, false, false, false, false, false, true, false, true, false, false⟩, by simp [M1, M2, M3, M4, QR2, BP1, XP3, XR1]⟩

/-- the condition of the claim, or of one part of it, can no longer occur -/
theorem G1_empty_1 : ∀ x : Case, M2 x → QR2 x → BA1 x → XR1 x → (((¬ (x.hope = true)) ∧ (x.thanks = true))) → (False) := by
  intro ⟨_, _, v_hope, v_thanks, v_back, _, _, _, _, _, _, _, _, _, v_repaid, _, v_answered, _, _⟩
  simp only [M2, QR2, BA1, XR1]
  revert v_hope v_thanks v_back v_repaid v_answered
  decide

/-- everything here is true and the claim is false -/
theorem G1_fails_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((¬ (x.power = true)) ∧ (¬ (x.lower = true))))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, true, true, true, true, true, false, true, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G1_fails_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP2 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((¬ (x.power = true)) ∧ (¬ (x.lower = true))))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, true, true, true, true, true, true, false, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BP1, RE1, SE2, NC1, XP2, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G1_fails_3 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((¬ (x.power = true)) ∧ (¬ (x.lower = true))))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, true, true, true, false, true, false, true, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G1_fails_4 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((¬ (x.power = true)) ∧ (¬ (x.lower = true))))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, true, true, true, true, true, true, true, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G1_fails_5 : ∃ x : Case, M1 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP2 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((¬ (x.power = true)) ∧ (¬ (x.lower = true))))) :=
  ⟨⟨false, false, false, true, true, false, false, false, false, true, false, true, true, true, true, true, true, false, false⟩, by simp [M1, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BP1, BA1, RE1, SE2, NC1, XP2, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G1_fails_6 : ∃ x : Case, M1 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((¬ (x.power = true)) ∧ (¬ (x.lower = true))))) :=
  ⟨⟨false, false, false, true, true, false, false, false, false, true, false, true, true, true, true, true, true, true, false⟩, by simp [M1, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- thanks do not free a receiver who cannot give back -/
theorem G2_follows_1 : ∀ x : Case, M1 x → M2 x → AL1 x → XP1 x → (((¬ (x.hope = true)) ∧ (x.thanks = true))) → (((x.power = true) ∧ (x.lower = true))) := by
  intro ⟨_, _, v_hope, v_thanks, v_back, v_more, _, _, _, _, _, v_lower, _, _, _, _, _, v_power, _⟩
  simp only [M1, M2, AL1, XP1]
  revert v_hope v_thanks v_back v_more v_lower v_power
  decide

/-- and the condition of this part can occur -/
theorem G2_not_empty_1_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ AL1 x ∧ XP1 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, false, false, true, false, false, false, false, false, true, false⟩, by simp [M1, M2, M3, M4, AL1, XP1]⟩

/-- thanks do not free a receiver who cannot give back -/
theorem G2_follows_2 : ∀ x : Case, M1 x → M2 x → AL1 x → XP3 x → (((¬ (x.hope = true)) ∧ (x.thanks = true))) → (((x.power = true) ∧ (x.lower = true))) := by
  intro ⟨_, _, v_hope, v_thanks, v_back, v_more, _, _, _, _, _, v_lower, _, _, _, _, _, v_power, _⟩
  simp only [M1, M2, AL1, XP3]
  revert v_hope v_thanks v_back v_more v_lower v_power
  decide

/-- and the condition of this part can occur -/
theorem G2_not_empty_2_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ AL1 x ∧ XP3 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, false, false, true, false, false, false, false, false, true, false⟩, by simp [M1, M2, M3, M4, AL1, XP3]⟩

/-- thanks do not free a receiver who cannot give back -/
theorem G2_follows_3 : ∀ x : Case, M2 x → BP1 x → BA1 x → XP2 x → (((¬ (x.hope = true)) ∧ (x.thanks = true))) → (((x.power = true) ∧ (x.lower = true))) := by
  intro ⟨_, _, v_hope, v_thanks, v_back, _, _, _, _, _, _, v_lower, _, _, _, _, v_answered, v_power, _⟩
  simp only [M2, BP1, BA1, XP2]
  revert v_hope v_thanks v_back v_lower v_answered v_power
  decide

/-- and the condition of this part can occur -/
theorem G2_not_empty_3_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ BP1 x ∧ BA1 x ∧ XP2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, false, false, true, false, false, false, false, false, true, false⟩, by simp [M1, M2, M3, M4, BP1, BA1, XP2]⟩

/-- thanks do not free a receiver who cannot give back -/
theorem G2_follows_4 : ∀ x : Case, M2 x → BP1 x → BA1 x → XP3 x → (((¬ (x.hope = true)) ∧ (x.thanks = true))) → (((x.power = true) ∧ (x.lower = true))) := by
  intro ⟨_, _, v_hope, v_thanks, v_back, _, _, _, _, _, _, v_lower, _, _, _, _, v_answered, v_power, _⟩
  simp only [M2, BP1, BA1, XP3]
  revert v_hope v_thanks v_back v_lower v_answered v_power
  decide

/-- and the condition of this part can occur -/
theorem G2_not_empty_4_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ BP1 x ∧ BA1 x ∧ XP3 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, false, false, true, false, false, false, false, false, true, false⟩, by simp [M1, M2, M3, M4, BP1, BA1, XP3]⟩

/-- thanks do not free a receiver who cannot give back -/
theorem G2_follows_5 : ∀ x : Case, M1 x → M2 x → AL1 x → BP1 x → BA1 x → (((¬ (x.hope = true)) ∧ (x.thanks = true))) → (((x.power = true) ∧ (x.lower = true))) := by
  intro ⟨_, _, v_hope, v_thanks, v_back, v_more, _, _, _, _, _, v_lower, _, _, _, _, v_answered, v_power, _⟩
  simp only [M1, M2, AL1, BP1, BA1]
  revert v_hope v_thanks v_back v_more v_lower v_answered v_power
  decide

/-- and the condition of this part can occur -/
theorem G2_not_empty_5_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ AL1 x ∧ BP1 x ∧ BA1 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, false, false, true, false, false, false, false, false, true, false⟩, by simp [M1, M2, M3, M4, AL1, BP1, BA1]⟩

/-- thanks do not free a receiver who cannot give back -/
theorem G2_follows_6 : ∀ x : Case, M2 x → HT3 x → HR2 x → BP1 x → BA1 x → XH1 x → XT1 x → (((¬ (x.hope = true)) ∧ (x.thanks = true))) → (((x.power = true) ∧ (x.lower = true))) := by
  intro ⟨_, v_ack, v_hope, v_thanks, v_back, _, _, _, _, v_thrall, v_requited, v_lower, _, _, _, _, v_answered, v_power, _⟩
  simp only [M2, HT3, HR2, BP1, BA1, XH1, XT1]
  revert v_ack v_hope v_thanks v_back v_thrall v_requited v_lower v_answered v_power
  decide

/-- and the condition of this part can occur -/
theorem G2_not_empty_6_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HR2 x ∧ BP1 x ∧ BA1 x ∧ XH1 x ∧ XT1 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, true, false, false, false, false, false, true, false⟩, by simp [M1, M2, M3, M4, HT3, HR2, BP1, BA1, XH1, XT1]⟩

/-- thanks do not free a receiver who cannot give back -/
theorem G2_follows_7 : ∀ x : Case, M2 x → HT3 x → HR2 x → BA1 x → XP1 x → XH1 x → XT1 x → (((¬ (x.hope = true)) ∧ (x.thanks = true))) → (((x.power = true) ∧ (x.lower = true))) := by
  intro ⟨_, v_ack, v_hope, v_thanks, v_back, _, _, _, _, v_thrall, v_requited, v_lower, _, _, _, _, v_answered, v_power, _⟩
  simp only [M2, HT3, HR2, BA1, XP1, XH1, XT1]
  revert v_ack v_hope v_thanks v_back v_thrall v_requited v_lower v_answered v_power
  decide

/-- and the condition of this part can occur -/
theorem G2_not_empty_7_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HR2 x ∧ BA1 x ∧ XP1 x ∧ XH1 x ∧ XT1 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, true, false, false, false, false, false, true, false⟩, by simp [M1, M2, M3, M4, HT3, HR2, BA1, XP1, XH1, XT1]⟩

/-- thanks do not free a receiver who cannot give back -/
theorem G2_follows_8 : ∀ x : Case, M2 x → HT3 x → HR2 x → BA1 x → XP3 x → XH1 x → XT1 x → (((¬ (x.hope = true)) ∧ (x.thanks = true))) → (((x.power = true) ∧ (x.lower = true))) := by
  intro ⟨_, v_ack, v_hope, v_thanks, v_back, _, _, _, _, v_thrall, v_requited, v_lower, _, _, _, _, v_answered, v_power, _⟩
  simp only [M2, HT3, HR2, BA1, XP3, XH1, XT1]
  revert v_ack v_hope v_thanks v_back v_thrall v_requited v_lower v_answered v_power
  decide

/-- and the condition of this part can occur -/
theorem G2_not_empty_8_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HR2 x ∧ BA1 x ∧ XP3 x ∧ XH1 x ∧ XT1 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, true, false, false, false, false, false, true, false⟩, by simp [M1, M2, M3, M4, HT3, HR2, BA1, XP3, XH1, XT1]⟩

/-- the condition of the claim, or of one part of it, can no longer occur -/
theorem G2_empty_1 : ∀ x : Case, M2 x → QR2 x → BA1 x → XR1 x → (((¬ (x.hope = true)) ∧ (x.thanks = true))) → (False) := by
  intro ⟨_, _, v_hope, v_thanks, v_back, _, _, _, _, _, _, _, _, _, v_repaid, _, v_answered, _, _⟩
  simp only [M2, QR2, BA1, XR1]
  revert v_hope v_thanks v_back v_repaid v_answered
  decide

/-- everything here is true and the claim is false -/
theorem G2_fails_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP2 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, true, true, true, true, true, true, false, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BP1, RE1, SE2, NC1, XP2, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, true, false, true, false, false, false, false, true, false, true, false, true, true, true, true, true, false, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AD1, AG1, QR2, QD3, BP1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_3 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP2 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, true, true, true, true, true, false, false, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BA1, RE1, SE2, NC1, XP2, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_4 : ∃ x : Case, M1 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, true, false, true, true, true, false, false, true, false, true, false, true, true, true, true, true, false, false⟩, by simp [M1, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_5 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR2 x ∧ XH1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, false, true, true, true, true, false, false, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AD1, AG1, QR2, QD3, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR2, XH1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_6 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, true, false, true, false, true, false, false, true, false, true, false, true, true, true, true, true, false, false⟩, by simp [M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BP1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_7 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP2 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, true, true, true, false, true, false, false, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QD3, BA1, RE1, SE2, NC1, XP2, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_8 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XR2 x ∧ XH1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, false, true, true, true, true, false, true, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AD1, AG1, QR2, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XR2, XH1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_9 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR2 x ∧ XH1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, false, false, true, false, true, false, false, false, true, false, false, true, true, true, true, false, false, false⟩, by simp [M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR2, XH1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_10 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XR2 x ∧ XH1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, false, false, true, false, true, false, false, false, true, false, false, true, true, true, true, false, true, false⟩, by simp [M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XR2, XH1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_11 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XR2 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, true, false, true, false, false, false, false, true, false, true, false, true, true, true, true, false, true, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AD1, AG1, QR2, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XR2, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_12 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AD1 x ∧ AG1 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, false, true, true, false, true, false, true, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AD1, AG1, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XR1, XR2, XH1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_13 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR2 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, true, false, true, false, false, false, false, true, false, true, false, true, true, true, true, false, false, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AD1, AG1, QR2, QD3, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR2, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_14 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AD1 x ∧ AG1 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, false, true, true, false, true, false, false, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AD1, AG1, QD3, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_15 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, false, false, true, false, true, false, false, false, true, false, false, true, true, false, true, false, false, false⟩, by simp [M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QD3, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_16 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, true, false, true, false, false, false, false, true, false, false, false, true, true, true, true, false, true, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, AD1, AG1, QR2, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_17 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XR2 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, true, false, true, false, true, false, false, true, false, true, false, true, true, true, true, false, true, false⟩, by simp [M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XR2, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_18 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AD1 x ∧ AG1 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, true, false, true, false, false, false, false, true, false, true, false, true, true, false, true, false, false, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AD1, AG1, QD3, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_19 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR2 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, true, false, true, false, true, false, false, true, false, true, false, true, true, true, true, false, false, false⟩, by simp [M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR2, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_20 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AD1 x ∧ AG1 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XR1 x ∧ XR2 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, true, false, true, false, false, false, false, true, false, true, false, true, true, false, true, false, true, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AD1, AG1, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XR1, XR2, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_21 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, true, false, true, false, false, false, false, true, false, false, false, true, true, true, true, false, false, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, AD1, AG1, QR2, QD3, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_22 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, false, false, true, false, true, false, false, false, true, false, false, true, true, false, true, false, true, false⟩, by simp [M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XR1, XR2, XH1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_23 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, true, false, true, false, true, false, false, true, false, true, false, true, true, false, true, false, false, false⟩, by simp [M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QD3, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_24 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, true, false, true, false, true, false, false, true, false, false, false, true, true, true, true, false, true, false⟩, by simp [M2, M3, M4, HT3, HL1, HA1, HH1, AL1, AD1, AG1, QR2, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_25 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, false, false, false, true, true, true, true, false, false, false⟩, by simp [M1, M2, M3, M4, HL1, HA1, HH1, HR2, AD1, AG1, QR2, QD3, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_26 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ AD1 x ∧ AG1 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, true, false, true, false, false, false, false, true, false, false, false, true, true, false, true, false, false, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, AD1, AG1, QD3, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_27 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, false, false, false, true, true, true, true, false, true, false⟩, by simp [M1, M2, M3, M4, HL1, HA1, HH1, HR2, AD1, AG1, QR2, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_28 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, true, false, true, false, true, false, false, true, false, false, false, true, true, true, true, false, false, false⟩, by simp [M2, M3, M4, HT3, HL1, HA1, HH1, AL1, AD1, AG1, QR2, QD3, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_29 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XR1 x ∧ XR2 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, true, false, true, false, true, false, false, true, false, true, false, true, true, false, true, false, true, false⟩, by simp [M2, M3, M4, HT3, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XR1, XR2, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_30 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ AD1 x ∧ AG1 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, true, false, true, false, false, false, false, true, false, false, false, true, true, false, true, false, true, false⟩, by simp [M1, M2, M3, M4, HT3, HL1, HA1, HH1, AD1, AG1, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_31 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, true, false, true, false, true, false, false, true, false, false, false, true, true, false, true, false, false, false⟩, by simp [M2, M3, M4, HT3, HL1, HA1, HH1, AL1, AD1, AG1, QD3, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_32 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, false, false, true, false, true, false, false, false, false, false, false, true, true, true, true, false, true, false⟩, by simp [M2, M3, M4, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_33 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AD1 x ∧ AG1 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, false, false, false, true, true, false, true, false, false, false⟩, by simp [M1, M2, M3, M4, HL1, HA1, HH1, HR2, AD1, AG1, QD3, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_34 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AD1 x ∧ AG1 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, false, false, false, true, true, false, true, false, true, false⟩, by simp [M1, M2, M3, M4, HL1, HA1, HH1, HR2, AD1, AG1, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_35 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HT3 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, true, false, true, false, true, false, false, true, false, false, false, true, true, false, true, false, true, false⟩, by simp [M2, M3, M4, HT3, HL1, HA1, HH1, AL1, AD1, AG1, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_36 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QR2 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, false, false, true, false, true, false, false, false, false, false, false, true, true, true, true, false, false, false⟩, by simp [M2, M3, M4, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QR2, QD3, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_37 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QD3 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XP2 x ∧ XP3 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, false, false, true, false, true, false, false, false, false, false, false, true, true, false, true, false, false, false⟩, by simp [M2, M3, M4, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QD3, BA1, RE1, SE2, NC1, XP1, XP2, XP3, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- everything here is true and the claim is false -/
theorem G2_fails_38 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ HL1 x ∧ HA1 x ∧ HH1 x ∧ HR2 x ∧ AL1 x ∧ AD1 x ∧ AG1 x ∧ QD3 x ∧ BP1 x ∧ BA1 x ∧ RE1 x ∧ SE2 x ∧ NC1 x ∧ XP1 x ∧ XR1 x ∧ XR2 x ∧ XH1 x ∧ XT1 x ∧ XT2 x ∧ XO1 x ∧ XO2 x ∧ (((¬ (x.hope = true)) ∧ (x.thanks = true))) ∧ (¬ (((x.power = true) ∧ (x.lower = true)))) :=
  ⟨⟨false, false, false, true, false, true, false, false, false, false, false, false, true, true, false, true, false, true, false⟩, by simp [M2, M3, M4, HL1, HA1, HH1, HR2, AL1, AD1, AG1, QD3, BP1, BA1, RE1, SE2, NC1, XP1, XR1, XR2, XH1, XT1, XT2, XO1, XO2]⟩

/-- Subjects and sons honour the benefactor and remain inferiors -/
theorem ARI_c6_ruled_out_1 : ∀ x : Case, HT3 x → HR2 x → QR2 x → BP1 x → XP3 x → XR1 x → XH1 x → XT2 x → (((x.thanks = true) ∧ (x.lower = true))) → (False) := by
  intro ⟨_, v_ack, v_hope, v_thanks, _, _, _, _, _, v_thrall, v_requited, v_lower, _, _, v_repaid, _, v_answered, v_power, _⟩
  simp only [HT3, HR2, QR2, BP1, XP3, XR1, XH1, XT2]
  revert v_ack v_hope v_thanks v_thrall v_requited v_lower v_repaid v_answered v_power
  decide

/-- Subjects and sons honour the benefactor and remain inferiors -/
theorem ARI_c6_ruled_out_2 : ∀ x : Case, HT3 x → HR2 x → QR2 x → BP1 x → XP1 x → XR1 x → XH1 x → XT2 x → (((x.thanks = true) ∧ (x.lower = true))) → (False) := by
  intro ⟨_, v_ack, v_hope, v_thanks, _, _, _, _, _, v_thrall, v_requited, v_lower, _, _, v_repaid, _, v_answered, v_power, _⟩
  simp only [HT3, HR2, QR2, BP1, XP1, XR1, XH1, XT2]
  revert v_ack v_hope v_thanks v_thrall v_requited v_lower v_repaid v_answered v_power
  decide

/-- The destitute, who cannot give back, are won over by liberality -/
theorem SPI_c3_ruled_out_1 : ∀ x : Case, M2 x → QR2 x → BA1 x → XR1 x → (((x.thanks = true) ∧ (¬ (x.hope = true)))) → (False) := by
  intro ⟨_, _, v_hope, v_thanks, v_back, _, _, _, _, _, _, _, _, _, v_repaid, _, v_answered, _, _⟩
  simp only [M2, QR2, BA1, XR1]
  revert v_hope v_thanks v_back v_repaid v_answered
  decide

/-- The destitute, who cannot give back, are won over by liberality -/
theorem SPI_c3_ruled_out_2 : ∀ x : Case, M1 x → M2 x → AL1 x → QR2 x → BP1 x → XP1 x → XR1 x → (((x.thanks = true) ∧ (¬ (x.hope = true)))) → (False) := by
  intro ⟨_, _, v_hope, v_thanks, v_back, v_more, _, _, _, _, _, v_lower, _, _, v_repaid, _, v_answered, v_power, _⟩
  simp only [M1, M2, AL1, QR2, BP1, XP1, XR1]
  revert v_hope v_thanks v_back v_more v_lower v_repaid v_answered v_power
  decide

/-- The destitute, who cannot give back, are won over by liberality -/
theorem SPI_c3_ruled_out_3 : ∀ x : Case, M1 x → M2 x → AL1 x → QR2 x → BP1 x → XP3 x → XR1 x → (((x.thanks = true) ∧ (¬ (x.hope = true)))) → (False) := by
  intro ⟨_, _, v_hope, v_thanks, v_back, v_more, _, _, _, _, _, v_lower, _, _, v_repaid, _, v_answered, v_power, _⟩
  simp only [M1, M2, AL1, QR2, BP1, XP3, XR1]
  revert v_hope v_thanks v_back v_more v_lower v_repaid v_answered v_power
  decide

/-- A poor receiver who cannot return anything has nevertheless repaid, by gratitude alone -/
theorem AQU_c1_ruled_out_1 : ∀ x : Case, BA1 x → XR1 x → (((((((x.thanks = true) ∧ (¬ (x.hope = true)))) ∧ (¬ (x.back = true)))) ∧ (x.repaid = true))) → (False) := by
  intro ⟨_, _, v_hope, v_thanks, v_back, _, _, _, _, _, _, _, _, _, v_repaid, _, v_answered, _, _⟩
  simp only [BA1, XR1]
  revert v_hope v_thanks v_back v_repaid v_answered
  decide

/-- A poor receiver who cannot return anything has nevertheless repaid, by gratitude alone -/
theorem AQU_c1_ruled_out_2 : ∀ x : Case, M1 x → AL1 x → BP1 x → XP1 x → XR1 x → (((((((x.thanks = true) ∧ (¬ (x.hope = true)))) ∧ (¬ (x.back = true)))) ∧ (x.repaid = true))) → (False) := by
  intro ⟨_, _, v_hope, v_thanks, v_back, v_more, _, _, _, _, _, v_lower, _, _, v_repaid, _, v_answered, v_power, _⟩
  simp only [M1, AL1, BP1, XP1, XR1]
  revert v_hope v_thanks v_back v_more v_lower v_repaid v_answered v_power
  decide

/-- A poor receiver who cannot return anything has nevertheless repaid, by gratitude alone -/
theorem AQU_c1_ruled_out_3 : ∀ x : Case, M1 x → AL1 x → BP1 x → XP3 x → XR1 x → (((((((x.thanks = true) ∧ (¬ (x.hope = true)))) ∧ (¬ (x.back = true)))) ∧ (x.repaid = true))) → (False) := by
  intro ⟨_, _, v_hope, v_thanks, v_back, v_more, _, _, _, _, _, v_lower, _, _, v_repaid, _, v_answered, v_power, _⟩
  simp only [M1, AL1, BP1, XP3, XR1]
  revert v_hope v_thanks v_back v_more v_lower v_repaid v_answered v_power
  decide

/-- A son cannot return life and upbringing in deed, yet can repay in will, even more than he got -/
theorem AQU_c2_ruled_out_1 : ∀ x : Case, BA1 x → XR1 x → (((((¬ (x.hope = true)) ∧ (¬ (x.back = true)))) ∧ (x.repaid = true))) → (False) := by
  intro ⟨_, _, v_hope, _, v_back, _, _, _, _, _, _, _, _, _, v_repaid, _, v_answered, _, _⟩
  simp only [BA1, XR1]
  revert v_hope v_back v_repaid v_answered
  decide

/-- A son cannot return life and upbringing in deed, yet can repay in will, even more than he got -/
theorem AQU_c2_ruled_out_2 : ∀ x : Case, M1 x → AL1 x → BP1 x → XP1 x → XR1 x → (((((¬ (x.hope = true)) ∧ (¬ (x.back = true)))) ∧ (x.repaid = true))) → (False) := by
  intro ⟨_, _, v_hope, _, v_back, v_more, _, _, _, _, _, v_lower, _, _, v_repaid, _, v_answered, v_power, _⟩
  simp only [M1, AL1, BP1, XP1, XR1]
  revert v_hope v_back v_more v_lower v_repaid v_answered v_power
  decide

/-- A son cannot return life and upbringing in deed, yet can repay in will, even more than he got -/
theorem AQU_c2_ruled_out_3 : ∀ x : Case, M1 x → AL1 x → BP1 x → XP3 x → XR1 x → (((((¬ (x.hope = true)) ∧ (¬ (x.back = true)))) ∧ (x.repaid = true))) → (False) := by
  intro ⟨_, _, v_hope, _, v_back, v_more, _, _, _, _, _, v_lower, _, _, v_repaid, _, v_answered, v_power, _⟩
  simp only [M1, AL1, BP1, XP3, XR1]
  revert v_hope v_back v_more v_lower v_repaid v_answered v_power
  decide

/-- The incurably wicked benefactor: the debt lapses without having been paid -/
theorem AQU_c10_ruled_out_1 : ∀ x : Case, AD1 x → BA1 x → XR2 x → XO1 x → (((¬ (x.owes_Q = true)) ∧ (¬ (x.repaid = true)))) → (False) := by
  intro ⟨_, _, _, _, v_back, _, _, _, _, _, _, _, v_owes_A, _, v_repaid, v_owes_Q, v_answered, _, _⟩
  simp only [AD1, BA1, XR2, XO1]
  revert v_back v_owes_A v_repaid v_owes_Q v_answered
  decide

/-- The lowly creditor is a master only through punishment, not through having lent -/
theorem NIE_c2_ruled_out_1 : ∀ x : Case, RE1 x → NC1 x → (((((x.creditor = true) ∧ (¬ (x.back = true)))) ∧ (¬ (x.ack = true)))) → (False) := by
  intro ⟨_, v_ack, _, _, v_back, _, v_exact, _, _, _, _, _, _, _, _, _, _, _, v_creditor⟩
  simp only [RE1, NC1]
  revert v_ack v_back v_exact v_creditor
  decide

/-- The community got nothing back for its protection and makes the criminal pay -/
theorem NIE_c3_ruled_out_1 : ∀ x : Case, RE1 x → (((((((x.exact = true) ∧ (¬ (x.back = true)))) ∧ (¬ (x.thanks = true)))) ∧ (x.creditor = true))) → (False) := by
  intro ⟨_, _, _, v_thanks, v_back, _, v_exact, _, _, _, _, _, _, _, _, _, _, _, v_creditor⟩
  simp only [RE1]
  revert v_thanks v_back v_exact v_creditor
  decide

/-- The law makes children maintain their parents -/
theorem SMI_c2_ruled_out_1 : ∀ x : Case, RE1 x → (x.exact = true) → (False) := by
  intro ⟨_, _, _, _, _, _, v_exact, _, _, _, _, _, _, _, _, _, _, _, _⟩
  simp only [RE1]
  revert v_exact
  decide

/-- Perfectly grateful, and rightly returns nothing -/
theorem SMI_c5_ruled_out_1 : ∀ x : Case, HT3 x → HR2 x → QR2 x → BP1 x → BA1 x → XP2 x → XR1 x → XH1 x → XT2 x → (((x.thanks = true) ∧ (¬ (x.back = true)))) → (False) := by
  intro ⟨_, v_ack, v_hope, v_thanks, v_back, _, _, _, _, v_thrall, v_requited, v_lower, _, _, v_repaid, _, v_answered, v_power, _⟩
  simp only [HT3, HR2, QR2, BP1, BA1, XP2, XR1, XH1, XT2]
  revert v_ack v_hope v_thanks v_back v_thrall v_requited v_lower v_repaid v_answered v_power
  decide

/-- Perfectly grateful, and rightly returns nothing -/
theorem SMI_c5_ruled_out_2 : ∀ x : Case, HT3 x → HR2 x → QR2 x → BP1 x → BA1 x → XP3 x → XR1 x → XH1 x → XT2 x → (((x.thanks = true) ∧ (¬ (x.back = true)))) → (False) := by
  intro ⟨_, v_ack, v_hope, v_thanks, v_back, _, _, _, _, v_thrall, v_requited, v_lower, _, _, v_repaid, _, v_answered, v_power, _⟩
  simp only [HT3, HR2, QR2, BP1, BA1, XP3, XR1, XH1, XT2]
  revert v_ack v_hope v_thanks v_back v_thrall v_requited v_lower v_repaid v_answered v_power
  decide

/-- Perfectly grateful, and rightly returns nothing -/
theorem SMI_c5_ruled_out_3 : ∀ x : Case, M1 x → HT3 x → HR2 x → AL1 x → QR2 x → BA1 x → XR1 x → XH1 x → XT2 x → (((x.thanks = true) ∧ (¬ (x.back = true)))) → (False) := by
  intro ⟨_, v_ack, v_hope, v_thanks, v_back, v_more, _, _, _, v_thrall, v_requited, v_lower, _, _, v_repaid, _, v_answered, _, _⟩
  simp only [M1, HT3, HR2, AL1, QR2, BA1, XR1, XH1, XT2]
  revert v_ack v_hope v_thanks v_back v_more v_thrall v_requited v_lower v_repaid v_answered
  decide

/-- Perfectly grateful, and rightly returns nothing -/
theorem SMI_c5_ruled_out_4 : ∀ x : Case, M1 x → HT3 x → HR2 x → AL1 x → QR2 x → BP1 x → XP3 x → XR1 x → XH1 x → XT2 x → (((x.thanks = true) ∧ (¬ (x.back = true)))) → (False) := by
  intro ⟨_, v_ack, v_hope, v_thanks, v_back, v_more, _, _, _, v_thrall, v_requited, v_lower, _, _, v_repaid, _, v_answered, v_power, _⟩
  simp only [M1, HT3, HR2, AL1, QR2, BP1, XP3, XR1, XH1, XT2]
  revert v_ack v_hope v_thanks v_back v_more v_thrall v_requited v_lower v_repaid v_answered v_power
  decide

/-- Perfectly grateful, and rightly returns nothing -/
theorem SMI_c5_ruled_out_5 : ∀ x : Case, M1 x → HT3 x → HR2 x → AL1 x → QR2 x → BP1 x → XP1 x → XR1 x → XH1 x → XT2 x → (((x.thanks = true) ∧ (¬ (x.back = true)))) → (False) := by
  intro ⟨_, v_ack, v_hope, v_thanks, v_back, v_more, _, _, _, v_thrall, v_requited, v_lower, _, _, v_repaid, _, v_answered, v_power, _⟩
  simp only [M1, HT3, HR2, AL1, QR2, BP1, XP1, XR1, XH1, XT2]
  revert v_ack v_hope v_thanks v_back v_more v_thrall v_requited v_lower v_repaid v_answered v_power
  decide

/-- A full return from cold duty, without love, does not satisfy the giver -/
theorem SMI_c9_ruled_out_1 : ∀ x : Case, M2 x → HH1 x → (((x.back = true) ∧ (¬ (x.love = true)))) → (False) := by
  intro ⟨_, _, v_hope, _, v_back, _, _, _, v_love, _, _, _, _, _, _, _, _, _, _⟩
  simp only [M2, HH1]
  revert v_hope v_back v_love
  decide

/-- A full return from cold duty, without love, does not satisfy the giver -/
theorem SMI_c9_ruled_out_2 : ∀ x : Case, HT3 x → HA1 x → HH1 x → BP1 x → BA1 x → XP3 x → XT1 x → (((x.back = true) ∧ (¬ (x.love = true)))) → (False) := by
  intro ⟨_, v_ack, v_hope, _, v_back, _, _, _, v_love, v_thrall, _, v_lower, _, _, _, _, v_answered, v_power, _⟩
  simp only [HT3, HA1, HH1, BP1, BA1, XP3, XT1]
  revert v_ack v_hope v_back v_love v_thrall v_lower v_answered v_power
  decide

/-- A full return from cold duty, without love, does not satisfy the giver -/
theorem SMI_c9_ruled_out_3 : ∀ x : Case, HT3 x → HA1 x → HH1 x → BP1 x → BA1 x → XP1 x → XT1 x → (((x.back = true) ∧ (¬ (x.love = true)))) → (False) := by
  intro ⟨_, v_ack, v_hope, _, v_back, _, _, _, v_love, v_thrall, _, v_lower, _, _, _, _, v_answered, v_power, _⟩
  simp only [HT3, HA1, HH1, BP1, BA1, XP1, XT1]
  revert v_ack v_hope v_back v_love v_thrall v_lower v_answered v_power
  decide

/-- Gratitude arises in the time in which nothing has been returned -/
theorem BOU_c2_ruled_out_1 : ∀ x : Case, HT3 x → HR2 x → QR2 x → BP1 x → BA1 x → XP2 x → XR1 x → XH1 x → XT2 x → (((x.thanks = true) ∧ (¬ (x.back = true)))) → (False) := by
  intro ⟨_, v_ack, v_hope, v_thanks, v_back, _, _, _, _, v_thrall, v_requited, v_lower, _, _, v_repaid, _, v_answered, v_power, _⟩
  simp only [HT3, HR2, QR2, BP1, BA1, XP2, XR1, XH1, XT2]
  revert v_ack v_hope v_thanks v_back v_thrall v_requited v_lower v_repaid v_answered v_power
  decide

/-- Gratitude arises in the time in which nothing has been returned -/
theorem BOU_c2_ruled_out_2 : ∀ x : Case, HT3 x → HR2 x → QR2 x → BP1 x → BA1 x → XP3 x → XR1 x → XH1 x → XT2 x → (((x.thanks = true) ∧ (¬ (x.back = true)))) → (False) := by
  intro ⟨_, v_ack, v_hope, v_thanks, v_back, _, _, _, _, v_thrall, v_requited, v_lower, _, _, v_repaid, _, v_answered, v_power, _⟩
  simp only [HT3, HR2, QR2, BP1, BA1, XP3, XR1, XH1, XT2]
  revert v_ack v_hope v_thanks v_back v_thrall v_requited v_lower v_repaid v_answered v_power
  decide

/-- Gratitude arises in the time in which nothing has been returned -/
theorem BOU_c2_ruled_out_3 : ∀ x : Case, M1 x → HT3 x → HR2 x → AL1 x → QR2 x → BA1 x → XR1 x → XH1 x → XT2 x → (((x.thanks = true) ∧ (¬ (x.back = true)))) → (False) := by
  intro ⟨_, v_ack, v_hope, v_thanks, v_back, v_more, _, _, _, v_thrall, v_requited, v_lower, _, _, v_repaid, _, v_answered, _, _⟩
  simp only [M1, HT3, HR2, AL1, QR2, BA1, XR1, XH1, XT2]
  revert v_ack v_hope v_thanks v_back v_more v_thrall v_requited v_lower v_repaid v_answered
  decide

/-- Gratitude arises in the time in which nothing has been returned -/
theorem BOU_c2_ruled_out_4 : ∀ x : Case, M1 x → HT3 x → HR2 x → AL1 x → QR2 x → BP1 x → XP3 x → XR1 x → XH1 x → XT2 x → (((x.thanks = true) ∧ (¬ (x.back = true)))) → (False) := by
  intro ⟨_, v_ack, v_hope, v_thanks, v_back, v_more, _, _, _, v_thrall, v_requited, v_lower, _, _, v_repaid, _, v_answered, v_power, _⟩
  simp only [M1, HT3, HR2, AL1, QR2, BP1, XP3, XR1, XH1, XT2]
  revert v_ack v_hope v_thanks v_back v_more v_thrall v_requited v_lower v_repaid v_answered v_power
  decide

/-- Gratitude arises in the time in which nothing has been returned -/
theorem BOU_c2_ruled_out_5 : ∀ x : Case, M1 x → HT3 x → HR2 x → AL1 x → QR2 x → BP1 x → XP1 x → XR1 x → XH1 x → XT2 x → (((x.thanks = true) ∧ (¬ (x.back = true)))) → (False) := by
  intro ⟨_, v_ack, v_hope, v_thanks, v_back, v_more, _, _, _, v_thrall, v_requited, v_lower, _, _, v_repaid, _, v_answered, v_power, _⟩
  simp only [M1, HT3, HR2, AL1, QR2, BP1, XP1, XR1, XH1, XT2]
  revert v_ack v_hope v_thanks v_back v_more v_thrall v_requited v_lower v_repaid v_answered v_power
  decide

/-- the book has a case where the receiver accepts the benefit gladly and shows gratitude or honour for it, and it is not so that (Aquinas) the favour has been repaid -/
theorem Q_thanks_not_repaid_AQU_ruled_out_1 : ∀ x : Case, HT3 x → HR2 x → QR2 x → BP1 x → XP3 x → XR2 x → XH1 x → XT2 x → (((x.thanks = true) ∧ (¬ (x.repaid = true)))) → (False) := by
  intro ⟨_, v_ack, v_hope, v_thanks, _, _, _, _, _, v_thrall, v_requited, v_lower, _, _, v_repaid, _, v_answered, v_power, _⟩
  simp only [HT3, HR2, QR2, BP1, XP3, XR2, XH1, XT2]
  revert v_ack v_hope v_thanks v_thrall v_requited v_lower v_repaid v_answered v_power
  decide

/-- the book has a case where the receiver accepts the benefit gladly and shows gratitude or honour for it, and it is not so that (Aquinas) the favour has been repaid -/
theorem Q_thanks_not_repaid_AQU_ruled_out_2 : ∀ x : Case, HT3 x → HR2 x → QR2 x → BP1 x → XP2 x → XR2 x → XH1 x → XT2 x → (((x.thanks = true) ∧ (¬ (x.repaid = true)))) → (False) := by
  intro ⟨_, v_ack, v_hope, v_thanks, _, _, _, _, _, v_thrall, v_requited, v_lower, _, _, v_repaid, _, v_answered, v_power, _⟩
  simp only [HT3, HR2, QR2, BP1, XP2, XR2, XH1, XT2]
  revert v_ack v_hope v_thanks v_thrall v_requited v_lower v_repaid v_answered v_power
  decide

/-- the book has a case where the receiver accepts the benefit gladly and shows gratitude or honour for it, and it is not so that (Aquinas) the favour has been repaid -/
theorem Q_thanks_not_repaid_AQU_ruled_out_3 : ∀ x : Case, M1 x → HT3 x → HR2 x → AL1 x → QR2 x → BA1 x → XR2 x → XH1 x → XT2 x → (((x.thanks = true) ∧ (¬ (x.repaid = true)))) → (False) := by
  intro ⟨_, v_ack, v_hope, v_thanks, v_back, v_more, _, _, _, v_thrall, v_requited, v_lower, _, _, v_repaid, _, v_answered, _, _⟩
  simp only [M1, HT3, HR2, AL1, QR2, BA1, XR2, XH1, XT2]
  revert v_ack v_hope v_thanks v_back v_more v_thrall v_requited v_lower v_repaid v_answered
  decide

/-- from NIE, ROU -/
theorem new_1 : ∀ x : Case, RE1 x → NC1 x → (¬ (x.creditor = true)) := by
  intro ⟨_, _, _, _, v_back, _, v_exact, _, _, _, _, _, _, _, _, _, _, _, v_creditor⟩
  simp only [RE1, NC1]
  revert v_back v_exact v_creditor
  decide

theorem new_1_not_empty : ∃ x : Case, RE1 x ∧ NC1 x ∧ (True) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [RE1, NC1]⟩

/-- without NIE it fails -/
theorem new_1_without_NIE : ∃ x : Case, RE1 x ∧ (True) ∧ (¬ (¬ (x.creditor = true))) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true⟩, by simp [RE1]⟩

/-- without ROU it fails -/
theorem new_1_without_ROU : ∃ x : Case, NC1 x ∧ (True) ∧ (¬ (¬ (x.creditor = true))) :=
  ⟨⟨false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false, true⟩, by simp [NC1]⟩

/-- from ARI, HOB -/
theorem new_2 : ∀ x : Case, M1 x → M2 x → HH1 x → AL1 x → (¬ (x.love = true)) → (x.lower = true) := by
  intro ⟨_, _, v_hope, _, v_back, v_more, _, _, v_love, _, _, v_lower, _, _, _, _, _, _, _⟩
  simp only [M1, M2, HH1, AL1]
  revert v_hope v_back v_more v_love v_lower
  decide

theorem new_2_not_empty : ∃ x : Case, M1 x ∧ M2 x ∧ HH1 x ∧ AL1 x ∧ (¬ (x.love = true)) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false⟩, by simp [M1, M2, HH1, AL1]⟩

/-- without ARI it fails -/
theorem new_2_without_ARI : ∃ x : Case, M1 x ∧ M2 x ∧ HH1 x ∧ (¬ (x.love = true)) ∧ (¬ (x.lower = true)) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, HH1]⟩

/-- without HOB it fails -/
theorem new_2_without_HOB : ∃ x : Case, M1 x ∧ M2 x ∧ AL1 x ∧ (¬ (x.love = true)) ∧ (¬ (x.lower = true)) :=
  ⟨⟨false, false, true, false, true, true, false, false, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, AL1]⟩

/-- from ARI, HOB -/
theorem new_3 : ∀ x : Case, M2 x → HH1 x → AD1 x → (¬ (x.owes_A = true)) → (x.love = true) := by
  intro ⟨_, _, v_hope, _, v_back, _, _, _, v_love, _, _, _, v_owes_A, _, _, _, _, _, _⟩
  simp only [M2, HH1, AD1]
  revert v_hope v_back v_love v_owes_A
  decide

theorem new_3_not_empty : ∃ x : Case, M2 x ∧ HH1 x ∧ AD1 x ∧ (¬ (x.owes_A = true)) :=
  ⟨⟨false, false, true, false, true, false, false, false, true, false, false, false, false, false, false, false, false, false, false⟩, by simp [M2, HH1, AD1]⟩

/-- without ARI it fails -/
theorem new_3_without_ARI : ∃ x : Case, M2 x ∧ HH1 x ∧ (¬ (x.owes_A = true)) ∧ (¬ (x.love = true)) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [M2, HH1]⟩

/-- without HOB it fails -/
theorem new_3_without_HOB : ∃ x : Case, M2 x ∧ AD1 x ∧ (¬ (x.owes_A = true)) ∧ (¬ (x.love = true)) :=
  ⟨⟨false, false, true, false, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [M2, AD1]⟩

/-- from BAU, HOB -/
theorem new_4 : ∀ x : Case, M2 x → HH1 x → BP1 x → BA1 x → (¬ (x.love = true)) → (x.power = true) := by
  intro ⟨_, _, v_hope, _, v_back, _, _, _, v_love, _, _, _, _, _, _, _, v_answered, v_power, _⟩
  simp only [M2, HH1, BP1, BA1]
  revert v_hope v_back v_love v_answered v_power
  decide

theorem new_4_not_empty : ∃ x : Case, M2 x ∧ HH1 x ∧ BP1 x ∧ BA1 x ∧ (¬ (x.love = true)) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false⟩, by simp [M2, HH1, BP1, BA1]⟩

/-- without BAU it fails -/
theorem new_4_without_BAU : ∃ x : Case, M2 x ∧ HH1 x ∧ (¬ (x.love = true)) ∧ (¬ (x.power = true)) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [M2, HH1]⟩

/-- without HOB it fails -/
theorem new_4_without_HOB : ∃ x : Case, M2 x ∧ BP1 x ∧ BA1 x ∧ (¬ (x.love = true)) ∧ (¬ (x.power = true)) :=
  ⟨⟨false, false, true, false, true, false, false, false, false, false, false, false, false, false, false, false, true, false, false⟩, by simp [M2, BP1, BA1]⟩

/-- from BAU, HOB -/
theorem new_5 : ∀ x : Case, M2 x → HH1 x → BA1 x → (x.answered = true) → (x.love = true) := by
  intro ⟨_, _, v_hope, _, v_back, _, _, _, v_love, _, _, _, _, _, _, _, v_answered, _, _⟩
  simp only [M2, HH1, BA1]
  revert v_hope v_back v_love v_answered
  decide

theorem new_5_not_empty : ∃ x : Case, M2 x ∧ HH1 x ∧ BA1 x ∧ (x.answered = true) :=
  ⟨⟨false, false, true, false, true, false, false, false, true, false, false, false, false, false, false, false, true, false, false⟩, by simp [M2, HH1, BA1]⟩

/-- without BAU it fails -/
theorem new_5_without_BAU : ∃ x : Case, M2 x ∧ HH1 x ∧ (x.answered = true) ∧ (¬ (x.love = true)) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false⟩, by simp [M2, HH1]⟩

/-- without HOB it fails -/
theorem new_5_without_HOB : ∃ x : Case, M2 x ∧ BA1 x ∧ (x.answered = true) ∧ (¬ (x.love = true)) :=
  ⟨⟨false, false, true, false, true, false, false, false, false, false, false, false, false, false, false, false, true, false, false⟩, by simp [M2, BA1]⟩

/-- from ARI, BAU -/
theorem new_6 : ∀ x : Case, M1 x → AL1 x → BA1 x → (¬ (x.answered = true)) → (x.lower = true) := by
  intro ⟨_, _, _, _, v_back, v_more, _, _, _, _, _, v_lower, _, _, _, _, v_answered, _, _⟩
  simp only [M1, AL1, BA1]
  revert v_back v_more v_lower v_answered
  decide

theorem new_6_not_empty : ∃ x : Case, M1 x ∧ AL1 x ∧ BA1 x ∧ (¬ (x.answered = true)) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false⟩, by simp [M1, AL1, BA1]⟩

/-- without ARI it fails -/
theorem new_6_without_ARI : ∃ x : Case, M1 x ∧ BA1 x ∧ (¬ (x.answered = true)) ∧ (¬ (x.lower = true)) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [M1, BA1]⟩

/-- without BAU it fails -/
theorem new_6_without_BAU : ∃ x : Case, M1 x ∧ AL1 x ∧ (¬ (x.answered = true)) ∧ (¬ (x.lower = true)) :=
  ⟨⟨false, false, false, false, true, true, false, false, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [M1, AL1]⟩

/-- from ARI, HOB -/
theorem new_7 : ∀ x : Case, M1 x → M2 x → M4 x → HH1 x → AL1 x → (x.hate = true) → (x.lower = true) := by
  intro ⟨_, _, v_hope, _, v_back, v_more, _, v_hate, v_love, _, _, v_lower, _, _, _, _, _, _, _⟩
  simp only [M1, M2, M4, HH1, AL1]
  revert v_hope v_back v_more v_hate v_love v_lower
  decide

theorem new_7_not_empty : ∃ x : Case, M1 x ∧ M2 x ∧ M4 x ∧ HH1 x ∧ AL1 x ∧ (x.hate = true) :=
  ⟨⟨false, false, false, false, false, false, false, true, false, false, false, true, false, false, false, false, false, false, false⟩, by simp [M1, M2, M4, HH1, AL1]⟩

/-- without ARI it fails -/
theorem new_7_without_ARI : ∃ x : Case, M1 x ∧ M2 x ∧ M4 x ∧ HH1 x ∧ (x.hate = true) ∧ (¬ (x.lower = true)) :=
  ⟨⟨false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M4, HH1]⟩

/-- without HOB it fails -/
theorem new_7_without_HOB : ∃ x : Case, M1 x ∧ M2 x ∧ AL1 x ∧ (x.hate = true) ∧ (¬ (x.lower = true)) :=
  ⟨⟨false, false, true, false, true, true, false, true, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, AL1]⟩

/-- from ARI, HOB -/
theorem new_8 : ∀ x : Case, M1 x → M2 x → HT3 x → AL1 x → (x.thrall = true) → (x.lower = true) := by
  intro ⟨_, v_ack, v_hope, _, v_back, v_more, _, _, _, v_thrall, _, v_lower, _, _, _, _, _, _, _⟩
  simp only [M1, M2, HT3, AL1]
  revert v_ack v_hope v_back v_more v_thrall v_lower
  decide

theorem new_8_not_empty : ∃ x : Case, M1 x ∧ M2 x ∧ HT3 x ∧ AL1 x ∧ (x.thrall = true) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, true, false, true, false, false, false, false, false, false, false⟩, by simp [M1, M2, HT3, AL1]⟩

/-- without ARI it fails -/
theorem new_8_without_ARI : ∃ x : Case, M1 x ∧ M2 x ∧ HT3 x ∧ (x.thrall = true) ∧ (¬ (x.lower = true)) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, HT3]⟩

/-- without HOB it fails -/
theorem new_8_without_HOB : ∃ x : Case, M1 x ∧ M2 x ∧ AL1 x ∧ (x.thrall = true) ∧ (¬ (x.lower = true)) :=
  ⟨⟨false, false, true, false, true, true, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, AL1]⟩

/-- from ARI, BAU -/
theorem new_9 : ∀ x : Case, M1 x → AL1 x → BP1 x → BA1 x → (¬ (x.lower = true)) → (¬ (x.power = true)) := by
  intro ⟨_, _, _, _, v_back, v_more, _, _, _, _, _, v_lower, _, _, _, _, v_answered, v_power, _⟩
  simp only [M1, AL1, BP1, BA1]
  revert v_back v_more v_lower v_answered v_power
  decide

theorem new_9_not_empty : ∃ x : Case, M1 x ∧ AL1 x ∧ BP1 x ∧ BA1 x ∧ (¬ (x.lower = true)) :=
  ⟨⟨false, false, false, false, true, true, false, false, false, false, false, false, false, false, false, false, true, false, false⟩, by simp [M1, AL1, BP1, BA1]⟩

/-- without ARI it fails -/
theorem new_9_without_ARI : ∃ x : Case, M1 x ∧ BP1 x ∧ BA1 x ∧ (¬ (x.lower = true)) ∧ (¬ (¬ (x.power = true))) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false⟩, by simp [M1, BP1, BA1]⟩

/-- without BAU it fails -/
theorem new_9_without_BAU : ∃ x : Case, M1 x ∧ AL1 x ∧ (¬ (x.lower = true)) ∧ (¬ (¬ (x.power = true))) :=
  ⟨⟨false, false, false, false, true, true, false, false, false, false, false, false, false, false, false, false, false, true, false⟩, by simp [M1, AL1]⟩

/-- from ARI, BAU -/
theorem new_10 : ∀ x : Case, AD1 x → BA1 x → (¬ (x.answered = true)) → (x.owes_A = true) := by
  intro ⟨_, _, _, _, v_back, _, _, _, _, _, _, _, v_owes_A, _, _, _, v_answered, _, _⟩
  simp only [AD1, BA1]
  revert v_back v_owes_A v_answered
  decide

theorem new_10_not_empty : ∃ x : Case, AD1 x ∧ BA1 x ∧ (¬ (x.answered = true)) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false⟩, by simp [AD1, BA1]⟩

/-- without ARI it fails -/
theorem new_10_without_ARI : ∃ x : Case, BA1 x ∧ (¬ (x.answered = true)) ∧ (¬ (x.owes_A = true)) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [BA1]⟩

/-- without BAU it fails -/
theorem new_10_without_BAU : ∃ x : Case, AD1 x ∧ (¬ (x.answered = true)) ∧ (¬ (x.owes_A = true)) :=
  ⟨⟨false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [AD1]⟩

/-- from ARI, HOB -/
theorem new_11 : ∀ x : Case, M2 x → M4 x → HH1 x → AD1 x → (¬ (x.owes_A = true)) → (¬ (x.hate = true)) := by
  intro ⟨_, _, v_hope, _, v_back, _, _, v_hate, v_love, _, _, _, v_owes_A, _, _, _, _, _, _⟩
  simp only [M2, M4, HH1, AD1]
  revert v_hope v_back v_hate v_love v_owes_A
  decide

theorem new_11_not_empty : ∃ x : Case, M2 x ∧ M4 x ∧ HH1 x ∧ AD1 x ∧ (¬ (x.owes_A = true)) :=
  ⟨⟨false, false, true, false, true, false, false, false, true, false, false, false, false, false, false, false, false, false, false⟩, by simp [M2, M4, HH1, AD1]⟩

/-- without ARI it fails -/
theorem new_11_without_ARI : ∃ x : Case, M2 x ∧ M4 x ∧ HH1 x ∧ (¬ (x.owes_A = true)) ∧ (¬ (¬ (x.hate = true))) :=
  ⟨⟨false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [M2, M4, HH1]⟩

/-- without HOB it fails -/
theorem new_11_without_HOB : ∃ x : Case, M2 x ∧ AD1 x ∧ (¬ (x.owes_A = true)) ∧ (¬ (¬ (x.hate = true))) :=
  ⟨⟨false, false, true, false, true, false, false, true, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [M2, AD1]⟩

/-- from ARI, HOB -/
theorem new_12 : ∀ x : Case, M2 x → HT3 x → AD1 x → (¬ (x.owes_A = true)) → (¬ (x.thrall = true)) := by
  intro ⟨_, v_ack, v_hope, _, v_back, _, _, _, _, v_thrall, _, _, v_owes_A, _, _, _, _, _, _⟩
  simp only [M2, HT3, AD1]
  revert v_ack v_hope v_back v_thrall v_owes_A
  decide

theorem new_12_not_empty : ∃ x : Case, M2 x ∧ HT3 x ∧ AD1 x ∧ (¬ (x.owes_A = true)) :=
  ⟨⟨false, false, true, false, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [M2, HT3, AD1]⟩

/-- without ARI it fails -/
theorem new_12_without_ARI : ∃ x : Case, M2 x ∧ HT3 x ∧ (¬ (x.owes_A = true)) ∧ (¬ (¬ (x.thrall = true))) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M2, HT3]⟩

/-- without HOB it fails -/
theorem new_12_without_HOB : ∃ x : Case, M2 x ∧ AD1 x ∧ (¬ (x.owes_A = true)) ∧ (¬ (¬ (x.thrall = true))) :=
  ⟨⟨false, false, true, false, true, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M2, AD1]⟩

/-- from ARI, BAU -/
theorem new_13 : ∀ x : Case, AD1 x → BP1 x → BA1 x → (¬ (x.owes_A = true)) → (¬ (x.power = true)) := by
  intro ⟨_, _, _, _, v_back, _, _, _, _, _, _, _, v_owes_A, _, _, _, v_answered, v_power, _⟩
  simp only [AD1, BP1, BA1]
  revert v_back v_owes_A v_answered v_power
  decide

theorem new_13_not_empty : ∃ x : Case, AD1 x ∧ BP1 x ∧ BA1 x ∧ (¬ (x.owes_A = true)) :=
  ⟨⟨false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false, true, false, false⟩, by simp [AD1, BP1, BA1]⟩

/-- without ARI it fails -/
theorem new_13_without_ARI : ∃ x : Case, BP1 x ∧ BA1 x ∧ (¬ (x.owes_A = true)) ∧ (¬ (¬ (x.power = true))) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false⟩, by simp [BP1, BA1]⟩

/-- without BAU it fails -/
theorem new_13_without_BAU : ∃ x : Case, AD1 x ∧ (¬ (x.owes_A = true)) ∧ (¬ (¬ (x.power = true))) :=
  ⟨⟨false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false, false, true, false⟩, by simp [AD1]⟩

/-- from BAU, HOB -/
theorem new_14 : ∀ x : Case, M2 x → M4 x → HH1 x → BP1 x → BA1 x → (x.hate = true) → (x.power = true) := by
  intro ⟨_, _, v_hope, _, v_back, _, _, v_hate, v_love, _, _, _, _, _, _, _, v_answered, v_power, _⟩
  simp only [M2, M4, HH1, BP1, BA1]
  revert v_hope v_back v_hate v_love v_answered v_power
  decide

theorem new_14_not_empty : ∃ x : Case, M2 x ∧ M4 x ∧ HH1 x ∧ BP1 x ∧ BA1 x ∧ (x.hate = true) :=
  ⟨⟨false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, true, false⟩, by simp [M2, M4, HH1, BP1, BA1]⟩

/-- without BAU it fails -/
theorem new_14_without_BAU : ∃ x : Case, M2 x ∧ M4 x ∧ HH1 x ∧ (x.hate = true) ∧ (¬ (x.power = true)) :=
  ⟨⟨false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [M2, M4, HH1]⟩

/-- without HOB it fails -/
theorem new_14_without_HOB : ∃ x : Case, M2 x ∧ BP1 x ∧ BA1 x ∧ (x.hate = true) ∧ (¬ (x.power = true)) :=
  ⟨⟨false, false, true, false, true, false, false, true, false, false, false, false, false, false, false, false, true, false, false⟩, by simp [M2, BP1, BA1]⟩

/-- from BAU, HOB -/
theorem new_15 : ∀ x : Case, M2 x → HT3 x → BP1 x → BA1 x → (x.thrall = true) → (x.power = true) := by
  intro ⟨_, v_ack, v_hope, _, v_back, _, _, _, _, v_thrall, _, _, _, _, _, _, v_answered, v_power, _⟩
  simp only [M2, HT3, BP1, BA1]
  revert v_ack v_hope v_back v_thrall v_answered v_power
  decide

theorem new_15_not_empty : ∃ x : Case, M2 x ∧ HT3 x ∧ BP1 x ∧ BA1 x ∧ (x.thrall = true) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, true, false⟩, by simp [M2, HT3, BP1, BA1]⟩

/-- without BAU it fails -/
theorem new_15_without_BAU : ∃ x : Case, M2 x ∧ HT3 x ∧ (x.thrall = true) ∧ (¬ (x.power = true)) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M2, HT3]⟩

/-- without HOB it fails -/
theorem new_15_without_HOB : ∃ x : Case, M2 x ∧ BP1 x ∧ BA1 x ∧ (x.thrall = true) ∧ (¬ (x.power = true)) :=
  ⟨⟨false, false, true, false, true, false, false, false, false, true, false, false, false, false, false, false, true, false, false⟩, by simp [M2, BP1, BA1]⟩

/-- from BAU, HOB -/
theorem new_16 : ∀ x : Case, M2 x → M4 x → HH1 x → BA1 x → (x.answered = true) → (¬ (x.hate = true)) := by
  intro ⟨_, _, v_hope, _, v_back, _, _, v_hate, v_love, _, _, _, _, _, _, _, v_answered, _, _⟩
  simp only [M2, M4, HH1, BA1]
  revert v_hope v_back v_hate v_love v_answered
  decide

theorem new_16_not_empty : ∃ x : Case, M2 x ∧ M4 x ∧ HH1 x ∧ BA1 x ∧ (x.answered = true) :=
  ⟨⟨false, false, true, false, true, false, false, false, true, false, false, false, false, false, false, false, true, false, false⟩, by simp [M2, M4, HH1, BA1]⟩

/-- without BAU it fails -/
theorem new_16_without_BAU : ∃ x : Case, M2 x ∧ M4 x ∧ HH1 x ∧ (x.answered = true) ∧ (¬ (¬ (x.hate = true))) :=
  ⟨⟨false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, true, false, false⟩, by simp [M2, M4, HH1]⟩

/-- without HOB it fails -/
theorem new_16_without_HOB : ∃ x : Case, M2 x ∧ BA1 x ∧ (x.answered = true) ∧ (¬ (¬ (x.hate = true))) :=
  ⟨⟨false, false, true, false, true, false, false, true, false, false, false, false, false, false, false, false, true, false, false⟩, by simp [M2, BA1]⟩

/-- from BAU, HOB -/
theorem new_17 : ∀ x : Case, M2 x → HT3 x → BA1 x → (x.answered = true) → (¬ (x.thrall = true)) := by
  intro ⟨_, v_ack, v_hope, _, v_back, _, _, _, _, v_thrall, _, _, _, _, _, _, v_answered, _, _⟩
  simp only [M2, HT3, BA1]
  revert v_ack v_hope v_back v_thrall v_answered
  decide

theorem new_17_not_empty : ∃ x : Case, M2 x ∧ HT3 x ∧ BA1 x ∧ (x.answered = true) :=
  ⟨⟨false, false, true, false, true, false, false, false, false, false, false, false, false, false, false, false, true, false, false⟩, by simp [M2, HT3, BA1]⟩

/-- without BAU it fails -/
theorem new_17_without_BAU : ∃ x : Case, M2 x ∧ HT3 x ∧ (x.answered = true) ∧ (¬ (¬ (x.thrall = true))) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, true, false, false⟩, by simp [M2, HT3]⟩

/-- without HOB it fails -/
theorem new_17_without_HOB : ∃ x : Case, M2 x ∧ BA1 x ∧ (x.answered = true) ∧ (¬ (¬ (x.thrall = true))) :=
  ⟨⟨false, false, true, false, true, false, false, false, false, true, false, false, false, false, false, false, true, false, false⟩, by simp [M2, BA1]⟩

/-- from ARI, HOB -/
theorem new_18 : ∀ x : Case, HH1 x → AG1 x → (((¬ (x.decent = true)) ∧ (x.thanks = true))) → (x.love = true) := by
  intro ⟨_, _, v_hope, v_thanks, _, _, _, _, v_love, _, _, _, _, v_decent, _, _, _, _, _⟩
  simp only [HH1, AG1]
  revert v_hope v_thanks v_love v_decent
  decide

theorem new_18_not_empty : ∃ x : Case, HH1 x ∧ AG1 x ∧ (((¬ (x.decent = true)) ∧ (x.thanks = true))) :=
  ⟨⟨false, false, true, true, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false⟩, by simp [HH1, AG1]⟩

/-- without ARI it fails -/
theorem new_18_without_ARI : ∃ x : Case, HH1 x ∧ (((¬ (x.decent = true)) ∧ (x.thanks = true))) ∧ (¬ (x.love = true)) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [HH1]⟩

/-- without HOB it fails -/
theorem new_18_without_HOB : ∃ x : Case, AG1 x ∧ (((¬ (x.decent = true)) ∧ (x.thanks = true))) ∧ (¬ (x.love = true)) :=
  ⟨⟨false, false, true, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [AG1]⟩

/-- from AQU, HOB -/
theorem new_19 : ∀ x : Case, HH1 x → QR2 x → (((¬ (x.repaid = true)) ∧ (x.thanks = true))) → (x.love = true) := by
  intro ⟨_, _, v_hope, v_thanks, _, _, _, _, v_love, _, _, _, _, _, v_repaid, _, _, _, _⟩
  simp only [HH1, QR2]
  revert v_hope v_thanks v_love v_repaid
  decide

theorem new_19_not_empty : ∃ x : Case, HH1 x ∧ QR2 x ∧ (((¬ (x.repaid = true)) ∧ (x.thanks = true))) :=
  ⟨⟨false, false, true, true, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false⟩, by simp [HH1, QR2]⟩

/-- without AQU it fails -/
theorem new_19_without_AQU : ∃ x : Case, HH1 x ∧ (((¬ (x.repaid = true)) ∧ (x.thanks = true))) ∧ (¬ (x.love = true)) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [HH1]⟩

/-- without HOB it fails -/
theorem new_19_without_HOB : ∃ x : Case, QR2 x ∧ (((¬ (x.repaid = true)) ∧ (x.thanks = true))) ∧ (¬ (x.love = true)) :=
  ⟨⟨false, false, true, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [QR2]⟩

/-- from AQU, HOB -/
theorem new_20 : ∀ x : Case, HH1 x → QR2 x → QD3 x → (((¬ (x.owes_Q = true)) ∧ (x.thanks = true))) → (x.love = true) := by
  intro ⟨_, _, v_hope, v_thanks, _, _, _, _, v_love, _, _, _, _, _, v_repaid, v_owes_Q, _, _, _⟩
  simp only [HH1, QR2, QD3]
  revert v_hope v_thanks v_love v_repaid v_owes_Q
  decide

theorem new_20_not_empty : ∃ x : Case, HH1 x ∧ QR2 x ∧ QD3 x ∧ (((¬ (x.owes_Q = true)) ∧ (x.thanks = true))) :=
  ⟨⟨false, false, true, true, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false⟩, by simp [HH1, QR2, QD3]⟩

/-- without AQU it fails -/
theorem new_20_without_AQU : ∃ x : Case, HH1 x ∧ (((¬ (x.owes_Q = true)) ∧ (x.thanks = true))) ∧ (¬ (x.love = true)) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [HH1]⟩

/-- without HOB it fails -/
theorem new_20_without_HOB : ∃ x : Case, QR2 x ∧ QD3 x ∧ (((¬ (x.owes_Q = true)) ∧ (x.thanks = true))) ∧ (¬ (x.love = true)) :=
  ⟨⟨false, false, true, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [QR2, QD3]⟩

/-- from ARI, HOB -/
theorem new_21 : ∀ x : Case, M4 x → HH1 x → AG1 x → (((¬ (x.decent = true)) ∧ (x.thanks = true))) → (¬ (x.hate = true)) := by
  intro ⟨_, _, v_hope, v_thanks, _, _, _, v_hate, v_love, _, _, _, _, v_decent, _, _, _, _, _⟩
  simp only [M4, HH1, AG1]
  revert v_hope v_thanks v_hate v_love v_decent
  decide

theorem new_21_not_empty : ∃ x : Case, M4 x ∧ HH1 x ∧ AG1 x ∧ (((¬ (x.decent = true)) ∧ (x.thanks = true))) :=
  ⟨⟨false, false, true, true, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false⟩, by simp [M4, HH1, AG1]⟩

/-- without ARI it fails -/
theorem new_21_without_ARI : ∃ x : Case, M4 x ∧ HH1 x ∧ (((¬ (x.decent = true)) ∧ (x.thanks = true))) ∧ (¬ (¬ (x.hate = true))) :=
  ⟨⟨false, false, false, true, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [M4, HH1]⟩

/-- without HOB it fails -/
theorem new_21_without_HOB : ∃ x : Case, AG1 x ∧ (((¬ (x.decent = true)) ∧ (x.thanks = true))) ∧ (¬ (¬ (x.hate = true))) :=
  ⟨⟨false, false, true, true, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [AG1]⟩

/-- from ARI, HOB -/
theorem new_22 : ∀ x : Case, HT3 x → AG1 x → (((¬ (x.decent = true)) ∧ (x.thanks = true))) → (¬ (x.thrall = true)) := by
  intro ⟨_, v_ack, v_hope, v_thanks, _, _, _, _, _, v_thrall, _, _, _, v_decent, _, _, _, _, _⟩
  simp only [HT3, AG1]
  revert v_ack v_hope v_thanks v_thrall v_decent
  decide

theorem new_22_not_empty : ∃ x : Case, HT3 x ∧ AG1 x ∧ (((¬ (x.decent = true)) ∧ (x.thanks = true))) :=
  ⟨⟨false, false, true, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [HT3, AG1]⟩

/-- without ARI it fails -/
theorem new_22_without_ARI : ∃ x : Case, HT3 x ∧ (((¬ (x.decent = true)) ∧ (x.thanks = true))) ∧ (¬ (¬ (x.thrall = true))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [HT3]⟩

/-- without HOB it fails -/
theorem new_22_without_HOB : ∃ x : Case, AG1 x ∧ (((¬ (x.decent = true)) ∧ (x.thanks = true))) ∧ (¬ (¬ (x.thrall = true))) :=
  ⟨⟨false, false, true, true, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [AG1]⟩

/-- from AQU, HOB -/
theorem new_23 : ∀ x : Case, M4 x → HH1 x → QR2 x → (((¬ (x.repaid = true)) ∧ (x.thanks = true))) → (¬ (x.hate = true)) := by
  intro ⟨_, _, v_hope, v_thanks, _, _, _, v_hate, v_love, _, _, _, _, _, v_repaid, _, _, _, _⟩
  simp only [M4, HH1, QR2]
  revert v_hope v_thanks v_hate v_love v_repaid
  decide

theorem new_23_not_empty : ∃ x : Case, M4 x ∧ HH1 x ∧ QR2 x ∧ (((¬ (x.repaid = true)) ∧ (x.thanks = true))) :=
  ⟨⟨false, false, true, true, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false⟩, by simp [M4, HH1, QR2]⟩

/-- without AQU it fails -/
theorem new_23_without_AQU : ∃ x : Case, M4 x ∧ HH1 x ∧ (((¬ (x.repaid = true)) ∧ (x.thanks = true))) ∧ (¬ (¬ (x.hate = true))) :=
  ⟨⟨false, false, false, true, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [M4, HH1]⟩

/-- without HOB it fails -/
theorem new_23_without_HOB : ∃ x : Case, QR2 x ∧ (((¬ (x.repaid = true)) ∧ (x.thanks = true))) ∧ (¬ (¬ (x.hate = true))) :=
  ⟨⟨false, false, true, true, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [QR2]⟩

/-- from AQU, HOB -/
theorem new_24 : ∀ x : Case, HT3 x → QR2 x → (((¬ (x.repaid = true)) ∧ (x.thanks = true))) → (¬ (x.thrall = true)) := by
  intro ⟨_, v_ack, v_hope, v_thanks, _, _, _, _, _, v_thrall, _, _, _, _, v_repaid, _, _, _, _⟩
  simp only [HT3, QR2]
  revert v_ack v_hope v_thanks v_thrall v_repaid
  decide

theorem new_24_not_empty : ∃ x : Case, HT3 x ∧ QR2 x ∧ (((¬ (x.repaid = true)) ∧ (x.thanks = true))) :=
  ⟨⟨false, false, true, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [HT3, QR2]⟩

/-- without AQU it fails -/
theorem new_24_without_AQU : ∃ x : Case, HT3 x ∧ (((¬ (x.repaid = true)) ∧ (x.thanks = true))) ∧ (¬ (¬ (x.thrall = true))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [HT3]⟩

/-- without HOB it fails -/
theorem new_24_without_HOB : ∃ x : Case, QR2 x ∧ (((¬ (x.repaid = true)) ∧ (x.thanks = true))) ∧ (¬ (¬ (x.thrall = true))) :=
  ⟨⟨false, false, true, true, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [QR2]⟩

/-- from AQU, HOB -/
theorem new_25 : ∀ x : Case, M4 x → HH1 x → QR2 x → QD3 x → (((¬ (x.owes_Q = true)) ∧ (x.thanks = true))) → (¬ (x.hate = true)) := by
  intro ⟨_, _, v_hope, v_thanks, _, _, _, v_hate, v_love, _, _, _, _, _, v_repaid, v_owes_Q, _, _, _⟩
  simp only [M4, HH1, QR2, QD3]
  revert v_hope v_thanks v_hate v_love v_repaid v_owes_Q
  decide

theorem new_25_not_empty : ∃ x : Case, M4 x ∧ HH1 x ∧ QR2 x ∧ QD3 x ∧ (((¬ (x.owes_Q = true)) ∧ (x.thanks = true))) :=
  ⟨⟨false, false, true, true, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false⟩, by simp [M4, HH1, QR2, QD3]⟩

/-- without AQU it fails -/
theorem new_25_without_AQU : ∃ x : Case, M4 x ∧ HH1 x ∧ (((¬ (x.owes_Q = true)) ∧ (x.thanks = true))) ∧ (¬ (¬ (x.hate = true))) :=
  ⟨⟨false, false, false, true, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [M4, HH1]⟩

/-- without HOB it fails -/
theorem new_25_without_HOB : ∃ x : Case, QR2 x ∧ QD3 x ∧ (((¬ (x.owes_Q = true)) ∧ (x.thanks = true))) ∧ (¬ (¬ (x.hate = true))) :=
  ⟨⟨false, false, true, true, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [QR2, QD3]⟩

/-- from AQU, HOB -/
theorem new_26 : ∀ x : Case, HT3 x → QR2 x → QD3 x → (((¬ (x.owes_Q = true)) ∧ (x.thanks = true))) → (¬ (x.thrall = true)) := by
  intro ⟨_, v_ack, v_hope, v_thanks, _, _, _, _, _, v_thrall, _, _, _, _, v_repaid, v_owes_Q, _, _, _⟩
  simp only [HT3, QR2, QD3]
  revert v_ack v_hope v_thanks v_thrall v_repaid v_owes_Q
  decide

theorem new_26_not_empty : ∃ x : Case, HT3 x ∧ QR2 x ∧ QD3 x ∧ (((¬ (x.owes_Q = true)) ∧ (x.thanks = true))) :=
  ⟨⟨false, false, true, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [HT3, QR2, QD3]⟩

/-- without AQU it fails -/
theorem new_26_without_AQU : ∃ x : Case, HT3 x ∧ (((¬ (x.owes_Q = true)) ∧ (x.thanks = true))) ∧ (¬ (¬ (x.thrall = true))) :=
  ⟨⟨false, false, false, true, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [HT3]⟩

/-- without HOB it fails -/
theorem new_26_without_HOB : ∃ x : Case, QR2 x ∧ QD3 x ∧ (((¬ (x.owes_Q = true)) ∧ (x.thanks = true))) ∧ (¬ (¬ (x.thrall = true))) :=
  ⟨⟨false, false, true, true, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [QR2, QD3]⟩

end Readings
