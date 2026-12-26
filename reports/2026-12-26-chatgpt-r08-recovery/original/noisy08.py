"""Link experiment imports the exact label construction and runs its checks."""
from channel08 import short, W
import numpy as np
rng=np.random.default_rng(810)
N=8000
weights=np.array(list(W.values()))/8192
w=np.array(list(W),dtype=int)
lab=np.array([short[sum(int(x>>1&1)<<i for i,x in enumerate(row[:24]))] for row in w])
# Recreate 96 states from the initial conditions, ensuring a unique extension.
from channel08 import path
long={}
for rule in [90,30]:
    for j in range(4096):
        u=path(rule,j,96)
        assert long.setdefault(u[:48],u)==u
X=np.array([long[k] for k in W])
truth=rng.choice(len(w),N,p=weights)
err=rng.random((2,N,96))<.1
link=rng.random((N,30))<.1
messages=np.arange(64)
def book(masks):
    return np.array([[(m&i).bit_count()%2 for i in masks] for m in range(64)],np.float32)
pool=np.random.default_rng(31)
cand=max((pool.choice(np.arange(1,64),30,replace=False).tolist() for i in range(256)),key=lambda a:book(a)[1:].sum(1).min())
books=[book([1,2,4,8,16,32]*5),book(cand)]
print('masks',cand,'min distances',[int(x[1:].sum(1).min()) for x in books])
def dist(o,x):return o@(1-2*x.T)+x.sum(1)
def like(o,x):
    z=dist(o,x)
    return np.exp(-np.log(9.)*(z-z.min(1,keepdims=True)))
obs=[((X>>p)&1).astype(np.float32) for p in [0,1]]
results=[]
for i in range(0,N,200):
    sl=slice(i,i+200)
    t=truth[sl]
    a,b=[like(np.abs(x[t]-err[p,sl]),x)*weights for p,x in enumerate(obs)]
    # Sender chooses the most probable label. Assume 0.1% symmetric label contamination at the receiver.
    post=np.stack([np.bincount(lab,r,minlength=64) for r in b])
    m=post.argmax(1)
    out=[m!=lab[t],a.argmax(1)!=t]
    for code in books:
        lk=like(np.abs(code[m]-link[sl]),code)
        mix=.999*lk+.001/63*(lk.sum(1,keepdims=True)-lk)
        out.extend([lk.argmax(1)!=m,(a*mix[:,lab]).argmax(1)!=t])
    results.append(np.stack(out,axis=1))
z=np.vstack(results).astype(int)
d=z[:,5]-z[:,3]
print('N, sender/own/repeat link/repeat history/new link/new history errors',N,z.sum(0),z.mean(0))
print('new minus repeated history, paired 1.96SE',d.mean(),1.96*d.std(ddof=1)/N**.5)
assert d.mean()<0
