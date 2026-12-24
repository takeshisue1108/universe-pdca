"""Rule 30, every one of the 4^n states: how finely do watched cells split them?
Partition refinement: P_{k+1}(s) = (reading(s), P_k(successor(s))). When the number of classes stops growing it never grows again."""
import sys, time
import numpy as np
from collections import Counter
from ca import successor

def refine(F, n, cells, limit=None):
    """Returns (class label of every state, hist) with hist[k] = number of classes after k readings, up to the last growth (or limit)."""
    s = np.arange(4 ** n, dtype=np.int32)
    h = np.zeros(4 ** n, dtype=np.int32)
    for j, c in enumerate(cells): h |= ((s >> c) & 1) << j
    del s
    q, P, hist = 1 << len(cells), np.zeros(4 ** n, dtype=np.int32), [1]
    while limit is None or len(hist) <= limit:
        assert hist[-1] * q < 2 ** 31
        Q = P[F] * q + h
        seen = np.bincount(Q, minlength=hist[-1] * q) > 0
        new = int(seen.sum())
        if new == hist[-1]: break
        P = (np.cumsum(seen, dtype=np.int32) - 1)[Q]
        hist.append(new)
    return P, hist

def direct_counts(n, cells, R):
    """Second route: simulate each state separately and count distinct records (slow)."""
    from ca import step
    rec = []
    for s in range(4 ** n):
        a, b, r = s & ((1 << n) - 1), s >> n, []
        for _ in range(R):
            r.append(sum((a >> c & 1) << j for j, c in enumerate(cells))); a, b = step(30, a, b, n)
        rec.append(r)
    return [len({tuple(r[:k]) for r in rec}) for k in range(R + 1)]

if __name__ == "__main__":
    nmax = int(sys.argv[1])
    for n in (3, 4, 5, 6):
        for cells in ([0], [0, 1], [0, 2]):
            h = refine(successor(30, n), n, cells)[1]; d = direct_counts(n, cells, len(h) + 5)
            assert d == h + [h[-1]] * 6
    print("refinement agrees with separate simulation of every state, n=3..6, three cell choices")
    print("Rule 30, one cell")
    print(" n   states      unique  unique%   classes  largest  readings  mean missing bits")
    for n in range(3, nmax + 1):
        t0 = time.time(); F = successor(30, n); N = 4 ** n
        if n < 9: assert len(np.unique(F)) == N
        P, hist = refine(F, n, [0]); size = np.bincount(P)
        uniq = int((size == 1).sum()); miss = float((size * np.log2(size)).sum() / N)
        if n == 6:   # published figure is for 24 readings
            z = np.bincount(refine(F, n, [0], 24)[0]); print("    n=6 after 24 readings:", sorted(Counter(z.tolist()).items()))
            assert sorted(Counter(z.tolist()).items()) == [(1, 3947), (2, 64), (4, 2), (13, 1)]
        print(f"{n:2d} {N:9d} {uniq:10d}  {100*uniq/N:7.3f} {len(size):9d} {size.max():7d} {len(hist)-1:8d}   {miss:.4f}   sizes {sorted(Counter(size.tolist()).items())[:12]}  [{time.time()-t0:.0f}s]", flush=True)
    print("Rule 30, two cells: separation d, unique% / largest group / readings until nothing more splits")
    for n in range(3, nmax + 1):
        F = successor(30, n); out = []
        for d in range(1, n // 2 + 1):
            P, hist = refine(F, n, [0, d]); size = np.bincount(P)
            if n == 6 and d == 3: assert int((size == 1).sum()) == 4063
            if d == 1: assert len(size) == 4 ** n and n <= len(hist) - 1 <= 2 * n - 2
            out.append(f"d={d}: {100*float((size==1).mean() if len(size)==4**n else (size==1).sum()/4**n):.3f}/{size.max()}/{len(hist)-1}")
        print(f"{n:2d} (n={n}, 2n-2={2*n-2})  " + "  ".join(out), flush=True)
