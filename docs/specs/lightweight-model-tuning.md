---
title: Tune routing descriptions and skill starts for lightweight models
updated: 2026-12-23
---
# Tune routing descriptions and skill starts for lightweight models

## Problem

The 30 descriptions contain overlapping broad phrases, and long skills
front-load rationale before the first action. An initial live run with
`opencode-go/deepseek-v4.1-flash` exposed expected categories in the sandbox
and was invalid. After fixing the sandbox, adding model/effort metadata and
rewriting descriptions trigger-first, three corrected low-effort runs scored
100% each. A contributor needs a gate that proves three consecutive distinct
runs from the named model and effort.

## Use cases

1. A lightweight model routes `deepseek-v4.1-flash#low` requests to the right
   skill more reliably: ambiguous vs widen, rewrite before debugging/start,
   API contract vs start, and out-of-set rejection vs frontend or CI/CD.
2. Every skill opens with a one-line `**Start here:**` action a low-effort
   model can follow before the detailed prose.
3. A contributor runs
   `bash evals/stress/run.sh --live-gate <run1> <run2> <run3>` and fails unless
   three distinct live routing run directories each carry matching
   `meta.json` (model and effort) and meet the floors in
   `evals/stress/live-baseline.json`.
4. Three consecutive live runs of `opencode-go/deepseek-v4.1-flash` at low
   reasoning effort pass the gate and are recorded in
   `evals/stress/RESULTS.md`.

## Structure

- `skills/*/SKILL.md` descriptions — trigger-first, concise routing text for
  the overlapping skills (`libra-start`, `libra-rewrite-request`,
  `libra-interview-me`, `libra-idea-refine`,
  `libra-debugging-and-error-recovery`, `libra-api-and-interface-design`,
  `libra-frontend-ui-engineering`, `libra-ci-cd-and-automation`) and a
  consistency pass over all 30 descriptions.
- `skills/*/SKILL.md` body — `**Start here:**` one-line first action under each
  H1, before the existing rationale and steps.
- `evals/stress/run.mjs` — `--prepare` writes `meta.json` (model, effort) and
  two-column `requests.tsv`; `--live-gate <dirs...>` grades 3 distinct live
  runs against `evals/stress/live-baseline.json`; self-test proves duplicate
  dirs, missing/mismatched meta, wrong runs and short lists fail.
- `evals/stress/live-baseline.json` — model, reasoning effort, run count and
  quality floors for the lightweight live gate.
- `evals/stress/README.md`, `evals/stress/RESULTS.md`, `evals/README.md` —
  gate usage and recorded runs.
- `evals/stress/baseline.json` — deterministic quality floors refreshed after
  the description changes; quality may not regress.
- `docs/PROJECT.md`, `CHANGELOG.md`, `README.md`,
  `docs/adr/0020-lightweight-model-descriptions-and-live-gate.md` — record.

## Code style

- Descriptions keep the `Use when` phrase, contain no `: `, stay on one line,
  and keep every phrase the routing fixtures match in `scripts/test-routing.sh`.
- No description may contain the seven out-of-set domain phrases checked by
  `scripts/test-routing.sh`.
- `**Start here:**` lines are one imperative sentence, no new headings, no
  removal of existing contract rules.
- The live gate stays deterministic and model-free; sub-agents run the live
  model outside the script and the gate grades the recorded answers.

## Test plan

- `bash scripts/test-routing.sh` — every route still matches one description.
- `node scripts/check-routing-rank.mjs` — rank-1 rate stays at or above 89%.
- `bash evals/stress/run.sh --self-test` — live-gate and metric mutations fail.
- `bash evals/stress/run.sh --check` — deterministic floors met.
- `bash evals/stress/run.sh --live-gate <run1> <run2> <run3>` — three
  consecutive `deepseek-v4.1-flash#low` runs pass the recorded floors.
- `bash scripts/test.sh` — exit 0 with the seven pass lines.

## Acceptance criteria

- [ ] Every one of the 30 skills starts with a single `**Start here:**` line.
- [ ] The overlapping descriptions above are trigger-first and fixed for the
      known live misses while preserving routing tests and the rank floor.
- [ ] `--live-gate` requires exactly three distinct real run directories with
      `meta.json` matching the baseline model and effort, and fails when any
      run falls below `live-baseline.json`; `--self-test` proves short lists,
      duplicate directories, missing/mismatched meta and failing runs fail.
- [ ] Three consecutive live runs of `opencode-go/deepseek-v4.1-flash` at low
      reasoning effort pass the corrected gate at 100% overall, 100% mapped
      conversion and 100% `none` rejection in each run, and all three runs are
      recorded in `RESULTS.md`.
- [ ] Deterministic quality floors do not regress; `bash scripts/test.sh`
      exits 0 with seven pass lines.

## Out of scope

- No model API call inside `evals/stress/run.mjs`; sub-agent live execution
  stays manual and recorded.
- No new skill and no change to the 30-skill menu or routing table.
- No hard runtime timeout in CI; elapsed time stays reported evidence.
