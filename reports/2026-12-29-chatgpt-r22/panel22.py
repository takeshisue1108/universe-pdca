"""Paired checks of target validation rather than copied false-positive rates."""
from pathlib import Path
import json
import sys
import numpy as np
from study22 import cp, limits

plan=dict(seed=404224, reps=4000, q=.01, s=.85, f_source=.002, f_target=.01,
          target_labels=600, source_labels=6000, positive_labels=800,
          pilot_n=600, output_n=2400, failure_budget=.05,
          metrics=["final coverage", "finite upper probability", "median upper ratio"])
if sys.argv[1]=='freeze':
    with Path('panel-plan.json').open('x') as f:
        json.dump(plan,f,sort_keys=True,indent=2)
    raise SystemExit
p=json.loads(Path('panel-plan.json').read_text())
rng=np.random.default_rng(p['seed'])
R=p['reps'];s=p['s'];q=p['q'];f=p['f_target']
pl,pu=cp(rng.binomial(p['pilot_n'],q,R),p['pilot_n'],.01)
sl,su=cp(rng.binomial(p['positive_labels'],s,R),p['positive_labels'],.005)
rl,ru=cp(rng.binomial(p['output_n'],f+(s-f)*q,R),p['output_n'],.03)
for name,n,rate in [('source',p['source_labels'],p['f_source']),('target',p['target_labels'],f)]:
    fl,fu=cp(rng.binomial(n,rate,R),n,.005)
    ordered=(su>fu)&(sl>fl)
    lo=np.where(ordered,np.maximum(0,(rl-fu)/np.where(ordered,su-fu,1)),0)
    hi=np.where(ordered,np.minimum(1,(ru-fl)/np.where(ordered,sl-fl,1)),1)
    lo,hi=limits(lo,hi,pl,pu)
    print(name,'coverage',round(np.mean((lo<=q)&(q<=hi)),5),'finite',round(np.mean(lo>0),5),
          'median upper/N given finite',round(np.median(q/lo[lo>0]),4))
