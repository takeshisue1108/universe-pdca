"""Round 7. The law-knowing forger when the dynamics themselves are noisy (each cell of each new layer flips with chance ETA).
Witness 1: record of cell 1 with 20% reading errors. Honest witness 2: independent errors on the same actual cell-1 path, chance events included.
Forger: knows law family, eta and method; forms the most probable value of cell 1 at each time from witness 1's record (exact smoothing),
adds fresh 20% errors. Receiver: exact likelihoods P(r2 | r1, honest) and P(r2 | r1, forged). No own record. Usage: forger_noise.py ETA SAMPLES"""
import sys, numpy as np
from ca import step_table
eta, S = float(sys.argv[1]), int(sys.argv[2]); eps = .2; rng = np.random.default_rng(77); lay = np.arange(64); TM = 96
F = np.array([step_table(r, 6) for r in (90, 30)]); IX = lay[:, None]; Z = [lay[None, :] ^ f[:, None] for f in F]     # y <-> noiseless next layer
b1 = (lay >> 1 & 1)
def blur(a):                                                   # dynamic noise on the last axis
    if eta:
        for c in range(6): a = (1-eta)*a + eta*a[..., lay ^ (1 << c)]
    return a
def emit(o): return np.where(b1[None] == o[:, None], 1-eps, eps).astype(np.float32)    # batch x layer
def forward(obs, keep=False):
    """obs: list of record arrays (batch x T). log P(records), and filtered states if keep. axes: batch, law, x, y"""
    n, T = obs[0].shape; a = np.full((n, 2, 64, 64), 1/8192, np.float32); lg = np.zeros(n); out = []; cum = []
    for t in range(T):
        for o in obs: a = a*emit(o[:, t])[:, None, :, None]
        m = a.sum((1, 2, 3)); a /= m[:, None, None, None]; lg += np.log(m); cum.append(lg.copy())
        if keep: out.append(a)
        a = np.stack([blur(a[:, g][:, IX, Z[g]]).transpose(0, 2, 1) for g in (0, 1)], 1)
    return np.array(cum), out
def smooth(o, fil):                                            # most probable value of cell 1 at each time
    n, T = o.shape; be = np.ones((n, 2, 64, 64), np.float32); u = np.empty((n, T), int)
    for t in range(T-1, -1, -1):
        q = (fil[t]*be).sum((1, 3)); u[:, t] = q[:, b1 == 1].sum(1) > q[:, b1 == 0].sum(1)
        e = be*emit(o[:, t])[:, None, :, None]; e /= e.max((1, 2, 3), keepdims=True)
        be = np.stack([blur(e[:, g].transpose(0, 2, 1))[:, IX, Z[g]] for g in (0, 1)], 1)
    return u
R = {T: [] for T in (24, 48, 96)}
for lo in range(0, S, 25):
    n = min(25, S-lo); g = rng.integers(2, size=n); s0 = rng.integers(4096, size=n); x, y = s0 & 63, s0 >> 6; path = np.empty((n, TM), int)
    for t in range(TM):
        path[:, t] = x >> 1 & 1; e = ((rng.random((n, 6)) < eta)*(1 << np.arange(6))).sum(1); x, y = F[g, x] ^ y ^ e, x
    fl = lambda: rng.random((n, TM)) < eps; r1 = path ^ fl(); hon = path ^ fl(); err2 = fl(); c1, _ = forward([r1]); cop = rng.random(n) < .5
    for T in R:                                                # forger sees the T readings that are sent
        _, fil = forward([r1[:, :T]], True); u = smooth(r1[:, :T], fil); r2 = np.where(cop[:, None], u ^ err2[:, :T], hon[:, :T])
        c12, _ = forward([r1[:, :T], r2]); lh = c12[T-1]-c1[T-1]; k = (r2 != u).sum(1); lf = k*np.log(eps)+(T-k)*np.log(1-eps)
        R[T] += list(zip((lf > lh) != cop, (u == path[:, :T]).mean(1)))
for T in (R if S else ()): a = np.array(R[T], float); p = a[:, 0].mean(); print(f"eta {eta} T {T}: test error {p:.3f} +- {1.96*(p*(1-p)/S)**.5:.3f}; forger's reconstruction right on {a[:, 1].mean():.3f} of readings", flush=True)
