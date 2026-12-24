"""Rule 30, evenly spread adjacent pairs, gap L: predicted worst case 2L+2 readings (all 4^n states)."""
from ca import successor
from rule30_enum import refine
for n, cells in [(6, [0, 1, 3, 4]), (8, [0, 1, 4, 5]), (10, [0, 1, 5, 6]), (9, [0, 1, 3, 4, 6, 7])]:
    L = max((cells[(i + 1) % len(cells)] - c - 1) % n for i, c in enumerate(cells))
    _, h = refine(successor(30, n), n, cells)
    assert h[-1] == 4 ** n and len(h) - 1 == 2 * L + 2
    print(f"n={n} watched {cells} gap {L}: complete after exactly {len(h)-1} = 2L+2 readings")
