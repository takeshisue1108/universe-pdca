"""Round 7. A forger who knows the law. It takes witness 1's record of cell 1, finds the best noiseless fit, and writes a NEW record
of that fit with fresh honest-rate reading errors. Exact Bayes test by a receiver who knows the law, the forger's method and has its own record
of cell 0. If the fit is right the forged record has exactly the law of an honest one, so test error >= (1 - P(fit wrong))/2 for ANY test.
Usage: forger.py EPS SAMPLES"""
import sys, numpy as np
from collections import Counter
from ca import worlds
eps, S = float(sys.argv[1]), int(sys.argv[2]); rng = np.random.default_rng(74); TM = 96
W = Counter(worlds(6, (90, 30), TM)); H = list(W); w = np.array([W[h] for h in H], float); w /= w.sum(); lw = np.log(w)
X = np.array(H, dtype=np.int64); X0 = (X & 1).astype(np.float32); X1 = (X >> 1 & 1).astype(np.float32)
def ll(o, M): return -np.log((1-eps)/eps)*(o @ (1-2*M.T) + M.sum(1)) + o.shape[1]*np.log(1-eps)
def lse(L): m = L.max(1, keepdims=True); return (m + np.log(np.exp(L-m).sum(1, keepdims=True)))[:, 0]
for T in (6, 12, 24, 48, 96):
    U, inv = np.unique(X1[:, :T], axis=0, return_inverse=True); inv = inv.ravel(); lpu = np.log(np.bincount(inv, w))
    t = rng.choice(len(H), S, p=w); fl = lambda: (rng.random((S, T)) < eps).astype(np.float32); x1 = X1[t][:, :T]
    o0, r1 = np.abs(X0[t][:, :T]-fl()), np.abs(x1-fl()); cop = rng.random(S) < .5
    f = (ll(r1, U) + lpu).argmax(1); ok = f == inv[t]; r2 = np.abs(np.where(cop[:, None], U[f], x1)-fl()).astype(np.float32)
    A = lw + ll(o0, X0[:, :T]) + ll(r1, X1[:, :T]); B = A + ll(r2, X1[:, :T])
    k = np.abs(r2-U[f]).sum(1); lf = k*np.log(eps)+(T-k)*np.log(1-eps)
    li, lc = lse(B), lse(A)+lf; e = np.mean((lc > li) != cop)
    def sc(L, m): p = np.exp(L[m]-lse(L[m])[:, None]); return (p.argmax(1) == t[m]).mean(), p.max(1).mean()
    b, o = sc(B, cop), sc(A, cop); bad = cop & ~ok
    q = f"fit wrong: {bad.sum()} cases, count both right {sc(B, bad)[0]:.2f} claims {sc(B, bad)[1]:.2f}; count one right {sc(A, bad)[0]:.2f} claims {sc(A, bad)[1]:.2f}" if bad.sum() > 9 else "fit wrong: too few"
    print(f"eps {eps} T {T:2d}: fit right {ok.mean():.3f} -> any test errs at least {ok.mean()/2:.3f}; Bayes test errs {e:.3f} | when forged: count both right {b[0]:.3f} claims {b[1]:.3f} (gap {b[1]-b[0]:+.3f}); count one right {o[0]:.3f} claims {o[1]:.3f} | {q}", flush=True)
