"""Round 7. The true law lies outside the open family. Receiver keeps all 256 uniform radius-1 rules open (alllaws.py of round 6).
Truth 'mixed': rule 90 on even cells, 30 on odd. Truth 'wide': next = previous XOR (cell-2) XOR (cell+1 AND cell+2).
'hedged' keeps half the prior on 'no known law', under which two reports say nothing about copying (Disguise.lean). Usage: outside.py mixed|wide SAMPLES"""
import sys, numpy as np
from ca import step_table
kind, S = sys.argv[1], int(sys.argv[2]); eps = .2; dis = 2*eps*(1-eps); rng = np.random.default_rng(76); TM = 96; s = np.arange(4096)
a, b0 = np.array(step_table(90, 6)), np.array(step_table(30, 6)); lay = np.arange(64); bit = lambda i: lay >> (i % 6) & 1
true = (a & 0b010101) | (b0 & 0b101010) if kind == "mixed" else sum((bit(i-2) ^ (bit(i+1) & bit(i+2))) << i for i in range(6))
def traj(f):
    x, y = s & 63, s >> 6; out = np.empty((4096, TM), np.int64)
    for t in range(TM): out[:, t] = x; x, y = f[x] ^ y, x
    return out
bb = lambda M, p: (M >> p & 1).astype(np.float32); G = traj(true); t = rng.integers(4096, size=S); fl = lambda e: (rng.random((S, TM)) < e).astype(np.float32)
g0, g1 = bb(G, 0)[t], bb(G, 1)[t]; o0, r1 = np.abs(g0-fl(eps)), np.abs(g1-fl(eps)); cop = rng.random(S) < .5
r2 = np.where(cop[:, None], np.abs(r1-fl(dis)), np.abs(g1-fl(eps))).astype(np.float32)
def ll(o, M): n = o.shape[1]; M = M[:, :n]; return -np.log((1-eps)/eps)*(o @ (1-2*M.T) + M.sum(1)) + n*np.log(1-eps)
def lse(L): m = L.max(1, keepdims=True); return (m + np.log(np.exp(L-m).sum(1, keepdims=True)))[:, 0]
Ts = (24, 48, 96); I = {n: [] for n in Ts}; C = {n: [] for n in Ts}
for rule in range(256):
    M = traj(np.array(step_table(rule, 6))); m0, m1 = bb(M, 0), bb(M, 1)
    for n in Ts: A = ll(o0[:, :n], m0)+ll(r1[:, :n], m1); I[n].append(lse(A+ll(r2[:, :n], m1))); C[n].append(lse(A))
for n in Ts:
    k = np.abs(r1-r2)[:, :n].sum(1); pr = k*np.log(dis)+(n-k)*np.log(1-dis); c0 = np.log(256*4096); li, lc = lse(np.array(I[n]).T)-c0, lse(np.array(C[n]).T)-c0+pr
    fr = -2*n*np.log(2)+pr
    for name, (i, c) in {"256 laws": (li, lc), "hedged": (np.logaddexp(li, fr), np.logaddexp(lc, fr))}.items():
        p = 1/(1+np.exp(np.clip(i-c, -500, 500))); print(f"truth {kind} T {n} {name:8s}: honest accused {np.mean(p[~cop]>=.95):.3f} (of {(~cop).sum()}), copier accused {np.mean(p[cop]>=.95):.3f}, forced-choice error {np.mean((p>.5)!=cop):.3f}", flush=True)
