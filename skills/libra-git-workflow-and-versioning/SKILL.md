---
name: libra-git-workflow-and-versioning
description: Write the git policy — branching model, merge policy, version scheme and commit format — before it is needed. Use when a project has no git policy written down, or when asking whether to squash or keep the commits.
---

# libra-git-workflow-and-versioning

**Start here:** Write `docs/GIT.md` with the branching model, merge policy, version scheme and commit format before they are needed.

Four decisions every project makes anyway, and most make by accident. Written
down once, they stop being a discussion at every merge.

## When to use

Use when a project has no `docs/GIT.md`, when a branch is about to be merged and
nobody knows whether to squash it, when a version is about to be cut and the
scheme was never named, or when the human asks which workflow this project uses.
Not for making a commit: that is `libra-incremental-implementation`. Not for merging a
change that passed review, or cut a release: that is `libra-ship-and-release`.

## Read first

Read `references/examples.md` when you want a concrete good/avoid example of these steps.

1. `git rev-parse --abbrev-ref HEAD` and `git log --oneline -10` — what this
   project actually does, which beats what its README claims.
2. `docs/PROJECT.md` `## Module map` and `## Decisions`.
3. `docs/adr/`, for a decision that already covers part of this.
4. `references/shared/agent-first.md` when git or `gh` output feeds another
   command.

## Steps

1. Branching model. Trunk-based by default: short-lived branches, merged at least
   daily. A commit may go straight to the default branch only when this file says
   so; a long-lived `develop` needs a reason, such as an undeployable environment.
2. The single commit. State branch-or-direct before the first edit, then create the
   branch. Direct only when this file allows it and the change alters no behaviour;
   branch when it alters behaviour or needs review. Unclear means branch.
3. Merge policy, decided by the commits and not by taste:

   | The branch's commits | Merge as |
   |---|---|
   | each one builds and passes the suite | keep them: `--no-ff`, or fast-forward for a linear history |
   | any is wip, a fixup, or does not build | squash |

   Squash destroys "every commit is a save point", so use it only when the commits
   were never save points. Clean the history before review, never after a verdict:
   a rebase or fast-forward rewrites the sha a review was bound to.
4. Too many commits is two diseases. A dirty history is `git rebase -i` into three
   or four coherent commits before review — only on your own unpushed branch; a
   branch that lived too long is a slice problem, back to
   `libra-incremental-implementation`. Count days since it landed, and red commits.
5. Version scheme. `semver` or `none`, and where the version lives. SemVer is the
   default; `none` fits continuous shipping. `libra-ship-and-release` never infers it; point
   `docs/GIT.md` at `docs/RELEASE.md` when that file exists.
6. Commit format, which the hook enforces: Conventional Commits — `feat`, `fix`,
   `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`; an
   optional lower-case `(scope)`; `!` or a `BREAKING CHANGE:` footer; an imperative,
   lower-case subject of 72 characters or fewer, no trailing period. The header is
   the whole message: a body is refused. Never a co-author line or an AI signature
   unless the project or the platform requires one — format, not concealment.
7. Hooks. Copy `templates/githooks/` to `<project>/.githooks/`, keep a file the
   project already has, make the copies executable, and run
   `git -C <project> config core.hooksPath .githooks`. `commit-msg` refuses a
   co-author or AI line, even inside a merge, and enforces step 6; `pre-commit`
   refuses `main`/`master` once the branch has a commit, unless `ALLOW_MAIN=1`,
   refuses staged value-shaped secrets, warns on secret words, then runs
   `scripts/test.sh`, else `scripts/check.sh`, else `npm test`. Record the path
   in `docs/GIT.md`; a required trailer means editing a copy.
8. Write `docs/GIT.md`, one page, from `templates/git.md` when the project has
   none. `libra-bootstrap-project` records one line in `## Decisions`; past
   bootstrap, `libra-decide` does. For GitHub follow
   `references/branch-protection.md`: checks, reviews, rulesets, auto-merge;
   apply it only after the human approves, never `--admin`.

## Write

`docs/GIT.md` — the four decisions, one page — and `<project>/.githooks/`, copied
from `templates/githooks/` and never overwritten. Run
`bash scripts/check-docs.sh docs/GIT.md`; fix every FAIL, or say no script exists.

## Stop

Stop when the human has not chosen the branching model and no practice is visible
in the history, or when two documents disagree about the version scheme. A policy
nobody chose is worse than none, because the next reader will follow it.
