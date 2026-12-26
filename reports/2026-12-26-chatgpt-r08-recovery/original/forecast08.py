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


# Matched training/test generators. Two possible onset times crossed with two end states.
def generator(seed,mode):
    if mode=='log':return lambda g:fields(seed,g)[2]
    # 1024 particles, periodic, amplitudes normalized on original 8x8 lattice.
    z=np.random.default_rng(seed).standard_normal((128,16))
    z/=np.std(z@basis,axis=1)[:,None]
    q=(np.indices((32,32)).reshape(2,-1)+.5)/4
    k=2*np.pi*K/8
    a=k@q
    s=np.vstack([-np.sin(a),np.cos(a)])/np.tile(np.linalg.norm(K,axis=1),2)[:,None]
    shift=np.array([z@(s*np.tile(ki/(k*k).sum(1),2)[:,None]) for ki in k.T])
    def deposit(g):
        x=q[:,None,:]+g*shift-.5
        i=np.floor(x).astype(int)
        f=x-i
        rho=np.zeros((128,64))
        for a,b in product(range(2),repeat=2):
            ix=((i[0]+a)%8)*8+(i[1]+b)%8
            mass=(f[0] if a else 1-f[0])*(f[1] if b else 1-f[1])
            np.add.at(rho,(np.arange(128)[:,None],ix),mass/16)
        assert np.allclose(rho.sum(1),64)
        return rho-1
    return deposit
def data(seed,mode):
    fn=generator(seed,mode)
    early,present=fn(.22),fn(.5)
    baseL=evidence(present)[0]
    T=[]; waves={0:[],.5:[],.75:[]}
    for onset,g in product([0,.5],[.65,.85]):
        T.append(targets((early,None,fn(g))))
        waves[0].append(baseL)
        for t in [.5,.75]:
            p=lik(fn(.5+(g-.5)*max(0,t-onset)/(1-onset)))[:,:,33]
            waves[t].append((baseL[:,None,:]*p.T[None,:,:]).reshape(-1,128))
    L={t:np.hstack(v) for t,v in waves.items()}
    assert all(np.allclose(x.sum(0),1) for x in L.values())
    return L,np.vstack(T)
def event(T):return (T[:,16:].mean(1)>.25).astype(float)
cost=np.arange(1,100)/100
def fit(L,T):
    P=L/L.sum(1,keepdims=True)
    return P@T,P@event(T),*intervals(P,T)
def score(w,T,model):
    m,p,l,h=model
    w=w/len(T)
    a=w.sum(1)
    z=w@event(T)
    mse=(w@(T*T)-2*(w@T)*m+a[:,None]*m**2).sum(0)
    cover=[(w*((T[:,i]>=l[:,i,None])&(T[:,i]<=h[:,i,None]))).sum() for i in range(32)]
    avg=lambda x:np.array(x).reshape(2,16).mean(1)
    stats=np.column_stack([np.sqrt(avg(mse)),avg(a@(h-l)),avg(cover)]).ravel()
    brier=(z*(1-2*p)+a*p**2).sum()
    risk=np.where(p[:,None]>cost,a[:,None]*cost,z[:,None]).sum(0)
    return np.r_[stats,brier,risk]
def spans(x):
    labels=np.sign(np.round(x,10))
    cut=np.r_[0,np.where(np.diff(labels)!=0)[0]+1,99]
    return [(int(i+1),int(j),int(labels[i])) for i,j in zip(cut,cut[1:])]
for mode in ['log','ZA']:
    L,T=data(6,mode)
    model={t:fit(x,T) for t,x in L.items()}
    banks=[]
    for s in range(24,32):
        D,Y=data(s,mode)
        banks.append([score(D[t],Y,model[t]) for t in L])
    banks=np.array(banks)
    print(mode,'base (late blocked), early, late relaxed')
    print('past/future RMSE width coverage, Brier, losses .1 .2 .3 .4 .5 .6')
    avg=banks.mean(0)
    print(avg[:,list(range(7))+[7+i-1 for i in range(10,61,10)]])
    for i,j in [(1,0),(2,1)]:
        delta=banks[:,i]-banks[:,j]
        print('rows',i,'minus',j,'loss sign in cents',spans(delta.mean(0)[7:]))
        print('per bank paired loss differences c=.4',delta[:,46])
        print('wins past/future/Brier/loss', (delta[:,[0,3,6,46]]<0).sum(0))
    print('losses by cost percent, columns base/early/late')
    for j,row in enumerate(avg[:,7:].T):print(j+1,*np.round(row,9))
