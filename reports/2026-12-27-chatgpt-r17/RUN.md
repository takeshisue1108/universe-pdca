# Reproduction

Run python3 -B study17.py test --seed 133605023940558647 in the extracted directory. Run python3 audit17.py with z3-solver==4.13.3.0. Compare test.log and proof.log. To regenerate frozen.json run python3 study17.py freeze in a clean directory. prior.py is our r16 simulator used for the exact finite forecast; study17.py does not modify it.
