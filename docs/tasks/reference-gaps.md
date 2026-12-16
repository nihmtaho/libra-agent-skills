---
title: The two missing references and the spec truth fix
updated: 2026-12-16
spec: ../specs/reference-gaps.md
plan: ../plans/2026-12-16_reference-gaps.md
---
# The two missing references and the spec truth fix

Stopped at: T3 done; ready for the record

## Checkpoint — before T1
`bash scripts/test.sh` exits 0 with the six green lines on `feat/upstream-adoption`;
the branch stays the current one by the owner's instruction.

## Checkpoint — after T3
Six green lines again; the owner rows and both anchors grade, a deleted owner
mention or a drifted shared copy turns the suite red, and the record lands
next: the module map names six checklists and the feature row links spec and
plan only.

- [x] **T1 — The truth fix in the adoption spec**
      Done means: `docs/specs/upstream-adoption.md` lists exactly the five
      shipped checklists and `bash scripts/test.sh` exits 0
      Touches: `docs/specs/upstream-adoption.md`
      Detail: [T1](../plans/2026-12-16_reference-gaps.md#task-1)
- [x] **T2 — The agent-first checklist, shared by four skills**
      Done means: `bash scripts/test.sh` exits 0 with the owner row and the
      anchor pair green, and the four copies are byte-identical
      Touches: `references/agent-first.md`, `scripts/sync-shared-references.sh`,
      `skills/libra-code-review-and-quality/SKILL.md`,
      `skills/libra-context-engineering/SKILL.md`,
      `skills/libra-debugging-and-error-recovery/SKILL.md`,
      `skills/libra-git-workflow-and-versioning/SKILL.md`, `evals/run.sh`
      Depends on: T1
      Detail: [T2](../plans/2026-12-16_reference-gaps.md#task-2)
- [x] **T3 — The orchestration patterns and the record**
      Done means: `bash scripts/test.sh` exits 0 with the six pass lines and
      the record is true
      Touches: `skills/libra-subagent-driven-development/references/orchestration.md`,
      `skills/libra-subagent-driven-development/SKILL.md`, `evals/run.sh`,
      `docs/PROJECT.md`, `CHANGELOG.md`
      Depends on: T2
      Detail: [T3](../plans/2026-12-16_reference-gaps.md#task-3)
