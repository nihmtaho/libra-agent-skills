---
name: libra-incremental-implementation
description: Land work in thin slices that each leave the project working, behind a flag when a slice is risky. Use when a task is too big or too risky to land safely, or when a change needs a rollback path.
---

# libra-incremental-implementation

**Start here:** Cut work into thin green slices, one commit each; ask feedback after a working slice, polish one detail per pass, and keep risky partials behind a flag.

A change that can only land whole cannot be reviewed, cannot be rolled back, and
teaches nothing until it is done. This skill cuts it so every slice is a working
project.

## When to use

Use when a task will not fit in one sitting, when a slice would be user-visible
before it is finished, when a migration must run beside the old path, or when a
change is expensive to undo.
Not for a change that is already one file and one commit: write it, test it, land
it.

## Read first

Read `references/examples.md` when you want a concrete good/avoid example of these steps.

1. `docs/tasks/<feature>.md` — the task's `Done means:` and what is already
   ticked.
2. `docs/specs/` — the shape the finished thing must have, so the slices add up
   to it.
3. Existing flags in the code. Reuse the mechanism the project already has; a
   second flag system is a second thing to delete.
4. `references/definition-of-done.md` when deciding whether a slice, the feature or the release is done.
5. `references/polish.md` when the core works and the next passes are polish.

## Steps

1. Cut the task into slices that each leave the suite green and the app running.
   A slice that needs two days before anything is green is not a slice: cut again.
2. Order by value and by risk, smallest reversible piece first, with the rollback
   path named before the change. A risky migration is sliced, not refused. The
   slice that proves the idea works comes before the slice that polishes it.
3. After a slice makes a working version the human can try, ask one feedback
   question: "What did you try, and what would you change first?" Their answer
   is the next slice or a lesson; never polish past it.
4. Once the core works and the human has tried it, polish in small passes per
   `references/polish.md`: one detail per pass and per commit.
5. Put a slice behind a flag when it is user-visible and incomplete. Default off,
   named for the feature, read in one place. The flag is part of the slice, not a
   follow-up, and names its owner and the date it will be removed.
6. One slice, one commit, in the format `docs/GIT.md` names: Conventional
   Commits, English, and never a co-author line or an AI signature unless the
   project or the platform requires one — format, not concealment.
7. A schema or data migration: expand (add, dual-write), backfill idempotently
   in batches, switch reads, then contract (drop) in a later slice. Each step
   names its rollback; the backfill is re-runnable; verify counts before and after.
8. Before the first commit, say which branch you are on and which one the task
   expects: `git rev-parse --abbrev-ref HEAD`. A commit on a branch you did not
   choose is a merge nobody planned, and the mistake is invisible until release
   time. On the default branch, `docs/GIT.md` must allow the commit and the reply
   must say so; without that file, do not guess.
9. Tick the box in `docs/tasks/<feature>.md` as each slice lands. When you stop
   mid-task write the exact position in `Stopped at:`, for example
   `T2, retry not on yet`. A position someone can resume from, not a mood. A
   slice is proved by its commit and the ticked box, not by a claim; show both
   with `git show --stat`.
10. Delete the flag when the feature is complete, in the same change that makes it
   complete. A flag nobody removes is a branch that lives forever.
11. After a verify command passes, do not run the same command again while the
   code is unchanged; a repeat on unchanged code proves nothing new.
12. When you notice work outside the slice, write a `NOTICED BUT NOT TOUCHING:`
    block naming it and ask whether to open a task; do not fix it in this change.

## Write

`docs/tasks/<feature>.md` — the checkbox and `Stopped at:` — and
`docs/PROJECT.md` when the feature row changes.

Run `bash scripts/check-docs.sh <the file you wrote>` and fix every FAIL before
you finish; no script in the project: say so in one line and continue.

## Stop

Stop when a slice cannot be green on its own, when the acceptance line cannot be
checked, when two slices would touch the same lines (land one, then the other),
or when the branch you are on is not the one you said. Report which one.
