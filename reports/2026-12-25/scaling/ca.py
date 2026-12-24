"""Shared pieces. x[t+1][i] = x[t-1][i] XOR f(x[t][i-1], x[t][i], x[t][i+1]) on a ring of n cells.
Cell i is bit i of an integer (or integer array). A state is x[0] + (x[1] << n)."""
if not __debug__:
    raise RuntimeError("run without -O: the asserts are the checks")
import numpy as np

def step(rule, prev, cur, n):
    mask = (1 << n) - 1
    left = ((cur << 1) & mask) | (cur >> (n - 1))    # bit i holds cell i-1
    right = (cur >> 1) | ((cur & 1) << (n - 1))      # bit i holds cell i+1
    f = left ^ right if rule == 90 else left ^ (cur | right)
    return cur, prev ^ f

def successor(rule, n):
    """Array F with F[state] = state one step later (a permutation of the 4^n states)."""
    s = np.arange(4 ** n, dtype=np.int32)
    a, b = step(rule, s & ((1 << n) - 1), s >> n, n)
    return a | (b << n)

def functionals(n, R):
    """Rule 90: out[t][i] = 2n-bit mask of the initial bits whose XOR is x[t][i]."""
    prev, cur = [1 << i for i in range(n)], [1 << (n + i) for i in range(n)]
    out = [prev]
    for _ in range(R - 1):
        out.append(cur)
        prev, cur = cur, [prev[i] ^ cur[i - 1] ^ cur[(i + 1) % n] for i in range(n)]
    return out

class Span:
    """Linear span over GF(2)."""
    def __init__(self): self.b = {}
    def add(self, v):
        while v:
            h = v.bit_length()
            if h not in self.b:
                self.b[h] = v
                return True
            v ^= self.b[h]
        return False
    def __len__(self): return len(self.b)

def ranks(W, cells):
    """Rank of the joint record after 1, 2, ... readings."""
    s, out = Span(), []
    for row in W:
        for c in cells: s.add(row[c])
        out.append(len(s))
    return out
