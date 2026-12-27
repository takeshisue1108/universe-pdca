from z3 import *
from itertools import product
checks=0
def check(expected,*conds):
    global checks
    solver=Solver();solver.add(*conds)
    r=solver.check()
    assert r==expected
    checks+=1
    return r

# Let actual V0,V1 be surviving counts; observed O0 is mass read as old.
a,b,v0,v1=Reals('a b v0 v1')
tot=v0+v1
old=(1-a)*v0+b*v1
check(unsat,old-b*tot!=(1-a-b)*v0)
from z3 import RealVal as R
# Equal date data even though true original composition differs, if confusion is unknown.
check(sat,v0==50,v1==50,a==R('.2'),b==R('.1'),old==45)
check(sat,v0==40,v1==60,a==R('.1'),b==R('.15'),old==45)
# At selectivity 0, an added hidden count changes the total with no observations.
n,s,h=Reals('n s h')
check(unsat,n>0,h>0,s>0,s<=n, (n+h-s)*n<=(n-s)*(n+h))
# Opposite capture–recapture bias signs from the collaborator's exact examples.
for q,r in [(R('.5'),R('.1')),(R('.1'),R('.5'))]:
    p1,p2=R('.8'),R('.1')
    Eg=(p1+p2)*(q+r)/4
    Eq=(p1*q+p2*r)/2
    check(unsat,Not(Eg<Eq) if str(q)=='1/2' else Not(Eg>Eq))

Work,(known,uncatalogued)=EnumSort('Work',['ListedWork','UnlistedCandidate'])
Attested,ExistsBefore,Listed,Investigated,OriginalOrder = [
    Function(x,Work,BoolSort()) for x in ['Attested','ExistsBefore','Listed','Investigated','OriginalOrder']]
w=Const('w',Work)
facts=[Listed(known),Investigated(known),Attested(known),ExistsBefore(known),
       Not(Listed(uncatalogued)),Not(Attested(uncatalogued))]
for roster,negative,order in product((False,True),repeat=3):
    p=facts+[ForAll(w,Implies(ExistsBefore(w),Listed(w))) if roster else True,
             ForAll(w,Implies(Not(Attested(w)),Not(ExistsBefore(w)))) if negative else True,
             ForAll(w,Implies(Investigated(w),OriginalOrder(w))) if order else True]
    check(sat,*p)
    absent=check(unsat if roster or negative else sat,*p,ExistsBefore(uncatalogued))
    ordering=check(unsat if order else sat,*p,Not(OriginalOrder(known)))
    print(roster,negative,order,absent,ordering)
print(get_version_string(),checks,'solver checks')
