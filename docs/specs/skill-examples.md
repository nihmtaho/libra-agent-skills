---
title: Concrete examples in every skill reference
updated: 2026-12-22
---
# Concrete examples in every skill reference

## Problem

The 30 skills describe rules in prose, and some ship tables or templates, but
none gives a compact Good/Avoid example of applying the rules. Lightweight
models follow concrete patterns more reliably than abstract instructions;
putting examples inline in `SKILL.md` would also inflate every prompt.

## Use cases

1. An agent opens any skill and sees `references/examples.md` in `Read first`,
   with one compact Good/Avoid pair relevant to that skill before it acts.
2. Code-facing skills show real snippets (tokens, tests, API shapes, workflows,
   guardrails, slices); non-code skills show prompt/reply or input/output
   examples instead of invented code.
3. Examples never contradict `SKILL.md` or add new rules; when they conflict,
   `SKILL.md` wins.
4. A check fails when any skill lacks its examples file, does not name it, or
   an examples file lacks the `## Good` and `## Avoid` sections.

## Structure

- `skills/<name>/references/examples.md` for all 30 skills: one H1, one
  `## Good` example and one `## Avoid` counterexample with the reason.
- `skills/<name>/SKILL.md`: one `Read first` line pointing at
  `references/examples.md`; no other change to steps, rules or headings.
- `evals/run.sh`: all 30 example files registered in the reference-layer map,
  plus a `## Good` / `## Avoid` presence check for every examples file.
- `README.md`, `CHANGELOG.md`, `docs/PROJECT.md`, and
  `docs/adr/0021-examples-in-references.md`: the record.

## Code style

- `references/examples.md` has one H1 and `## Good` and `## Avoid` sections;
  code fences are short and balanced; non-code skills use Prompt/Reply blocks.
- Examples use the same terms and rules as the owning skill, without a new
  dependency, a host-specific tool or a command the skill does not name.
- No example adds a rule that is absent from `SKILL.md`.

## Test plan

- `bash scripts/check-docs.sh <each examples file>` — every file clean.
- `bash evals/run.sh` — reference-layer and Good/Avoid checks pass; a broken
  file is rejected by the same loop (verified via fixture by inspection).
- `bash scripts/check.sh`, `bash scripts/test-routing.sh`,
  `node scripts/check-routing-rank.mjs` — unchanged contracts stay green.
- `bash scripts/test.sh` — exit 0 with the seven pass lines.

## Acceptance criteria

- [ ] All 30 skills have `references/examples.md` with `## Good` and `## Avoid`.
- [ ] All 30 `SKILL.md` files name `references/examples.md` in `Read first`,
      without removing rules or changing behavior.
- [ ] `evals/run.sh` fails if a skill loses its examples file, stops naming it,
      or an examples file loses `## Good` or `## Avoid`.
- [ ] `bash scripts/test.sh` exits 0 with the seven pass lines and every
      examples file passes `check-docs.sh`.

## Out of scope

- No new skill and no new behavior rule; the examples illustrate existing
  skills.
- No framework-specific tutorial for every stack; examples stay language-neutral
  or use the smallest snippet that matches the rule.
- No inline examples copied into `SKILL.md`; the file stays short for
  low-effort models.
