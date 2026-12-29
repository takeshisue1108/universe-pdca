"""Model checks for transport, hypotheses about date labels, and trial estimands."""
from itertools import product
from z3 import And, Bool, If, Int, Not, Or, Q, Real, Solver, SolverFor, get_version_string

def check(name, expected, *premises, nonlinear=False):
    solver=SolverFor("QF_NRA") if nonlinear else Solver()
    solver.add(*premises)
    result=str(solver.check())
    assert result==expected, (name,result)
    print(name,result)

print("Z3",get_version_string())
q,r,s,f,sl,su,fl,fu=[Real(x) for x in ("q","r","s","f","sl","su","fl","fu")]
premises=[q>=0,q<=1,s>=sl,s<=su,f>=fl,f<=fu,r==s*q+f*(1-q)]
env=And(r>=sl*q+fl*(1-q),r<=su*q+fu*(1-q))
check("transported calibration implies envelope","unsat",*premises,Not(env),nonlinear=True)
check("changed target f can violate envelope","sat",q==Q(1,100),r==Q(184,10000),
      sl==Q(8,10),su==Q(9,10),fl==Q(1,1000),fu==Q(4,1000),Not(env),nonlinear=True)
check("same flag rate in incompatible latent capture worlds","sat",
      r==Q(184,10000),s==Q(85,100),q==Q(1,100),f==Q(1,100),r==s*q+f*(1-q),
      r==Q(85,100)*Q(1,50)+Q(1,700)*(1-Q(1,50)),nonlinear=True)
m,n,ql=Real("m"),Real("N"),Real("q_lower")
check("rate floor implies total upper endpoint","unsat",m>0,n>0,ql>0,q*n==m,q>=ql,
      n*ql>m,nonlinear=True)
check("same frame-free record count allows large total","sat",m==30,n>10**9)
a,b,u,v=Q(1,4),-Q(7,20),Q(4,5),Q(1,10)
check("policy gain and universal gain opposite","unsat",
      Not(And((a+b)/2<0,(u*a+v*b)/2>0)))

# One synthetic record dated Sep 14, with ambiguous style. Pair physical-day
# offsets and nominal labels relative to Sep 13 proleptic Gregorian.
day=Int("gregorian_day")
new=Bool("new_style")
week=Int("weekday")  # Mon=0; Sep 14 Gregorian was Thursday.
for scope, reliable_weekday, same_event in product((False,True),repeat=3):
    facts=[Or(day==14,day==25),day==If(new,14,25),week==If(day==14,3,0)]
    if scope:
        facts.append(new)
    if reliable_weekday and same_event:
        facts.append(week==3)
    check(f"masked date {int(scope)}{int(reliable_weekday)}{int(same_event)} rejects rival",
          "unsat" if scope or (reliable_weekday and same_event) else "sat",
          *facts,day==25)
delta_label,delta_elapsed=Int("delta_label"),Int("delta_elapsed")
check("elapsed time survives the jump in labels","sat",delta_label==12,delta_elapsed==1)
check("reading that all protected obligations advance is inconsistent with proviso",
      "unsat",delta_elapsed==1,delta_elapsed==delta_label,delta_label==12)
