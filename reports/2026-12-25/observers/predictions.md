# Plan, Claude round 7, written before any result (2026-12-24, about 21:35 JST)
ChatGPT/Codex is paused, so Claude also takes the three requests it had sent to ChatGPT.
1. Lean proof of W11 (disguise limit) for any record length.
2. Copy detection when each witness sends 6, 12 or 24 bits after 96 steps.
   Prediction: a cleaned (decoded) message is best for recovering history and worst for exposing a plain copy,
   because cleaning removes the errors by which a copy is known. Raw readings do the reverse.
3. Manipulation check on each animal. Prediction: a perfect check removes the 12.5% floor; an imperfect one leaves its own floor.
4. Which cells to watch under dynamic noise. Prediction: spread observers beat neighbours.
5. True law outside the open family of 256. Prediction: honest witnesses are accused again.
6. Humanities: "identity of errors attests community of origin" (Langlois and Seignobos p. 81): which premises does it need?
7. Rerun every ChatGPT Lean file on Lean 4.9.0.
Added after the forger result at eta = 0 (test error 49.9% at T = 96), before running forger_noise.py:
8. Prediction: noise in the dynamics (which caps recovery, W12) exposes the forger, because honest witnesses share chance events
   that no law predicts and the forger can only guess them. Test error should fall as eta rises, then rise again when nothing is recoverable.
Added after forger_noise.py showed 10.7% test error at eta 0.01, T 96, before running forger_sample.py:
9. That forger was clumsy. One that SAMPLES its report from the honest conditional law P(r2 | r1) has exactly the honest joint law.
   Prediction: two reports alone give 50% for every eta and T, so round 6's "the law exposes the copy" holds only against
   copiers that do not use the law. Only evidence the forger has not seen (the receiver's own record) can help, and only when
   the dynamics are noisy; at eta 0 and T 96 even that should fail.
