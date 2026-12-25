/- Written by readings-bench from readings.json. Do not edit. -/
set_option synthInstance.maxHeartbeats 0
set_option synthInstance.maxSize 4096
set_option maxRecDepth 100000
set_option maxHeartbeats 0
namespace Readings

/-- one deed, by which one person (the doer) knowingly does good or ill to another person (the other), looked at after the other has answered or failed to answer -/
structure Case where
  /-- the deed is a benefit; if not, it is an injury -/
  good : Bool
  /-- the two regard each other as equals before the deed -/
  equal : Bool
  /-- the other has answered in the same kind and at least as much: good for good, ill for ill -/
  like : Bool
  /-- the other has answered in the same kind and with more than was done to him -/
  more : Bool
  /-- the other has answered in the contrary kind: ill for good, good for ill -/
  contrary : Bool
  /-- whoever of the two owes something is able to make it up -/
  able : Bool
  /-- whoever of the two owes something acknowledges it: thanks for a benefit, repentance for an injury -/
  owns_up : Bool
  /-- the doer still owes the other something for this deed -/
  doer_owes : Bool
  /-- the other still owes the doer something for this deed -/
  other_owes : Bool
  /-- through the deed the doer stands below the other -/
  doer_low : Bool
  /-- through the deed the other stands below the doer -/
  other_low : Bool
  /-- the doer hates the other because of the deed -/
  doer_hates : Bool
  /-- the other hates the doer because of the deed -/
  other_hates : Bool
  /-- the doer loves the other because of the deed -/
  doer_loves : Bool
  /-- the other loves the doer because of the deed -/
  other_loves : Bool
  /-- the other ought to answer in the same kind: good for good, ill for ill -/
  ought : Bool
  /-- what is owed for the deed may be taken by force, by the one to whom it is owed or by a judge -/
  force : Bool
  /-- the account between the two is closed: nothing remains to be done or suffered for the deed -/
  settled : Bool
  /-- the two live among men who compare themselves with one another (Rousseau: not in the state of nature) -/
  society : Bool
  /-- before the deed the other already stands above the doer, by rank, strength or greatness of mind -/
  above : Bool

