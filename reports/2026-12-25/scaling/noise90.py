"""Rule 90, even n, two adjacent cells, each reading flipped with probability 0.1: exact chance that the best decoder gets all 2n bits.
The first n readings of both cells are 2n independent bits that determine the state (rule90_rank.py), and the record then repeats
with period n. So the best decoder is a majority vote on each of the 2n bits, and the chance is a product."""
import random
from math import comb, log, log2, ceil
from functools import lru_cache
from ca import step
E = 0.1

@lru_cache(None)
def wrong(k):
    """Chance that a majority of k noisy copies is wrong; a tie is a coin flip."""
    return sum((1 if 2 * j > k else .5 if 2 * j == k else 0) * comb(k, j) * E**j * (1 - E)**(k - j) for j in range(k + 1))

def success(n, R):
    q, r = divmod(R, n)
    return (1 - wrong(q)) ** (2 * (n - r)) * (1 - wrong(q + 1)) ** (2 * r)

def r95(n, target=.95):
    lo, hi = 0, 200 * n                     # success never falls as R grows
    while hi - lo > 1:
        mid = (lo + hi) // 2
        lo, hi = (lo, mid) if success(n, mid) >= target else (mid, hi)
    return hi

def floor95(n):
    """Fano + channel capacity: no rule, code or decoder with two noisy cells can reach 95% with fewer readings."""
    h = lambda p: -p * log2(p) - (1 - p) * log2(1 - p)
    return ceil((2 * n * .95 - h(.05)) / (2 * (1 - h(E))))

if __name__ == "__main__":
    random.seed(3)
    for _ in range(200):                    # period check by direct simulation
        n = 2 * random.randint(2, 200); a0 = a = random.getrandbits(n); b0 = b = random.getrandbits(n)
        for _ in range(n): a, b = step(90, a, b, n)
        assert (a, b) == (a0, b0)
    print("period n confirmed for 200 random even n up to 400")
    # Any m watched cells: a single 1 moving right one cell per step obeys the rule and is met by each cell once per lap.
    # The n such pulses touch disjoint readings, so success <= (1 - wrong(copies))^n with copies = m*R/n: again order (n/m) log n.
    for _ in range(100):
        n = random.randint(3, 60); cells = random.sample(range(n), random.randint(1, n)); used = set()
        for j in range(n):
            a, b = 1 << j, 1 << (j + 1) % n; hit = set()
            for t in range(n):
                assert a == 1 << (j + t) % n
                hit |= {(t, c) for c in cells if a >> c & 1}; a, b = step(90, a, b, n)
            assert len(hit) == len(cells) and not hit & used; used |= hit
    print("moving pulses: one reading per watched cell per lap, never shared (100 random cases)")
    print("       n   readings for 95%   per cell   copies of each bit   sure bound n*ceil(ln(40n)/0.511)   information floor")
    for n in (4, 6, 8, 10, 20, 100, 1000, 10**4, 10**5, 10**6):
        R = r95(n); up = n * ceil(log(40 * n) / -log(2 * (E * (1 - E)) ** .5)); assert floor95(n) <= R <= up
        print(f"{n:8d} {R:12d} {R/n:12.2f} {R/n:14.2f} {up:24d} {floor95(n):24d}")
