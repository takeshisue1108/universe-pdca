from itertools import product
from z3 import *
checks=0
def chk(want,*facts):
    global checks
    s=Solver();s.add(*facts)
    v=s.check();assert v==want,(v,want)
    checks+=1
    return v

# Both worlds have the same pre-policy score and observed treatment risk.
Q=RealVal
low,treated,c=Q('1/4'),Q('3/8'),Q('1/8')
a,b=Q('3/4'),Q('3/8')
dep=(low+treated+c)/2
chk(unsat,dep!=Q('3/8'))
chk(unsat,Or((low+a)/2-dep<=0,(low+b)/2-dep>=0))
bh,bl=Q('3/4'),Q('1/4')
brier=(low*(1-2*bl)+bl*bl+treated*(1-2*bh)+bh*bh)/2
chk(unsat,brier!=Q('9/32'))
h=Real('untreated_high')
d=(h-treated-c)/2
chk(unsat,0<=h,h<=1,Or(d<Q('-1/4'),d>Q('1/4')))
chk(sat,0<=h,h<=1,d<0)
chk(sat,0<=h,h<=1,d>0)
# Finite grid union accounting (two tails each).
alpha=Q('1/20')
chk(unsat,3*13*2*alpha/182+4*2*alpha/14>alpha)

Case,(mencius,wheel)=EnumSort('LearnerCase',['RuleExample','WheelwrightChild'])
rule=Function('ReceivedRule',Case,BoolSort())
mastery=Function('Mastery',Case,BoolSort())
words=Function('FullVerbalAccount',Case,BoolSort())
direct=Function('TransmissionInNarratedAttempt',Case,BoolSort())
possible=Function('BenefitWithAdditionalPracticePossible',Case,BoolSort())
base=[rule(mencius),Not(mastery(mencius)),Not(words(wheel)),Not(direct(wheel))]
for suffices,futility,verbal in product((False,True),repeat=3):
    p=base+[
      Implies(rule(mencius),mastery(mencius)) if suffices else True,
      Implies(rule(mencius),Not(possible(mencius))) if futility else True,
      Implies(possible(wheel),words(wheel)) if verbal else True]
    chk(unsat if suffices else sat,*p)
    if not suffices:
        print(suffices,futility,verbal,
              chk(unsat if futility else sat,*p,possible(mencius)),
              chk(unsat if verbal else sat,*p,possible(wheel)))
# A constructive countermodel: both cases admit training gains while preserving source constraints.
chk(sat,*base,possible(mencius),possible(wheel))
print(get_version_string(),checks,'solver checks')
