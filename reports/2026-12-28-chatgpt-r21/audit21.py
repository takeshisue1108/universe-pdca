"""Z3 checks for the audit, causal model, and historical reading map."""
from itertools import product
from z3 import And, Bool, Implies, Not, Or, Q, Real, Solver, Sum, get_version_string

def check(name, expected, *constraints):
    solver = Solver()
    solver.add(*constraints)
    got = str(solver.check())
    assert got == expected, (name, got)
    print(name, got)

print("Z3", get_version_string())
q, s, hit = (Real(x) for x in ("q", "s", "hit"))
for name, floor, sensitivity, expected in [
    ("two floors", q >= Q(1,1000), s >= Q(4,5), "unsat"),
    ("no capture floor", q >= 0, s >= Q(4,5), "sat"),
    ("no sensitivity floor", q >= Q(1,1000), s >= 0, "sat"),
]:
    check(name, expected, q <= 1, s <= 1, floor, sensitivity,
          hit == q*s, hit < Q(1,1250))
false_count, cost = Real("false_count"), Real("cost")
check("reserve at cost 2", "unsat", false_count >= 0, false_count <= 111,
      cost == 2076 + 2*(false_count+1), cost > 2400)
check("reserve at cost 4 may exceed hard cap", "sat", false_count >= 0,
      false_count <= 111, cost == 2076 + 4*(false_count+1), cost > 2400)
a, b = Q(1,4), -Q(7,20)
u, v = Q(4,5), Q(1,10)
check("universal treatment worse encouragement better", "unsat",
      Not(And((a+b)/2 == -Q(1,20), (u*a+v*b)/2 == Q(33,400))))
check("local complier estimand", "unsat", (u*a+v*b)/(u+v) != Q(11,60))
check("selective encouragement value", "unsat",
      Not(And(u*a/2 == Q(1,10), u*a/2-(u*a+v*b)/2 == Q(7,400))))

# One fixed proposed field (a date), and a modern and past context.
# Report support, relevant continuity, and independent anchoring are distinct.
attested, modern, past, supplied_anchor = (Bool(x) for x in
    ("report_supports_field", "modern_practice", "past_practice", "anchor_supports_field"))
date = Bool("date_historically_holds")
for tag, invariance, anchor in product((False,True), repeat=3):
    premises = [modern]
    if tag:
        premises.append(attested)
    if invariance:
        premises.append(past == modern)
    if anchor:
        premises.append(supplied_anchor)
    premises.append(Implies(And(attested, past, supplied_anchor), date))
    check(f"map {int(tag)}{int(invariance)}{int(anchor)} refute date",
          "unsat" if tag and invariance and anchor else "sat",
          *premises, Not(date))
check("uncertainty tag permits a true date", "sat", Not(attested), date)
check("uncertainty tag permits a false date", "sat", Not(attested), Not(date))
