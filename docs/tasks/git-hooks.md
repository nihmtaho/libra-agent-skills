---
title: Define .githooks with the git policy
updated: 2026-12-12
spec: ../specs/git-hooks.md
---
# Define .githooks with the git policy

Stopped at: done

## Checkpoint

- [x] **T1 — the two hooks**
      Done means: `skills/libra-git-workflow-and-versioning/templates/githooks/commit-msg`
      rejects `update stuff` and accepts `feat(scope): add the thing`; the
      `pre-commit` next to it blocks a failing `scripts/test.sh` and passes a
      clean one; both are executable.
      Touches: `skills/libra-git-workflow-and-versioning/templates/githooks/`
      Depends on: none

- [x] **T2 — the skill and the handoff**
      Done means: `bash scripts/check.sh` prints `all checks passed`;
      `wc -l skills/libra-git-workflow-and-versioning/SKILL.md` prints 80 or less;
      the skill names `.githooks/`, `core.hooksPath`, the two hooks and
      `check-docs.sh`; `libra-bootstrap-project` says the git answer also gets
      `.githooks/`.
      Touches: `skills/libra-git-workflow-and-versioning/SKILL.md`,
      `skills/libra-bootstrap-project/SKILL.md`
      Depends on: T1

- [x] **T3 — the proof and the record**
      Done means: `bash scripts/test-plugins.sh` prints `plugin tests passed` and
      fails when either hook is broken; `npm pack` lists both templates;
      `bash scripts/test.sh` prints its six green lines; `bash scripts/check-docs.sh`
      on the changed documents prints nothing.
      Touches: `scripts/test-plugins.mjs`, `README.md`, `CHANGELOG.md`,
      `docs/PROJECT.md`, `docs/specs/git-workflow-skill.md`,
      `docs/specs/git-hooks.md`, `docs/tasks/git-hooks.md`
      Depends on: T2

## Revision — 2026-12-13

Two projects ran the skill and both let `Co-Authored-By:` through: the template
never checked it, and one copy had dead variables. The hook now carries the
whole policy.

- [x] **R1 — the hooks**
      Done means: `templates/githooks/commit-msg` exits 1 on a co-author trailer
      in a plain message and in a merge message, on a `generated with` line, on a
      body and on a 73-character subject, and exits 0 on a `BREAKING CHANGE:`
      footer, on `fix: handle UTF-8 input` and on `feat: đổi tên trường`;
      `templates/githooks/pre-commit` exits 1 on `main` once it has a commit, and
      0 on an unborn `main`, a branch, or `ALLOW_MAIN=1`; both are executable.
      Touches: `skills/libra-git-workflow-and-versioning/templates/githooks/`
      Depends on: none

- [x] **R2 — the GIT.md template and the skill**
      Done means: `templates/git.md` exists, passes `bash scripts/check-docs.sh`,
      and carries the four decisions, the commit format and the hook line; the
      skill copies it when `docs/GIT.md` is missing; the skill stays at 80 lines
      or fewer and its step 6 and step 7 match the hook.
      Touches: `skills/libra-git-workflow-and-versioning/templates/git.md`,
      `skills/libra-git-workflow-and-versioning/SKILL.md`, `docs/GIT.md`,
      `docs/specs/git-workflow-skill.md`
      Depends on: R1

- [x] **R3 — the proof and the record**
      Done means: `bash scripts/test-plugins.sh` prints `plugin tests passed` and
      goes red when the trailer block, the body rule or the branch guard is
      removed; the trailer case is a merge message, so the block is proven on its
      own and not through the body rule; `npm pack` lists all three templates;
      `bash scripts/test.sh` prints its six green lines; `bash scripts/check-docs.sh`
      on every changed document prints nothing.
      Touches: `scripts/test-plugins.mjs`, `CHANGELOG.md`, `docs/PROJECT.md`,
      `docs/tasks/git-hooks.md`
      Depends on: R2

## Notes

- One commit on `feat/githooks`: `feat(skills): define .githooks with the git policy`.
- The plugin's runtime direct-commit guard and the markdown check stay as they
  are; the hooks are a second, cloneable copy for humans and other agents.
