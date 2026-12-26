"""Exact finite checks. Boolean policies and proxy rivals are stipulated."""
from itertools import product
from fractions import Fraction as F
assert __debug__
bits=(0,1)
rows=[(y,s,F(3 if y==s else 1,8)) for y,s in product(bits,repeat=2)]
def policy(c,when):
    loss=brier=act=harm=0
    for y,s,w in rows:
        p=[F(1,2),F(1+2*s,4),F(y)][when]
        a=int(p>c)
        act+=a*w
        harm+=y*(1-a)*w
        loss+=w*(c*a+y*(1-a))
        brier+=w*(p-y)**2
    return loss,brier,act,harm
for k in range(101):
    c=F(k,100)
    b,e,l=[policy(c,i) for i in range(3)]
    assert (e[0]<b[0])==(25<k<75)
    assert (e[0]+F(1,40)<b[0])==(30<k<70)
    assert l[0]<=e[0]<=b[0]
    if k==40:
        print('loss, Brier, action rate, realized harm under complete protection',b,e,l)
        assert [x[:2] for x in (b,e,l)]==[(F(2,5),F(1,4)),(F(13,40),F(3,16)),(F(1,5),0)]
# A=adopt higher reading, not truth. E=external warrant for act zero.
def status(models,i):
    b={a[i] for a in models}
    assert b
    return 'open' if len(b)>1 else ('always' if 1 in b else 'never')
for broad,ranked,external,force in product(bits,repeat=4):
    models=set()
    for a in product(bits,repeat=2):
        for r in product(bits,repeat=2):
            ok=True
            for i in bits:
                allowed=(i==0 and (not broad or external)) or (a[1-i] and (not ranked or r[1-i]<r[i]))
                if (a[i] and not allowed) or (force and allowed and not a[i]):ok=False
            if ok:models.add(a)
    print('broad ranked external force',broad,ranked,external,force,*(status(models,i) for i in bits))
    if broad and ranked and not external:assert models=={(0,0)}
    if not force:assert (0,0) in models
# Cue, public bit, value and causal switch. Outcome under do(a)=a*k.
cases=list(product(bits,repeat=4))
def labels(xs):return [v*k for v,k,p,q in xs]
def fits(xs,key):
    by={}
    for x,y in zip(xs,labels(xs)):
        z=tuple(x[i] for i in key)
        if by.setdefault(z,y)!=y:return False
    return True
for xs in [[x for x in cases if x[0]==x[2]==x[3] and x[1]],
           [x for x in cases if x[0]==x[3]],cases]:
    assert all((1*k-0*k)==k for _,k,_,_ in xs)
    fit=[fits(xs,key) for key in [(2,),(0,),(3,1),(0,1)]]
    print('records, rival fits p, v, q*k inputs, v*k inputs',len(xs),fit)
    assert fit=={2:[True]*4,8:[False,False,True,True],16:[False]*3+[True]}[len(xs)]
# A shared source copied once or a fresh independent observation, equal prior.
# A tag says fresh with probability .1 on a copy and .9 on a fresh report.
def like(y,x):return F(4 if y==x else 1,5)
for error in [F(0),F(1,10)]:
    d={}
    for y,fresh,x,z,tag in product(bits,repeat=5):
        mass=F(1,4)*like(y,x)*(like(y,z) if fresh else int(z==x))*(1-error if tag==fresh else error)
        d.setdefault((x,z,tag),[0,0])[y]+=mass
    claim=actual=bayes=gapCopy=0
    for (x,z,tag),w in d.items():
        if not sum(w):continue
        # Trust tag and ignore z on alleged copies. Break ties using x.
        p=[like(y,x)*(like(y,z) if tag else 1) for y in bits]
        conf=max(p)/sum(p)
        claim+=sum(w)*conf
        actual+=w[x]
        bayes+=max(w)
    print('tag error, claim, actual, gap, posterior confidence averaged',error,claim,actual,claim-actual,bayes)
    assert actual==bayes==F(4,5) and claim-actual==error*F(6,85)
