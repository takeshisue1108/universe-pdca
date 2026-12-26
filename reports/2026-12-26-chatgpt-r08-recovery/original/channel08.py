"""Cycle 8. Exhaustive six-site histories and explicit timing."""
from collections import defaultdict, Counter
from itertools import combinations
import numpy as np
assert __debug__
def path(r,s,n=48):
    x,y=s%64,s//64
    w=[]
    for _ in range(n):
        w.append(x)
        left=(2*x+x//32)%64
        right=x//2+32*(x%2)
        x,y=y^left^(right if r==90 else (x|right)),x
    return tuple(w)
W=Counter(path(r,s) for r in [90,30] for s in range(4096))
assert len(W)==8188 and all(m==1 or (m==2 and set(w)<={0,63}) for w,m in W.items())
def trace(w,p,n=24):
    return sum(((x>>p)&1)<<t for t,x in enumerate(w[:n]))
for P in ((0,),(0,1)):
    count=[len({tuple(trace(w,p,t) for p in P) for w in W}) for t in range(1,31)]
    stop=next(i+1 for i in range(len(count)-1) if count[i+1]==count[i])
    print('refinement',P,stop,count[stop-1])
    assert stop==(28 if len(P)==1 else 12)
A=defaultdict(list)
B=defaultdict(set)
V={}
for w in W:
    a,b=trace(w,0),trace(w,1)
    A[a].append(w)
    B[b].add(a)
    V[w]=sum(((x>>2)&15)<<(4*t) for t,x in enumerate(w[30:48]))
assert max(map(len,A.values()))==76
# Decide whether to ask when both records are known. Verify a clique directly.
R={a:Counter(trace(w,1) for w in S) for a,S in A.items()}
assert sum(len(g) for g in R.values())==8140
block=sorted(b for b,As in B.items() if any(R[a][b]>1 for a in As))
best=[]
for b in block:
    c=[b]
    for j in block:
        if all(any(R[a][j]!=R[a][i] for a in B[j]&B[i]) for i in c):
            c.append(j)
    if len(c)>len(best):best=c
for j in B:
    if all(any(R[a][j]!=R[a][i] for a in B[j]&B[i]) for i in best):best.append(j)
assert len(best)==29
print('clique',len(best))
# Start by assigning distinct colors within every local row. Merge the overflow.
order=sorted(B,key=lambda b:(-sum(len(R[a])-1 for a in B[b]),b))
C={}
used=defaultdict(set)
for b in order:
    taken=set.union(*(used[a] for a in B[b]))
    C[b]=next(i for i in range(128) if i not in taken)
    for a in B[b]:used[a].add(C[b])
print("raw labels",max(C.values())+1)
assert max(C.values())==72
def group(enc):
    D=defaultdict(list)
    for a,S in A.items():
        for w in S:D[a,enc[trace(w,1)]].append(w)
    return D
def pairs(enc):
    d=group(enc)
    assert max(map(len,d.values()))==2
    return [(S[0],S[1]) for S in d.values() if len(S)==2]
short={b:i for b,i in C.items() if i<64}
for b in C:
    if C[b]<64:continue
    choices=[]
    for i in range(64):
        extra=0
        last=72
        for a in B[b]:
            S=[w for w in A[a] if trace(w,1)==b or short.get(trace(w,1))==i]
            if len(S)>2:break
            if len(S)==2:
                d=V[S[0]]^V[S[1]]
                if trace(S[0],1)!=trace(S[1],1) and not ((S[0][39]^S[1][39])&60):break
                last=min(last,d.bit_length())
                extra+=len({trace(w,1) for w in S})-1
        else:choices.append((extra,-last,i))
    short[b]=min(choices)[-1]
P=pairs(short)
Q=[(u,v) for u,v in P if not ((u[39]^v[39])&60)]
assert len(P)==57 and len(Q)==24 and all(trace(u,1)==trace(v,1) for u,v in Q)
assert sum(W[u]+W[v] for u,v in P)==114
sites=range(2,6)
def cell(w,p,t):return (w[t]>>p)&1
F=(1<<24)-1
def mask(f):return sum((f(u)!=f(v))<<i for i,(u,v) in enumerate(Q))
def raw(p,t):return mask(lambda w:cell(w,p,t))
def union(L):
    m=0
    for x in L:m|=x
    return m
allp={p:union(raw(p,t) for t in range(39)) for p in sites}
need={p:F^union(allp[j] for j in sites if p!=j) for p in sites}
assert [x.bit_count() for x in need.values()]==[4]*4
def machine(w,p,seq):
    s=0
    for t,g in seq:s=(g>>(2*s+cell(w,p,t)))&1
    return s
def check(plan):
    assert union(mask(lambda w:machine(w,p,plan[p])) for p in sites)==F
check({p:list(zip(range(34,39),[1,2,1,2,3] if p in [2,5] else [1,2,7,2,6])) for p in sites})
def table(w,p):
    k=sum(cell(w,p,t)<<i for i,t in enumerate([36,37,38]))
    return ([54,36,218,54][p-2]>>k)&1
assert union(mask(lambda w:table(w,p)) for p in sites)==F
for k in [54,36,218,54]:
    print('states by prefix length', [len({tuple((k>>(i+(j<<r)))&1 for j in range(1<<(3-r))) for i in range(1<<r)}) for r in range(4)])
# Search by exact number of scheduled reads. Complementary states have
# identical continuations after swapping the rows of the next gate.
def options(p,times):
    seen={0:()}
    for t in times:
        x=sum(cell(w,p,t)<<(2*i+j) for i,q in enumerate(Q) for j,w in enumerate(q))
        nxt={}
        for s,seq in seen.items():
            a=(~s&~x)&((1<<48)-1)
            b=~s&x
            c=s&~x
            for g,m in enumerate((0,a,b,a|b,c,c|a,c|b,a|b|c)):
                nxt[m]=seq+((t,g),)
        seen=nxt
    for m,seq in seen.items():
        d=sum((((m>>(2*i))^(m>>(2*i+1)))&1)<<i for i in range(24))
        if d&need[p]==need[p]:yield d,seq
dp={0:(0,[])}
for p in sites:
    plans={}
    for n in range(1,6):
        for times in combinations(range(30,39),n):
            if union(raw(p,t) for t in times)&need[p]!=need[p]:continue
            for d,seq in options(p,times):plans.setdefault(d,seq)
        if plans:break
    print('site,minimum,options',p,n,len(plans))
    new={}
    for d,seq in plans.items():
        for m,(cost,plan) in dp.items():
            new[d|m]=min(new.get(d|m,(999,[])),(cost+n,plan+[seq]))
    dp=new
print('joint',dp.get(F))
if F in dp:check(dict(zip(sites,dp[F][1])))
for L in range(5,10):
    t=max(30,23+2*L)
    good=[any((u[j]^v[j])&60 for j in range(t,48-L)) for u,v in P]
    print('delay, first, last, uncovered pairs, earliest second reply',L,t,47-L,good.count(False),t+3*L)
for lag in range(4):
    # Stored individual bits, one random-access read after the command.
    print('cache access lag, pairs separable by live or replay at L=8',lag,sum(bool(((u[39]^v[39])&60) or (not lag and any((u[t]^v[t])&60 for t in range(30,39)))) for u,v in P))

plan=dict(zip(sites,dp[F][1]))
assert len(set(plan.values()))==1 and dp[F][0]==12
assert all([not any(options(p,(36,37,38))) for p in sites])
# Explicit decoder routing. Work with one public clock and immediate local gates.
D=group(short)
asks=Counter()
for key,ws in D.items():
    if len(ws)==1:continue
    index=next(i for i in range(8) if len({cell(w,2+i,39) if i<4 else machine(w,i-2,plan[i-2]) for w in ws})==2)
    decoder={cell(w,2+index,39) if index<4 else machine(w,index-2,plan[index-2]):w for w in ws}
    for w in ws:
        reply=cell(w,2+index,39) if index<4 else machine(w,index-2,plan[index-2])
        assert decoder[reply]==w
        asks['live' if index<4 else 'summary']+=W[w]
print('queries by worlds',asks)
# Even if the address is known to the receiver at 31, it reaches the site only at 39.
# A scheduled transfer to a faster local register can start as soon as the summary is ready.
for delay in range(6):
    print('prefetch lag',delay,'late pairs',sum(35+delay>39 for _ in Q))