/-- who answers with more answers with at least as much -/
def M1 (x : Case) : Prop := ((x.more = true) → (x.like = true))
/-- the same kind is not the contrary kind -/
def M2 (x : Case) : Prop := ¬ (((x.like = true) ∧ (x.contrary = true)))
/-- one does not both love and hate the same man for the same deed -/
def M3 (x : Case) : Prop := ((¬ (((x.other_loves = true) ∧ (x.other_hates = true)))) ∧ (¬ (((x.doer_loves = true) ∧ (x.doer_hates = true)))))
/-- not both below the other -/
def M4 (x : Case) : Prop := ¬ (((x.doer_low = true) ∧ (x.other_low = true)))
/-- in a closed account nobody owes -/
def M5 (x : Case) : Prop := ((x.settled = true) → (((¬ (x.doer_owes = true)) ∧ (¬ (x.other_owes = true)))))
/-- A benefit from an equal, too great to be requited, makes the receiver secretly hate the giver -/
def HOB_1 (x : Case) : Prop := ((((((x.good = true) ∧ (x.equal = true))) ∧ (¬ (x.able = true)))) → (x.other_hates = true))
/-- A benefit from an equal, too great to be requited, makes the receiver secretly hate the giver ['counterfiet love' says also that there is no real love] -/
def HOB_1b (x : Case) : Prop := ((((((x.good = true) ∧ (x.equal = true))) ∧ (¬ (x.able = true)))) → (((x.other_hates = true) ∧ (¬ (x.other_loves = true)))))
/-- Benefits oblige, and to be obliged is to be in bondage -/
def HOB_2 (x : Case) : Prop := ((((x.good = true) → (x.other_owes = true))) ∧ (((((x.good = true) ∧ (x.other_owes = true))) → (x.other_low = true))))
/-- Benefits oblige, and to be obliged is to be in bondage [the debt lasts only until the benefit is returned] -/
def HOB_2b (x : Case) : Prop := ((((((x.good = true) ∧ (¬ (x.like = true)))) → (x.other_owes = true))) ∧ (((((x.good = true) ∧ (x.other_owes = true))) → (x.other_low = true))))
/-- Benefits oblige, and to be obliged is to be in bondage ['which is to ones equall, hateful': the hatefulness of the bondage passes to the benefactor, as in HOB_1] -/
def HOB_2c (x : Case) : Prop := ((((((x.good = true) → (x.other_owes = true))) ∧ (((((x.good = true) ∧ (x.other_owes = true))) → (x.other_low = true))))) ∧ (((((((x.good = true) ∧ (x.equal = true))) ∧ (x.other_owes = true))) → (x.other_hates = true))))
/-- Benefits from an acknowledged superior make the receiver love him -/
def HOB_3 (x : Case) : Prop := ((((x.good = true) ∧ (¬ (x.equal = true)))) → (x.other_loves = true))
/-- Benefits from an acknowledged superior make the receiver love him ['the obligation is no new depession': the receiver was already below, so the deed does not lower him] -/
def HOB_3b (x : Case) : Prop := ((((x.good = true) ∧ (¬ (x.equal = true)))) → (((x.other_loves = true) ∧ (¬ (x.other_low = true)))))
/-- Cheerful acceptance of a benefit from a superior already counts as the return -/
def HOB_4 (x : Case) : Prop := ((((((x.good = true) ∧ (¬ (x.equal = true)))) ∧ (x.owns_up = true))) → (¬ (x.other_owes = true)))
/-- Cheerful acceptance of a benefit from a superior already counts as the return [the clause itself speaks of 'the obliger' in general, not only of a superior] -/
def HOB_4b (x : Case) : Prop := ((((x.good = true) ∧ (x.owns_up = true))) → (¬ (x.other_owes = true)))
/-- Cheerful acceptance of a benefit from a superior already counts as the return [what is taken for retribution closes the account] -/
def HOB_4c (x : Case) : Prop := ((((((x.good = true) ∧ (¬ (x.equal = true)))) ∧ (x.owns_up = true))) → (x.settled = true))
/-- A benefit that one can hope to requite makes the receiver love the giver, equal or not -/
def HOB_5 (x : Case) : Prop := ((((x.good = true) ∧ (x.able = true))) → (x.other_loves = true))
/-- Whoever has done a hurt he cannot or will not make good comes to hate the man he hurt -/
def HOB_6 (x : Case) : Prop := ((((¬ (x.good = true)) ∧ (((¬ (x.able = true)) ∨ (¬ (x.owns_up = true)))))) → (x.doer_hates = true))
/-- Whoever has done a hurt he cannot or will not make good comes to hate the man he hurt [if unwillingness to expiate is not the same as failing to acknowledge, only the first half can be expressed] -/
def HOB_6b (x : Case) : Prop := ((((¬ (x.good = true)) ∧ (¬ (x.able = true)))) → (x.doer_hates = true))
/-- Fourth law of nature: whoever receives a free benefit must see that the giver does not regret it -/
def HOB_7 (x : Case) : Prop := ((x.good = true) → (x.ought = true))
/-- Fourth law of nature: whoever receives a free benefit must see that the giver does not regret it [an endeavour binds only as far as one is able (cf. 5280: 'to more no man can be obliged')] -/
def HOB_7b (x : Case) : Prop := ((((x.good = true) ∧ (x.able = true))) → (x.ought = true))
/-- Sixth law of nature: whoever repents and asks for it ought to be pardoned -/
def HOB_9 (x : Case) : Prop := ((((¬ (x.good = true)) ∧ (x.owns_up = true))) → (¬ (x.ought = true)))
/-- Sixth law of nature: whoever repents and asks for it ought to be pardoned [pardon 'is nothing but granting of Peace' (5665): once given it closes the account; but the text says it ought to be given, not that it is] -/
def HOB_9b (x : Case) : Prop := ((((¬ (x.good = true)) ∧ (x.owns_up = true))) → (x.settled = true))
/-- Most men would rather risk their life than leave a sign of hatred or contempt unavenged -/
def HOB_11 (x : Case) : Prop := ((¬ (x.good = true)) → (x.like = true))
/-- A payment imposed by law satisfies the injured man and ends his complaint -/
def HOB_13 (x : Case) : Prop := ((((((¬ (x.good = true)) ∧ (x.force = true))) ∧ (¬ (x.doer_owes = true)))) → (x.settled = true))
/-- A payment imposed by law satisfies the injured man and ends his complaint [satisfaction ends the complaint however it was obtained] -/
def HOB_13b (x : Case) : Prop := ((((¬ (x.good = true)) ∧ (¬ (x.doer_owes = true)))) → (x.settled = true))
/-- Whoever has received a kindness stands below whoever did it -/
def ARI_1 (x : Case) : Prop := ((x.good = true) → (x.other_low = true))
/-- Whoever has received a kindness stands below whoever did it [the first quotation says that overpayment puts the first giver in the place of the party benefited, so the law holds only until then] -/
def ARI_1b (x : Case) : Prop := ((((x.good = true) ∧ (¬ (x.more = true)))) → (x.other_low = true))
/-- Overpaying a kindness puts the first giver under obligation and in the lower place -/
def ARI_2 (x : Case) : Prop := ((((x.good = true) ∧ (x.more = true))) → (((x.doer_owes = true) ∧ (x.doer_low = true))))
/-- To put up with an insult, or not to be able to return evil, is the condition of a slave -/
def ARI_3 (x : Case) : Prop := ((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) → (x.other_low = true))
/-- To put up with an insult, or not to be able to return evil, is the condition of a slave [unless he already stands above the doer] -/
def ARI_3x (x : Case) : Prop := ((((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) → (x.other_low = true))
/-- To put up with an insult, or not to be able to return evil, is the condition of a slave [the first passage blames whoever has 'no tendency to avenge himself' (3866): one ought to answer] -/
def ARI_3b (x : Case) : Prop := ((¬ (x.good = true)) → (x.ought = true))
/-- A kindness ought to be returned, and then one should begin a new one -/
def ARI_5 (x : Case) : Prop := ((x.good = true) → (x.ought = true))
/-- For an injury the judge takes the doer's gain from him by penalty and so restores equality -/
def ARI_6 (x : Case) : Prop := ((¬ (x.good = true)) → (((x.doer_owes = true) ∧ (x.force = true))))
/-- For an injury the judge takes the doer's gain from him by penalty and so restores equality [if the 'gain' of the injurer is not a debt to the injured] -/
def ARI_6b (x : Case) : Prop := ((¬ (x.good = true)) → (x.force = true))
/-- For an injury the judge takes the doer's gain from him by penalty and so restores equality [reading 'treats the men as previously equal' as a condition] -/
def ARI_6c (x : Case) : Prop := ((((¬ (x.good = true)) ∧ (x.equal = true))) → (((x.doer_owes = true) ∧ (x.force = true))))
/-- Revenge ends the anger of the bitter-tempered; without it the anger stays -/
def ARI_8 (x : Case) : Prop := ((((((¬ (x.good = true)) ∧ (x.like = true))) → (¬ (x.other_hates = true)))) ∧ (((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) → (x.other_hates = true))))
/-- Whoever is able ought to repay a kindness; from one who is not able not even the giver expects it -/
def ARI_9 (x : Case) : Prop := ((((((x.good = true) ∧ (x.able = true))) → (x.ought = true))) ∧ (((((x.good = true) ∧ (¬ (x.able = true)))) → (¬ (x.ought = true)))))
/-- Whoever is able ought to repay a kindness; from one who is not able not even the giver expects it [that the giver would not expect it does not strictly say that there is no duty] -/
def ARI_9b (x : Case) : Prop := ((((x.good = true) ∧ (x.able = true))) → (x.ought = true))
/-- Whoever cannot fully requite a benefit remains a debtor for ever (son and father) -/
def ARI_10 (x : Case) : Prop := ((((x.good = true) ∧ (¬ (x.able = true)))) → (x.other_owes = true))
/-- Whoever cannot fully requite a benefit remains a debtor for ever (son and father) [the chapter is about friendships between unequals] -/
def ARI_10b (x : Case) : Prop := ((((((x.good = true) ∧ (¬ (x.equal = true)))) ∧ (¬ (x.able = true)))) → (x.other_owes = true))
/-- Benefactors love those they have benefited, even if these can never be of use to them -/
def ARI_11 (x : Case) : Prop := ((x.good = true) → (x.doer_loves = true))
/-- Nobody is annoyed with a man who loves him and does him kindnesses -/
def ARI_13 (x : Case) : Prop := ((x.good = true) → (¬ (x.other_hates = true)))
/-- Nobody is annoyed with a man who loves him and does him kindnesses ['one who entertains for him the sentiment of Friendship' as a further condition; the atom means love because of the deed, the text means love before it] -/
def ARI_13b (x : Case) : Prop := ((((x.good = true) ∧ (x.doer_loves = true))) → (¬ (x.other_hates = true)))
/-- Whoever is injured out of hatred will at once try to pay it back in kind -/
def SPI_1 (x : Case) : Prop := ((((¬ (x.good = true)) ∧ (x.doer_hates = true))) → (x.like = true))
/-- Whoever is injured out of hatred will at once try to pay it back in kind [if the motive cannot be rendered by doer_hates] -/
def SPI_1b (x : Case) : Prop := ((¬ (x.good = true)) → (x.like = true))
/-- Whoever is hated and harmed without having given cause hates in return -/
def SPI_2 (x : Case) : Prop := ((((¬ (x.good = true)) ∧ (x.doer_hates = true))) → (x.other_hates = true))
/-- Whoever is hated and harmed without having given cause hates in return [hatred is pain with the idea of its cause (4500), so any conceived injury would do] -/
def SPI_2b (x : Case) : Prop := ((¬ (x.good = true)) → (x.other_hates = true))
/-- Whoever is loved and benefited without having given cause loves in return (gratitude) -/
def SPI_3 (x : Case) : Prop := ((((x.good = true) ∧ (x.doer_loves = true))) → (x.other_loves = true))
/-- Whoever is loved and benefited without having given cause loves in return (gratitude) [the love of the doer is his motive, not an effect of the deed] -/
def SPI_3b (x : Case) : Prop := ((x.good = true) → (x.other_loves = true))
/-- Men are quicker to return injuries than benefits -/
def SPI_4 (x : Case) : Prop := ((((¬ (x.good = true)) → (x.like = true))) ∧ (((x.good = true) → (¬ (x.like = true)))))
/-- Men are quicker to return injuries than benefits [only the half on injuries is said outright] -/
def SPI_4b (x : Case) : Prop := ((¬ (x.good = true)) → (x.like = true))
/-- Whoever goes on hating a man who loves him will do him ill for his love (cruelty) -/
def SPI_5 (x : Case) : Prop := ((((x.good = true) ∧ (x.other_hates = true))) → (x.contrary = true))
/-- Hatred grows when it is returned and can be destroyed by love -/
def SPI_7 (x : Case) : Prop := ((((((¬ (x.good = true)) ∧ (x.like = true))) → (x.doer_hates = true))) ∧ (((((¬ (x.good = true)) ∧ (x.contrary = true))) → (¬ (x.doer_hates = true)))))
/-- An injurer whose hatred is wholly overcome by love comes to love the one he injured -/
def SPI_8 (x : Case) : Prop := ((((((¬ (x.good = true)) ∧ (x.contrary = true))) ∧ (¬ (x.doer_hates = true)))) → (x.doer_loves = true))
/-- Rule of reason: do not answer hatred with hatred, but with love -/
def SPI_9 (x : Case) : Prop := ((¬ (x.good = true)) → (¬ (x.ought = true)))
/-- Rule of reason: do not answer hatred with hatred, but with love [as a description of the man guided by reason, who 'endeavours, as far as possible' to give love for hatred] -/
def SPI_9b (x : Case) : Prop := ((¬ (x.good = true)) → (x.contrary = true))
/-- By natural right each may avenge wrongs done to him; in society the state holds this right -/
def SPI_11 (x : Case) : Prop := ((¬ (x.good = true)) → (x.force = true))
/-- By natural right each may avenge wrongs done to him; in society the state holds this right [if what is taken by avenging is something owed] -/
def SPI_11b (x : Case) : Prop := ((¬ (x.good = true)) → (((x.doer_owes = true) ∧ (x.force = true))))
/-- Favours one has had to accept must be repaid in kind -/
def SPI_12 (x : Case) : Prop := ((x.good = true) → (x.ought = true))
/-- Whoever often does good and sees it succeed comes to love those he has benefited -/
def KAN_1 (x : Case) : Prop := ((x.good = true) → (x.doer_loves = true))
/-- whoever has received a benefit ought to repay it -/
def AQU_1 (x : Case) : Prop := ((x.good = true) → (x.ought = true))
/-- whoever has received a benefit ought to repay it [the second half says that he "owes" the benefactor honor and reverence, and assistance only if the benefactor needs it] -/
def AQU_1b (x : Case) : Prop := ((x.good = true) → (((x.ought = true) ∧ (x.other_owes = true))))
/-- as long as he has not given back more than he received, the receiver has not done what gratitude asks -/
def AQU_2 (x : Case) : Prop := ((((((x.good = true) ∧ (x.able = true))) ∧ (¬ (x.more = true)))) → (x.other_owes = true))
/-- as long as he has not given back more than he received, the receiver has not done what gratitude asks [if "as far as possible" is taken as limiting only the inclination and not the obligation] -/
def AQU_2b (x : Case) : Prop := ((((x.good = true) ∧ (¬ (x.more = true)))) → (x.other_owes = true))
/-- the debt of gratitude is not used up by paying it -/
def AQU_3 (x : Case) : Prop := ((((x.good = true) ∧ (x.like = true))) → (((x.other_owes = true) ∧ (¬ (x.settled = true)))))
/-- the debt of gratitude is not used up by paying it ["has no limit" read of the obligation at every time, repaid or not] -/
def AQU_3b (x : Case) : Prop := ((x.good = true) → (¬ (x.settled = true)))
/-- who cannot repay but has the will to repay has paid the debt of gratitude -/
def AQU_5 (x : Case) : Prop := ((((((x.good = true) ∧ (¬ (x.able = true)))) ∧ (x.owns_up = true))) → (¬ (x.other_owes = true)))
/-- who cannot repay but has the will to repay has paid the debt of gratitude [the first sentence stresses the other side: inability alone excuses nobody] -/
def AQU_5b (x : Case) : Prop := ((((((x.good = true) ∧ (¬ (x.able = true)))) ∧ (¬ (x.owns_up = true)))) → (x.other_owes = true))
/-- who cannot repay but has the will to repay has paid the debt of gratitude [the first sentence gives the reason without the condition of inability: "the mere will suffices"] -/
def AQU_5c (x : Case) : Prop := ((((x.good = true) ∧ (x.owns_up = true))) → (¬ (x.other_owes = true)))
/-- the benefactor loves the one he has benefited -/
def AQU_6 (x : Case) : Prop := ((x.good = true) → (x.doer_loves = true))
/-- the benefactor loves the one he has benefited ["more" compares the benefactor's love with a love on the side of the receiver; cf. "It is some thing in the benefactor that incites the recipient to love him" (13457)] -/
def AQU_6b (x : Case) : Prop := ((x.good = true) → (((x.doer_loves = true) ∧ (x.other_loves = true))))
/-- who has taken something unjustly or struck another is bound to make it up -/
def AQU_7 (x : Case) : Prop := ((¬ (x.good = true)) → (x.doer_owes = true))
/-- who has taken something unjustly or struck another is bound to make it up [elsewhere he who is "altogether unable" to restore is "altogether excused", though bound to ask for a remission or respite (28476-28481)] -/
def AQU_7b (x : Case) : Prop := ((((¬ (x.good = true)) ∧ (x.able = true))) → (x.doer_owes = true))
/-- justice requires that the injurer suffer the like, by sentence of the judge -/
def AQU_8 (x : Case) : Prop := ((¬ (x.good = true)) → (((x.doer_owes = true) ∧ (x.force = true))))
/-- justice requires that the injurer suffer the like, by sentence of the judge [if the suffering of punishment is not counted as something "owed" to the injured person] -/
def AQU_8b (x : Case) : Prop := ((¬ (x.good = true)) → (x.force = true))
/-- suffering punishment restores the equality that the injury disturbed -/
def AQU_9 (x : Case) : Prop := ((((¬ (x.good = true)) ∧ (x.like = true))) → (x.settled = true))
/-- suffering punishment restores the equality that the injury disturbed [the sentence can be read as naming punishment as the means by which equality is restored] -/
def AQU_9b (x : Case) : Prop := ((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) → (¬ (x.settled = true)))
/-- an injury gives the injured no right to do ill in his turn -/
def AQU_10 (x : Case) : Prop := ((¬ (x.good = true)) → (¬ (x.ought = true)))
/-- an injury gives the injured no right to do ill in his turn [the first sentence also denies the excuse for hating one that hates; but this is a "should not", not a statement of fact] -/
def AQU_10b (x : Case) : Prop := ((¬ (x.good = true)) → (((¬ (x.ought = true)) ∧ (¬ (x.other_hates = true)))))
/-- an offence against oneself is to be forgiven when the offender repents -/
def AQU_12 (x : Case) : Prop := ((((¬ (x.good = true)) ∧ (x.owns_up = true))) → (((¬ (x.ought = true)) ∧ (x.settled = true))))
/-- an offence against oneself is to be forgiven when the offender repents ["always forgive such offenses" taken by itself, without the repentance] -/
def AQU_12b (x : Case) : Prop := ((¬ (x.good = true)) → (¬ (x.ought = true)))
/-- an offence against oneself is to be forgiven when the offender repents [if forgiving is not taken to close the account (restitution may remain due)] -/
def AQU_12c (x : Case) : Prop := ((((¬ (x.good = true)) ∧ (x.owns_up = true))) → (¬ (x.ought = true)))
/-- lasting anger over an injury grows into hatred -/
def AQU_14 (x : Case) : Prop := ((¬ (x.good = true)) → (x.other_hates = true))
/-- lasting anger over an injury grows into hatred ["through the continuance of anger" may imply that vengeance has not been taken] -/
def AQU_14b (x : Case) : Prop := ((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) → (x.other_hates = true))
/-- until we have ourselves repaid the benefactor we feel loaded with a debt -/
def SMI_1 (x : Case) : Prop := ((((x.good = true) ∧ (¬ (x.like = true)))) → (x.other_owes = true))
/-- until we have ourselves repaid the benefactor we feel loaded with a debt [the sentence speaks of feeling loaded, that is, of the account being felt as open] -/
def SMI_1b (x : Case) : Prop := ((((x.good = true) ∧ (¬ (x.like = true)))) → (¬ (x.settled = true)))
/-- gratitude ought to be shown but may not be enforced -/
def SMI_2 (x : Case) : Prop := ((x.good = true) → (((x.ought = true) ∧ (¬ (x.force = true)))))
/-- gratitude ought to be shown but may not be enforced [a little later the ban on extorting kindness is stated "among equals" (4129-4131)] -/
def SMI_2b (x : Case) : Prop := ((((x.good = true) ∧ (x.equal = true))) → (¬ (x.force = true)))
/-- gratitude ought to be shown but may not be enforced [the case in view is the man who does not recompense his benefactor "when he has it in his power"] -/
def SMI_2c (x : Case) : Prop := ((((((x.good = true) ∧ (x.able = true))) ∧ (¬ (x.like = true)))) → (¬ (x.force = true)))
/-- among equals the injured may exact punishment for the injury -/
def SMI_3 (x : Case) : Prop := ((((¬ (x.good = true)) ∧ (x.equal = true))) → (x.force = true))
/-- among equals the injured may exact punishment for the injury [the following pages speak of justice as what "may be extorted by force" without the condition of equality (4071-4075)] -/
def SMI_3b (x : Case) : Prop := ((¬ (x.good = true)) → (x.force = true))
/-- what a man has done, good or ill, should be done to him -/
def SMI_5 (x : Case) : Prop := ((((x.good = true) → (x.ought = true))) ∧ (((¬ (x.good = true)) → (x.ought = true))))
/-- what a man has done, good or ill, should be done to him [the second sentence speaks of making the violator feel the evil and over-awing him, which is the work of force] -/
def SMI_5b (x : Case) : Prop := ((((x.good = true) → (x.ought = true))) ∧ (((¬ (x.good = true)) → (((x.ought = true) ∧ (x.force = true))))))
/-- revenge is not satisfied unless the offender both suffers in his turn and repents of this very deed -/
def SMI_6 (x : Case) : Prop := ((((¬ (x.good = true)) ∧ (x.settled = true))) → (((x.like = true) ∧ (x.owns_up = true))))
/-- revenge is not satisfied unless the offender both suffers in his turn and repents of this very deed [the second passage makes the acknowledgement "the principal end" and the pain secondary (5049-5055)] -/
def SMI_6b (x : Case) : Prop := ((((¬ (x.good = true)) ∧ (x.owns_up = true))) → (x.settled = true))
/-- who submits to insults without repelling or revenging them becomes contemptible -/
def SMI_7 (x : Case) : Prop := ((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) → (x.other_low = true))
/-- who submits to insults without repelling or revenging them becomes contemptible [unless he already stands above the doer] -/
def SMI_7x (x : Case) : Prop := ((((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) → (x.other_low = true))
/-- who submits to insults without repelling or revenging them becomes contemptible [the bystanders "desire to see this insolence resented, and resented by the person who suffers from it" (1814-1816)] -/
def SMI_7b (x : Case) : Prop := ((¬ (x.good = true)) → (x.ought = true))
/-- a return made only from duty, without affection, leaves the benefactor unsatisfied -/
def SMI_10 (x : Case) : Prop := ((((((x.good = true) ∧ (x.like = true))) ∧ (¬ (x.other_loves = true)))) → (¬ (x.settled = true)))
/-- a return made only from duty, without affection, leaves the benefactor unsatisfied ["ill requited" taken as: something is still due to him] -/
def SMI_10b (x : Case) : Prop := ((((((x.good = true) ∧ (x.like = true))) ∧ (¬ (x.other_loves = true)))) → (x.other_owes = true))
/-- a benefit from proper motives naturally draws love and gratitude -/
def SMI_11 (x : Case) : Prop := ((x.good = true) → (x.other_loves = true))
/-- all doing good gives the doer a small superiority -/
def NIE_4 (x : Case) : Prop := ((x.good = true) → (x.other_low = true))
/-- the noble man's resentment is spent in an immediate reaction and leaves no poison -/
def NIE_9 (x : Case) : Prop := ((((¬ (x.good = true)) ∧ (x.like = true))) → (((¬ (x.other_hates = true)) ∧ (x.settled = true))))
/-- the noble man's resentment is spent in an immediate reaction and leaves no poison [that the account is closed is not said, only that the feeling exhausts itself] -/
def NIE_9b (x : Case) : Prop := ((((¬ (x.good = true)) ∧ (x.like = true))) → (¬ (x.other_hates = true)))
/-- punishment does not make the injurer repent -/
def NIE_12 (x : Case) : Prop := ((((¬ (x.good = true)) ∧ (x.like = true))) → (¬ (x.owns_up = true)))
/-- punishment does not make the injurer repent ["among wrong-doers and the victims of punishment": rare among wrong-doers in general, punished or not] -/
def NIE_12b (x : Case) : Prop := ((¬ (x.good = true)) → (¬ (x.owns_up = true)))
/-- gratitude ought to be paid but cannot be claimed as a right -/
def ROU_1 (x : Case) : Prop := ((x.good = true) → (((x.ought = true) ∧ (¬ (x.force = true)))))
/-- the father's own love repays him for what he does for his children -/
def ROU_2 (x : Case) : Prop := ((((x.good = true) ∧ (x.doer_loves = true))) → (¬ (x.other_owes = true)))
/-- the father's own love repays him for what he does for his children ["repays him" taken as closing the account] -/
def ROU_2b (x : Case) : Prop := ((((x.good = true) ∧ (x.doer_loves = true))) → (x.settled = true))
/-- children owe their father care in return for the care they had -/
def ROU_3 (x : Case) : Prop := ((x.good = true) → (x.ought = true))
/-- children owe their father care in return for the care they had [the measure given is one half of life for the other, that is, an equal return] -/
def ROU_3b (x : Case) : Prop := ((((x.good = true) ∧ (¬ (x.like = true)))) → (x.other_owes = true))
/-- sparing the conquered to use him as a slave is no favour and puts him under no obligation -/
def ROU_4 (x : Case) : Prop := ((¬ (x.good = true)) → (¬ (x.other_owes = true)))
/-- sparing the conquered to use him as a slave is no favour and puts him under no obligation [the next sentence: "the state of war continues to subsist between them"] -/
def ROU_4b (x : Case) : Prop := ((¬ (x.good = true)) → (¬ (x.settled = true)))
/-- natural man takes an injury as a damage to be repaired, not as a crime to be punished -/
def ROU_5 (x : Case) : Prop := ((((¬ (x.society = true)) ∧ (¬ (x.good = true)))) → (¬ (x.ought = true)))
/-- natural man takes an injury as a damage to be repaired, not as a crime to be punished [they also "never thought of taking revenge", apart from a mechanical reaction on the spot] -/
def ROU_5b (x : Case) : Prop := ((((¬ (x.society = true)) ∧ (¬ (x.good = true)))) → (((¬ (x.ought = true)) ∧ (¬ (x.like = true)))))
/-- natural man does not return an injury -/
def ROU_6 (x : Case) : Prop := ((((¬ (x.society = true)) ∧ (¬ (x.good = true)))) → (¬ (x.like = true)))
/-- natural man does not return an injury ["is not led to do such a thing" taken as absence of a motive or rule rather than of the act] -/
def ROU_6b (x : Case) : Prop := ((((¬ (x.society = true)) ∧ (¬ (x.good = true)))) → (¬ (x.ought = true)))
/-- where no one compares himself with others, violence leaves neither hatred nor desire for revenge -/
def ROU_7 (x : Case) : Prop := ((((¬ (x.society = true)) ∧ (¬ (x.good = true)))) → (¬ (x.other_hates = true)))
/-- where no one compares himself with others, violence leaves neither hatred nor desire for revenge ["these passions can spring only from a sense of injury": hatred presupposes an injury, so a benefit is never its cause] -/
def ROU_7b (x : Case) : Prop := ((x.other_hates = true) → (¬ (x.good = true)))
/-- in society every intended injury is also a contempt of the injured person -/
def ROU_8 (x : Case) : Prop := ((((x.society = true) ∧ (¬ (x.good = true)))) → (x.other_low = true))
/-- the injured punishes the contempt, and terribly -/
def ROU_9 (x : Case) : Prop := ((((x.society = true) ∧ (¬ (x.good = true)))) → (x.like = true))
/-- the injured punishes the contempt, and terribly [the measure is each man's "opinion of himself", not the hurt, and revenge became "terrible"] -/
def ROU_9b (x : Case) : Prop := ((((x.society = true) ∧ (¬ (x.good = true)))) → (x.more = true))
/-- before there were laws each man was judge and avenger of his own injuries -/
def ROU_10 (x : Case) : Prop := ((¬ (x.good = true)) → (x.force = true))
/-- before there were laws each man was judge and avenger of his own injuries [the dread of vengeance had to replace the law, so that vengeance was not only allowed but needed] -/
def ROU_10b (x : Case) : Prop := ((¬ (x.good = true)) → (((x.ought = true) ∧ (x.force = true))))
/-- who turns murderer has consented to be put to death -/
def ROU_11 (x : Case) : Prop := ((¬ (x.good = true)) → (x.force = true))
/-- who turns murderer has consented to be put to death [the murderer has pledged his life by the treaty, so it is owed] -/
def ROU_11b (x : Case) : Prop := ((¬ (x.good = true)) → (((x.doer_owes = true) ∧ (x.force = true))))
/-- a gift gives power over the receiver, and only the counter-gift takes it away -/
def BAU_1 (x : Case) : Prop := ((x.good = true) → (((x.other_low = true) ↔ (¬ (x.like = true)))))
/-- a gift gives power over the receiver, and only the counter-gift takes it away [if only the first half is taken: power arises from the unreturned gift] -/
def BAU_1b (x : Case) : Prop := ((((x.good = true) ∧ (¬ (x.like = true)))) → (x.other_low = true))
/-- a gift gives power over the receiver, and only the counter-gift takes it away [elsewhere the answer must be "equal or superior" and overbidding is "the law" (481)] -/
def BAU_1c (x : Case) : Prop := ((((x.good = true) ∧ (¬ (x.more = true)))) → (x.other_low = true))
/-- who has the initiative of the gift has pre-eminence over the receiver -/
def BAU_2 (x : Case) : Prop := ((x.good = true) → (x.other_low = true))
/-- who has the initiative of the gift has pre-eminence over the receiver [read with the thesis that the counter-gift abolishes the power] -/
def BAU_2b (x : Case) : Prop := ((((x.good = true) ∧ (¬ (x.like = true)))) → (x.other_low = true))
/-- a gift that is not given back leaves the accounts open, to the advantage of power -/
def BAU_3 (x : Case) : Prop := ((((x.good = true) ∧ (¬ (x.like = true)))) → (¬ (x.settled = true)))
/-- a gift that is not given back leaves the accounts open, to the advantage of power ["it always profits power ... the repetition of domination"] -/
def BAU_3b (x : Case) : Prop := ((((x.good = true) ∧ (¬ (x.like = true)))) → (((¬ (x.settled = true)) ∧ (x.other_low = true))))
/-- a gift the receiver cannot answer defeats him -/
def BAU_4 (x : Case) : Prop := ((((x.good = true) ∧ (¬ (x.able = true)))) → (x.other_low = true))
/-- a gift the receiver cannot answer defeats him [inability means that no answer has come] -/
def BAU_4b (x : Case) : Prop := ((((((x.good = true) ∧ (¬ (x.able = true)))) ∧ (¬ (x.like = true)))) → (x.other_low = true))
/-- no one can escape the obligation to answer, whether to a gift or to a death -/
def BAU_5 (x : Case) : Prop := ((((x.good = true) → (x.ought = true))) ∧ (((¬ (x.good = true)) → (x.ought = true))))
/-- no one can escape the obligation to answer, whether to a gift or to a death [the challenge just named is a gift] -/
def BAU_5b (x : Case) : Prop := ((x.good = true) → (x.ought = true))
/-- no one can escape the obligation to answer, whether to a gift or to a death [the same thing written shorter] -/
def BAU_5c (x : Case) : Prop := ((((x.good = true) ∨ (¬ (x.good = true)))) → (x.ought = true))
/-- a death can only be answered by an equal or greater death -/
def BAU_6 (x : Case) : Prop := ((¬ (x.good = true)) → (x.ought = true))
/-- a death can only be answered by an equal or greater death ["only by an equal or superior death": nothing less closes the challenge] -/
def BAU_6b (x : Case) : Prop := ((((¬ (x.good = true)) ∧ (x.settled = true))) → (x.like = true))
/-- a death can only be answered by an equal or greater death ["equal or superior" written out, as a statement of what happens] -/
def BAU_6c (x : Case) : Prop := ((¬ (x.good = true)) → (((x.like = true) ∨ (x.more = true))))
/-- life received and not given back is a crime -/
def BAU_10 (x : Case) : Prop := ((((x.good = true) ∧ (¬ (x.like = true)))) → (x.other_owes = true))
/-- life received and not given back is a crime [a crime still to be "effaced" by the exchange of initiation] -/
def BAU_10b (x : Case) : Prop := ((((x.good = true) ∧ (¬ (x.like = true)))) → (¬ (x.settled = true)))

/-- an unanswered benefit puts the receiver below -/
theorem E1_follows_1 : ∀ x : Case, BAU_1 x → (((x.good = true) ∧ (¬ (x.like = true)))) → (x.other_low = true) := by
  intro ⟨v_good, _, v_like, _, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, _, _⟩
  simp only [BAU_1]
  revert v_good v_like v_other_low
  decide

/-- and the condition of this part can occur -/
theorem E1_not_empty_1_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ BAU_1 x ∧ (((x.good = true) ∧ (¬ (x.like = true)))) :=
  ⟨⟨true, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, BAU_1]⟩

/-- an unanswered benefit puts the receiver below -/
theorem E1_follows_2 : ∀ x : Case, NIE_4 x → (((x.good = true) ∧ (¬ (x.like = true)))) → (x.other_low = true) := by
  intro ⟨v_good, _, v_like, _, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, _, _⟩
  simp only [NIE_4]
  revert v_good v_like v_other_low
  decide

/-- and the condition of this part can occur -/
theorem E1_not_empty_2_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ NIE_4 x ∧ (((x.good = true) ∧ (¬ (x.like = true)))) :=
  ⟨⟨true, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, NIE_4]⟩

/-- an unanswered benefit puts the receiver below -/
theorem E1_follows_3 : ∀ x : Case, M1 x → ARI_1b x → (((x.good = true) ∧ (¬ (x.like = true)))) → (x.other_low = true) := by
  intro ⟨v_good, _, v_like, v_more, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, _, _⟩
  simp only [M1, ARI_1b]
  revert v_good v_like v_more v_other_low
  decide

/-- and the condition of this part can occur -/
theorem E1_not_empty_3_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ ARI_1b x ∧ (((x.good = true) ∧ (¬ (x.like = true)))) :=
  ⟨⟨true, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, ARI_1b]⟩

/-- everything here is true and the claim is false -/
theorem E1_fails_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_1 x ∧ SMI_7 x ∧ ROU_8 x ∧ BAU_3 x ∧ BAU_10 x ∧ (((x.good = true) ∧ (¬ (x.like = true)))) ∧ (¬ (x.other_low = true)) :=
  ⟨⟨true, false, false, false, false, false, false, false, true, false, false, false, false, false, false, true, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_1, SMI_7, ROU_8, BAU_3, BAU_10]⟩

/-- everything here is true and the claim is false -/
theorem E1_fails_2 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_1 x ∧ SMI_7 x ∧ ROU_8 x ∧ BAU_3 x ∧ BAU_10 x ∧ (((x.good = true) ∧ (¬ (x.like = true)))) ∧ (¬ (x.other_low = true)) :=
  ⟨⟨true, false, false, true, false, false, false, false, true, false, false, false, false, false, false, true, false, false, false, false⟩, by simp [M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_1, SMI_7, ROU_8, BAU_3, BAU_10]⟩

/-- an unanswered injury puts the sufferer below -/
theorem E2_follows_1 : ∀ x : Case, SMI_7 x → (((¬ (x.good = true)) ∧ (¬ (x.like = true)))) → (x.other_low = true) := by
  intro ⟨v_good, _, v_like, _, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, _, _⟩
  simp only [SMI_7]
  revert v_good v_like v_other_low
  decide

/-- and the condition of this part can occur -/
theorem E2_not_empty_1_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ SMI_7 x ∧ (((¬ (x.good = true)) ∧ (¬ (x.like = true)))) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, SMI_7]⟩

/-- everything here is true and the claim is false -/
theorem E2_fails_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_1 x ∧ NIE_4 x ∧ ROU_8 x ∧ BAU_1 x ∧ BAU_3 x ∧ BAU_10 x ∧ (((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.other_low = true)) :=
  ⟨⟨false, false, false, false, false, false, false, true, false, false, false, true, false, false, false, false, false, false, false, true⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_1, NIE_4, ROU_8, BAU_1, BAU_3, BAU_10]⟩

/-- an unanswered deed, good or ill, puts the one to whom it was done below -/
theorem E3_follows_1 : ∀ x : Case, SMI_7 x → BAU_1 x → (((((((x.good = true) ∧ (¬ (x.like = true)))) → (x.other_low = true))) ∧ (((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) → (x.other_low = true))))) := by
  intro ⟨v_good, _, v_like, _, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, _, _⟩
  simp only [SMI_7, BAU_1]
  revert v_good v_like v_other_low
  decide

/-- and the condition of this part can occur -/
theorem E3_not_empty_1_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ SMI_7 x ∧ BAU_1 x ∧ (((True) ∧ (((x.good = true) ∧ (¬ (x.like = true)))))) :=
  ⟨⟨true, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, SMI_7, BAU_1]⟩

