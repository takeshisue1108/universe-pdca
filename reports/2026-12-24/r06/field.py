"""Exact observation-outcome sums on a finite, synthetic density ensemble."""
import numpy as np
from itertools import product
from math import comb
assert __debug__
X,Y=np.indices((8,8))
K=np.array([(1,0),(0,1),(1,1),(1,-1),(2,0),(0,2),(2,1),(1,-2)])
angle=2*np.pi*(K[:,0,None]*X.ravel()+K[:,1,None]*Y.ravel())/8
basis=np.vstack([np.cos(angle),np.sin(angle)])/np.tile(np.linalg.norm(K,axis=1),2)[:,None]
def fields(seed,g):
    z=np.random.default_rng(seed).standard_normal((128,16))@basis
    z=z/np.std(z,axis=1)[:,None]
    def contrast(t):
        r=np.exp(t*z)
        return r/r.mean(axis=1)[:,None]-1
    return contrast(.22),contrast(.5),contrast(g)
target=[8*x+y for x,y in product(range(2,6),repeat=2)]
base=[10,49,54]
sites=[8*x+y for x,y in product(range(1,7),repeat=2) if 8*x+y not in target+base]
assert len(sites)==17 and not set(sites+base)&set(target)
# Four independent binary detection trials per observed pixel.
def lik(d):
    p=1-np.exp(-.8*(1+d))
    return np.stack([comb(4,k)*p**k*(1-p)**(4-k) for k in range(5)],axis=1)
def evidence(d):
    p=lik(d)
    L=np.array([p[:,i,base[0]]*p[:,j,base[1]]*p[:,k,base[2]] for i,j,k in product(range(5),repeat=3)])
    return L,p[:,:,sites]
def targets(F):
    return np.hstack([F[0][:,target],F[2][:,target]])
# The reference library gives equal weight to each seed-6 template and each growth option.
ref=tuple(np.vstack(x) for x in zip(fields(6,.65),fields(6,.85)))
T=targets(ref)
L,p=evidence(ref[1])
def weights(L,p):
    return L[:,None,None,:]*p.T[None,:,:,:]
w=weights(L,p)
mass=w.sum(3)
post=w/mass[...,None]
mu=post@T
# Choose using expected mean squared loss for the early field only.
risk=(mass*np.mean((post@(T[:,:16]**2))-mu[...,:16]**2,axis=-1)).sum(2)
fixed=risk.sum(0).argmin()
adapt=risk.argmin(1)
print("sites",sites,"fixed",sites[fixed],"adaptive choices",sorted(set(np.array(sites)[adapt].tolist())))
def intervals(post,T):
    low,high=[],[]
    for j in range(T.shape[1]):
        o=T[:,j].argsort()
        v=T[o,j]
        c=post[...,o].cumsum(-1)
        low.append(v[(c>=.05).argmax(-1)])
        high.append(v[(c>=.95).argmax(-1)])
    return np.stack(low,-1),np.stack(high,-1)
low,high=intervals(post,T)
M0=(L/L.sum(1)[:,None])@T
l0,h0=intervals(L/L.sum(1)[:,None],T)
def evaluate(name,F):
    truth=targets(F)
    a,b=evidence(F[1])
    wt=weights(a,b)/len(truth)
    assert np.allclose(wt.sum(axis=(0,2,3)),1)
    def calc(w,m,l,h):
        mse=(w@(truth**2)-2*(w@truth)*m+w.sum(-1)[...,None]*m**2)
        cov=np.stack([(w*((truth[:,j]>=l[...,j,None])&(truth[:,j]<=h[...,j,None]))).sum(-1)
                      for j in range(32)],-1)
        return np.stack([u.reshape(u.shape[:-1]+(2,16)).mean(-1) for u in (mse,cov)],-1)
    start=calc(a/len(truth),M0,l0,h0).sum(0)
    cells=calc(wt,mu,low,high).sum(2)
    results=[start,cells.sum(0).mean(0),cells[:,fixed].sum(0),cells[np.arange(125),adapt].sum(0)]
    for policy,arr in zip(['base','random','fixed','adaptive'],results):
        assert np.all(arr[:,0]>=0) and np.all(arr[:,1]<=1+1e-10)
        print(name,policy,*['%.7f %.7f'%(np.sqrt(x),c) for x,c in arr])
    if name=='matched':
        assert np.allclose(cells[:,:,0,0],risk/len(T))
        assert results[-1][0,0]<=results[-2][0,0]<=results[1][0,0]
    return results
evaluate('matched',ref)
new=tuple(np.vstack(x) for x in zip(fields(7,.65),fields(7,.85)))
r=evaluate('new',new)
bad=evaluate('shift',fields(7,1.10))
assert np.allclose(np.array(r)[:,0],np.array(bad)[:,0])
# Negative control: fixed Gaussian observation noise and known covariance.
G=basis.T@basis
def cov(S):
    return G-G[:,S]@np.linalg.solve(G[np.ix_(S,S)]+np.eye(len(S)),G[S])
scores=np.array([np.diag(cov(base+[s]))[target].mean() for s in sites])
print("Gaussian optimum",sites[scores.argmin()],scores.min())
# Separate the response to future growth from uncertainty in the current spatial field.
# Envelope of 90% intervals, conditional on each of three prespecified scenarios.
ix=np.arange(125)
P=post[ix,adapt,:,:128]*2
assert np.allclose(P.sum(-1),1)
scenarios=[.65,.85,1.10]
intervals_g=[intervals(P,fields(6,g)[2][:,target]) for g in scenarios]
lo=np.min([u for u,v in intervals_g],0)
hi=np.max([v for u,v in intervals_g],0)
for g in scenarios+[1.35]:
    F=fields(7,g)
    y=F[2][:,target]
    a,b=evidence(F[1])
    wt=weights(a,b)[ix,adapt]/128
    def coverage(l,h):
        return sum((wt*((y[:,j]>=l[...,j,None])&(y[:,j]<=h[...,j,None]))).sum()
                   for j in range(16))/16,(wt.sum(-1)*(h-l).mean(-1)).sum()
    print("growth",g,"ordinary vs envelope",coverage(low[ix,adapt,:,16:],high[ix,adapt,:,16:]),coverage(lo,hi))
# Distinguish two responses to a cue. Both return 0 on cue 0.
# One follows the cue and the other always returns 0. Independent action flips.
for n in (0,1,3):
    risk=0
    for ys in product(range(2),repeat=n):
        k=sum(ys)
        risk+=min(9**k,9**(n-k))/(2*10**n)
    print("policy",n,risk,"next action error",.1+.8*risk)
    assert abs(risk-{0:.5,1:.1,3:.028}[n])<1e-10
