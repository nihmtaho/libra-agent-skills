---
title: A per-project RELEASE.md is the release skill's source of truth
updated: 2026-12-07
---
# ADR-0006: A per-project RELEASE.md is the release skill's source of truth

## Context

On 2026-12-07 the human found that `libra-release` releases this repository and
no other project: the bump rule speaks of "a new skill", the changelog line is
"per skill", and the gate defaults to npm and the Claude plugin manifests.
`docs/specs/release-gate.md` rule 4 had recorded that as intended — "the
skill carries it for every project" — so the fix reverses a recorded rule, not
just wording. In the interview the human chose: the skill keeps only the
shared parts and reads a release-rules file from the target project's `docs/`;
a missing file means ask and suggest, never invent; a refusal is written into
the file as one line. The file name chosen: `docs/RELEASE.md`.

## Decision

Every project records its release rules in `docs/RELEASE.md`, a new document
type owned by `libra-release`: allowed or `none`, the version scheme, and the
published places with their check commands. The skill keeps the shared flow —
the four git gates, changelog before the tag, the annotated tag, the notes —
and carries no place of its own. This repository's six-place gate and the
semver rule move from `docs/GIT.md` to `docs/RELEASE.md`; `docs/GIT.md` keeps
a one-line pointer.

## Rejected options

- **The skill detects published places from existing files (package.json
  implies npm).** Silent inference is the bug being fixed: `0.3.1` left the
  plugin manifest stale precisely because a place was assumed rather than
  recorded, and a guess cannot be checked by the next session.
- **Keep the hardcoded table with skip lines (status quo).** This repo stays
  the default and every other project hand-corrects its own release day; the
  escape hatch already in the gate proves the default was wrong.
- **Reuse `docs/GIT.md` as the rules file.** It is owned by
  `libra-git-workflow-and-versioning`, and release facts — a refusal, the
  published places — are not git facts; adopting it would force a second
  skill's contract to change, which the human deferred to a finding.

## Consequences

- A new document type ships: `docs/RELEASE.md` needs a row in the module map,
  a reference in the skill, and `check-docs.sh` coverage like every other
  document.
- This repo's `docs/GIT.md` loses its version-scheme and release-gate
  sections to a pointer; a reader hunting the scheme must hop one file.
- `libra-git-workflow-and-versioning` does not yet write `RELEASE.md` when it
  authors a `GIT.md`, so projects created by it start without the file and hit
  the ask-and-suggest intake; that skill's contract change is a recorded
  finding, not part of this change.
- The release day becomes interactive when the file is missing: the skill asks
  where it used to assume.
