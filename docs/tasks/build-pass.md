---
title: The Build pass closes and proves itself
updated: 2026-12-13
spec: ../specs/build-pass.md
plan: ../plans/2026-12-13_build-pass.md
---
# The Build pass closes and proves itself

Stopped at: T6 done; review pending

## Checkpoint — after T6

`bash scripts/test.sh` prints the six green lines and `evals/self-test.sh` proves
the new assertions can go red.

- [x] **T6 — Pin the review's blocking findings**
      Done means: `bash evals/run.sh` asserts authorization, no secret, switch
      reads and contract (drop), and `bash evals/self-test.sh` goes red when any
      is removed
      Touches: `evals/run.sh`, `evals/self-test.sh`
      Detail: [T6](../plans/2026-12-13_build-pass.md#task-6)
