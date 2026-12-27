from itertools import product
from z3 import *
checks=0
def verify(expected,*clauses):
    global checks
    s=Solver(); s.add(*clauses)
    status=s.check()
    assert status==expected,(status,s)
    checks+=1
    return status

m,n,g,h=Reals('m n g h')
d=RealVal('0.2688')
u=lambda m,g:(1-m)*d+m*g
v=lambda m:(1-m)*d
verify(unsat,m>0,u(m,g)==u(n,h),v(m)==v(n),Or(m!=n,g!=h))
verify(sat,m>0,m<1,n>0,n<1,m!=n,g>=0,g<=1,h>=0,h<=1,g!=h,u(m,g)==u(n,h))
verify(sat,g!=h,u(0,g)==u(0,h),v(0)==v(0))
# Compare joint probability of Shared and Discord against independent base rate times P(Discord).
verify(unsat,m>0,m<1,g>=0,g<=1,Xor(m*g<m*u(m,g),g<d))
verify(unsat,m>0,m<1,g==d,m*g!=m*u(m,g))
verify(unsat,m>0,m<1,g>d,m*g<=m*u(m,g))

Case,(evangelists,news)=EnumSort('Case',['GospelComparison','ReceivedNews'])
agree,discord,colluded,suspect,true,flagged,verify_duty,checked = [
    Function(name,Case,BoolSort()) for name in ('ExactAgreement','ApparentDiscord','Colluded','CriticsSuspect','ClaimTrue','FlaggedMessenger','DutyToVerify','Checked')]
c=evangelists
n=news
facts=[discord(c),Not(agree(c)),Implies(agree(c),suspect(c)),
       flagged(n),Implies(flagged(n),verify_duty(n))]
for conv,infallible,transfer in product((False,True),repeat=3):
    p=facts+[Implies(colluded(c),agree(c)) if conv else True,
             Implies(checked(n),true(n)) if infallible else True,
             Implies(Not(colluded(c)),true(c)) if transfer else True]
    verify(sat,*p)
    no_c=verify(unsat if conv else sat,*p,colluded(c))
    tr=verify(unsat if conv and transfer else sat,*p,Not(true(c)))
    nv=verify(unsat if infallible else sat,*p,checked(n),Not(true(n)))
    print(conv,infallible,transfer,no_c,tr,nv)
# A different case can carry an obligation even when its report is true.
verify(sat,*facts,verify_duty(n),true(n))
print(get_version_string(),checks,'solver checks')
