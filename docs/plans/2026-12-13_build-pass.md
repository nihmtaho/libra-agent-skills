---
title: The Build pass closes and proves itself
updated: 2026-12-13
spec: ../specs/build-pass.md
---
# The Build pass closes and proves itself

## Goal

A task that enters through `libra-build` reaches verify, an independent review
and ship in one named order; the routing menu resolves every skill; the four
Build disciplines leave evidence in the artifact that already owns it; security
and migration each get one lens instead of a new skill.

## Architecture

The Build phase becomes three stages in one file: enter the task and branch, cook
with TDD and incremental slices, pass through `verify-work`, a fresh-session
`change-review` bound to the head sha, and `ship` on that sha. The routing table
is the complete menu and the contract suite resolves it, so a typo or an orphan
cannot survive. Evidence stays in existing artifacts: the commit body, the
ticked task box, the subagent dispatch, and the regression test on its parent
commit.

## Tech Stack

Markdown skills under 80 lines, bash and awk contract checks, the existing
routing fixtures and the manual per-skill eval harness.

## Spec

[the spec](../specs/build-pass.md)

## Global Constraints

- No new skill; the set stays 30.
- The 80-line limit stays. `libra-build` must cut duplicate text before it adds
  the pass.
- One owner per artifact: `libra-incremental-implementation` keeps the task file,
  `libra-documentation-and-adrs` keeps a stale document, review stays read-only.
- The contract suite owns the written rule; the live evals own the model run.
- Each task leaves `bash scripts/test.sh` green and lands as one commit.

## Review Focus

- The pass is removed from `libra-build` or the review is allowed in the same
  session: `evals/run.sh` must fail.
- A routing row loses its `libra-` prefix or a skill disappears from the table:
  `evals/run.sh` must fail, and `evals/self-test.sh` must stay red until fixed.
- A discipline loses its evidence line: the assertion for that skill must fail.
- A migration loses `backfill` or a secret check disappears: the assertion for
  that skill must fail.
- The 80-line limit is raised to fit the new words: `scripts/check.sh` must fail.

## File Structure

- `docs/adr/0009-build-pass-closes-with-evidence.md` — the decision.
- `docs/specs/build-pass.md` — this feature's contract.
- `docs/plans/2026-12-13_build-pass.md` — this plan.
- `docs/tasks/build-pass.md` — the task entry and status; deleted when it ships.
- `skills/libra-start/references/routing.md` — the complete menu.
- `evals/routing/cases.tsv`, `scripts/test-routing.sh` — live cases and coverage.
- `evals/run.sh`, `evals/self-test.sh` — the routing check and its mutation.
- `skills/libra-build/SKILL.md` — enter, cook, pass.
- `skills/libra-test-driven-development/SKILL.md`,
  `skills/libra-incremental-implementation/SKILL.md`,
  `skills/libra-subagent-driven-development/SKILL.md`,
  `skills/libra-root-cause/SKILL.md` — evidence.
- `skills/libra-change-review/SKILL.md` — the security lens.
- `evals/skills/libra-build/evals.json` — the pass case.
- `CHANGELOG.md`, `docs/PROJECT.md` — the record.

<a id="task-1"></a>
### Task 1: Make the routing menu true and covered

**Interfaces:** Consumes: the 30 skills and the existing routing fixtures.
Produces: a 30-row table with `Entered via`, ten live cases, a coverage guard,
and a contract check that resolves every row.

1. Fix `| Ship | ship |` and add the missing rows, one per skill, with the entry
   path (`direct`, `via build`, `via interview`).
2. Add `r29`-`r38` to `evals/routing/cases.tsv` and the matching `route` lines to
   `scripts/test-routing.sh`.
3. Add a guard to `scripts/test-routing.sh`: every skill directory is the target
   of at least one route.
4. Add a routing-table check to `evals/run.sh`: every row names an existing
   `libra-*` skill, no duplicates, and every skill appears once.
5. Add a `breaks` case to `evals/self-test.sh` that rewrites `libra-ship` to
   `ship` and expects `evals/run.sh` to fail.
6. Run `bash scripts/check.sh`, `bash scripts/test-routing.sh` and
   `bash evals/run.sh`.

<a id="task-2"></a>
### Task 2: Close the Build pass

**Interfaces:** Consumes: the nine existing Build steps. Produces: enter, cook
and pass in the same 80-line file, plus one pass case.

1. Label step 1 `enter`; keep TDD and incremental as the first two cook steps.
2. Add the pass: `verify-work`, then a fresh session or subagent for
   `change-review`, then `ship` only on `PASS <sha>`. Name
   `documentation-and-adrs` before the review when a document became false.
3. Cut the duplicated question clause and the repeated spike sentence to stay
   within 80 lines.
4. Add assertions to `evals/run.sh` for the three skills, `PASS <sha>` and the
   fresh-session rule.
5. Add the pass case to `evals/skills/libra-build/evals.json`.
6. Run `bash scripts/check.sh` and `bash evals/run.sh`.

<a id="task-3"></a>
### Task 3: Leave evidence in the four disciplines

**Interfaces:** Consumes: TDD, incremental, subagent and root-cause. Produces:
one evidence line per skill and one assertion per line.

1. TDD: the commit body quotes the first red line.
2. Incremental: a slice is proved by its commit and the ticked box, shown with
   `git show --stat`.
3. Subagent: the dispatch message quotes the task's `Touches:` line.
4. Root-cause: the guard is red on the parent commit; a class that returned
   twice also names `libra-failure-guardrails`.
5. Add the four assertions to `evals/run.sh` and run `bash evals/run.sh`.

<a id="task-4"></a>
### Task 4: Add the security and migration lenses

**Interfaces:** Consumes: the review's five axes and the incremental slices.
Produces: one security lens in review and one migration contract in incremental.

1. Change-review: the safety axis covers authorization, secrets and untrusted
   input, and a new dependency is a supply-chain decision.
2. Incremental: a schema change is expand, idempotent backfill, read switch, then
   contract; each step names its rollback.
3. Add the assertions to `evals/run.sh` and run `bash evals/run.sh`.

<a id="task-5"></a>
### Task 5: Record and close

**Interfaces:** Consumes: the four green tasks. Produces: the changelog entry, the
ticked spec, the feature row and the removed task file.

1. Add the `Unreleased` section to `CHANGELOG.md`.
2. Tick the spec's acceptance boxes that the suite proved.
3. Set the feature row to `done`, link the spec, plan and ADR, and update `Next`.
4. Delete `docs/tasks/build-pass.md` and run `bash scripts/test.sh` on the final
   commit.

<a id="task-6"></a>
### Task 6: Pin the review findings

**Interfaces:** Consumes: the review's two blocking findings. Produces: three new
assertions and two mutations that prove they can fail.

1. Add `authorization on every new path` and `no secret in the diff or a log` to
   the change-review assertions.
2. Add `switch reads` and `contract (drop)` to the incremental assertions.
3. Add `breaks` cases to `evals/self-test.sh` for the removed authorization line
   and the removed contract step.
4. Run `bash evals/run.sh`, `bash evals/self-test.sh` and `bash scripts/test.sh`.
