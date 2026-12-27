"""Channel-free sensing model. All policies pay four reads in deployment."""
from collections import defaultdict
from fractions import Fraction as F
from itertools import product
from random import Random
from secrets import randbits
from math import log,sqrt
from pathlib import Path
import argparse,json

MODES=[(F('.45'),F('.20')),(F('.20'),F('.45'))]
CASES=list(product((0,1),repeat=5)) # A1 A2 A3 B C
PLANS=list(product(range(3),repeat=2))
ATTACKS=range(3)
COSTS=[.20,.30,.45]
NCAL=[128,512,4096]
NTEST=50000
def bern(bit,center,error):return error if bit!=center else 1-error

def baseline(mode):
    m,f=mode
    for x in (0,1):
        for a,b,c,d,e in CASES:
            h=(a,b,c)
            independent=(1-m)
            for z in h:independent*=bern(z,x,F('.10'))
            shared=0
            for s in (0,1):
                v=m*bern(s,x,F('.10'))
                for z in h:v*=bern(z,s,f)
                shared+=v
            yield (a,b,c,d,e), x,(independent+shared)*bern(d,x,F('.20'))*bern(e,x,F('.27'))/2

def collapse(mode,policy):
    v=defaultdict(F)
    for (a,b,c,d,_),x,w in baseline(mode):
        k=(a,b,d,c if policy=='full' or (policy=='gate' and a!=b) else -1)
        v[k]+=w
    return dict(v)

def kl(p,q):return sum(float(w)*log(float(w/q[k])) for k,w in p.items())

def benchmark():
    laws=[[collapse(h,p) for h in MODES] for p in ('base','full','gate')]
    assert laws[0][0]==laws[0][1]
    q=sum(w for k,w in laws[0][0].items() if k[0]!=k[1])
    d,e=[kl(*r) for r in laws[1:]]
    for r in laws[1]:
        print('conditional match given discord',float(sum(w for k,w in r.items() if k[0]!=k[1] and k[2]==k[3])/q))
    q=float(q)
    print('discord, full/gate KL, ratio/extra read, KL/read gate then full, crossover base/extra',
          q,d,e,e/(q*d),e/(3+q),d/4,(e-q*d)/(d-e))
    assert abs(d-.0008542885248471301)<1e-12 and abs(e-.0005260429793169632)<1e-12
    return laws[1]

def deployment(mode,j,protected):
    # The adversary commits one slot without the actual protected index.
    # An effective attack flips that slot with probability .6, independent of values.
    for h,x,w in baseline(mode):
        for r in (range(3) if protected else [-1]):
            mass=float(w)/(3 if protected else 1)
            if j!=r:
                z=list(h);z[j]^=1
                yield tuple(z),r,.1+.8*x,mass*.6
                mass*=.4
            yield h,r,.1+.8*x,mass

def reading(h,r,plan):
    a,b,c,d,e=h
    k=plan[a!=b]
    return str((r,a,b,k,*( (d,e) if k==0 else ((c,d) if k==1 else (c,e)) )))

def table(mode,plan,protected):
    sums=defaultdict(lambda:[0.,0.])
    for j in ATTACKS:
        for h,r,p,w in deployment(mode,j,protected):
            v=sums[reading(h,r,plan)]
            v[0]+=w*p
            v[1]+=w
    return {k:p/w for k,(p,w) in sums.items()}

def score(mode,slot,protected,plan,tab):
    s=0.
    for h,r,y,w in deployment(mode,slot,protected):
        p=tab[reading(h,r,plan)]
        s+=w*(y*(1-2*p)+p*p)
    return s

def choose(mode,protected,kind):
    candidates=[]
    for p in PLANS:
        if kind=='fixed' and p[0]!=p[1]:continue
        t=table(mode,p,protected)
        vals=[[score(h,j,protected,p,t) for j in ATTACKS] for h in MODES]
        key=max(sum(vals,[])) if kind=='minimax' else sum(vals[MODES.index(mode)])/3
        candidates.append((key,p,t,vals))
    key,p,t,vals=min(candidates,key=lambda x:(x[0],x[1]))
    return dict(plan=p,table=t,exact=vals)

def freeze():
    laws=benchmark()
    fit=[]
    for i,law in enumerate(laws):
        rows=list(law)
        rng=Random(1608+i)
        look=rng.choices(rows,weights=[float(law[k]) for k in rows],k=max(NCAL))
        ll=[sum(log(float(laws[0][k]/laws[1][k])) for k in look[:n]) for n in NCAL]
        ids=[int(x<0) for x in ll]
        fit.append(dict(log_ratios=ll,selected=ids))
        print('calibration actual mode',i,'sizes',NCAL,'LL ratio',ll,'selected modes',ids)
    work={}
    for i in (0,1):
        for kind in ('fixed','staged','minimax'):
            key=f'{i}-{kind}'
            z=choose(MODES[i],True,kind)
            work[key]=z
            print(key,'plan',z['plan'],'exact',z['exact'])
        z=choose(MODES[i],False,'minimax')
        work[f'{i}-unprotected']=z
        print(i,'unprotected',z['plan'],z['exact'])
    with Path('frozen.json').open('x') as f:
        json.dump(dict(panels=fit,designs=work,ncal=NCAL,ntest=NTEST,costs=COSTS,
          criterion='for each true mode, compare maximum held-out mean Brier over the three predeclared slots. Report all action losses. Compare protected minimax versus unprotected minimax. Calibrate with 512 snapshots, print other sizes as sensitivity.'),
          f,sort_keys=True,indent=2)

def test(seed):
    rng=Random(seed)
    pack=json.loads(Path('frozen.json').read_text())
    print('test seed',seed)
    for i,mode in enumerate(MODES):
        jfit=pack['panels'][i]['selected'][1]
        design=[pack['designs'][f'{jfit}-{k}'] for k in ('fixed','staged','minimax','unprotected')]
        worst=[0.]*4
        for j in ATTACKS:
            # Shared draw of physical bits, protected-index coin, flip coin and future.
            full=list(baseline(mode))
            n=pack['ntest']
            samples=rng.choices(full,weights=[float(w) for _,_,w in full],k=n)
            totals=[[0.]*4 for _ in design]
            for h,x,w in samples:
                r=rng.randrange(3);hit=rng.random()<.6
                y=x^(rng.random()<.10)
                for a,z in enumerate(design):
                    tag=r if a<3 else -1
                    g=list(h)
                    if hit and tag!=j:g[j]^=1
                    p=z['table'][reading(g,tag,z['plan'])]
                    totals[a][0]+=(p-y)**2/n
                    for s,c in enumerate(pack['costs'],1):
                        totals[a][s]+=(c if p>c else y)/n
            worst=[max(w,z[0]) for w,z in zip(worst,totals)]
            print('mode',i,'fit',jfit,'attack',j,[[round(x,6) for x in z] for z in totals])
        print('worst fixed,staged,minimax,unprotected',*[round(x,6) for x in worst])

if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('phase',choices=['freeze','test'])
    p.add_argument('--seed',type=int)
    a=p.parse_args()
    if a.phase=='freeze':freeze()
    else:test(randbits(64) if a.seed is None else a.seed)
