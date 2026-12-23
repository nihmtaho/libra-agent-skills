---
name: libra-project-status
description: Read docs/PROJECT.md and report where work stands in four lines. Use when a session starts in a project with docs/PROJECT.md, or when returning after a break.
---

# libra-project-status

**Start here:** Read `docs/PROJECT.md` and the in-progress task, then print exactly four lines; change nothing.

The four lines this skill prints are the whole point of this set: what this is,
where it stands, what is half-done, what is next. It reads and reports; it
changes nothing.

## When to use

Use at the start of a session in a project that has `docs/PROJECT.md`, after a
long break, or when the human asks "where were we".
Not for continuing work you are already inside; that is `libra-build`.

## Read first

Read `references/examples.md` when you want a concrete good/avoid example of these steps.

1. `docs/PROJECT.md` — the feature table and `Next`.
2. The task file in `docs/tasks/` linked from any `in progress` row.
3. `git log --oneline -10` for what changed most recently.

## Steps

1. No `docs/PROJECT.md`? Stop and say to run `libra-bootstrap-project`. Do not create
   the file here, and do not fall back to reading the whole repo.
2. Read the feature table. A row marked `in progress` is the work in progress;
   read its `Stopped at` cell and the unchecked boxes in the task file.
3. Run `bash scripts/check-docs.sh docs/PROJECT.md` when the project has the
   script. If a closed feature still has a task file or a dead task link, report
   the FAIL and name `libra-ship-and-release`, never fix it; no script: skip this
   step.
4. Check drift per `in progress` row. Take the paths from the task file's
   `Touches:` lines and compare the last commit that touched the document with the
   last commit that touched those paths:

   ```bash
   git log -1 --format=%H -- docs/tasks/<feature>.md
   git log -1 --format=%H -- <path from the Touches: line>
   ```

   If the two SHAs are equal, the document and the code changed together: the
   document is current, say nothing. If the document's commit is an ancestor of
   the code's commit (`git merge-base --is-ancestor <doc> <code>`), the document
   is behind the code: say `stale: <file> is older than the code`. With no git, or
   a shallow clone, print `unknown` and never claim it is current.
5. Print exactly four lines, no paragraphs:
   `What it is:`, `Where it stands:`, `Half-done:`, `Next:`. `Half-done:` names
   the file and the unchecked box; `Next:` copies the first item of `## Next`.

## Write

none — read-only skill.

## Stop

Stop after the four lines. Do not start the work they name, and do not fix a
document you found stale; that belongs to the session that changed the code.
