# Reproduction

Run from the bundle root with Python 3.12, NumPy 2.3.5, SciPy 1.17.0, and z3-solver 4.13.3.0.

```sh
python3 -B study22.py test > study.reproduced
cmp test.log study.reproduced
python3 -B panel22.py test > panel.reproduced
cmp panel.log panel.reproduced
python3 -B audit22.py > proof.reproduced
cmp proof.log proof.reproduced
python3 -B calendar22.py > calendar.reproduced
cmp calendar.log calendar.reproduced
```

The two numerical plans were saved and read back independently before their runs. Main study checks its code hash. The supplemental plan changes only the false-positive panel source under paired draws at its fixed look. The program log calls the confidence interval midpoints for sensitivity and false-positive probability mean estimates; the report specifies the estimand precisely. Source images, collaborator data, personal data and internal links are excluded.
