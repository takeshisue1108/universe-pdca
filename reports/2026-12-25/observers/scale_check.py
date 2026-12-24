"""Independent check of three scaling claims, written without using the scaling scripts.
1 rule 90: a set of watched cells recovers every history iff gcd(n, position differences) = 1.
2 rule 90, two cells with gcd 1: exactly n (even n) or n+1 (odd n) readings.   3 rule 30, cells 0 and 1: worst case exactly 2n-2 readings."""
import itertools, random
from math import gcd
def rank_time(n, cells, R):
    basis = {}; full = None                         # symbolic: each cell value is a bit mask over the 2n initial bits
    x, y = [1 << i for i in range(n)], [1 << (n+i) for i in range(n)]
    for t in range(R):
        for c in cells:
            v = x[c]
            while v:
                h = v.bit_length()
                if h not in basis: basis[h] = v; break
                v ^= basis[h]
        if len(basis) == 2*n and full is None: full = t+1
        x, y = [x[i-1] ^ x[(i+1) % n] ^ y[i] for i in range(n)], x
    return len(basis), full
random.seed(7); k = 0
for n in range(3, 26):
    for _ in range(25):
        cells = sorted(random.sample(range(n), random.randint(1, min(n, 5)))); g = n
        for c in cells: g = gcd(g, c-cells[0])
        r, _t = rank_time(n, cells, 4*n+4); assert (r == 2*n) == (g == 1), (n, cells, r); k += 1
    for d in range(1, n):
        if gcd(d, n) == 1: assert rank_time(n, (0, d), 4*n)[1] == n + n % 2, (n, d)
print("claims 1 and 2 hold:", k, "random sets and every coprime pair, n = 3..25")
def worst30(n):
    m = (1 << n)-1; seen = {}
    rot = lambda v, s: ((v << s) | (v >> (n-s))) & m
    recs = [(a, b, 0) for a in range(1 << n) for b in range(1 << n)]; st = [[a, b] for a, b, _ in recs]; lab = [0]*len(st); R = 0
    while len(set(lab)) < len(st):
        ids = {}
        for i, (x, y) in enumerate(st):
            lab[i] = ids.setdefault((lab[i], x & 3), len(ids)); st[i] = [rot(x, 1) ^ (x | rot(x, n-1)) ^ y, x]
        R += 1
        if R > 6*n: return None
    return R
for n in range(3, 9): r = worst30(n); print("rule 30, n", n, "readings needed", r); assert r == 2*n-2
