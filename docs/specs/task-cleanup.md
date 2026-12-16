---
title: Closed features delete their task file and keep links true
updated: 2026-12-16
---
# Closed features delete their task file and keep links true

## Problem

A long feature with a spec, a plan and a task leaves its
`docs/tasks/<feature>.md` behind after merge or release: six `done` rows in this
repository still have a task file. When a task file is deleted, markdown links
to it in `docs/PROJECT.md` and `docs/plans/` break. `libra-ship` says to delete
the task but nothing checks the whole docs tree, so the next reader opens a
stale task or a dead link. The decision is recorded in
[ADR-0010](../adr/0010-closed-feature-deletes-its-task-file.md).

## Use cases

1. `libra-ship` closes a feature: the row becomes `done`, the task file is
   deleted, every markdown link to it in `docs/` becomes the note
   `task <slug> — done, file removed` (or `— dropped,` for a dropped row), and
   the plan stays as history.
2. A human or skill runs `check-docs.sh docs/PROJECT.md`: it fails when a
   closed row still links a task file, when a note's task file still exists, or
   when any markdown link in `docs/**/*.md` targets a missing
   `docs/tasks/...` file; checking any other file keeps the current per-file
   rules.
3. `libra-release` or `libra-project-status` meets a stale task or dead task
   link: it reports the check failure and names `libra-ship`, editing nothing.

## Structure

- `scripts/check-docs.sh` and the byte-identical
  `skills/libra-bootstrap-project/scripts/check-docs.sh` — add two cross-file
  rules, run only when a real `docs/PROJECT.md` is checked (a template is
  skipped): parse `## Features` rows, treat status `done` and `dropped` as
  closed, reject a task link in a closed row, reject a note whose
  `docs/tasks/<slug>.md` exists, and sweep every `docs/**/*.md` outside fences
  and code spans for markdown links resolving under `docs/tasks/` that do not
  exist. Reuse the existing prose and link extraction.
- `skills/libra-ship/SKILL.md` — step 3 and step 5 replace every link to the
  deleted task with the note; plan file stays; `## Write` names the replaced
  links instead of "no change to `docs/plans/`".
- `skills/libra-release/SKILL.md` — report the red check and stop/naming
  `libra-ship` without editing.
- `skills/libra-project-status/SKILL.md` — report the stale task or dead task
  link and name `libra-ship`; still writes nothing.
- `docs/specs/markdown-check.md` — document the two rules and add acceptance
  evidence.
- `scripts/test-check-docs.sh` — broken and clean fixtures for both rules.
- `docs/tasks/` — delete the six task files whose feature row is `done`.
- `docs/PROJECT.md`, `docs/plans/2026-11-25_plugin-distribution.md` — replace
  their task links with the note; leave prose and backticked mentions intact.

## Code style

- Bash and awk, one `FAIL <path>:<line>: <rule>` per problem, no dependency;
  imitate rule 7 (link resolution) and rule 9 (type dispatch) in
  `scripts/check-docs.sh`.
- Skill prose is imperative, one rule per line, five fixed headings; prose
  length is free and a table or fenced block over 20 lines moves to
  `references/`. Imitate `skills/libra-ship-and-release/SKILL.md`.
- Fixtures use `doc`, `expect_fail` and `expect_clean` in
  `scripts/test-check-docs.sh`.

## Test plan

- `bash scripts/test-check-docs.sh` — new broken fixtures fail with the rule
  named: a closed row linking an existing task, a note whose task file exists,
  and a missing task link in a plan, spec or ADR found while checking
  `docs/PROJECT.md`; clean fixtures: closed row with note and no task file,
  `in progress` row with task file, backticked task mention.
- `bash scripts/test.sh` — six green lines; the repo sweep in
  `test-check-docs.sh` passes only after the six stale tasks and their links
  are cleaned.
- failure path: deleting `docs/tasks/build-phase-skills.md` while leaving its
  link in `docs/PROJECT.md` must turn `test-check-docs.sh` red even when only
  `docs/PROJECT.md` is checked.

## Acceptance criteria

- [x] `bash scripts/test.sh` exits 0 and prints the six green lines.
- [x] `bash scripts/test-check-docs.sh` fails when a closed row links a task
  file, when a `task <slug> — done, file removed` note's task file exists, or
  when any doc under `docs/` links a missing task file and `docs/PROJECT.md` is
  checked.
- [x] A closed row with the note and no task file, an `in progress` row with its
  task file, and prose/backticked task mentions all pass.
- [x] `docs/tasks/` holds no file for a `done` row; `docs/PROJECT.md` and the
  plugin plan replace every removed task link with the note and keep every
  plan file.
- [x] `cmp -s scripts/check-docs.sh`
  `skills/libra-bootstrap-project/scripts/check-docs.sh` exits 0.
- [x] `libra-ship` names deletion, link replacement and the note; `libra-release`
  and `libra-project-status` name the report-only behavior and `libra-ship`.

## Out of scope

- No archive directory and no task history outside git.
- No plan deletion and no rewrite of prose or backticked mentions that are not
  markdown links.
- No sweep of other broken links in documents that were never passed to the
  checker.
- No auto-fix in `libra-release` or `libra-project-status`.
- No new skill and no change to the skill contract.
