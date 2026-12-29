"""A fixed-cost validation study, encouragement trial and date-mask experiment."""
from datetime import date
from pathlib import Path
from itertools import product
import hashlib
import json
import sys
import numpy as np
from scipy.stats import beta

PLAN={
    'seed':2312291010,'reps':6000,'cost':6000,
    'fixtures':[[.001,.85,.002],[.01,.85,.002],[.03,.85,.002],
                [.01,.45,.002],[.01,.85,.012],[.01,.45,.012]],
    'panel_sizes':[[300,600],[150,850]],'flag_audits':800,
    'policy':{'direct':[[200,1],[200,1]],'indirect':[[600,.8],[600,.1]],
              'mixed':[[450,.8],[250,1]]},
    'effect_sign_gate':.07,'month_day':[3,20],'inscription_year':1726,'masked_year_range':[1723,1730],
    'independent_fields':['monument (day/month/year)','death-note weekday'],
    'targets':['marginal interval coverage','finite probability','conditional relative width',
               'forecast effect coverage, sign and population treatment regret','surviving dates'],
}

def cp(k,n,a):
    den=np.maximum(n,1)
    return (np.where((k==0)|(n==0),0,beta.ppf(a/2,k,den-k+1)),
            np.where((k==n)|(n==0),1,beta.ppf(1-a/2,k+1,den-k)))

def screens(rlo,rhi,sl,su,fl,fu):
    valid=(su>fu)&(sl>fl)
    lo=np.where(valid,np.clip((rlo-fu)/np.where(valid,su-fu,1),0,1),0)
    hi=np.where(valid,np.clip((rhi-fl)/np.where(valid,sl-fl,1),0,1),1)
    return np.where(lo<=hi,lo,0),np.where(lo<=hi,hi,1)

def report(name,lo,hi,q):
    finite=lo>0
    coverage=np.mean((lo<=q)&(q<=hi))
    relwidth=np.median(q/lo[finite]-q/hi[finite]) if finite.any() else np.inf
    print(name, 'coverage %.4f finite %.4f median rel width %.4f' %
          (coverage,finite.mean(),relwidth))

