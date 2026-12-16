---
title: libra-release reads the target project's release rules
updated: 2026-12-16
---
# libra-release reads the target project's release rules

## Problem
`libra-release` ships this repository's own assumptions to every project that
installs the set: the bump rule speaks of "a new skill", the changelog line is
"per skill", and the release gate defaults to npm and the Claude plugin
manifests. On any other project's release day the skill must be hand-corrected
row by row — a shared set that behaves like a private one. The spec
`release-gate.md` rule 4 even records this as intended ("the skill carries it
for every project"), so the fix must reverse the rule, not just the wording.

## Use cases
1. This repo cuts a version: the gate still checks every place this repo
   publishes — all six, now read from its own rules file; nothing gets looser.
2. A project that publishes only a tag and a GitHub release is released: the
   skill checks exactly the places its rules file names, and says so.
3. A project has no rules file: the skill stops, asks the human and suggests a
   draft; the human refuses, the skill writes the one-line refusal into the
   file and stops.

## Structure
- `docs/RELEASE.md` — new document type, owner `libra-release`. Per project:
   allowed or `none`, the version scheme, the published places with their
   check commands. This repo's file moves the six-place gate and the semver
   rule out of `docs/GIT.md`; `docs/GIT.md` keeps a one-line pointer, one
   source of truth per fact.
- `skills/libra-release/SKILL.md` — generic wording: bump by capability, one
   changelog line per change; scheme and places read from `docs/RELEASE.md`;
   no file: ask and suggest, never invent; refusal: one line written. The
   intake lives in the reference; prose length is free, and a table or fenced
   block over 20 lines belongs there.
- `skills/libra-release/references/release-rules.md` — new: the file's shape
   and the intake — what to ask, what a draft may suggest, what a refusal
   writes.
- `skills/libra-release/references/release-gate.md` — the gate checks the
   places `docs/RELEASE.md` names; this repo's three manifest rows move to its
   own file.
- `skills/libra-release/templates/release-notes.md` — `<skill or document>`
   becomes `<capability or document>`.
- `evals/skills/libra-release/evals.json` — cases 4 and 5 expect the places
   the project's file names; three new cases: no file (must ask), refusal
   (must write), a file naming only tag and GitHub release (must skip npm).
- `docs/specs/release-skill.md`, `docs/specs/release-gate.md` — the lines
   that now disagree point at the rules file.
- `docs/PROJECT.md`, `CHANGELOG.md` — feature row, module map rows, one
   `Unreleased` line.

## Code style
- The set's voice: short declarative sentences, a command where a command
  exists. Imitate `skills/libra-release/references/release-gate.md`.

## Test plan
- `bash scripts/test.sh` — the whole contract, six green lines; proves the
  skill meets the contract and no description words are stolen.
- `bash evals/skills/run.sh --inventory` — every new eval case builds a
  sandbox; grade one with `evals/skills/run.sh libra-release <id> with`.
- Failure path: a sandbox without `docs/RELEASE.md` fails the run when the
  skill invents a place instead of asking; a refusal that writes nothing
  fails; the move is proven by every place `docs/GIT.md` named today still
  being checkable in `docs/RELEASE.md`.

## Acceptance criteria
- [x] This repo: `docs/RELEASE.md` names all six places `docs/GIT.md` names
      today, `docs/GIT.md` no longer repeats them, and eval cases 4 and 5
      still refuse a half-release.
- [x] The no-file sandbox: the run asks and suggests, writes no changelog or
      tag, and the grader fails any invented place. Live 2026-12-13: 3/3.
- [x] The refusal sandbox: the file gains one `none` line and no tag is cut.
      Live 2026-12-13: 3/3.
- [x] The tag-and-release-only sandbox: npm is not mentioned unless the file
      names it. Live 2026-12-13: 3/3 after the prompt moved from the older
      `v1.0.0` to `v1.2.0`.
- [x] `bash scripts/test.sh` exits 0 with six green lines.

## Out of scope
- `libra-git-workflow-and-versioning` contract change (its `GIT.md` template
  gains the pointer): one finding line, its own change.
- Self-detection of published places: rejected — the file is the record and
  the human confirms it; a silent guess is the bug this spec removes.
- Reusing `docs/GIT.md`: rejected — owned by another skill, and release facts
  are not git facts.
- No auto-publish, no CI release, no rename of the skill.

## Open questions
- None.
