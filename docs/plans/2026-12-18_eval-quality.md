---
title: Eval quality - anchored contract rules and routing docs
updated: 2026-12-18
spec: ../specs/eval-quality.md
---
# Eval quality - anchored contract rules and routing docs

## Goal

Make the eval docs state the real routing set, make the routing prompt
gradeable for out-of-set rows, anchor pinned contract rules at punctuation
boundaries, and hide the two personal tool directories from `git status`.

## Architecture

`evals/run.sh` gains one boundary helper used by `has` and
`has_unconditional`; the fragments that ended mid-clause grow to their clause
end. `scripts/test-routing.sh` reads `cases.tsv` and checks the counts stated
in `evals/README.md`. The routing prompt gains the `none` instruction and
`.gitignore` ignores the two tool directories. ADR-0015 records the boundary
choice.

## Tech Stack

Bash and awk in the existing eval scripts, markdown in `evals/README.md` and
`evals/routing/prompt.md`, and `.gitignore`.

## Spec

[the spec](../specs/eval-quality.md)

## Global Constraints

- Every task leaves `bash scripts/test.sh` green.
- No skill file changes; the contract remains the source of truth.
- The anchor is deterministic and adds no dependency.

## Review Focus

- A rule softened after its pinned fragment must fail `evals/run.sh`.
- The README count guard must fail when `cases.tsv` changes without the doc.
- `evals/routing/prompt.md` must keep the exact answer format and add `none`.

## File Structure

- `docs/specs/eval-quality.md` — this feature's contract.
- `docs/plans/2026-12-18_eval-quality.md` — this plan.
- `docs/tasks/eval-quality.md` — the task entry and status; deleted when it
  ships.
- `docs/adr/0015-anchor-contract-eval-rules.md` — the boundary decision.
- `evals/README.md`, `evals/routing/prompt.md` — the docs and prompt.
- `scripts/test-routing.sh` — the README count guard.
- `evals/run.sh`, `evals/self-test.sh` — the anchor and its mutations.
- `.gitignore`, `docs/PROJECT.md`, `CHANGELOG.md` — the record.

<a id="task-1"></a>
### Task 1: State the routing counts and the none answer

**Interfaces:** Consumes: `evals/routing/cases.tsv`. Produces: README counts
that match it, a prompt that says how to answer an out-of-set request, and a
guard that fails when the counts drift.

1. Update `evals/README.md` section 3 to state the set size and the
   mapped/`none` split, and replace the routing paragraph with the negative
   case behavior.
2. Add to `evals/routing/prompt.md`: write `none` when no skill fits.
3. Add the count guard to `scripts/test-routing.sh`.
4. Run `bash scripts/test-routing.sh`.

<a id="task-2"></a>
### Task 2: Anchor pinned rules at a punctuation boundary

**Interfaces:** Consumes: the fixed-string fragments in `evals/run.sh`.
Produces: `anchored` enforcement for `has` and `has_unconditional`, plus
self-test mutations proving a softened rule and an unanchored unconditional
rule go red.

1. Add `anchored` to `evals/run.sh` and call it in `has` and
   `has_unconditional`.
2. Extend every fragment that ends mid-clause to its punctuation or closing
   boundary.
3. Update the contract-eval paragraph in `evals/README.md`.
4. Add the two mutations to `evals/self-test.sh`.
5. Run `bash evals/run.sh` and `bash evals/self-test.sh`.

<a id="task-3"></a>
### Task 3: Ignore the tool directories and close the record

**Interfaces:** Consumes: the two tasks above. Produces: ignored tool
directories, the changelog entries, the feature row and the removed task
file.

1. Add `.commandcode/` and `.serena/` to `.gitignore`.
2. Add the Unreleased entries to `CHANGELOG.md`.
3. Mark the feature done in `docs/PROJECT.md` and delete
   `docs/tasks/eval-quality.md`.
4. Run `bash scripts/check-docs.sh` on the edited docs and
   `bash scripts/test.sh`.
