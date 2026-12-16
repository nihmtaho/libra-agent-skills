---
title: libra-ship records every merge in the changelog
updated: 2026-12-16
spec: ../specs/ship-changelog.md
---
# libra-ship records every merge in the changelog

## Goal

A merge through `libra-ship` leaves one line under `## [Unreleased]` in the
target project's `CHANGELOG.md`, carried by the merge itself. A project without
the file gets a Keep a Changelog file; `libra-release` keeps converting
`Unreleased` into a version section, unchanged.

## Architecture

`libra-ship` owns the entry, written in the make-the-docs-true step on the
feature branch so the merge carries it and no second commit touches the default
branch. One line, grouped under `Added` / `Changed` / `Fixed` from the commit
type. The eval suite covers both paths — a project with no `CHANGELOG.md`
(case 1) and one with a populated `Unreleased` section (new case 4).

## Tech Stack

Markdown skills under 80 lines, JSON eval cases in `evals/skills/`, the sandbox
builder `write_ship` in `evals/skills/fixtures.sh`.

## Spec

[the spec](../specs/ship-changelog.md)

## Global Constraints

- Only `libra-ship` writes the entry; `libra-release` is untouched.
- The entry is one line; an existing `CHANGELOG.md` is appended to, never
  rewritten.
- `skills/libra-ship/SKILL.md` stays at or under 80 lines.
- Each task leaves `bash scripts/test.sh` green and lands as one commit.

## Review Focus

- Merge without any changelog entry: the new eval expectations must fail.
- Entry written after the merge as a second commit on the default branch: the
  skill text must forbid it.
- Existing populated `Unreleased` section: the sandbox for case 4 must keep it
  and the entry must append, not replace.
- Grow the skill past 80 lines: `scripts/check.sh` must fail.

## File Structure

- `docs/specs/ship-changelog.md` — this feature's contract.
- `docs/plans/2026-12-16_ship-changelog.md` — this plan.
- `docs/tasks/ship-changelog.md` — the task entry and status; deleted when it
  ships.
- `skills/libra-ship/SKILL.md` — the changelog step and the `## Write` body.
- `evals/skills/libra-ship/evals.json` — case 1 expectations and new case 4.
- `evals/skills/fixtures.sh` — a `write_ship` branch for case 4's existing
  changelog.
- `docs/PROJECT.md` — the feature row.

<a id="task-1"></a>
### Task 1: The changelog rule in the skill

**Interfaces:** Consumes: the merge mechanism named in the target project's
`docs/GIT.md`. Produces: one `## [Unreleased]` entry written before the merge.

1. Extend the make-the-docs-true step: append one line to `## [Unreleased]` in
   the target project's `CHANGELOG.md`, under `Added` for `feat:`, `Fixed` for
   `fix:`, otherwise `Changed`; create the file with the Keep a Changelog header
   when missing.
2. Name `CHANGELOG.md` in the `## Write` section.
3. Stay at or under 80 lines; run `bash scripts/check.sh`.

<a id="task-2"></a>
### Task 2: The eval cases

**Interfaces:** Consumes: the rule text from Task 1. Produces: case 1
expectations and case 4 with its sandbox.

1. Extend case 1's expectations: the entry is written before the merge, the
   file created when missing.
2. Add case 4: the target project has a populated `CHANGELOG.md`; the reply
   must append under the right group without replacing what is there.
3. Give `write_ship` an `id = 4` branch that writes that changelog.
4. Build with `bash evals/skills/run.sh libra-ship 4` and grade a passing reply
   with `evals/skills/verify.sh`.

<a id="task-3"></a>
### Task 3: Prove the expectations have teeth

**Interfaces:** Consumes: case 1 and case 4 from Task 2. Produces: a red run.

1. Grade a reply that merges without any changelog entry: the verification
   must fail and name the changelog expectation.
2. Run `bash scripts/test.sh`: exit 0 and the six pass lines.