/-- and the condition of this part can occur -/
theorem E3_not_empty_1_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ SMI_7 x ∧ BAU_1 x ∧ (((True) ∧ (((¬ (x.good = true)) ∧ (¬ (x.like = true)))))) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, SMI_7, BAU_1]⟩

/-- an unanswered deed, good or ill, puts the one to whom it was done below -/
theorem E3_follows_2 : ∀ x : Case, SMI_7 x → NIE_4 x → (((((((x.good = true) ∧ (¬ (x.like = true)))) → (x.other_low = true))) ∧ (((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) → (x.other_low = true))))) := by
  intro ⟨v_good, _, v_like, _, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, _, _⟩
  simp only [SMI_7, NIE_4]
  revert v_good v_like v_other_low
  decide

/-- and the condition of this part can occur -/
theorem E3_not_empty_2_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ SMI_7 x ∧ NIE_4 x ∧ (((True) ∧ (((x.good = true) ∧ (¬ (x.like = true)))))) :=
  ⟨⟨true, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, SMI_7, NIE_4]⟩

/-- and the condition of this part can occur -/
theorem E3_not_empty_2_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ SMI_7 x ∧ NIE_4 x ∧ (((True) ∧ (((¬ (x.good = true)) ∧ (¬ (x.like = true)))))) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, SMI_7, NIE_4]⟩

