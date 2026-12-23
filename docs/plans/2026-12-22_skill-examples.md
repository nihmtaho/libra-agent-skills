---
title: Concrete examples in every skill reference
updated: 2026-12-22
spec: ../specs/skill-examples.md
---
# Concrete examples in every skill reference

## Goal

Give every one of the 30 skills a compact Good/Avoid examples reference,
discoverable from `Read first`, so models can copy the shape of correct work
without bloating `SKILL.md`.

## Architecture

Each skill gets `references/examples.md`; each `SKILL.md` gains one `Read first`
sentence naming it. `evals/run.sh` registers all files in the reference layer and
checks `## Good` and `## Avoid`. Docs record the reason and the check.

## Tech Stack

Markdown references and skills; Bash contract checks; `check-docs.sh`.

## Spec

[the spec](../specs/skill-examples.md)

## Global Constraints

- No new rules or changed behavior in `SKILL.md`; all existing contract anchors
  stay intact.
- Every examples file has one H1, `## Good`, `## Avoid`, balanced fences and no
  broken internal links.
- No new dependency, host-specific command or stack-locked tutorial.

## Review Focus

- Examples actually teach the owning skill's rule, including a concrete reason
  the Avoid example fails.
- Non-code skills use prompt/reply or input/output examples, not invented code.
- `evals/run.sh` catches a missing file, an unmentioned file or a missing
  Good/Avoid section.

## File Structure

- `skills/*/references/examples.md` (30 files).
- `skills/*/SKILL.md` — one `Read first` pointer each.
- `evals/run.sh` — reference-layer entries and section check.
- `docs/specs/skill-examples.md`, this plan, task file,
  `docs/adr/0021-examples-in-references.md`.
- `docs/PROJECT.md`, `README.md`, `CHANGELOG.md`.

<a id="task-1"></a>
### Task 1: Write the 30 examples files

**Interfaces:** Consumes: each skill's rules from `SKILL.md`. Produces: 30
`references/examples.md` files with Good/Avoid examples.

1. Write code-facing examples for frontend, API, TDD, debugging, failure
   guardrails, incremental, ci-cd, git, ship, code review, simplify, subagent
   and context.
2. Write prompt/reply or input/output examples for the remaining skills.
3. Check every file with `bash scripts/check-docs.sh`.

<a id="task-2"></a>
### Task 2: Wire examples into Read first and evals

**Interfaces:** Consumes: the 30 examples files. Produces: `Read first`
pointers and reference-layer assertions.

1. Add one `Read first` sentence naming `references/examples.md` to all 30
   `SKILL.md` files.
2. Register all 30 paths in `evals/run.sh`, check `## Good` and `## Avoid`, and
   run `bash evals/run.sh` with `LIBRA_EVAL_SELF_TEST=1`.

<a id="task-3"></a>
### Task 3: Update records and close

**Interfaces:** Consumes: tasks 1-2. Produces: README/CHANGELOG/state rows and a
green full suite.

1. Update `README.md`, `CHANGELOG.md` and close the `docs/PROJECT.md` row.
2. Delete the task file and run `bash scripts/test.sh`.
