---
title: protected-refs-and-ci
updated: 2026-12-16
spec: ../specs/protected-refs-and-ci.md
---
# protected-refs-and-ci

## Goal

GitHub, not a local habit, enforces the gate on this repository: the default
branch, `release/**` branches and `v*` tags cannot be deleted or force-pushed,
every merge into `main` is a merge commit naming its PR, and the repo's own
check runs in CI on every change outside the docs.

## Architecture

One workflow, `.github/workflows/check.yml`, runs `bash scripts/test.sh` on
`push` and `pull_request`, gated by a first step that diffs the changed files:
docs-only changes skip the suite, and the job still reports, so the required
check `check / test` never leaves a PR waiting. Three ruleset files under
`.github/rulesets/` hold the protection; they are data for `gh api`, applied
only after the workflow has landed and the human has approved. No code in
`scripts/`, `adapters/` or `hooks/` changes.

## Tech Stack

GitHub Actions (bash steps, `actions/checkout@v4`), the GitHub rulesets REST
API through `gh api`, YAML and JSON. Nothing new is installed.

## Spec

[protected-refs-and-ci](../specs/protected-refs-and-ci.md).

## Global Constraints

- `bash scripts/test.sh` stays the one check; the workflow runs it unchanged.
- `docs/GIT.md` is the only policy document rewritten, and the same session
  updates `docs/PROJECT.md`.
- The rulesets are applied after the merge, never before: a required check
  that cannot report yet would block every PR.
- No bypass actors in any ruleset.

## Review Focus

The docs-only gate: a PR that touches only `docs/` must still report the check
green. Test it by observing the check run on a docs-only follow-up; a workflow
that skips the whole job on docs-only paths fails this review.

## File Structure

- `.github/workflows/check.yml` — new, one job.
- `.github/rulesets/default-branch.json`, `release-branch.json`,
  `release-tags.json` — new, data files for `gh api`.
- `docs/GIT.md` — merge policy rewritten, `## Branch protection` added.
- `docs/adr/0012-merges-name-their-pr.md` — written with the spec.
- `docs/PROJECT.md` — module map rows and the feature row.

<a id="task-1"></a>
### Task 1: the docs-aware check workflow

Interfaces:
- Consumes: `bash scripts/test.sh`, unchanged.
- Produces: the required check `check / test`, reporting on every push and
  pull request.

1. Write `.github/workflows/check.yml`: `name: check`, `on: push,
   pull_request`, one job `test` with `actions/checkout@v4` at
   `fetch-depth: 0`.
2. First step: resolve the base (the PR base sha, else the push `before`,
   else `origin/main`), diff `base...HEAD`, and set `run=true` when any
   changed file is outside `docs/`, `README.md` and `CHANGELOG.md`.
3. Suite step, guarded by that output: `bash scripts/test.sh`.
4. Validate the YAML with ruby, run `bash scripts/test.sh` locally, and
   observe the check green on this PR.

<a id="task-2"></a>
### Task 2: the ruleset files and the rewritten git policy

Interfaces:
- Consumes: the check name `check / test` from Task 1.
- Produces: the three ruleset files, `docs/GIT.md` recording them, and the
  merge title rule from ADR-0012.

1. Write the three ruleset JSONs: `default-branch.json` (pull request
   required, the check required, deletion and force push blocked, conversation
   resolution and the title pattern required, no approvals, no linear
   history), `release-branch.json` and `release-tags.json` (deletion and
   force push blocked).
2. Validate each with `python3 -m json.tool`.
3. Rewrite `docs/GIT.md`'s merge policy around `Merge #N: <short description>`
   and add `## Branch protection`; run `bash scripts/check-docs.sh docs/GIT.md`.

<a id="task-3"></a>
### Task 3: apply on GitHub after the merge and the approval

Interfaces:
- Consumes: the merged workflow from Task 1 and the files from Task 2.
- Produces: the enforcement read-back: three active rulesets and the merge
   settings.

1. `gh api --method POST repos/nihmtaho/libra-agent-skills/rulesets --input
   .github/rulesets/<file>.json` for each of the three files, after the
   human approves.
2. Turn off squash and rebase merges on the repository, leaving merge commits
   the only method.
3. Read back with `gh api repos/nihmtaho/libra-agent-skills/rulesets` and the
   repository settings, and report exactly what is enforced.
