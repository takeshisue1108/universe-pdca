"""Independent finite LP: 3-cell, 4-time ring, fixed listed archive entry at cell1,t0.
The receiver and forger both know listed entry's value. A hidden additional read
exists with probability q, chosen uniformly from other sites; forger alone knows
which and its value. Honest hypothesis has the same public side information.
One further query, private mixture over location and binary verdict.
"""
from itertools import product
import numpy as np
from scipy.optimize import linprog
from scipy.sparse import coo_matrix
n,T=3,4
e,eta=.2,.01
def step(x,g):
    return sum(((g>>(4*((x>>((i-1)%n))&1)+2*((x>>i)&1)+((x>>((i+1)%n))&1)))&1)<<i for i in range(n))
weights={}
for g,a,b,u,v in product((90,30),range(8),range(8),range(8),range(8)):
    c=step(b,g)^a^u;d=step(c,g)^b^v
    w=eta**(u.bit_count()+v.bit_count())*(1-eta)**(2*n-u.bit_count()-v.bit_count())/128
    key=(a,b,c,d);weights[key]=weights.get(key,0)+w
X=np.array(list(weights));P=np.array(list(weights.values()))
assert abs(P.sum()-1)<1e-12
W=((X[:,:,None]>>np.arange(n))&1).reshape(len(X),n*T).T
R=np.array(list(product((0,1),repeat=T)))
L=np.prod(np.where(R[:,:,None]==W[1::n][None,:,:],1-e,e),axis=1)
obs=(1-e)*W+e*(1-W)
V=np.array(list(product((0,1),repeat=2)))
K=n*T
def prob_to_verdict(p): # acceptance for each site / verdict pair
    return ((1-p[...,None])*V[:,0]+p[...,None]*V[:,1]).reshape(p.shape[:-1]+(-1,))
def solve(pf, known, q):
    h=L@pf;ph=L*pf/h[:,None]
    h1=ph@obs.T;f1=obs@pf
    for i,v in known.items():h1[:,i]=v;f1[i]=v
    a=1-prob_to_verdict(h1)
    B=[prob_to_verdict(f1)];pt=[1-q]
    rem=[i for i in range(K) if i not in known]
    for k in rem:
        for v in (0,1):
            w=pf*(obs[k] if v else 1-obs[k]);mass=w.sum()
            pp=obs@w/mass
            for i,z in known.items():pp[i]=z
            pp[k]=v
            B.append(prob_to_verdict(pp));pt.append(q*mass/len(rem))
    pt=np.array(pt);B=np.array(B)
    keep=pt>1e-14;pt=pt[keep];B=B[keep]
    assert abs(pt.sum()-1)<1e-12
    N,J=a.shape;Y=len(pt)
    c=np.r_[(h[:,None]*a).ravel(),pt]
    # each private type may select any reported string.
    ys,ss,js=np.meshgrid(np.arange(Y),np.arange(N),np.arange(J),indexing='ij')
    vals=np.broadcast_to(B[:,None,:],(Y,N,J)).ravel()
    A=coo_matrix((np.r_[vals,-np.ones(Y*N)],(np.r_[(ys*N+ss).ravel(),np.arange(Y*N)],np.r_[(ss*J+js).ravel(),N*J+np.repeat(np.arange(Y),N)])),shape=(Y*N,N*J+Y)).tocsr()
    E=coo_matrix((np.ones(N*J),(np.repeat(np.arange(N),J),np.arange(N*J))),shape=(N,N*J+Y)).tocsr()
    s=linprog(c,A_ub=A,b_ub=np.zeros(Y*N),A_eq=E,b_eq=np.ones(N),bounds=(0,None),method='highs',options={'primal_feasibility_tolerance':1e-9,'dual_feasibility_tolerance':1e-9,'ipm_optimality_tolerance':1e-10})
    assert s.success,s.message
    pi=-s.ineqlin.marginals.reshape(Y,N)
    assert np.allclose(pi.sum(1),pt,atol=1e-8) and (pi>=-1e-9).all()
    lower=np.min(h[:,None]*a+pi.T@B,axis=1).sum()/2
    mix=s.x[:N*J].reshape(N,J)
    upper=(np.sum(h*np.sum(a*mix,axis=1))+np.sum(pt*np.max(B@mix.T,axis=1)))/2
    assert abs(upper-lower)<1e-7,(upper,lower)
    return upper,abs(upper-lower)
for k in (1,0):
    for q in (0,.25,.5,.75,1):
        val=gap=0.
        for ri in range(len(R)):
            for v in (0,1):
                p=P*L[ri]*(obs[k] if v else 1-obs[k])
                u,g=solve(p/p.sum(),{k:v},q); val+=p.sum()*u;gap=max(gap,g)
        print('listed index',k,'hidden probability',q,'risk percent',round(100*val,6),'gap',gap,flush=True)
