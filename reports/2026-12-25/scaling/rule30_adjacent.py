"""Rule 30, two adjacent watched cells: exactly 2n-2 readings, for every ring size.
Upper bound: the record fixes the cell to the left, x[t][i-1] = x[t+1][i] ^ x[t-1][i] ^ (x[t][i] | x[t][i+1]); repeat.
Lower bound: an explicit pair of histories that agree on both cells for 2n-3 readings."""
import random
from ca import step
random.seed(2)

def run(a, b, n, R, back=False):
    rows = [a, b]
    while len(rows) < R: rows.append(step(30, rows[-2], rows[-1], n)[1])
    return rows

def decode(c0, c1, n):
    """c0, c1: readings of cells 0 and 1 as lists. Returns layers t = n-2 and n-1, then runs time backwards to 0."""
    col = {0: dict(enumerate(c0)), 1: dict(enumerate(c1))}
    for k in range(1, n - 1):
        R_, C = col[2 - k], col[1 - k]
        col[-k] = {t: C[t + 1] ^ C[t - 1] ^ (C[t] | R_[t]) for t in range(k, len(c0) - k)}
    layer = lambda t: sum(col[1 - k][t] << ((1 - k) % n) for k in range(n))
    late, early = layer(n - 1), layer(n - 2)
    for _ in range(n - 2): late, early = step(30, late, early, n)   # the law is its own time reversal
    return early, late

for n in list(range(3, 40)) + [100, 333, 1000]:
    for _ in range(20 if n < 100 else 3):
        a, b = random.getrandbits(n), random.getrandbits(n); rows = run(a, b, n, 2 * n - 2)
        assert decode([x & 1 for x in rows], [x >> 1 & 1 for x in rows], n) == (a, b)
    ones = (1 << n) - 1                                   # all cells 1 is a constant history
    later, earlier = ones ^ (1 << 2 % n), ones            # change cell 2 in layer n-1 only
    for _ in range(n - 2): later, earlier = step(30, later, earlier, n)
    rows = run(earlier, later, n, 2 * n - 2)
    assert rows[n - 2] == ones and rows[n - 1] == ones ^ (1 << 2 % n)
    same = [r & 3 == 3 for r in rows]
    assert all(same[:2 * n - 3]) and not same[2 * n - 3]
print("rule 30, cells 0 and 1: decoder succeeds with 2n-2 readings, explicit pair agrees for 2n-3; n=3..39, 100, 333, 1000")
