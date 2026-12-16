---
title: A merge through libra-ship writes its own changelog line before the merge
updated: 2026-12-16
---
# ADR-0011: A merge through libra-ship writes its own changelog line before the merge

## Context

Nothing in the skill set writes a project's `CHANGELOG.md` between releases:
`libra-release` converts the `## [Unreleased]` section into a version section,
but whoever lands the change records nothing, so the section is empty or stale
until a release is cut, and a project that never releases has no history
document at all. `libra-ship` is already the skill that makes the docs true
right before the merge, on the feature branch.

## Decision

- `libra-ship` appends one line per merge under `## [Unreleased]` in the target
  project's `CHANGELOG.md`, grouped under `Added` for `feat:`, `Fixed` for
  `fix:`, otherwise `Changed`. Missing file: it creates the Keep a Changelog
  header and the section first.
- The line is written in the make-the-docs-true step, on the feature branch,
  so the merge itself carries it. A project that commits directly on the
  default branch gets the line in the same docs commit.
- `libra-release` is unchanged: it keeps converting `Unreleased` into a
  version section.

## Rejected options

- **Write the entry after the merge.** Rejected: it needs a second commit on
  the default branch, which branch protection forbids and the skill's own
  policy never bypasses.
- **A per-merge history file under `docs/`.** Rejected: a second location
  nobody reads; the plan file already stays as history.
- **Leave the changelog to `libra-release`.** Rejected: the section stays
  empty between releases, and a project that never cuts a release has no
  record at all.
- **One line per commit instead of per merge.** Rejected: a squashed merge
  makes the count arbitrary, and the section drowns in detail.

## Consequences

- `libra-ship` now writes outside `docs/`: the project root's `CHANGELOG.md`.
  `check-docs.sh` does not own that file, so a wrong grouping is caught only
  by the skill's evals, not by the checker.
- The line is only as good as the merge's commit titles; a vague squash title
  yields a vague line.
- A project whose changelog uses another shape still gets the line under
  `## [Unreleased]`; the skill does not restructure an existing file.
- `libra-ship` is near its 80-line limit: the rule must be worded tightly.
