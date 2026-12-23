# Examples: libra-planning-and-task-breakdown

Concrete task-file entry and its plan anchor.

## Good

```markdown
---
title: import flow
updated: 2026-12-22
spec: ../specs/import-flow.md
plan: ../plans/2026-12-22_import-flow.md
---
# import flow

Stopped at: not started

## Checkpoint — after T1
`bash test.sh` exits 0.

- [ ] **T1 — parse and validate a CSV row**
      Done means: `bash test.sh` exits 0 with the invalid-row case failing first.
      Touches: `src/import.js`, `test/import-test.js`
      Detail: [T1](../plans/2026-12-22_import-flow.md#task-1)
```

The plan has `<a id="task-1"></a>` then `### Task 1: ...` with Interfaces and
numbered steps; task fields stay only in the task file.

## Avoid

```text
- `Done means: works` instead of a command or observation.
- Splitting by layer ("all database, then all UI") instead of vertical slices.
- Seven+ tasks that just shrink an oversized spec, or overwriting an unfinished
  plan from another session.
```

Three to seven tasks; each leaves the project runnable; the spec must already
have acceptance criteria.
