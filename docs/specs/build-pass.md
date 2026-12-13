---
title: The Build pass closes and proves itself
updated: 2026-12-13
---
# The Build pass closes and proves itself

## Problem

A task that enters through `libra-build` has no named exit: the dispatcher stops
at doubt, while `libra-verify-work`, `libra-change-review` and `libra-ship` wait
in separate entries. The routing table calls itself full but one row says `ship`
and three skills have no door. The four disciplines that prevent the expensive
failures state a rule but leave no artifact, so the next reader cannot tell a
done task from a claimed one. Security and data migration are the two domain
gaps a Build set is expected to cover. The decision is recorded in
[ADR-0009](../adr/0009-build-pass-closes-with-evidence.md).

## Use cases

1. An agent starts a ready task, sees enter, cook and pass, then runs verify,
   hands the diff to a fresh review, and ships only on `PASS <sha>`.
2. A human opens the routing table and finds all 30 skills exactly once, each
   with how it is entered; a misspelt name fails the suite.
3. A reviewer opens a Build commit and sees the first red test in the body, the
   ticked slice box, the quoted `Touches:` in a subagent dispatch, and the guard
   red on the parent commit.
4. A change touches authorization or a schema: the review asks who may call it
   and whether a secret leaks, and the implementation names expand, backfill and
   contract.

## Structure

- `skills/libra-build/SKILL.md` — three stages and the pass relay; no new state.
- `skills/libra-start/references/routing.md` — one row per skill with `Entered via`.
- `evals/routing/cases.tsv`, `scripts/test-routing.sh` — ten new live cases and a
  coverage guard.
- `evals/run.sh`, `evals/self-test.sh` — every routing row resolves; a mutation
  proves the check can fail.
- `skills/libra-test-driven-development/SKILL.md`,
  `skills/libra-incremental-implementation/SKILL.md`,
  `skills/libra-subagent-driven-development/SKILL.md`,
  `skills/libra-root-cause/SKILL.md` — one evidence line each.
- `skills/libra-change-review/SKILL.md` — the security lens.
- `skills/libra-incremental-implementation/SKILL.md` — the migration contract.
- `evals/skills/libra-build/evals.json` — the pass case.
- `CHANGELOG.md`, `docs/PROJECT.md` — the record.

## Code style

- Skill prose is imperative, one rule per line, five fixed headings, and at most
  80 lines. Imitate `skills/libra-verify-work/SKILL.md`.
- Routing rows are `| Group | Skill | Entered via | Use when |`, one row per
  skill.
- Shell checks are bash and awk, one `FAIL` line per problem, no new dependency;
  imitate the routing section of `evals/run.sh`.

## Test plan

- `bash scripts/test.sh` — the six green lines, including routing, evals, plugin
  and install.
- `bash evals/run.sh` — the routing table resolves every name and lists every
  skill; the pass, evidence, security and migration assertions hold.
- `bash evals/skills/run.sh --inventory` — the new build case builds.
- failure path: a routing row written `| Ship | ship |` and a build file with no
  `libra-change-review` must both turn the suite red.

## Acceptance criteria

- [ ] `bash scripts/test.sh` exits 0 and prints the six green lines.
- [ ] `evals/self-test.sh` proves a routing row that loses its `libra-` prefix
  turns `evals/run.sh` red.
- [ ] `evals/run.sh` asserts that every skill directory appears once in
  `routing.md`, and that `libra-build` names `libra-verify-work`,
  `libra-change-review`, `libra-ship` and `PASS <sha>`.
- [ ] `evals/run.sh` asserts the TDD red line, the incremental commit and tick,
  the subagent `Touches:` quote, and the root-cause guard red on the parent.
- [ ] `evals/run.sh` asserts the change-review authorization and secret lens, and
  the incremental expand, backfill and contract steps.
- [ ] `bash evals/skills/run.sh --inventory` prints `OK` for the new build case.

## Out of scope

- No new skill: no `libra-security-review` and no `libra-data-migration` in this
  version.
- No new run-log document; the task file and the commit remain the only state.
- No change to the 80-line limit and no skill rename.
- No live model run; the per-skill case is prepared and built, not graded.
- No version bump; the change lands under `Unreleased`.
