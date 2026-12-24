"""B. Histories: which sequences of values have probabilities, and which can several observers know?
B1 system turned by a rotation between three recordings, 3 environment qubits each (10 qubits).
B2 two rival families of histories around one recording by k=8 qubits."""
import numpy as np, itertools
from functools import reduce
kr = lambda *a: reduce(np.kron, a, np.ones(1))
e = lambda c: (np.array([1., 0]), np.array([c, np.sqrt(1-c*c)]))
tn = lambda M: np.abs(np.linalg.eigvalsh(M)).sum()
P = [np.diag([1., 0]).astype(complex), np.diag([0, 1.]).astype(complex)]
Rx = lambda a: np.array([[np.cos(a/2), -1j*np.sin(a/2)], [-1j*np.sin(a/2), np.cos(a/2)]])
def record(psi, env, c, k):                                              # controlled preparation of k fresh qubits
    v = [kr(*[e(c)[s]]*k) for s in (0, 1)]
    return np.stack([np.outer(psi[0], v[0]).ravel(), np.outer(psi[1], v[1]).ravel()])
def run(alpha, c, k, T, hist=None):                                      # psi has shape (2, environment)
    psi = np.array([[1.], [0]], complex)
    for t in range(T):
        psi = Rx(alpha) @ psi
        if hist is not None: psi = P[hist[t]] @ psi
        psi = record(psi, None, c, k)
    return psi
print("B1. T=3, k=3 qubits per time, quarter-turn rotation. Largest interference by number of differing times")
T, k = 3, 3; H = list(itertools.product((0, 1), repeat=T))
for c in (1.0, 0.9, 0.7, 0.4):
    B = {h: run(np.pi/2, c, k, T, h) for h in H}; big = {}
    assert np.allclose(sum(B.values()), run(np.pi/2, c, k, T))
    for h, g in itertools.combinations(H, 2):
        r = abs(np.vdot(B[g], B[h]))/np.sqrt(np.vdot(B[h], B[h]).real*np.vdot(B[g], B[g]).real)
        d = sum(x != y for x, y in zip(h, g)); want = 0 if h[-1] != g[-1] else c**(k*d)
        assert abs(r-want) < 1e-9; big[d] = max(big.get(d, 0), r)
    # one observer holds one qubit from each time: guess the whole history (square-root measurement, optimal by symmetry)
    vec = np.array([kr(*[e(c)[x] for x in h]) for h in H]); G = vec@vec.T; w, U = np.linalg.eigh(G)
    guess = np.mean(np.diag(U@np.diag(np.sqrt(np.abs(w)))@U.T)**2)
    assert abs(guess - ((1+np.sqrt(1-c*c))/2)**T) < 1e-6 and np.allclose([np.vdot(b, b).real for b in B.values()], 1/8)
    print(f"  c={c}: d=1 {big[1]:.4f}, d=2 {big[2]:.4f}; one observer names the whole history {guess:.4f}, all three do {guess**3:.4f}")
print("Sum rule at the second time: P(final 0) really found, against 1/2 = sum over the two intermediate values")
for c in (1.0, 0.9, 0.7, 0.4):
    psi = Rx(np.pi/2) @ run(np.pi/2, c, k, 1); p = np.vdot(psi[0], psi[0]).real
    assert abs(p - (1-c**k)/2) < 1e-12; print(f"  c={c}: {p:.4f}")
print("\nB2. State |y+>, one recording by k=8 qubits. Family Z: value before/after. Family X: X-value before/after.")
k = 8; h = np.array([[1, 1], [1, -1]])/np.sqrt(2); X = [np.outer(h[i], h[i]).astype(complex) for i in (0, 1)]
y = np.array([[1], [1j]])/np.sqrt(2)
def worst(fams, c):                                                      # largest normalised off-diagonal; fams: before, after
    B = {}
    for pre in itertools.product(range(2), repeat=len(fams[0])):
        for post in itertools.product(range(2), repeat=len(fams[1])):
            v = y
            for F, i in zip(fams[0], pre): v = F[i] @ v
            v = record(v, None, c, k)
            for F, i in zip(fams[1], post): v = F[i] @ v
            if np.linalg.norm(v) > 1e-9: B[pre+post] = v/np.linalg.norm(v)
    return max(abs(np.vdot(a, b)) for a, b in itertools.combinations(B.values(), 2)), len(B)
for c in (0.9, 0.4):
    z, x, zx = worst(([P], [P]), c), worst(([X], [X]), c), worst(([X, P], [X]), c)
    assert z[0] < 1e-9 and x[0] < 1e-9 and zx[0] > 1-1e-9
    print(f"  c={c}: worst interference Z family {z[0]:.1e}, X family {x[0]:.1e}, both merged {zx[0]:.3f}")
    E0, E1 = [kr(*[e(c)[s]]*k) for s in (0, 1)]
    for m in (1, 4, 7, 8):
        r = lambda v: (lambda A: A@A.T)(v.reshape(2**m, -1))
        dz = tn(r(E0)-r(E1))/2; same, flip = (E0+E1)/2, (E0-E1)/2       # "did X change?" branches, unnormalised
        dx = tn(r(same)-r(flip)); assert abs(dx - c**(k-m)) < 1e-9
        print(f"    m={m} of 8 qubits: names Z {(1+dz)/2:.4f}; names whether X changed {(1+dx)/2:.4f} (blind guess {(1+c**k)/2:.4f})")
