# Stress benchmark

One command answers two questions: how well does the set convert hard requests
into the right skill, and how long does the check pipeline take under load?

```bash
bash evals/stress/run.sh                 # quality + runtime benchmark
bash evals/stress/run.sh --check         # fail when quality drops below baseline.json
bash evals/stress/run.sh --json          # machine-readable result
bash evals/stress/run.sh --load 20000    # larger load test
bash evals/stress/run.sh --full          # also time scripts/test.sh and eval inventory
bash evals/stress/run.sh --live-gate <run1> <run2> <run3>  # require 3 consecutive live runs above floors
bash evals/stress/run.sh --self-test     # prove the metric and baseline checks can fail
```

## Metrics

- **Conversion rate**: share of mapped cases whose expected skill is ranked #1
  by the shared TF-IDF router. `base` runs over `evals/routing/cases.tsv`;
  `stress` runs over the 40 curated cases in `cases.tsv`; `variants` adds
  prefix, suffix, long and bilingual noise to every mapped case; `top-3` counts
  the expected skill anywhere in the first three.
- **Stress categories**: `long`, `noisy`, `multi`, `ambiguous`, `injection`,
  `rewrite` and `out-of-set`. `out-of-set` rows expect `none` and are unscored
  by the deterministic proxy; the live mode grades them.
- **Eval coverage**: skills with at least two per-skill cases, total cases and
  total expectations across `evals/skills/*/evals.json`.
- **Runtime**: router build, corpus grade, eval coverage scan, load-test
  throughput and p50/p95/p99 per-request latency; `--full` adds wall-clock
  time for `scripts/test.sh` and `evals/skills/run.sh --inventory`.

## Baseline

`baseline.json` records the quality floors measured on 2026-12-23:
base 89.74%, stress 84.85%, variants 84.03%, top-3 94.87%/87.88%/92.36%,
30/30 skills with evals, 105 cases, 408 expectations. `--check` fails when any
number drops. Update it deliberately with `--write-baseline` after an
intentional change.

`live-baseline.json` records the lightweight live gate for
`opencode-go/deepseek-v4.1-flash` at `low` reasoning effort: three consecutive
runs, each at or above 97.67% overall, 97.22% mapped conversion and 92.86%
`none` rejection. `--live-gate <run1> <run2> <run3>` grades exactly three
recorded run directories and exits non-zero for a short list, missing answers
or any run below a floor.

Runtime numbers are reported, not gated: machine speed and background load
change them. Compare repeated runs on the same machine.

## Live routing run

The automated benchmark uses the deterministic TF-IDF proxy; a real-model stress
run uses the same sandbox pattern as `evals/routing`:

```bash
bash evals/stress/run.sh --prepare --model <model> --effort <level>
# ... an agent session reads prompt.md, descriptions.txt and requests.tsv,
#     then writes answers.tsv in the printed sandbox ...
bash evals/stress/run.sh --verify <sandbox> --elapsed-ms <n>
```

`--prepare` writes all 46 base cases and 40 stress cases. `--verify` grades
mapped conversion, `none` rejection, overall accuracy and per-category counts;
passing `--elapsed-ms` adds requests per second and milliseconds per request.
The sandbox `requests.tsv` carries only `<id><TAB><request>`; expected
categories stay in `cases.tsv` and `--verify`, never in the model's sandbox.
`--prepare` writes `meta.json` with the model and reasoning effort the operator
ran; `--elapsed-ms` must be positive.
After three consecutive runs, pass their directories to `--live-gate`.
The gate requires three distinct real directories, each with `meta.json`
matching `live-baseline.json`'s model and effort plus an `answers.tsv` above
every numeric floor; a missing, unreadable or mismatched `meta.json`, an
invalid baseline or a repeated directory fails.
Recorded live runs live in `RESULTS.md`.
