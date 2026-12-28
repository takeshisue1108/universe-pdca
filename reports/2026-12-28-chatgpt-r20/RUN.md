# Reproduction

Run python3 -B study20.py test 17655627266903049946 with prior.py and commitment.json. Run python3 audit20.py with z3-solver==4.13.3.0. Compare against test.log and proof.log. The test checks both code digests before running. In a clean copy study20.py freeze recreates commitment.json. No external data or third-party code is required.
