---
title: Tune descriptions and skill starts for lightweight models, gate with 3 live runs
updated: 2026-12-23
---
# ADR-0020: Tune descriptions and skill starts for lightweight models, gate with 3 live runs

## Context

Lightweight models decide routing from the skill descriptions before they read
a skill body, and long prose that starts with rationale asks a low-effort model
to wait for the first action. An initial live stress benchmark exposed expected
categories in its sandbox and was invalid. The repository had no gate for a
live model run; one run proved only a sample.

## Decision

- Rewrite routing descriptions trigger-first and put the primary action before
  the mechanism, with explicit `Not for` boundaries where lightweight models
  misroute: rewrite before debugging/start, API contract before start,
  out-of-set before frontend/CI/CD, and interview before widen.
- Keep all fixture-matched route phrases and add `**Start here:**` as one
  imperative line directly under every skill H1. Do not remove existing rules,
  headings or references.
- `--prepare` writes only two columns (`id`, `request`) to `requests.tsv` and a
  `meta.json` with the operator-supplied model and effort.
- Add `evals/stress/run.mjs --live-gate <run1> <run2> <run3>` and
  `evals/stress/live-baseline.json` with model, effort, run count and quality
  floors. The gate requires three distinct real directories whose `meta.json`
  matches the baseline and whose answers clear every floor. It is deterministic
  over recorded answers and never calls a model; sub-agents execute the live
  runs outside it.
- Record the three consecutive lightweight live runs in
  `evals/stress/RESULTS.md` and keep deterministic baseline floors from
  regressing.

## Rejected options

- **Only tune the prompt or tell users to raise reasoning effort.** Rejected:
  the plugin sells small, reusable skills; lightweight models are a supported
  consumer and the previous high run was not better on this single sample.
- **Run live model calls inside `evals/stress/run.mjs` or CI.** Rejected: no
  model credentials in CI, non-deterministic cost and runtime.
- **Drop `none`/out-of-set cases from the stress set to raise scores.**
  Rejected: false conversion is the failure being measured.
- **Replace descriptions with keyword lists.** Rejected: descriptions must
  still read as sentences and satisfy the routing fixtures; trigger-first
  wording plus one-line skill starts is the cheaper change.

## Consequences

- Descriptions stay one line with `Use when`, no `: ` and no out-of-set domain
  phrase; ranking and routing tests are the guard.
- The gate has a real failure path and its self-test is part of `evals/run.sh`.
- A live pass needs three distinct consecutive runs from the named model and
  effort, not one favorable sample; `--self-test` proves duplicate directories,
  missing or mismatched metadata, short lists and below-floor answers fail.
