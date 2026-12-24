"""Round 7. The perfect forger. From witness 1's record it draws a whole history from the exact posterior (law, start and chance events),
reads cell 1 of that history and adds fresh 20% errors. So its report is drawn from the honest law P(r2 | r1).
Receiver: exact likelihoods, with or without its own 20%-error record of cell OWN, which the forger never sees.
Usage: forger_sample.py ETA SAMPLES OWN"""
import sys, numpy as np
from ca import step_table
eta, S, own = float(sys.argv[1]), int(sys.argv[2]), int(sys.argv[3]); eps = .2; rng = np.random.default_rng(78); lay = np.arange(64)
F = np.array([step_table(r, 6) for r in (90, 30)]); IX = lay[:, None]; Z = [lay[None, :] ^ f[:, None] for f in F]
pop = np.array([bin(i).count("1") for i in range(64)]); PN = np.where(pop == 0, 1., 0.) if eta == 0 else eta**pop*(1-eta)**(6-pop)
def blur(a):
    if eta:
        for c in range(6): a = (1-eta)*a + eta*a[..., lay ^ (1 << c)]
    return a
def forward(obs, keep=False):                                  # obs: list of (cell, batch x T record)
    n, T = obs[0][1].shape; a = np.full((n, 2, 64, 64), 1/8192, np.float32); lg = np.zeros(n); out = []
    for t in range(T):
        for c, o in obs: a = a*np.where((lay >> c & 1)[None] == o[:, t][:, None], 1-eps, eps).astype(np.float32)[:, None, :, None]
        m = a.sum((1, 2, 3)); a /= m[:, None, None, None]; lg += np.log(m)
        if keep: out.append(a)
        if t < T-1: a = np.stack([blur(a[:, g][:, IX, Z[g]]).transpose(0, 2, 1) for g in (0, 1)], 1)
    return lg, out
def pick(p): c = p.cumsum(1); return (rng.random(len(p))[:, None]*c[:, -1:] > c).sum(1).clip(max=p.shape[1]-1)
def sample_path(fil):                                          # backward sampling of one history per trial
    n, T = len(fil[0]), len(fil); k = pick(fil[-1].reshape(n, -1).astype(float)); g, x, y = k >> 12, k >> 6 & 63, k & 63; out = np.empty((n, T), int); i = np.arange(n)
    for t in range(T-1, -1, -1):
        out[:, t] = x >> 1 & 1
        if t: px = y; w = fil[t-1][i, g, px].astype(float)*PN[(x ^ F[g, px])[:, None] ^ lay[None]]; x, y = px, pick(w)
    return out
if __name__ == "__main__":
    for T in (24, 48, 96):
        res = []
        for lo in range(0, S, 25):
            n = min(25, S-lo); g = rng.integers(2, size=n); s0 = rng.integers(4096, size=n); x, y = s0 & 63, s0 >> 6; path = np.empty((n, T, 2), int)
            for t in range(T):
                path[:, t] = np.stack([x >> 1 & 1, x >> own & 1], 1); e = ((rng.random((n, 6)) < eta)*(1 << np.arange(6))).sum(1); x, y = F[g, x] ^ y ^ e, x
            fl = lambda: rng.random((n, T)) < eps; r1 = path[..., 0] ^ fl(); o = path[..., 1] ^ fl(); cop = rng.random(n) < .5
            l1, fil = forward([(1, r1)], True); r2 = np.where(cop[:, None], sample_path(fil), path[..., 0]) ^ fl()
            l12 = forward([(1, r1), (1, r2)])[0]; lo1 = forward([(1, r1), (own, o)])[0]; lo12 = forward([(1, r1), (1, r2), (own, o)])[0]
            d = (lo12-lo1)-(l12-l1)                            # log P(r2 | r1, own, honest) - log P(r2 | r1, forged)
            res += list(zip((d < 0) != cop, 1/(1+np.exp(-np.abs(d))), (l12-l1)[...], cop))
        a = np.array(res, float); p = a[:, 0].mean(); h, f = a[a[:, 3] == 0, 2], a[a[:, 3] == 1, 2]
        print(f"eta {eta} T {T} own cell {own}: two reports only 0.500 by construction (mean log P(r2|r1): honest {h.mean():.2f} +- {1.96*h.std()/len(h)**.5:.2f}, forged {f.mean():.2f} +- {1.96*f.std()/len(f)**.5:.2f}); "
              f"with own record: test error {p:.3f} +- {1.96*(p*(1-p)/S)**.5:.3f}, expected from posteriors {1-a[:, 1].mean():.3f}", flush=True)
