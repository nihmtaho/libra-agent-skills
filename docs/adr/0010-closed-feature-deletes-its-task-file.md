---
title: A closed feature deletes its task file and leaves a note at every removed link
updated: 2026-12-16
---
# ADR-0010: A closed feature deletes its task file and leaves a note at every removed link

## Context

Six `done` features in this repository still have their file in `docs/tasks/`.
`docs/PROJECT.md` rows and `docs/plans/2026-11-25_plugin-distribution.md` link
those task files with markdown links, so deleting the file alone breaks every
link. `scripts/check-docs.sh` checks only the files it is given: `libra-ship`
runs it on `docs/PROJECT.md`, never on the plans or specs that link the task,
so a dead task link goes unnoticed until someone opens the plan.

## Decision

- A closed feature row (`done` or `dropped`) deletes its
  `docs/tasks/<slug>.md`. `libra-ship` is the only skill that deletes it.
- Every markdown link in `docs/` that pointed at that task is replaced at its
  position by the plain-text note `task <slug> — done, file removed` (the row's
  status is used: `dropped` for a dropped row). The note is not a link. The plan
  file stays as history and prose mentions in backticks are untouched.
- `scripts/check-docs.sh`, and its byte-identical shipped copy, fail when
  `docs/PROJECT.md` has a closed row linking a task file or a note whose task
  file still exists, and when any markdown link in `docs/**/*.md` targets a
  missing `docs/tasks/...` file. The whole-docs task-link sweep runs when
  `docs/PROJECT.md` is checked.
- `libra-release` and `libra-project-status` report a red check and name
  `libra-ship`; they do not edit the task, row or plan.

## Rejected options

- **Keep the task file as an archive.** Rejected: the file still reads
  `Stopped at:` and unticked boxes after the feature shipped, so every reopen
  reads stale work; git already holds the history.
- **Delete the plan with the task.** Rejected: the plan is design history
  linked by specs and ADRs, and deleting it creates a second trail of broken
  links.
- **Let `libra-release` or `libra-project-status` clean as well.** Rejected:
  two more writers of docs state, and a read-only status would edit files.
- **Keep the links and only fail the check.** Rejected: the next reader still
  hits dead links; the note records what was removed where the link stood.
- **Move closed tasks to an archive directory.** Rejected: a second location
  nobody reads, and a second path to keep in sync.

## Consequences

- A closed feature no longer has a file in `docs/tasks/`; the note and git
  history are the remaining record of its slug.
- The checker becomes cross-file only when `docs/PROJECT.md` is checked, so any
  skill that settles a feature must run it on that file; `libra-ship` already
  does.
- `libra-release` is at its 80-line limit: the new reporting rule must replace
  existing words instead of adding lines.
- The six stale task files and their links in this repository are cleaned in
  the same change that adds the rules.
