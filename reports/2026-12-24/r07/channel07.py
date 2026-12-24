"""Cycle 7. Exhaustive six-site histories and explicit timing."""
from collections import defaultdict, Counter
from itertools import combinations
import numpy as np
assert __debug__
def path(r,s):
    x,y=s%64,s//64
    w=[]
    for _ in range(48):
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
                if not d:break
                last=min(last,d.bit_length())
                extra+=len({trace(w,1) for w in S})-1
        else:choices.append((extra,-last,i))
    short[b]=min(choices)[-1]
def timing(enc):
    S=pairs(enc)
    D=[V[u]^V[v] for u,v in S]
    assert all(D)
    assert all(d>>(4*(t-30)) & 65535 for t in range(30,45) for d in D)
    print('requests, worlds',len(S),sum(W[u]+W[v] for u,v in S))
    for t in range(30,49):
        old=[i for i,d in enumerate(D) if not d&((1<<(4*(t-30)))-1)]
        new=[i for i,d in enumerate(D) if d>>(4*(t-30))]
        def score(ok):
            return (len(S)-len(ok),sum(W[u]+W[v] for j,(u,v) in enumerate(S) if j not in ok),
                    sum(min(W[u],W[v]) for j,(u,v) in enumerate(S) if j not in ok))
        print("ready",t,*score(old),*score(new))
timing(short)
timing(C)

# For each local record m distinct remote records require at least m-64
# merges of singleton histories. Two-history records cannot be merged.
floor=2*sum(max(0,len(g)-64) for g in R.values())+2*len(pairs(C))
assert floor==114 and len(pairs(short))==57
print("minimum worlds needing a query",floor)
# Reliability of the first transmission only, not the address.
# Choose a query from the pre-agreed four time slots and four sites.
parity={b:2*i+i.bit_count()%2 for b,i in short.items()}
content={b:2*i+int(C[b]>=64) for b,i in short.items()}
hybrid={b:parity[b]^int(C[b]>=64) for b in short}
assert all(len(group(code))==8140 for code in (content,hybrid))
def noisy(code,k,ready):
    N=1<<k
    total=after=before=asks=0
    transition=np.array([[9**(k-(m^y).bit_count()) for y in range(N)] for m in range(N)],dtype=np.int64)
    for a,S in A.items():
        if len(S)==1:
            total+=W[S[0]]*10**k
            after+=W[S[0]]*10**k
            before+=W[S[0]]*10**k
            continue
        weight=transition[[code[trace(w,1)] for w in S]]*np.array([W[w] for w in S])[:,None]
        mass=weight.sum(0)
        total+=mass.sum()
        raw=weight.max(0)
        before+=raw.sum()
        best=raw.copy()
        for j in range(4*(ready-30),min(72,4*(ready-26))):
            mask=np.array([bool((V[w]>>j)&1) for w in S])
            if mask.all() or not mask.any():continue
            best=np.maximum(best,weight[mask].max(0)+weight[~mask].max(0))
        after+=best.sum()
        asks+=mass[best>raw].sum()
    assert total==8192*10**k
    return tuple(round(x/total,9) for x in (total-before,total-after,asks))
for name,code,k in [('six',short,6),('check',parity,7),('content',content,7),('hybrid',hybrid,7)]:
    for t in [34,44,47]:
        print(name,t,noisy(code,k,t))
# Every link takes L integer ticks for one complete packet. Result due by 47.
# Optional passive recorders can cache earlier bits, indexed by time and site.
from functools import lru_cache
def deadline(enc,d):
    S=pairs(enc)
    ready=23+2*d
    last=47-d
    cand=[(t,p) for t in range(30,48) for p in range(2,6)]
    m={(t,p):sum((((u[t]^v[t])>>p)&1)<<i for i,(u,v) in enumerate(S)) for t,p in cand}
    full=2**len(S)-1
    first=[next(c for c in cand if m[c]>>i&1) for i in range(len(S))]
    miss=sum(t<ready or t>last for t,p in first)
    live=full
    for c in cand:
        if ready<=c[0]<=last:live &= ~m[c]
    if ready>last:
        print("deadline",d,ready,last,miss,live.bit_count(),"no reply possible")
        return
    # Exact cover. Count cached binary readings, not memory hardware.
    cache={mask:c for c,mask in reversed(list(m.items())) if c[0]<ready and mask&live}
    @lru_cache(None)
    def cover(U):
        if U==0:return ()
        bit=U&-U
        return min(((cache[z],)+cover(U&~z) for z in cache if z&bit),key=len)
    schedule=cover(live)
    check=live
    for c in schedule:check&=~m[c]
    assert check==0
    print("deadline",d,ready,last,miss,live.bit_count(),len(schedule),schedule)
