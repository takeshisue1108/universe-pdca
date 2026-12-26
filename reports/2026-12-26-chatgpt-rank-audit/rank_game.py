"""Enumerate the 3-cell, 4-step ring and a one-look rank receiver.
All distributions are enumerated; LP uses floating point. No Monte Carlo."""
import numpy as np
from scipy.optimize import linprog
from scipy.special import betainc
from itertools import product
from fractions import Fraction
from math import comb
n,T=3,4
e,eta=.2,.01
def step(x,g):
    return sum(((g>> (4*((x>>((i-1)%n))&1)+2*((x>>i)&1)+((x>>((i+1)%n))&1)))&1)<<i for i in range(n))
weights={}
for g,a,b,u,v in product((90,30),range(8),range(8),range(8),range(8)):
    c=step(b,g)^a^u
    d=step(c,g)^b^v
    w=eta**(u.bit_count()+v.bit_count())*(1-eta)**(2*n-u.bit_count()-v.bit_count())/128
    key=(a,b,c,d); weights[key]=weights.get(key,0)+w
X=np.array(list(weights))
P=np.array(list(weights.values()))
assert abs(P.sum()-1)<1e-12
W=((X[:,:,None]>>np.arange(n))&1).reshape(len(X),n*T).T
R=np.array(list(product((0,1),repeat=T)))
L=np.prod(np.where(R[:,:,None]==W[1::n][None,:,:],1-e,e),axis=1)
PR=L@P
M=15
# Rank r=0 is least suspicious. Ties: independent continuous jitters within score block.
def rank_kernel(h,score):
    # Rounded only to group symmetric ties (not probability quantization).
    score=np.round(score,12); Q=np.zeros((len(h),M+1)); cuts=[]
    for j,s in enumerate(score):
        lo=h[score<s].sum();hi=lo+h[score==s].sum();lo=max(0.,lo);hi=min(1.,hi)
        cuts.append((lo,hi))
        Q[j]=[(betainc(k+1,M-k+1,hi)-betainc(k+1,M-k+1,lo))/(M+1)/(hi-lo) for k in range(M+1)]
    assert np.allclose(Q.sum(1),1) and np.allclose(h@Q,1/(M+1))
    def qK(K):
        return h*np.array([((1-lo)**K-(1-hi)**K)/(hi-lo) for lo,hi in cuts])
    return Q,qK
def ranklaw(K):
    # beta-binomial formula; evaluated exactly as rationals
    from math import factorial as f
    return np.array([float(Fraction(K*comb(M,k)*f(k)*f(M-k+K-1),f(M+K))) for k in range(M+1)])
