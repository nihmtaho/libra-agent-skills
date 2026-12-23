# Examples: libra-failure-guardrails

Concrete shapes of a guard and a human correction turned into a lesson.

## Good

```text
Failure class: retry count lost when the worker restarts mid-upload.
Guard: one regression test that restarts the worker with a job row at retry 2.
Red: revert the fix, run the guard -> fails with "expected retry 3, got 1".
Green: reapply the fix -> guard and full suite pass.

Correction:
  Wanted: the save button stays left of Cancel.
  Built: save moved to the right.
  Saved lesson in AGENTS.md: "Keep the primary Save button left of Cancel."
```

## Avoid

```text
- "Please be more careful next time" saved as a lesson — nobody can check it.
- A second guard for the same failure class because the first looked lonely.
- A regression test that passes before the fix is reverted.
```

Fix the miss first, then save the lesson and say which line was saved.
