---
title: Skill names align with upstream - three renames, two merges, one split
updated: 2026-12-16
---
# ADR-0014: Skill names align with upstream - three renames, two merges, one split

## Context

The deep comparison of 2026-12-16 showed the set's names no longer match how the work is asked.
Review and verify are one question answered by two entries; ship and release are one corridor
walked in one pass; `libra-github` is CI with a policy habit attached; and the fork's verb-name
choice, recorded in the design doc's Option A table, was made before the set grew to 30 and
before the owner chose to adopt upstream's concrete layer.

## Decision

- `libra-plan-work` becomes `libra-planning-and-task-breakdown`; `libra-root-cause` becomes
  `libra-debugging-and-error-recovery`.
- `libra-ship` and `libra-release` merge into `libra-ship-and-release`; `libra-github` becomes
  `libra-ci-cd-and-automation`.
- `libra-change-review` and `libra-verify-work` merge into
  `libra-code-review-and-quality`, and its process half splits into `libra-pr-review`, which
  owns the merge gate: read-only, a fresh session or subagent, the verdict bound to the head
  sha. `libra-simplify-change` stays its own skill: its moment is a working change that must
  become simpler, not a verdict before a merge.
- The set becomes 29 skills; every registry, the README uninstall loop and `docs/PROJECT.md`
  follow; the Option A table in the design doc is superseded for these names.

## Rejected options

- **Keep the verb names.** Rejected: the routing already answers noun-phrase questions, and the
  divergence from upstream buys nothing now that ideas, not files, are what moves between the
  two sets.
- **Keep 30 and only add `libra-pr-review`.** Rejected: verify still fragments the one review
  question, and the corridor merge is left undone.
- **Merge `libra-simplify-change` into the review skill.** Rejected: its moment is a working
  change that must become simpler, or a bulk deletion, not a verdict before a merge; the
  routing row already answers it alone.
- **Add a 31st skill instead of merging.** Rejected: the contract count changes twice in two
  releases, and no request asks for the split that keeps.

## Consequences

- Per-skill installs that name the seven old names break on upgrade; the README uninstall loop
  and the `docs/PROJECT.md` note are the compatibility path, per the compatibility bar in
  `docs/CONSTRAINTS.md`.
- Routing rows, evals directories, adapters, the manifest and the plugin tests all move with
  the names; a missed one fails the suite.
- The design doc stays as history; this ADR supersedes its Option A row for these six names.
