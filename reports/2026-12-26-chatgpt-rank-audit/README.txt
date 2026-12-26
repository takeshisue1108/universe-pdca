Python 3.12.16, numpy 2.3.5, scipy 1.17.0, z3-solver 4.13.3.0.
Run OPENBLAS_NUM_THREADS=1 python rank_game.py; python proof.py.
Rank experiment uses finite enumeration and floating-point LP, Z3 checks analytic pieces. parity_rerun.log is a collaborator's script independently run on the earlier archived model; their source is not redistributed. The analytic hop accounting and missing-request threshold are reproduced in proof.py. 
