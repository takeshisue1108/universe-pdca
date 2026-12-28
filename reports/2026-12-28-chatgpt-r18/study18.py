"""Calibrate the reach of an independent registry, then estimate historical loss."""
from random import Random
from secrets import randbits
from pathlib import Path
from math import log, sqrt, inf, isfinite
import json,sys

PLAN={
    'original':[900,600,500], 'survival':[.62,.22,0.],
    'registry':[[.65,.35,.08],[.65,.35,.025]],
    'misdate':[.15,.25], 'q_trials':[1000,4000], 'date_trials':200,
    'alpha':.05, 'worlds':1400, 'enrichment':.12,
    'criteria':[
        'Representative calibration has lower loss MAE than accessible calibration in both panels at 1000 trials per type.',
        'Report simultaneous loss and hidden count interval coverage and unbounded frequency; compare 1000 and 4000 calibration trials.',
        'Report date-adjusted per-type survival error separately; no finite upper count if a coverage lower bound is zero.'
    ]
}
def nbin(rng,n,p):
    return sum(rng.random()<p for _ in range(n))

def mean_interval(k,h):
    # Invert both Chernoff tails for sums of independent indicators.
    def dev(mu):return mu if not k else mu-k+k*log(k/mu)
    if k:
        lo,hi=0.,float(k)
        for _ in range(42):
            mid=(lo+hi)/2
            if dev(mid)>h:lo=mid
            else:hi=mid
        lower=lo
    else:lower=0.
    lo,hi=float(k),2*(k+h+1)
    while dev(hi)<h:hi*=2
    for _ in range(42):
        mid=(lo+hi)/2
        if dev(mid)>h:hi=mid
        else:lo=mid
    return lower,hi

def evaluate(p,seed):
    rng=Random(seed)
    h=log(14/p['alpha']) # 7 two-sided events: 3 calibration, 3 registry counts, survivor total
    N=p['original']; s=p['survival']; a,b=p['misdate']; target=1-sum(n*v for n,v in zip(N,s))/sum(N)
    print('seed',seed,'loss truth',target,'worlds per panel',p['worlds'])
    for q in p['registry']:
        totals={}; surv={}
        for _ in range(p['worlds']):
            copies=[nbin(rng,n,x) for n,x in zip(N,s)]
            listed=[nbin(rng,n,x) for n,x in zip(N,q)]
            observed0=copies[0]-nbin(rng,copies[0],a)+nbin(rng,copies[1],b)
            V=sum(copies)
            ma=nbin(rng,p['date_trials'],a)/p['date_trials']
            mb=nbin(rng,p['date_trials'],b)/p['date_trials']
            date0=min(V,max(0,(observed0-mb*V)/max(.03,1-ma-mb)))
            means=[mean_interval(k,h) for k in listed]
            lowS,highS=mean_interval(V,h)
            for m in p['q_trials']:
                # Independent labelled calibration cohorts. Accessible cohort is enriched by design.
                for name,rate in [('representative',q),('accessible',[min(.99,x+p['enrichment']) for x in q])]:
                    qh=[nbin(rng,m,x)/m for x in rate]
                    qlo=[max(0,x-sqrt(h/(2*m))) for x in qh]
                    qhi=[min(1,x+sqrt(h/(2*m))) for x in qh]
                    nl=[v/b for (v,_),b in zip(means,qhi)]
                    nu=[w/a if a else inf for (_,w),a in zip(means,qlo)]
                    est=[(k+.5)/(x+.5/m) for k,x in zip(listed,qh)]
                    lv=1-V/sum(est)
                    lower=max(0,1-highS/max(1,sum(nl)))
                    upper=min(1,1-lowS/sum(nu))
                    k=(m,name)
                    row=totals.setdefault(k,[0.]*7)
                    for j,x in enumerate([abs(lv-target), lv-target, lower<=target<=upper,
                        nl[2]<=N[2]<=nu[2],not isfinite(nu[2]),upper-lower,abs(est[2]-N[2])]):
                        row[j]+=x/p['worlds']
                    row=surv.setdefault(k,[0.]*3)
                    for j,(v,t,n) in enumerate(zip([date0,V-date0,0],s,est)):
                        row[j]+=abs(min(1,v/n)-t)/p['worlds']
        print('registry coverage',q)
        for k,z in totals.items():
            print(k,'loss MAE/bias/coverage, hidden coverage/unbounded, loss width, hidden MAE',*[round(x,6) for x in z])
            print('  date adjusted survival MAE',*[round(x,6) for x in surv[k]])

if __name__=='__main__':
    if sys.argv[1]=='freeze':
        with Path('frozen.json').open('x') as f:json.dump(PLAN,f,sort_keys=True,indent=2)
    else:
        seed=int(sys.argv[2]) if len(sys.argv)>2 else randbits(64)
        evaluate(json.loads(Path('frozen.json').read_text()),seed)
