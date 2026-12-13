---
title: Define .githooks with the git policy
updated: 2026-12-13
---
# Define .githooks with the git policy

## Problem

`libra-git-workflow-and-versioning` writes `docs/GIT.md` and nothing enforces it.
The old spec says a project that wants more writes a hook, so every project
invents the same two scripts, and most skip them. The rule lives in prose that a
human can forget; the repository should carry an executable copy.

## Use cases

1. A new project says it uses git. The Define handoff ends with
   `.githooks/commit-msg` and `.githooks/pre-commit`, and `core.hooksPath` points
   at them, so the first commit is checked.
2. A human types `update stuff`. `commit-msg` rejects it and names the expected
   format in one line.
3. A commit would land with a failing suite. `pre-commit` runs the project's own
   check and blocks.
4. A project already has `.githooks/commit-msg`. The skill keeps it and says so
   instead of overwriting.
5. An agent finishes the work and leaves `Co-Authored-By: Claude
   <noreply@anthropic.com>` in the message. The hook blocks it. The subject check
   alone let it through, and the template carried that hole into every project
   that copied it.
6. A commit would land on `main`. `pre-commit` refuses before the project's own
   check runs.

## Rules

- `commit-msg` blocks an AI attribution trailer anywhere in the message: a
  `Co-Authored-By:` line naming a model or a vendor, a `generated with <tool>`
  line, or the robot line. Case does not matter. Any co-author line is a footer,
  so the header rule below refuses a human one too; the AI block exists so the
  refusal names the model and catches a trailer inside a merge or a footer.
- `commit-msg` then enforces the format from `docs/GIT.md`. The header is the
  whole message: an optional `BREAKING CHANGE:` footer may follow it, and any
  other line is a body and is rejected. The subject is a known type, an optional
  lower-case scope, an optional `!`, `: `, and a lower-case start with no
  trailing period, at 72 characters or fewer, with no task ID. Merge, revert,
  amend, fixup and squash messages pass untouched.
- `pre-commit` refuses `main` and `master`, unless the branch has no commit yet
  or `ALLOW_MAIN=1` is set. Then it runs `scripts/test.sh`, else
  `scripts/check.sh`, else `npm test` when `package.json` has a test script. With
  none it says so and passes.
- `commit-msg` reads the message file; `pre-commit` reads the repository the
  commit runs in. Neither reaches the network and neither writes a file.
- `templates/git.md` is the shape of `docs/GIT.md`: the four decisions, the
  commit format, the hook line and the project's check. The skill copies it when
  the project has no `docs/GIT.md`, and never overwrites one.
- The skill copies `templates/githooks/` to `.githooks/`, keeps a file the project
  already has, makes the copies executable, runs
  `git config core.hooksPath .githooks` in the project, and records the path in
  `docs/GIT.md`.
- Not a git repository: no `.githooks/`; say git is not in use.

## Acceptance criteria

- [x] `bash scripts/test-plugins.sh` proves both templates: a good message
      passes, a bad one fails, and `pre-commit` blocks a failing check and passes
      a clean one.
- [x] The suite fails on a message carrying an AI trailer, on a body, on a task
      ID and on a 73-character subject, and passes on a `BREAKING CHANGE:`
      footer, on a merge message and on a subject with a version number in it.
- [x] `pre-commit` fails on `main` with a commit in the history, and passes with
      `ALLOW_MAIN=1` or on a feature branch.
- [x] `npm pack` carries both hook templates and `templates/git.md`.
- [x] The git skill stays at or under 80 lines and still names `docs/GIT.md`,
      `.githooks/` and `check-docs.sh`.
- [x] `bash scripts/test.sh` prints its six green lines.
- [x] `docs/PROJECT.md` names the templates in the module map.

## Out of scope

- Replacing the plugin's runtime guard with the hook. The guard still stops an
  agent; the hooks are what a human's own `git commit` meets.
- Writing to `.git/hooks/` or a user's global git config. `.githooks/` is cloned
  with the repository, and each clone runs the one line that points
  `core.hooksPath` at it.
- Linting, secret scanning, formatting and a `Signed-off-by` check: the hook
  reads the message and runs the project's own command, nothing else.
- A hook for each skill that writes documents. They already run `check-docs.sh`
  at write time, and `pre-commit` reaches it through `scripts/test.sh` or
  `scripts/check.sh`.
