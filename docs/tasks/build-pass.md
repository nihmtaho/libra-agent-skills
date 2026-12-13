---
title: The Build pass closes and proves itself
updated: 2026-12-13
spec: ../specs/build-pass.md
plan: ../plans/2026-12-13_build-pass.md
---
# The Build pass closes and proves itself

Stopped at: T4 done; T5 not started

## Checkpoint — after T1

`bash scripts/test.sh` prints the six green lines, and `bash evals/run.sh` proves
every routing row resolves and every skill appears once.

- [x] **T1 — Make the routing menu true and covered**
      Done means: `bash scripts/test.sh` exits 0 and `evals/run.sh` fails when a
      routing row loses its `libra-` prefix
      Touches: `skills/libra-start/references/routing.md`,
      `evals/routing/cases.tsv`, `scripts/test-routing.sh`, `evals/run.sh`,
      `evals/self-test.sh`
      Detail: [T1](../plans/2026-12-13_build-pass.md#task-1)
- [x] **T2 — Close the Build pass**
      Done means: `evals/run.sh` asserts `libra-verify-work`,
      `libra-change-review`, `libra-ship` and `PASS <sha>` in `libra-build`
      Touches: `skills/libra-build/SKILL.md`,
      `evals/skills/libra-build/evals.json`, `evals/run.sh`
      Depends on: T1
      Detail: [T2](../plans/2026-12-13_build-pass.md#task-2)
- [x] **T3 — Leave evidence in the four disciplines**
      Done means: `evals/run.sh` asserts the red line, the slice commit and tick,
      the `Touches:` quote and the parent-commit guard
      Touches: `skills/libra-test-driven-development/SKILL.md`,
      `skills/libra-incremental-implementation/SKILL.md`,
      `skills/libra-subagent-driven-development/SKILL.md`,
      `skills/libra-root-cause/SKILL.md`, `evals/run.sh`
      Depends on: T2
      Detail: [T3](../plans/2026-12-13_build-pass.md#task-3)
- [x] **T4 — Add the security and migration lenses**
      Done means: `evals/run.sh` asserts authorization, secret, expand, backfill
      and contract
      Touches: `skills/libra-change-review/SKILL.md`,
      `skills/libra-incremental-implementation/SKILL.md`, `evals/run.sh`
      Depends on: T3
      Detail: [T4](../plans/2026-12-13_build-pass.md#task-4)
- [ ] **T5 — Record and close**
      Done means: `bash scripts/test.sh` exits 0, the feature row is `done`, and
      `docs/tasks/build-pass.md` is gone
      Touches: `CHANGELOG.md`, `docs/PROJECT.md`, `docs/specs/build-pass.md`,
      `docs/tasks/build-pass.md`
      Depends on: T4
      Detail: [T5](../plans/2026-12-13_build-pass.md#task-5)
