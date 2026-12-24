# Does recovering the whole history scale with the size of the universe?

**Question.** The toy universe is a ring of n cells, each 0 or 1. Each new value is the cell's previous value XOR f(left, self, right). Rule 90 uses f = left XOR right; rule 30 uses f = left XOR (self OR right). Two consecutive layers (2n bits) fix the entire past and future. Observers know the rule and each watch one cell. Earlier rounds used n = 6. As n grows, how many observers, readings and messages are needed?

**Answer.** Two neighbouring observers suffice at every size, and the time needed grows in proportion to n. Placement can matter more than number. With 10% reading errors, rule 90 needs time of order n log n.

## Without reading errors

| Watched | Rule 90 | Rule 30 |
|---|---|---|
| One cell | never enough: n of 2n bits (n even), n+1 (n odd) | complete at n = 11 (48 readings); incomplete at n = 3–10 and 12 |
| Two adjacent cells | complete after n readings (n even), n+1 (n odd) | complete; worst case exactly 2n−2 readings |
| Two cells, distance d | complete if and only if gcd(d, n) = 1, in the same time as adjacent cells | n ≤ 11: complete exactly when gcd(d, n) = 1 |
| m cells evenly spaced, spacing over 1 | never complete, even with n/2 observers | not studied |
| m/2 adjacent pairs, evenly spread | 2n/m readings (2n/m even): the minimum | 4n/m − 2 in the worst case |

Proved for all n: the rule 90 column and both rule 30 "adjacent" entries. The other rule 30 entries come from checking all 4^n states.

**Limit for any rule of this kind.** Let L be the longest run of unwatched cells. Full recovery needs at least L+2 readings, and at least 2n/m with m observers. The 2L unknown bits in the gap reach the record only through its two end observers, whose first two readings say nothing about it. A single observer needs at least 2n.

**Communication.** Under rule 90, a message that tells one observer everything must contain at least n bits (n−1 for odd n), however long both have watched. Under rule 30 at n = 11 none is needed.

## Why

*Rule 90, blind spots.* The rule is a wave equation, x[t+1][i] + x[t−1][i] = x[t][i−1] + x[t][i+1] (mod 2). If the watched cell always reads 0, its neighbours are always equal; by induction the state is mirror-symmetric about that cell. Counting such states gives the one-cell result. States invisible to several observers are symmetric about each of them, so they also repeat along the ring. A nonzero one exists exactly when n and all the distances share a common factor.

*Rule 90, time.* For even n everything repeats after n steps, so n readings contain all there is; counting forbids fewer. For odd n, layer t+n equals layer t plus one global bit, and the first n readings contain one redundancy, giving n+1.

*Rule 30, two adjacent cells.* The rule can be solved for the left neighbour, so two known columns give the next one to the left, and so on round the ring: 2n−2 readings suffice. Fewer do not. Take the constant all-ones history and change the cell to the right of the pair in layer n−1 only. A cell equal to 1 ignores its right neighbour, so the change must travel the long way round. Both histories give the same first 2n−3 readings.

*Rule 30, the leftover.* If n and d share a factor 2, 3, 5 or 7, two cells fail at every size: ambiguous states of the small ring can be copied around the large one (proved, given a finite check). Ambiguous states form whole cycles, mostly short ones. The uniquely identified share for one cell is 96.6% at n = 6, 99.8% at 7, 99.65% at 8 and 99.997% at 12. The earlier n = 6 figure (3,947 states) was for 24 readings; it settles at 3,955 after 28.

## With 10% reading errors (two adjacent cells)

Readings for a 95% chance of recovering every bit with the best possible decoder:

| n | 6 | 8 | 10 | 11 | 100 | 10,000 |
|---|---|---|---|---|---|---|
| Rule 90 (exact) | 41 | 56 | 81 | – | 1,220 | 205,299 |
| Rule 30 (simulated) | 19 | 23 | 29 | 31 (29–33) | – | – |
| Limit for any rule | 11 | 15 | 18 | 20 | 179 | 17,891 |

Rule 90 has no ceiling, but it only repeats itself: each lap gives one more copy of the same 2n bits. All bits must be right, so the number of laps grows like log n. More observers do not remove the logarithm: a moving pulse passes each observer only once per lap, giving order (n/m) log n.

Rule 30 does better: roughly 2.5 readings per added cell. But n ≤ 11 cannot separate n from n log n.

## Wrong predictions

- Rule 30's worst case would be about 1.6n (it is 2n−2).
- Non-adjacent pairs would always fail for even n (n = 8, d = 3 succeeds).
- Leftover states would be mostly spatially periodic (most are not).
- Rule 30 would need about 30 noisy readings at n = 6 (19).
- Random observer placements would usually reach the lower limit (30% did).

## Limits

- Unproved: the gcd criterion for rule 30 beyond n = 11, and whether one cell suffices at infinitely many sizes.
- The rule is known, the dynamics are error-free, and watching or messaging disturbs nothing.
- "Recovered" means the data determine the state. Nothing follows about understanding, consciousness or our universe.
- No literature search was done; no priority is claimed.
