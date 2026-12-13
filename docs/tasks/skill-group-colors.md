---
title: Skill group colours
updated: 2026-12-13
spec: ../specs/skill-group-colors.md
---
# Skill group colours
Stopped at: done 2026-12-13
## Checkpoint
`bash scripts/test.sh` exits 0, every skill's H1 and description opens with its
group's marker, and `scripts/check.sh` fails when one of them is removed.
- [x] **T1 — the colour map**
      Done means: `lib/groups.mjs` exports `GROUP_COLOR` with one marker for
      each of the six groups `GROUP_OF` uses.
      Touches: `lib/groups.mjs`
      Depends on: none
- [x] **T2 — the marker on every skill**
      Done means: all 30 `SKILL.md` files open with `# <marker> <name>` and a
      description that starts with the same marker; no other line changes.
      Touches: `skills/*/SKILL.md`
      Depends on: T1
- [x] **T3 — the checker holds the map**
      Done means: `bash scripts/check.sh` prints one FAIL per skill whose H1 or
      description marker disagrees with `GROUP_COLOR[GROUP_OF[id]]`; it is green
      on the current tree and in the fixture tree `test-check-docs.sh` builds.
      Touches: `scripts/check.sh`
      Depends on: T1, T2
- [x] **T4 — the record**
      Done means: the six README group headings carry the marker, `PROJECT.md`
      has the feature row and the map line, and `CHANGELOG.md` has one Added
      line.
      Touches: `README.md`, `docs/PROJECT.md`, `CHANGELOG.md`
      Depends on: T1
