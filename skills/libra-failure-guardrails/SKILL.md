---
name: libra-failure-guardrails
description: Add the cheapest guard that stops a fixed failure from returning. Use when a bug was fixed and needs a regression test, or when the same mistake keeps coming back.
---

# libra-failure-guardrails

**Start here:** Name the failure class, add the cheapest guard that fails without the fix, prove it red then green, and save human corrections as one checkable lesson.

A fix removes today's symptom. A guard makes the next occurrence fail loudly
instead of reaching a human. The cheapest guard that catches the class wins.

## When to use

Use after `libra-debugging-and-error-recovery` has proved the cause and the fix is in hand, when the
human says "make sure this cannot come back", or when the same failure returned
twice. Use also when the human says a result is wrong, or corrects the same
thing twice: a miss is a failure class, not noise. Not for finding the cause, and not for the first failing test that drives
new behaviour: those are `libra-debugging-and-error-recovery` and `libra-test-driven-development`.

## Read first

Read `references/examples.md` when you want a concrete good/avoid example of these steps.

1. The reproduction or failing test, and the fix diff.
2. `docs/CONSTRAINTS.md`, so the guard meets the bar instead of lowering it.
3. The nearest existing test or check for the same surface, and the command that
   runs it.
4. `AGENTS.md` `## Rules that outlive a session`, and `docs/PROJECT.md`
   `## Taste & glossary` when the correction is taste, so a repeated lesson is
   found before a new one is added.

## Steps

1. Name the failure class in one line: input, state or timing that made it
   possible. One example is a bug; a class is what a guard can catch. For a
   correction from the human, first write back what they wanted versus what you
   built, in two lines, before editing.
2. Choose the cheapest guard that fails without the fix: regression test, then
   assertion or validation, then type or lint rule, then a written check. A test
   pins behaviour; a validation stops bad data; a rule stops the pattern.
3. Prove the guard red: revert the fix, run the guard, see it fail for the named
   class, then reapply the fix. A guard that passes without the fix proves
   nothing.
4. Add the guard where the class enters, not only where it surfaced. One guard is
   enough; a second for the same class is noise.
5. Run the full suite and the guard's own command. Put the red and green output
   in the commit body when the why is not obvious.
6. A guard that needs a human checklist is the last resort: hand the checklist to
   `libra-constraint-driven-development` and name who checks it.
7. For a correction (a lesson): fix the miss, then save the correction as one
   checkable line under `AGENTS.md` `## Rules that outlive a session` when it
   is a working rule, or a taste line under `docs/PROJECT.md`
   `## Taste & glossary` when it is taste. Tell the human which line you saved.
   A line nobody can check is a mood, not a lesson.

## Write

The test, assertion, validation or config that holds the guard, `AGENTS.md` for
a lesson learned from a correction, and `docs/PROJECT.md` for a taste line or a
changed feature row. Run `bash scripts/check-docs.sh docs/PROJECT.md` and fix
every FAIL; no script: say so in one line and continue.

## Stop

Stop when the fix is not proved, when no guard can fail without the fix, or when
the cheapest guard would lower the existing bar. Say which, and leave the bug
fixed but unguarded rather than add a test that cannot fail.
Stop also when a correction contradicts a recorded rule: show both lines and ask
which one wins instead of keeping two rules.
