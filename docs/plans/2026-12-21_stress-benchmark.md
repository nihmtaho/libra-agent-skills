---
title: Full stress benchmark for quality conversion and runtime
updated: 2026-12-21
spec: ../specs/stress-benchmark.md
---
# Full stress benchmark for quality conversion and runtime

## Goal

Give the repository one runnable stress benchmark that measures skill quality
conversion and runtime under load, with a comparable baseline and a live
routing mode for real-model runs.

## Architecture

`lib/routing.mjs` owns the TF-IDF router shared with the rank ratchet.
`evals/stress/cases.tsv` holds 40 curated stress requests. `evals/stress/run.mjs`
loads base routing cases and the stress corpus, scores conversion and coverage,
times a load test, optionally times the full suite and inventory, checks quality
floors, and prepares or verifies a live routing sandbox. A shell wrapper invokes
it; `evals/run.sh` runs its self-test.

## Tech Stack

Node ESM standard library, Bash wrapper, JSON baseline and Markdown report/readme.

## Spec

[the spec](../specs/stress-benchmark.md)

## Global Constraints

- No new dependencies and no model calls in the automated suite.
- Existing routing cases, rank floor and seven pass lines stay unchanged.
- The stress self-test runs inside `evals/run.sh`.
- Quality floors are recorded from a measured run; runtime is informational.

## Review Focus

- Conversion rates count only expected mapped cases in deterministic mode and
  treat `none` separately, never as a made-up threshold.
- Load-test latency uses real per-request timings and reports p50/p95/p99 and
  throughput.
- `--full` fails when `scripts/test.sh` or inventory fails and prints both
  durations and the seven pass lines.
- Live verify grades mapped conversion and `none` rejection, and computes
  throughput from `--elapsed-ms`.

## File Structure

- `docs/specs/stress-benchmark.md`, this plan, `docs/tasks/stress-benchmark.md`.
- `docs/adr/0019-stress-benchmark-quality-and-runtime.md`.
- `lib/routing.mjs`, `scripts/check-routing-rank.mjs`.
- `evals/stress/cases.tsv`, `evals/stress/run.mjs`, `evals/stress/run.sh`,
  `evals/stress/prompt.md`, `evals/stress/baseline.json`,
  `evals/stress/README.md`.
- `evals/run.sh`, `evals/README.md`, `docs/PROJECT.md`, `CHANGELOG.md`,
  `README.md`.

<a id="task-1"></a>
### Task 1: Share the router and build the stress corpus and runner

**Interfaces:** Consumes: skills, base routing cases. Produces: shared router,
40 stress cases, deterministic benchmark, live prepare/verify and self-test.

1. Extract `lib/routing.mjs` and point `scripts/check-routing-rank.mjs` at it.
2. Write `evals/stress/cases.tsv` across the seven stress categories.
3. Write `evals/stress/run.mjs` and `evals/stress/run.sh` for benchmark,
   `--json`, `--full`, `--check`, `--write-baseline`, `--prepare`, `--verify`
   and `--self-test`.
4. Add `evals/stress/prompt.md` for the live sandbox.

<a id="task-2"></a>
### Task 2: Record the baseline, document and wire the self-test

**Interfaces:** Consumes: the runner from task 1. Produces: quality baseline,
usage docs and the self-test call inside `evals/run.sh`.

1. Run `bash evals/stress/run.sh --write-baseline` and inspect the printed
   quality and runtime numbers.
2. Write `evals/stress/README.md` defining conversion, top-3, coverage and
   runtime metrics with every command.
3. Call `bash evals/stress/run.sh --self-test` from `evals/run.sh`.
4. Add the stress section to `evals/README.md` and the state file command list.

<a id="task-3"></a>
### Task 3: Run the full benchmark and close the record

**Interfaces:** Consumes: tasks 1-2. Produces: measured full stress report,
changelog entry, closed feature row and green suite.

1. Run `bash evals/stress/run.sh --check` and `bash evals/stress/run.sh --full`.
2. Record the measured numbers in `docs/PROJECT.md` or the final report.
3. Update `README.md`, `CHANGELOG.md` and `docs/PROJECT.md`; remove the task
   file and mark the feature done.
4. Run `bash scripts/test.sh` and `bash evals/skills/run.sh --inventory`.
