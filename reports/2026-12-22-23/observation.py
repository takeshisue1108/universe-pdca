"""Cycle 5. Exact finite observations, transfer tests, and a communication bound."""
if not __debug__:
    raise RuntimeError("Assertions must be enabled")
from itertools import combinations,product
from collections import Counter,defaultdict
def evolve(rule,s,n=6,T=24):
    mask=(1<<n)-1
    x,y=s&mask,s>>n
    out=[]
    for t in range(T):
        out.append(x)
        l=((x<<1)&mask)|(x>>(n-1))
        r=x>>1|((x&1)<<(n-1))
        z=l^(r if rule==90 else (r|x))
        x,y=y^z,x
    return out
def trace(row,p):
    return sum((x>>p&1)<<t for t,x in enumerate(row))
def masks(rows):
    return [sum((x>>i&1)<<j for j,x in enumerate(rows)) for i in range(6)]
def rank(rows):
    b={}
    keep=[]
    for i,z in enumerate(rows):
        while z and z.bit_length() in b:z^=b[z.bit_length()]
        if z:
            b[z.bit_length()]=z
            keep.append(i)
    return keep
rows=[evolve(90,1<<i) for i in range(12)]
cols=[masks(xs) for xs in zip(*rows)]
A=[x[0] for x in cols]
B=[x[1] for x in cols]
kept=rank(A+B)
print("rank steps",kept,[hex((A+B)[j]) for j in kept])
print("joint ranks",[len(rank(A[:t]+B[:t])) for t in range(1,13)])
print("one ranks",[len(rank(A[:t])) for t in range(1,13)])
def collision(P):
    f=defaultdict(list)
    for i,z in enumerate(P):f[z].append(i)
    return [(a,b) for S in f.values() for a,b in combinations(S,2)]
Z=[evolve(30,s) for s in range(4096)]
pairs=collision([(trace(z,0),trace(z,3)) for z in Z])
print("pairs",len(pairs),len(set(sum(pairs,()))))
cover={(p,t):sum((((Z[i][t]^Z[j][t])>>p)&1)<<k for k,(i,j) in enumerate(pairs)) for p in (1,2,4,5) for t in range(24)}
print(Counter(x.bit_count() for x in cover.values()))
from functools import reduce
from operator import or_
for k in range(1,5):
    sol=[J for J in combinations(cover,k) if reduce(or_,map(cover.get,J)).bit_count()==len(pairs)]
    print(k,len(sol),sol[:2])
    if sol:break
lp=[trace(z,0) for z in Z]
rp=[trace(z,1) for z in Z]
diff=sorted(set(rp[i]^rp[j] for i,j in collision(lp)))
print("conflicting diffs",len(diff),diff[:4])
for k in range(4,8):
    opts=[]
    for T in combinations(range(24),k):
        b=sum(1<<t for t in T)
        if all(x&b for x in diff):
            opts.append(T)
    print(k,len(opts),min(opts,key=lambda t:t[-1]) if opts else None)
    if opts:break
def sample(x,T):return sum(((x>>t)&1)<<i for i,t in enumerate(T))
ans=[]
for T in opts:
    ds={sample(x,T) for x in diff}
    for d in set(range(1,32))-ds:
        ans.append((T[-1],d.bit_count(),T,d))
print('linear',len(ans),min(ans))
T=(0,3,5,11,14)
def msg(v):
    a,b,c,d,e=[v>>t&1 for t in T]
    return (a^e)+2*(b^e)+4*c+8*d
M=[msg(x) for x in rp]
assert len(set(zip(lp,M)))==4096
def rate(L,R,m):
    # ML success for all binary reports, p=.1
    best={}
    for l,r in zip(L,R):
        for y in range(1<<m):
            best[l,y]=max(best.get((l,y),0),9**(m-(y^r).bit_count()))
    print('MAP',m,sum(best.values()),4096*10**m,sum(best.values())/(4096*10**m))
