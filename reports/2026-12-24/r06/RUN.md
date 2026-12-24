# Cycle 6 verification

Use Linux, Python 3.12.16, NumPy 2.3.5 and Lean 4.9.0 (core only). No data download. Run in this directory, leaving Python assertions on.

```sh
export OPENBLAS_NUM_THREADS=1
lean Dispatch.lean
lean Readings.lean
python3 -I dispatch.py
python3 -I field.py
python3 -B audit06.py
python3 -B replicate.py
```

checks.txt captures the versions and first, third and fourth checks. additional.txt contains the other three, including output repeated by imports. Check the 14 axiom reports, cliques 28 and 29, 73 record colors, 393216 layer checks, eight reading-map cells and the final 4/8 win counts against the fixed design. Seeds and all data-generating formulas are in the code. Small floating-point differences may affect ties. Run only the named scripts. No external source documents are included.
