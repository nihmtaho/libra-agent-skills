---
name: libra-git-workflow-and-versioning
description: Decide the branching model, the merge policy, the version scheme and the commit format before they are needed. Use when a project has no git policy written down, or when asking whether to squash or keep the commits.
---

# libra-git-workflow-and-versioning

Four decisions every project makes anyway, and most make by accident. Written
down once, they stop being a discussion at every merge.

## When to use

Use when a project has no `docs/GIT.md`, when a branch is about to be merged and
nobody knows whether to squash it, when a version is about to be cut and the
scheme was never named, or when the human asks which workflow this project uses.
Not for making a commit: that is `libra-incremental-implementation`. Not for merging a
change that passed review: that is `libra-ship`.

## Read first

1. `git rev-parse --abbrev-ref HEAD` and `git log --oneline -10` — what this
   project actually does, which beats what its README claims.
2. `docs/PROJECT.md` `## Module map` and `## Decisions`.
3. `docs/adr/`, for a decision that already covers part of this.

## Steps

1. Branching model. Trunk-based by default: short-lived branches, merged at least
   daily. A commit may go straight to the default branch only when this file says
   so. A long-lived `develop` is legitimate with a reason: a release train, a
   supported older version, an environment that cannot deploy every commit.
2. The single commit. State branch-or-direct before the first edit, then create the
   branch. Direct only when this file allows it and the change alters no behaviour;
   branch when it alters behaviour, needs review or feeds a release. Unclear means
   branch: a merge costs one step, a default-branch commit costs a revert.
3. Merge policy, decided by the commits and not by taste:

   | The branch's commits | Merge as |
   |---|---|
   | each one builds and passes the suite | keep them: `--no-ff`, or fast-forward for a linear history |
   | any is wip, a fixup, or does not build | squash |

   Squash destroys "every commit is a save point", so use it only when the commits
   were never save points. A rebase or fast-forward rewrites shas: in a project
   that reviews a commit, that voids the review. Clean the history before review,
   never after a verdict.
4. Too many commits is two diseases. A dirty history is `git rebase -i` into three
   or four coherent commits before review — only on your own unpushed branch; a
   branch that lived too long is a slice problem, back to
   `libra-incremental-implementation`. Count days since it landed, and red commits.
5. Version scheme. `semver` or `none`, and where the version lives. SemVer is the
   default; `none` is honest for a project that ships continuously and never tags.
   `libra-release` reads this and never infers it.
6. Commit format. Conventional Commits: `feat`, `fix`, `docs`, `style`, `refactor`,
   `perf`, `test`, `build`, `ci`, `chore`, `revert`; an optional `(scope)`; `!` or
   a `BREAKING CHANGE:` footer; an imperative, lower-case subject with no trailing
   period; a body only when the why is not obvious. Never a co-author line or an
   AI signature unless the project or the platform requires one — format, not
   concealment.
7. Hooks. Copy `templates/githooks/` to `<project>/.githooks/`, keep a file the
   project already has, make the copies executable, and run
   `git -C <project> config core.hooksPath .githooks`. `commit-msg` enforces
   step 6; `pre-commit` runs `scripts/test.sh`, else `scripts/check.sh`, else
   `npm test`. Record the path in `docs/GIT.md`.
8. Write `docs/GIT.md`, one page. `libra-bootstrap-project` records one line in
   `## Decisions`; a project past bootstrap lets `libra-decide` do it. For the
   GitHub side follow `references/branch-protection.md`: checks, reviews,
   rulesets, auto-merge. Apply it only after the human approves, never `--admin`.

## Write

`docs/GIT.md` — the four decisions, one page — and `<project>/.githooks/`, copied
from `templates/githooks/` and never overwritten. Run
`bash scripts/check-docs.sh docs/GIT.md`; fix every FAIL, or say no script exists.

## Stop

Stop when the human has not chosen the branching model and no practice is visible
in the history, or when two documents disagree about the version scheme. A policy
nobody chose is worse than none, because the next reader will follow it.
