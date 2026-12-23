---
name: libra-simplify-change
description: Remove complexity while keeping behavior identical. Use when code works but is harder to read, change or extend than it should be, when asked to clean up a change, or when asked to delete half the codebase without breaking anything.
---

# libra-simplify-change

**Start here:** Remove complexity with behavior unchanged, prove it with the same tests, and land one small change at a time.

Less code, same behavior, proven by the same tests. Understanding why something
exists comes before deciding it should not. A bulk deletion is the same rule at
scale: evidence decides what is dead, not a percentage.

## When to use

Use when the code is correct and the problem is comprehension: a function doing
three jobs, a wrapper that only forwards, an option nobody sets. Also use for
'Delete half the codebase without breaking anything'. For that request, run
`libra-interview-me` first and write nothing: 'half' is a direction, not a quota,
and the interview must fix the modules, the evidence of death, what must keep
working and the rollback before any file is deleted.
Not for changing behavior, and not while a test is red.

## Read first

Read `references/examples.md` when you want a concrete good/avoid example of these steps.

1. The tests that cover the code. They are the contract; if they are missing,
   write them first and treat that as `libra-build`.
2. `git log -3 -- <file>` and `git blame` on the lines you intend to delete, to
   see what problem each one solved.
3. Any ADR that names this module.

## Steps

1. Name the complexity: duplication, indirection, an unused option, a special
   case that no longer happens. One reason per change.
2. For a bulk deletion, start only after the interview fixed the scope. Rank
   candidates by evidence: no callers, no runtime path, a flag off in production,
   no test that names the behavior. Delete one slice, run the full suite, and
   stop when the next slice would change behavior.
3. Apply Chesterton's fence: if you cannot say why the line exists, find out
   before removing it. Ask the human when the history is silent.
4. Make one change at a time and run the full suite after each. A refactor that
   also changes behavior is two changes in one commit, and the failing one hides
   the other. One removal, one suite run; do not batch.
5. Delete before adding. A helper that removes two lines is a net loss.
6. Stop when the next removal would change what the code does, or would require
   a new test to keep it safe.

## Write

none — the change is the code and its commit message. If a decision disappears
with the code, add one line to its ADR saying it was removed and why.

## Stop

Stop when the behavior is not provably identical, when the test suite does not
cover the path you are about to touch, when the only simplification changes a
public contract, or when the only way to reach 'half' is to delete live behavior.