rate(lp,[0]*4096,0)
rate(lp,M,4)
rate(lp,[sample(x,T) for x in rp],5)
print("fixed",[(n,len(set(zip([v%(1<<n) for v in lp],M)))) for n in range(10,25)])
def sizes(keys):return sorted(Counter(Counter(keys).values()).items())
assert kept==[0,1,2,3,4,5,24,25,26,27,28,29]
Y=[evolve(90,s) for s in range(4096)]
assert sizes([trace(z,0) for z in Y])==[(64,64)]
assert len(set((trace(z[:6],0),trace(z[:6],1)) for z in Y))==4096
print("single",sizes(lp))
opp=[(trace(z,0),trace(z,3)) for z in Z]
print("opposite",sizes(opp))
assert sizes(lp)==[(1,3947),(2,64),(4,2),(13,1)]
assert sizes(opp)==[(1,4063),(2,14),(5,1)]
assert len(set((a,b,trace(z[:3],1)) for (a,b),z in zip(opp,Z)))==4096
assert len(opts)==486 and k==5 and min(ans)==(14,3,T,19)
lookup={(a,b):s for s,(a,b) in enumerate(zip(lp,M))}
assert all(lookup[lp[s],M[s]]==s for s in range(4096))
# Independently check every local update, including backward recovery
for num,matrix in ((30,Z),(90,Y)):
    for s,row in enumerate(matrix):
        y=s>>6
        for x,z in zip(row,row[1:]):
            f=sum(((num>>sum(((x>>((i+j-1)%6))&1)<<(2-j)
                      for j in range(3)))&1)<<i for i in range(6))
            assert y==z^f
            y=x
print("updates",2*4096*23)
def unknown(full_history):
    W=[evolve(r,s,T=48) for r in (90,30) for s in range(4096)]
    obs=[(trace(z[:24],0),trace(z[:24],1)) for z in W]
    pairs=collision(obs)
    P=[(i,j) for i,j in pairs if (full_history and W[i]!=W[j]) or i%4096!=j%4096]
    print("uncertain law",len(pairs),len(P),sum(W[i]!=W[j] for i,j in pairs))
    C={(p,t):sum((((W[i][t]^W[j][t])>>p)&1)<<k for k,(i,j) in enumerate(P)) for t in range(30,48) for p in (2,3,4,5)}
    print("unique masks",len(set(C.values())),reduce(or_,C.values()).bit_count())
    uniq={v:key for key,v in reversed(list(C.items())) if v}
    full=reduce(or_,uniq)
    from functools import lru_cache
    @lru_cache(None)
    def sol(U):
        if not U:return ()
        bit=U&-U
        return min(((uniq[x],)+sol(U&~x) for x in uniq if bit&x),key=len)
    print("cover",sol(full),sol.cache_info())
    T=(32,33,34,35) if full_history else (30,35)
    test=list(product(range(2,6),T))
    assert len(pairs)==52 and len(P)==(48 if full_history else 40)
    assert full.bit_count()==len(P) and len(sol(full))==len(test)
    assert reduce(or_,map(C.get,test))==full
    print("remaining pairs",len(pairs)-len(P))
unknown(False)
unknown(True)
# After collection, select a single future raw reading for the particular ambiguity
def adaptive():
    W=[evolve(r,s,T=48) for r in (90,30) for s in range(4096)]
    records=[(trace(z[:24],0),trace(z[:24],1)) for z in W]
    f=defaultdict(list)
    for i,r in enumerate(records):f[r].append(i)
    assert max(map(len,f.values()))==2
    plan={}
    for r,g in f.items():
        if len(g)==1:continue
        i,j=g
        tests=[(t,p) for t in range(30,48) for p in range(2,6)
               if (W[i][t]^W[j][t])>>p&1]
        if tests:plan[r]=min(tests)
        else:assert i==j-4096 and i in [0,63,4032,4095]
    print('adaptive',len(plan),sorted(Counter(t for t,p in plan.values()).items()),len(set(plan.values())))
    assert len(plan)==48 and max(t for t,p in plan.values())==33
    D={}
    for i,r in enumerate(records):
        t,p=plan.get(r,(24,2))
        key=r,((W[i][t]>>p)&1 if r in plan else None)
        D.setdefault(key,set()).add((i%4096,tuple(W[i])))
    assert len(D)==8188 and all(len(s)==1 for s in D.values())
    assert len(D)==8188
    print("history classes",len(D))
