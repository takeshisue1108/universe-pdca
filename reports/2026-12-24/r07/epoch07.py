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
def intervals(post,T):
    low,high=[],[]
    for j in range(T.shape[1]):
        o=T[:,j].argsort()
        v=T[o,j]
        c=post[...,o].cumsum(-1)
        low.append(v[(c>=.05).argmax(-1)])
        high.append(v[(c>=.95).argmax(-1)])
    return np.stack(low,-1),np.stack(high,-1)

# Fixed experiment: same templates and base sites as cycle 6. No test fitting.
def make(seed,g,u):
    F=fields(seed,g)
    a=evidence(F[1])[0]
    t=fields(seed,.5+u*(g-.5))[2]
    b=lik(t)[:,:,sites]
    return a,b,targets(F)
def bank(seed,u):
    return tuple(np.concatenate(z,axis=i) for z,i in zip(zip(make(seed,.65,u),make(seed,.85,u)),[1,0,0]))
def joint(a,b,plan):
    w=(a[:,:,None]*b.transpose(2,0,1)[plan]).transpose(0,2,1).reshape(-1,a.shape[1])
    assert np.allclose(w.sum(0),1)
    return w
def design(u,mode):
    a,b,T=bank(6,u)
    if mode=='fixed':
        plan=np.full(125,sites.index(33))
    else:
        scores=[]
        for j in range(17):
            w=joint(a,b,np.full(125,j))
            # Expected probability of a correct growth classification.
            scores.append(np.maximum(w[:,:128].sum(1),w[:,128:].sum(1)).reshape(-1,5).sum(1))
        plan=np.array(scores).argmax(0)
    w=joint(a,b,plan)
    post=w/w.sum(1)[:,None]
    p=post[:,128:].sum(1)
    if u==0: assert np.allclose(p,.5)
    lo,hi=intervals(post,T)
    return plan,post@T,p,lo,hi
def score(model,data,growth=True):
    plan,mu,p,l,h=model
    a,b,T=data
    w=joint(a,b,plan)/len(T)
    mass=w.sum(1)
    mse=(w@(T*T)-2*(w@T)*mu+mass[:,None]*mu**2)
    # Sum exactly over counts, average only over the generated fields.
    coverage=np.array([np.sum(w*((T[:,j]>=l[:,j,None])&(T[:,j]<=h[:,j,None]))) for j in range(32)])
    width=mass@(h-l)
    mean=lambda z:z.reshape(2,16).mean(1)
    r=np.column_stack((np.sqrt(mean(mse.sum(0))),mean(width),mean(coverage))).ravel()
    if growth:
        z=w[:,128:].sum(1)
        gain=np.where(p>.5,z,mass-z).sum()
        return np.r_[r,gain]
    return np.r_[r,np.nan]
def report(k,rows):
    print(k, np.round(np.mean(rows,axis=0),7))
print('early RMSE width coverage, future RMSE width coverage, growth accuracy')
seeds=list(range(16,24))
allrows={}
for u,mode in [(0,'fixed'),(.5,'fixed'),(.5,'growth'),(.75,'fixed')]:
    model=design(u,mode)
    print("plan",u,mode,sorted(set(np.array(sites)[model[0]].tolist())))
    report('prior',[score(model,bank(6,u))])
    rows=np.array([score(model,bank(s,u)) for s in seeds])
    report('fresh',rows)
    allrows[u,mode]=rows
    print('bank details',np.round(rows,7))
    report('g=1.10',[score(model,make(s,1.10,u),False) for s in seeds])
    if u==.5:report('late growth',[score(model,bank(s,0)) for s in seeds])
for key,r in allrows.items():
    print('wins over present',key,(r[:,[0,3]]<allrows[0,'fixed'][:,[0,3]]).sum(0))