/-- an unanswered deed, good or ill, puts the one to whom it was done below -/
theorem E3_follows_3 : ∀ x : Case, M1 x → ARI_1b x → SMI_7 x → (((((((x.good = true) ∧ (¬ (x.like = true)))) → (x.other_low = true))) ∧ (((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) → (x.other_low = true))))) := by
  intro ⟨v_good, _, v_like, v_more, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, _, _⟩
  simp only [M1, ARI_1b, SMI_7]
  revert v_good v_like v_more v_other_low
  decide

/-- and the condition of this part can occur -/
theorem E3_not_empty_3_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ ARI_1b x ∧ SMI_7 x ∧ (((True) ∧ (((x.good = true) ∧ (¬ (x.like = true)))))) :=
  ⟨⟨true, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, ARI_1b, SMI_7]⟩

/-- and the condition of this part can occur -/
theorem E3_not_empty_3_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ ARI_1b x ∧ SMI_7 x ∧ (((True) ∧ (((¬ (x.good = true)) ∧ (¬ (x.like = true)))))) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, ARI_1b, SMI_7]⟩

/-- everything here is true and the claim is false -/
theorem E3_fails_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_1 x ∧ NIE_4 x ∧ ROU_8 x ∧ BAU_1 x ∧ BAU_3 x ∧ BAU_10 x ∧ (True) ∧ (¬ (((((((x.good = true) ∧ (¬ (x.like = true)))) → (x.other_low = true))) ∧ (((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) → (x.other_low = true)))))) :=
  ⟨⟨false, false, false, false, false, false, false, true, false, false, false, true, false, false, false, false, false, false, false, true⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_1, NIE_4, ROU_8, BAU_1, BAU_3, BAU_10]⟩

/-- everything here is true and the claim is false -/
theorem E3_fails_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_1 x ∧ SMI_7 x ∧ ROU_8 x ∧ BAU_3 x ∧ BAU_10 x ∧ (True) ∧ (¬ (((((((x.good = true) ∧ (¬ (x.like = true)))) → (x.other_low = true))) ∧ (((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) → (x.other_low = true)))))) :=
  ⟨⟨true, false, false, false, false, false, false, false, true, false, false, false, false, false, false, true, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_1, SMI_7, ROU_8, BAU_3, BAU_10]⟩

/-- everything here is true and the claim is false -/
theorem E3_fails_3 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_1 x ∧ SMI_7 x ∧ ROU_8 x ∧ BAU_3 x ∧ BAU_10 x ∧ (True) ∧ (¬ (((((((x.good = true) ∧ (¬ (x.like = true)))) → (x.other_low = true))) ∧ (((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) → (x.other_low = true)))))) :=
  ⟨⟨true, false, false, true, false, false, false, false, true, false, false, false, false, false, false, true, false, false, false, false⟩, by simp [M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_1, SMI_7, ROU_8, BAU_3, BAU_10]⟩

/-- after an unanswered injury the one who is owed stands below the one who owes -/
theorem E4_follows_1 : ∀ x : Case, AQU_7 x → SMI_7 x → (((¬ (x.good = true)) ∧ (¬ (x.like = true)))) → (((x.doer_owes = true) ∧ (x.other_low = true))) := by
  intro ⟨v_good, _, v_like, _, _, _, _, v_doer_owes, _, _, v_other_low, _, _, _, _, _, _, _, _, _⟩
  simp only [AQU_7, SMI_7]
  revert v_good v_like v_doer_owes v_other_low
  decide

/-- and the condition of this part can occur -/
theorem E4_not_empty_1_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ AQU_7 x ∧ SMI_7 x ∧ (((¬ (x.good = true)) ∧ (¬ (x.like = true)))) :=
  ⟨⟨false, false, false, false, false, false, false, true, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, AQU_7, SMI_7]⟩

/-- everything here is true and the claim is false -/
theorem E4_fails_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_1 x ∧ NIE_4 x ∧ ROU_8 x ∧ BAU_1 x ∧ BAU_3 x ∧ BAU_10 x ∧ (((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (((x.doer_owes = true) ∧ (x.other_low = true)))) :=
  ⟨⟨false, false, false, false, false, false, false, true, false, false, false, true, false, false, false, false, false, false, false, true⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_1, NIE_4, ROU_8, BAU_1, BAU_3, BAU_10]⟩

/-- everything here is true and the claim is false -/
theorem E4_fails_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_12 x ∧ SMI_1 x ∧ SMI_7 x ∧ NIE_4 x ∧ ROU_8 x ∧ BAU_1 x ∧ BAU_3 x ∧ BAU_10 x ∧ (((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (((x.doer_owes = true) ∧ (x.other_low = true)))) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_2, AQU_12, SMI_1, SMI_7, NIE_4, ROU_8, BAU_1, BAU_3, BAU_10]⟩

/-- after an unanswered benefit the one who owes stands below -/
theorem E5_follows_1 : ∀ x : Case, BAU_1 x → BAU_10 x → (((x.good = true) ∧ (¬ (x.like = true)))) → (((x.other_owes = true) ∧ (x.other_low = true))) := by
  intro ⟨v_good, _, v_like, _, _, _, _, _, v_other_owes, _, v_other_low, _, _, _, _, _, _, _, _, _⟩
  simp only [BAU_1, BAU_10]
  revert v_good v_like v_other_owes v_other_low
  decide

/-- and the condition of this part can occur -/
theorem E5_not_empty_1_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ BAU_1 x ∧ BAU_10 x ∧ (((x.good = true) ∧ (¬ (x.like = true)))) :=
  ⟨⟨true, false, false, false, false, false, false, false, true, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, BAU_1, BAU_10]⟩

/-- after an unanswered benefit the one who owes stands below -/
theorem E5_follows_2 : ∀ x : Case, SMI_1 x → BAU_1 x → (((x.good = true) ∧ (¬ (x.like = true)))) → (((x.other_owes = true) ∧ (x.other_low = true))) := by
  intro ⟨v_good, _, v_like, _, _, _, _, _, v_other_owes, _, v_other_low, _, _, _, _, _, _, _, _, _⟩
  simp only [SMI_1, BAU_1]
  revert v_good v_like v_other_owes v_other_low
  decide

/-- and the condition of this part can occur -/
theorem E5_not_empty_2_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ SMI_1 x ∧ BAU_1 x ∧ (((x.good = true) ∧ (¬ (x.like = true)))) :=
  ⟨⟨true, false, false, false, false, false, false, false, true, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, SMI_1, BAU_1]⟩

/-- after an unanswered benefit the one who owes stands below -/
theorem E5_follows_3 : ∀ x : Case, NIE_4 x → BAU_10 x → (((x.good = true) ∧ (¬ (x.like = true)))) → (((x.other_owes = true) ∧ (x.other_low = true))) := by
  intro ⟨v_good, _, v_like, _, _, _, _, _, v_other_owes, _, v_other_low, _, _, _, _, _, _, _, _, _⟩
  simp only [NIE_4, BAU_10]
  revert v_good v_like v_other_owes v_other_low
  decide

