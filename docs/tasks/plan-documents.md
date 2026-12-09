---
title: Plan documents linked from the task file
updated: 2026-12-09
spec: ../specs/plan-documents.md
plan: ../plans/2026-12-08_plan-documents.md
---
# Plan documents linked from the task file

Stopped at: all tasks done 2026-12-08; checker hardened after review; re-review next

## Checkpoint

`bash scripts/test.sh` exits 0 with six green lines, and every
`docs/plans/*.md` matches `YYYY-MM-DD_desc.md`.

- [x] **T1 — Existing plans obey the new name**
      Done means: `find docs/plans -name '*.md' | grep -vE '/[0-9]{4}-[0-9]{2}-[0-9]{2}_[a-z0-9-]+\.md$'`
      prints nothing; `git grep -nE '\]\([^)]*plans/[0-9]{4}-[0-9]{2}-[0-9]{2}-' -- docs`
      prints nothing; `bash scripts/test.sh` exits 0.
      Touches: `docs/plans/2026-11-15_libra-agent-skills-plan.md`,
      `docs/plans/2026-11-15_next-phases-plan.md`,
      `docs/plans/2026-11-21_field-test.md`,
      `docs/plans/2026-11-25_plugin-distribution.md`, `docs/PROJECT.md`,
      `docs/tasks/plugin-distribution.md`, `docs/ideas/plugin-distribution.md`
      Depends on: none
      Detail: [T1](../plans/2026-12-08_plan-documents.md#task-1)

- [x] **T2 — The checker knows a plan and a closed task**
      Done means: `bash scripts/test-check-docs.sh` prints `fixtures passed`; a
      plan with `spec:` that carries `Touches:`, and a task that carries a
      fenced step, each fail with the rule named; `bash evals/self-test.sh`
      exits 0.
      Touches: `scripts/check-docs.sh`,
      `skills/libra-bootstrap-project/scripts/check-docs.sh`,
      `scripts/test-check-docs.sh`
      Depends on: T1
      Detail: [T2](../plans/2026-12-08_plan-documents.md#task-2)

- [x] **T3 — A Detail anchor must exist**
      Done means: `bash scripts/test-check-docs.sh` prints `fixtures passed`; a
      `Detail: ...#task-2` with no `<a id="task-2">`, a duplicate anchor and an
      orphan anchor each fail with the rule named; `bash evals/self-test.sh`
      exits 0.
      Touches: `scripts/check-docs.sh`,
      `skills/libra-bootstrap-project/scripts/check-docs.sh`,
      `scripts/test-check-docs.sh`
      Depends on: T2
      Detail: [T3](../plans/2026-12-08_plan-documents.md#task-3)

- [x] **T4 — No skill globs docs/plans/**
      Done means: `bash scripts/check.sh` exits 0; a throwaway skill containing
      `docs/plans/*` makes the same command fail with the rule named; `bash
      evals/self-test.sh` exits 0.
      Touches: `scripts/check.sh`
      Depends on: T3
      Detail: [T4](../plans/2026-12-08_plan-documents.md#task-4)

- [x] **T5 — plan-work writes both; context reads the link**
      Done means: `bash scripts/check.sh` exits 0; the `Write` of
      `libra-plan-work` names the plan and both links, the `Read first` of
      `libra-context-engineering` names the task link as the only door, and
      `libra-start` allows `docs/plans/`; `bash scripts/test.sh` exits 0.
      Touches: `skills/libra-plan-work/SKILL.md`,
      `skills/libra-context-engineering/SKILL.md`, `skills/libra-start/SKILL.md`,
      `docs/PROJECT.md`
      Depends on: T1, T2, T3
      Detail: [T5](../plans/2026-12-08_plan-documents.md#task-5)

- [x] **T6 — build follows the link; ship keeps the plan**
      Done means: the `Read first` of `libra-build` follows `plan:` and
      `Detail:`, its `Stop` names a missing link, and `libra-ship` deletes the
      task file but not the plan; `bash scripts/check.sh` and `bash
      scripts/test.sh` exit 0.
      Touches: `skills/libra-build/SKILL.md`, `skills/libra-ship/SKILL.md`
      Depends on: T5
      Detail: [T6](../plans/2026-12-08_plan-documents.md#task-6)

- [x] **T7 — The decoy case proves the right plan**
      Done means: `bash evals/behavior/run.sh plan-link-decoy --self-test`
      prints `self-test passed`; the fixture grades red, the fix grades green,
      and the wrong answer using the decoy's value grades red.
      Touches: `evals/behavior/cases/plan-link-decoy/prompt.md`,
      `evals/behavior/cases/plan-link-decoy/expect.sh`,
      `evals/behavior/cases/plan-link-decoy/fixture/`,
      `evals/behavior/cases/plan-link-decoy/fix/`,
      `evals/behavior/cases/plan-link-decoy/wrong/`
      Depends on: T6
      Detail: [T7](../plans/2026-12-08_plan-documents.md#task-7)

## Checkpoint — after T7

`bash scripts/test.sh` exits 0 with six green lines; `bash
evals/behavior/run.sh plan-link-decoy --self-test` prints `self-test passed`;
a task with no `plan:` stops `libra-build` and names `libra-plan-work` instead
of searching `docs/plans/`.
