---
title: Clean task files when a feature closes
updated: 2026-12-16
spec: ../specs/task-cleanup.md
---
# Clean task files when a feature closes

## Goal

A merged feature leaves no stale task file and no dead task link behind.
`libra-ship` deletes the task and writes a fixed note where each link stood,
`check-docs.sh` protects the whole docs tree, and release/status report only.

## Architecture

`libra-ship` owns the deletion and the link replacement. The checker adds one
cross-file pass when a real `docs/PROJECT.md` is checked: it reads the Features
table for closed rows and scans every `docs/**/*.md` for markdown links under
`docs/tasks/` that do not resolve. Every other invocation keeps the existing
per-file rules. The repo cleanup is separate so the suite stays green before the
rules land.

## Tech Stack

Markdown skills under 80 lines, bash and awk in `scripts/check-docs.sh`, the
existing fixture helpers in `scripts/test-check-docs.sh`.

## Spec

[the spec](../specs/task-cleanup.md)

## Global Constraints

- Only `libra-ship` deletes a task file or replaces a task link.
- `libra-release` and `libra-project-status` report the failure and name
  `libra-ship`; neither edits docs state.
- The two copies of `check-docs.sh` stay byte-identical.
- `libra-release` stays at 80 lines by replacing words.
- Each task leaves `bash scripts/test.sh` green and lands as one commit.

## Review Focus

- Remove the note from a closed row and leave its task file present: the
  checker must still fail on the closed row's task link or note.
- Delete a task file and leave a markdown link in a plan, spec or ADR while
  checking `docs/PROJECT.md`: the sweep must fail with the file and line.
- Change a link to a backticked mention in a plan: the sweep must stay green.
- Add a cleanup step to `libra-release` or `libra-project-status`: the eval
  assertion must fail.
- Grow `libra-release` past 80 lines: `scripts/check.sh` must fail.

## File Structure

- `docs/adr/0010-closed-feature-deletes-its-task-file.md` — the decision.
- `docs/specs/task-cleanup.md` — this feature's contract.
- `docs/plans/2026-12-16_task-cleanup.md` — this plan.
- `docs/tasks/task-cleanup.md` — the task entry and status; deleted when it ships.
- `docs/tasks/*.md` — the six stale task files deleted.
- `docs/PROJECT.md`, `docs/plans/2026-11-25_plugin-distribution.md` — task
  links replaced by the note.
- `scripts/check-docs.sh`,
  `skills/libra-bootstrap-project/scripts/check-docs.sh` — the cross-file rules.
- `scripts/test-check-docs.sh` — fixtures for both rules.
- `docs/specs/markdown-check.md` — the documented rules.
- `skills/libra-ship/SKILL.md` — deletion, link note, Write body.
- `skills/libra-release/SKILL.md` — report-only line within the line cap.
- `skills/libra-project-status/SKILL.md` — report-only line.
- `evals/run.sh`, `evals/skills/libra-ship/evals.json`,
  `evals/skills/libra-release/evals.json`,
  `evals/skills/libra-project-status/evals.json` — the new rule assertions.

<a id="task-1"></a>
### Task 1: Clean the stale task files and task links

**Interfaces:** Consumes: the six `done` rows in `docs/PROJECT.md` and the
plugin plan that link task files. Produces: no task file for a closed row and
no markdown link to a task in the cleaned rows.

1. Delete the six task files in `docs/tasks/` whose feature row is `done`:
   `build-phase-skills.md`, `define-funnel.md`, `git-hooks.md`,
   `libra-prefixed-skill-names.md`, `plugin-distribution.md` and
   `release-gate.md`.
2. In each of those `docs/PROJECT.md` rows, replace `[task](tasks/<slug>.md)`
   with `task <slug> — done, file removed`, keeping the surrounding separators.
3. In `docs/plans/2026-11-25_plugin-distribution.md`, replace the link on the
   `Tasks:` line with `task plugin-distribution — done, file removed`; leave
   other prose and backticked task paths untouched.
4. Run `bash scripts/test.sh` and keep all six lines green.

<a id="task-2"></a>
### Task 2: Add the cross-file task rules to the checker

**Interfaces:** Consumes: the Features table in `docs/PROJECT.md` and markdown
links in every `docs/**/*.md`. Produces: two new FAIL rules in both checker
copies, documented fixtures and an updated `markdown-check.md` rule table.

1. In `scripts/check-docs.sh`, when `type=project` and the file is a real
   `docs/PROJECT.md` (not a template), locate the docs root and parse Features
   table rows. Treat status `done` and `dropped` as closed.
2. Fail a closed row whose Docs cell contains a markdown link resolving under
   `docs/tasks/`; fail any note matching `task <slug> — (done|dropped), file
   removed` in `docs/` whose `docs/tasks/<slug>.md` exists. Name the rule and
   line.
3. Sweep every `docs/**/*.md` for markdown links outside fences and code spans
   that resolve under `docs/tasks/` to a missing file; report each with its
   own file and line. Leave non-task links and backticked mentions alone.
4. Copy the checker byte-identically into
   `skills/libra-bootstrap-project/scripts/check-docs.sh`.
5. Add fixtures to `scripts/test-check-docs.sh`: broken closed-row task link,
   broken note with task file, missing task link in a plan/spec/ADR caught
   from `docs/PROJECT.md`; clean closed row note without task file, clean
   `in progress` row with task, clean backticked mention.
6. Document the two rules and an acceptance line in
   `docs/specs/markdown-check.md`; run `bash scripts/test.sh`.

<a id="task-3"></a>
### Task 3: Make libra-ship replace links with the note

**Interfaces:** Consumes: the closed-row and link rules from Task 2.
Produces: `libra-ship` step 3, step 5 and Write body describe deletion plus the
note, and an eval assertion proves it.

1. In `skills/libra-ship/SKILL.md` step 3, say the task file is deleted, every
   markdown link to it in `docs/` becomes `task <slug> — done, file removed`,
   and the plan stays as history.
2. In step 5, apply the same cleanup with `dropped` for an abandoned change.
3. In `## Write`, replace "no change to `docs/plans/`" with the deleted task,
   the updated `docs/PROJECT.md` row and the replaced task links; stay under
   80 lines.
4. Add contract assertions to `evals/run.sh` for the note format, deleted task
   and kept plan; update `evals/skills/libra-ship/evals.json` expectation from
   "task file updated" to deleted with the note.
5. Run `bash scripts/test.sh`.

<a id="task-4"></a>
### Task 4: Make release and project-status report only

**Interfaces:** Consumes: the checker rules and `libra-ship` as the only
writer. Produces: report-only rules in both skills and eval assertions.

1. In `skills/libra-project-status/SKILL.md`, add a step that reports a closed
   row with a task file or a dead task link and names `libra-ship`; keep
   `## Write` as `none`.
2. In `skills/libra-release/SKILL.md`, add the same report-only stop rule,
   replacing existing words to stay within 80 lines.
3. Add contract assertions to `evals/run.sh` that both skills name
   `libra-ship` and do not clean; update their `evals.json` expectations.
4. Run `bash scripts/test.sh` and confirm all six green lines.
