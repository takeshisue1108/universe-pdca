from z3 import *
from fractions import Fraction as F
from math import comb
from itertools import product
print('Z3',get_version_string())
def check(name,base,bad):
 s=Solver();s.add(*base,bad);r=s.check();print(name,r);assert r==unsat
f,c,e,u,a = Reals('f c e u a')
base=[f>=0,f<=1,c>=0,c<=1,e>=0,e<Q(1,2),1-f*c>0,u*(1-f*c)==f*(1-c)]
check('conditional access threshold',base,Xor(u>=1-2*e,f*(1-2*e*c)>=1-2*e))
# Correction: f*(1 - 2 e c) >= 1 - 2e, obtained from f(1-c) >= (1-2e)(1-fc)
check('given feasible copy probability, exact agreement',[u>=1-2*e,u<=1,e>=0,e<Q(1,2),a*u==u/2+Q(1,2)-e],Or(a<0,a>1,u*a+(1-u)/2!=1-e))
check('below threshold no per-entry agreement mimic',[u>=0,u<1-2*e,e>=0,e<Q(1,2),a>=0,a<=1],u*a+(1-u)/2>=1-e)
# product after a single coordinate matches; hand induction general K, verify one arbitrary product step.
x,y,z=Reals('x y z')
check('product extension',[x==y],x*z!=y*z)
E=F(8,25);target=1-2*E
print('honest disagreement',E,'required unlogged residual fraction',target)
def bayes(n,e1,e2):
 return sum(min(comb(n,k)*e1**k*(1-e1)**(n-k),comb(n,k)*e2**k*(1-e2)**(n-k)) for k in range(n+1))/2
for cc in (F(0),F(1,4),F(1,2),F(3,4),F(9,10),F(1)):
 threshold=target/(1-2*E*cc)
 print('log recall',cc,'collapse total access',threshold,float(threshold))
for ff,cc in product((F(1,8),F(1,2),F(3,4)),(F(0),F(1,2),F(9,10))):
 uu=ff*(1-cc)/(1-ff*cc)
 forg=max(E,(1-uu)/2)
 print('total/read-log recall/residual read/n12 risk',ff,cc,float(uu),float(bayes(12,E,forg)))
# Check entire finite joint law of archive, report, log flag (not only mismatch marginal).
# Here each binary coordinate has independently sampled access and logged if accessed.
def law(ff,cc,K):
 uu=ff*(1-cc)/(1-ff*cc); ll=ff*cc
 copy=F(1,2)+(F(1,2)-E)/uu if uu>=target else F(1)
 # for logged values: forger intentionally simulates e, because its access is known.
 honest={};forged={}
 for b,r,l in product(range(2),repeat=3):
    mass=(ll if l else 1-ll)/2
    honest[b,r,l]=mass*((1-E) if b==r else E)
    agree=(1-E) if l else uu*copy+(1-uu)/2
    forged[b,r,l]=mass*(agree if b==r else 1-agree)
 def tensor(p):
    return [prod([p[v] for v in seq]) for seq in product(p,repeat=K)]
 def prod(a):
    v=F(1)
    for x in a:v*=x
    return v
 h,g=tensor(honest),tensor(forged)
 return sum(abs(a-b) for a,b in zip(h,g))/2
for ff,cc in [(F(1,2),F(0)),(F(1,2),F(1,2)),(F(3,4),F(1,2)),(F(3,4),F(9,10))]:
 z=law(ff,cc,3)
 print('joint TV K3',ff,cc,z,float(z))
 assert (z==0)==(ff*(1-2*E*cc)>=target)
# Two dependence sources: copy ancestry vs common systematic error.
def majority_error(n,p):
 assert n%2
 return sum(comb(n,k)*p**k*(1-p)**(n-k) for k in range(n//2+1,n+1))
b=F(1,5);eps=F(1,10)
def group_error(n):return b+(1-2*b)*majority_error(n,eps)
for G,N in [(1,9),(3,3),(9,1),(1,99)]:
 risk=majority_error(G,group_error(N))
 print('independent modalities',G,'readings each',N,'risk',risk,float(risk))
check('common bias floor',[x>=0,x<=Q(1,2),y>=0,y<=Q(1,2)],x+(1-2*x)*y<x)
# Primary-source reading: witness honestly represents perceived appearance, which may differ from physical trace.
P,S,R,I,C= Bools('physical_line perceived_line reported_line intentional_builder independent_drawing')
s=Solver();s.add(C,S,R,R==S,Not(P),Not(I))
print('independent truthful drawings but no line',s.check());assert s.check()==sat
s=Solver();s.add(P,Not(I));print('physical line without builder',s.check());assert s.check()==sat
s=Solver();s.add(R,Not(S));print('reported line need not prove perception (without fidelity premise)',s.check());assert s.check()==sat
# Map three distinct links, no implication licensed without its premise.
for a,b,c in product((False,True),repeat=3):
 s=Solver();s.add(R)
 if a:s.add(Implies(R,S))
 if b:s.add(Implies(S,P))
 if c:s.add(Implies(P,I))
 verdict=[]
 for p in (S,P,I):
    s.push();s.add(Not(p));verdict.append(s.check()==unsat);s.pop()
 assert verdict==[a,a and b,a and b and c]
 print('reading reporting_fidelity perception_veridical artificial_only',a,b,c,'entails seen physical builder',verdict)
# Source (Evans & Maunder p494) table; counts from two experiments, not population estimate.
rows=[(17,2,2,2),(19,3,2,2),(22.5,4,4,4),(24,3,2,3),(28.5,8,5,6),(32.5,4,0,0),(34.5,4,2,4),(37.5,11,2,3)]
print('experiments8/9 n, Phison, Euphrates',*[sum(r[i] for r in rows) for i in (1,2,3)])
for rs in (rows[:2],rows[2:5],rows[5:]):
 print('distance stratum Euphrates',sum(r[3] for r in rs),'/',sum(r[1] for r in rs))
