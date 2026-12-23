---
name: libra-debugging-and-error-recovery
description: Diagnose a failure whose cause is unknown, then fix the cause once. Use when a test fails, a build breaks, behavior contradicts expectation, or a performance target asks for 100x faster; use after a long or angry report is rewritten.
---

# libra-debugging-and-error-recovery

**Start here:** Reproduce the failure, find the cause, fix it once, prove it with the test or benchmark, then add a guard.

Five steps, in order. The point is that the fix follows the cause, not the
symptom, and that the same defect cannot come back quietly. A performance target
has the same shape: the failure is measured time, and the cause is where it goes.

## When to use

Use when something that should work does not: a failing test, a broken build, an
error in a log, a wrong result, or a performance target such as 'Make this 100x
faster'. When 'this', the workload, the baseline or the target is missing, run
`libra-interview-me` first and write nothing; a speedup nobody can reproduce is a
guess.
Not when the behavior is merely undesigned; that is `libra-spec-driven-development`.

## Read first

Read `references/examples.md` when you want a concrete good/avoid example of these steps.

1. The failing command and its full output, not the summary.
2. `docs/PROJECT.md` `## Run & verify`, to make sure you are running the
   project's own command and not a guess.
3. The task file box that was being worked on when it broke.
4. For a performance target, the baseline: the exact command, workload, machine
   and number before any change.
5. `references/shared/performance.md` for a performance target; `references/triage.md` and `references/fallback-instrumentation.md` when a failure will not reproduce.
6. `references/shared/agent-first.md` when a tool's exit code or output shape
   is part of the evidence.

## Steps

1. Reproduce with the smallest command that shows the defect, and paste the exact
   output. For performance, the same benchmark command is the reproduction, and
   the number is the output. If it does not reproduce, say so and stop; a fix
   without a reproduction is a guess.
2. Narrow with evidence: bisect by input, by path, by commit, or profile until one
   hot path remains. State what the evidence rules out after each step.
3. Shrink to the smallest case that still fails. A one-line reproduction is worth
   ten paragraphs of theory.
4. Fix the cause once, in the code path all callers share. For performance, that
   is the hot path the profile named, not the code that looks slow. Patching each
   caller is how one bug becomes three. If the test is the cause, fix the test,
   not the source. Apply the fix in this session; a proposal is not a fix.
5. Add the regression test that fails before the fix and passes after. Prove it
   red on the parent commit: revert the fix, run the guard, see the failure for
   the reason the bug is real, then reapply. If you did not watch it fail, you do
   not know it tests the defect. For performance, the test is the benchmark: it
   misses the target before and meets it after, and the number goes in the task
   file. A class that returned twice also gets `libra-failure-guardrails`; this
   skill fixes the cause once.
6. For a performance attempt, a neutral result is a revert: keep the change only
   when it beats run-to-run variance and the tests stay green. Record every
   reverted attempt with its command, numbers and revert reason in the task file
   or a ledger.

## Write

The regression test, and the one line in `docs/tasks/<feature>.md` that records
what was actually wrong when it is not obvious from the test name.

Run `bash scripts/check-docs.sh <the file you wrote>` and fix every FAIL before
you finish; no script in the project: say so in one line and continue.

## Stop

Stop and report when the cause is a design decision rather than a defect, when
the only way to green is to weaken a test or disable a check, or when the fix
would change behavior outside the task's scope.
