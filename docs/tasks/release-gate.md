---
title: Release gate — npm, tag and GitHub release
updated: 2026-12-07
spec: ../specs/release-gate.md
---
# Release gate — npm, tag and GitHub release

Stopped at: done 2026-12-07; the skill change ships with the next release.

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

## Checkpoint — after T3

`bash scripts/test.sh` exits 0, and a release that is missing npm is named a
half-release by the skill, not recorded as done.
