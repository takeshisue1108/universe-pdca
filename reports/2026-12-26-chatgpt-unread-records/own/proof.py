from z3 import *
print("Z3", get_version_string())
def check(label, premises, conclusion):
    s=Solver();s.add(*premises,Not(conclusion));r=s.check()
    print(label,r, s.model() if r==sat else "")
    assert r==unsat
rho,f,sA,sB,sS,k=Reals("rho f sA sB sS k")
# symmetric common-mode mixture, equal marginal accuracy sA=sB
pre=[rho>=0,rho<1,f>=0,f<=1,sS>=0,sA>=0,sA<=1]
delta=sS*sA*(1-rho)
check("threshold equivalence",pre, (delta>f*(1-rho*rho))==(sS*sA>f*(1+rho)))
check("shared-noise rho range",[k>=0,k<1,sA>=0,sA<1,rho==k+(1-k)*sA*sA],And(rho>=0,rho<1))
# Independence conditional on all A; B unread contribution zero.
t=Real("t");check("unread expectation zero",[rho>=0,rho<=1,t>=-1,t<=1],t*((1+rho)/2*(1-rho)+(1-rho)/2*(-1-rho))==0)
check("known B expected max",[rho>=0,rho<=1],(1+rho)/2*(1-rho)+(1-rho)/2*(1+rho)==1-rho*rho)
# Humanities: observed agreement at site and independent stemma evidence are different.
linked, changed, coincident, prior, direct= Bools("linked changed coincident prior direct")
# shared change explained by known common ancestor OR coincident innovation.
base=[Implies(changed,Or(linked,coincident)),Implies(direct,linked)]
for known in [False,True]:
 for nocoin in [False,True]:
  for direct_provenance in [False,True]:
   s=Solver();s.add(*base)
   if known:s.add(changed)
   if nocoin:s.add(Not(coincident))
   if direct_provenance:s.add(direct)
   s.push();s.add(Not(linked));r=s.check();s.pop()
   expected=direct_provenance or (known and nocoin)
   assert (r==unsat)==expected
   print("reading map",known,nocoin,direct_provenance,"common lineage forced",r==unsat)
# Counterexample to direct copying from shared lineage.
s=Solver();s.add(*base,changed,Not(coincident),Not(direct));assert s.check()==sat
print("shared error cannot force direct copying",s.model())
# A separate known lineage can be true although agreement concerns a preserved reading.
s=Solver();s.add(*base,linked,Not(changed),Not(coincident));assert s.check()==sat
print("known lineage without shared innovation",s.model())
# finite independent check of conditional randomization test probability for all
# report masks and B agreement counts through n=7. Exact integers, not sampling.
from math import comb
from itertools import combinations
count=0
for n in range(1,8):
 for mask in range(1<<n):
  m=mask.bit_count()
  for d in range(n+1):
   hist=[0]*(n+1)
   for subset in combinations(range(n),d):
    v=sum(1<<i for i in subset)
    hist[(v&mask).bit_count()]+=1
   for a in range(n+1):
    expected=comb(m,a)*comb(n-m,d-a) if 0<=a<=m and 0<=d-a<=n-m else 0
    assert hist[a]==expected
   count+=1
print("finite hypergeometric conditional count checks",count)
