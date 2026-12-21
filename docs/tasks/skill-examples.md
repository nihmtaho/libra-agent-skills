---
title: Concrete examples in every skill reference
updated: 2026-12-22
spec: ../specs/skill-examples.md
plan: ../plans/2026-12-22_skill-examples.md
---
# Concrete examples in every skill reference

Stopped at: not started

## Checkpoint — after T1
`bash scripts/check-docs.sh skills/*/references/examples.md` exits 0.

- [ ] **T1 — Write the 30 examples files**
      Done means: `bash scripts/check-docs.sh skills/*/references/examples.md` exits 0.
      Touches: `skills/*/references/examples.md`
      Detail: [T1](../plans/2026-12-22_skill-examples.md#task-1)
- [ ] **T2 — Wire examples into Read first and evals**
      Done means: `LIBRA_EVAL_SELF_TEST=1 bash evals/run.sh` exits 0.
      Touches: `skills/*/SKILL.md`, `evals/run.sh`
      Detail: [T2](../plans/2026-12-22_skill-examples.md#task-2)
- [ ] **T3 — Update records and close**
      Done means: `bash scripts/test.sh` exits 0 with seven pass lines.
      Touches: `README.md`, `CHANGELOG.md`, `docs/PROJECT.md`
      Detail: [T3](../plans/2026-12-22_skill-examples.md#task-3)

## Checkpoint — after T3
`bash scripts/test.sh` exits 0 with seven pass lines.
