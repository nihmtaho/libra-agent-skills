---
title: Anchor contract-eval rules at punctuation boundaries
updated: 2026-12-18
---
# ADR-0015: Anchor contract-eval rules at punctuation boundaries

## Context

`evals/run.sh` proves a skill states a rule by matching a fixed string, and
`evals/README.md` recorded the consequence: appending a qualifier after the
fragment keeps the suite green. `Keep the pyramid 80/15/5 in spirit` and
`Validate at the boundary, once per layer` still contain the pinned text, so
the eval proves the words exist but not that the rule survived intact.

## Decision

- `has` and `has_unconditional` require the pinned fragment to end at a
  punctuation or closing boundary: end of text, one of `. , ; : ! ? ) ] }`
  plus backtick, `*` or `"`, or a space followed by an em dash, en dash or
  opening parenthesis.
- Fragments that ended mid-clause are extended to the end of their clause or
  sentence so they stay pinned without an exception.
- The boundary is proven by `evals/self-test.sh` mutating a rule to append a
  qualifier and expecting the suite to go red.

## Rejected options

- **Semantic eval for every rule.** Rejected: it needs a model call, making
  the suite non-deterministic and expensive; the suite stays bash and awk.
- **Leave the substring match and document the weakness.** Rejected: a
  softened rule is exactly the failure the eval exists to catch.

## Consequences

- Direct `grep` checks and structural checks stay substring assertions; the
  anchor covers the pinned rule helper.
- A new rule fragment must end at a boundary or extend past the qualifier it
  wants to pin.
