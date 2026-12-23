---
title: Full stress benchmark for quality conversion and runtime
updated: 2026-12-21
---
# Full stress benchmark for quality conversion and runtime

## Problem

The repository has separate contract, routing, impact and per-skill evals, but
no single stress suite that measures how well the skill set converts hard
requests into the right skill and how long the checks take under load. A change
can lower conversion or slow the suite without a comparable number to show it.

## Use cases

1. A contributor runs `bash evals/stress/run.sh` and reads quality conversion
   rates (base routing, curated stress cases, generated variants), top-3
   coverage, eval coverage and runtime numbers (router build, corpus grade,
   load-test latency and throughput).
2. A contributor runs `bash evals/stress/run.sh --full` to also run
   `scripts/test.sh` and `evals/skills/run.sh --inventory`, with pass lines and
   wall-clock time for both.
3. A contributor runs `bash evals/stress/run.sh --check` and fails when a
   quality floor in `evals/stress/baseline.json` drops.
4. A human or agent runs a live stress routing pass with
   `bash evals/stress/run.sh --prepare`, answers `requests.tsv` in the
   sandbox, then runs `bash evals/stress/run.sh --verify <sandbox>
   --elapsed-ms <n>` and gets conversion, out-of-set rejection and throughput
   numbers.
5. `bash evals/stress/run.sh --self-test` proves the metric and baseline checks
   can fail on a wrong answer, and `evals/run.sh` includes that self-test.

## Structure

- `lib/routing.mjs` — the one TF-IDF router over skill names and descriptions,
  used by `scripts/check-routing-rank.mjs` and the stress benchmark.
- `evals/stress/cases.tsv` — 40 curated stress requests across `long`,
  `noisy`, `multi`, `ambiguous`, `injection`, `rewrite` and `out-of-set`,
  each with an expected skill or `none`.
- `evals/stress/run.mjs` and `evals/stress/run.sh` — the deterministic
  benchmark, baseline checker, full-suite timing, live prepare/verify and
  self-test.
- `evals/stress/prompt.md`, `evals/stress/baseline.json`,
  `evals/stress/README.md` — live prompt, quality floors and usage notes.
- `evals/run.sh` — runs the stress self-test as part of the contract suite.
- `docs/PROJECT.md`, `CHANGELOG.md`, `README.md` and
  `docs/adr/0019-stress-benchmark-quality-and-runtime.md` — the record.

## Code style

- Node ESM with no dependencies in the same style as `lib/skills.mjs` and
  `scripts/check-routing-rank.mjs`; Bash wrapper with `set -euo pipefail`.
- Tab-separated case files validated on load; one FAIL line per bad row.
- Timing uses `performance.now()` and reports raw numbers, not machine-specific
  pass/fail thresholds; quality floors live in baseline JSON.
- The stress corpus stays separate from `evals/routing/cases.tsv` so the
  existing rank floor and routing eval count do not drift.

## Test plan

- `bash evals/stress/run.sh --self-test` — metric, baseline and live-grader
  mutations fail as expected.
- `bash evals/stress/run.sh` — prints quality and runtime numbers, exits 0.
- `bash evals/stress/run.sh --check` — passes against the recorded baseline.
- `bash evals/stress/run.sh --full` — full suite and inventory pass, times
  reported.
- `bash scripts/test.sh` — exit 0 with the seven pass lines.

## Acceptance criteria

- [ ] `bash evals/stress/run.sh` reports conversion rates for base routing,
      curated stress cases and generated variants, per-category stress
      conversion, eval coverage, router build time, corpus time, load-test
      throughput and p50/p95/p99 latency.
- [ ] `--full` runs `bash scripts/test.sh` and
      `bash evals/skills/run.sh --inventory`, reporting pass lines and duration.
- [ ] `--check` fails when a baseline quality floor is not met; baseline JSON
      exists and matches the measured quality.
- [ ] `--prepare` / `--verify` grade a live stress routing run including
      `none` rejection and elapsed-time throughput.
- [ ] `--self-test` passes and is invoked by `evals/run.sh`; `bash
      scripts/test.sh` exits 0 with seven pass lines.

## Out of scope

- No model API calls in the automated benchmark: quality automation uses the
  deterministic TF-IDF router proxy; real-model quality stays in the live
  prepare/verify mode.
- No hard fail on wall-clock runtime: timing is a reported benchmark, not a
  flaky CI gate.
- No video-notes or model-switch checks.
