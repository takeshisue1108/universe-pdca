"""Manipulation check per animal. Exact. Devaluation fails for the whole animal with chance F. On a low-value trial a value policy acts with
chance .1 if devaluation worked, .9 if it failed; a cue copier always .9. A separate check reads the animal's state: m independent consumption
tests, each wrong with chance c. The judge sees n acts and m check results. Prior 1/2. Usage: animal.py"""
from math import comb
B = lambda n, k, p: comb(n, k)*p**k*(1-p)**(n-k)
def err(n, m, c, F=.25):
    e = 0
    for k in range(n+1):
        for j in range(m+1):                       # j checks say "devalued"
            ok, bad = (1-F)*B(m, j, 1-c), F*B(m, j, c)
            e += min(ok*B(n, k, .1) + bad*B(n, k, .9), (ok+bad)*B(n, k, .9))/2
    return e
assert abs(err(3, 0, .1)-.146) < 5e-4 and abs(err(30, 0, .1)-.125) < 1e-4      # round 6 values
print("columns n = 1, 3, 10, 30 trials: all animals judged | error among animals whose check majority says devalued is limited by the same term")
for c in (0, .05, .1, .2, .3):
    for m in (0, 1, 3, 9):
        print(f"check error {c:.2f}, {m} checks: " + "  ".join(f"{100*err(n, m, c):6.2f}%" for n in (1, 3, 10, 30)))
def kept(n, m, c, F=.25):                          # use only animals for which every check says "devalued"
    ok, bad = (1-F)*(1-c)**m, F*c**m; t = ok+bad
    return sum(min((ok*B(n, k, .1)+bad*B(n, k, .9))/t, B(n, k, .9)) for k in range(n+1))/2, t
for c in (0, .05, .1, .2, .3):
    print(f"keep only animals passing all checks, error {c:.2f}: " + "; ".join(f"m {m}: error at 30 trials {100*kept(30, m, c)[0]:.2f}%, kept {100*kept(30, m, c)[1]:.1f}%" for m in (1, 3, 9)))
