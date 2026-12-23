---
title: Put skill examples in references/examples.md, not inline in SKILL.md
updated: 2026-12-22
---
# ADR-0021: Put skill examples in references/examples.md, not inline in SKILL.md

## Context

`agent-skills` gives models concrete Good/Avoid snippets inside each skill,
which helps lightweight models copy the pattern rather than interpret prose.
The libra set has 30 deliberately prose-first skills; inlining all snippets
would grow every `SKILL.md` and the prompt a low-effort model reads.

## Decision

- Every skill owns one `references/examples.md` with `## Good` and `## Avoid`.
  Code skills show small snippets; non-code skills show prompt/reply or
  input/output examples.
- `SKILL.md` points to the file with one `Read first` line. It adds no new rule,
  no new heading and no inline example.
- `evals/run.sh` requires every examples file to exist, be named by its skill,
  and contain both `## Good` and `## Avoid`; `scripts/check-docs.sh` keeps each
  file structurally clean.
- Examples illustrate `SKILL.md` only; when they differ, `SKILL.md` wins.

## Rejected options

- **Inline examples in every SKILL.md like agent-skills.** Rejected: 30 inline
  code blocks multiply the context low-effort models read before acting.
- **Examples only for code-facing skills.** Rejected: the human asked for all
  30; non-code skills benefit from concrete prompt/reply shapes too.
- **Per-stack runnable example projects.** Rejected: the set is stack-neutral
  and cannot maintain examples for every framework without drift.

## Consequences

- A model can open a small, focused examples file when it needs a shape, while
  the skill prompt stays compact.
- The examples are one extra reference per skill to keep true when a rule
  changes; the reference-layer check makes a missing file or missing section
  fail the suite.