weights_mix=.7*ranklaw(1)+.1*ranklaw(4)+.1*ranklaw(16)+.1*np.eye(M+1)[0]
assert abs(weights_mix.sum()-1)<1e-12
results=np.zeros((5,5)); worst_r=[]; rankdiff=np.zeros(3); actualrankrisk=0.; maxgap=0.
for r,pr in enumerate(PR):
    pf=P*L[r]/pr; h=L@pf; ph=L*pf/h[:,None]
    f1=e+(1-2*e)*(W@pf); h1=e+(1-2*e)*(ph@W.T)
    gap=np.abs(h1-f1)
    pick=np.argmax(gap,axis=1)
    # score depends solely on R/S, on the single largest predictive gap
    Q,qK=rank_kernel(h,gap.max(1))
    assert np.allclose(qK(1),h) and abs(qK(16).sum()-1)<1e-12
    actualrankrisk+=pr*.5*np.minimum(h@Q,qK(16)@Q).sum()
    for i,k in enumerate((1,4,16)):
        rankdiff[i]+=pr*.5*np.abs(qK(k)@Q-ranklaw(k)).sum()
    # 4 deterministic verdicts for each possible check, including no informative verdict
    pts=np.empty((len(h),n*T*4,2))
    for j in range(len(h)):
        for i in range(n*T):
            for a,(a0,a1) in enumerate(product((0,1),repeat=2)):
                pts[j,4*i+a]=[1-((1-h1[j,i])*a0+h1[j,i]*a1),(1-f1[i])*a0+f1[i]*a1]
    # Receiver chooses separate mixtures for each report, but controls max acceptance b.
    N,J=pts.shape[:2]
    c=np.r_[(h[:,None]*pts[:,:,0]).ravel(),1.]
    AE=np.zeros((N,N*J+1));AU=AE.copy()
    for j in range(N):
        AE[j,j*J:(j+1)*J]=1
        AU[j,j*J:(j+1)*J]=pts[j,:,1];AU[j,-1]=-1
    sol=linprog(c,A_ub=AU,b_ub=np.zeros(N),A_eq=AE,b_eq=np.ones(N),bounds=(0,None),method='highs')
    assert sol.success
    mix=sol.x[:-1].reshape(N,J);abc=np.einsum('ij,ijk->ik',mix,pts)
    assert abs(sol.fun-(h@abc[:,0]+max(abc[:,1])))<1e-9
    # Dual solution (most damaging law) verifies max-min, independent of choice of receiver mixtures.
    q=-sol.ineqlin.marginals
    assert np.all(q>=-1e-9) and abs(q.sum()-1)<1e-8
    lower=np.min(h[:,None]*pts[:,:,0]+q[:,None]*pts[:,:,1],axis=1).sum()/2
    assert abs(lower-sol.fun/2)<1e-8
    maxgap=max(maxgap,abs(lower-sol.fun/2))
    # frozen receiver: compare likelihood from one private check to rank-model likelihood factor.
    pH=h1[np.arange(N),pick];pF=f1[pick]
    fixed=[]
    for model in ('plain','rank-mix','rank-16','full-mixture'):
        if model=='plain': ratio=np.ones((N,M+1))
        elif model=='rank-mix': ratio=np.broadcast_to(weights_mix*(M+1),(N,M+1))
        elif model=='rank-16': ratio=np.broadcast_to(ranklaw(16)*(M+1),(N,M+1))
        else: ratio=np.broadcast_to((.7*h+.1*qK(4)+.2*qK(16))[:,None]/h[:,None],(N,M+1))
        # Accept honest iff conditional observation likelihood >= factor (ties reject).
        a0=(1-pH)[:,None]>ratio*(1-pF)[:,None]+1e-13
        a1=pH[:,None]>ratio*pF[:,None]+1e-13
        a=1-np.sum(Q*((1-pH)[:,None]*a0+pH[:,None]*a1),axis=1)
        b=np.sum(Q*((1-pF)[:,None]*a0+pF[:,None]*a1),axis=1)
        fixed.append(np.c_[a,b])
    for i,ab in enumerate(fixed+[abc]):
        # (copier, K4, K16, pure best response, rank-only adversary law)
        for j,law in enumerate((h,qK(4),qK(16),np.eye(N)[ab[:,1].argmax()],qK(2))):
            results[i,j]+=pr*(h@ab[:,0]+law@ab[:,1])/2
    worst_r.append((r,int(np.argmax(fixed[1][:,1])),float(max(fixed[1][:,1]))))
print('worlds',len(X),'reports',len(R),'one-look rank comparison, probability in percent')
print('columns copier K4 K16 unrestricted-best-response K2')
for name,row in zip(('plain','rank-mix','rank-16','full-mixture','minimax'),results):
    print(name,*[f'{100*x:.6f}' for x in row])
print('first 4 public records and best-response reports for rank mixture',worst_r[:4])
print('mean conditional rank law total variation for K1,K4,K16:',rankdiff)
print('finite rank-only K16 conditional Bayes risk',100*actualrankrisk)
print('max primal dual gap',maxgap)
print('continuous rank-only K16 Bayes risk',100*.5*np.minimum(ranklaw(1),ranklaw(16)).sum())
assert abs(results[-1,3]-.42498)<.0002
