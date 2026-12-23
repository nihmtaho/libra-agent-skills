---
title: Add a rewrite skill and shared craft references
updated: 2026-12-21
---
# ADR-0018: Add a rewrite skill and shared craft references

## Context

The review after PR #19 found remaining prompt points. The human selected the
priority gaps except video notes and model checks, and named
`libra-rewrite-request` as a new skill. The rest fit existing owners but need a
clear home: shared craft references versus skill-owned references, and steps in
`libra-idea-refine`, `libra-incremental-implementation`,
`libra-bootstrap-project` and `libra-build`.

## Decision

- `libra-rewrite-request` is a standalone skill: a long, messy or angry message
  is rewritten in senior-pro terms with every detail kept, shown, and held
  until an explicit OK; `libra-start` then classifies the accepted rewrite.
- `references/honest-limits.md` and `references/own-tools.md` are root shared
  references, copied byte-identically into each owner: honest limits into
  `libra-frontend-ui-engineering`, `libra-idea-refine` and `libra-build`; own
  tools into `libra-idea-refine` and `libra-build`.
- `skills/libra-incremental-implementation/references/polish.md` and
  `skills/libra-bootstrap-project/references/handoff.md` are skill-owned because
  only that skill reads them.
- Brainstorm-first is a step in `libra-idea-refine`; polish is a step in
  `libra-incremental-implementation`; README and good-first tasks are a step in
  `libra-bootstrap-project`; the end-of-task list and state question become a
  step in `libra-build` before Pass.
- The set grows to 30 skills; routing, README, group map, plugin descriptions,
  tests and evals follow.

## Rejected options

- **Only a reference inside `libra-interview-me` for rewrite.** Rejected: the
  human asked to call `libra-rewrite-request` by name, and the interview skill
  writes nothing and asks one question at a time; a rewrite is a standalone
  confirmation turn before `libra-start`.
- **Separate skills for honest limits, own tools, polish or handoff.** Rejected:
  each overlaps an existing owner and adds routing surface without a distinct
  trigger.
- **A new close-out skill.** Rejected: end-of-task belongs to `libra-build`,
  which already dispatches the pass and owns the task close.

## Consequences

- A long or angry message has a named first step and cannot be flattened into
  a short summary before the human confirms the rewrite.
- Shared craft rules have one source; drift fails
  `scripts/sync-shared-references.sh --check`.
- Every count, route and plugin check includes the 30th skill, and the
  routing rank floor must still hold with the new description.
