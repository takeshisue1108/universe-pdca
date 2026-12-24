"""Two-site, fixed-length one-way compression followed by one optional query."""
from collections import defaultdict, Counter
from itertools import combinations, product
from fractions import Fraction as Q
assert __debug__

def trajectory(r,s):
    x,y=s%64,s//64
    row=[]
    for t in range(48):
        row.append(x)
        l=(2*x+x//32)%64
        b=x//2+32*(x%2)
        x,y=y^l^(b if r==90 else b|x),x
    return tuple(row)
def trace(w,p):
    return sum((x>>p&1)<<t for t,x in enumerate(w[:24]))
W=[trajectory(r,s) for r in (90,30) for s in range(4096)]
A,B=([trace(w,p) for w in W] for p in (0,1))
for p in (1,3):
    print('rule90',p,len(set((a,trace(w,p)) for a,w in zip(A[:4096],W[:4096]))))
D=defaultdict(set)
G=defaultdict(list)
for i,(a,b) in enumerate(zip(A,B)):
    D[a].add(b)
    G[a,b].append(i)
adj=defaultdict(set)
for S in D.values():
    for b in S:adj[b].update(S-{b})
order=sorted(adj,key=lambda b:(-len(adj[b]),b))
def firstfree(F):
    return next(i for i in range(len(F)+1) if i not in F)
color={}
for b in order:color[b]=firstfree({color[v] for v in adj[b] if v in color})
print("side",len(D),len(adj),max(map(len,D.values())),len(set(color.values())),sum(map(len,adj.values()))//2)
print("degrees",Counter(map(len,D.values())).most_common(10))
lookup={(a,color[b]):b for a,b in G}
assert len(lookup)==len(G)
P={}
for key,g in G.items():
    if len(g)<2:continue
    i,j=g
    tests=[(t,p) for t in range(30,48) for p in range(2,6) if (W[i][t]^W[j][t])>>p&1]
    if tests:P[key]=min(tests)
    else:assert i==j-4096 and i in (0,63,4032,4095)
L=sorted(set(P.values()))
print("queries",len(P),L)
print("by a",len(set(a for a,b in P)),max(len({P[a,b] for b in D[a] if (a,b) in P}) for a in D))
print("by b",len(set(b for a,b in P)))
print("B collisions",Counter(sum((a,b) in P for b in D[a]) for a in D))
# Exact dispatch including the null request.
def paint(F):
    edges=defaultdict(set)
    for a,S in D.items():
        for b,c in combinations(S,2):
            if F(a,b)!=F(a,c):
                edges[b].add(c)
                edges[c].add(b)
    C={}
    for b in sorted(adj,key=lambda b:(-len(edges[b]),b)):
        C[b]=firstfree({C[v] for v in edges[b] if v in C})
    lower=max(len({F(a,b) for b in S}) for a,S in D.items())
    print('lower, colors',lower,len(set(C.values())))
    assert len({(a,C[b],F(a,b)) for a,b in G})==len({(a,C[b]) for a,b in G})
    return C
flag=paint(lambda a,b:(a,b) in P)
where=paint(lambda a,b:P.get((a,b)))
print("lookup entries",len(G))
def bit(i,d):
    t,p=d
    return (W[i][t]>>p)&1
def errors(L):
    h=[0]*5
    for key,d in P.items():
        i,j=G[key]
        for mask in range(16):
            e=L[L.index(d)^mask]
            for u in (i,j):
                h[mask.bit_count()]+=bit(u,e)!=bit(u,d)
    return h
def prob(h):
    return sum(Q(e*9**(4-k),10000*96) for k,e in enumerate(h))
print(errors(L),float(prob(errors(L))))
V={b for a,b in P}
for F,C in ((lambda a,b:(a,b) in P,flag),(lambda a,b:P.get((a,b)),where)):
    clique=[]
    for b in sorted(V):
        if all(any(b in S and c in S and F(a,b)!=F(a,c) for a,S in D.items()) for c in clique):
            clique.append(b)
    print("clique",len(clique))
    assert 16<len(clique)<=len(set(C.values()))<=32
assert max(map(len,D.values()))==len(set(color.values()))==73
assert [len(G),len(P),len(L)]==[8140,48,16]
answers=defaultdict(set)
for i,(a,b) in enumerate(zip(A,B)):
    key=a,lookup[a,color[b]]
    d=P.get(key)
    answers[a,color[b],bit(i,d) if d else None].add((i%4096,W[i]))
assert len(answers)==8188 and all(len(h)==1 for h in answers.values())
# Optimize destination numbering for expected errors under silent address corruption.
loss={(d,e):sum(bit(u,d)!=bit(u,e) for k in P if P[k]==d for u in G[k]) for d,e in product(L,repeat=2)}
def objective(x):
    return sum(loss[d,e]*9**(4-(u^v).bit_count()) for u,d in enumerate(x) for v,e in enumerate(x))
plan=L.copy()
while True:
    best=objective(plan)
    new=plan
    for i,j in combinations(range(16),2):
        trial=plan.copy()
        trial[i],trial[j]=trial[j],trial[i]
        value=objective(trial)
        if value<best:best,new=value,trial
    if new==plan:break
    plan=new
assert prob(errors(plan))==Q(objective(plan),960000)
print("relabel",plan,errors(plan),prob(errors(plan)),float(prob(errors(plan))))
print("triple-majority",float(sum(Q(e,96)*Q(28,1000)**k*Q(972,1000)**(4-k) for k,e in enumerate(errors(plan)))))
