---
title: Measure stress quality with the TF-IDF proxy and report runtime
updated: 2026-12-21
---
# ADR-0019: Measure stress quality with the TF-IDF proxy and report runtime

## Context

The existing evals prove contract rules, one-route-per-skill, rank-1 on the
small routing set, and per-skill case inventory. They do not run a larger set
of hard requests through the router, report a conversion rate by stress
category, or time the router, suite and eval inventory under a workload. A
real-model stress run needs a sandbox and is non-deterministic; CI has no model
credentials.

## Decision

- Extract the TF-IDF router into `lib/routing.mjs`; both the rank ratchet and
  `evals/stress/run.mjs` use it, so the quality proxy has one definition.
- Keep a separate 40-case stress corpus in `evals/stress/cases.tsv`; the
  automated benchmark adds it to the base routing cases and scores in-set
  conversion (rank-1 and top-3), generated noise/long/bilingual variants, and
  per-skill eval coverage.
- Out-of-set `none` rejection is scored in the live `--prepare` / `--verify`
  mode, where an agent answers `requests.tsv`; the deterministic proxy reports
  those rows as unscored instead of inventing a threshold.
- Record quality floors in `evals/stress/baseline.json` and check them with
  `--check`. Runtime numbers (router build, corpus, load-test p50/p95/p99 and
  throughput, full suite and inventory times) are reported but never gated,
  because machine speed changes.

## Rejected options

- **Replace the routing rank ratchet with the stress corpus.** Rejected: the
  ratchet has a stable 46-case set and a floor; the stress corpus grows and
  measures something broader without changing the CI routing contract.
- **Call a model from the automated stress benchmark.** Rejected: the suite
  stays dependency-free and deterministic; model runs remain an explicit live
  sandbox step.
- **Hard timeout thresholds in CI.** Rejected: a slow shared runner would fail
  a correct change; timing is printed as a benchmark for humans to compare.
- **Add `none` threshold tuning to the TF-IDF proxy.** Rejected: negative
  scores overlap positive ones and would measure a made-up cutoff, not skill
  quality.

## Consequences

- A contributor gets one command with quality conversion, coverage and runtime
  numbers; `--full` adds full suite and inventory wall-clock measurements.
- Baseline quality changes require a deliberate baseline update; runtime
  comparisons come from repeated runs on the same machine.
- The stress self-test runs inside `evals/run.sh`, proving the metric and
  baseline checks can go red without adding a slow model call to CI.
