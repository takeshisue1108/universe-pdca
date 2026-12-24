"""C. One received qubit posing as two witnesses. A verifier sends each claimed witness a copy of the same random
BB84 state, then names the basis; both must report the bit. A copier received only one of the two qubits.
C1 bound on (eA, eB); C2 exact error rates of a test; C3 same by random sampling (seed 3); C4 what breaks it."""
import numpy as np, itertools
from math import comb, log, exp, lgamma
Z, X, I = np.diag([1., -1]), np.array([[0, 1.], [1, 0]]), np.eye(2)
rng = np.random.default_rng(3); BR = (1-1/np.sqrt(2))/2                   # 0.1464
kr3 = lambda a, b, c: np.kron(np.kron(a, b), c)
print("C1. strength sA=1-2eA, sB=1-2eB (errors averaged over both bases). Claim: sA^2+sB^2 <= 1 for any copier")
best = 0; ob = lambda t: np.cos(t)*Z + np.sin(t)*X
for phi in np.linspace(0, np.pi/2, 13):
    for a, b in itertools.product(np.linspace(0, np.pi, 25), repeat=2):  # A0=Z, A1=ob(a); B0=Z, B1=ob(b)
        PA = (kr3(Z, Z, I)+kr3(X, ob(a), I))/2; PB = (kr3(Z, I, Z)+kr3(X, I, ob(b)))/2
        w = np.linalg.eigvalsh(np.cos(phi)*PA+np.sin(phi)*PB)[-1]; assert w <= 1+1e-9; best = max(best, w)
print(f"  grid, one qubit each: largest value {best:.6f}")
def robs(d):                                                             # random +-1 observable
    q = np.linalg.qr(rng.normal(size=(d, d))+1j*rng.normal(size=(d, d)))[0]; return q@np.diag(rng.choice([-1, 1], d))@q.conj().T
rb = 0
for _ in range(300):
    A, B = [robs(4) for _ in "01"], [robs(4) for _ in "01"]; phi = rng.uniform(0, np.pi/2); i4 = np.eye(4)
    W = np.cos(phi)*(kr3(Z, A[0], i4)+kr3(X, A[1], i4))/2+np.sin(phi)*(kr3(Z, i4, B[0])+kr3(X, i4, B[1]))/2
    rb = max(rb, np.linalg.eigvalsh(W)[-1])
assert rb <= 1+1e-9; print(f"  300 random strategies with two qubits each: largest {rb:.4f}")
# two explicit copiers
st = [[np.array([1., 0]), np.array([0, 1.])], [np.array([1, 1])/np.sqrt(2), np.array([1, -1])/np.sqrt(2)]]
mid = [np.array([np.cos(np.pi/8), np.sin(np.pi/8)]), np.array([-np.sin(np.pi/8), np.cos(np.pi/8)])]
err = np.mean([1-(mid[x]@st[b][x])**2 for b in (0, 1) for x in (0, 1)]); assert abs(err-BR) < 1e-12
print(f"  copier 1, measure halfway between the bases and give both the result: eA=eB={err:.4f}, always wrong together")
# cloner for a pair of equatorial bases: |0>->|00>, |1>->cos(f)|10>+sin(f)|01>; bases X and Y
f = np.pi/4; both = one = 0
for b, x in itertools.product((0, 1), repeat=2):
    ph = (1j if b else 1)*(-1)**x; v = np.array([1, ph*np.sin(f), ph*np.cos(f), 0])/np.sqrt(2); g = np.array([1, ph])/np.sqrt(2)
    M = np.outer(g, g.conj()); ea = 1-np.vdot(v, np.kron(M, I)@v).real; both += np.vdot(v, np.kron(M, M)@v).real/4; one += ea/4
assert abs(one-BR) < 1e-12; print(f"  copier 2, best cloner: eA=eB={one:.4f}, both right {both:.4f} (copier 1: {1-err:.4f})")

print("\nC2. Test: n rounds, S = wrong answers of A and B together, call it a copier if S > s. Honest: independent errors q.")
lb = lambda n, j, p: 0. if p == 0 and j == 0 else -np.inf if p == 0 else lgamma(n+1)-lgamma(j+1)-lgamma(n-j+1)+j*log(p)+(n-j)*log(1-p)
cdf = lambda n, s, p: sum(exp(lb(n, j, p)) for j in range(s+1))
def kl(a, p): return (a*log(a/p) if a > 0 else 0)+(1-a)*log((1-a)/(1-p))
def need(q, miss, target=.01):
    n = 1
    while n < 20000:
        s = 0
        while 1-cdf(2*n, s, q) > target: s += 1
        if miss(n, s) <= target: return n, s
        n += 1 if n < 400 else 20
