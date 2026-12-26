"""Exact multinomial enumeration, floating-point arithmetic; no sampling."""
import numpy as np
from scipy.special import gammaln, xlogy
from scipy.stats import hypergeom
from itertools import product
N=100
C=np.array([(a,b,c,N-a-b-c) for a in range(N+1) for b in range(N-a+1) for c in range(N-a-b+1)])
# order (++,+-,-+,--), X=SA, Y=AB
coef=gammaln(N+1)-gammaln(C+1).sum(axis=1)
m=C[:,0]+C[:,1]; d=C[:,0]+C[:,2]; a=C[:,0]
lo=hypergeom.sf(a,N,m,d); mass=hypergeom.pmf(a,N,m,d)
def prob(p):
    p=np.maximum(np.array(p),0); p=p/p.sum()
    return np.exp(coef+xlogy(C,p).sum(axis=1))
def honest(rho):
    return [(1+x*.36+y*rho+x*y*.36)/4 for x,y in product([1,-1],repeat=2)]
def copier(rho,q):
    return [(q if x==1 else 1-q)*(1+y*rho)/2 for x,y in product([1,-1],repeat=2)]
alphas=np.linspace(0,1,201)
# randomized exact one-sided permutation test valid even for arbitrary joint report S(A)
# conditional on A,S and count d, Y positions uniformly sampled.
def perm_upper(H):
    vals=[]
    for alpha in alphas:
        fraction=np.divide(alpha-lo,mass,out=np.zeros_like(lo),where=mass>0)
        power=np.dot(H,np.clip(fraction,0,1))
        vals.append((alpha+1-power)/2)
    i=np.argmin(vals)
    return vals[i],alphas[i]
def bounds(k):
    rho=.36+.64*k
    H=prob(honest(rho))
    assert abs(H.sum()-1)<1e-9
    # a particular imitation strategy gives lower bound on minimax risk.
    low,q=max((np.minimum(H,prob(copier(rho,q))).sum()/2,q) for q in np.linspace(.60,.80,41))
    upper,alpha=perm_upper(H)
    return low,upper,q,alpha
print("N=100; iid fair facts, common-mode mixture fraction k, errors 20%; all A read; B unread.")
print("k lower_bound upper_bound copier_q test_alpha")
for k in [0,.25,.50,.55,.60,.615,.620,.625,.630,.635,.65,.70,.75,.80,.90,1.]:
    print(f"{k:.3f}",*(f"{v:.6f}" for v in bounds(k)),flush=True)
