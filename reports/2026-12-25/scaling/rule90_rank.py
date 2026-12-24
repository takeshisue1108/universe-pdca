"""Rule 90: what a set of watched cells can recover, and when. Checks statements A-E of PLAN.md."""
import random, sys
from math import gcd
from ca import functionals, ranks, step, Span
random.seed(1)

# --- reproduce the published n = 6 numbers
W = functionals(6, 24)
assert ranks(W, [0])[-1] == 6
r = ranks(W, [0, 1]); assert r[-1] == 12 and r.index(12) == 5
# second route: functionals agree with direct simulation
for _ in range(200):
    n = random.randint(3, 40); a, b = random.getrandbits(n), random.getrandbits(n); s = a | b << n
    W = functionals(n, 30)
    for t in range(30):
        assert all((a >> i & 1) == ((W[t][i] & s).bit_count() & 1) for i in range(n))
        a, b = step(90, a, b, n)
print("n=6 numbers reproduced; masks match direct simulation (200 random cases)")

def unseen(n, cells):
    """Dimension predicted by the reflection argument: period G, symmetric about p0, zero at every watched cell."""
    p0 = cells[0]; G = n
    for p in cells: G = gcd(G, 2 * (p - p0))
    zero = {(p - p0) % G for p in cells}
    orbits = {min(k, (G - k) % G) for k in range(G)}
    return 2 * len([k for k in orbits if k not in zero and (G - k) % G not in zero])

def closed(n, d):
    g = gcd(n, d)
    return 2 * (g - 1) if (n // g) % 2 == 0 else (g if g % 2 == 0 else g - 1)

# --- one cell, and two adjacent cells
for n in list(range(3, 201)) + [255, 256, 257, 300, 383, 384, 400]:
    W = functionals(n, 2 * n + 2)
    one = ranks(W, [0]); full = n + n % 2
    assert one[-1] == full and one.index(full) + 1 == full
    two = ranks(W, [0, 1])
    assert two[-1] == 2 * n and two.index(2 * n) + 1 == n + n % 2
print("one cell: rank n (even) / n+1 (odd); adjacent: full after n (even) / n+1 (odd) readings; n=3..200 and up to 400")

# --- every separation
cases = bad = 0
for n in range(3, 81):
    W = functionals(n, 2 * n + 2)
    for d in range(1, n // 2 + 1):
        r = ranks(W, [0, d]); cases += 1
        assert 2 * n - r[-1] == closed(n, d) == unseen(n, [0, d])
        assert (r[-1] == 2 * n) == (gcd(n, d) == 1)
        if r[-1] == 2 * n: assert r.index(2 * n) + 1 == n + n % 2
        else: bad += 1
print(f"two cells, every separation, n=3..80: {cases} cases, {bad} incomplete, all as predicted")

# --- m equally spaced versus adjacent pairs
print(" n   m | single cells evenly spaced: unseen bits | evenly spread adjacent pairs: unseen, readings, 2n/m")
for n, m in [(24, 2), (24, 4), (24, 6), (24, 8), (24, 12), (120, 4), (120, 12), (120, 60), (240, 2), (240, 10), (240, 40), (240, 120)]:
    W = functionals(n, 2 * n + 2); s = n // m
    e = [i * s for i in range(m)]; ue = 2 * n - ranks(W, e)[-1]
    assert ue == unseen(n, e) and (ue > 0) == (s > 1)
    q = [c for i in range(m // 2) for c in (i * 2 * s, i * 2 * s + 1)]
    r = ranks(W, q); assert r[-1] == 2 * n
    k = r.index(2 * n) + 1
    assert k == 2 * s
    print(f"{n:3d} {m:3d} | {ue:4d} | 0, {k}, {2*n/m:g}")

# --- random sets: the gcd criterion, and how often the lower bound is reached
tot = full = tight = 0; worst = 0
for _ in range(3000):
    n = random.randint(4, 60); m = random.randint(2, min(n, 10)); c = sorted(random.sample(range(n), m))
    r = ranks(functionals(n, n + 2), c); g = n
    for p in c: g = gcd(g, p - c[0])
    assert 2 * n - r[-1] == unseen(n, c) and (r[-1] == 2 * n) == (g == 1)
    tot += 1
    if g == 1:
        L = max((c[(i + 1) % m] - c[i] - 1) % n for i in range(m)); need = max(L + 2, -(-2 * n // m)) if L else 2
        k = r.index(2 * n) + 1; assert k >= need
        full += 1; tight += k == need; worst = max(worst, k / need)
print(f"random sets n<=60, m<=10: {tot} cases, {full} complete, bound reached in {tight}, worst ratio {worst:.2f}")
