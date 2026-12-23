"""Cycles 3-4. Exact losses for the original and revised protocols."""
if not __debug__:
    raise RuntimeError("Assertions must be enabled")
from itertools import product
from functools import reduce
from operator import xor
from fractions import Fraction as F
from collections import Counter
H=list(product((0,1),repeat=6))
Y=list(product((0,1),repeat=3))
def sig(h,I):
    return reduce(xor,[i for i in I if h[i-1]],0)
C={(h[2],h[4],h[5]):h for h in H if sig(h,range(1,7))==0}
def send(h,e):
    a=sig(h,(1,2,3))
    t=a^e[0]^(2*e[1])
    s=t^sig(h,(4,5,6))
    b=int(s in (3,7))^e[2]
    return (h[2]^b,h[4]^int(s==5),h[5]^int(s==6)),h[:3]+(b,),h[3:]+(t,)
def dist(h,g): return sum(a!=b for a,b in zip(h,g))
print('views', [sorted(set(Counter(send(h,(0,0,0))[i] for h in H).values()))
                for i in (1,2,0)])
print('cost by error', [sum(dist(h,C[send(h,e)[0]]) for h in H) for e in Y])
for p in [0,1,10,50]:
    w={m:Counter() for m in Y}
    for h,e in product(H,Y):
        m=send(h,e)[0]
        w[m][h]+=p**sum(e)*(100-p)**(3-sum(e))
    N=64*100**3
    assert sum(sum(v.values()) for v in w.values())==N
    fixed=sum(t*dist(h,C[m]) for m,v in w.items() for h,t in v.items())
    opt=sum(min(sum(t*dist(h,g) for h,t in v.items()) for g in H)
            for v in w.values())
    success=sum(max(v.values()) for v in w.values())
    print(p,F(fixed,N),F(opt,N),F(success,N))

# The revised protocol packs the first three bits into integer a and
# the last three into b. R returns a packed reply and two stored bits.
from fractions import Fraction
S=[0,0,0,3,3,0,0,0]
L=[[1,1],[1,0],[1,0],[0,0],[1,1],[0,1],[0,1],[0,0]]
R=[[4,3,2,3,2,5,2,2]]*3+[[4,4,4,3,4,5,2,5]]
C=[3,43,55,31,4,44,48,24]
sums=[0]*8
for h,e in product(range(64),range(8)):
    a,b=h%8,h//8
    t=R[S[a]^(e%4)][b]
    out=C[4*L[a][(t//4)^(e//4)]+t%4]
    sums[e]+=(out^h).bit_count()
print("error sums",sums)
for pct in [0,1,10,50]:
    p=Fraction(pct,100)
    D=sum(s*p**e.bit_count()*(1-p)**(3-e.bit_count())
          for e,s in enumerate(sums))/64
    print(pct,"percent",D,"previous",1+7*p/2-3*p*p)
    if pct==10:assert D==Fraction(6,5)<Fraction(5,4)
assert sums==[72,80,80,88,104,112,112,120]
# One bit each way, no duplicate forward message
short=[0]*4
for h,e in product(range(64),range(4)):
    a,b=h%8,h//8
    t=R[3*((S[a]//3)^(e%2))][b]
    out=C[4*L[a][(t//4)^(e//2)]+t%4]
    short[e]+=(out^h).bit_count()
assert short==[72,88,104,120]
print("two bits",short)

for pct in (0,1,10,50):
    p=F(pct,100)
    loss=sum(s*p**i.bit_count()*(1-p)**(2-i.bit_count()) for i,s in enumerate(short))/64
    assert loss==F(9,8)+F(3,4)*p
