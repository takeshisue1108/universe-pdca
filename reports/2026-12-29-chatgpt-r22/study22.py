"""Frozen simulations for capture intervals and randomized assignment."""
import json
import hashlib
import sys
from pathlib import Path
import numpy as np
from scipy.stats import beta
from datetime import date

PLAN = dict(seed=2212290410, reps=4000, q=[.001,.01,.03,.01],
            f_actual=[.002,.002,.002,.01], s=.85, f=.002,
            known_matches=30, pilot=600, positive_labels=800, negative_labels=6000,
            looks=[800,1600,2400], pilot_alpha=.01, sf_alpha=.01,
            gold_look_alpha=.04/3, cheap_look_alpha=.03/3,
            min_ratio=.25, direct_n=200, encourage_n=600,
            first_stage_min=.07, first_stage_tail=.025,
            historical_candidates=["1752-09-14","1752-09-25"],
            metrics=["all-look coverage", "stopped coverage", "terminal finite upper",
                     "median finite upper / true N", "mean resource cost",
                     "prediction sign and declaration", "Brier by policy"])
def cp(k,n,a):
    return (np.where(k==0,0,beta.ppf(a/2,k,n-k+1)),
            np.where(k==n,1,beta.ppf(1-a/2,k+1,n-k)))

def limits(a,b,c,d):
    lo=np.maximum(a,c)
    hi=np.minimum(b,d)
    return np.where(lo>hi,0,lo),np.where(lo>hi,1,hi)

def capture(p,rng):
    R=p['reps']
    for q,f_actual in zip(p['q'],p['f_actual']):
        k=rng.binomial(p['pilot'],q,R)
        pl,pu=cp(k,p['pilot'],p['pilot_alpha'])
        sl,su=cp(rng.binomial(p['positive_labels'],p['s'],R),p['positive_labels'],p['sf_alpha']/2)
        fl,fu=cp(rng.binomial(p['negative_labels'],p['f'],R),p['negative_labels'],p['sf_alpha']/2)
        f=p['f'];s=p['s']
        print('capture q, label f, deployment f, N',q,f,f_actual,int(p['known_matches']/q))
        print('label and pilot mean estimates q,s,f', *(round(x,7) for x in
              (np.mean(k)/p['pilot'],np.mean((sl+su)/2),np.mean((fl+fu)/2))))
        for method in ['gold','cheap','fixed-calibration']:
            gold=method=='gold'
            draws=0;prev=0;inside=np.ones(R,dtype=bool);idx=np.zeros(R,dtype=int)-1
            slo=np.zeros(R);shi=np.ones(R)
            for i,cost in enumerate(p['looks']):
                n=cost//4 if gold else cost
                r=q if gold else f_actual+(s-f_actual)*q
                draws=draws+rng.binomial(n-prev,r,R)
                prev=n
                lo,hi=cp(draws,n,p['gold_look_alpha' if gold else 'cheap_look_alpha'])
                if method=='cheap':
                    ordered=(su>fu)&(sl>fl)
                    lo=np.where(ordered,np.maximum(0,(lo-fu)/np.where(ordered,su-fu,1)),0)
                    hi=np.where(ordered,np.minimum(1,(hi-fl)/np.where(ordered,sl-fl,1)),1)
                if method=='fixed-calibration':
                    lo=np.maximum(0,(lo-f)/(s-f))
                    hi=np.minimum(1,(hi-f)/(s-f))
                lo,hi=limits(lo,hi,pl,pu)
                inside&=(lo<=q)&(q<=hi)
                stop=(idx<0)&(((lo>0)&(lo>=p['min_ratio']*hi))|(i==len(p['looks'])-1))
                idx[stop]=i;slo[stop]=lo[stop];shi[stop]=hi[stop]
            finite=slo>0
            assert np.all(shi>0) and np.all(idx>=0)
            print(method,'simultaneous coverage, stopped coverage, finite upper, median U/N when finite, cost',
                  round(inside.mean(),5),round(np.mean((slo<=q)&(q<=shi)),5),
                  round(finite.mean(),5),round(np.median(q/slo[finite]),3) if finite.any() else None,
                  round(np.mean(np.array(p['looks'])[idx]),2))
    print('frame-free evidence: no probability interval')

def forecast(p,rng):
    R=p['reps']; types=[(.75,.375,.8),(.2,.425,.1)]; C=.125
    for method,n in [('direct',p['direct_n']),('encourage',p['encourage_n'])]:
        effects=[]; gates=[]
        for a,b,u in types:
            taken=np.full(R,n) if method=='direct' else rng.binomial(n,u,R)
            control=rng.binomial(n,a,R)
            # Conditional simulation of event counts in treatment and nontreatment.
            events=rng.binomial(taken,b)+rng.binomial(n-taken,a)
            low=np.where(taken==0,0,beta.ppf(p['first_stage_tail'],taken,n-taken+1))
            gates.append(low>p['first_stage_min'])
            effects.append(np.divide(control-events-C*taken,taken,
                                     out=np.full(R,np.nan),where=taken>0))
        gate=gates[0]&gates[1]
        av=(effects[0]+effects[1])/2
        print(method,'cost',2400,'eligible',round(gate.mean(),5),
              'negative and eligible',round(np.mean((av<0)&gate),5),
              'negative given eligible',round(np.mean(av[gate]<0),5), 'MAE given eligible',
              round(np.mean(np.abs(av[gate]+.05)),5))
    risks=[a*(1-u)+b*u for a,b,u in types]
    print('encouraged policy, untreated score on encouraged outcomes',
          np.mean([q*(1-q) for q in risks]),
          np.mean([q*(1-2*a)+a*a for (a,b,u),q in zip(types,risks)]))

def chronology(p):
    # Fixtures compare strings denoting the claimed date on an absolute Gregorian axis.
    # Sep 14 was Thursday; Sep 25 was Monday. The statutory skip is not elapsed time.
    dates=[date.fromisoformat(d) for d in p['historical_candidates']]
    assert [d.weekday() for d in dates]==[3,0]
    for enabled in [False,True]:
        kept=[d.isoformat() for d in dates if not enabled or d.weekday()==3]
        print('independent weekday anchor retained',enabled,'candidates',kept)
    print('incorrect Old Style default would choose Sep 25 in the masked fixture')

if __name__=='__main__':
    hash_code=hashlib.sha256(Path(__file__).read_bytes()).hexdigest()
    if sys.argv[1]=='freeze':
        with Path('commitment.json').open('x') as f:
            json.dump(dict(PLAN,sha256=hash_code),f,indent=2,sort_keys=True)
    else:
        p=json.loads(Path('commitment.json').read_text())
        assert p['sha256']==hash_code
        rng=np.random.default_rng(p['seed'])
        capture(p,rng)
        forecast(p,rng)
        chronology(p)
