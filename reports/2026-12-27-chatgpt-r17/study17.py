"""Recover original totals with two dated strata, plus exact forecast sensitivity."""
from pathlib import Path
from random import Random
from secrets import randbits
from math import sqrt
import json, argparse
import prior as r16

def frozen():
    p=dict(orig=[900,600],s=[.62,.22],old=[.15,.25],
           panels=[[.15,.25],[.32,.15]],old_cal=400,refresh_cal=100,
           trials=3500,invisible=500,leaks=[0,.25,.5,.75,1],
           target="Known survival rates. Compare pooling, raw date strata, old audit, refreshed audit, oracle. Old audit improves MAE over raw on stable data. Refreshed audit improves MAE over old under drift. Report same data with a zero-capture group. For forecasts report leakage, abstention, extra-read comparison, and cost thresholds.",
           costs=[.2,.3,.45],fifth=[.147863,.147712])
    with Path('frozen.json').open('x') as fo:json.dump(p,fo,indent=2,sort_keys=True)

def count(r,n,p):
    return sum(r.random()<p for i in range(n))

def correct(n,first,s,angles):
    a,b=angles
    d=1-a-b
    if d<=.05:return None
    n0=(first-b*n)/d
    n0=max(0,min(n,n0))
    return n/(n0/s[0]+(n-n0)/s[1])

def archives(p,r):
    s=p['s']; o=p['orig']; n=p['trials']
    truth=1-sum(k*v for k,v in zip(s,o))/sum(o)
    hidden_truth=1-sum(k*v for k,v in zip(s,o))/(sum(o)+p['invisible'])
    for angle in p['panels']:
        err=[[] for _ in range(5)]
        for i in range(n):
            v=[count(r,n0,s0) for n0,s0 in zip(o,s)]
            tot=sum(v)
            d1=v[0]-count(r,v[0],angle[0])+count(r,v[1],angle[1])
            fit=lambda probs,k:[count(r,k,x)/k for x in probs]
            old=fit(p['old'],p['old_cal'])
            new=fit(angle,p['refresh_cal'])
            est=[.5,1-correct(tot,d1,s,[0,0]),1-correct(tot,d1,s,old),
                 1-correct(tot,d1,s,new),1-correct(tot,d1,s,angle)]
            for row,y in zip(err,est):row.append(y-truth)
        print("date shifts",angle,"truth",truth,"invisible extension",hidden_truth)
        for name,x in zip(["pooled S=.5","raw","old","refresh","oracle dates"],err):
            print(name,"bias",round(sum(x)/n,6),"MAE",round(sum(map(abs,x))/n,6))
        a,b=(0,0) # Paired differences, left minus right.
        for i,j in [(2,1),(3,2)]:
            delta=[abs(x)-abs(y) for x,y in zip(err[i],err[j])]
            m=sum(delta)/n
            se=sqrt(sum((x-m)**2 for x in delta)/(n*(n-1)))
            print("paired",i,j,m,1.96*se)

def exact_forecast(p):
    # Keep r16 forecaster unaware of leakage and assume the correct mechanism.
    for i,mode in enumerate(r16.MODES):
        t=r16.table(mode,(1,1),True)
        def risk(slot):
            results=[[0.]*(1+len(p['costs'])) for _ in range(3)]
            # Absent attack is equivalent to attacking the protected slot.
            for h,tag,y,w in r16.deployment(mode,slot,True):
                if slot!=-1 and tag==slot:pass
                a=t[r16.reading(h,tag,(1,1))]
                results[tag][0]+=w*(y*(1-2*a)+a*a)
                for k,c in enumerate(p['costs'],1):results[tag][k]+=w*(c if a>c else y)
            return results
        extra=[risk(j) for j in range(3)]
        no=[extra[tag][tag] for tag in range(3)]
        matrix=extra+[no]
        # Max over Brier-oriented attacks. Action losses of those attacks are reported.
        hidden=max(range(4),key=lambda j:sum(x[0] for x in matrix[j]))
        known=[max(range(4),key=lambda j:matrix[j][tag][0]) for tag in range(3)]
        noiseless=[sum(x[k] for x in no) for k in range(4)]
        base=max(r16.choose(mode,False,'minimax')['exact'][i])
        print("forecast mode, no protection, abstain, hidden choice, leaked choices",i,base,noiseless,hidden,known)
        for q in p['leaks']:
            vals=[sum((1-q)*matrix[hidden][tag][k]+q*matrix[known[tag]][tag][k] for tag in range(3)) for k in range(4)]
            print("leak",q,"Brier/action",*[round(x,7) for x in vals],
                  "break-even protection price at .01 Brier/unit vs fifth",
                  round(1+(p['fifth'][i]-vals[0])/.01,5))

if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('mode',choices=['freeze','test'])
    p.add_argument('--seed',type=int)
    a=p.parse_args()
    if a.mode=='freeze':frozen()
    else:
        config=json.loads(Path('frozen.json').read_text())
        seed=randbits(64) if a.seed is None else a.seed
        print("seed",seed,"trials per panel",config['trials'])
        archives(config,Random(seed))
        exact_forecast(config)
