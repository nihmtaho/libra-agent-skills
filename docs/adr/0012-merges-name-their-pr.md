---
title: A merge into main names its pull request
updated: 2026-12-16
---
# ADR-0012: A merge into main names its pull request

## Context

The old merge policy kept `main` a straight line: fast-forward when every
commit passed, squash otherwise. Either way a commit on `main` names no pull
request — PR #2 landed as a bare `fix(plugins): ...` squash — so a reader of
`git log` cannot tell which PR or branch a change came from without digging
through GitHub's event log, which a clone does not have. Protection is moving
onto GitHub as rulesets, so the merge method becomes a server setting, not a
local habit, and the owner chose traceability over linearity on 2026-12-16.

## Decision

- Every merge into `main` is a merge commit titled
  `Merge #N: <short description>`, typed in the GitHub merge box.
- The `default branch` ruleset blocks deletion and force pushes and requires
  the pull request and its check; squash and rebase merges are turned off at
  the repository level, so the merge button can only produce this shape. The
  title is typed by hand: GitHub refuses metadata-restriction rules on a
  user-owned repository (the 422 on 2026-12-16), so no server rule holds the
  pattern; the history itself is the enforcement.
- No linear-history rule. The feature branch may still be rebased or squashed
  locally before the review; after a `PASS` verdict the history is frozen.

## Rejected options

- **Keep fast-forward only.** Rejected: the commit names no PR, and the
  origin lives only in GitHub's event log.
- **Squash with the PR number appended (`(#N)`).** Rejected: it is a repo
  setting away from vanishing, and the repo already squashed PR #2 without
  one, which is the exact failure this decision closes.
- **Require linear history in the ruleset.** Rejected by the owner: the goal
  is that every merge is traceable, not that `main` is a straight line.

## Consequences

- `main` carries no merge commits before 2026-12-16; every merge after that
  date is one, titled by hand.
- A lazy default title (`Merge pull request #N from ...`) is refused by the
  pattern rule; the human edits the title before merging.
- `docs/GIT.md`'s fast-forward-or-squash table and its "no merge commits"
  claim are rewritten the same day; the release gate and the hooks are
  unchanged, because they judge commits, not merge shape.
