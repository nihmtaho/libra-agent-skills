---
title: Lightweight-model tuning for routing and skill starts
updated: 2026-12-21
spec: ../specs/lightweight-model-tuning.md
---
# Lightweight-model tuning for routing and skill starts

## Goal

Make the 30-skill set easier for a lightweight model such as
`deepseek-v4.1-flash#low` to route and follow: concise trigger-first
descriptions, a one-line `**Start here:**` action in every skill, and a live
three-run gate that proves the change.

## Architecture

Descriptions stay in the `SKILL.md` frontmatter (one source) and are copied
into stress/live and routing sandboxes from there. Each `SKILL.md` gets one
imperative start line after its H1 without removing existing rules or
contract anchors. `evals/stress/run.mjs` gains a deterministic live gate over
three recorded run directories and a `live-baseline.json`; `--self-test`
proves it fails on short or weak runs. Three consecutive sub-agent runs of
`deepseek-v4.1-flash#low` are recorded in `evals/stress/RESULTS.md`.

## Tech Stack

Markdown skills and docs; Node ESM benchmark/gate; Bash wrapper; existing
routing/contract/rank checks; sub-agent live runs with
`opencode-go/deepseek-v4.1-flash` at low reasoning effort.

## Spec

[the spec](../specs/lightweight-model-tuning.md)

## Global Constraints

- Keep `scripts/check.sh`, `scripts/test-routing.sh`, rank floor 89 and
  `scripts/test.sh` green.
- Preserve all existing eval anchors, headings, references and the 30-skill
  menu.
- Do not lower deterministic floors in `evals/stress/baseline.json` without a
  written reason; update only after measuring.
- Live gate stays model-free; live runs happen outside via sub-agents.

## Review Focus

- Trigger-first descriptions still match every route in `test-routing.sh` and
  never include an out-of-set domain phrase.
- `**Start here:**` appears exactly once in all 30 skills and is the first
  body line after H1.
- `--live-gate` rejects fewer/more than three runs, missing `answers.tsv`, and
  any run below overall/mapped/none floors; self-test covers each failure.
- Three low-effort live runs pass the gate; results record model, effort,
  concurrency, elapsed time, missed cases and thresholds.

## File Structure

- `skills/*/SKILL.md` — descriptions and `**Start here:**` lines.
- `evals/stress/run.mjs`, `evals/stress/live-baseline.json`,
  `evals/stress/README.md`, `evals/stress/RESULTS.md`, `evals/README.md`.
- `evals/stress/baseline.json` — refreshed deterministic quality floors.
- `docs/specs/lightweight-model-tuning.md`, this plan, task file,
  `docs/adr/0020-lightweight-model-descriptions-and-live-gate.md`,
  `docs/PROJECT.md`, `README.md`, `CHANGELOG.md`.

<a id="task-1"></a>
### Task 1: Rewrite descriptions and add Start here lines

**Interfaces:** Consumes: the 30 `skills/*/SKILL.md` files. Produces:
trigger-first descriptions with preserved route phrases and one
`**Start here:**` line per skill.

1. Update the overlapping descriptions first: start, rewrite-request,
   interview-me, idea-refine, debugging, api, frontend, ci-cd; then pass over
   the remaining descriptions for trigger-first wording.
2. Add one `**Start here:**` imperative line under each skill H1; remove
   nothing else.
3. Run `bash scripts/check.sh`, `bash scripts/test-routing.sh`,
   `node scripts/check-routing-rank.mjs` and fix any route/rank regression.

<a id="task-2"></a>
### Task 2: Add the live three-run gate and refresh baselines

**Interfaces:** Consumes: `evals/stress/run.mjs` and baseline files. Produces:
`--live-gate`, `live-baseline.json`, self-test coverage and docs.

1. Add `--live-gate <dir1> <dir2> <dir3>` grading three recorded runs against
   `live-baseline.json` (model, effort, run count, overall/mapped/none floors).
2. Extend `--self-test` for short run list, missing answers, below-floor run
   and passing three run dirs.
3. Measure deterministic stress quality with `--write-baseline`; keep or raise
   `baseline.json` floors.
4. Document the gate in `evals/stress/README.md` and `evals/README.md`.

<a id="task-3"></a>
### Task 3: Run three live low-effort runs and close

**Interfaces:** Consumes: tasks 1-2. Produces: three live run records, gate
pass, updated results and closed feature.

1. Prepare three sandboxes and run five parallel
   `opencode-go/deepseek-v4.1-flash` sub-agents at low effort on each.
2. Verify each with `evals/stress/run.sh --verify`, record elapsed time and
   run `bash evals/stress/run.sh --live-gate <run1> <run2> <run3>`.
3. Record all three runs and the gate result in `evals/stress/RESULTS.md`.
4. Update `README.md`, `CHANGELOG.md`, `docs/PROJECT.md`, remove the task file
   and run `bash scripts/test.sh`.
