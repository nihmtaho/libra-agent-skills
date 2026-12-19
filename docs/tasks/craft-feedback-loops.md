---
title: Product craft feedback loops
updated: 2026-12-19
spec: ../specs/craft-feedback-loops.md
plan: ../plans/2026-12-19_craft-feedback-loops.md
---
# Product craft feedback loops

Stopped at: not started

## Checkpoint — after T1
`bash scripts/check.sh` exits 0 with `all checks passed`.

- [ ] **T1 — Add match-reference and tweak-panel references**
      Done means: `bash scripts/check.sh` exits 0.
      Touches: `skills/libra-frontend-ui-engineering/`
      Detail: [T1](../plans/2026-12-19_craft-feedback-loops.md#task-1)
- [ ] **T2 — Add Taste & glossary and AGENTS lesson rules**
      Done means: `bash scripts/check-docs.sh skills/libra-bootstrap-project/templates/project.md docs/PROJECT.md` exits 0.
      Touches: `skills/libra-bootstrap-project/`, `docs/PROJECT.md`
      Detail: [T2](../plans/2026-12-19_craft-feedback-loops.md#task-2)
- [ ] **T3 — Wire corrections and feedback into the skills**
      Done means: `bash scripts/check.sh` exits 0.
      Touches: `skills/libra-failure-guardrails/`, `skills/libra-build/`, `skills/libra-incremental-implementation/`
      Detail: [T3](../plans/2026-12-19_craft-feedback-loops.md#task-3)
- [ ] **T4 — Share the prototypes reference and close the record**
      Done means: `bash scripts/test.sh` exits 0 with the seven pass lines.
      Touches: `references/`, `skills/libra-idea-refine/`, `skills/libra-subagent-driven-development/`, `evals/`, `docs/`
      Detail: [T4](../plans/2026-12-19_craft-feedback-loops.md#task-4)

## Checkpoint — after T4
`bash scripts/test.sh` exits 0 with the seven pass lines.
