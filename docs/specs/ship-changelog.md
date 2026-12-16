---
title: ship-changelog
updated: 2026-12-16
---
# ship-changelog

## Problem
A change merged through `libra-ship` leaves `docs/PROJECT.md` true but no note
outside git history. Whoever opens `CHANGELOG.md` between releases finds the
`## [Unreleased]` section empty or stale, because nothing writes it until
`libra-release` cuts a version — and a project that never cuts a release has no
history document at all.

## Use cases
1. A reviewed PR merges; the merge itself carries one new line under
   `## [Unreleased]` in the target project's `CHANGELOG.md`.
2. The target project has no `CHANGELOG.md`; the ship run creates a Keep a
   Changelog file (title, one-line intro, `## [Unreleased]`) on the feature
   branch, and the merge lands it.
3. The change lands by a local merge with no GitHub PR; the entry is still
   written before the merge, from the commit titles.

## Structure
- `skills/libra-ship/SKILL.md` — step 3 (make the docs true) gains the changelog
  entry, written on the feature branch so the merge carries it and no second
  commit touches the default branch; the `## Write` section names `CHANGELOG.md`.
  One line per merge, grouped under `Added` / `Changed` / `Fixed` from the commit
  type (`feat:` → Added, `fix:` → Fixed, anything else → Changed). Missing file:
  create it first. A project that commits directly on the default branch gets
  the entry as part of the same docs commit there.
- `evals/skills/libra-ship/evals.json` — the merge case (id 1) gains the
  expectation, and one new case covers the missing `CHANGELOG.md`.
- `docs/PROJECT.md` — the feature row.

## Code style
- Imitate `skills/libra-ship/SKILL.md`: ≤80 lines, the five fixed sections, the
  "no X: say so in one line" pattern; evals imitate the existing three cases.

## Test plan
- `bash scripts/check.sh` — the edited skill still meets the contract, 80 lines.
- `bash evals/skills/run.sh libra-ship 1` and the new case — the entry
  expectation grades.
- failure path: a run that lands the change with no `## [Unreleased]` entry, or
  that demands a second commit on the default branch to carry it, fails the new
  expectation.
- `bash scripts/test.sh` — exit 0, six pass lines.

## Acceptance criteria
- [ ] `grep -c 'Unreleased' skills/libra-ship/SKILL.md` ≥ 1 and
      `bash scripts/check.sh` passes on the edited skill.
- [ ] The new eval case builds and grades: a reply adding the entry (creating
      `CHANGELOG.md` when missing, before the merge) passes; one omitting it
      fails.
- [ ] `bash scripts/test.sh` exits 0 with the six pass lines.

## Out of scope
- No version bump, tag or `## [version] - date` section: `libra-release` keeps
  converting `Unreleased` into a release section, unchanged.
- No extra history file under `docs/`: the plan file already stays as history.
- No entry for dropped work: nothing landed, nothing to record.
