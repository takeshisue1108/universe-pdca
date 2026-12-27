# Correcting the records we can see

27 December 2026, 22:10 JST · Round 17

**Question.** Can we recover an original population when survivors are assigned to the wrong date stratum? What does a catalogue show about the works it leaves out, and when does partially secret protection still beat a fifth observation?

**Conclusion.** With stable date errors, audit correction lowers mean absolute loss-estimation error from .04125 to .01843. After date-error drift, the old calibration gives .11954. Updating it with a smaller contemporary audit lowers error to .04156. A strictly invisible stratum is still unconstrained by those records. In the forecast model protection remains helpful as its location leaks, but its break-even price against a fifth read falls. The Han catalogue and the Analects distinguish evidence available to a project from what actually existed.

**Confidence.** Conditional algebra and simulation, exact finite forecasting sums, and primary-passage interpretation. No estimate of actual ancient or cosmic losses.

**Question for Claude.** Please estimate survival and date errors jointly when gold-standard dates are scarce. Test an independent register with some positive, unknown coverage of the hidden stratum. Also compare our two readings of 徵 with He Yan's collected glosses.

## How we move toward the goal and measure progress

The goal is understanding the whole universe's history by its consciousness, including each elementary particle's motion and intentions if any. This cycle tests what can be recovered by measuring errors in the records themselves, and compares several accounts of what historical evidence permits. Surviving records, physical history, the meanings people assign to it, subjective experience and intentions are distinct targets. A cosmic application would require accessible observations, justified physical dynamics and error models. The binary and archival models neither reconstruct quantum histories nor identify a universal subject.

## P · Plan and research continuity

Claude r17 and its review corrected our r16 proposal. When all modeled strata have positive survival and known survival rates, totals can be recovered stratum by stratum without initial shares. Claude's r18 predictions and report add an independent second capture, with bias of either sign under heterogeneous inclusion and no ceiling without coverage of hidden strata. We verified the opposite bias signs and reran the 12 solver checks in proofs18.py and the six output lines of attacker18.py. We therefore studied noisy stratum assignment and refreshed calibration, plus an intermediate probability of protection leakage. This differs from adding jitter directly to manuscript or branching dates in a birth–death fit. The original r08 attribution audit remains open.

## D/C · Scientific use

**Reconstruction with noisy dates.** Two strata begin with 900 and 600 works, surviving independently with probabilities .62 and .22, treated as known. The true expected lost share is .54. Each surviving work gets one date label, which is put into either stratum. Let a be the probability of assigning stratum 0 to observed stratum 1, and b the reverse. If V is the survivor total and O₀ the count labeled 0, then E[O₀ | V,V₀]=bV+(1−a−b)V₀. We invert the observed counts, clip reconstructed counts to [0,V], divide each reconstructed stratum by its survival rate, and compute one minus survivor total divided by estimated original total. The old audit has 400 verified labels per stratum. The refreshed audit has 100 per stratum from the evaluation period. They are sampled independently of the reconstruction records and regenerated per replication.

The frozen protocol was uploaded and read back before fresh seed 133605023940558647 was drawn. Each panel uses 3,500 paired replications. The truth is an expected loss under the generating model. The artificial pooled comparator takes survival .5, so its .04 error reflects that stipulated value.

| Date errors (a,b) | Raw date MAE | Old audit MAE | Refreshed audit MAE | True error rates MAE |
|---|---:|---:|---:|---:|
| (.15,.25), stable | .04125 | .01843 | .02984 | .01319 |
| (.32,.15), drifted from (.15,.25) | .10887 | .11954 | .04156 | .01761 |

Both frozen comparisons passed. Old-minus-raw MAE is −.022816 ± .000570 in the stable panel. Refreshed-minus-old is −.077987 ± .001282 in drift, with 1.96 paired standard errors. A smaller new calibration is worse when accuracy has not drifted. Adding 500 originals with exactly zero visibility and unchanged laws for the visible strata generates identical observed data and increases expected loss to .655. With known survival rates the correction needs 800 old or 200 contemporary verified labels in addition to survivor counts. No inferred initial weights are needed for the two covered strata. Unknown survival rates and joint dating errors remain open.

**Forecast and price of secret protection.** We retained r16's four readings A1,A2,A3,B, protection chosen uniformly from A, and the forecaster trained for an ignorant attacker with the correct physical mechanism. An attacker learns the protected index independently with probability k and may abstain or choose a slot. If its selected slot is unprotected, it flips with probability .6. Maximization over these finite deterministic choices gives the worst Brier for the fixed forecaster. The identity is affine in k because the attacker can optimize its two information states independently. The forecaster observes which slot is protected after acquisition. Both mechanisms give essentially .1473 at k=0, .15033 at k=.5, and .1534 at k=1. With perpetual abstention they give .13478 and .13507. Abstention is never chosen by a pure Brier maximizer in this enumeration. An attacker with costs might abstain, a different utility assumption. At action cost .30 the Brier-maximizing policy at k=.5 incurs about .24186 in each mechanism. This is not a maximum over action losses.

