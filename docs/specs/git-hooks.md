---
title: Define .githooks with the git policy
updated: 2026-12-12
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

## Rules

- `commit-msg` enforces the Conventional Commits subject from `docs/GIT.md`: a
  known type, an optional scope, an optional `!`, `: `, and a lower-case start
  with no trailing period. Merge, revert, fixup and squash messages pass.
- `pre-commit` runs `scripts/test.sh`, else `scripts/check.sh`, else `npm test`
  when `package.json` has a test script. With none it says so and passes.
- The skill copies `templates/githooks/` to `.githooks/`, keeps a file the project
  already has, makes the copies executable, runs
  `git config core.hooksPath .githooks` in the project, and records the path in
  `docs/GIT.md`.
- Not a git repository: no `.githooks/`; say git is not in use.

## Acceptance criteria

- [x] `bash scripts/test-plugins.sh` proves both templates: a good message
      passes, a bad one fails, and `pre-commit` blocks a failing check and passes
      a clean one.
- [x] `npm pack` carries both templates.
- [x] The git skill stays at or under 80 lines and still names `docs/GIT.md`,
      `.githooks/` and `check-docs.sh`.
- [x] `bash scripts/test.sh` prints its six green lines.
- [x] `docs/PROJECT.md` names the templates in the module map.

## Out of scope

- Replacing the plugin's direct-commit guard with a hook. The runtime guard stays;
  the project hooks enforce the message and the check, not the branch.
- Writing to `.git/hooks/` or a user's global git config. `.githooks/` is cloned
  with the repository, and each clone runs the one line that points
  `core.hooksPath` at it.
- Linting, secret scanning, formatting, or a body and footer check: only the
  subject line and the project's own command are enforced.
- A hook for each skill that writes documents. They already run `check-docs.sh`
  at write time, and `pre-commit` reaches it through `scripts/test.sh` or
  `scripts/check.sh`.
