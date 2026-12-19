---
title: Put the craft loops in existing skills
updated: 2026-12-20
---
# ADR-0016: Put the craft loops in existing skills

## Context

The selected product-craft tips cover reference matching, a live tweak panel,
taste and glossary, lessons from corrections, post-slice feedback and rapid
prototypes. The upstream prompt implements them as six new skills, a root
`bible.md`, and rules copied into `AGENTS.md`. This set already owns those
moments: the frontend skill owns visual work, bootstrap owns the state file and
`AGENTS.md`, failure guardrails own repeated mistakes, build and incremental
implementation own the try-and-react loop, and idea refinement plus parallel
dispatch own the widen-and-try options.

## Decision

- `match-reference` and `tweak-panel` are references under
  `libra-frontend-ui-engineering`, not new skills.
- Taste and glossary live in a `## Taste & glossary` section of `docs/PROJECT.md`
  through the bootstrap template, not in a second `bible.md` state file.
- Prototypes live once in root `references/prototypes.md`, copied
  byte-identically into `libra-idea-refine` and
  `libra-subagent-driven-development`; the traits are the same five rough
  prototypes, isolated work, parallel only when independent, and the human
  picking one.
- Lessons and misses run through `libra-failure-guardrails` and the `AGENTS.md`
  template; the feedback question runs through `libra-build` and
  `libra-incremental-implementation`.

## Rejected options

- **Six new skills, one per tip.** Rejected: each would overlap an existing
  owner, split routing and break the `libra-` prefix and one-owner rules without
  adding a new capability.
- **A root `bible.md` beside `docs/PROJECT.md`.** Rejected: two state files drift;
  the state file is already the one place that must stay fresh.
- **Copy the prototypes reference into two skill trees by hand.** Rejected: two
  copies drift; the shared-reference sync keeps one source and byte-identical
  copies.

## Consequences

- The set stays at 29 skills and `libra-start` routing is unchanged.
- A project's taste and glossary are read from the same state file as the
  features and decisions.
- New craft rules are enforced by contract anchors and per-skill evals, so a
  later edit cannot drop them quietly.
