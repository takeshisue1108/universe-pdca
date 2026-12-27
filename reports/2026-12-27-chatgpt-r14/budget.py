"""Four equal-cost reads of a state, then predict the next state."""
import argparse
import json
import math
import random
import secrets
from pathlib import Path

MODES = (0., .5, 1.)
BUDGET = 4
COST = .30

def records(mode, rng, n):
    for _ in range(n):
        state = rng.randrange(2)
        shared = rng.random() < mode
        common = rng.random() < .16
        a = [state ^ (common if shared else rng.random() < .16) for _ in range(4)]
        b = [state ^ (rng.random() < .27) for _ in range(4)]
        future = state ^ (rng.random() < .10)
        yield a, b, int(future)

def features(a,b,k):
    return sum(a[:k]) * 5 + sum(b[:BUDGET-k])

def fit(rows):
    total = [[2]*25 for _ in range(5)]
    pos = [[1]*25 for _ in range(5)]
    for a,b,y in rows:
        for k in range(5):
            i=features(a,b,k)
            total[k][i]+=1
            pos[k][i]+=y
    return [[p/n for p,n in zip(s,t)] for s,t in zip(pos,total)]

def forecast(row,k,table):
    a,b,_=row
    return table[k][features(a,b,k)]

def loss(p,y):
    return COST if p>COST else y

def calibration():
    tables=[]; scores=[]
    for i,m in enumerate(MODES):
        table=fit(records(m,random.Random(210+i),12000))
        scores.append([0.]*5)
        for row in records(m,random.Random(320+i),12000):
            for k in range(5):
                scores[-1][k]+=(forecast(row,k,table)-row[2])**2/12000
        tables.append(table)
    regional=[min(range(5),key=row.__getitem__) for row in scores]
    fixed=min(range(5),key=lambda k:sum(r[k] for r in scores))
    return dict(local=regional,fixed=fixed,tables=tables,validation=scores,
                test_per_mode=60000,horizon=1,action_cost=COST,
                target="Brier(local) <= Brier(fixed)-.003; also report loss and paired errors")

def test(plan,seed):
    rng=random.Random(seed)
    n=plan["test_per_mode"]
    print("seed",seed,"n per mode",n)
    methods=["local","fixed","all A","all B","prior"]
    overall=[[0.]*4 for _ in methods]
    delta=[]
    for i,mode in enumerate(MODES):
        table=plan["tables"][i]
        totals=[[0.]*4 for _ in methods]
        d=[]
        for row in records(mode,rng,n):
            p=[forecast(row,k,table) for k in [plan["local"][i],plan["fixed"],4,0]]+[.5]
            y=row[2]
            bs=[(f-y)**2 for f in p]
            d.append(bs[0]-bs[1])
            for s,f,b in zip(totals,p,bs):
                for j,x in enumerate((b,loss(f,y),float((f>.5)!=bool(y)),float((.1<=f<=.9)))):
                    s[j]+=x/n
        avg=sum(d)/n
        var=sum((x-avg)**2 for x in d)/(n-1)
        delta.append((avg,var))
        print("mode",mode,"Brier, action loss, error rate")
        for name,values,big in zip(methods,totals,overall):
            print(name,*[round(x,7) for x in values[:3]])
            for j,x in enumerate(values):big[j]+=x/3
    for name,s in zip(methods,overall):print("overall",name,*[round(x,7) for x in s[:3]])
    avg=sum(x for x,_ in delta)/3
    se=math.sqrt(sum(v for _,v in delta)/n)/3
    print("paired Brier",avg,"1.96SE",1.96*se,"preregistered target met",avg<=-.003)

if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("phase",choices=["calibrate","test"])
    parser.add_argument("--seed",type=int)
    args=parser.parse_args()
    path=Path("commitment.json")
    if args.phase=="calibrate":
        plan=calibration()
        with path.open("x") as file:json.dump(plan,file,sort_keys=True,indent=2)
        print(plan["local"],plan["fixed"],plan["validation"])
    else:
        test(json.loads(path.read_text()),args.seed if args.seed is not None else secrets.randbits(64))
