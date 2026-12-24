# What can several observers all know about a quantum history?

**Question.** Observers hold separate pieces of an environment that has recorded a quantum system. What can they all learn, and what does sharing cost? Can one source posing as two be caught?

**Short answer.** They can all learn the value the environment copies. The more people can know it, the less anyone can learn about the complementary property (the phase). Asking two complementary questions exposes one source posing as two, but only for a signal prepared for the test, not for records of ordinary past events.

This is known physics computed in small cases; no priority is claimed.

## A. Sharing one fact uses up another (`a_fragments.py`)

One system qubit is copied imperfectly into environment qubits. Each observer holds a private piece that names the value with 99% success. Phase success is for someone holding the system plus one piece; 50% is guessing.

| Observers | Phase success | Interference left when all pieces are out of reach |
|---|---|---|
| 1 | 100% | 0.199 |
| 2 | 60.0% | 0.040 |
| 5 | 50.1% | 0.0003 |

One absent observer already holds phase success to 60%. Without the system, pieces give exactly 50%.

General rule: (value knowledge outside)² + (phase knowledge inside)² ≤ 1 [1]. 600 random entangled environments never exceeded it.

## B. Histories (`b_histories.py`)

A qubit is turned and recorded three times, by three environment qubits each time. Histories differing at d times but ending alike interfere by c^(3d), where c is the overlap of the two record states.

| c | Interference, d=1 | One observer names all three values | P(final 0) after two turns; adding the two paths gives 0.5 |
|---|---|---|---|
| 1 (no record) | 1 | 12.5% (guessing) | 0 |
| 0.9 | 0.729 | 37.0% | 0.136 |
| 0.4 | 0.064 | 88.0% | 0.468 |

Without records, the in-between values have no ordinary probabilities.

Records do not select a single story. Around one recording, both "value before and after" and "X-value before and after" (X is the complementary property) are perfectly consistent, yet merging them gives maximal interference. The difference is who can know them. With eight qubits and c = 0.4:

| Qubits held | Names the value | Names whether X changed |
|---|---|---|
| 1 | 95.8% | 50.1% |
| 7 | nearly 100% | 70% |
| 8 | nearly 100% | 100% |

So the first story can be common knowledge; the second needs everything in one place. Riedel, Zurek and Zwolak make this point generally [2].

## C. One source posing as two (`c_two_lanes.py`)

Earlier in this project, a copier who added noise was indistinguishable from an honest witness by two classical reports.

**Quantum test.** A verifier sends each claimed witness a qubit in the same random state, then names one of two complementary bases. Both must report the bit. A copier received only one qubit.

**Limit.** With error rates eA and eB, (1−2eA)² + (1−2eB)² ≤ 1, so eA + eB ≥ 0.293.

*Proof.* Purify the verifier's qubit. A's correlation in one basis and B's in the other are averages of anticommuting ±1 observables, so their squares sum to at most 1. There are two such pairs; add them as vectors. This is close to known monogamy results [3, 4].

A grid search and 300 random strategies never exceeded it; two explicit copiers reach it.

Rounds needed for at most 1% error both ways:

| Honest error | Simplest copier (exact) | Any copier (upper bound) |
|---|---|---|
| 0 | 30 | 30 |
| 5% | 142 | 202 |
| 10% | 820 | 1,100 |
| 14.6% or more | this error count fails | this error count fails |

Sampling (20,000 runs) agreed. Counts above 400 are rounded up by at most 20.

**Assumptions, and what fails without them**

- *Two bases, named only after the qubits are out of reach.* With one basis, or a basis known early, a copier with a perfect reading who adds noise matches honest reports exactly.
- *No contact between naming and answering.* Otherwise one qubit serves both.
- *Limited silence.* Speaking only after a lucky basis guess gives zero errors at 50% silence. At 5% honest error, this attack wins above about 40% silence. See [5].
- *The verifier prepares the states and the source got one qubit.* A source that received both passes. The test counts receptions, not people.

## What does not follow

Two honest witnesses of a natural record know the value perfectly and the phase not at all. Their average error is 25%, so the test calls them copiers. In a sense they are: both read copies of one system. So this test cannot audit testimony about past events.

The couplings were chosen by hand, so nothing here shows which facts nature copies.

## Wrong predictions (`PLAN.md`)

- Records would destroy the rival X-history. They did not.
- "Both right" would be the best score. It fails above 7.6% honest error; counting errors works up to 14.6%.
- 60 to 100 rounds at 5% error. It takes 142 to 202.
- Added noise would hide a quantum copier. It only adds errors.
- 30% silence would ruin the test at 5% error. This attack does not.

## Sources opened

1. De Zela, arXiv:1305.0861, eqs. 1–3.
2. arXiv:1312.0331, abstract and Appendix A. Related: Strasberg, arXiv:2610.09845, abstract, Sec. V.
3. Tomamichel et al., arXiv:1210.4359, Theorem 3 (0.8536ⁿ).
4. Toner and Verstraete, quant-ph/0611001, Theorem 1.
5. Escolà-Farràs and Speelman, arXiv:2212.03674, Sec. 2.1.
