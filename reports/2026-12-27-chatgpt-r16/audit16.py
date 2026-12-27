from itertools import product
from z3 import *
checks=0
def ck(expected,*clauses):
    global checks
    z=Solver();z.add(*clauses)
    r=z.check()
    assert r==expected,(r,z)
    checks+=1
    return r
# Per-episode expected KL E under targeting, D under a full extra read.
b,d,e,q=Reals('baseline full targeted discord')
domain=[0<q,q<1,q*d<e,e<d,b>=0]
ck(unsat,*domain,Xor(e*(b+1)>d*(b+q),b*(d-e)<e-q*d))
ck(unsat,*domain,b==1,e*(b+1)>=d*(b+q),2*e<d*(1+q))
# Moment check for two exchangeable A reads given X and independent B.
a=RealVal('.1')
def e1(m,f):return a+m*(1-2*a)*f
def e2(m,f):return a*a+m*(f*f-2*a*f+a*(1-a))
m1,m2,f1,f2=map(RealVal,['.45','.20','.20','.45'])
ck(unsat,Or(e1(m1,f1)!=e1(m2,f2),e2(m1,f1)!=e2(m2,f2)))
# Retained trees cannot separate the specified positive hazard family.
k,t,p=Reals('k t p')
s=1/(1+k*t)
birth=p*(1+k*t)
death=p*k*t+k/(1+k*t)
speed=-k/(1+k*t)**2
ck(unsat,k>=0,t>=0,p>0,Or(death<0,birth*s!=p,speed!=p-s*(death+p)))

Event,(rain,sea)=EnumSort('Event',['RainExample','SeaRescueReport'])
With=Function('OutcomeWithAct',Event,BoolSort())
Without=Function('OutcomeWithoutAct',Event,BoolSort())
RitualRole=Function('RitualRole',Event,BoolSort())
RoleEndorsed=Function('RoleAscribedInText',Event,BoolSort())
CapturesDeaths=Function('DisplayCapturesDeaths',Event,BoolSort())
SurvivorPictures=Function('PicturesOfSurvivors',Event,BoolSort())
Benefit=lambda r:And(With(r),Not(Without(r)))
# Xunzi episode, counterfactual paraphrase; Cicero's narrated exchange, not observed rates.
p0=[With(rain),Without(rain),RoleEndorsed(rain),
    SurvivorPictures(sea),Not(CapturesDeaths(sea))]
for causal,force,transfer in product((False,True),repeat=3):
    p=p0+[
      Implies(RoleEndorsed(rain),Benefit(rain)) if causal else True,
      Implies(SurvivorPictures(sea),Benefit(sea)) if force else True,
      Implies(RoleEndorsed(rain),RitualRole(sea)) if transfer else True]
    ck(unsat if causal else sat,*p)
    if causal:continue
    v=ck(unsat if force else sat,*p,Not(Benefit(sea)))
    r=ck(unsat if transfer else sat,*p,Not(RitualRole(sea)))
    print(causal,force,transfer,v,r)
ck(sat,*p0,Benefit(sea))
ck(sat,*p0,Not(Benefit(sea)))
print(get_version_string(),checks,'solver checks')
