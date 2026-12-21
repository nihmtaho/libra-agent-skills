---
title: Tune routing descriptions and skill starts for lightweight models
updated: 2026-12-21
spec: ../specs/lightweight-model-tuning.md
plan: ../plans/2026-12-21_lightweight-model-tuning.md
---
# Tune routing descriptions and skill starts for lightweight models

Stopped at: not started

## Checkpoint — after T1
`bash scripts/test-routing.sh` and `node scripts/check-routing-rank.mjs` pass.

- [ ] **T1 — Rewrite descriptions and add Start here lines**
      Done means: `bash scripts/test-routing.sh` exits 0.
      Touches: `skills/*/SKILL.md`
      Detail: [T1](../plans/2026-12-21_lightweight-model-tuning.md#task-1)
- [ ] **T2 — Add the live three-run gate and refresh baselines**
      Done means: `bash evals/stress/run.sh --self-test` and `--check` exit 0.
      Touches: `evals/stress/`, `evals/README.md`, `docs/`
      Detail: [T2](../plans/2026-12-21_lightweight-model-tuning.md#task-2)
- [ ] **T3 — Run three live low-effort runs and close**
      Done means: `bash evals/stress/run.sh --live-gate <run1> <run2> <run3>` exits 0.
      Touches: `evals/stress/RESULTS.md`, `docs/`, `README.md`, `CHANGELOG.md`
      Detail: [T3](../plans/2026-12-21_lightweight-model-tuning.md#task-3)

## Checkpoint — after T3
`bash scripts/test.sh` exits 0 with seven pass lines and the live gate passes.