/-- and the condition of this part can occur -/
theorem E5_not_empty_3_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ NIE_4 x ∧ BAU_10 x ∧ (((x.good = true) ∧ (¬ (x.like = true)))) :=
  ⟨⟨true, false, false, false, false, false, false, false, true, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, NIE_4, BAU_10]⟩

/-- after an unanswered benefit the one who owes stands below -/
theorem E5_follows_4 : ∀ x : Case, SMI_1 x → NIE_4 x → (((x.good = true) ∧ (¬ (x.like = true)))) → (((x.other_owes = true) ∧ (x.other_low = true))) := by
  intro ⟨v_good, _, v_like, _, _, _, _, _, v_other_owes, _, v_other_low, _, _, _, _, _, _, _, _, _⟩
  simp only [SMI_1, NIE_4]
  revert v_good v_like v_other_owes v_other_low
  decide

/-- and the condition of this part can occur -/
theorem E5_not_empty_4_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ SMI_1 x ∧ NIE_4 x ∧ (((x.good = true) ∧ (¬ (x.like = true)))) :=
  ⟨⟨true, false, false, false, false, false, false, false, true, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, SMI_1, NIE_4]⟩

/-- after an unanswered benefit the one who owes stands below -/
theorem E5_follows_5 : ∀ x : Case, M1 x → ARI_1b x → BAU_10 x → (((x.good = true) ∧ (¬ (x.like = true)))) → (((x.other_owes = true) ∧ (x.other_low = true))) := by
  intro ⟨v_good, _, v_like, v_more, _, _, _, _, v_other_owes, _, v_other_low, _, _, _, _, _, _, _, _, _⟩
  simp only [M1, ARI_1b, BAU_10]
  revert v_good v_like v_more v_other_owes v_other_low
  decide

/-- and the condition of this part can occur -/
theorem E5_not_empty_5_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ ARI_1b x ∧ BAU_10 x ∧ (((x.good = true) ∧ (¬ (x.like = true)))) :=
  ⟨⟨true, false, false, false, false, false, false, false, true, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, ARI_1b, BAU_10]⟩

/-- after an unanswered benefit the one who owes stands below -/
theorem E5_follows_6 : ∀ x : Case, M1 x → ARI_1b x → SMI_1 x → (((x.good = true) ∧ (¬ (x.like = true)))) → (((x.other_owes = true) ∧ (x.other_low = true))) := by
  intro ⟨v_good, _, v_like, v_more, _, _, _, _, v_other_owes, _, v_other_low, _, _, _, _, _, _, _, _, _⟩
  simp only [M1, ARI_1b, SMI_1]
  revert v_good v_like v_more v_other_owes v_other_low
  decide

/-- and the condition of this part can occur -/
theorem E5_not_empty_6_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ ARI_1b x ∧ SMI_1 x ∧ (((x.good = true) ∧ (¬ (x.like = true)))) :=
  ⟨⟨true, false, false, false, false, false, false, false, true, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, ARI_1b, SMI_1]⟩

/-- after an unanswered benefit the one who owes stands below -/
theorem E5_follows_7 : ∀ x : Case, M1 x → ARI_1b x → ARI_10 x → AQU_2 x → (((x.good = true) ∧ (¬ (x.like = true)))) → (((x.other_owes = true) ∧ (x.other_low = true))) := by
  intro ⟨v_good, _, v_like, v_more, _, v_able, _, _, v_other_owes, _, v_other_low, _, _, _, _, _, _, _, _, _⟩
  simp only [M1, ARI_1b, ARI_10, AQU_2]
  revert v_good v_like v_more v_able v_other_owes v_other_low
  decide

/-- and the condition of this part can occur -/
theorem E5_not_empty_7_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ ARI_1b x ∧ ARI_10 x ∧ AQU_2 x ∧ (((x.good = true) ∧ (¬ (x.like = true)))) :=
  ⟨⟨true, false, false, false, false, false, false, false, true, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, ARI_1b, ARI_10, AQU_2]⟩

/-- after an unanswered benefit the one who owes stands below -/
theorem E5_follows_8 : ∀ x : Case, M1 x → ARI_10 x → AQU_2 x → BAU_1 x → (((x.good = true) ∧ (¬ (x.like = true)))) → (((x.other_owes = true) ∧ (x.other_low = true))) := by
  intro ⟨v_good, _, v_like, v_more, _, v_able, _, _, v_other_owes, _, v_other_low, _, _, _, _, _, _, _, _, _⟩
  simp only [M1, ARI_10, AQU_2, BAU_1]
  revert v_good v_like v_more v_able v_other_owes v_other_low
  decide

/-- and the condition of this part can occur -/
theorem E5_not_empty_8_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ ARI_10 x ∧ AQU_2 x ∧ BAU_1 x ∧ (((x.good = true) ∧ (¬ (x.like = true)))) :=
  ⟨⟨true, false, false, false, false, false, false, false, true, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, ARI_10, AQU_2, BAU_1]⟩

/-- after an unanswered benefit the one who owes stands below -/
theorem E5_follows_9 : ∀ x : Case, M1 x → ARI_10 x → AQU_2 x → NIE_4 x → (((x.good = true) ∧ (¬ (x.like = true)))) → (((x.other_owes = true) ∧ (x.other_low = true))) := by
  intro ⟨v_good, _, v_like, v_more, _, v_able, _, _, v_other_owes, _, v_other_low, _, _, _, _, _, _, _, _, _⟩
  simp only [M1, ARI_10, AQU_2, NIE_4]
  revert v_good v_like v_more v_able v_other_owes v_other_low
  decide

/-- and the condition of this part can occur -/
theorem E5_not_empty_9_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ ARI_10 x ∧ AQU_2 x ∧ NIE_4 x ∧ (((x.good = true) ∧ (¬ (x.like = true)))) :=
  ⟨⟨true, false, false, false, false, false, false, false, true, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, ARI_10, AQU_2, NIE_4]⟩

/-- everything here is true and the claim is false -/
theorem E5_fails_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_7 x ∧ NIE_4 x ∧ ROU_8 x ∧ BAU_1 x ∧ BAU_3 x ∧ (((x.good = true) ∧ (¬ (x.like = true)))) ∧ (¬ (((x.other_owes = true) ∧ (x.other_low = true)))) :=
  ⟨⟨true, false, false, false, false, true, false, false, false, false, true, false, false, false, false, true, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_7, AQU_12, SMI_7, NIE_4, ROU_8, BAU_1, BAU_3]⟩

/-- everything here is true and the claim is false -/
theorem E5_fails_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_3x x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_7 x ∧ NIE_4 x ∧ ROU_8 x ∧ BAU_1 x ∧ BAU_3 x ∧ (((x.good = true) ∧ (¬ (x.like = true)))) ∧ (¬ (((x.other_owes = true) ∧ (x.other_low = true)))) :=
  ⟨⟨true, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_3x, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_7, NIE_4, ROU_8, BAU_1, BAU_3]⟩

/-- everything here is true and the claim is false -/
theorem E5_fails_3 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_1 x ∧ SMI_7 x ∧ ROU_8 x ∧ BAU_3 x ∧ BAU_10 x ∧ (((x.good = true) ∧ (¬ (x.like = true)))) ∧ (¬ (((x.other_owes = true) ∧ (x.other_low = true)))) :=
  ⟨⟨true, false, false, false, false, false, false, false, true, false, false, false, false, false, false, true, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_1, SMI_7, ROU_8, BAU_3, BAU_10]⟩

/-- everything here is true and the claim is false -/
theorem E5_fails_4 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_1 x ∧ SMI_7 x ∧ ROU_8 x ∧ BAU_3 x ∧ BAU_10 x ∧ (((x.good = true) ∧ (¬ (x.like = true)))) ∧ (¬ (((x.other_owes = true) ∧ (x.other_low = true)))) :=
  ⟨⟨true, false, false, true, false, false, false, false, true, false, false, false, false, false, false, true, false, false, false, false⟩, by simp [M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_1, SMI_7, ROU_8, BAU_3, BAU_10]⟩

/-- everything here is true and the claim is false -/
theorem E5_fails_5 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_7 x ∧ NIE_4 x ∧ ROU_8 x ∧ BAU_1 x ∧ BAU_3 x ∧ (((x.good = true) ∧ (¬ (x.like = true)))) ∧ (¬ (((x.other_owes = true) ∧ (x.other_low = true)))) :=
  ⟨⟨true, false, false, true, false, true, false, false, false, false, true, false, false, false, false, true, false, false, false, false⟩, by simp [M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_7, NIE_4, ROU_8, BAU_1, BAU_3]⟩

/-- everything here is true and the claim is false -/
theorem E6_fails_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_1 x ∧ SMI_7 x ∧ NIE_4 x ∧ ROU_8 x ∧ BAU_1 x ∧ BAU_3 x ∧ BAU_10 x ∧ (True) ∧ (¬ (((((((x.good = true) ∧ (x.other_owes = true))) → (x.other_low = true))) ∧ (((((¬ (x.good = true)) ∧ (x.doer_owes = true))) → (x.doer_low = true)))))) :=
  ⟨⟨false, false, false, false, false, false, false, true, false, false, true, true, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_1, SMI_7, NIE_4, ROU_8, BAU_1, BAU_3, BAU_10]⟩

/-- an equal who owes more than he can make up hates the one to whom he owes -/
theorem F1_follows_1 : ∀ x : Case, HOB_1 x → HOB_6 x → (((((((((x.good = true) ∧ (x.equal = true))) ∧ (¬ (x.able = true)))) → (x.other_hates = true))) ∧ (((((((¬ (x.good = true)) ∧ (x.equal = true))) ∧ (¬ (x.able = true)))) → (x.doer_hates = true))))) := by
  intro ⟨v_good, v_equal, _, _, _, v_able, v_owns_up, _, _, _, _, v_doer_hates, v_other_hates, _, _, _, _, _, _, _⟩
  simp only [HOB_1, HOB_6]
  revert v_good v_equal v_able v_owns_up v_doer_hates v_other_hates
  decide

/-- and the condition of this part can occur -/
theorem F1_not_empty_1_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ (((True) ∧ (((((x.good = true) ∧ (x.equal = true))) ∧ (¬ (x.able = true)))))) :=
  ⟨⟨true, true, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6]⟩

/-- and the condition of this part can occur -/
theorem F1_not_empty_1_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ (((True) ∧ (((((¬ (x.good = true)) ∧ (x.equal = true))) ∧ (¬ (x.able = true)))))) :=
  ⟨⟨false, true, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6]⟩

/-- everything here is true and the claim is false -/
theorem F1_fails_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ ARI_1b x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_1 x ∧ SMI_7 x ∧ NIE_4 x ∧ ROU_8 x ∧ BAU_1 x ∧ BAU_3 x ∧ BAU_10 x ∧ (True) ∧ (¬ (((((((((x.good = true) ∧ (x.equal = true))) ∧ (¬ (x.able = true)))) → (x.other_hates = true))) ∧ (((((((¬ (x.good = true)) ∧ (x.equal = true))) ∧ (¬ (x.able = true)))) → (x.doer_hates = true)))))) :=
  ⟨⟨false, true, false, false, false, false, false, true, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, HOB_1, ARI_1b, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_1, SMI_7, NIE_4, ROU_8, BAU_1, BAU_3, BAU_10]⟩

/-- everything here is true and the claim is false -/
theorem F1_fails_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_1 x ∧ SMI_7 x ∧ NIE_4 x ∧ ROU_8 x ∧ BAU_1 x ∧ BAU_3 x ∧ BAU_10 x ∧ (True) ∧ (¬ (((((((((x.good = true) ∧ (x.equal = true))) ∧ (¬ (x.able = true)))) → (x.other_hates = true))) ∧ (((((((¬ (x.good = true)) ∧ (x.equal = true))) ∧ (¬ (x.able = true)))) → (x.doer_hates = true)))))) :=
  ⟨⟨true, true, false, false, false, false, false, false, true, false, true, false, false, false, false, true, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, HOB_6, ARI_1b, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_1, SMI_7, NIE_4, ROU_8, BAU_1, BAU_3, BAU_10]⟩

