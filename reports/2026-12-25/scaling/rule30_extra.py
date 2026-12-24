"""Rule 30 follow-ups. (a) n = 11, one cell, second method: pack whole records into 64-bit words and sort.
(b) why two cells whose distance shares a factor 2, 3, 5 or 7 with n always fail. (c) n = 12, separation 5."""
import sys
import numpy as np
from ca import step, successor
from rule30_enum import refine
part = sys.argv[1]
if part == "a":
    n = 11; s = np.arange(4 ** n, dtype=np.int32); a, b = s & 2047, s >> n; rec = np.zeros(4 ** n, dtype=np.uint64)
    for t in range(48):
        rec |= (a & 1).astype(np.uint64) << np.uint64(t); a, b = step(30, a, b, n)
        if t >= 46: print(f"n=11 after {t+1} readings: distinct records {len(np.unique(rec))} of {4**n}")
if part == "b":
    # Two g-periodic states that cell 0 cannot tell apart stay so when the ring of g is repeated k times,
    # and then every cell at a multiple of g shows the same record.
    for g in (2, 3, 5, 7):
        P, _ = refine(successor(30, g), g, [0]); lab, first, cnt = np.unique(P, return_index=True, return_counts=True)
        c = lab[cnt > 1][0]; u, v = (int(x) for x in np.flatnonzero(P == c)[:2])
        for k in (1, 2, 3, 10):
            n = g * k; rep = lambda s: tuple(sum((w << g * i) for i in range(k)) for w in (s & ((1 << g) - 1), s >> g))
            x, y = rep(u), rep(v); assert x != y
            for _ in range(4 ** g + 1):      # longer than the refinement needs to settle, so agreement is permanent
                assert all((x[0] ^ y[0]) >> (g * i) & 1 == 0 for i in range(k))
                x, y = step(30, *x, n), step(30, *y, n)
        print(f"g={g}: ambiguous pair {u},{v}; copies on rings {g}..{10*g} agree at every multiple of {g}")
if part == "c":
    F = successor(30, 12); P, h = refine(F, 12, [0, 5]); print(f"n=12 d=5: classes {h[-1]} of {4**12}, readings {len(h)-1}")
