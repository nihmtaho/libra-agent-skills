---
title: merged PR fixes
updated: 2026-12-23
spec: ../specs/merged-pr-fixes.md
---
# merged PR fixes

Stopped at: not started

## Checkpoint — after T1
- `bash scripts/test.sh` exits 0 with all seven pass lines.

- [ ] **T1 — align fixtures, gates, hooks and records with the merged PR contracts**
      Done means: `bash scripts/test.sh`, `bash evals/skills/run.sh --inventory`, `bash evals/stress/run.sh --check` and targeted reproduction checks pass.
      Touches: `evals/`, `scripts/`, `skills/`, `.githooks/`, `references/`, `docs/`, `CHANGELOG.md`
