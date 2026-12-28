"""Matched audit cost, heterogeneous encouragement, and NASA local sensitivity."""
from math import log,ceil,sqrt,sin,cos,tan,atan,radians,hypot
from random import Random
from secrets import randbits
from fractions import Fraction as F
from pathlib import Path
import json, sys, hashlib

PLAN={'budget':2400,'target':.8,'floor':.001,'s_floor':.8,'false_ceiling':.02,
      'budget_failure':.01,'reps':1400,
      'scenarios':[[.001,.85,.006],[.003,.85,.006],[.001,.4,.006],[0,.85,.006]],
      'review_costs':[2,4],'gold_cost':2,
      'encouragement_n':[200,800],'encouragement_reps':1000,
      'nasa':{'dt':17893.1,'t0':11.,'latitude':35.6,'longitude':116.99,
              'elements':[[-.0327370,.4905153,-.0000088,-.0000056],
                          [-.0705200,-.1345313,-.0000628,.0000015],
                          [11.1672201,-.0144890,-.0000030],
                          [.5686090,-.0000512,-.0000099],
                          [344.986755,15.003160]],
              'tan_f1':.0046807,'offsets':[-1400,0,1400,2200,3000]},
      'criteria':['Compare probability of verified finite upper bound at equal hard cost cap. Contrast unverified hits in q=0.',
       'Quantify point sign error for pooled versus subgroup-adjusted encouragement. Compare induced-policy forecast scoring.',
       'Compute NASA penumbral margin over TDT t0 +/- 3h across fixed Delta T offsets.']}

