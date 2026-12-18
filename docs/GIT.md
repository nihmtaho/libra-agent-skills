---
title: How this repository uses git
updated: 2026-12-16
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

Every merge into `main` is a merge commit that names its pull request:
`Merge #N: <short description>`, typed in the GitHub merge box. Squash and
rebase merges are off at the repository level, so a commit on `main` always
shows the PR it came from. `main` carries no merge commits before 2026-12-16;
every merge after that date is one. Decided in
[ADR-0012](adr/0012-merges-name-their-pr.md), which replaces the
fast-forward-or-squash table.

The gate is the required check `test`, not a review: this repository
has one contributor, and a required approval would block every PR. Never
bypass a red check with `--admin`.

A branch whose history reads as noise — more than five commits of it — is
squashed into one on the branch before the review; the merge itself is never
the cleanup.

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
`git config core.hooksPath .githooks` once. `pre-commit` refuses `main`, refuses a
staged value-shaped secret, warns on staged secret words without refusing, then
runs `bash scripts/test.sh`. An emergency keeps `git commit --no-verify`, and it
is recorded in the PR rather than used quietly.

## Branch protection

Three rulesets, the JSON under `.github/rulesets/`, applied with `gh api
--method POST repos/{owner}/{repo}/rulesets --input <file>` after the human
approves, and read back with `gh api repos/{owner}/{repo}/rulesets`:

- `default branch` — a pull request and the check `test` are required,
  deletion and force pushes are blocked, and conversations must be resolved.
  The context is the job name, not the workflow name. No linear-history
  rule. The `Merge #N: <short description>` title is a
  convention typed at the merge box: GitHub refuses metadata-restriction
  rules on a user-owned repository, so no server rule can hold the pattern.
- `release branches` — deletion and force pushes blocked on `release/**`.
- `release tags` — deletion and force pushes blocked on `v*`.

No bypass actors, not even the owner. The rulesets are applied only after the
`check` workflow has landed, or every PR would wait for a check that does not
report.
