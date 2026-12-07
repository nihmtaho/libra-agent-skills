---
title: Release gate — npm, tag and GitHub release
updated: 2026-12-07
spec: ../specs/release-gate.md
---
# Release gate — npm, tag and GitHub release

Stopped at: done 2026-12-07; T4 adds the Claude manifest, ships with 0.3.2.

## Checkpoint

`bash scripts/test.sh` exits 0, and `libra-release` keeps its five sections and
stays at 80 lines or fewer.

- [x] **T1 — the skill carries the gate**
      Done means: step 7 points to `references/release-gate.md`; the reference
      lists `package.json`, npm, the tag and the GitHub release; the Write and
      Stop sections mention npm.
      Touches: `skills/libra-release/SKILL.md`,
      `skills/libra-release/references/release-gate.md`
      Depends on: none

      Done 2026-12-07: step 7 names npm, the remote tag and `gh release view`;
      the reference has the four-place table; the Stop names a failed gate.

- [x] **T2 — the project records the rule**
      Done means: `docs/GIT.md` says a release is one version in four places,
      and `docs/PROJECT.md` has a done row for this rule.
      Touches: `docs/GIT.md`, `docs/PROJECT.md`
      Depends on: T1

      Done 2026-12-07: `docs/GIT.md` has the four-place rule and
      `docs/PROJECT.md` has the done row.

- [x] **T3 — the eval proves a half-release fails**
      Done means: `libra-release` eval case 4 refuses a release while npm still
      serves the old version; `bash scripts/test.sh` is green.
      Touches: `evals/skills/libra-release/evals.json`
      Depends on: T1, T2

      Done 2026-12-07: eval case 4 refuses a release while npm serves the old
      version; `bash scripts/test.sh` printed six green lines.

- [x] **T4 — the Claude manifest is a version place**
      Done means: `.claude-plugin/plugin.json` and the marketplace metadata are
      in the gate; eval case 5 refuses a release while Claude shows an older
      version.
      Touches: `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`,
      `skills/libra-release/references/release-gate.md`, `docs/GIT.md`,
      `evals/skills/libra-release/evals.json`
      Depends on: T1

      Done 2026-12-07: both manifests are `0.3.2`, the gate lists them, and eval
      case 5 refuses a release while Claude shows `0.3.0`.

## Checkpoint — after T4

`bash scripts/test.sh` exits 0, and a release that is missing npm or has a stale
Claude plugin manifest is named a half-release by the skill, not recorded as
done.
