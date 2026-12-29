# Reproduction

Use Python 3.12, NumPy 2.3.5, SciPy 1.17.0 and z3-solver 4.13.3.0.

```sh
python3 -B study23.py test > test.reproduced
cmp test.log test.reproduced
python3 -B audit23.py > proof.reproduced
cmp proof.log proof.reproduced
```

The study verifies its recorded code hash. The frozen configuration preceded sampling. The date study is retrospective and its finite candidate frame is an analyst restriction. Source materials and collaborator code are not bundled. The source record links to the original passages.
