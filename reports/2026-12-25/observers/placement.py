"""Round 7. Which cells to watch when the dynamics are noisy? Exact likelihood as in dynwatch.py; the same worlds, dynamic noise and
reading errors for every placement, so placements are compared on paired samples. Usage: placement.py ETA T SAMPLES"""
import sys, numpy as np
from ca import step_table
eta, T, S = float(sys.argv[1]), int(sys.argv[2]), int(sys.argv[3]); eps = .1; rng = np.random.default_rng(75)
F = np.array([step_table(r, 6) for r in (90, 30)]); law = rng.integers(2, size=S); s0 = rng.integers(4096, size=S); x, y = s0 & 63, s0 >> 6
O = np.empty((S, T, 6), int)
for t in range(T):
    for c in range(6): O[:, t, c] = (x >> c & 1) ^ (rng.random(S) < eps)
    n = ((rng.random((S, 6)) < eta)*(1 << np.arange(6))).sum(1); x, y = F[law, x] ^ y ^ n, x
lay = np.arange(64); idx = lay[:, None]; tr = law*4096+s0; res = {}
for cells in ((0,1), (0,2), (0,3), (0,1,2), (0,1,3), (0,2,4)):
    P = []
    for f in F:
        nx = f[:, None] ^ lay[None, :]; be = np.ones((S, 64, 64), np.float32); lg = np.zeros(S)
        for t in range(T-1, -1, -1):
            if eta:
                for c in range(6): be = (1-eta)*be + eta*be[:, lay ^ (1 << c)]
            be = be[:, nx, idx]
            for c in cells: be *= np.where((lay[None] >> c & 1) == O[:, t, c][:, None], 1-eps, eps).astype(np.float32)[:, :, None]
            m = be.max((1, 2)); be /= m[:, None, None]; lg += np.log(m)
        P.append(np.log(np.maximum(be.transpose(0, 2, 1).reshape(S, 4096), 1e-300, dtype=np.float64)) + lg[:, None])
    L = np.concatenate(P, 1); hit = L.argmax(1) == tr; res[cells] = hit; base = res[(0,1) if len(cells) == 2 else (0,1,2)]
    df = hit.astype(float)-base; print(f"eta {eta} T {T} cells {cells}: right {hit.mean():.3f}, minus neighbours {df.mean():+.3f} +- {1.96*df.std()/S**.5:.3f}", flush=True)
