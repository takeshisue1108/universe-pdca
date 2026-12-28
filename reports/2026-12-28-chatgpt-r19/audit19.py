from itertools import product
from z3 import *
checks=0
def ck(want,*f):
    global checks
    s=Solver();s.add(*f)
    got=s.check()
    assert want==got
    checks+=1
    return got
# Check error accounting given each tail bound on the predeclared grid.
a=RealVal('1/20')
ck(unsat,3*13*2*(a/182)+4*2*(a/14)>a)
ck(unsat,7*2*(a/14)>a)
# Denominator and unidentified hidden type.
n,q,m,l,u=Reals('n q m l u')
ck(unsat,n>=0,l>0,q>=l,m==n*q,m<=u,n*l>u)
cap=Real('claimed_upper')
ck(sat,cap==1000000000,n>cap,q==0,m==n*q)
# Positive but very small capture can also preserve the same expected count.
ck(sat,cap==1000000000,n>cap,q>0,q<1,m==1,m==n*q)
# Causal disclosure example under equal baseline risk strata.
p=RealVal('3/4')
e=RealVal('2/3')
post=p*(1-e)
c=RealVal('1/4')
ck(unsat,Or(p*e<=c,post!=RealVal('1/4')))
ck(unsat,(p-post)/2<=c/2)
# Two types and different channels. The narrative event is separate from the craft skill.
Event,(candidate,)=EnumSort('Event',['Candidate'])
Skill,(wheel,)=EnumSort('Skill',['WheelwrightCraft'])
Occurrence,Awareness,Plan,Execution,OriginalEntry,SurvivingEntry=[
    Function(x,Event,BoolSort()) for x in ['Occurred','Aware','Planned','Executed','InitiallyRecorded','SurvivingRecord']]
Mastered,Expressed,Passed= [Function(x,Skill,BoolSort()) for x in ['HasSkill','ExpressesFully','PassedOn']]
x=candidate
base=[Awareness(x),Plan(x),Not(SurvivingEntry(x)),
    Implies(And(Occurrence(x),Awareness(x),Plan(x),Execution(x)),OriginalEntry(x)),
    Mastered(wheel),Not(Expressed(wheel))]
for execute,preserve,text_only in product((False,True),repeat=3):
    fs=base+[Execution(x) if execute else True,
             Implies(OriginalEntry(x),SurvivingEntry(x)) if preserve else True,
             Implies(Passed(wheel),Expressed(wheel)) if text_only else True]
    ck(sat,*fs)
    print(execute,preserve,text_only,
          ck(unsat if execute and preserve else sat,*fs,Occurrence(x)),
          ck(unsat if text_only else sat,*fs,Passed(wheel)))
print(get_version_string(),checks,'solver checks')
