---
title: Four stress prompts with an interview gate
updated: 2026-12-12
---
# Four stress prompts with an interview gate

## Problem

The set had no owner for four requests a human types: a performance target, a
bulk deletion, a property-test sweep from bug history, and an invariant/proof
sweep. Each is ambiguous enough that the first edit would guess the workload,
the scope, the oracle or the proof system. The routing eval also sent a request
that named a problem but not the change to `libra-start` in two of three runs,
because `libra-start` and `libra-interview-me` claimed the same words.

## Use cases

1. `Make this 100x faster` -> `libra-root-cause`: ask for the operation,
   workload, baseline and target; then measure, profile, fix the hot path and
   keep the benchmark.
2. `Delete half the codebase without breaking anything` ->
   `libra-simplify-change`: always interview first, then delete one
   evidence-backed slice at a time with the full suite green.
3. `Turn every bug we've ever fixed into a property test` ->
   `libra-test-driven-development`: scope the bugs, invariants, generators and
   oracle; keep the original failing input as a regression case.
4. `Find all implicit invariants, formally prove them or find counterexamples`
   -> `libra-doubt-driven-development`: scope the domain and proof system,
   falsify before proving, and report an open scope instead of claiming
   completeness.

## Rules

1. Each prompt appears in exactly one skill description and routes to that
   skill; no second skill answers the same words.
2. Each skill runs `libra-interview-me` before any edit when the target, scope,
   oracle or proof system is missing. A bulk deletion always interviews first.
3. `libra-start` claims a new idea or behavior change with a concrete target;
   `libra-interview-me` claims a request that names a problem but not the
   concrete change.
4. No new skill: the set stays 27, and the group map is unchanged.
5. The routing and per-skill evals carry the live evidence; the automatic suite
   proves the routes and the written gates.

## Acceptance criteria

- [x] The four descriptions contain the exact prompts, and
      `scripts/test-routing.sh` routes each to one skill.
- [x] `evals/routing/cases.tsv` has `r22`-`r25`; three live runs matched 25 of 25.
- [x] One eval case per skill covers the prompt; three live runs each asked
      question zero and wrote no code.
- [x] `libra-simplify-change` always interviews before a bulk deletion; the
      contract eval enforces the line.
- [x] `libra-start` and `libra-interview-me` no longer overlap on `r4`; three
      live runs passed.
- [x] `bash scripts/test.sh` exits 0 with six green lines.

## Out of scope

- No new performance or invariant skill; the four prompts stay in existing skills.
- No change to the `0.4.0` prune, the two judgement guardrails or Phase B.
- No automatic hook or model call in the suite; live runs stay manual.
- No change to the skill count, group map or install paths.

## Open questions

- None at ship time.
