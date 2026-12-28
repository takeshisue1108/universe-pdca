"""Arithmetic interval checks and two bounded reading maps."""
from itertools import product
from z3 import *
N,q,mu,loq,hiq,low,high,S,lowS,hiS=Reals('N q mu loq hiq low high S lowS hiS')
checks=0
def chk(result,*a):
    global checks
    sol=Solver();sol.add(*a);v=sol.check()
    assert v==result
    checks+=1
    return str(v)
base=[N>=0,loq>=0,loq<=q,q<=hiq,hiq<=1,mu==N*q,low<=mu,mu<=high]
chk(unsat,*base,N*hiq<low)
chk(unsat,*base,loq>0,N*loq>high)
chk(sat,*base,loq==0,q==0,N>10**9)
# N bounds and expected survivor bounds imply loss bounds when denominators are positive.
l,u=Reals('l u')
chk(unsat,0<l,l<=N,N<=u,0<=lowS,lowS<=S,S<=hiS,
    Or(1-S/N<1-hiS/l,1-S/N>1-lowS/u))
# Conditional survivor dating inversion.
a,b,n0,n1=Reals('a b n0 n1')
chk(unsat,(1-a)*n0+b*n1-b*(n0+n1)!=(1-a-b)*n0)
# Different (population, catchment) pairs retain the same Poisson-style expected count.
chk(sat,*base,N==500,q==RealVal('.08'),mu==40)
chk(sat,*base,N==1000,q==RealVal('.04'),mu==40)

Event,(noted,silent)=EnumSort('Event',['ReportedEvent','UnreportedCandidate'])
Book,(read,unread)=EnumSort('Book',['ReadTitle','UnreadCandidate'])
hears=Function('HearsAtTemple',Event,BoolSort())
great=Function('NotableEvent',Event,BoolSort())
recorded=Function('WrittenAtTemple',Event,BoolSort())
occurred=Function('Occurred',Event,BoolSort())
readBy=Function('ReadByCompiler',Book,BoolSort())
entry=Function('HasEntry',Book,BoolSort())
existed=Function('BookExisted',Book,BoolSort())
survives=Function('FullTextSurvives',Book,BoolSort())
e=Const('e',Event)
k=Const('k',Book)
source=[hears(noted),great(noted),occurred(noted),
        ForAll(e,Implies(And(hears(e),great(e)),recorded(e))),
        Not(recorded(silent)),readBy(read),existed(read),entry(read),
        Not(readBy(unread)),Not(entry(unread))]
for globalTemple,globalList,fullText in product((False,True),repeat=3):
    p=source+[
        ForAll(e,Implies(occurred(e),And(hears(e),great(e)))) if globalTemple else True,
        ForAll(k,Implies(existed(k),entry(k))) if globalList else True,
        ForAll(k,Implies(entry(k),survives(k))) if fullText else True]
    chk(sat,*p)
    print(globalTemple,globalList,fullText,
          chk(unsat if globalTemple else sat,*p,occurred(silent)),
          chk(unsat if globalList else sat,*p,existed(unread)),
          chk(unsat if fullText else sat,*p,Not(survives(read))))
print(get_version_string(),checks,'checks')