adaptive()

# Target and comparison laws are pairs of velocity signs (magnitudes 1,2).
# E = known first sign of target; J = set of signs required to agree
# O = observed sign of comparison at 1. All target factual orbits at rest.
laws=list(product((0,1),repeat=2))
for E,J,O in product((0,1),('none','one','all'),(0,1)):
    W=[(u,v) for u,v in product(laws,repeat=2) if
        J=='none' or (J=='one' and u[0]==v[0]) or u==v]
    def rec(w):return (E*w[0][0],O*w[1][0])
    def bad(q):return sum(rec(u)==rec(v) and q(u)!=q(v) for u,v in combinations(W,2))
    b1,b2=bad(lambda w:2*w[0][0]),bad(lambda w:w[0])
    assert (b1==0)==bool(E or (O and J!='none')) and b2>0
    print("read",E,J,O,len(W),b1,b2)
for n in (1,2,3):
    groups=defaultdict(set)
    for target in (0,1):
        for obs in product((0,1),repeat=n):
            if sum(x!=target for x in obs)<=1:groups[obs].add(target)
    print("one exception",n,sum(len(g)>1 for g in groups.values()))
# Prior 1/2 common, else iid; exact MAP risk over all records using counts
from fractions import Fraction as F
for k in (1,2,5,10,20):
    # Each of two concordant records, each remaining mixed record
    a,b=F(1,4)+F(1,2**(k+2)),F(1,2**(k+2))
    risk=2*min(a,b)+(2**k-2)*b
    assert risk==F(1,4)
    print("mixture",k,"given all A",b/(a+b),"overall",risk)
# Goal proxy: follow marker or fixed side, each with lapse .1.
for n in (0,1,3,5):
    err=F()
    for choices in product((0,1),repeat=n):
        k=sum(choices)
        err+=F(min(9**k,9**(n-k)),2*10**n)
    print("disagreement probes",n,"risk",err)

# NumPy for all sender group splits and receiver histograms
from itertools import product
import numpy as np
def lower(m):
    n=8//m
    H=[x for x in product(range(9),repeat=n) if sum(x)==8]
    hist=[(x,y) for x in H for y in H if x<=y and list(zip(x,y))==sorted(zip(x,y))]
    # Verify canonicalization covers every ordered pair, including unused labels.
    def canon(x,y):return tuple(zip(*sorted(zip(x,y))))
    setH=set(hist)
    assert all(canon(x,y) in setH or canon(y,x) in setH for x in H for y in H)
    idx=np.arange(256); size=np.array([i.bit_count() for i in idx])
    split=[(i,j) for i in idx for j in idx if not i&j]
    a,b=np.array(split).T
    w=np.array([[size[i&mask] for i in idx] for mask in (170,204,240)])
    e=np.array([0,0,1,2,3,5,7,9,12])
    assert all(e[k]==min(sum((x^c).bit_count() for x in range(8) if i>>x&1)
                           for i in idx if size[i]==k for c in range(8)) for k in range(9))
    # minimum over splits per fixed subset
    best=10**6
    for x,y in hist:
        cost=np.zeros(len(a),dtype=int)
        for u,v in zip(x,y):
            U,V=9*u+v,u+9*v
            total=U*size[a]+V*size[b]
            ones=U*w[:,a]+V*w[:,b]
            cost+=np.minimum(ones,total-ones).sum(0)
            cost+=(9*e[u]+e[v])*size[a]+(e[u]+9*e[v])*size[b]
        group=np.full(256,10**6)
        np.minimum.at(group,a|b,cost)
        dp=group.copy()
        for i in range(1,m):
            prev=dp[a]+group[b]
            np.minimum.at(dp,a|b,prev)
        best=min(best,dp[255])
    print("sender labels, receiver histograms, lower/640",m,len(hist),best)
    assert best==800
for m in (2,4):lower(m)
