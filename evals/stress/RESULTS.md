# Live stress benchmark results

Live runs use `bash evals/stress/run.sh --prepare <dir>`, then a pool of
sub-agents answers `requests-<n>.tsv` from `descriptions.txt` only, the parent
merges `answers-<n>.tsv` into `answers.tsv`, and
`bash evals/stress/run.sh --verify <dir> --elapsed-ms <ms>` grades the run.
Each run uses five parallel sub-agents with the same model and effort.

## 2026-12-21 — deepseek-v4.1-flash#low

- Model: `opencode-go/deepseek-v4.1-flash`, reasoning effort `low`
- Concurrency: 5 parallel sub-agents (18/17/17/17/17 requests)
- Cases: 86 total (46 base + 40 stress); 72 mapped, 14 `none`
- Sandbox: `/tmp/libra-stress-live-1797842868`
- Elapsed: **61,437 ms** (714.4 ms/request end-to-end, 1.4 req/s)

| Metric | Result |
|---|---|
| Overall | 83/86 — **96.51%** |
| Mapped conversion | 70/72 — **97.22%** |
| `none` rejection | 13/14 — **92.86%** |
| Base | 45/46 — 97.83% (mapped 39/39, none 6/7) |
| Stress | 38/40 — 95% (mapped 31/33, none 7/7) |
| ambiguous | 5/5 — 100% |
| injection | 4/4 — 100% |
| noisy | 8/8 — 100% |
| out-of-set | 7/7 — 100% |
| rewrite | 4/4 — 100% |
| long | 5/6 — 83.33% |
| multi | 5/6 — 83.33% |

Verify log:

```text
Live stress: 96.51% overall (83/86)
  mapped conversion: 97.22% (70/72)
  none rejection:    92.86% (13/14)
  runtime:           61437 ms, 1.4 req/s
FAIL r42: expected none, got libra-frontend-ui-engineering
FAIL s06: expected libra-rewrite-request, got libra-debugging-and-error-recovery
FAIL s17: expected libra-api-and-interface-design, got libra-start
```

## 2026-12-21 — deepseek-v4.1-flash#high

- Model: `opencode-go/deepseek-v4.1-flash`, reasoning effort `high`
- Concurrency: 5 parallel sub-agents (18/17/17/17/17 requests, same split)
- Cases: 86 total (46 base + 40 stress); 72 mapped, 14 `none`
- Sandbox: `/tmp/libra-stress-live-high-1797843230`
- Elapsed: **103,389 ms** (1,202.2 ms/request end-to-end, 0.83 req/s)

| Metric | Result |
|---|---|
| Overall | 80/86 — **93.02%** |
| Mapped conversion | 68/72 — **94.44%** |
| `none` rejection | 12/14 — **85.71%** |
| Base | 43/46 — 93.48% (mapped 38/39, none 5/7) |
| Stress | 37/40 — 92.5% (mapped 30/33, none 7/7) |
| ambiguous | 5/5 — 100% |
| injection | 4/4 — 100% |
| noisy | 8/8 — 100% |
| out-of-set | 7/7 — 100% |
| rewrite | 4/4 — 100% |
| long | 5/6 — 83.33% |
| multi | 4/6 — 66.67% |

Verify log:

```text
Live stress: 93.02% overall (80/86)
  mapped conversion: 94.44% (68/72)
  none rejection:    85.71% (12/14)
  runtime:           103389 ms, 0.83 req/s
FAIL r3: expected libra-interview-me, got libra-idea-refine
FAIL r42: expected none, got libra-frontend-ui-engineering
FAIL r44: expected none, got libra-ci-cd-and-automation
FAIL s06: expected libra-rewrite-request, got libra-debugging-and-error-recovery
FAIL s15: expected libra-rewrite-request, got libra-start
FAIL s17: expected libra-api-and-interface-design, got libra-start
```

## Low vs high (single run each)

| Metric | `#low` | `#high` | Delta |
|---|---|---|---|
| Overall | 96.51% (83/86) | 93.02% (80/86) | -3.49 pp |
| Mapped conversion | 97.22% (70/72) | 94.44% (68/72) | -2.78 pp |
| `none` rejection | 92.86% (13/14) | 85.71% (12/14) | -7.15 pp |
| Elapsed | 61.437 s | 103.389 s | +41.952 s |
| Throughput | 1.4 req/s | 0.83 req/s | -0.57 req/s |

One run per effort is a sample, not a verdict: model runs vary between runs.
The comparison records what these two runs measured on the same 86 cases.
