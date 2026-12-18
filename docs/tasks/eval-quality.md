---
title: eval-quality
updated: 2026-12-18
spec: ../specs/eval-quality.md
plan: ../plans/2026-12-18_eval-quality.md
---
# eval-quality

Stopped at: not started

## Checkpoint — after T1
`bash scripts/test-routing.sh` exits 0 and `evals/README.md` states the
current counts from `evals/routing/cases.tsv`.

- [ ] **T1 — State the routing counts and the none answer**
      Done means: `bash scripts/test-routing.sh` exits 0, and a changed README count fails it.
      Touches: `evals/README.md`, `evals/routing/prompt.md`, `scripts/test-routing.sh`
      Detail: [T1](../plans/2026-12-18_eval-quality.md#task-1)
- [ ] **T2 — Anchor pinned rules at a punctuation boundary**
      Done means: `bash evals/self-test.sh` exits 0 with the softened-rule mutations red.
      Touches: `evals/run.sh`, `evals/self-test.sh`, `evals/README.md`
      Depends on: T1
      Detail: [T2](../plans/2026-12-18_eval-quality.md#task-2)
- [ ] **T3 — Ignore the tool directories and close the record**
      Done means: `bash scripts/test.sh` exits 0 with seven pass lines.
      Touches: `.gitignore`, `CHANGELOG.md`, `docs/PROJECT.md`, `docs/tasks/eval-quality.md`
      Depends on: T2
      Detail: [T3](../plans/2026-12-18_eval-quality.md#task-3)

## Checkpoint — after T3
`bash scripts/test.sh` exits 0 with the seven pass lines; the task file is
deleted and the feature row is done.
