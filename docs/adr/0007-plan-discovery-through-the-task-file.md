---
title: A plan is reached through its task file, never by scanning docs/plans/
updated: 2026-12-08
---
# ADR-0007: A plan is reached through its task file, never by scanning `docs/plans/`

## Context
On 2026-12-08 the human reported a fresh session reading a plan that belongs to
another skill or feature in `docs/plans/`. In the interview all three causes
applied: no link existed, so a session listed the directory; a foreign tool
writes plans into the same directory; several features share it. The human
chose the task file as the only door to a plan, with the plan at
`docs/plans/YYYY-MM-DD_short-description.md` and the task at
`docs/tasks/<feature>.md`.

## Decision
Every feature plan is linked from its task file: `plan:` in the frontmatter and
one `Detail: ...#task-N` link per task. A skill or the checker reaches a plan
only through that link. No skill lists `docs/plans/`; a missing or broken link
is a Stop that names `libra-plan-work`, never a search. Anchors are explicit
`<a id="task-N"></a>` markers, not slugs derived from heading text.

## Rejected options
- **Link from `docs/PROJECT.md`** — the state file would become a second plan
  index; it already links the task, and status must stay the only fact it owns.
- **Derive the path from the filename** — the date and slug are two facts that
  can drift, and a foreign tool's file can match the pattern; the task link is
  the one fact that cannot be guessed.
- **Scan the directory and match a frontmatter marker** — the scan is the
  failure; a marker does not stop a wrong pick and adds a field to maintain.
- **Normalize heading text into the anchor** — a heading rename breaks the link
  silently; an explicit ID survives a rename.

## Consequences
- A plan with no task file is unreachable. Historical plans stay history and are
  not retrofitted; a feature plan always has a task.
- `libra-build` and `libra-context-engineering` gain a Stop condition: a missing
  link is not recoverable by guessing.
- The checker validates plans through task links, not a directory sweep. It may
  enumerate filenames to validate the pattern, but never to choose a plan.
- Prose duplication is not machine-checkable; the self-review and change-review
  checklist carries it.
- [plan-documents](../specs/plan-documents.md) implements this decision.
