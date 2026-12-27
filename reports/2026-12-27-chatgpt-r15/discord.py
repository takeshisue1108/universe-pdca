"""Calibrate dependence using older triplets, then forecast with four current reads."""
from collections import defaultdict
from fractions import Fraction as F
from itertools import product
from random import Random
from secrets import randbits
from pathlib import Path
import argparse, json, math

A=F(4,25)
B=F(27,100)
D=2*A*(1-A)
COST=.30
N=4096
TEST=80000
PANELS=[F(0),F(7,20),F(3,5)]
COSTS=[.20,.30,.40,.50]
BITS=list(product((0,1),repeat=4))

def prob(bits,x,err):
    w=1
    for bit in bits:
        w*=err if bit!=x else 1-err
    return w

def law(m,g):
    for x,a,b in product((0,1),BITS,BITS):
        shared=0
        if a[0]==a[2]==a[3]:
            shared=prob(a[:1],x,A)*(g if a[1]!=a[0] else 1-g)
        w=((1-m)*prob(a,x,A)+m*shared)*prob(b,x,B)/2
        if w:
            yield a,b,w,F(9,10) if x else F(1,10)

def key(a,b,k):
    return ''.join(map(str,a[:k]+b[:4-k]))

def fit(m,g):
    totals=[defaultdict(lambda:[0,0]) for _ in range(5)]
    for a,b,w,p in law(m,g):
        for k in range(5):
            v=totals[k][key(a,b,k)]
            v[0]+=w
            v[1]+=w*p
    risk=lambda t:sum(z-z*z/w for w,z in t.values())
    fixed=min(range(5),key=lambda k:risk(totals[k]))
    branch=[2,4]
    candidate=[2,3,4]
    for d in (0,1):
        branch[d]=min(candidate,key=lambda k:risk({s:v for s,v in totals[k].items() if (s[0]!=s[1])==bool(d)}))
    table=[{s:float(p/w) for s,(w,p) in t.items()} for t in totals]
    staged=sum(risk({s:v for s,v in totals[k].items() if (s[0]!=s[1])==bool(d)}) for d,k in enumerate(branch))
    return dict(fixed=fixed,branch=branch,table=table),staged,risk(totals[fixed])

def draws(rng,m,g):
    x=rng.randrange(2)
    if rng.random()<m:
        s=x^(rng.random()<A)
        a=(s,s^(rng.random()<g),s,s)
    else:
        a=tuple(x^(rng.random()<A) for _ in range(4))
    b=tuple(x^(rng.random()<B) for _ in range(4))
    return a,b,int(x^(rng.random()<.10))

def current(a,b,p,kind):
    k=(p['branch'][a[0]!=a[1]] if kind=='adaptive' else p['fixed'])
    return p['table'][k].get(key(a,b,k),.5)

def freeze():
    plans=[]
    for i,g in enumerate(PANELS):
        rng=Random(47250+i)
        n12=n13=0
        for _ in range(N):
            a,_,_=draws(rng,.5,float(g))
            n12+=a[0]!=a[1]
            n13+=a[0]!=a[2]
        mh=min(F(999,1000),max(F(1,1000),1-F(n13,N)/D))
        gh=min(F(1),max(F(0),F(n12-n13,N)/mh))
        plan,_,_=fit(mh,gh)
        print(float(g),n12,n13,float(mh),float(gh),plan['branch'],plan['fixed'])
        plans.append(dict(g=float(g),mhat=float(mh),ghat=float(gh),n12=n12,n13=n13,plan=plan))
    naive,oracle,base=fit(F(1,2),F(0))
    print("independent exact g=0",oracle,base,float(oracle),float(base),naive['branch'])
    naive['branch']=[2,4]
    with Path('commitment.json').open('x') as f:
        json.dump(dict(panels=plans,naive=naive,ncal=N,ntest=TEST,costs=COSTS,
                       primary='mean adaptive-minus-fixed Brier < 0 at g=0 and g=.35 separately; report .60 stress and all action losses'),
                  f,indent=2,sort_keys=True)

def test(seed):
    plan=json.loads(Path('commitment.json').read_text())
    rng=Random(seed)
    print('seed',seed,'per-panel n',plan['ntest'],'calibration triplets',plan['ncal'])
    for pan in plan['panels']:
        g=pan['g']; adaptive=pan['plan']; naive=plan['naive']
        vals=[[0.]*5 for _ in range(3)]
        d=[]
        n=plan['ntest']
        for _ in range(n):
            a,b,y=draws(rng,.5,g)
            ps=[current(a,b,adaptive,'adaptive'),current(a,b,adaptive,'fixed'),current(a,b,naive,'adaptive')]
            bs=[(p-y)**2 for p in ps]
            d.append(bs[0]-bs[1])
            for p,s,loss in zip(ps,vals,bs):
                s[0]+=loss/n
                for i,c in enumerate(plan['costs'],1):
                    s[i]+=(c if p>c else y)/n
        delta=sum(d)/n
        se=math.sqrt(sum((x-delta)**2 for x in d)/(n*(n-1)))
        print('g, mhat, ghat, branch, fixed',g,pan['mhat'],pan['ghat'],adaptive['branch'],adaptive['fixed'])
        for name,s in zip(('adaptive','fixed','unwarned'),vals):
            print(name,*[round(v,7) for v in s])
        print('Brier delta and 1.96SE',delta,1.96*se)

if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('phase',choices=['freeze','test'])
    p.add_argument('--seed',type=int)
    args=p.parse_args()
    if args.phase=='freeze':freeze()
    else:test(args.seed if args.seed is not None else randbits(64))
