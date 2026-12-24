"""Round 7. Can copying be noticed when each witness may send only K bits after 96 steps?
Receiver: own noisy record of cell 0 (96 readings). Witnesses 1 and 2 both claim an independent noisy record of cell 1.
A copier takes witness 1's record, flips each reading (plain 2%, disguised 2e(1-e)), then follows the same sending protocol.
Messages: raw    K readings at evenly spread times
          label  K-bit random label of the sender's best noiseless fit to its own 96 readings (a cleaned report)
          split  K/2 label bits + K/2 raw readings
Receiver: Bayes over histories. Raw bits are exact. The two labels enter through a joint table of
(1 right, 2 right, equal) learned from separate training worlds, so label and split are achieved values, not optima.
Variant: a copy is plain or disguised with equal chance and the receiver is not told which. Usage: unknown_copier.py EPS TRAIN TEST"""
import sys, numpy as np
from collections import Counter
from ca import worlds
eps, NTR, NTE = float(sys.argv[1]), int(sys.argv[2]), int(sys.argv[3]); T = 96
W = Counter(worlds(6, (90, 30), T)); H = list(W); w = np.array([W[h] for h in H], float); w /= w.sum(); lw = np.log(w)
X = np.array(H, dtype=np.int64); X0 = (X & 1).astype(np.float32); X1 = (X >> 1 & 1).astype(np.float32)
U, inv = np.unique(X1, axis=0, return_inverse=True); inv = inv.ravel()          # distinct noiseless records of cell 1
pu = np.bincount(inv, w); lpu = np.log(pu)
def ll(o, M, e): return -np.log((1-e)/e)*(o @ (1-2*M.T) + M.sum(1)) + o.shape[1]*np.log(1-e)
def lse(L): m = L.max(1, keepdims=True); return (m + np.log(np.exp(L-m).sum(1, keepdims=True)))[:, 0]
def fit(r): return (ll(r, U, eps) + lpu).argmax(1)
def draw(S, delta, rng):
    t = rng.choice(len(H), S, p=w); fl = lambda e: (rng.random((S, T)) < e).astype(np.float32)
    o0, r1 = np.abs(X0[t]-fl(eps)), np.abs(X1[t]-fl(eps)); cop = rng.random(S) < .5
    r2 = np.where(cop[:, None], np.abs(r1-fl(delta)), np.abs(X1[t]-fl(eps))).astype(np.float32)
    return t, o0, r1, r2, cop
D = (.02, 2*eps*(1-eps)); tr_ = [draw(NTR, d, np.random.default_rng(80+i)) for i, d in enumerate(D)]; te = [draw(NTE//2, d, np.random.default_rng(90+i)) for i, d in enumerate(D)]
F1 = [(fit(d[2]), fit(d[3])) for d in tr_]; kindv = np.repeat([0, 1], NTE//2); b = [np.concatenate(z) for z in zip(*te)]; fb = fit(b[2]), fit(b[3]); t, o0, r1, r2, cop = b; S = len(t)
cat = lambda x, y, z: (x == z)*4 + (y == z)*2 + (x == y)
for K in (6, 12, 24, 96):
    for kind in ("raw", "label", "split"):
        if K == 96 and kind != "raw": continue
        nl = {"raw": 0, "label": K, "split": K//2}[kind]; nr = K-nl; Li = lw + ll(o0, X0, eps); Lc = [Li-np.log(2), Li-np.log(2)]
        if nr:
            pos = np.unique(np.round(np.linspace(0, T-1, nr)).astype(int)); q1, q2 = r1[:, pos], r2[:, pos]; A = ll(q1, X1[:, pos], eps); k = np.abs(q1-q2).sum(1)
            Li = Li + A + ll(q2, X1[:, pos], eps); Lc = [L + A + (k*np.log(d)+(nr-k)*np.log(1-d))[:, None] for L, d in zip(Lc, D)]
        if nl:
            lab = np.random.default_rng(72).integers(1 << nl, size=len(U)); N = 1 << nl; size = np.zeros(8); size[7] = 1; size[4] = size[2] = size[1] = N-1; size[0] = max((N-1)*(N-2), 1)
            def tab(i, g): d = tr_[i]; m = d[4] == g; return np.bincount(cat(lab[F1[i][0]], lab[F1[i][1]], lab[inv[d[0]]])[m], minlength=8), m.sum()
            h0, h1 = tab(0, False), tab(1, False); lt = lambda c, n: np.log((c+.5)/(n+2.5)/np.maximum(size, 1))
            c = cat(lab[fb[0]][:, None], lab[fb[1]][:, None], lab[inv][None, :]); Li = Li + lt(h0[0]+h1[0], h0[1]+h1[1])[c]; Lc = [L + lt(*tab(i, True))[c] for i, L in enumerate(Lc)]
        lc = np.logaddexp(Lc[0], Lc[1]); g = lse(lc) > lse(Li); e = g != cop; p = e.mean()
        print(f"{K:2d} bits {kind:5s}: test error {p:.3f} +- {1.96*(p*(1-p)/S)**.5:.3f}; honest accused {g[~cop].mean():.3f}, plain copy missed {1-g[cop & (kindv==0)].mean():.3f}, disguised missed {1-g[cop & (kindv==1)].mean():.3f}; history right {(np.logaddexp(Li, lc).argmax(1) == t).mean():.3f}", flush=True)
