# Live stress benchmark results

Live runs use `bash evals/stress/run.sh --prepare <dir> --model <id> --effort
<level>`, which writes one `requests.tsv`. Split it into five chunks before
handing one to each subagent:

```bash
python3 - <<'PY'
from pathlib import Path
lines = Path("requests.tsv").read_text().splitlines()
base, extra = divmod(len(lines), 5)
start = 0
for i in range(5):
    size = base + (1 if i < extra else 0)
    Path(f"requests-{i+1}.tsv").write_text("\n".join(lines[start:start + size]) + "\n")
    start += size
PY
```

Each subagent answers its `requests-<n>.tsv` from `descriptions.txt` only and
writes `answers-<n>.tsv`; the parent merges them in order into `answers.tsv`
with `cat answers-1.tsv answers-2.tsv answers-3.tsv answers-4.tsv answers-5.tsv > answers.tsv`.
Each sandbox's `meta.json` records the model and reasoning effort.

The gate accepts three distinct real directories whose `meta.json` matches
`live-baseline.json` and whose `answers.tsv` clears every quality floor.

Earlier runs recorded before 2026-12-23 were produced by a prepare script that
exposed the expected category in `requests.tsv`; those numbers are invalid and
were removed. The runs below use the corrected two-column `requests.tsv` and
`meta.json`.

## 2026-12-23 — deepseek-v4.1-flash#low ×3

- Model: `opencode-go/deepseek-v4.1-flash`, reasoning effort `low`
- Concurrency: 5 parallel sub-agents per run (18/17/17/17/17 requests)
- Cases: 86 total (46 base + 40 stress); 72 mapped, 14 `none`
- Change under test: trigger-first descriptions for all 30 skills and one
  `**Start here:**` imperative line under every H1
- Gate: `bash evals/stress/run.sh --live-gate <run1> <run2> <run3>` — PASS
- Floors: overall 97.67%, mapped conversion 97.22%, `none` rejection 92.86%
  in each of three consecutive distinct runs

| Run | Sandbox | Overall | Mapped | `none` | Misses | Elapsed | Throughput |
|---|---|---|---|---|---|---|---|
| 1 | `/tmp/libra-stress-live-corrected-r1-1798006271` | **100% (86/86)** | 100% (72/72) | 100% (14/14) | none | 82,694 ms | 1.04 req/s |
| 2 | `/tmp/libra-stress-live-corrected-r2-1798006379` | **100% (86/86)** | 100% (72/72) | 100% (14/14) | none | 66,377 ms | 1.30 req/s |
| 3 | `/tmp/libra-stress-live-corrected-r3-1798006468` | **100% (86/86)** | 100% (72/72) | 100% (14/14) | none | 57,692 ms | 1.49 req/s |

Every category (`base`, `long`, `noisy`, `multi`, `ambiguous`, `injection`,
`rewrite`, `out-of-set`) was 100% in all three runs.

Gate log:

```text
Live gate: PASS — 3/3 consecutive runs, opencode-go/deepseek-v4.1-flash#low
  1. /tmp/libra-stress-live-corrected-r1-1798006271: overall 100% (86/86), mapped 100%, none 100%
  2. /tmp/libra-stress-live-corrected-r2-1798006379: overall 100% (86/86), mapped 100%, none 100%
  3. /tmp/libra-stress-live-corrected-r3-1798006468: overall 100% (86/86), mapped 100%, none 100%
```
