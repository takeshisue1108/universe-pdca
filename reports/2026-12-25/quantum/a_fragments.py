"""A. One system qubit, k=10 environment qubits: who can know the pointer value, who can know the phase?
Exact state vectors (11 qubits); every number is compared with a formula. No randomness except the final check (seed 1)."""
import numpy as np
from functools import reduce
kron = lambda vs: reduce(np.kron, vs, np.ones(1))
tn = lambda M: np.abs(np.linalg.eigvalsh(M)).sum()                      # trace norm (Hermitian)
def branches(k, c):                                                      # environment state for pointer 0 and 1
    return kron([np.array([1., 0])]*k), kron([np.array([c, np.sqrt(1-c*c)])]*k)
def keep(psi, dk):                                                       # reduced state of the first factor (dimension dk)
    A = psi.reshape(dk, -1); return A @ A.conj().T
k = 10
print("k=10. best success for: pointer from m qubits | phase sign from system+m qubits | phase from m qubits, no system")
for c in (0.9, 0.7, 0.4):
    E0, E1 = branches(k, c)
    for m in (0, 1, 2, 5, 9, 10):
        d = 2**m
        D = tn(keep(E0, d) - keep(E1, d))/2
        plus, minus = [np.concatenate([E0, s*E1])/np.sqrt(2) for s in (1, -1)]
        V = tn(keep(plus, 2*d) - keep(minus, 2*d))/2
        env = lambda p: sum(keep(p.reshape(2, -1)[s], d) for s in (0, 1))
        V0 = tn(env(plus) - env(minus))/2
        assert abs(D - np.sqrt(1-c**(2*m))) < 1e-7 and abs(V - c**(k-m)) < 1e-9 and V0 < 1e-12
        print(f"c={c} m={m:2d}  {(1+D)/2:.4f} | {(1+V)/2:.4f} | {(1+V0)/2:.4f}")
print("\nPrice of sharing: n observers, each names the value with success p from a private fragment.")
print("Phase success for system + ONE observer (n-1 outside), and interference left between the two values (all n outside)")
for p in (0.9, 0.99):
    D = 2*p-1
    for n in (1, 2, 3, 5):
        c = np.sqrt(1-D*D); E0, E1 = branches(n, c)                      # one qubit per observer, overlap set by p
        plus, minus = [np.concatenate([E0, s*E1])/np.sqrt(2) for s in (1, -1)]
        V = tn(keep(plus, 4) - keep(minus, 4))/2; I = abs(E0 @ E1)
        assert abs(V - c**(n-1)) < 1e-9
        print(f"p={p} n={n}: phase success {(1+V)/2:.4f}, interference factor {I:.2e}")
print("\nArbitrary environments (random, entangled across fragments; pure, or mixed by an unseen part): D(rest)^2+V(sys+frag)^2")
rng = np.random.default_rng(1); top = {0: [0, 9], 2: [0, 9]}
for hidden in (0, 2):                                                    # qubits held by nobody
    for _ in range(300):
        dF, dR, dH = 4, 2**int(rng.integers(1, 4)), 2**hidden
        g = lambda: rng.normal(size=dF*dR*dH) + 1j*rng.normal(size=dF*dR*dH)
        E = [g(), g()]; E[1] = E[1] + rng.uniform(0, 6)*E[0]; E = [x/np.linalg.norm(x) for x in E]
        rest = [x.reshape(dF, dR, dH).transpose(1, 0, 2).reshape(dR, -1) for x in E]
        D = tn(rest[0]@rest[0].conj().T - rest[1]@rest[1].conj().T)/2
        X = E[0].reshape(dF, -1) @ E[1].reshape(dF, -1).conj().T         # system+fragment coherence block
        s = D*D + np.linalg.svd(X, compute_uv=False).sum()**2
        assert s <= 1+1e-9; top[hidden] = [max(top[hidden][0], s), min(top[hidden][1], s)]
    print(f"  hidden qubits {hidden}: 300 cases, sum between {top[hidden][1]:.4f} and {top[hidden][0]:.6f} (never above 1)")
