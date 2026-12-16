---
title: Gate checklists, review dates and the done checklist's red flags
updated: 2026-12-16
spec: ../specs/reference-style.md
plan: ../plans/2026-12-16_reference-style.md
---
# Gate checklists, review dates and the done checklist's red flags

Stopped at: T3 done; ready for the record

## Checkpoint — before T1
`bash scripts/test.sh` exits 0 with the six green lines on `feat/upstream-adoption`;
the branch stays the current one by the owner's instruction.

## Checkpoint — after T3
Six green lines after each sync; the two walked gates carry checkboxes, every
reference names its readers, and the two threshold bearers are stamped.

- [x] **T1 — The done checklist becomes a gate with red flags**
      Done means: the file has checkbox items, a red-flags section and the
      acceptance-criteria distinction, and `bash scripts/test.sh` exits 0
      Touches: `skills/libra-incremental-implementation/references/definition-of-done.md`
      Detail: [T1](../plans/2026-12-16_reference-style.md#task-1)
- [x] **T2 — The security checklist gains uploads and checkboxes**
      Done means: the four shared copies are byte-identical and
      `bash scripts/test.sh` exits 0
      Touches: `references/security.md`, the four
      `skills/*/references/shared/security.md` copies
      Depends on: T1
      Detail: [T2](../plans/2026-12-16_reference-style.md#task-2)
- [x] **T3 — Owner lines, review dates and the record**
      Done means: `bash scripts/test.sh` exits 0 with the six pass lines and
      the record is true
      Touches: `references/code-review.md`, `references/testing.md`,
      `references/performance.md`, `references/accessibility.md`,
      `references/agent-first.md`, the shared copies, `docs/PROJECT.md`,
      `CHANGELOG.md`
      Depends on: T2
      Detail: [T3](../plans/2026-12-16_reference-style.md#task-3)
