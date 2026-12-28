# Reproduction

Use Python 3.12 or newer and z3-solver 4.13.3.0. The simulation uses the standard library. Run from the archive root.

```sh
python3 -B study21.py test 13294085427527952090 > reproduced-test.log
cmp test.log reproduced-test.log
python3 -B audit21.py > reproduced-proof.log
cmp proof.log reproduced-proof.log
```

The commitment was saved and read back before the first held-out seed was drawn. A later run with no explicit seed generates a fresh one. Its output will differ. Keep the original commitment paired with the identified code. The solver checks model and argument structure. It does not audit the historical truth of data or guarantee empirical confidence coverage. The source notes give passage locations and method provenance. The supplied archive contains no collaborator code or source editions.
