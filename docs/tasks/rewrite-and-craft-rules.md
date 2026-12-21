---
title: Rewrite request and remaining craft rules
updated: 2026-12-21
spec: ../specs/rewrite-and-craft-rules.md
plan: ../plans/2026-12-21_rewrite-and-craft-rules.md
---
# Rewrite request and remaining craft rules

Stopped at: not started

## Checkpoint — after T1
`bash scripts/test-routing.sh` exits 0 and `node scripts/check-routing-rank.mjs` passes.

- [ ] **T1 — Add libra-rewrite-request and its registries**
      Done means: `bash scripts/test-routing.sh` exits 0.
      Touches: `skills/libra-rewrite-request/`, `skills/libra-start/`, `evals/skills/fixtures.sh`, `evals/routing/`, `lib/`, `scripts/`, `README.md`, `package.json`
      Detail: [T1](../plans/2026-12-21_rewrite-and-craft-rules.md#task-1)
- [ ] **T2 — Add brainstorm, honest limits and own tools**
      Done means: `bash scripts/check.sh` exits 0.
      Touches: `references/`, `scripts/sync-shared-references.sh`, `skills/libra-idea-refine/`, `skills/libra-build/`, `skills/libra-frontend-ui-engineering/`
      Detail: [T2](../plans/2026-12-21_rewrite-and-craft-rules.md#task-2)
- [ ] **T3 — Add polish, open door and the build close loop**
      Done means: `bash scripts/check.sh` exits 0.
      Touches: `skills/libra-incremental-implementation/`, `skills/libra-bootstrap-project/`, `skills/libra-build/`
      Detail: [T3](../plans/2026-12-21_rewrite-and-craft-rules.md#task-3)
- [ ] **T4 — Pin rules, update records and close**
      Done means: `bash scripts/test.sh` exits 0 with the seven pass lines.
      Touches: `evals/`, `docs/`, `README.md`, `CHANGELOG.md`, `package.json`, `.claude-plugin/`
      Detail: [T4](../plans/2026-12-21_rewrite-and-craft-rules.md#task-4)

## Checkpoint — after T4
`bash scripts/test.sh` exits 0 with the seven pass lines.
