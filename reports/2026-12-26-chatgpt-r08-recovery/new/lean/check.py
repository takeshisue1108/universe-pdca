import sys
from itertools import combinations,product
from collections import Counter
from z3 import *
sys.path.insert(0,'../../original')
from channel08 import W,P,Q,sites,plan,machine,cell,group,short
print('Z3',get_version_string())
def summary(w):
    return sum(machine(w,p,plan[p])<<(p-2) for p in sites)
def parity(x): return x.bit_count()%2
diffs=Counter(summary(u)^summary(v) for u,v in Q)
print('summary differences',sorted(diffs.items()))
assert 0 not in diffs
# Global output is a linear syndrome of the four final bits.
for k in range(1,5):
    valid=[m for m in combinations(range(1,16),k) if all(any(parity(d & x) for x in m) for d in diffs)]
    bits=[Bool(f'b_{j}_{i}') for j in range(k) for i in range(4)]
    s=Solver()
    def odd(xs): return Sum([If(x,1,0) for x in xs])%2==1
    s.add(*[Or(*[odd([bits[j*4+i] for i in range(4) if d>>i&1]) for j in range(k)]) for d in diffs])
    res=s.check();print('linear outputs',k,'solutions',len(valid),'z3',res,'example',valid[:1])
    assert (res==sat)==bool(valid)
    if valid: break
best=valid[0]
# General (nonlinear) encoding of summary states, graph edges induced by residual pairs.
edges={tuple(sorted((summary(u),summary(v)))) for u,v in Q}
for k in (1,2,3,4):
    c=[Int(f'c{i}') for i in range(16)]
    s=Solver();s.add(*[And(x>=0,x<2**k) for x in c],*[c[a]!=c[b] for a,b in edges])
    res=s.check(); print('nonlinear bits',k,res)
    if res==sat:
        model=s.model(); print('lookup',[model[x].as_long() for x in c]); break
print('edges',sorted(edges))
# Meaning: P = positional representation, O = omen claims, R = ritual preparation.
# Documentary features are independent Boolean predicates, not intentions.
p,o,r= Bools('P O R')
for label,conditions in [('Dunhuang',[p,o]),('Daigoji',[r])]:
    s=Solver();s.add(*conditions)
    profiles=[]
    for row in product([False,True],repeat=3):
        s.push(); s.add(*[x==v for x,v in zip([p,o,r],row)])
        if s.check()==sat: profiles.append(row)
        s.pop()
    print(label,'possible profiles',profiles)
    # A single exclusive genre cannot encode documented coexistence.
    if label=='Dunhuang':
        s.push();s.add(PbEq([(p,1),(o,1),(r,1)],1));print('exclusive genre',s.check());assert s.check()==unsat;s.pop()
# Bridge: shared astronomical referent does not imply shared documentary function.
u=list(Bools('Pu Ou Ru'));v=list(Bools('Pv Ov Rv'))
same_ref=Bool('same_referent')
s=Solver();s.add(same_ref,u[0],u[1],v[2],Or(*[a!=b for a,b in zip(u,v)]))
print('same referent different roles',s.check(),s.model());assert s.check()==sat
# Full role profile cannot identify a private intention: unconstrained latent variable.
i1,i2=Bools('intention1 intention2')
s=Solver();s.add(*[a==b for a,b in zip(u,v)],i1!=i2)
print('same roles different intentions',s.check());assert s.check()==sat
# In an artificial archive of all eight profiles, exact role recovery needs >=3 bits.
for k in (2,3):
    codes=[Int('doc'+str(j)) for j in range(8)]
    s=Solver();s.add(*[And(c>=0,c<2**k) for c in codes],Distinct(*codes))
    res=s.check(); print('role code bits',k,res);assert (res==sat)==(k>=3)
from collections import Counter
hits_all=sum(parity(summary(u)^summary(v)) for u,v in P)
print('parity distinguishes all 57 pairs:',hits_all)
assert all(parity(summary(u)^summary(v)) for u,v in Q)
assert not any(all(parity(d & m) for d in diffs) for m in range(1,15))
# Actual side information: pair class and live-address selection.
for u,v in P:
    live=[p for p in sites if cell(u,p,39)!=cell(v,p,39)]
    decoder=(lambda w:cell(w,live[0],39)) if live else (lambda w:parity(summary(w)))
    assert decoder(u)!=decoder(v)
print('all 57 pairs recoverable with live or aggregate parity')
# Explicit conditional deadline for a separate aggregator.
L,g,d=Ints('L g d')
s=Solver();s.add(L==8,g>=0,d>=0,35+g<=39,39+d<=47,d==L,g>4)
assert s.check()==unsat
print('35+g<=39 implies g<=4: unsat counterexample')
# Exact parity sensitivity under independent per-input bit flips.
from fractions import Fraction
for e in (Fraction(1,100),Fraction(1,10)):
    err=sum(e**sum(t)*(1-e)**(4-sum(t)) for t in product((0,1),repeat=4) if sum(t)%2)
    assert err==(1-(1-2*e)**4)/2
    print('input flip',e,'parity error',err,float(err))
