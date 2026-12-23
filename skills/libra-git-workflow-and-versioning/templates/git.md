---
title: How <project> uses git
updated: YYYY-MM-DD
---
# How <project> uses git

One page, so the next contributor does not have to infer the workflow from
`git log`. Keep the rules; replace every answer in `<>`.

## Branching model

<trunk-based, or a develop branch and the reason it exists>. A branch lives
<a number of days> at most and merges at least daily.

<May a commit go straight to the default branch? "Never: every change is a
branch and a pull request." or the recorded exception, with the date.>

## Merge policy

| The branch's commits | Merge as |
|---|---|
| every one builds and passes the check below | <--no-ff, or fast-forward> |
| any is a work in progress or does not build | squash |

## Commit format

Conventional Commits: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`,
`build`, `ci`, `chore`, `revert`; an optional lower-case `(scope)`; `!` or a
`BREAKING CHANGE:` footer for a break. The subject is imperative, lower case, at
72 characters or fewer, with no trailing period. A non-ASCII start counts as
lower case, because the hook cannot read its case without a UTF-8 locale. The
header is the whole message: at most one `BREAKING CHANGE:` footer may follow it
and nothing else. Never a co-author line or an AI signature; a project that must
carry one edits its own hook copy.

## Version scheme

<semver or none, and the file that holds the version>. The release skill reads
this line and never infers it.

## Hooks

`.githooks/` with `core.hooksPath` set to `.githooks`: `commit-msg` enforces the
format above, and `pre-commit` refuses the default branch unless the branch has
no commit yet or `ALLOW_MAIN=1`, refuses a staged value-shaped secret, warns on
secret words, then runs the check below.

## The check

`<the command a commit must pass>`

## Branch protection

<the checks and reviews the default branch requires, and who may bypass them>
