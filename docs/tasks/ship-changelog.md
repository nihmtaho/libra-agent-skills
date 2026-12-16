---
title: libra-ship records every merge in the changelog
updated: 2026-12-16
spec: ../specs/ship-changelog.md
plan: ../plans/2026-12-16_ship-changelog.md
---
# libra-ship records every merge in the changelog

Stopped at: all tasks done; awaiting review and ship

## Checkpoint — after T1
`bash scripts/check.sh` exits 0 with the changelog step in
`skills/libra-ship/SKILL.md` and the file at or under 80 lines.

- [x] **T1 — The changelog rule in the skill**
      Done means: `bash scripts/check.sh` exits 0 and
      `grep -c 'Unreleased' skills/libra-ship/SKILL.md` is at least 1.
      Touches: `skills/libra-ship/SKILL.md`
      Detail: [T1](../plans/2026-12-16_ship-changelog.md#task-1)
- [x] **T2 — The eval cases**
      Done means: `bash evals/skills/run.sh libra-ship 4` builds a sandbox
      whose `CHANGELOG.md` has a populated `## [Unreleased]`, and
      `evals/skills/verify.sh` passes a reply that appends the entry.
      Touches: `evals/skills/libra-ship/evals.json`, `evals/skills/fixtures.sh`
      Depends on: T1
      Detail: [T2](../plans/2026-12-16_ship-changelog.md#task-2)
- [x] **T3 — Prove the expectations have teeth**
      Done means: a reply that merges with no changelog entry fails
      `evals/skills/verify.sh` naming the changelog expectation, and
      `bash scripts/test.sh` exits 0 with the six pass lines.
      Touches: `evals/skills/libra-ship/evals.json`
      Depends on: T2
      Detail: [T3](../plans/2026-12-16_ship-changelog.md#task-3)

## Checkpoint — after T3
`bash scripts/test.sh` exits 0 with the six pass lines, and the red run from T3
is quoted in the reply.
