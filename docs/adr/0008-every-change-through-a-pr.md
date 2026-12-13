---
title: Every change lands through a pull request into main
updated: 2026-12-13
---
# Every change lands through a pull request into main

## Context

ADR-0003 allowed a documentation or configuration commit straight to `main` when
it changed no behaviour, and required a short branch for anything else. That
exception was written in prose, not enforced: the plugin's direct-commit guard
reads the marker `<!-- libra:allow-direct-commit -->` in `docs/GIT.md`, and this
repository never set it. The result was a policy that allowed a direct commit and
a guard that blocked every one. It surfaced on 2026-12-13 when a docs-only commit
was refused on `main`.

The owner wants one rule: every change is opened as a pull request into `main`.

## Decision

- Every change, including documentation, configuration and a task file, lands on
  a short branch named `<type>/<slug>` and is merged through a pull request into
  `main`.
- No direct commit to `main`, and this repository never adds the guard's allow
  marker.
- The PR's commits are kept and fast-forwarded when each passes
  `bash scripts/test.sh`; a work-in-progress branch is squashed before review,
  never after.
- A required check or review is the gate; never bypass it with `--admin`.
- The generic `libra-git-workflow-and-versioning` skill keeps its per-project
  exception; this repository chooses the stricter policy.

## Rejected options

- **Keep ADR-0003's exception and add the marker.** The marker allows every
  direct commit, not only a docs fix, so it would silently permit the behaviour
  the policy is trying to stop.
- **Keep the exception and rely on the guard reading the prose.** The guard reads
  a marker, not the word "exception"; two rules with no shared source is the
  contradiction this change removes.
- **Require a branch but not a PR.** A branch merged locally leaves no review, no
  check run on the host and no place to discuss the change. A PR is the smallest
  unit with a gate.
- **Require a PR only for behaviour changes.** The classification is the
  judgement that failed; docs and config changes are exactly the ones that were
  allowed to skip the gate.
- **Remove the guard.** The guard is the deterministic enforcement; removing it
  makes the policy a memory again.

## Consequences

- A typo fix costs a branch, a PR and a fast-forward merge. That is the price of
  one rule with no exception.
- ADR-0003 stays as history and is superseded; `libra-ship` still follows each
  project's own `docs/GIT.md`.
- `docs/GIT.md` becomes the one page that states the rule; the guard blocks a
  direct commit because this repository does not set the marker.
- The PR body is the place for the evidence; the merge is fast-forward when every
  commit passes, so `main` stays linear.
