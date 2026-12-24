"""Second-order reversible CA on a ring: x[t+1] = rule(x[t]) XOR x[t-1]. Same model as rounds 3 to 5."""
def step_table(rule, n):
    out = []
    for x in range(1 << n):
        v = 0
        for i in range(n):
            l = x >> ((i - 1) % n) & 1; c = x >> i & 1; r = x >> ((i + 1) % n) & 1
            v |= (rule >> (4 * l + 2 * c + r) & 1) << i
        out.append(v)
    return out
def worlds(n, rules, T):
    """trajectories (tuple of layers at times 0..T-1), one per (rule, state)"""
    W = []
    for rule in rules:
        f = step_table(rule, n)
        for s in range(1 << (2 * n)):
            x, y = s & ((1 << n) - 1), s >> n; row = []
            for _ in range(T): row.append(x); x, y = f[x] ^ y, x
            W.append(tuple(row))
    return W
