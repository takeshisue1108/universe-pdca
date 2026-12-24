"""Round 7. Can copying be noticed when each witness may send only K bits after 96 steps?
Receiver: own noisy record of cell 0 (96 readings). Witnesses 1 and 2 both claim an independent noisy record of cell 1.
A copier takes witness 1's record, flips each reading (plain 2%, disguised 2e(1-e)), then follows the same sending protocol.
Messages: raw    K readings at evenly spread times
          label  K-bit random label of the sender's best noiseless fit to its own 96 readings (a cleaned report)
          split  K/2 label bits + K/2 raw readings
Receiver: Bayes over histories. Raw bits are exact. The two labels enter through a joint table of
(1 right, 2 right, equal) learned from separate training worlds, so label and split are achieved values, not optima.
Usage: shortmsg.py EPS TRAIN TEST"""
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
print(f"{len(H)} histories, {len(U)} distinct records of cell 1; eps {eps}, train {NTR}, test {NTE}")
for cname, delta in (("plain", .02), ("disguised", 2*eps*(1-eps))):
    a, b = draw(NTR, delta, np.random.default_rng(70)), draw(NTE, delta, np.random.default_rng(71))
    fa, fb = [(fit(d[2]), fit(d[3])) for d in (a, b)]
    for i, d in enumerate((a, b)):
        f, c = (fa, fb)[i], d[4]
        if i: print(f"{cname}: best fit right: witness 1 {np.mean(f[0]==inv[d[0]]):.3f}, honest 2 {np.mean((f[1]==inv[d[0]])[~c]):.3f}, copier {np.mean((f[1]==inv[d[0]])[c]):.3f}; "
                    f"fits equal: honest {np.mean((f[0]==f[1])[~c]):.3f}, copier {np.mean((f[0]==f[1])[c]):.3f}")
    for K in (6, 12, 24, 96):
        for kind in ("raw", "label", "split"):
            if K == 96 and kind != "raw": continue
            nl = {"raw": 0, "label": K, "split": K//2}[kind]; nr = K-nl; t, o0, r1, r2, cop = b; S = NTE
            Li = lw + ll(o0, X0, eps); Lc = Li.copy()
            if nr:
                pos = np.unique(np.round(np.linspace(0, T-1, nr)).astype(int)); assert len(pos) == nr
                q1, q2 = r1[:, pos], r2[:, pos]; A = ll(q1, X1[:, pos], eps); k = np.abs(q1-q2).sum(1)
                Li += A + ll(q2, X1[:, pos], eps); Lc += A + (k*np.log(delta) + (nr-k)*np.log(1-delta))[:, None]
            if nl:
                lab = np.random.default_rng(72).integers(1 << nl, size=len(U)); N = 1 << nl
                m1, m2 = lab[fa[0]], lab[fa[1]]; tr = lab[inv[a[0]]]
                cat = lambda x, y, z: (x == z)*4 + (y == z)*2 + (x == y)
                size = np.zeros(8); size[7] = 1; size[4] = size[2] = size[1] = N-1; size[0] = max((N-1)*(N-2), 1)
                tab = [np.log((np.bincount(cat(m1, m2, tr)[a[4] == g], minlength=8)+.5)/((a[4] == g).sum()+2.5)/np.maximum(size, 1)) for g in (False, True)]
                c = cat(lab[fb[0]][:, None], lab[fb[1]][:, None], lab[inv][None, :]); Li += tab[0][c]; Lc += tab[1][c]
            li, lc = lse(Li), lse(Lc); g = np.where(li == lc, np.random.default_rng(73).random(S) < .5, lc > li)
            M = np.logaddexp(Li, Lc); p = np.exp(M-lse(M)[:, None]); hit = p.argmax(1) == t
            e1 = (g != cop).mean(); se = 1.96*np.sqrt(e1*(1-e1)/S)
            print(f"  {cname:9s} {K:2d} bits {kind:5s}: copy-test error {e1:.3f} +- {se:.3f} | history right {hit.mean():.3f}, claimed {p.max(1).mean():.3f}; right when copied {hit[cop].mean():.3f}", flush=True)
