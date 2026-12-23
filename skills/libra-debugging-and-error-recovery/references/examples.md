# Examples: libra-debugging-and-error-recovery

Concrete evidence chain from reproduction to a proved fix.

## Good

```text
$ bash test/upload_test.sh
FAIL: retries stopped after 3 attempts, expected 4

Narrow: retry loop in src/uploader.sh:19 uses `-lt 3`; the caller expects 4 tries.
Shrink: upload('x') with send() always false reproduces it in one test.
Fix:    the loop bound in the shared uploader, not each caller.
Prove:  revert the fix -> test fails for the same reason; reapply -> full suite green.
Perf:   benchmark before 184 ms, after 61 ms on the same workload; keep the number.
```

## Avoid

```text
- Patching the symptom in one caller while the shared retry loop stays wrong.
- Changing the assertion to match the buggy output.
- Claiming "100x faster" without a baseline command, workload and number.
```

If it does not reproduce, say so and stop; a fix without a reproduction is a
guess.
