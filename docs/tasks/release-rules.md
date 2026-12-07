---
title: libra-release reads the target project's release rules
updated: 2026-12-07
spec: ../specs/release-rules.md
---
# libra-release reads the target project's release rules

Stopped at: T3 done; the branch awaits review and merge

## Checkpoint — after T1
`bash scripts/check-docs.sh docs/RELEASE.md` exits 0, and every place
`docs/GIT.md` names today is still checkable from `docs/RELEASE.md`.

- [x] **T1 — the record: this repo's `docs/RELEASE.md`**
      Done means: `docs/RELEASE.md` holds the semver rule and all six places
      with their check commands, `docs/GIT.md` keeps a one-line pointer instead
      of repeating them, and `bash scripts/test.sh` stays green.
      Touches: `docs/RELEASE.md`, `docs/GIT.md`, `docs/PROJECT.md`,
      `scripts/test-check-docs.sh`
- [x] **T2 — the reader: the skill goes generic**
      Done means: `bash scripts/test.sh` exits 0 with six green lines, the
      skill reads scheme and places from `docs/RELEASE.md`, and the eval file
      has the two reworded cases plus the no-file, refusal and
      tag-and-release-only cases.
      Touches: `skills/libra-release/SKILL.md`,
      `skills/libra-release/references/release-rules.md`,
      `skills/libra-release/references/release-gate.md`,
      `skills/libra-release/templates/release-notes.md`,
      `evals/skills/libra-release/evals.json`,
      `evals/skills/fixtures.sh`, `evals/run.sh`
      Depends on: T1
- [x] **T3 — the paper trail**
      Done means: `CHANGELOG.md` has the `Unreleased` line, the specs that now
      disagree point at the rules file, and the git-workflow contract gap is
      recorded as one finding line.
      Touches: `CHANGELOG.md`, `docs/specs/release-gate.md`,
      `docs/specs/release-skill.md`, `docs/plans/2026-11-21-field-test.md`
      Depends on: T2

## Checkpoint — after T3
`bash scripts/test.sh` exits 0 with six green lines, and
`bash scripts/check-docs.sh docs/tasks/release-rules.md` exits 0.