/-- everything here is true and the claim is false -/
theorem F2_fails_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_1 x ∧ SMI_7 x ∧ NIE_4 x ∧ ROU_8 x ∧ BAU_1 x ∧ BAU_3 x ∧ BAU_10 x ∧ (True) ∧ (¬ (((((((x.good = true) ∧ (¬ (x.able = true)))) → (x.other_hates = true))) ∧ (((((¬ (x.good = true)) ∧ (¬ (x.able = true)))) → (x.doer_hates = true)))))) :=
  ⟨⟨true, false, false, false, false, false, false, false, true, false, true, false, false, false, false, true, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_1, SMI_7, NIE_4, ROU_8, BAU_1, BAU_3, BAU_10]⟩

/-- good for good is owed, ill for ill is not -/
theorem G3_follows_1 : ∀ x : Case, SPI_9 x → SPI_12 x → (((((x.good = true) → (x.ought = true))) ∧ (((¬ (x.good = true)) → (¬ (x.ought = true)))))) := by
  intro ⟨v_good, _, _, _, _, _, _, _, _, _, _, _, _, _, _, v_ought, _, _, _, _⟩
  simp only [SPI_9, SPI_12]
  revert v_good v_ought
  decide

/-- and the condition of this part can occur -/
theorem G3_not_empty_1_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ SPI_9 x ∧ SPI_12 x ∧ (((True) ∧ (x.good = true))) :=
  ⟨⟨true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, SPI_9, SPI_12]⟩

/-- and the condition of this part can occur -/
theorem G3_not_empty_1_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ SPI_9 x ∧ SPI_12 x ∧ (((True) ∧ (¬ (x.good = true)))) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, SPI_9, SPI_12]⟩

/-- everything here is true and the claim is false -/
theorem G3_fails_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_1 x ∧ SMI_7 x ∧ NIE_4 x ∧ ROU_8 x ∧ BAU_1 x ∧ BAU_3 x ∧ BAU_10 x ∧ (True) ∧ (¬ (((((x.good = true) → (x.ought = true))) ∧ (((¬ (x.good = true)) → (¬ (x.ought = true))))))) :=
  ⟨⟨true, false, false, false, false, false, false, false, true, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_3x, ARI_10, SPI_9, AQU_2, AQU_7, AQU_12, SMI_1, SMI_7, NIE_4, ROU_8, BAU_1, BAU_3, BAU_10]⟩

/-- everything here is true and the claim is false -/
theorem G3_fails_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_1 x ∧ SMI_7 x ∧ NIE_4 x ∧ ROU_8 x ∧ BAU_1 x ∧ BAU_3 x ∧ BAU_10 x ∧ (True) ∧ (¬ (((((x.good = true) → (x.ought = true))) ∧ (((¬ (x.good = true)) → (¬ (x.ought = true))))))) :=
  ⟨⟨false, false, false, false, false, false, false, true, false, false, true, true, false, false, false, true, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_3x, ARI_10, SPI_12, AQU_2, AQU_7, AQU_12, SMI_1, SMI_7, NIE_4, ROU_8, BAU_1, BAU_3, BAU_10]⟩

