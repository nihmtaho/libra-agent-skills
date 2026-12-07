---
title: A release is one version in every published place
updated: 2026-12-07
---
# release gate: npm, plugin manifest, tag and GitHub release must match

## Problem

The release skill checks the git tag and the GitHub release, but never npm or
the Claude plugin manifest. `0.3.0` and `0.3.1` spent time with npm, the tag and
the GitHub release on different versions; `0.3.1` also left
`.claude-plugin/plugin.json` at `0.3.0`, so Claude kept offering the old plugin.
A version recorded as done in `docs/PROJECT.md` while a published place lags
makes the next session trust a false state.

## Use cases

1. A human releases a version: the skill publishes to npm or waits for the human,
   then checks every published place.
2. npm is published manually: the skill waits and reruns the gate instead of
   calling the release done.
3. A mismatch is found: the version is not recorded as done, and the missing
   place is named in one line.
4. Claude keeps showing the old plugin: the skill checks the plugin manifest and
   refuses the release until it moves.

## Rules

1. Every published place carries one version: `package.json`,
   `.claude-plugin/plugin.json`, the marketplace metadata, the npm package, the
   git tag `v<version>`, and the GitHub release `v<version>`.
2. The gate runs after the tag, the GitHub release and the npm publish. The
   commands live in each project's `docs/RELEASE.md`; the gate reference says
   how to run them.
3. A tag without npm, npm without a GitHub release, or a plugin manifest that
   lags is a half-release: report the missing place and do not record the
   version as done.
4. `docs/RELEASE.md` records the rules per project; the skill reads them and
   assumes no place of its own.
5. No automatic publish or marketplace refresh: the human may publish, and the
   skill verifies.

## Acceptance criteria

- [x] `libra-release` step 7 points to the gate, and the gate names every
      published place.
- [x] `docs/GIT.md` says a release is not done until every published place
      agrees.
- [x] `libra-release` eval case 4 refuses a release where npm still serves the
      old version.
- [x] `libra-release` eval case 5 refuses a release where the Claude plugin
      manifest still shows the old version.
- [x] `bash scripts/test.sh` exits 0 with six green lines.

## Out of scope

- No npm token, CI publish or automatic release workflow.
- No automatic Claude marketplace refresh or plugin update.
- No change to the tag or notes format, or to the version scheme.
- No script that calls npm and GitHub on every `test.sh` run: the gate is
  release-time and network-bound.

## Open questions

- None.
