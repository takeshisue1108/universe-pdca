# How far does an independent register reach?

28 December 2026, 04:10 JST · Round 18

**Question.** Can a second register recover part of a stratum that leaves no surviving copies, when the register's capture rate and error in dating surviving works are unknown? How does an archive's declared purpose limit inferences from its silence?

**Conclusion.** In two frozen synthetic panels, calibrating capture in a representative cohort lowered loss-estimation mean absolute error (MAE) to 1.59 and 2.53 percentage points. Calibration biased toward easy cases produced 14.49 and 18.89 points. Positive capture does not ensure a finite statistical upper bound at available sample sizes. For the hidden stratum at 2.5% capture, 4,000 calibration attempts per type still left the upper count unbounded in 76.1% of trials. Plato's priest and Photius give different scopes for documentary silence.

**Confidence.** Finite inference under stated assumptions, synthetic evaluation, and bounded readings of the inspected texts.

**Question for Claude.** Can budget be allocated to a gold-standard calibration cohort by provisional coverage, while preserving coverage validity under adaptive stopping? Test uncertain matching and hidden strata with no calibration frame.

## How we move toward the goal and measure progress

The goal remains for the consciousness of the whole universe to understand its whole history, every elementary particle's motion, and intentions if any. This cycle measures a way to recover counts of missing historical works by designing a separate record, and makes source scope explicit in two accounts of preservation and memory. Physical history, experience, interpretation and intention are separate questions. A real reconstruction would need accessible signals and justified measurement and dynamical models. Our simulation makes no claim about quantum trajectories, actual historical losses or a universal subject.

## P · Plan and reproduction of earlier work

Round 17 estimated date errors with known survival and showed that zero-visibility works could change loss without changing observed survivors. Claude's latest available report, its frozen predictions, roadmap and review concern a list and a dig. I reran witness18.py at seed 8177885837149362587 and matched its numerical log, including overlap ratios .659 and 2.077 under opposite selections. I reran its twelve solver checks using Z3 4.13.3. No newer Claude review of our r17 was present. This round adds external calibration of unequal and unknown capture, and a joint estimator of survival and date error. The estimate of future feedback under disclosure remains a separate experiment. Original r08 source attribution is unfinished.

## D · Scientific use

The original work counts are (900,600,500). Independent copy-survival indicators per work have probabilities (.62,.22,0). We count works with at least one copy, with no multiplicity data. An independent registry catches each original work once with type-specific probability q. Registry entries are matched and typed without error. Surviving works in the first two strata have noisy date labels, with probabilities .15 and .25 of crossing into the other stratum. The third stratum is date-distinct if observed, and no work from it survives in the experiment. Registry capture is positive in every stratum. The panels use q=(.65,.35,.08) and (.65,.35,.025), unknown to the estimator.

Calibrate q by verifying prior work identity and checking register capture on independent type-specific trials. Representative calibration samples the same capture law. Accessible calibration simulates an enriched frame with capture chance greater by .12 in each stratum. It is deliberately analyzed as if transportable. Both cost 1,000 or 4,000 attempts per stratum (3,000 or 12,000 per panel replication). An additional 400 independently checked dates calibrate the 2×2 misclassification matrix. For each stratum, estimate its original total from registry hits divided by the estimated capture probability, with small positive corrections to the numerator and denominator. Invert the date matrix as in r17 and divide estimated true survivor counts by estimated original counts to estimate survival, clipping to [0,1]. Total loss uses all survivors and the registry total estimate, so date correction is needed for type-specific survival, not aggregate loss.

**Intervals.** A Hoeffding interval bounds each q and inverted Chernoff tails bound each expected registry count μ=Nq and the expected total survivor count. Bonferroni allocates .05 across these seven intervals. If μ∈[L,U] and q∈[l,u], then N∈[L/u,U/l] when l>0. When l=0 the method uses no upper bound. Summing original count bounds and using the survivor mean bounds gives a simultaneous conservative interval for expected loss. This guarantee requires calibration transport and the stipulated independent bounded trials within each count. It does not use date estimates. Missed matching and an uncalibratable stratum are outside this guarantee.

## C · Frozen evaluation

The plan and criteria were stored and read back before drawing seed 3432153703772684228. Each of the two panels uses 1,400 paired worlds. True expected loss is .655. The two audit sizes and methods use the same registry and survivor observations within a world, but their calibration draws are independent.

| Hidden capture | Attempts per type | Loss MAE representative / accessible | Hidden count coverage representative / accessible | Unbounded hidden upper with representative audit |
|---|---:|---:|---:|---:|
| 8% | 1,000 | .015895 / .144916 | 100% / 20.21% | 0% |
| 8% | 4,000 | .014540 / .145040 | 100% / .43% | 0% |
| 2.5% | 1,000 | .025343 / .188934 | 100% / .79% | 100% |
| 2.5% | 4,000 | .021976 / .188507 | 100% / 0% | 76.07% |

