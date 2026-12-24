# Reproducing cycle 7

Linux, Python 3.12.16, NumPy 2.3.5 and Lean 4.9.0 core. No external input or network is needed. Leave Python assertions enabled.

```sh
export OPENBLAS_NUM_THREADS=1
lean Timing07.lean
python3 -I channel07.py
python3 -I epoch07.py
python3 -I behavior07.py
```

Compare with results07.txt, which also contains the version strings. All four files work independently. Values in the noisy channel rows are probabilities before and after querying, followed by the query rate. The ready rows give the missed pairs, unresolved worlds and minimum error count for original and revised schedules. Deadline rows give latency, ready time, latest time, missed pairs for original and live revised plans, then the minimum number of raw bits and one schedule if available. In epoch07.py, each field gets RMSE, width and marginal coverage in that order, followed by growth accuracy. nan marks an out-of-class growth value. Small floating-point differences can occur.
