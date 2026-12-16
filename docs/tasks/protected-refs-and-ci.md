---
title: protected-refs-and-ci
updated: 2026-12-16
spec: ../specs/protected-refs-and-ci.md
plan: ../plans/2026-12-16_protected-refs-and-ci.md
---
# protected-refs-and-ci

Stopped at: T3 — the rulesets are not applied; waiting on the merge and the
human's approval

## Checkpoint — after T1
`bash scripts/test.sh` exits 0 locally, and the `check / test` run on this
PR's first push is green.

- [x] **T1 — the docs-aware check workflow**
      Done means: the workflow file parses (ruby), `bash scripts/test.sh`
      exits 0, and the `check / test` run on the PR is green.
      Touches: `.github/workflows/check.yml`
      Detail: [T1](../plans/2026-12-16_protected-refs-and-ci.md#task-1)
- [x] **T2 — the ruleset files and the rewritten git policy**
      Done means: each ruleset JSON parses (`python3 -m json.tool`), and
      `bash scripts/check-docs.sh docs/GIT.md` passes with the rewritten
      merge policy and the new `## Branch protection` section.
      Touches: `.github/rulesets/`, `docs/GIT.md`
      Depends on: T1
      Detail: [T2](../plans/2026-12-16_protected-refs-and-ci.md#task-2)
- [ ] **T3 — apply on GitHub after the merge and the approval**
      Done means: `gh api repos/nihmtaho/libra-agent-skills/rulesets` lists
      the three rulesets as active, and the repository has merge commits as
      the only merge method.
      Touches: the repository settings on GitHub
      Depends on: T2
      Detail: [T3](../plans/2026-12-16_protected-refs-and-ci.md#task-3)

## Checkpoint — after T3
`gh api repos/nihmtaho/libra-agent-skills/rulesets` shows the three rulesets
active with no bypass actors, and the acceptance criteria in the spec are all
observed.
