# Examples: libra-pr-review

Concrete shape of a fresh-session merge gate.

## Good

```text
Fresh session; the author session is not this one.
$ git rev-parse HEAD
4f2a9c1b8e7d6a5f0e9d8c7b6a5f4e3d2c1b0a9f
$ bash scripts/test.sh
... (real output; no skips)

Read the full diff and callers; five axes checked; bar not lowered.
Verdict: PASS 4f2a9c1b8e7d6a5f0e9d8c7b6a5f4e3d2c1b0a9f
```

Before returning, run `git rev-parse HEAD` again; if it changed, stop and
re-review the new sha.

## Avoid

```text
- I wrote this branch, so I reviewed it myself.
The previous commit passed, so I reuse that PASS for the new one.
The test is skipped, but everything else is green: PASS.
```

`PASS <full sha>` only when the check is green, no finding is blocking and the
state docs are true; otherwise return `FAIL` with the blocking list.