def controls(p,rng):
    floor=p['floor']; slo=p['s_floor']; B=p['budget']
    N=ceil(log(1-p['target']-p['budget_failure'])/log(1-floor*slo))
    Fcap=ceil(N*p['false_ceiling']+sqrt(N*log(1/p['budget_failure'])/2))
    Ng=ceil(log(1-p['target'])/log(1-floor))
    R=p['reps']
    print('direct cap, triage cap, false-review reserve',Ng,N,Fcap)
    print('reserve for triage by confirm cost',[N+c*(Fcap+1) for c in p['review_costs']])
    print('guaranteed triage target at reserve',1-(1-floor*slo)**N-p['budget_failure'])
    for q,s,f in p['scenarios']:
        print('q/sensitivity/false match rate',q,s,f)
        for mode,c in [('direct',p['gold_cost']),*[('triage',x) for x in p['review_costs']],('unverified',0)]:
            wins=spent=0.
            for _ in range(R):
                cap=min(Ng,B//c) if mode=='direct' else N
                k=0;success=False
                for j in range(cap):
                    unit=c if mode=='direct' else 1
                    if k+unit>B:break
                    k+=unit
                    hit=rng.random()<q
                    if mode=='direct':
                        if hit:success=True;break
                        continue
                    flagged=rng.random()<(s if hit else f)
                    if not flagged:continue
                    if k+c>B:break
                    k+=c
                    if hit or mode=='unverified':success=True;break
                wins+=success/R;spent+=k/R
            print(mode,c, 'finite/claimed, mean spent',round(wins,6),round(spent,4))
    print('no frame: upper unavailable; this is a structural scenario, not a zero-hit sample')

def encouragement(p,rng):
    # Equal type weights. Only the encouraged arm can take treatment.
    types=[(.75,.375,.8),(.2,.425,.1)]
    C=.125
    net=[a-b-C for a,b,_ in types]
    effect=sum(net)/2
    comp=sum(u*v for (_,_,u),v in zip(types,net))/sum(u for _,_,u in types)
    print('population benefit and complier benefit',effect,comp)
    def score(r,q):return q*(1-2*r)+r*r
    base=sum(x[0] for x in types)/2
    y=[a*(1-u)+b*u for a,b,u in types]
    imm=sum(score(x[0],q) for x,q in zip(types,y))/2
    aware=sum(q*(1-q) for q in y)/2
    print('full encouragement outcome loss, baseline, treatment net',sum(q+C*x[2] for x,q in zip(types,y))/2,base,base-sum(q+C*x[2] for x,q in zip(types,y))/2)
    print('encouraged-outcome Brier untreated vs policy-aware',imm,aware)
    R=p['encouragement_reps']
    for n in p['encouragement_n']:
        naive=[];adj=[];small=0;means=[0.,0.]
        for _ in range(R):
            L=[];U=[]
            for a,b,u in types:
                obs=sum(rng.random()<a for _ in range(n))/n
                mix=tak=0
                for j in range(n):
                    got=rng.random()<u
                    tak+=got
                    mix+=(rng.random()<(b if got else a))+C*got
                L.append(obs-mix/n);U.append(tak/n)
            if all(v>0 for v in U):
                naive.append(sum(L)/sum(U))
                adj.append(sum(d/q for d,q in zip(L,U))/2)
            else:small+=1
        for label,z in [('pooled',naive),('stratified',adj)]:
            neg=sum(x<0 for x in z); rate=neg/len(z)
            print('n per type-arm',n,label,'usable',len(z),'negative sign',round(rate,5),
                  '1.96 Monte Carlo SE',round(1.96*sqrt(rate*(1-rate)/len(z)),5),
                  'MAE to population',round(sum(abs(x-effect) for x in z)/len(z),5))

def nasa(p):
    # Oblate Earth factors at zero observer height; correction at sea level using reduced geodetic latitude.
    z=p['nasa'];x,y,d,l,mu=z['elements']
    phi=radians(z['latitude']);red=atan(.99664719*tan(phi))
    rs=.99664719*sin(red);rc=cos(red)
    ev=lambda v,t:sum(co*t**i for i,co in enumerate(v))
    def margin(t,dt):
        hh=radians(ev(mu,t)+z['longitude']-(360/86164.0905)*dt)
        dd=radians(ev(d,t))
        xi=rc*sin(hh)
        eta=rs*cos(dd)-rc*cos(hh)*sin(dd)
        ze=rs*sin(dd)+rc*cos(hh)*cos(dd)
        alt=sin(phi)*sin(dd)+cos(phi)*cos(dd)*cos(hh)
        return ev(l,t)-ze*z['tan_f1']-hypot(ev(x,t)-xi,ev(y,t)-eta),alt
    def best(dt):
        a=[(m,t,a) for i in range(1201) for t in [(i-600)*.005] for m,a in [margin(t,dt)] if a>0]
        m,t,alt=max(a)
        # Check the coarse scan's local bracket at a finer scale.
        return max((v,u,a) for j in range(-50,51) for u in [t+j*.0001] for v,a in [margin(u,dt)] if a>0)
    for delta in z['offsets']:
        m,t,alt=best(z['dt']+delta)
        print('NASA Delta T offset',delta,'penumbra margin',round(m,8),'TDT h',round(z['t0']+t,5),'alt sine',round(alt,5))
    grid=[(delta,best(z['dt']+delta)[0]) for delta in range(-1400,1401,25)]
    print('worst checked margin in nominal +/-1400 scan (offset, margin)',max(grid,key=lambda d:d[1]))
    lo,hi=0.,4000.
    for _ in range(25):
        m=(lo+hi)/2
        if best(z['dt']+m)[0]>0:hi=m
        else:lo=m
    print('local crossing seconds above nominal',round((lo+hi)/2,1))

if __name__=='__main__':
    if sys.argv[1]=='freeze':
        rec=dict(PLAN,sha256=hashlib.sha256(Path(__file__).read_bytes()).hexdigest())
        with Path('commitment.json').open('x') as f:json.dump(rec,f,sort_keys=True,indent=2)
    else:
        p=json.loads(Path('commitment.json').read_text())
        assert p['sha256']==hashlib.sha256(Path(__file__).read_bytes()).hexdigest()
        seed=int(sys.argv[2]) if len(sys.argv)>2 else randbits(64)
        print('seed',seed)
        rng=Random(seed)
        controls(p,rng);encouragement(p,rng);nasa(p)