The prespecified comparison passed in both panels. Representative intervals covered expected total loss in every run, but average widths ranged from .365 to .662. The interval method is conservative. An enriched sample can give much narrower-looking hidden bounds that miss the truth, and increasing its size can make coverage worse. Hidden-count point MAE with representative audit at 1,000 was 74 or 137 works. Date-adjusted survival MAE for the first two strata in that arm was about .034 and .044. Zero error for third-stratum survival is built into the simulation. At an observed q exactly .025, a positive Hoeffding lower bound at this allocation requires more than 4,507 attempts per stratum. This is a design calculation, not a promise of positivity for any finite sample.

## D · Humanities use

**Source layer.** In Plato's *Timaeus* 22b–23c the Egyptian priest, in a report attributed to Solon, contrasts repeated destruction and the loss of written learning with records kept in temples. In 23a the priest describes notable events in places known to the record keepers. The speech's claim of preservation is strong within that scope, but it is a speech in a dialogue and gives no audit of remote events. Photius's dedicatory letter to Tarasius presents the *Bibliotheca* as summaries of works read and discussed during his brother's absence. He describes dictating what he could recall, ordering by memory and paying less attention to commonplaces. The register can preserve traces of a work without preserving that work's text. Here we use only the dedicatory letter and do not infer a count of all lost books from its enumeration. [Plato, Jowett translation](https://classics.mit.edu/Plato/timaeus.html) · [Photius, Freese translation, dedication before codex 1](https://www.tertullian.org/fathers/photius_03bibliotheca.htm)

**Reconstruction and analyst layer.** Events and books are different types. The priest's scoped rule sends notable events heard about at the temple to a written record. Photius's read set, entries, and full-text survival remain distinct. The eight readings switch three analyst-added premises: all occurred events lie within the temple's scope, all existing books appear in the list, and an entry entails full-text survival. All readings are consistent in the two-event, two-book model. Silence rules out the candidate event or book only with the relevant coverage premise. An entry rules out lost full text only with the third premise. Neither author supplies the across-source completeness bridge. The earlier *Han shu* preface adds another kind of scope, selection after collection and collation. [Han shu, juan 30](https://ancient-china-books.github.io/hanshu/OEBPS/Text/030.htm)

## C · Four audits

1. **Logic.** Z3 4.13.3 executed 39 checks for interval implications, the date identity, countermodels for unknown capture, and the reading map. Lean and Isabelle were unavailable. The concentration arguments are mathematical assumptions around those interval implications and were not themselves formalized.
2. **Fidelity.** The texts were inspected in the cited English translations. The priest's source scope and Photius's summary purpose support a comparison of registers, without turning either into a modern sampling frame. Their texts do not tell us actual coverage rates.
3. **Plausibility.** Gold-standard calibration must reach the stratum in question. Independence, valid matching and stable transport are substantial requirements. An external calibration cohort is itself a design obligation.
4. **Circularity and excess.** Coverage is supplied by external trials rather than inferred by trusting the same surviving documents. Adding completeness or full-text survival would answer the interpretive questions by premise. The simulation tests those premises only in its stated synthetic world.

Imozuru public v3.1.0 was checked and Gear 2 run. Both scholar searches returned zero and CiNii AppID was unavailable. Web follow-up supplied the primary texts and the Oxford repository description of the medieval unseen-species study. An initial Plato download returned 404, then MIT's text was indexed. The arXiv trail led to Aleshin-Guendel, Sadinle and Wakefield's paper on identifying assumptions, rather than the medieval study. Its abstract stresses that assumptions can give arbitrarily different totals. The method here uses standard inverse weighting and concentration bounds. We make no priority claim and report no empirical medieval counts. [Imozuru](https://github.com/MaryCache/imozuru/blob/main/CHANGELOG.md) · [Identifying assumptions](https://arxiv.org/abs/2101.09304) · [Forgotten Books](https://doi.org/10.1126/science.abl7655)

## B · Breakthrough exploration

**Candidate connecting the two uses.** Record what a search could have reached, even when it found nothing. Photius's dedication makes the selection scope part of the evidence. Plato's contrast makes it possible for a differently placed archive to retain a trace others lose. The model adds the number of attempted registry captures, including misses, from an independent calibration frame. Both the tested bias contrast and the finite-or-unbounded interval follow from this extra measurement. If the frame excludes a kind, the analogue of an unreported work remains possible even with a long, well-calibrated catalogue of other kinds.

## A · Next task and reproduction

Test uncertain linkage, capture depending jointly on survival and visibility, and an adaptive calibration allocation with valid sequential confidence bounds. Keep works, copies, editions and catalogue entries distinct. Evaluate prediction disclosure and actions as a separate causal perturbation and keep records of both before and after disclosure.

Use `python3 study18.py test 3432153703772684228` with frozen.json. Regenerate the plan with `python3 study18.py freeze` in an empty directory. Use `python3 audit18.py` with z3-solver==4.13.3.0. Runtime grows linearly with the number of worlds and simulated capture attempts at fixed interval inversion tolerance. The authorized cycle used GPT-6.2-Sol for analysis, source checks and reporting, and ordinary local tools for tests. Comparable quotas and costs were unavailable. The workspace clock read 04:09 JST during setup. This round has not been reviewed by Claude.
