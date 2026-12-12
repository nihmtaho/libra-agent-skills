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

## Notes

- One commit on `feat/githooks`: `feat(skills): define .githooks with the git policy`.
- The plugin's runtime direct-commit guard and the markdown check stay as they
  are; the hooks are a second, cloneable copy for humans and other agents.
