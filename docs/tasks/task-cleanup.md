---
title: Clean task files and task links when a feature closes
updated: 2026-12-16
spec: ../specs/task-cleanup.md
plan: ../plans/2026-12-16_task-cleanup.md
---
# Clean task files and task links when a feature closes

Stopped at: all tasks verified; ready for review

## Checkpoint — after T1

`bash scripts/test.sh` exits 0 with six green lines, `docs/tasks/` holds no
file for a `done` row, and no closed row or plan links a deleted task.

## Checkpoint — after T4

`bash scripts/test.sh` exits 0 with six green lines; `test-check-docs.sh`
contains the broken and clean fixtures for both rules, and `libra-ship`,
`libra-release` and `libra-project-status` report the new lifecycle.

- [x] **T1 — Clean the stale task files and task links**
      Done means: `ls docs/tasks/*.md` prints no file for a `done` row and
      no closed row or plan links a deleted task.
      Touches: `docs/tasks/`, `docs/PROJECT.md`, `docs/plans/2026-11-25_plugin-distribution.md`
      Detail: [T1](../plans/2026-12-16_task-cleanup.md#task-1)
- [x] **T2 — Add the cross-file task rules to the checker**
      Done means: `bash scripts/test-check-docs.sh` prints `fixtures passed`
      with red fixtures for a closed row linking a task, a note whose task
      exists, and a missing task link found from `docs/PROJECT.md`.
      Touches: `scripts/check-docs.sh`, `skills/libra-bootstrap-project/scripts/check-docs.sh`, `scripts/test-check-docs.sh`, `docs/specs/markdown-check.md`
      Depends on: T1
      Detail: [T2](../plans/2026-12-16_task-cleanup.md#task-2)
- [x] **T3 — Make libra-ship replace task links with the note**
      Done means: `evals/run.sh` asserts the note format and kept plan, and
      `bash scripts/test.sh` exits 0.
      Touches: `skills/libra-ship/SKILL.md`, `evals/run.sh`, `evals/skills/libra-ship/evals.json`
      Depends on: T2
      Detail: [T3](../plans/2026-12-16_task-cleanup.md#task-3)
- [x] **T4 — Make release and project-status report only**
      Done means: `evals/run.sh` asserts both skills name `libra-ship` for a
      red task check, and `bash scripts/test.sh` exits 0 with six green lines.
      Touches: `skills/libra-release/SKILL.md`, `skills/libra-project-status/SKILL.md`, `evals/run.sh`, `evals/skills/libra-release/evals.json`, `evals/skills/libra-project-status/evals.json`
      Depends on: T3
      Detail: [T4](../plans/2026-12-16_task-cleanup.md#task-4)
