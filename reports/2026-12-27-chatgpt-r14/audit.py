from itertools import product
from z3 import *
checks = 0
def check(expected, *clauses):
    global checks
    s=Solver()
    s.add(*clauses)
    result=s.check()
    assert result==expected, (clauses,result)
    checks+=1
    return str(result)

Author, (H,T)=EnumSort('Author',['Herodotus','Thucydides'])
Claim,(arg,war)=EnumSort('Claim',['ArgiveAllegation','WarEvent'])
included=Function('Included',Author,Claim,BoolSort())
obliged=Function('ObligedToBelieve',Author,Claim,BoolSort())
examined=Function('Examined',Author,Claim,BoolSort())
certain=Function('ClaimsCertainty',Author,Claim,BoolSort())
true=Function('TrueInWorld',Claim,BoolSort())
facts=[included(H,arg),Not(obliged(H,arg)),Not(certain(H,arg)),
       included(T,war),examined(T,war)]
for duty, guarantee, bridge in product((False,True),repeat=3):
    a,b=Consts('a b',Claim)
    assumptions=facts+[
        ForAll(a,Implies(included(H,a),obliged(H,a))) if duty else BoolVal(True),
        ForAll(a,Implies(examined(T,a),true(a))) if guarantee else BoolVal(True),
        ForAll(a,Implies(And(included(H,a),examined(T,b),a==b),certain(H,a))) if bridge else BoolVal(True)
    ]
    consistent=check(unsat if duty else sat,*assumptions)
    if duty: print(duty,guarantee,bridge,consistent); continue
    event=check(unsat if guarantee else sat,*assumptions,Not(true(war)))
    claim=check(sat,*assumptions,Not(true(arg)))
    print(duty,guarantee,bridge,consistent,event,claim)
# Truth on H's attributed claim can vary, even with a perfect check at a different locus.
check(sat,*facts,true(arg))
check(sat,*facts,Not(true(arg)))
# If a new exam is about exactly the same claim, the proposed certainty bridge is too strong.
check(unsat,*facts,examined(T,arg),
      Implies(And(included(H,arg),examined(T,arg)),certain(H,arg)))
check(sat,*facts,examined(T,arg))

# Brier gain in a split with calibrated posteriors. q is the chance of the first branch.
q,p0,p1=Reals('q p0 p1')
p=q*p1+(1-q)*p0
before=p*(1-p)
after=q*p1*(1-p1)+(1-q)*p0*(1-p0)
gap=q*(1-q)*(p1-p0)**2
check(unsat, before-after!=gap)
check(unsat, q>0,q<1,p0!=p1,gap<=0)
check(unsat, p0==p1,gap!=0)
print(get_version_string(),checks,'solver checks')
