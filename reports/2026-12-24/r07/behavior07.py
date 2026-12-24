"""Cycle 7. Signal timing, value probes and interpretive assumptions."""
from itertools import product
from fractions import Fraction as F
from math import comb
assert __debug__
# At a fixed visible cue, rows are (value, early announcement, action).
R=[(0,0,0),(1,1,1)]
extra=[(1,0,1),(0,1,0)]
for wide,paired,strict,belief in product(range(2),repeat=4):
    E=R+(extra if paired else [])
    # Goal response only (weak) or exact tracking (strong).
    def fits(f):
        return all(f[2*v+p]==y for v,p,y in E)
    maps=[f for f in product(range(2),repeat=4) if fits(f)]
    def ok(f):
        return all((f[2*v+p]==v if strict else f[2*v+p]<=v)
                   for v,p in product(range(2),repeat=2))
    # The control may or may not use an additional cue exactly correlated with value.
    twin=any(all(g[2*p+(v if wide else 0)]==y for v,p,y in E)
             for g in product(range(2),repeat=4))
    forced=all(map(ok,maps))
    # Candidate proxy requires rejecting the twin AND independently established
    # belief as well as the tested value criterion. No subjective claim.
    proxy=bool(not twin and forced and belief)
    assert twin==bool(wide or not paired)
    assert forced==bool(paired)
    assert proxy==bool(paired and not wide and belief)
    print("wide paired strict belief | twin forced proxy",wide,paired,strict,belief,twin,forced,proxy)
# Weak and strong become distinguishable with a one-sided failure to act.
assert all(0<=v for v in (0,1)) and not all(0==v for v in (0,1))
# Complete extension for partial tables on four cue contexts and two values.
count=0
for row in product((-1,0,1),repeat=8):
    conflict=any({row[i],row[i+1]}=={0,1} for i in range(0,8,2))
    twin=any(all(y==-1 or y==g[i//2] for i,y in enumerate(row)) for g in product(range(2),repeat=4))
    assert conflict!=twin
    count+=1
print("partial tables",count)

def loss(n,e):
    return sum(F(comb(n,j),2)*min(e**j*(1-e)**(n-j),e**(n-j)*(1-e)**j) for j in range(n+1))
for n in [1,3]:
    # One disagreement per pair, one common trial. Compare a policy tracking
    # value with an announcement copier. Unmatched data are all agreements.
    print('pairs',n,'unmatched',.5,'matched',float(loss(n,F(1,10))))
    # At probability 1/4 intended devaluation fails, so the valued response
    # survives. Set early signal=1 and use the devalued trial as discriminator.
    e1,e2=F(3,10),F(9,10)
    risk=sum(F(comb(n,j),2)*min(e1**j*(1-e1)**(n-j),e2**j*(1-e2)**(n-j)) for j in range(n+1))
    print("failed manipulation risk",float(risk))
# A response may reverse the public point or reproduce it. For each fixed v,
# compare an accurate baseline forecast p=v sent before or after the action.
for early,policy in product((0,1),('value','copy','reverse')):
    error=effect=0
    for v in range(2):
        p=v
        y= v if not early or policy=='value' else (p if policy=='copy' else 1-p)
        error+=int(y!=p)
        effect+=int(y!=v)
    print("early policy mismatch changed",early,policy,error/2,effect/2)
