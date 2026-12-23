"""Cycles 1-2. Exact checks of parity records, noisy readout and a two-party relay."""
if not __debug__:
    raise RuntimeError("Assertions must be enabled")
from collections import defaultdict
from itertools import product
from math import comb


T = 6
bits = list(product((0, 1), repeat=T))


def record(h):
    # Basis 00, 01, 10, 11. Common factor 1/sqrt(2) omitted.
    v = (1, 0, 0, 1)
    out = []
    for b in h:
        a, c, d, e = v
        if b:
            c, e = -c, -e  # I tensor Z
        v = (a, c, d, e)
        assert (a*a+c*c, d*d+e*e, a*d+c*e) == (1, 1, 0)
        xx = (e, d, c, a)
        k = int(v != xx)
        assert xx == tuple((-1)**k * x for x in v)
        out.append(k)
    return out


records = [(h, record(h)) for h in bits]
counts = [0]*(T+1)
checks = 0
for mask in bits:
    S = {i+1 for i, b in enumerate(mask) if b}
    m = len(S)
    counts[m] += 1
    groups = defaultdict(list)
    for h, p in records:
        key = tuple(x for x, b in zip(p, mask) if b)
        groups[key].append(h)
        checks += 1
    assert len(groups) == 2**m
    for group in groups.values():
        assert len(group) == 2**(T-m)
        unique = {i+1 for i, col in enumerate(zip(*group))
                  if len(set(col)) == 1}
        assert unique == {t for t in S if t == 1 or t-1 in S}
assert counts == [comb(T, m) for m in range(T+1)]
print(checks, counts, "OK")

assert sum(counts[m]*2**m for m in range(T+1))==729
# Two experiences can have the same owner while each site reads only its own record.
owner = (0,0)
access = {(0,0), (1,1)}
assert owner[0]==owner[1] and not any(all((x,y) in access for y in (0,1)) for x in (0,1))

# All 20 placements of three scheduled readings.
from itertools import combinations, product
from fractions import Fraction as F
from collections import Counter
from functools import reduce
from operator import xor

H = list(product(range(2), repeat=6))
Y = list(product(range(2), repeat=3))
S = list(combinations(range(1,7),3))
def weight(x,a,b):
    return a**sum(x)*(b-a)**(len(x)-sum(x))

def score(s,q,e):
    # q in tenths, e in hundredths
    W = 10**6 * 100**3
    P = [tuple(sum(h[:i])%2 for i in s) for h in H]
    A = D = mass = 0
    assert set(Counter(P).values()) == {8} and len(set(P)) == 8
    for y in Y:
        w = [weight(h,q,10)*weight(tuple(a^b for a,b in zip(y,p)),e,100)
             for h,p in zip(H,P)]
        m = sum(w)
        mass += m
        if e==50:
            assert all(v*10**6 == m*weight(h,q,10) for v,h in zip(w,H))
        A += max(w)
        for i in range(6):
            w1 = sum(v for h,v in zip(H,w) if h[i])
            D += min(w1,m-w1)
    assert mass == W
    if q==5:
        k = sum(i-1 in (0,)+s for i in s)
        r = F(e,100)
        b = int(1 in s)
        assert F(A,W)==(1-r)**3/8
        assert F(D,W)==F(6-k,2)+b*r+(k-b)*2*r*(1-r)
    return F(A,W),F(D,W)

def name(s):
    return ''.join(map(str,s))

for q,e in product([5,1],[0,1,10,50]):
    R = {name(s):score(s,q,e) for s in S}
    a = max(v[0] for v in R.values())
    d = min(v[1] for v in R.values())
    assert all(v[0]==a for v in R.values())
    assert R['123'][1]==d
    print('q, error, exact, min D, D126, D246',q/10,e/100,float(a),float(d),
          *(float(R[s][1]) for s in ('126','246')))
    if q==1 and e==10:
        assert (a,d)==(F(612220032,10**9),F(502368,10**6))

# Centers with index XOR zero. Use positions 3, 5, 6 as the label.
C = [h for h in H if reduce(xor,[i for i in range(1,7) if h[i-1]],0)==0]
def dist(h,c): return sum(a^b for a,b in zip(h,c))
def joint(h): return min(C,key=lambda c:dist(h,c))
def split(h): return (int(sum(h[:3])>=2),)*3+h[3:5]+(0,)
def raw(h): return h[:3]+(0,)*3
assert len(C)==8
for f,d in [(raw,96),(split,80),(joint,64)]:
    hist = Counter(dist(h,f(h)) for h in H)
    assert len(set(map(f,H)))==8 and hist[0]==8
    assert sum(i*j for i,j in hist.items())==d
    print(f.__name__,sorted(hist.items()))
for m,t in [(2,6),(4,4)]:
    assert min(sum(min(dist(y,c) for c in B) for y in Y)
               for B in combinations(Y,m))==t
def syndrome(h,indices):
    return reduce(xor,[i for i in indices if h[i-1]],0)
book = {(c[2],c[4],c[5]):c for c in C}
assert len(book)==8
views = [Counter() for _ in range(3)]
hist = Counter()
for h in H:
    a = syndrome(h,[1,2,3])
    s = a ^ syndrome(h,[4,5,6])
    b = int(s in (3,7))
    m = (h[2]^b, h[4]^int(s==5), h[5]^int(s==6))
    c = book[m]
    assert dist(h,c) == dist(h,joint(h))
    hist[dist(h,c)] += 1
    for count,v in zip(views,[h[:3]+(a,b), h[3:]+(a,b), m]):
        count[v] += 1
print('relay',sorted(hist.items()),[sorted(set(c.values())) for c in views])

assert [sorted(set(c.values())) for c in views]==[[2,6],[2],[8]]
