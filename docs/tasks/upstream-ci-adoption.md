---
title: upstream-ci-adoption
updated: 2026-12-16
spec: ../specs/upstream-ci-adoption.md
plan: ../plans/2026-12-16_upstream-ci-adoption.md
---
# upstream-ci-adoption

Stopped at: in progress

## Checkpoint — after T1
`bash scripts/test.sh` exits 0 and prints the routing rank line with the rate
and the floor.

- [ ] **T1 — the rank-1 ratchet**
      Done means: `bash scripts/test.sh` exits 0 with seven pass lines, and
      the scorer's built-in flipped case proves a red run.
      Touches: `scripts/check-routing-rank.mjs`, `scripts/test.sh`
      Detail: [T1](../plans/2026-12-16_upstream-ci-adoption.md#task-1)
- [ ] **T2 — the macOS and smoke jobs**
      Done means: the workflow YAML parses and the PR shows `test`,
      `plugin-macos` and `smoke` green on a non-docs push.
      Touches: `.github/workflows/check.yml`
      Depends on: T1
      Detail: [T2](../plans/2026-12-16_upstream-ci-adoption.md#task-2)
- [ ] **T3 — the records**
      Done means: `bash scripts/check-docs.sh` passes on every written or
      edited document, with the merge-policy sentence, the CONSTRAINTS line,
      the changelog entries and the `docs/PROJECT.md` rows in place.
      Touches: `docs/GIT.md`, `docs/CONSTRAINTS.md`, `CHANGELOG.md`,
      `docs/PROJECT.md`
      Depends on: T1
      Detail: [T3](../plans/2026-12-16_upstream-ci-adoption.md#task-3)

## Checkpoint — after T3
`bash scripts/test.sh` prints seven pass lines, `bash scripts/check-docs.sh`
passes on every touched document, and the PR's three jobs are green.
