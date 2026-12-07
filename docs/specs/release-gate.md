---
title: A release is one version in four places
updated: 2026-12-07
---
# release gate: npm, tag and GitHub release must match

## Problem

The release skill checks the git tag and the GitHub release, but never npm.
`0.3.0` and `0.3.1` both spent time with npm, the tag and the GitHub release on
different versions, and the mismatch was found by hand. A version recorded as
done in `docs/PROJECT.md` while one of the three is missing makes the next
session trust a false state.

## Use cases

1. A human releases a version: the skill publishes to npm or waits for the human,
   then checks all four places.
2. npm is published manually: the skill waits and reruns the gate instead of
   calling the release done.
3. A mismatch is found: the version is not recorded as done, and the missing
   place is named in one line.

## Rules

1. Four places carry one version: `package.json`, the npm package, the git tag
   `v<version>`, and the GitHub release `v<version>`.
2. The gate runs after the tag, the GitHub release and the npm publish. The
   commands live in `skills/libra-release/references/release-gate.md`.
3. A tag without npm, or npm without a GitHub release, is a half-release:
   report the missing place and do not record the version as done.
4. `docs/GIT.md` records the rule for this repository; the skill carries it for
   every project.
5. No automatic publish: the human may publish, and the skill verifies.

## Acceptance criteria

- [x] `libra-release` step 7 points to the gate, and the gate names all four
      places.
- [x] `docs/GIT.md` says a release is not done until the four places agree.
- [x] `libra-release` eval case 4 refuses a release where npm still serves the
      old version.
- [x] `bash scripts/test.sh` exits 0 with six green lines.

## Out of scope

- No npm token, CI publish or automatic release workflow.
- No change to the tag or notes format, or to the version scheme.
- No script that calls npm and GitHub on every `test.sh` run: the gate is
  release-time and network-bound.

## Open questions

- None.
