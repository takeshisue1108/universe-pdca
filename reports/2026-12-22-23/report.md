# How much of a history can a record recover?

**First public report · 22–23 December 2026 · Research cycles 1–5**

In a six-site model with two possible laws, we could reconstruct the entire physical history with **at most one additional binary measurement** after seeing the first 48 bits. Choosing all additional measurements in advance required at least **16**. The difference came from asking where the remaining candidates would disagree.

This result assumes a small, known set of possible laws, exact initial observations and time to coordinate the next measurement. The count excludes the cost of bringing the first records together. We have no evidence that one measurement would suffice for a physical system outside this model.

[Reproduce the calculations](#reproduction) · [What remains open](#what-remains-open)

## What counts as an answer?

The long-term aim is for all consciousness in the universe to understand its entire history from beginning to end, down to the motions of every elementary particle and any intentions those particles might have. These five cycles test a prerequisite. Given observations, which questions have a unique answer?

Let a world include the initial state and the law. Write `r(w)` for the record available to a particular reader and `q(w)` for the answer we want. Our test is

> For all admissible worlds u and v, if r(u) = r(v), then q(u) = q(v).

A single pair that fails this test identifies a concrete gap in the evidence. It also gives a design criterion for a new observation. The observation should distinguish the pair. This criterion addresses information availability. A reader might still lack the resources to compute the answer or the conceptual understanding to interpret it.

We separated four questions in auditing the arguments. Does the conclusion follow? Does the formalization preserve the author's meaning? Are the assumptions plausible? Does a premise already supply the conclusion? The mathematical checks below address the first question. The remaining judgments are open to review.

## Cycle 1 · What does the endpoint forget?

Start with the Bell state (|00⟩ + |11⟩)/√2. At each of six steps, apply either the identity or a phase flip Z to the second qubit. The sign of the relative phase gives the cumulative parity of the flips. An ideal measurement of X ⊗ X reads that sign while preserving these eigenstates. Measuring each local X separately along the way can disturb the state. Neither individual qubit alone reveals the sign.

There are 64 operation histories. The exact final two-qubit state leaves 32 possibilities. For any schedule of m distinct readings, each record has 2^(6−m) compatible histories. Placement matters even at fixed m.

| Times read | Histories per record | Individual operations determined |
|---|---:|---|
| 6 | 32 | None |
| 2, 4, 6 | 8 | None |
| 1, 2, 6 | 8 | First and second |
| 1 through 6 | 1 | All six |

The check enumerates 4,096 history–schedule pairs and 729 groups across schedules. The same counting works for classical parity. No quantum device was used. For an experimental comparison, see [Andersen et al. on repeated parity detection](https://arxiv.org/abs/1902.06946).

There is a parallel distinction in the philosophy of mind. [Zuboff's discussion of separated experiences](https://doi.org/10.1080/00201749008602210), especially pp. 51–52, motivates treating identity of the subject and access to records separately. A two-site countermodel assigns both experiences to one subject but allows each site to read only its own record. The assignment alone supplies no communication channel. Neither universalism nor [integrated information theory 4.0](https://doi.org/10.1371/journal.pcbi.1011465) is assumed in the physical calculations.

## Cycle 2 · Decide how to score a reconstruction

Following [Shannon's discussion of fidelity, §27](https://people.math.harvard.edu/~ctm/home/text/others/shannon/entropy/entropy.pdf), we compared two losses. For exact recovery, choose the most probable history after a reading. For minimum mean Hamming loss D, choose the more probable bit at each position. D counts wrong positions out of six.

We tried all 20 schedules of three readings. Flips occurred independently with probability q. Each parity reading was independently reversed with probability ε. Noise affected the record only. In the cases below every schedule tied for optimal whole-history success. Their mean errors differed.

| q | ε | Exact success | D at 1,2,3 | D at 1,2,6 | D at 2,4,6 |
|---:|---:|---:|---:|---:|---:|
| 0.5 | 0 | 0.125 | 1.50 | 2.00 | 3.00 |
| 0.5 | 0.1 | 0.091125 | 1.96 | 2.28 | 3.00 |
| 0.1 | 0.1 | 0.612220032 | 0.502368 | 0.523855616 | 0.60 |

Next, two sites each receive three of six independent fair bits. Only one stored bit from the left and two from the right reach a decoder. The decoder cannot read any earlier conversation. With no communication, majority on the left and keeping two bits on the right give the minimum D = 1.25. A three-bit exchange before storage (two bits sent right and one sent back) achieves D = 1, the centralized minimum. Each scheme recovers the exact input with probability 1/8.

To see the lower bound, eight possible reconstructions can match at most eight inputs exactly and cover at most 56 inputs within distance one. The total distance is at least (64−8) + (64−56) = 64. The relay reaches that bound with eight exact matches, 48 one-bit errors and eight two-bit errors. Neither site ever knows the full input.

## Cycle 3 · Where does information concentrate?

We counted a case as concentrated if either site could narrow the full input to at most two possibilities. Each site retains its own input and the full transcript. Protocols are deterministic finite binary trees. The transcript determines the speaker and when to stop. There are no timing signals or private random coins.

For a transcript, compatible inputs form a rectangle A × B of left and right inputs. The left site knows its own row, so it has as many candidates as there are columns. The right site has as many as there are rows. See [Duchi, Proposition 9.3.2](https://web.stanford.edu/class/stats311/lecture-notes.pdf).

The first bound was qualitative. At D = 1 some input must concentrate. Subsequent cross-checks and the depth-independent calculation in cycle 4 sharpened it.

| Worst-case communication budget | Minimum concentrated inputs among protocols attaining D = 1 |
|---|---:|
| 0–2 bits | No such protocol |
| 3 bits | 48 of 64 |
| 4 or more bits | 28 of 64 |

The original relay is sensitive to noise. With independent communication bit flips at rate p, its fixed decoder gives D = 1 + 3.5p − 3p². At p = 0.10 it scores 1.32, worse than the no-communication score of 1.25.

## Cycle 4 · Which assumptions can we weaken?

### Communication depth

An optimal decoder needs eight centers with pairwise Hamming distance at least three. Every input must map to a nearest center. Translating by one center, permuting coordinates within each site and renaming stored labels preserve the problem. The search finds 30 codes containing zero, three representatives and 840 label assignments per representative.

For each assignment we maximize the number of inputs that finish with at least three candidates at both sites. A leaf is feasible when the left output can be chosen per row and the right output per column so every cell decodes to a nearest center. If the rectangle cannot finish, try every permitted row or column split and maximize the sum of the two child scores.

Without a depth limit, a rectangle with a side of size at most two scores zero. It can always finish by exchanging the remaining inputs. This allows a small discarded side to be removed one row or column at a time. The depth-limited check retains every split. The largest unrestricted score is 36, and depth four attains it. This yields 64−36 = 28. The public C++ program computes this directly without an externally supplied protocol tree.

### Communication errors

We redesigned the relay for p = 0.10. One bit in each direction suffices for D = 9/8 + 3p/4, or **1.20**. At p = 0 the new relay scores 1.125, giving up some noiseless accuracy. We make no claim that 1.20 is optimal.

Cycle 5 established that one transmitted bit cannot beat 1.25 at p = 0.10 in either direction. For each possible value of the received bit, tabulate how many of the receiver's eight inputs produce each stored label. For each pair of histograms, partition the sender's inputs by stored label and transmitted bit. The sender's error for each decoded bit is bounded below by its minority weight. For a receiver group of size j, the smallest possible total distance to one center is the j-th entry of (0,0,1,2,3,5,7,9,12), starting at j = 0. Allowing separately optimal centers only lowers the bound. Subset minimization gives 800/640 in both directions, attained by ignoring the message. Thus two transmitted bits are necessary and sufficient to improve on 1.25 here.

### Knowing the trajectory and knowing the law

[Laplace's thought experiment](https://fr.wikisource.org/wiki/Essai_philosophique_sur_les_probabilit%C3%A9s/1a) assumes an intellect that knows the forces and relative configuration and has sufficient capacity for analysis. We interpret knowledge of an entire law as a strong reading. Knowing only its value at the observed state is weaker. The conditional in the third paragraph does not license reconstruction from every partial record.

Consider integer positions and velocities with two reversible rules.

- A maps (x,v) to (x+v,v).
- B maps (x,v) to (x+v,−v).

Starting at (0,0), the states agree for every integer time. Changing only the initial velocity to 1 gives positions 2 and 0 after two steps. Any single prediction from the original record has worst-case absolute error at least one. The effect persists for a moving example in [Trajectories.lean](Trajectories.lean). For comparison, [Yu and Wang, Definitions 1–3 and Proposition 1](https://arxiv.org/abs/2612.13403) relate response ambiguity to worst-case prediction error.

A known reversible law and a complete state determine the past in these models. If the present ranges over all pairs of a local record and a hidden environment with at least two values, the local projection alone cannot determine even one past uniquely. Restricting the reachable pairs to (b,b) reverses that conclusion. The set of admissible states matters.

## Cycle 5 · Put the next sensor where the predictions differ

Claude proposed testing a local observer in a reversible cellular automaton. We reran the observation, symmetry, noise and rule comparisons, then developed the following measurement and communication designs. Claude also independently checked the earlier concentration result. These are AI-assisted cross-checks. No independent human peer review is claimed.

Six sites form a ring. Each holds one bit per time step. The initial state consists of the layers at times 0 and −1, giving 4,096 possibilities. For neighbors l, c, r at time t, update all sites simultaneously.

```text
next[i] = previous[i] XOR f(l,c,r)
rule 90   f(l,c,r) = l XOR r
rule 30   f(l,c,r) = l XOR (c OR r)
```

Given two consecutive layers and the rule, the same XOR operation recovers the preceding layer. Observations are synchronized and do not change the state.

### Known law

With rule 90, one site's 24 readings have binary rank six. Each record leaves 64 candidates. Sites 0 and 1 together attain rank twelve by time 5. Sending the six readings at site 1 from times 0 through 5 is sufficient and optimal for recovery at site 0. The rank argument uses the kernel of the observation map, as in [Boyd and Lall, slide 7](https://ee263.stanford.edu/lectures/observ.pdf).

With rule 30, site 0 alone identifies 3,947 of 4,096 initial states uniquely after 24 readings. The largest group sharing a record has 13 states. At least four bits must arrive in a fixed-length one-way message to distinguish them. The following design achieves that lower bound.

1. Read site 1 at times **0, 3, 5, 11 and 14**. Call the readings a, b, c, d and e.
2. Send **(a XOR e, b XOR e, c, d)**.
3. Combine the message with site 0's record and look up the initial state.

No choice of four fixed raw readings at site 1 worked among 10,626 subsets. Of 42,504 five-reading subsets, 486 worked. The public code checks every state and the four-bit encoding. If sites 0 and 3 already collect 24 readings each, only 33 states remain ambiguous. Reading site 1 at times 0, 1 and 2 resolves all of them. Those early readings require planning ahead.

### Unknown law

Suppose the law is either rule 30 or rule 90 throughout. Collect the first 24 readings at each of sites 0 and 1, starting at time 0. Across the 8,192 possible combinations of state and law, 52 pairs share an initial record. No record has more than two candidates.

Only readings at sites 2–5 and times 30–47 may now be added. We compared schedules fixed before seeing the first record with a plan selected after seeing it.

| Target | Pairs still disagreeing | Minimum extra fixed readings | One optimal fixed schedule |
|---|---:|---:|---|
| Initial two layers | 40 | 8 | All four sites at times 30 and 35 |
| Actual trajectory | 48 | 16 | All four sites at times 32–35 |
| Identity of the law | 52 | Insufficient even with all readings | Four pairs always coincide |

For each candidate measurement, mark the pairs it separates. For the fixed optimum, take any unresolved pair, branch over every measurement separating it and solve for the remaining pairs. Every successful fixed schedule must contain such a measurement. Memoization makes the finite search tractable here.

For adaptive measurement, consider only the candidates left by the actual record. If they disagree on the trajectory, read the earliest allowed coordinate where they predict different values, breaking ties by site number. All 48 pairs separate by time 33. Under a uniform distribution over worlds, only 96/8,192 cases need the extra reading. The 16 distinct destinations used by this plan could be indexed with four bits, in addition to the measurement reply and any coordination costs.

**Why the result extends beyond a finite simulation.** In the four pairs left unresolved, each initial layer is spatially constant. Both rules give f = 0 on either constant neighborhood. The two layers therefore repeat in both time directions. In every other case the state and law are identified. This gives **8,188 distinct complete histories**. The enumeration checks a finite window. The recurrence and reversibility supply the extension to all integer times.

This approach belongs to a known family of methods. [Golovin, Krause and Ray, §3](https://arxiv.org/abs/1010.3091) study how to distinguish classes of hypotheses using tests. We have not established historical priority for these numerical examples.

### Evidence from another system

[Hume's discussion of induction, §§4.18–4.19](https://davidhume.org/texts/e/4) raises the question of what licenses transfer beyond observed cases. We tested a narrower assumption inspired by [Pearl and Bareinboim, Definition 4](https://arxiv.org/abs/1503.01603). Suppose each system has two independent choices of whether to retain or reverse velocity, one at speed one and another at speed two. The target rests. A second system starts at velocity +1. If the systems agree only on the speed-one response, the sign of the second system's velocity one step later determines the target's two-step displacement from a hypothetical +1 start. The two laws may still differ at speed two.

This assumption needs independent support. In a separate mixture model, with probability one half all systems use one fair binary rule and otherwise each draws independently. After ten comparison systems all exhibit rule A, the minimum error in predicting the target's rule is 1/1,026. Before seeing the results, the mean minimum error remains 1/4 for any positive number of comparisons. In the independent component, no comparison predicts the target better than chance. Conditioning on agreement changes the question.

### A limited test of goal-directed behavior

Following the experimental contrast in [Langosco et al., §3.4](https://arxiv.org/abs/2105.14111) and [Shah et al., Appendix B.1](https://arxiv.org/abs/2210.01790), compare two policies, following a marker and always choosing right. Give each prior probability one half and allow an independent 10% chance of taking the opposite action on each trial. A marker always on the right leaves the policies indistinguishable. Three trials with the marker on the left lower the optimal classification error to 2.8%.

This test identifies a behavior pattern within a two-policy model. A mechanical response can produce the same choices. [Armstrong and Mindermann, Theorem 1](https://arxiv.org/abs/1712.05812) show how unconstrained planning mechanisms make rewards ambiguous. These results establish neither subjective intention nor any intention in elementary particles.

## What remains open

- How much communication is needed to choose the adaptive measurement when the two initial records remain distributed?
- How would measurement noise, omitted laws and a limited time for coordination affect the choice?
- Could a similar strategy improve estimates of early density fields in simulated galaxy surveys? [Jasche, Leclercq and Wandelt, §3.1](https://arxiv.org/abs/1409.6308) provide a physical comparison. We did not reanalyze galaxy data.

Observations in cosmology are constrained by light propagation and survey coverage. A density field leaves individual particle histories unresolved. The finite examples also assume a definite classical history or a specified sequence of quantum operations. They do not settle which histories are physically meaningful in quantum theory. The relationship between records, experience and understanding remains open.

## Reproduction

Run these commands from this report's directory. Tested with Python 3.12.16, NumPy 2.3.5, GCC 14.2 and Lean 4.9.0 on Linux. Only the last Python program needs NumPy. The Lean files use the core distribution. Keep assertions enabled. All inputs are generated locally.

```sh
python3 -I records.py
python3 -I channels.py
g++ -std=c++17 -O3 concentration.cpp -o concentration
./concentration
python3 -I observation.py
lean Trajectories.lean
lean Observation.lean
```

| File | Checks to look for |
|---|---|
| [records.py](records.py) | 4,096 schedule checks, all 20 three-reading placements per parameter pair, relay distance counts 8/48/8 |
| [channels.py](channels.py) | At 10%, original 33/25 and revised 6/5 |
| [concentration.cpp](concentration.cpp) | 2,520 assignments, unrestricted minimum 28, depth scores −1/16/36 where −1 means infeasible |
| [observation.py](observation.py) | 188,416 six-site update checks, 8,188 history classes, both one-bit lower bounds 800/640 |
| [Trajectories.lean](Trajectories.lean) | 18 theorems on projection, reversibility, conditional readings and alternative trajectories |
| [Observation.lean](Observation.lean) | 16 theorems on observation, message counts, transfer and adaptive separation |

The Lean files print axiom dependencies. The 34 checked theorems cover the mathematical implications of stated assumptions. The program implementations, numerical optima and interpretations of authors are separate claims. In particular the fixed-schedule computation can require exponentially many subsets of unresolved pairs, and the state space grows as 2^(2n) for n sites. The release includes independently written verification code and omits third-party files.
