"""Round 6. One source posing as two.
Receiver has its own noisy record of cell 0 and two reports r1, r2 that both claim to be separate noisy readings of cell 1.
Honest: r1 and r2 carry independent reading errors (rate eps).  Copy: r2 = r1 with each reading flipped at rate delta.
Plain copy delta = 0.02 (slips). Disguised copy delta = 2 eps (1-eps): then (r1, r2) disagree exactly as often as honest witnesses do.
Usage: copycat.py EPS SAMPLES"""
import sys, numpy as np
from collections import Counter
from ca import worlds
eps, S = float(sys.argv[1]), int(sys.argv[2]); rng = np.random.default_rng(6)
TM = 192; W = Counter(worlds(6, (90, 30), TM)); H = list(W); w = np.array([W[h] for h in H], float); w /= w.sum(); lw = np.log(w)
X = np.array(H, dtype=np.int64); X0 = (X & 1).astype(np.float32); X1 = (X >> 1 & 1).astype(np.float32)
def ll(obs, M, e):   # log likelihood of each history, samples x histories
    g = np.log((1 - e) / e); T = obs.shape[1]; M = M[:, :T]
    d = obs @ (1 - 2 * M.T) + M.sum(1); return -g * d + T * np.log(1 - e)
def lse(L): m = L.max(1, keepdims=True); return (m + np.log(np.exp(L - m).sum(1, keepdims=True)))[:, 0]
def score(L, true):
    p = np.exp(L - lse(L)[:, None]); pt = p[np.arange(len(p)), true]
    return (p.argmax(1) == true).mean(), p.max(1).mean(), -np.log2(np.maximum(pt, 1e-300)).mean()
dis = 2 * eps * (1 - eps)
for name, delta in (("plain copy", .02), ("disguised copy", dis)):
    for T in (12, 24, 48, 96, 192):
        true = rng.choice(len(H), S, p=w); fl = lambda e: (rng.random((S, T)) < e).astype(np.float32)
        o0 = np.abs(X0[true][:, :T] - fl(eps)); r1 = np.abs(X1[true][:, :T] - fl(eps)); cop = rng.random(S) < .5
        r2 = np.where(cop[:, None], np.abs(r1 - fl(delta)), np.abs(X1[true][:, :T] - fl(eps))).astype(np.float32)
        A, B1, B2 = ll(o0, X0, eps), ll(r1, X1, eps), ll(r2, X1, eps)
        k = np.abs(r1 - r2).sum(1); pr = k * np.log(delta) + (T - k) * np.log(1 - delta)     # P(r2 | r1, copy)
        both, one = lw + A + B1 + B2, lw + A + B1
        def det(li, lc): D = li - lc; g = np.where(D == 0, rng.random(S) < .5, D < 0); return (g != cop).mean()
        pair = det(k * np.log(dis) + (T - k) * np.log(1 - dis), pr)            # compares the two reports only
        law = det(lse(lw + B1 + B2), lse(lw + B1) + pr)                        # adds the law
        full = det(lse(both), lse(one) + pr)                                   # adds the law and own record
        mix = np.logaddexp(both, one + pr[:, None])
        tag = np.where(rng.random(S) < .1, ~cop, cop); lt = np.where(tag, np.log(.1), np.log(.9))[:, None]; lt2 = np.where(tag, np.log(.9), np.log(.1))[:, None]
        res = {"count both": both, "count one": one, "obey 10%-wrong tag": np.where(tag[:, None], one, both), "weigh both cases": mix,
               "weigh + 10%-wrong tag": np.logaddexp(both + lt, one + pr[:, None] + lt2), "true tag": np.where(cop[:, None], one, both)}
        print(f"eps {eps} {name} T {T}: copy missed or honest accused: pair {pair:.3f} pair+law {law:.3f} pair+law+own {full:.3f}", flush=True)
        for n, L in res.items():
            a, c, l = score(L, true); a2, c2, l2 = score(L[cop], true[cop])
            print(f"    {n:22s} right {a:.3f} claimed {c:.3f} gap {c-a:+.3f} loss {l:.2f} bits | when copied: gap {c2-a2:+.3f} loss {l2:.2f}")