for d in (1,4,6,7,8,9):deadline(short,d)
deadline(C,8)
# Local streaming parity of selected past readings. The controller reads one bit.
S=pairs(short)
rem=[(u,v) for u,v in S if (u[39]^v[39])&60==0]
assert len(rem)==25
choices={}
for p in range(2,6):
    dif=[sum((((u[t]^v[t])>>p)&1)<<(t-30) for t in range(30,39)) for u,v in rem]
    for code in sorted(range(1,512),key=lambda z:(z.bit_count(),z)):
        mask=sum(((x&code).bit_count()%2)<<j for j,x in enumerate(dif))
        if mask:choices.setdefault(mask,(p,code))
@lru_cache(None)
def best(U):
    if not U:return ()
    return min(((choices[m],)+best(U&~m) for m in choices if m&U&-U),
               key=lambda z:(len(z),sum(m.bit_count() for _,m in z)))
plan=best((1<<len(rem))-1)
print("minimum local parity bits",len(plan),plan)
def parityBit(w,p,m):
    return sum((w[30+t]>>p)&1 for t in range(9) if (m>>t)&1)%2
assert all(any(parityBit(u,p,m)!=parityBit(v,p,m) for p,m in plan) for u,v in rem)
for p in range(2,6):
    only=[(u,v) for u,v in rem if all((u[t]^v[t])&(60^(1<<p))==0 for t in range(30,39))]
    print('site-exclusive pairs',p,len(only))
    assert only
# Seek one local summary per site, by bipartition of unequal trace pairs.
def word(w,p,T):
    return sum(((w[t]>>p)&1)<<j for j,t in enumerate(T))
def simple(T):
    full=(1<<len(rem))-1
    sets={}
    for p in range(2,6):
        masks={}
        for k in range(0,1<<(2**len(T)),2):
            mask=sum(((((k>>word(u,p,T))^(k>>word(v,p,T)))&1))<<i for i,(u,v) in enumerate(rem))
            masks.setdefault(mask,k)
        sets[p]=[(m,k) for m,k in masks.items() if not any(m|j==j and j!=m for j in masks)]
    from itertools import product
    for (a,A),(b,B),(c,C),(d,D) in product(*sets.values()):
        if a|b|c|d==full:return A,B,C,D
T=(36,37,38)
codes=simple(T)
assert codes==(54,36,218,54)
print("nonlinear",codes)
def features(w):
    return [(w[39]>>p)&1 for p in range(2,6)]+[(code>>word(w,p,T))&1 for p,code in enumerate(codes,2)]
def checkFull():
    record={}
    for w in W:
        k=trace(w,0),short[trace(w,1)]
        record.setdefault(k,[]).append(w)
    out={}
    for k,G in record.items():
        j=next((i for i in range(8) if len({features(w)[i] for w in G})==len(G)),None)
        assert j is not None
        for w in G:out[k,features(w)[j] if len(G)>1 else None]=w
    assert len(out)==8188
checkFull()
print('recovered',len(W))

# Confirm each of the 12 specified raw samples is essential within this schedule.
from operator import or_
from functools import reduce
rawMasks=[sum(((u[t]^v[t])>>p&1)<<i for i,(u,v) in enumerate(rem))
          for t in T for p in range(2,6)]
assert all(reduce(or_,rawMasks[:j]+rawMasks[j+1:],0)!=(1<<25)-1 for j in range(12))

