"""An independent bit-level check and eight readings of a response model."""
from itertools import product
from collections import defaultdict
import dispatch as d
assert __debug__
for i,w in enumerate(d.W):
    s=i%4096
    x,y=[[(s>>(6*k+p))&1 for p in range(6)] for k in range(2)]
    for layer in w:
        assert sum(v<<p for p,v in enumerate(x))==layer
        n=90 if i<4096 else 30
        x,y=[y[p]^((n>>(4*x[p-1]+2*x[p]+x[(p+1)%6]))&1) for p in range(6)],x
for r in [1,3]:
    freq=defaultdict(int)
    for a,w in zip(d.A[:4096],d.W[:4096]):
        freq[a,d.trace(w,r)]+=1
    assert set(freq.values())==({1} if r==1 else {16})
for p in [0.10,0.028]:
    print("address flip",p,"wrong address",1-(1-p)**4)
# Each table gives action at (cue,hidden) = 00,01,10,11 for fixed context.
# R is cue-specific uniformity, I ignores the cue. E observes zero only or both.
# Conditional question asks for the whole table. Public requires a shared true point.
for coarse,both,public in product(range(2),repeat=3):
    worlds=[w for w in product(range(2),repeat=4) if w[0]==w[1] and w[2]==w[3] and (not coarse or w[0]==w[2])]
    records=defaultdict(list)
    for w in worlds:records[w[::2] if both else w[:1]].append(w)
    ok=all(any(all(w[2*p]==p for w in ws) for p in (0,1)) if public else len(ws)==1 for ws in records.values())
    assert ok==bool(coarse or (both and not public))
    print('I,both,public',coarse,both,public,len(worlds),ok)
print("step checks",len(d.W)*48)