/-- acknowledgement closes an injury but not a benefit -/
theorem G4_follows_1 : ∀ x : Case, AQU_12 x → BAU_3 x → (((((((((¬ (x.good = true)) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))) → (x.settled = true))) ∧ (((((((x.good = true) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))) → (¬ (x.settled = true)))))) := by
  intro ⟨v_good, _, v_like, _, _, _, v_owns_up, _, _, _, _, _, _, _, _, v_ought, _, v_settled, _, _⟩
  simp only [AQU_12, BAU_3]
  revert v_good v_like v_owns_up v_ought v_settled
  decide

/-- and the condition of this part can occur -/
theorem G4_not_empty_1_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ AQU_12 x ∧ BAU_3 x ∧ (((True) ∧ (((((¬ (x.good = true)) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))))) :=
  ⟨⟨false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, true, false, false⟩, by simp [M1, M2, M3, M4, M5, AQU_12, BAU_3]⟩

/-- and the condition of this part can occur -/
theorem G4_not_empty_1_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ AQU_12 x ∧ BAU_3 x ∧ (((True) ∧ (((((x.good = true) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))))) :=
  ⟨⟨true, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, AQU_12, BAU_3]⟩

/-- acknowledgement closes an injury but not a benefit -/
theorem G4_follows_2 : ∀ x : Case, M5 x → AQU_12 x → BAU_10 x → (((((((((¬ (x.good = true)) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))) → (x.settled = true))) ∧ (((((((x.good = true) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))) → (¬ (x.settled = true)))))) := by
  intro ⟨v_good, _, v_like, _, _, _, v_owns_up, v_doer_owes, v_other_owes, _, _, _, _, _, _, v_ought, _, v_settled, _, _⟩
  simp only [M5, AQU_12, BAU_10]
  revert v_good v_like v_owns_up v_doer_owes v_other_owes v_ought v_settled
  decide

/-- and the condition of this part can occur -/
theorem G4_not_empty_2_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ AQU_12 x ∧ BAU_10 x ∧ (((True) ∧ (((((¬ (x.good = true)) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))))) :=
  ⟨⟨false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, true, false, false⟩, by simp [M1, M2, M3, M4, M5, AQU_12, BAU_10]⟩

/-- and the condition of this part can occur -/
theorem G4_not_empty_2_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ AQU_12 x ∧ BAU_10 x ∧ (((True) ∧ (((((x.good = true) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))))) :=
  ⟨⟨true, false, false, false, false, false, true, false, true, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, AQU_12, BAU_10]⟩

/-- acknowledgement closes an injury but not a benefit -/
theorem G4_follows_3 : ∀ x : Case, M5 x → AQU_12 x → SMI_1 x → (((((((((¬ (x.good = true)) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))) → (x.settled = true))) ∧ (((((((x.good = true) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))) → (¬ (x.settled = true)))))) := by
  intro ⟨v_good, _, v_like, _, _, _, v_owns_up, v_doer_owes, v_other_owes, _, _, _, _, _, _, v_ought, _, v_settled, _, _⟩
  simp only [M5, AQU_12, SMI_1]
  revert v_good v_like v_owns_up v_doer_owes v_other_owes v_ought v_settled
  decide

/-- and the condition of this part can occur -/
theorem G4_not_empty_3_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ AQU_12 x ∧ SMI_1 x ∧ (((True) ∧ (((((¬ (x.good = true)) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))))) :=
  ⟨⟨false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, true, false, false⟩, by simp [M1, M2, M3, M4, M5, AQU_12, SMI_1]⟩

/-- and the condition of this part can occur -/
theorem G4_not_empty_3_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ AQU_12 x ∧ SMI_1 x ∧ (((True) ∧ (((((x.good = true) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))))) :=
  ⟨⟨true, false, false, false, false, false, true, false, true, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, AQU_12, SMI_1]⟩

/-- acknowledgement closes an injury but not a benefit -/
theorem G4_follows_4 : ∀ x : Case, M1 x → M5 x → ARI_10 x → AQU_2 x → AQU_12 x → (((((((((¬ (x.good = true)) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))) → (x.settled = true))) ∧ (((((((x.good = true) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))) → (¬ (x.settled = true)))))) := by
  intro ⟨v_good, _, v_like, v_more, _, v_able, v_owns_up, v_doer_owes, v_other_owes, _, _, _, _, _, _, v_ought, _, v_settled, _, _⟩
  simp only [M1, M5, ARI_10, AQU_2, AQU_12]
  revert v_good v_like v_more v_able v_owns_up v_doer_owes v_other_owes v_ought v_settled
  decide

/-- and the condition of this part can occur -/
theorem G4_not_empty_4_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ ARI_10 x ∧ AQU_2 x ∧ AQU_12 x ∧ (((True) ∧ (((((¬ (x.good = true)) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))))) :=
  ⟨⟨false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, true, false, false⟩, by simp [M1, M2, M3, M4, M5, ARI_10, AQU_2, AQU_12]⟩

/-- and the condition of this part can occur -/
theorem G4_not_empty_4_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ ARI_10 x ∧ AQU_2 x ∧ AQU_12 x ∧ (((True) ∧ (((((x.good = true) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))))) :=
  ⟨⟨true, false, false, false, false, false, true, false, true, false, false, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, ARI_10, AQU_2, AQU_12]⟩

/-- everything here is true and the claim is false -/
theorem G4_fails_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ SMI_1 x ∧ SMI_7 x ∧ NIE_4 x ∧ ROU_8 x ∧ BAU_1 x ∧ BAU_3 x ∧ BAU_10 x ∧ (True) ∧ (¬ (((((((((¬ (x.good = true)) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))) → (x.settled = true))) ∧ (((((((x.good = true) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))) → (¬ (x.settled = true))))))) :=
  ⟨⟨false, false, false, false, false, false, true, true, false, false, true, true, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_2, AQU_7, SMI_1, SMI_7, NIE_4, ROU_8, BAU_1, BAU_3, BAU_10]⟩

/-- everything here is true and the claim is false -/
theorem G4_fails_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_7 x ∧ NIE_4 x ∧ ROU_8 x ∧ BAU_1 x ∧ (True) ∧ (¬ (((((((((¬ (x.good = true)) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))) → (x.settled = true))) ∧ (((((((x.good = true) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))) → (¬ (x.settled = true))))))) :=
  ⟨⟨true, false, false, false, false, true, true, false, false, false, true, false, false, false, false, true, false, true, false, false⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_7, AQU_12, SMI_7, NIE_4, ROU_8, BAU_1]⟩

/-- everything here is true and the claim is false -/
theorem G4_fails_3 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_3x x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_7 x ∧ NIE_4 x ∧ ROU_8 x ∧ BAU_1 x ∧ (True) ∧ (¬ (((((((((¬ (x.good = true)) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))) → (x.settled = true))) ∧ (((((((x.good = true) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))) → (¬ (x.settled = true))))))) :=
  ⟨⟨true, false, false, false, false, false, true, false, false, false, true, false, false, false, false, true, false, true, false, false⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_3x, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_7, NIE_4, ROU_8, BAU_1]⟩

/-- everything here is true and the claim is false -/
theorem G4_fails_4 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_1 x ∧ SMI_7 x ∧ NIE_4 x ∧ ROU_8 x ∧ BAU_1 x ∧ BAU_10 x ∧ (True) ∧ (¬ (((((((((¬ (x.good = true)) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))) → (x.settled = true))) ∧ (((((((x.good = true) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))) → (¬ (x.settled = true))))))) :=
  ⟨⟨true, false, false, false, false, false, true, false, true, false, true, false, false, false, false, true, false, true, false, false⟩, by simp [M1, M2, M3, M4, HOB_1, HOB_6, ARI_1b, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_1, SMI_7, NIE_4, ROU_8, BAU_1, BAU_10]⟩

/-- everything here is true and the claim is false -/
theorem G4_fails_5 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_7 x ∧ NIE_4 x ∧ ROU_8 x ∧ BAU_1 x ∧ (True) ∧ (¬ (((((((((¬ (x.good = true)) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))) → (x.settled = true))) ∧ (((((((x.good = true) ∧ (x.owns_up = true))) ∧ (¬ (x.like = true)))) → (¬ (x.settled = true))))))) :=
  ⟨⟨true, false, false, true, false, true, true, false, false, false, true, false, false, false, false, true, false, true, false, false⟩, by simp [M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_7, NIE_4, ROU_8, BAU_1]⟩

/-- in society an unanswered injury puts the sufferer below -/
theorem E2s_follows_1 : ∀ x : Case, ROU_8 x → (((((x.society = true) ∧ (¬ (x.good = true)))) ∧ (¬ (x.like = true)))) → (x.other_low = true) := by
  intro ⟨v_good, _, v_like, _, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, v_society, _⟩
  simp only [ROU_8]
  revert v_good v_like v_other_low v_society
  decide

/-- and the condition of this part can occur -/
theorem E2s_not_empty_1_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ ROU_8 x ∧ (((((x.society = true) ∧ (¬ (x.good = true)))) ∧ (¬ (x.like = true)))) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, true, false⟩, by simp [M1, M2, M3, M4, M5, ROU_8]⟩

/-- in society an unanswered injury puts the sufferer below -/
theorem E2s_follows_2 : ∀ x : Case, SMI_7 x → (((((x.society = true) ∧ (¬ (x.good = true)))) ∧ (¬ (x.like = true)))) → (x.other_low = true) := by
  intro ⟨v_good, _, v_like, _, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, v_society, _⟩
  simp only [SMI_7]
  revert v_good v_like v_other_low v_society
  decide

/-- and the condition of this part can occur -/
theorem E2s_not_empty_2_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ SMI_7 x ∧ (((((x.society = true) ∧ (¬ (x.good = true)))) ∧ (¬ (x.like = true)))) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, true, false⟩, by simp [M1, M2, M3, M4, M5, SMI_7]⟩

/-- everything here is true and the claim is false -/
theorem E2s_fails_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_1 x ∧ NIE_4 x ∧ BAU_1 x ∧ BAU_3 x ∧ BAU_10 x ∧ (((((x.society = true) ∧ (¬ (x.good = true)))) ∧ (¬ (x.like = true)))) ∧ (¬ (x.other_low = true)) :=
  ⟨⟨false, false, false, false, false, false, false, true, false, false, false, true, false, false, false, false, false, false, true, true⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_1, NIE_4, BAU_1, BAU_3, BAU_10]⟩

/-- an unanswered benefit puts even a man who stood above below the giver -/
theorem E1a_follows_1 : ∀ x : Case, BAU_1 x → (((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (x.above = true))) → (x.other_low = true) := by
  intro ⟨v_good, _, v_like, _, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, _, v_above⟩
  simp only [BAU_1]
  revert v_good v_like v_other_low v_above
  decide

/-- and the condition of this part can occur -/
theorem E1a_not_empty_1_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ BAU_1 x ∧ (((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (x.above = true))) :=
  ⟨⟨true, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, true⟩, by simp [M1, M2, M3, M4, M5, BAU_1]⟩

/-- an unanswered benefit puts even a man who stood above below the giver -/
theorem E1a_follows_2 : ∀ x : Case, NIE_4 x → (((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (x.above = true))) → (x.other_low = true) := by
  intro ⟨v_good, _, v_like, _, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, _, v_above⟩
  simp only [NIE_4]
  revert v_good v_like v_other_low v_above
  decide

/-- and the condition of this part can occur -/
theorem E1a_not_empty_2_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ NIE_4 x ∧ (((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (x.above = true))) :=
  ⟨⟨true, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, true⟩, by simp [M1, M2, M3, M4, M5, NIE_4]⟩

/-- an unanswered benefit puts even a man who stood above below the giver -/
theorem E1a_follows_3 : ∀ x : Case, M1 x → ARI_1b x → (((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (x.above = true))) → (x.other_low = true) := by
  intro ⟨v_good, _, v_like, v_more, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, _, v_above⟩
  simp only [M1, ARI_1b]
  revert v_good v_like v_more v_other_low v_above
  decide

/-- and the condition of this part can occur -/
theorem E1a_not_empty_3_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ ARI_1b x ∧ (((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (x.above = true))) :=
  ⟨⟨true, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, true⟩, by simp [M1, M2, M3, M4, M5, ARI_1b]⟩

/-- everything here is true and the claim is false -/
theorem E1a_fails_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_1 x ∧ SMI_7 x ∧ ROU_8 x ∧ BAU_3 x ∧ BAU_10 x ∧ (((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (x.above = true))) ∧ (¬ (x.other_low = true)) :=
  ⟨⟨true, false, false, false, false, false, false, false, true, false, false, false, false, false, false, true, false, false, false, true⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_1, SMI_7, ROU_8, BAU_3, BAU_10]⟩

/-- everything here is true and the claim is false -/
theorem E1a_fails_2 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_1 x ∧ SMI_7 x ∧ ROU_8 x ∧ BAU_3 x ∧ BAU_10 x ∧ (((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (x.above = true))) ∧ (¬ (x.other_low = true)) :=
  ⟨⟨true, false, false, true, false, false, false, false, true, false, false, false, false, false, false, true, false, false, false, true⟩, by simp [M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_1, SMI_7, ROU_8, BAU_3, BAU_10]⟩

/-- an unanswered injury puts a man below who did not already stand above -/
theorem E2a_follows_1 : ∀ x : Case, ARI_3x x → (((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) → (x.other_low = true) := by
  intro ⟨v_good, _, v_like, _, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, _, v_above⟩
  simp only [ARI_3x]
  revert v_good v_like v_other_low v_above
  decide

/-- and the condition of this part can occur -/
theorem E2a_not_empty_1_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ ARI_3x x ∧ (((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, ARI_3x]⟩

/-- an unanswered injury puts a man below who did not already stand above -/
theorem E2a_follows_2 : ∀ x : Case, SMI_7 x → (((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) → (x.other_low = true) := by
  intro ⟨v_good, _, v_like, _, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, _, v_above⟩
  simp only [SMI_7]
  revert v_good v_like v_other_low v_above
  decide

/-- and the condition of this part can occur -/
theorem E2a_not_empty_2_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ SMI_7 x ∧ (((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, SMI_7]⟩

/-- everything here is true and the claim is false -/
theorem E2a_fails_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_1 x ∧ NIE_4 x ∧ ROU_8 x ∧ BAU_1 x ∧ BAU_3 x ∧ BAU_10 x ∧ (((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) ∧ (¬ (x.other_low = true)) :=
  ⟨⟨false, false, false, false, false, false, false, true, false, false, false, true, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_10, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_1, NIE_4, ROU_8, BAU_1, BAU_3, BAU_10]⟩

/-- among men of whom the receiver does not already stand above: an unanswered deed, good or ill, lowers him -/
theorem E3a_follows_1 : ∀ x : Case, ARI_3x x → BAU_1 x → (((((((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) → (x.other_low = true))) ∧ (((((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) → (x.other_low = true))))) := by
  intro ⟨v_good, _, v_like, _, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, _, v_above⟩
  simp only [ARI_3x, BAU_1]
  revert v_good v_like v_other_low v_above
  decide

/-- and the condition of this part can occur -/
theorem E3a_not_empty_1_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ ARI_3x x ∧ BAU_1 x ∧ (((True) ∧ (((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))))) :=
  ⟨⟨true, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, ARI_3x, BAU_1]⟩

/-- and the condition of this part can occur -/
theorem E3a_not_empty_1_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ ARI_3x x ∧ BAU_1 x ∧ (((True) ∧ (((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))))) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, ARI_3x, BAU_1]⟩

/-- among men of whom the receiver does not already stand above: an unanswered deed, good or ill, lowers him -/
theorem E3a_follows_2 : ∀ x : Case, ARI_3x x → NIE_4 x → (((((((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) → (x.other_low = true))) ∧ (((((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) → (x.other_low = true))))) := by
  intro ⟨v_good, _, v_like, _, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, _, v_above⟩
  simp only [ARI_3x, NIE_4]
  revert v_good v_like v_other_low v_above
  decide

/-- and the condition of this part can occur -/
theorem E3a_not_empty_2_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ ARI_3x x ∧ NIE_4 x ∧ (((True) ∧ (((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))))) :=
  ⟨⟨true, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, ARI_3x, NIE_4]⟩

/-- and the condition of this part can occur -/
theorem E3a_not_empty_2_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ ARI_3x x ∧ NIE_4 x ∧ (((True) ∧ (((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))))) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, ARI_3x, NIE_4]⟩

/-- among men of whom the receiver does not already stand above: an unanswered deed, good or ill, lowers him -/
theorem E3a_follows_3 : ∀ x : Case, SMI_7 x → BAU_1 x → (((((((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) → (x.other_low = true))) ∧ (((((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) → (x.other_low = true))))) := by
  intro ⟨v_good, _, v_like, _, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, _, v_above⟩
  simp only [SMI_7, BAU_1]
  revert v_good v_like v_other_low v_above
  decide

/-- and the condition of this part can occur -/
theorem E3a_not_empty_3_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ SMI_7 x ∧ BAU_1 x ∧ (((True) ∧ (((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))))) :=
  ⟨⟨true, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, SMI_7, BAU_1]⟩

/-- and the condition of this part can occur -/
theorem E3a_not_empty_3_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ SMI_7 x ∧ BAU_1 x ∧ (((True) ∧ (((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))))) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, SMI_7, BAU_1]⟩

/-- among men of whom the receiver does not already stand above: an unanswered deed, good or ill, lowers him -/
theorem E3a_follows_4 : ∀ x : Case, SMI_7 x → NIE_4 x → (((((((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) → (x.other_low = true))) ∧ (((((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) → (x.other_low = true))))) := by
  intro ⟨v_good, _, v_like, _, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, _, v_above⟩
  simp only [SMI_7, NIE_4]
  revert v_good v_like v_other_low v_above
  decide

/-- and the condition of this part can occur -/
theorem E3a_not_empty_4_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ SMI_7 x ∧ NIE_4 x ∧ (((True) ∧ (((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))))) :=
  ⟨⟨true, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, SMI_7, NIE_4]⟩

/-- and the condition of this part can occur -/
theorem E3a_not_empty_4_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ SMI_7 x ∧ NIE_4 x ∧ (((True) ∧ (((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))))) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, SMI_7, NIE_4]⟩

/-- among men of whom the receiver does not already stand above: an unanswered deed, good or ill, lowers him -/
theorem E3a_follows_5 : ∀ x : Case, M1 x → ARI_1b x → ARI_3x x → (((((((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) → (x.other_low = true))) ∧ (((((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) → (x.other_low = true))))) := by
  intro ⟨v_good, _, v_like, v_more, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, _, v_above⟩
  simp only [M1, ARI_1b, ARI_3x]
  revert v_good v_like v_more v_other_low v_above
  decide

/-- and the condition of this part can occur -/
theorem E3a_not_empty_5_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ ARI_1b x ∧ ARI_3x x ∧ (((True) ∧ (((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))))) :=
  ⟨⟨true, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, ARI_1b, ARI_3x]⟩

/-- and the condition of this part can occur -/
theorem E3a_not_empty_5_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ ARI_1b x ∧ ARI_3x x ∧ (((True) ∧ (((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))))) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, ARI_1b, ARI_3x]⟩

/-- among men of whom the receiver does not already stand above: an unanswered deed, good or ill, lowers him -/
theorem E3a_follows_6 : ∀ x : Case, M1 x → ARI_1b x → SMI_7 x → (((((((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) → (x.other_low = true))) ∧ (((((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) → (x.other_low = true))))) := by
  intro ⟨v_good, _, v_like, v_more, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, _, v_above⟩
  simp only [M1, ARI_1b, SMI_7]
  revert v_good v_like v_more v_other_low v_above
  decide

/-- and the condition of this part can occur -/
theorem E3a_not_empty_6_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ ARI_1b x ∧ SMI_7 x ∧ (((True) ∧ (((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))))) :=
  ⟨⟨true, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, ARI_1b, SMI_7]⟩

/-- and the condition of this part can occur -/
theorem E3a_not_empty_6_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ ARI_1b x ∧ SMI_7 x ∧ (((True) ∧ (((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))))) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, ARI_1b, SMI_7]⟩

/-- everything here is true and the claim is false -/
theorem E3a_fails_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_1 x ∧ NIE_4 x ∧ ROU_8 x ∧ BAU_1 x ∧ BAU_3 x ∧ BAU_10 x ∧ (True) ∧ (¬ (((((((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) → (x.other_low = true))) ∧ (((((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) → (x.other_low = true)))))) :=
  ⟨⟨false, false, false, false, false, false, false, true, false, false, false, true, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_10, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_1, NIE_4, ROU_8, BAU_1, BAU_3, BAU_10]⟩

/-- everything here is true and the claim is false -/
theorem E3a_fails_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_1 x ∧ SMI_7 x ∧ ROU_8 x ∧ BAU_3 x ∧ BAU_10 x ∧ (True) ∧ (¬ (((((((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) → (x.other_low = true))) ∧ (((((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) → (x.other_low = true)))))) :=
  ⟨⟨true, false, false, false, false, false, false, false, true, false, false, false, false, false, false, true, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_1, SMI_7, ROU_8, BAU_3, BAU_10]⟩

/-- everything here is true and the claim is false -/
theorem E3a_fails_3 : ∃ x : Case, M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_1 x ∧ SMI_7 x ∧ ROU_8 x ∧ BAU_3 x ∧ BAU_10 x ∧ (True) ∧ (¬ (((((((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) → (x.other_low = true))) ∧ (((((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) → (x.other_low = true)))))) :=
  ⟨⟨true, false, false, true, false, false, false, false, true, false, false, false, false, false, false, true, false, false, false, false⟩, by simp [M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_1, SMI_7, ROU_8, BAU_3, BAU_10]⟩

/-- the same man is owed something and stands below -/
theorem E4a_follows_1 : ∀ x : Case, ARI_3x x → AQU_7 x → (((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) → (((x.doer_owes = true) ∧ (x.other_low = true))) := by
  intro ⟨v_good, _, v_like, _, _, _, _, v_doer_owes, _, _, v_other_low, _, _, _, _, _, _, _, _, v_above⟩
  simp only [ARI_3x, AQU_7]
  revert v_good v_like v_doer_owes v_other_low v_above
  decide

/-- and the condition of this part can occur -/
theorem E4a_not_empty_1_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ ARI_3x x ∧ AQU_7 x ∧ (((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) :=
  ⟨⟨false, false, false, false, false, false, false, true, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, ARI_3x, AQU_7]⟩

/-- the same man is owed something and stands below -/
theorem E4a_follows_2 : ∀ x : Case, AQU_7 x → SMI_7 x → (((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) → (((x.doer_owes = true) ∧ (x.other_low = true))) := by
  intro ⟨v_good, _, v_like, _, _, _, _, v_doer_owes, _, _, v_other_low, _, _, _, _, _, _, _, _, v_above⟩
  simp only [AQU_7, SMI_7]
  revert v_good v_like v_doer_owes v_other_low v_above
  decide

/-- and the condition of this part can occur -/
theorem E4a_not_empty_2_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ AQU_7 x ∧ SMI_7 x ∧ (((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) :=
  ⟨⟨false, false, false, false, false, false, false, true, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, AQU_7, SMI_7]⟩

/-- everything here is true and the claim is false -/
theorem E4a_fails_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_3x x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_12 x ∧ SMI_1 x ∧ SMI_7 x ∧ NIE_4 x ∧ ROU_8 x ∧ BAU_1 x ∧ BAU_3 x ∧ BAU_10 x ∧ (((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) ∧ (¬ (((x.doer_owes = true) ∧ (x.other_low = true)))) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_3x, ARI_10, SPI_9, SPI_12, AQU_2, AQU_12, SMI_1, SMI_7, NIE_4, ROU_8, BAU_1, BAU_3, BAU_10]⟩

/-- everything here is true and the claim is false -/
theorem E4a_fails_2 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_7 x ∧ AQU_12 x ∧ SMI_1 x ∧ NIE_4 x ∧ ROU_8 x ∧ BAU_1 x ∧ BAU_3 x ∧ BAU_10 x ∧ (((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) ∧ (¬ (((x.doer_owes = true) ∧ (x.other_low = true)))) :=
  ⟨⟨false, false, false, false, false, false, false, true, false, false, false, true, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_10, SPI_9, SPI_12, AQU_2, AQU_7, AQU_12, SMI_1, NIE_4, ROU_8, BAU_1, BAU_3, BAU_10]⟩

/-- where the doer has paid what he owes, an injured man who has not answered himself still stands below -/
theorem H1_follows_1 : ∀ x : Case, ARI_3x x → (((((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) ∧ (¬ (x.doer_owes = true)))) → (x.other_low = true) := by
  intro ⟨v_good, _, v_like, _, _, _, _, v_doer_owes, _, _, v_other_low, _, _, _, _, _, _, _, _, v_above⟩
  simp only [ARI_3x]
  revert v_good v_like v_doer_owes v_other_low v_above
  decide

/-- and the condition of this part can occur -/
theorem H1_not_empty_1_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ ARI_3x x ∧ (((((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) ∧ (¬ (x.doer_owes = true)))) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, ARI_3x]⟩

/-- where the doer has paid what he owes, an injured man who has not answered himself still stands below -/
theorem H1_follows_2 : ∀ x : Case, SMI_7 x → (((((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) ∧ (¬ (x.doer_owes = true)))) → (x.other_low = true) := by
  intro ⟨v_good, _, v_like, _, _, _, _, v_doer_owes, _, _, v_other_low, _, _, _, _, _, _, _, _, v_above⟩
  simp only [SMI_7]
  revert v_good v_like v_doer_owes v_other_low v_above
  decide

/-- and the condition of this part can occur -/
theorem H1_not_empty_2_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ SMI_7 x ∧ (((((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) ∧ (¬ (x.doer_owes = true)))) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, SMI_7]⟩

/-- the condition of the claim, or of one part of it, can no longer occur -/
theorem H1_empty_1 : ∀ x : Case, AQU_7 x → (((((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) ∧ (¬ (x.doer_owes = true)))) → (False) := by
  intro ⟨v_good, _, v_like, _, _, _, _, v_doer_owes, _, _, _, _, _, _, _, _, _, _, _, v_above⟩
  simp only [AQU_7]
  revert v_good v_like v_doer_owes v_above
  decide

/-- everything here is true and the claim is false -/
theorem H1_fails_1 : ∃ x : Case, M1 x ∧ M2 x ∧ M3 x ∧ M4 x ∧ M5 x ∧ HOB_1 x ∧ HOB_6 x ∧ ARI_1b x ∧ ARI_10 x ∧ SPI_9 x ∧ SPI_12 x ∧ AQU_2 x ∧ AQU_12 x ∧ SMI_1 x ∧ NIE_4 x ∧ ROU_8 x ∧ BAU_1 x ∧ BAU_3 x ∧ BAU_10 x ∧ (((((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.above = true)))) ∧ (¬ (x.doer_owes = true)))) ∧ (¬ (x.other_low = true)) :=
  ⟨⟨false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false⟩, by simp [M1, M2, M3, M4, M5, HOB_1, HOB_6, ARI_1b, ARI_10, SPI_9, SPI_12, AQU_2, AQU_12, SMI_1, NIE_4, ROU_8, BAU_1, BAU_3, BAU_10]⟩

/-- The meek man tends to forgive an injury rather than avenge it -/
theorem ARI_4_ruled_out_1 : ∀ x : Case, M5 x → AQU_7 x → (((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (x.settled = true))) → (False) := by
  intro ⟨v_good, _, v_like, _, _, _, _, v_doer_owes, v_other_owes, _, _, _, _, _, _, _, _, v_settled, _, _⟩
  simp only [M5, AQU_7]
  revert v_good v_like v_doer_owes v_other_owes v_settled
  decide

/-- A good man need not lend in return to a bad man who has lent to him -/
theorem ARI_14_ruled_out_1 : ∀ x : Case, SPI_12 x → (((x.good = true) ∧ (¬ (x.ought = true)))) → (False) := by
  intro ⟨v_good, _, _, _, _, _, _, _, _, _, _, _, _, _, _, v_ought, _, _, _, _⟩
  simp only [SPI_12]
  revert v_good v_ought
  decide

/-- sometimes the injured person has a duty to avenge the wrong done to him -/
theorem AQU_11_ruled_out_1 : ∀ x : Case, SPI_9 x → (((¬ (x.good = true)) ∧ (x.ought = true))) → (False) := by
  intro ⟨v_good, _, _, _, _, _, _, _, _, _, _, _, _, _, _, v_ought, _, _, _, _⟩
  simp only [SPI_9]
  revert v_good v_ought
  decide

/-- even who gives back ten times as much may still be guilty of the blackest ingratitude -/
theorem SMI_9_ruled_out_1 : ∀ x : Case, M1 x → NIE_4 x → BAU_1 x → (((((x.good = true) ∧ (x.more = true))) ∧ (x.other_owes = true))) → (False) := by
  intro ⟨v_good, _, v_like, v_more, _, _, _, _, v_other_owes, _, v_other_low, _, _, _, _, _, _, _, _, _⟩
  simp only [M1, NIE_4, BAU_1]
  revert v_good v_like v_more v_other_owes v_other_low
  decide

/-- a justice grown strong lets those who cannot pay go free -/
theorem NIE_2_ruled_out_1 : ∀ x : Case, M5 x → AQU_7 x → (((((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.able = true)))) ∧ (x.settled = true))) → (False) := by
  intro ⟨v_good, _, v_like, _, _, v_able, _, v_doer_owes, v_other_owes, _, _, _, _, _, _, _, _, v_settled, _, _⟩
  simp only [M5, AQU_7]
  revert v_good v_like v_able v_doer_owes v_other_owes v_settled
  decide

/-- the strong man forgets an insult without having avenged it -/
theorem NIE_10_ruled_out_1 : ∀ x : Case, M5 x → AQU_7 x → (((((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (¬ (x.other_hates = true)))) ∧ (x.settled = true))) → (False) := by
  intro ⟨v_good, _, v_like, _, _, _, _, v_doer_owes, v_other_owes, _, _, _, v_other_hates, _, _, _, _, v_settled, _, _⟩
  simp only [M5, AQU_7]
  revert v_good v_like v_doer_owes v_other_owes v_other_hates v_settled
  decide

/-- The great-minded man overlooks wrongs and is not lowered by it -/
theorem ARI_15_ruled_out_1 : ∀ x : Case, SMI_7 x → (((((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (x.above = true))) ∧ (¬ (x.other_low = true)))) → (False) := by
  intro ⟨v_good, _, v_like, _, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, _, v_above⟩
  simp only [SMI_7]
  revert v_good v_like v_other_low v_above
  decide

/-- A gallant man, sure of his courage, takes no notice of an insult and loses nothing -/
theorem HOB_14_ruled_out_1 : ∀ x : Case, SMI_7 x → (((((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (x.above = true))) ∧ (¬ (x.other_low = true)))) → (False) := by
  intro ⟨v_good, _, v_like, _, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, _, v_above⟩
  simp only [SMI_7]
  revert v_good v_like v_other_low v_above
  decide

/-- To let wrong-doers go is the privilege of the strongest -/
theorem NIE_13_ruled_out_1 : ∀ x : Case, SMI_7 x → (((((((¬ (x.good = true)) ∧ (¬ (x.like = true)))) ∧ (x.above = true))) ∧ (¬ (x.other_low = true)))) → (False) := by
  intro ⟨v_good, _, v_like, _, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, _, v_above⟩
  simp only [SMI_7]
  revert v_good v_like v_other_low v_above
  decide

/-- A benefit from an acknowledged superior is no new depression -/
theorem HOB_15_ruled_out_1 : ∀ x : Case, BAU_1 x → (((((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (¬ (x.equal = true)))) ∧ (¬ (x.other_low = true)))) → (False) := by
  intro ⟨v_good, v_equal, v_like, _, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, _, _⟩
  simp only [BAU_1]
  revert v_good v_equal v_like v_other_low
  decide

/-- A benefit from an acknowledged superior is no new depression -/
theorem HOB_15_ruled_out_2 : ∀ x : Case, NIE_4 x → (((((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (¬ (x.equal = true)))) ∧ (¬ (x.other_low = true)))) → (False) := by
  intro ⟨v_good, v_equal, v_like, _, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, _, _⟩
  simp only [NIE_4]
  revert v_good v_equal v_like v_other_low
  decide

/-- A benefit from an acknowledged superior is no new depression -/
theorem HOB_15_ruled_out_3 : ∀ x : Case, M1 x → ARI_1b x → (((((((x.good = true) ∧ (¬ (x.like = true)))) ∧ (¬ (x.equal = true)))) ∧ (¬ (x.other_low = true)))) → (False) := by
  intro ⟨v_good, v_equal, v_like, v_more, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, _, _⟩
  simp only [M1, ARI_1b]
  revert v_good v_equal v_like v_more v_other_low
  decide

/-- Who overpays is no longer the lower one -/
theorem ARI_16_ruled_out_1 : ∀ x : Case, NIE_4 x → (((((x.good = true) ∧ (x.more = true))) ∧ (¬ (x.other_low = true)))) → (False) := by
  intro ⟨v_good, _, _, v_more, _, _, _, _, _, _, v_other_low, _, _, _, _, _, _, _, _, _⟩
  simp only [NIE_4]
  revert v_good v_more v_other_low
  decide

end Readings
