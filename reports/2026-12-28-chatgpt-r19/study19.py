"""Fixed-total audit allocation with finite-look coverage, plus a disclosure example."""
from functools import lru_cache
from random import Random
from secrets import randbits
from math import log,sqrt,inf,isfinite
from fractions import Fraction as F
from pathlib import Path
import json,sys

PLAN={'N':[900,600,500],'s':[.62,.22,0.],
 'panels':[[.65,.35,.08,0],[.65,.35,.025,0],[.65,.35,.001,0],[.65,.35,.025,.12]],
 'batch':200,'batches':15,'reps':1000,'alpha':.05,
 'criteria':['At equal 3000 attempts compare interval width, finite count, coverage and point error in every panel.',
             'Use alpha spending for reused calibration and independent confirmation for split allocation.',
             'Keep nontransportable calibration as a stress test. Do not extrapolate to a missing frame.'],
 'disclosure':{'risks':['1/4','3/4'],'effect':'2/3','action_cost':'1/4'}}

@lru_cache(maxsize=20000)
def kl_interval(k,n,h):
    if n==0:return 0.,1.
    p=k/n
    def d(q):
        return (k*log(p/q) if k else 0)+((n-k)*log((1-p)/(1-q)) if k<n else 0)
    l,u=0.,p
    for _ in range(36):
        m=(l+u)/2
        if m<=0 or d(m)>h:l=m
        else:u=m
    lo=l
    l,u=p,1.
    for _ in range(36):
        m=(l+u)/2
        if m>=1 or d(m)>h:u=m
        else:l=m
    return lo,u

@lru_cache(maxsize=20000)
def mu_interval(k,h):
    def d(m):return m if not k else m-k+k*log(k/m)
    l,u=0.,float(k)
    for _ in range(36) if k else ():
        m=(l+u)/2
        if d(m)>h:l=m
        else:u=m
    low=l
    l,u=float(k),max(1.,2*(k+h))
    while d(u)<h:u*=2
    for _ in range(36):
        m=(l+u)/2
        if d(m)>h:u=m
        else:l=m
    return low,u

def allocate(kind,prefix,registered,M,B):
    pilot=[1]*3
    use=[2]*3 if kind=="split" else pilot.copy()
    if kind=='uniform':return [M//3]*3,[0]*3
    for step in range(M-sum(use)):
        z=pilot if kind=='split' else use
        def value(j):
            q=(prefix[j][z[j]]+.5)/(B*z[j]+1.)
            weight=(registered[j]+.5)*sqrt((1-q)/q**3)
            n=use[j] if kind!='split' else use[j]-.5
            return weight*(1/sqrt(n)-1/sqrt(n+1))
        use[max(range(3),key=value)]+=1
    return use,pilot if kind=='split' else [0]*3

def evaluate(p,seed):
    rng=Random(seed)
    N=p['N'];s=p['s'];B=p['batch'];M=p['batches'];R=p['reps']
    A=p['alpha'];h=log(14/A);hseq=log(14*(M-2)/A)
    target=1-sum(n*x for n,x in zip(N,s))/sum(N)
    print('seed, budget, reps, true loss',seed,B*M,R,target)
    draw=lambda n,q:sum(rng.random()<q for _ in range(n))
    for q1,q2,q3,shift in p['panels']:
        q=[q1,q2,q3]
        print('panel q, enrichment',q,shift)
        methods=['uniform','adaptive','split']
        totals={m:[0.]*9 for m in methods}
        deltas={m:[] for m in methods[1:]}
        for _ in range(R):
            K=[draw(n,x) for n,x in zip(N,q)]
            V=sum(draw(n,x) for n,x in zip(N,s))
            pref=[]
            for rate in q:
                seq=[0]
                for i in range(M-2):seq.append(seq[-1]+draw(B,min(1,rate+shift)))
                pref.append(seq)
            limits=[mu_interval(k,h) for k in K]
            Sv=mu_interval(V,h)
            widths={}
            for m in methods:
                use,skip=allocate(m,pref,K,M,B)
                assert sum(use)==M
                audit=[(seq[u]-seq[v],B*(u-v)) for seq,u,v in zip(pref,use,skip)]
                Q=[kl_interval(k,n,hseq if m=='adaptive' else h) for k,n in audit]
                lo=[l/b if b>0 else 0 for (l,_),(_,b) in zip(limits,Q)]
                hi=[u/a if a>0 else inf for (_,u),(a,_) in zip(limits,Q)]
                lo_loss=max(0,1-Sv[1]/max(1,sum(lo)))
                hi_loss=min(1,1-Sv[0]/sum(hi))
                point=1-V/sum((k+.5)*(n+1)/(a+.5) for k,(a,n) in zip(K,audit))
                widths[m]=hi_loss-lo_loss
                row=[widths[m],not isfinite(hi[2]),
                     lo_loss<=target<=hi_loss and all(a<=x<=b for a,x,b in zip(lo,N,hi)),
                     abs(point-target),*use,lo[2]<=N[2]<=hi[2],lo_loss<=target<=hi_loss]
                for i,x in enumerate(row):totals[m][i]+=x/R
            for m in deltas:deltas[m].append(widths[m]-widths['uniform'])
        for m,row in totals.items():
            print(m,'width/unbounded/jointcov/MAE/batches by type/hidden cov/loss cov',*[round(x,7) for x in row])
        for m,z in deltas.items():
            avg=sum(z)/R
            se=sqrt(sum((x-avg)**2 for x in z)/(R*(R-1)))
            print(m,'paired width difference and 1.96 SE',avg,1.96*se)

def feedback(p):
    P=[F(x) for x in p['disclosure']['risks']]
    e=F(p['disclosure']['effect'])
    c=F(p['disclosure']['action_cost'])
    # Equal-probability signal strata. Only the informed arm can use the signal.
    action=[x*e>c for x in P]
    Q=[x*(1-e*a) for x,a in zip(P,action)]
    score=lambda f,y:sum(q*(1-2*x)+x*x for x,q in zip(f,y))/2
    for name,v in [
        ('Brier, withheld',score(P,P)),('Brier, disclosed but not updated',score(P,Q)),
        ('Brier, disclosed policy-aware',score(Q,Q)),('loss withheld no action',sum(P)/2),
        ('loss policy-aware',sum(Q)/2+c*F(sum(action),2)),
        ('loss protect all without signal',sum(P)/2*(1-e)+c)]:
        print(name,v,float(v))

if __name__=='__main__':
    if sys.argv[1]=='freeze':
        with Path('frozen.json').open('x') as f:json.dump(PLAN,f,sort_keys=True,indent=2)
    else:
        plan=json.loads(Path('frozen.json').read_text())
        evaluate(plan,int(sys.argv[2]) if len(sys.argv)>2 else randbits(64))
        feedback(plan)
