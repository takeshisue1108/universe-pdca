"""Check calendar masks, transport-free intervals, and heterogeneous trials."""
from datetime import date
from itertools import product
from z3 import And, Bool, Int, Not, Or, Q, Real, Solver, SolverFor, get_version_string

def check(name,expected,*facts,nra=False):
    s=SolverFor('QF_NRA') if nra else Solver()
    s.add(*facts)
    got=str(s.check())
    assert got==expected,(name,got)
    print(name,got)

print('Z3',get_version_string())
r,x,y,rl,ru,xl,xu,yl,yu=[Real(z) for z in 'r x y rl ru xl xu yl yu'.split()]
premises=[0<=rl,rl<=r,r<=ru,ru<=1,xl<=x,x<=xu,yl<=y,y<=yu]
q=r*x+(1-r)*y
check('convex lower envelope','unsat',*premises,
      q<rl*xl+(1-rl)*yl,q<ru*xl+(1-ru)*yl,nra=True)
check('convex upper envelope','unsat',*premises,
      q>rl*xu+(1-rl)*yu,q>ru*xu+(1-ru)*yu,nra=True)
check('omitting unflagged prevalence can hide missed matches','sat',
      r==Q(1,100),x==Q(1,2),y==Q(1,100),q>r*x,nra=True)
first=Q(4,5);a=Q(1,4);b=-Q(7,20)
check('high stratum encourages, low harms under direct assignment','unsat',
      Not(And(first*a>0,b<0,(a+b)/2<0)))
check('two tolerated 60-day residues alias at separation 59','sat',
      (59+Int('shift'))%60==0,Int('shift')>=-1,Int('shift')<=1)
check('weekday cannot separate exact multiple of seven','unsat',
      (Int('day')+14)%7!=Int('day')%7)

# Primary-source fields, historical time coordinate and an analyst's year frame.
year,day=Int('year'),Int('day')
dates=[date(y,3,d) for y,d in product(range(1723,1731),[20,31])]
candidate=Or(*[And(year==x.year,day==x.day) for x in dates])
for m,w,linked in product((False,True),repeat=3):
    p=[candidate]
    if m:p.append(Or(year==1726,year==1727))
    if w and linked:
        p.append(Or(*[And(year==x.year,day==x.day) for x in dates if x.weekday()==0]))
    check(f'inscription {int(m)}, weekday {int(w)}, same event {int(linked)}',
          'unsat' if m and w and linked else 'sat',*p,Not(And(year==1727,day==31)))

visible=Bool("outward_pain_sign")
felt=Bool("subjective_pain")
check("no outward signs, pain still possible","sat",Not(visible),felt)
check("no outward signs, absence of pain also possible","sat",Not(visible),Not(felt))
