---
title: How this repository uses git
updated: 2026-12-13
---
# How this repository uses git

One page, so the next contributor does not have to infer the workflow from
`git log`. The rules come from `git-workflow-and-versioning`; this file is where
this repository records its own choices.

## Branching model

Trunk-based. `main` is the only long-lived branch and it is always releasable.

**Every change lands through a short branch and a pull request into `main`**,
including documentation, configuration and task files. No direct commit to
`main`, and this repository never adds the guard's allow marker; the suite fails
if it appears.

The rule was decided in [ADR-0008](adr/0008-every-change-through-a-pr.md) and
supersedes the direct-commit exception in
[ADR-0003](adr/0003-direct-commits-need-a-recorded-exception.md).

## Merge policy

The decision follows the branch's commits, not preference:

| The branch's commits | Merge as |
|---|---|
| each one passes `bash scripts/test.sh` | fast-forward after the PR passes, so `main` stays a straight line |
| any of them is a work in progress or does not pass | squash before review, then fast-forward |

A PR is the only door to `main`. A required check or review is the gate; never
bypass it with `--admin`. This repository has no merge commits before 2026-11-18
and keeps it that way.

A review verdict is bound to a sha. Any rebase or squash after a `PASS` voids it,
so clean history **before** asking for review and never after.

## Version scheme

Recorded in [RELEASE.md](RELEASE.md), with the published places the release
gate checks; this page keeps the git policy only.

## Commit format

Conventional Commits: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`,
`build`, `ci`, `chore`, `revert`; an optional lower-case `(scope)`; `!` or a
`BREAKING CHANGE:` footer for a break. The subject is imperative, lower case, at
72 characters or fewer, with no trailing period. A non-ASCII start counts as
lower case, because the hook cannot read its case without a UTF-8 locale. The
header is the whole message: at most one `BREAKING CHANGE:` footer may follow it,
and a body is refused.

Never a co-author line or an AI signature. That is a format convention, not a
claim about who wrote what, and the human who commits is the author of record:
`.githooks/commit-msg` refuses the line, whatever its vendor or case. A project
that must carry a disclosure trailer edits its own copy of the hook; this
repository keeps none.

## Hooks

`.githooks/` carries the shipped `commit-msg` and `pre-commit`; a clone runs
`git config core.hooksPath .githooks` once. `pre-commit` refuses `main`, then
runs `bash scripts/test.sh`. An emergency keeps `git commit --no-verify`, and it
is recorded in the PR rather than used quietly.