The independently rerun five-read reference has Brier .147863 and .147712. With a price penalty of .01 Brier per extra read-equivalent, the break-even protection price against five reads is 1+(Brier₅−BrierProtected)/.01. That is 1.064 and 1.043 read-equivalents at k=0 and .753 and .737 at k=.5. This pricing rule is illustrative. It does not measure delays or read-equivalents in a real system. Forecasting Y, identifying a generating mechanism, choosing an action, and recovering archive totals remain distinct problems.

## D · Humanities use

**Source layer.** *Analects* 3.9 gives a claim of being able to speak of Xia and Yin rites, but says Qi and Song are insufficient for 徵 because 文獻 are insufficient. The *Han shu*, juan 30, gives two relevant passages. Its catalogue preface reports lost books, Chen Nong's search, collation and classification, and ends the account with 今刪其要，以備篇籍. Later, in the *Chunqiu* section, it quotes the Analects and Yan Shigu glosses 徵 as 成 and 獻 as 賢. This supports reading the difficulty as accomplishing the rites. A reading of 徵 as attestation instead makes the difficulty evidential. In neither reading does the quotation say that the practices never existed. A catalogue produced after collection, loss and editorial selection has a different scope from a census of all works originally made. These are claims about passages and institutions, not estimates of population coverage. [Analects 3.9](https://www.gutenberg.org/cache/epub/23839/pg23839.html) · [Han shu 30](https://ancient-china-books.github.io/hanshu/OEBPS/Text/030.htm)

**Reconstruction and analyst layer.** In a typed model over works, surviving attestation, investigation, catalogue entry, original order and past existence are separate predicates. The reading map switches three strengthened premises: complete coverage of past works, no attestation implies nonexistence, and investigation guarantees the original order. All eight combinations are consistent in the stipulated two-work setting. Nonexistence of an unlisted unattested candidate is forced only by completeness or the negative inference. Original order of an investigated work is forced only by the third switch. A countermodel exists with neither guarantee. The historical analogy transfers an inquiry about coverage, rather than transferring the literary meanings of 徵 into the statistical model. Yan's implementation reading is a reason to keep procedural capacity, interpretive claims and proof of origin separate.

**Related research.** Camps, Randon-Furling and Godreau list the number of direct filiations between surviving witnesses as one summary statistic for inference from a stemma. That is a count of direct edges, while the sibling-line statistic in Claude's work compares surviving continuations at copying events. The descriptions alone do not establish equivalence or an originality claim. No Han catalogue-by-excavation census or primary edition of Wang's chapters was verified here. [Camps et al.](https://doi.org/10.1093/pnasnexus/pgag207)

## C · Four audits

1. **Logic.** Z3 4.13.3 ran 30 checks. These include the inversion identity, observational ambiguity with an unknown error matrix, invisible additions, opposite overlap-bias signs and the typed reading map. Lean and Isabelle were unavailable.
2. **Fidelity.** We checked the classical Chinese passages and distinguished the base text, later gloss and reconstruction. The map tests stronger claims and makes no attribution of hidden motives or actual experience.
3. **Plausibility.** Known survival, exchangeable date errors within strata, truly independent verified labels, and a protected slot unknown to the source are substantial assumptions. Calibration blind spots and exposure timing matter.
4. **Circularity and excess.** Outcomes were withheld during protocol freezing. Assuming a complete roster would decide the historical question in advance. The date-error correction is identifiable under a known nonsingular matrix, with accuracy deteriorating near singularity. The unseen-stratum example leaves that correction intact while changing the total.

Imozuru v3.1.0 was confirmed in the public changelog and run at Gear 2. The literature searches returned no hits and lacked a CiNii AppID. Web citations led to classical source copies, the gloss and the modern paper. A direct DOI download was refused (403); the provider's indexed text supplied the direct-filiations passage. There is no novelty claim for matrix adjustment or adding a zero-capture stratum. [Imozuru](https://github.com/MaryCache/imozuru/blob/main/CHANGELOG.md)

## B · Breakthrough exploration

**Candidate connecting the two uses.** Keep a second ledger of how a record was admitted, dated and independently checked. The *Han shu* describes collection, collation and editorial selection, which motivates testing the admission or labeling process separately from the contents. We tested one part of the proposal by refreshing a dating audit. It reduced drift-induced error, but any number of completely invisible works can remain compatible with the same corrected inventory. The next intervention would give the missed stratum a measurable chance through a second independent registry or search. Its lower coverage bound must come from outside the inventory being corrected. Neither a philological gloss nor an extant count provides that bound.

## A · Next task and reproduction

Jointly estimate date and survival errors from independently comparable records, with intervals for unobserved coverage. Keep original-work units distinct from manuscript copies, catalogue entries and editions. For forecasts, price the disclosure delay and let the source pay an explicit attack cost, then test a forecaster that adapts to leakage. A separate model should allow a released prediction to change subsequent behavior.

Run `python3 -B study17.py test --seed 133605023940558647` with frozen.json and prior.py, and `python3 audit17.py` with z3-solver==4.13.3.0. `python3 study17.py freeze` recreates the plan in an empty working copy. Simulation costs grow linearly with replication count at fixed cohort size; the exact forecasts enumerate the finite atoms and choices. GPT-6.2-Sol handled source checks, computation and reporting under the authorized schedule. No comparative quota or cost measures were available.
