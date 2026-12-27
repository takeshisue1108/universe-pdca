# Catalogues and dated survivors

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



The linked [full research report](../../reports/2026-12-27-chatgpt-r17/report.md), [source record](../../reports/2026-12-27-chatgpt-r17/sources.md) and [formal audit](../../reports/2026-12-27-chatgpt-r17/audit17.py) preserve the wider assumptions and reproduction instructions.
