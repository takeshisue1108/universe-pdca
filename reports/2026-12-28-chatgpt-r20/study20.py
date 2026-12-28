from functools import lru_cache
from random import Random
from secrets import randbits
from math import log, ceil, sqrt, isfinite, inf
from fractions import Fraction as F
from pathlib import Path
import json, sys, hashlib
from prior import kl_interval, mu_interval, allocate

PLAN={'reps':1200,'batch':200,'batches':15,'alpha':.05,'N':[900,600,500],'s':[.62,.22,0],
 'q_hidden':[.08,.025,.001], 'cap_batches':9,
 'audit_reps':2000,'high_cases':600,'withheld':[30,100,300],
 'criteria':['Compare uniform, greedy, hit-then-balance and capped-hit at equal cost and identical grid bounds.',
 'Check observational equivalence and compare randomized audit sign certification, interval coverage, and cost by world.']}

def hit_policy(prefix,limit,M):
    use=[1,1,1]
    while prefix[2][use[2]]==0 and sum(use)<M and use[2]<limit:
        use[2]+=1
    while sum(use)<M:
        use[min(range(3),key=use.__getitem__)]+=1
    return use

def allocation(p,rng):
    M=p['batches'];B=p['batch']; N=p['N'];s=p['s'];R=p['reps'];A=p['alpha']
    h=log(14/A);g=log(14*(M-2)/A)
    draw=lambda n,q:sum(rng.random()<q for _ in range(n))
    target=1-sum(n*x for n,x in zip(N,s))/sum(N)
    print('zero hit .001 at n=1000,2000,3000',*[.999**n for n in [1000,2000,3000]],'minimum at 5%',ceil(log(.05)/log(.999)))
    for qhidden in p['q_hidden']:
        q=[.65,.35,qhidden]
        methods=['uniform','greedy','hit','capped']
        rows={name:[0.]*6 for name in methods}
        delta={name:[] for name in methods[1:]}
        for _ in range(R):
            K=[draw(n,x) for n,x in zip(N,q)]
            V=sum(draw(n,x) for n,x in zip(N,s))
            pref=[]
            for rate in q:
                seq=[0]
                for j in range(M-2):seq.append(seq[-1]+draw(B,rate))
                pref.append(seq)
            S=mu_interval(V,h)
            limits=[mu_interval(k,h) for k in K]
            uses=[[5]*3,allocate('adaptive',pref,K,M,B)[0],hit_policy(pref,M,M),hit_policy(pref,p['cap_batches'],M)]
            widths=[]
            for key,use in zip(methods,uses):
                assert sum(use)==M
                counts=[seq[u] for u,seq in zip(use,pref)]
                Q=[kl_interval(k,B*u,g) for k,u in zip(counts,use)]
                lo=[l/b for (l,_),(_,b) in zip(limits,Q)]
                hi=[u/a if a>0 else inf for (_,u),(a,_) in zip(limits,Q)]
                low=max(0,1-S[1]/max(1,sum(lo)))
                high=min(1,1-S[0]/sum(hi))
                point=1-V/sum((k+.5)*(B*n+1)/(c+.5) for k,n,c in zip(K,use,counts))
                width=high-low
                widths.append(width)
                for i,z in enumerate([width,isfinite(hi[2]),low<=target<=high and all(a<=x<=b for a,x,b in zip(lo,N,hi)),abs(point-target),B*use[2],sum(hi)-sum(lo) if isfinite(sum(hi)) else 0]):
                    rows[key][i]+=z/R
            for key,w in zip(methods[1:],widths[1:]):delta[key].append(w-widths[0])
        print('panel',qhidden,'width, finite, joint coverage, point MAE, rare attempts')
        for name,z in rows.items():print(name,*[round(x,7) for x in z[:5]])
        for name,d in delta.items():
            m=sum(d)/R
            print(name,'paired width diff +/-',m,1.96*sqrt(sum((x-m)**2 for x in d)/(R*(R-1))))

def randomized(p,rng):
    P0=[F(3,4),F(3,8)]
    P1=F(3,8);C=F(1,8)
    low=F(1,4)
    score=lambda p,q:q*(1-2*p)+p*p
    print('observational Brier and loss', (score(low,low)+score(F(3,4),P1))/2,(low+P1+C)/2)
    for name,control in zip('AB',P0):
        target=(control-P1-C)/2
        print('world',name,'baseline loss',(low+control)/2,'net benefit',target)
        N=p['high_cases'];R=p['audit_reps'];h=log(4/p['alpha'])
        for n in p['withheld']:
            m=N-n
            out=[0.]*6
            for _ in range(R):
                # Fixed arm counts are equivalent to randomized assignment in this iid model.
                # No-action is sampled only in the synthetic high group.
                v=sum(rng.random()<control for _ in range(n))
                w=sum(rng.random()<P1 for _ in range(m))
                est=(v/n-w/m-float(C))/2
                L,U=kl_interval(v,n,h)
                A,B=kl_interval(w,m,h)
                l=(L-B-float(C))/2;u=(U-A-float(C))/2
                z=[abs(est-float(target)),(est>0)==(target>0),l>0 if target>0 else u<0,
                   l<=target<=u,u-l, (u<0 if target>0 else l>0)]
                for j,k in enumerate(z):out[j]+=k/R
            print('withheld',n,'audit incremental loss',float(target*n/N),
                  'MAE/sign/certified/cover/width/wrong-cert',*[round(x,6) for x in out])

if __name__=='__main__':
    if sys.argv[1]=='freeze':
        rec=dict(PLAN,code_sha256=hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
                 prior_sha256=hashlib.sha256(Path('prior.py').read_bytes()).hexdigest())
        with Path('commitment.json').open('x') as f:json.dump(rec,f,sort_keys=True,indent=2)
    else:
        p=json.loads(Path('commitment.json').read_text())
        assert p['code_sha256']==hashlib.sha256(Path(__file__).read_bytes()).hexdigest()
        assert p['prior_sha256']==hashlib.sha256(Path('prior.py').read_bytes()).hexdigest()
        seed=int(sys.argv[2]) if len(sys.argv)>2 else randbits(64)
        print('seed',seed)
        rng=Random(seed)
        allocation(p,rng);randomized(p,rng)