known = lambda n, s: cdf(n, s//2, BR)                                    # copier 1, exact
anyc = lambda n, s: 1. if s/(2*n) >= BR else exp(-n*kl(s/(2*n), BR))     # any copier (exponential-moment bound, also with memory)
rows = {}
for q in (0, .02, .05, .08, .10, .12):
    a, b = need(q, known), need(q, anyc); rows[q] = (a, b)
    print(f"  honest error {q:.2f}: rounds for 1% both ways: copier 1 {a[0]} (limit {a[1]}), any copier {b[0]} (limit {b[1]})")
n = 1
while (1-BR)**n > .01: n += 1
print(f"  honest error 0: any copier passes n rounds with probability at most 0.8536^n, below 1% at n={n}"); assert n == 30
# 'both right' statistic for comparison
print("  if only 'both right' is counted, an honest pair equals the copier bound at q =", round(1-np.sqrt(1-BR), 4))

print("\nC3. sampled check, 20000 repeats (seed 3)")
for q in (.02, .05, .10):
    n, s = rows[q][0]; hon = rng.binomial(2*n, q, 20000); cop = np.zeros(20000, int)
    for _ in range(n):                                                   # simulate states and Born rule round by round
        b, x = rng.integers(0, 2, 20000), rng.integers(0, 2, 20000); p1 = np.array([[(mid[1]@st[i][j])**2 for j in (0, 1)] for i in (0, 1)])[b, x]
        cop += 2*((rng.random(20000) < p1).astype(int) != x)
    fa, ms = (hon > s).mean(), (cop <= s).mean(); ex = 1-cdf(2*n, s, q), known(n, s)
    assert abs(fa-ex[0]) < .004 and abs(ms-ex[1]) < .004
    print(f"  q={q}: n={n}, honest accused {fa:.4f} (exact {ex[0]:.4f}), copier missed {ms:.4f} (exact {ex[1]:.4f})")

print("\nC4. what breaks it (total variation = best advantage of any one-round test; 0 means no test at any n)")
q = .05; hon = np.outer([1-q, q], [1-q, q])
def table(read, fa, fb):                                                 # (A wrong, B wrong) table: one reading, then private flips
    t = np.zeros((2, 2))
    for y, py in ((0, 1-read), (1, read)):
        t += py*np.outer([1-fa, fa] if y == 0 else [fa, 1-fa], [1-fb, fb] if y == 0 else [fb, 1-fb])
    return t
tv = lambda a, b: np.abs(a-b).sum()/2
t0 = tv(hon, table(0, q, q)); assert t0 < 1e-12
print(f"  one basis only, or basis known in advance; copier reads perfectly and adds 5% noise: {t0:.4f}")
print(f"  one basis only; copier's own reading is wrong 5% of the time: {min(tv(hon, table(q, a, b)) for a in np.linspace(0,.2,41) for b in np.linspace(0,.2,41)):.4f}")
def best_q():                                                            # quantum copier 1 and noise
    return min(tv(hon, table(BR, a, b)) for a in np.linspace(0, .2, 41) for b in np.linspace(0, .2, 41))
print(f"  two bases, copier 1 plus any added noise: {best_q():.4f}")
for L in (0, .1, .3, .5):                                                # answer only if a guessed basis was right
    print(f"  silence allowed in {L:.0%} of rounds: copier error can fall to at most {BR*(1-2*L)/(1-L):.4f} (this attack; not claimed optimal)")
sim = rng.integers(0, 2, (2, 100000)); hit = sim[0] == sim[1]; print(f"  50% attack sampled: silent {1-hit.mean():.3f}, wrong when speaking 0")
k = 10; c = .4; e1 = np.array([1.])                                      # natural record: reference-system pair, system copied to k qubits
for _ in range(5): e1 = np.kron(e1, [c, np.sqrt(1-c*c)])                 # each witness holds 5 of the 10
e0 = np.zeros(32); e0[0] = 1; r0, r1 = np.outer(e0, e0), np.outer(e1, e1)
dz = np.abs(np.linalg.eigvalsh(r0-r1)).sum()/2
full = np.zeros((2, 2*32*32)); full[0] = np.kron([1, 0], np.kron(e0, e0))/np.sqrt(2); full[1] = np.kron([0, 1], np.kron(e1, e1))/np.sqrt(2)
fr = [(h@full).reshape(2, 32, 32) for h in np.array([[1, 1], [1, -1]])/np.sqrt(2)]
rx = [sum(v[s]@v[s].T for s in (0, 1)) for v in fr]; dx = np.abs(np.linalg.eigvalsh(rx[0]-rx[1])).sum()/2
ee = (1-(dz+dx)/2)/2; assert dx < 1e-12 and 2*ee > 2*BR
print(f"  two HONEST witnesses of a natural record (5 of 10 qubits each): Z error {(1-dz)/2:.4f}, X error {(1-dx)/2:.4f}, average {ee:.4f} -> judged copiers")
