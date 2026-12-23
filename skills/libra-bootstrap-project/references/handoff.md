# Open door: README and good-first tasks

A project someone else can help with has a README that tells them what it is
and how to run it, and small tasks that do not need the author in the room.

## When to use

Use when bootstrapping a project, before a handoff or release, or when a new
person cannot get from clone to a first change without asking a question. Not
for a private throwaway with one user and no intention to share.

## README

A short README answers, in this order, a few lines each:

1. What it is and who it is for, in one paragraph.
2. Run and verify: install, run and test commands that work; link to
   `docs/PROJECT.md` instead of copying its module map.
3. Where to start: the entry point or folder a new reader opens first, and the
   path to the state file or open tasks.
4. How to pick up work: where tasks live (`docs/tasks/` or issues when the
   project uses them), how to claim one, and the review and ship rule in one
   line.
5. A screenshot or quickstart link when the product is visual.

No secrets, no stale duplicate of `docs/PROJECT.md` or `AGENTS.md`, and every
command is one you ran or marked unverified.

## Good-first tasks

A good-first task has one observable outcome and fits in one sitting:

- **Disjoint:** `Touches:` names one or two paths a newcomer can own.
- **Checkable:** `Done means:` is one command or one observation.
- **Self-contained:** it links the one file or spec to read and asks no hidden
  owner decision.
- **Pickable:** it lives in `docs/tasks/` or an issue when `issues: on`, with
  `good first` in its title or label, and one line on how to start.

When no small task is ready, say so in the README or `## Next`; create one
through `libra-planning-and-task-breakdown` after a spec, never a fake
placeholder.

## Steps

1. Write or update `README.md` from evidence, not aspiration.
2. Run the cheapest command in the README; mark any command you could not run
   as unverified.
3. Inspect `docs/tasks/` and issues: mark or shape one small task as good-first,
   or say none is ready yet.
4. Keep the README short and link `docs/PROJECT.md` instead of copying it.

## Stop

Stop when a README command cannot be run in this environment (mark it
unverified), when a task needs an owner decision no newcomer can make, or when
the human wants a private repo without handoff docs.
