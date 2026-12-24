"""10% reading noise, exact best (maximum-likelihood) decoder over all 4^n states, random true states and noise.
usage: noise30.py rule cells n trials Rmax     (cells like 0,1)"""
import sys
import numpy as np
from ca import step
from noise90 import success, floor95
rule, cells, n, trials, Rmax = int(sys.argv[1]), [int(c) for c in sys.argv[2].split(",")], *map(int, sys.argv[3:6])
rng = np.random.default_rng(1000 * rule + n)
s = np.arange(4 ** n, dtype=np.int32); a, b = s & ((1 << n) - 1), s >> n
obs = np.empty((Rmax, len(cells), 4 ** n), dtype=np.uint8)
for t in range(Rmax):
    for j, c in enumerate(cells): obs[t, j] = (a >> c) & 1
    a, b = step(rule, a, b, n)
del s, a, b
assert Rmax * len(cells) < 256
win = np.zeros(Rmax + 1); cost = np.empty(4 ** n, dtype=np.uint8); tmp = np.empty_like(cost)
for _ in range(trials):
    true = int(rng.integers(4 ** n)); cost[:] = 0
    flips = rng.random((Rmax, len(cells))) < .1
    for t in range(Rmax):
        for j in range(len(cells)):
            np.bitwise_xor(obs[t, j], obs[t, j, true] ^ np.uint8(flips[t, j]), out=tmp); cost += tmp
        m = cost.min()
        if cost[true] == m: win[t + 1] += 1 / np.count_nonzero(cost == m)
p = win / trials; se = np.sqrt(p * (1 - p) / trials)
first = lambda v: next((R for R in range(Rmax + 1) if v[R] >= .95), None)
line = f"rule {rule} cells {cells} n={n:2d} trials {trials}: 95% at R={first(p)} (range {first(p+2*se)}..{first(p-2*se)}), 50% at {next(R for R in range(Rmax+1) if p[R]>=.5)}, floor {floor95(n)}"
if n == 6 and Rmax >= 96: line += f", at R=96: {p[96]:.4f}"
if rule == 90 and n % 2 == 0 and cells == [0, 1]:
    ex = np.array([success(n, R) for R in range(Rmax + 1)]); z = np.abs(p - ex) / np.sqrt(np.maximum(ex * (1 - ex), 1 / trials) / trials)
    assert z.max() < 4.5
    line += f", exact formula {first(ex)}, largest deviation {z.max():.1f} s.e."
print(line, flush=True)
