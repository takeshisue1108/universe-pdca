from z3 import *
from itertools import product
print('Z3',get_version_string())
def impossible(name,constraints,bad):
 s=Solver();s.add(*constraints,bad);r=s.check();print(name,r);assert r==unsat
def possible(name,conditions):
 s=Solver();s.add(*conditions);r=s.check();print(name,r,s.model());assert r==sat
# If one permitted adversary is the copier, worst error >= copier risk.
a,b,cap=Reals('a b cap')
impossible('copier lower bound transfers',[a>=0,a<=1,b>=0,b<=1,cap>=b],(a+cap)/2<(a+b)/2)
# Conditional distribution of rank is common under both hypotheses.
# Two rank values sufficient for this algebraic machine check. General m follows by finite summation.
p,d0,d1,h,f=Reals('p d0 d1 h f')
d=p*d0+(1-p)*d1
C=[p>=0,p<=1,d0>=0,d0<=1,d1>=0,d1<=1,h>=0,f>=0]
impossible('averaged verdict is admissible',C,Or(d<0,d>1))
impossible('rank marginal preserves both risks',C,Or(h*(p*(1-d0)+(1-p)*(1-d1))!=h*(1-d),f*(p*d0+(1-p)*d1)!=f*d))
# A hidden deterministic check at site0 has no worst-case coverage of site1.
# If attacker commits before observing a fair private check, risk of detecting either single discrepancy is 1/2.
q,t=Reals('q t')
impossible('two-site private check ceiling',[q>=0,q<=1,t<=q,t<=1-q],t>Q(1,2))
possible('fair private check attains ceiling',[q==Q(1,2),t==Q(1,2),t<=q,t<=1-q])
# Reading map: the documented notion of non-awareness is weaker than an actual private random draw.
# These are analyst predicates on a protocol, not author equivalences.
hidden,random,coverage,commit=Bools('hidden random positive_coverage commit_before')
possible('concealed but deterministic and incomplete coverage',[hidden,Not(random),Not(coverage),commit])
possible('random but disclosed before commitment',[random,Not(hidden),coverage,Not(commit)])
possible('unseen random time but one-site coverage',[random,hidden,Not(coverage),commit])
# Conditional guarantee: all alternatives are checked with positive probability, and attacker commits before.
# It also requires an informative check, distinct from the mere fact of scrutiny.
informative,detect=Bools('informative positive_detection')
base=[detect==And(coverage,commit,informative)]
for bits in product([False,True],repeat=3):
 vals=[x==v for x,v in zip([coverage,commit,informative],bits)]
 s=Solver();s.add(*base,*vals);assert s.check()==sat
 print('reading',bits,'positive detection',s.model().eval(detect))
possible('hidden inspection does not entail detection',base+[hidden,Not(detect)])
# Conditional design tradeoff: missed request incurs fair guess, aggregate already ready.
from fractions import Fraction as F
for ee in (F(1,100),F(1,10)):
    flip=lambda k:(1-(1-2*ee)**k)/2
    ask=(2*flip(1)+flip(2))/3; par=flip(4)
    threshold=(par-ask)/(F(1,2)-ask)
    print('hop error',ee,'ask',ask,'parity',par,'missing request threshold',threshold,float(threshold))
    x=Real('request_miss')
    asq=lambda f:Q(f.numerator,f.denominator)
    loss=(1-x)*asq(ask)+x/2
    impossible('threshold equivalence',[x>=0,x<=1],Xor(loss>asq(par),x>asq(threshold)))
