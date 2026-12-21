---
title: Full stress benchmark for quality conversion and runtime
updated: 2026-12-21
spec: ../specs/stress-benchmark.md
plan: ../plans/2026-12-21_stress-benchmark.md
---
# Full stress benchmark for quality conversion and runtime

Stopped at: not started

## Checkpoint — after T1
`bash evals/stress/run.sh --self-test` exits 0.

- [ ] **T1 — Share the router and build the stress corpus and runner**
      Done means: `bash evals/stress/run.sh --self-test` exits 0.
      Touches: `lib/`, `scripts/check-routing-rank.mjs`, `evals/stress/`
      Detail: [T1](../plans/2026-12-21_stress-benchmark.md#task-1)
- [ ] **T2 — Record the baseline, document and wire the self-test**
      Done means: `bash evals/stress/run.sh --check` exits 0.
      Touches: `evals/stress/`, `evals/run.sh`, `evals/README.md`, `docs/PROJECT.md`
      Detail: [T2](../plans/2026-12-21_stress-benchmark.md#task-2)
- [ ] **T3 — Run the full benchmark and close the record**
      Done means: `bash scripts/test.sh` exits 0 with seven pass lines.
      Touches: `docs/`, `README.md`, `CHANGELOG.md`, `evals/stress/`
      Detail: [T3](../plans/2026-12-21_stress-benchmark.md#task-3)

## Checkpoint — after T3
`bash scripts/test.sh` exits 0 with seven pass lines.