def recovery(p,rng):
    R=p['reps'];B=p['cost']
    for q,s,f in p['fixtures']:
        r=s*q+f*(1-q)
        print('capture',q,s,f)
        report('gold',*cp(rng.binomial(B//4,q,R),B//4,.05),q)
        for a,b in p['panel_sizes']:
            n=B-4*(a+b)
            sl,su=cp(rng.binomial(a,s,R),a,.01)
            fl,fu=cp(rng.binomial(b,f,R),b,.01)
            rl,ru=cp(rng.binomial(n,r,R),n,.03)
            report(f'class-panel {a}+{b}',*screens(rl,ru,sl,su,fl,fu),q)
        n=B-4*p['flag_audits']
        k=rng.binomial(n,r,R)
        selected=np.minimum(k,p['flag_audits'])
        plain=p['flag_audits']-selected
        assert np.all(plain<=n-k)
        v1=rng.binomial(selected,s*q/r)
        v0=rng.binomial(plain,(1-s)*q/(1-r))
        rl,ru=cp(k,n,.01)
        xl,xu=cp(v1,selected,.02)
        yl,yu=cp(v0,plain,.02)
        lo=np.minimum(rl*xl+(1-rl)*yl,ru*xl+(1-ru)*yl)
        hi=np.maximum(rl*xu+(1-rl)*yu,ru*xu+(1-ru)*yu)
        report('flag-stratified target audit',lo,hi,q)
    print('unframed: N unavailable')
    # Matched independent reprise of r22's fixed-look false-positive drift,
    # including the omitted pilot-only counterfactual in the same draws.
    q,s,f=.01,.85,.01
    pl,pu=cp(rng.binomial(600,q,R),600,.01)
    sl,su=cp(rng.binomial(800,s,R),800,.005)
    rl,ru=cp(rng.binomial(2400,s*q+f*(1-q),R),2400,.03)
    report('r22 pilot-only',pl,pu,q)
    for name,size,rate in [('source',6000,.002),('target',600,.01)]:
        fl,fu=cp(rng.binomial(size,rate,R),size,.005)
        lo,hi=screens(rl,ru,sl,su,fl,fu)
        lo=np.maximum(lo,pl);hi=np.minimum(hi,pu)
        lo,hi=np.where(lo<=hi,lo,0),np.where(lo<=hi,hi,1)
        print('r22',name,'lower improved',round(np.mean(lo>pl),5),
              'any endpoint changed',round(np.mean((lo!=pl)|(hi!=pu)),5))
        report(name,lo,hi,q)

def trials(p,rng):
    R=p['reps'];types=[(.75,.375),(.2,.425)];C=.125
    for mode,alloc in p['policy'].items():
        point=[];low=[];high=[];gates=[]
        for (a,b),(n,u) in zip(types,alloc):
            taken=rng.binomial(n,u,R)
            ctrl=rng.binomial(n,a,R)
            act=rng.binomial(taken,b)+rng.binomial(n-taken,a)
            al,au=cp(ctrl,n,.05/6)
            bl,bu=cp(act,n,.05/6)
            if u==1:
                ul=uu=np.ones(R)
            else:
                ul,uu=cp(taken,n,.05/6)
            gate=ul>p['effect_sign_gate']
            d0,d1=al-bu,au-bl
            l=(np.where(d0>=0,d0/uu,d0/np.maximum(ul,1e-12))-C).clip(-1-C,1-C)
            h=(np.where(d1>=0,d1/np.maximum(ul,1e-12),d1/uu)-C).clip(-1-C,1-C)
            low.append(np.where(ul>0,l,-1-C))
            high.append(np.where(ul>0,h,1-C))
            point.append(np.divide(ctrl-act,taken,out=np.zeros(R),where=taken>0)-C)
            gates.append(gate)
        l,h=(low[0]+low[1])/2,(high[0]+high[1])/2
        pass_all=gates[0]&gates[1]
        # Deployment action with known feasible direct treatment in this model.
        regret=.125*(~(gates[0]&(low[0]>0)))+.175*(gates[1]&(low[1]>0))
        regret_p=.125*(~(gates[0]&(point[0]>0)))+.175*(gates[1]&(point[1]>0))
        print(mode,'coverage %.5f width %.5f gate %.5f sign+gate %.5f' %
              (np.mean((l<=-.05)&(-.05<=h)),np.mean(h-l),pass_all.mean(),
               np.mean(pass_all&((point[0]+point[1])/2<0))))
        print(mode,'regret interval %.7f point %.7f' % (regret.mean(),regret_p.mean()))
    print('Brier encouraged targets: correct policy .210246875, untreated scores .2555')

def dates():
    # Old style day label (Julian) is +11 Gregorian days in March 1726/1727.
    for monument,weekday in product([False,True],repeat=2):
        # Retain an analyst-defined candidate window when the year field is masked.
        years=[1726,1727] if monument else range(1723,1731)
        universe=[date(y,3,d) for y,d in product(years,[20,31])]
        kept=[d.isoformat() for d in universe if not weekday or d.weekday()==0]
        print('date mask: inscription present',monument,'weekday present',weekday,kept)
    # Sensitivity: prove a short-period channel can fail even when independently read.
    assert (date(1727,3,31)-date(1727,3,20)).days==11
    assert date(1727,3,31).weekday()==0

if __name__=='__main__':
    h=hashlib.sha256(Path(__file__).read_bytes()).hexdigest()
    if sys.argv[1]=='freeze':
        with Path('commitment.json').open('x') as out:
            json.dump(dict(PLAN,sha256=h),out,indent=2,sort_keys=True)
    else:
        p=json.loads(Path('commitment.json').read_text())
        assert h==p['sha256']
        rng=np.random.default_rng(p['seed'])
        recovery(p,rng)
        trials(p,rng)
        dates()
