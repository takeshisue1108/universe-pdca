"""Rule 30: which states stay ambiguous for one watched cell, and how fast are typical states pinned down?
Ambiguity is preserved by time evolution (the map is invertible and finite), so ambiguous states form whole cycles."""
import sys
import numpy as np
from collections import Counter
from ca import successor
from rule30_enum import refine
nmax = int(sys.argv[1])

def spatial_period(s, n):
    a, b, m = s & ((1 << n) - 1), s >> n, (1 << n) - 1
    for d in range(1, n + 1):
        if n % d == 0 and all(((v << d) & m | v >> (n - d)) == v for v in (a, b)): return d

for n in range(3, nmax + 1):
    F = successor(30, n); P, _ = refine(F, n, [0]); size = np.bincount(P)
    amb = np.flatnonzero(size[P] > 1); A = set(amb.tolist()); assert set(F[amb].tolist()) == A
    left, cyc = set(A), []
    while left:
        s0 = s = left.pop(); k = 1
        while (s := int(F[s])) != s0: left.discard(s); k += 1
        cyc.append(k)
    # typical cycle length: state-weighted, 300 random states
    rng = np.random.default_rng(n); typ = []
    for s0 in rng.integers(0, 4 ** n, 300).tolist():
        s, k = int(F[s0]), 1
        while s != s0: s = int(F[s]); k += 1
        typ.append(k)
    per = Counter(spatial_period(s, n) for s in A)
    print(f"n={n:2d} ambiguous {len(A)}; spatial period {dict(sorted(per.items()))}; cycle lengths {sorted(Counter(cyc).items())}; median cycle of a random state {int(np.median(typ))}")

print("Readings until 50% / 95% / 99% of all states are pinned down uniquely (- = never)")
for n in range(3, nmax + 1):
    F = successor(30, n); row = []
    for cells in ([0], [0, 1]):
        got = {}; R = 1
        while True:
            P, h = refine(F, n, cells, R); u = float((np.bincount(P) == 1).sum() / 4 ** n)
            for q in (.5, .95, .99):
                if u >= q: got.setdefault(q, R)
            if len(h) <= R or len(got) == 3: break
            R += 1
        row.append("/".join(str(got.get(q, "-")) for q in (.5, .95, .99)))
    print(f"n={n:2d} one cell {row[0]}   two adjacent {row[1]}")
