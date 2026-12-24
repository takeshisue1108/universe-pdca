"""Independent checks of the exact likelihoods in forger_noise.py and forger_sample.py, and of the history sampler: enumeration of all worlds at eta 0, and of every noisy path at T = 3."""
import sys, numpy as np, runpy
from ca import step_table, worlds
def load(eta):
    sys.argv = ["forger_noise.py", str(eta), "0"]
    return runpy.run_path("forger_noise.py")
rng = np.random.default_rng(1)
import io, contextlib
def quiet(eta):
    with contextlib.redirect_stdout(io.StringIO()), np.errstate(all="ignore"):
        import warnings; warnings.simplefilter("ignore"); return load(eta)
g = quiet(0.0); o = rng.random((4, 30)) < .5; W = np.array(worlds(6, (90, 30), 30)) >> 1 & 1
brute = np.log(np.array([(np.where(W == r, .8, .2)).prod(1).mean() for r in o])); mine = g["forward"]([o])[0][-1]
assert np.allclose(brute, mine, atol=1e-4), (brute, mine)
eta = .07; g = quiet(eta); F = g["F"]; o = rng.random((3, 3)) < .5; q = rng.random((3, 3)) < .5
pop = np.array([bin(i).count("1") for i in range(64)]); N = eta**pop*(1-eta)**(6-pop); l = np.arange(64)
for a, b in zip(o, q):
    tot = 0
    E = [np.where((l >> 1 & 1) == a[t], .8, .2)*np.where((l >> 1 & 1) == b[t], .8, .2) for t in range(3)]
    for f in F:
        for x0 in range(64):
            for x1 in range(64):
                p1 = N[x1 ^ f[x0] ^ l].sum()                       # over y0
                tot += E[0][x0]*E[1][x1]*p1*(N[l ^ f[x1] ^ x0]*E[2]).sum()/8192
    got = g["forward"]([a[None], b[None]])[0][-1][0]; assert abs(np.log(tot)-got) < 1e-4, (np.log(tot), got)
print("exact likelihood agrees with enumeration (eta 0, T 30) and with a sum over all noisy paths (eta 0.07, T 3, two records)")

sys.argv = ['forger_sample.py', '0.07', '0', '0']
import forger_sample as fs                                         # the perfect forger's own code: likelihood and sampler
def setup(eta): fs.eta = eta; fs.PN = eta**pop*(1-eta)**(6-pop)
setup(eta); a, b, own = (rng.random((3, 3)) < .5 for _ in "123"); like = np.log
def brute3(recs, i):                                               # sum over laws and all layers x0, x1, x2 (and y0)
    E = [np.prod([np.where((l >> c & 1) == r[i, t], .8, .2) for c, r in recs], 0) for t in range(3)]; tot = 0; marg = np.zeros(8)
    for f in fs.F:
        for x0 in range(64):
            for x1 in range(64):
                w = E[0][x0]*E[1][x1]*N[x1 ^ f[x0] ^ l].sum()*N[l ^ f[x1] ^ x0]*E[2]/8192; tot += w.sum()
                for x2b in (0, 1): marg[(x0 >> 1 & 1)*4+(x1 >> 1 & 1)*2+x2b] += w[(l >> 1 & 1) == x2b].sum()
    return tot, marg/tot
for i in range(3):
    got = fs.forward([(1, a), (1, b), (0, own)])[0][i]; assert abs(np.log(brute3([(1, a), (1, b), (0, own)], i)[0])-got) < 1e-4
want = brute3([(1, a)], 0)[1]; many = np.repeat(a[:1], 20000, 0); path = np.concatenate([fs.sample_path(fs.forward([(1, many[k:k+500])], True)[1]) for k in range(0, 20000, 500)])
freq = np.bincount(path @ [4, 2, 1], minlength=8)/20000; assert np.abs(freq-want).max() < .015, (freq, want)
print("forger_sample.py: likelihood with own record agrees with enumeration; 20,000 sampled histories match the exact posterior, largest gap", round(float(np.abs(freq-want).max()), 4))
