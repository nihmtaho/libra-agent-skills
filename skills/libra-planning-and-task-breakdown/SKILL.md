---
name: libra-planning-and-task-breakdown
description: Cut an approved spec into three to seven ordered tasks before any code exists. Use when the spec is accepted and implementation has not started.
---

# libra-planning-and-task-breakdown

**Start here:** Turn an accepted spec into one plan and one task file with three to seven tasks, each with `Done means:` and `Touches:`.

A plan is not a list of chores. It is the smallest set of pieces that each leave
the project working, in an order where nothing is blocked. One feature gets one
plan at `docs/plans/YYYY-MM-DD_short-description.md` and one task file; the plan
is reached only through the task file's `plan:` and `Detail:` links.

## When to use

Use when a spec exists and someone is about to write code, or when a task feels
too large to start.
Not when there is no spec: run `libra-spec-driven-development` first. A plan without
acceptance criteria is a wish list.

## Read first

Read `references/examples.md` when you want a concrete good/avoid example of these steps.

1. The spec in `docs/specs/`.
2. `docs/PROJECT.md` `## Module map`, to know which paths a task will touch.
3. `docs/tasks/` for a file already open on this feature.

## Steps

1. Check the spec has acceptance criteria. If it does not, send it back to
   `libra-spec-driven-development`; do not invent criteria here. No acceptance, no
   task file: write nothing and name the spec skill in the reply.
2. Draw dependencies: which task must finish before another can start. A cycle
   means the split is wrong; split by outcome instead.
3. Cut vertical slices: each task crosses the layers it needs and leaves the
   project runnable. Never "all of the database, then all of the UI".
4. For each task write: name, `Done means:` as one command or one observation,
   `Touches:` the paths, and `Depends on:` when it has one.
5. Put a checkpoint in the task file after the first task and after the last:
   the command to run and what green looks like.
6. Three to seven tasks. More means the spec is too large: go back and cut scope,
   do not shrink tasks until they fit.
7. Write the task file. Frontmatter carries `spec:` and `plan:
   ../plans/<date>_<slug>.md`. Each task entry carries
   `Detail: [T<n>](../plans/<date>_<slug>.md#task-<n>)`. An unfinished plan is
   never overwritten: update it in place for the same work; when the work differs,
   stop and ask — an unchecked task may be under construction in another session.
8. Write the plan: `## Goal`, `## Architecture`, `## Tech Stack`, `## Spec`
   (linking the spec), `## Global Constraints`, `## Review Focus`,
   `## File Structure`; then each task as `<a id="task-<n>"></a>` before
   `### Task <n>: <name>`, with `Interfaces:` (Consumes/Produces) and numbered
   steps. No `Done means:`, `Touches:`, `Depends on:`, `Stopped at:`, `Files:`
   block, checkbox or `## Checkpoint`: those are the task file's.
9. Self-review before handoff: every spec requirement has a task; every step
   says one thing; names and types match across tasks; Review Focus has a test;
   the plan is not longer than the code it describes; no task field is repeated.
   Fix inline.
10. Set the feature row to `in progress` and link the task file in its `Docs`
    cell.
11. GitHub issues, only when `docs/PROJECT.md` frontmatter says `issues: on` and
    `gh` works: one issue per feature, never one per task. Body: the goal, a spec
    link, the acceptance summary and the task path; never copy the checklist into
    the issue. Record `issue:` in the task frontmatter. No `gh` or an error: skip
    it, say so, and do not block. Pass `--repo <owner/name>` with more than one
    remote or signed-in host; `gh` otherwise picks a host you did not mean.

## Write

`docs/plans/<date>_<slug>.md`, `docs/tasks/<feature>.md`, the feature row in
`docs/PROJECT.md`, and at most one GitHub issue for the feature.

Run `bash scripts/check-docs.sh <plan> <task file>` on both files you wrote and
fix every FAIL before you finish; no script in the project: say so in one line
and continue.

## Stop

Stop when a task cannot be described without a decision the spec does not make:
that is a spec gap, not a planning problem. Say which sentence is missing.
