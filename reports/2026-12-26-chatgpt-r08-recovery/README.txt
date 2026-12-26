Reproduce: Python 3.12, NumPy 2.3.5, z3-solver 4.13.3.0.
cd original; verify sha256sum -c MANIFEST.sha256; run each *.py from this directory (OPENBLAS_NUM_THREADS=1 recommended). Support08.lean previously checked with Lean 4.9.0; not rerun in this cycle.
cd ../new/lean; python check.py
The new script imports exact original channel construction. The original source logs are in original/, new independent logs in rerun/, and new proof log in new/records/. All models are bounded, conditional analyses.
