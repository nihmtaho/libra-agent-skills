---
title: protected-refs-and-ci
updated: 2026-12-16
---
# protected-refs-and-ci

## Problem
The repository claims a gate on `main` but GitHub enforces none of it: no
ruleset exists, so `main`, a `release/**` branch or a `v*` tag can be deleted
or force-pushed by one command, and no CI runs anywhere — `bash scripts/test.sh`
executes only on a machine with the hooks installed, so a PR can merge on the
word of a stale local run.

## Use cases
1. A change on a short branch merges into `main` as a merge commit titled
   `Merge #N: <short description>`, after the required check `check / test` is
   green.
2. A docs-only PR — only `docs/**`, `README.md` or `CHANGELOG.md` — reports the
   check green without running the six suites.
3. Someone runs `git push origin --delete main` (or a `release/**` branch, or
   deletes a `v*` tag): the ruleset refuses.

## Structure
- `.github/workflows/check.yml` — the one workflow, imitating the shipped
  template; one job `test` on `push` and `pull_request`. Its first step diffs
  the changed files against the PR base (or the push's `before`): if any file
  is outside docs, the suite step runs `bash scripts/test.sh`; otherwise it is
  skipped. The job itself always runs, so the required check `check / test`
  always reports.
- `.github/rulesets/default-branch.json` — requires a pull request and the
  check `check / test`, blocks deletion and force push, and requires resolved
  conversations. No linear-history rule and no required approvals; the merge
  title is a convention, not a rule, because GitHub refuses
  metadata-restriction rules on a user-owned repository.
- `.github/rulesets/release-branch.json` — blocks deletion and force push on
  `refs/heads/release/**`.
- `.github/rulesets/release-tags.json` — blocks deletion and force push on
  `refs/tags/v*`.
- `docs/GIT.md` — the merge policy is rewritten around the merge title, and a
  `## Branch protection` section records the three rulesets.
- Applied live after the merge and the human's approval, in this order:
  `gh api --method POST repos/{owner}/{repo}/rulesets --input
  .github/rulesets/<file>.json` three times, then the repository settings turn
  off squash and rebase merges, then `gh api repos/{owner}/{repo}/rulesets`
  reads the enforcement back.

## Code style
- The workflow copies `skills/libra-github/templates/workflow.yml`; the
  rulesets follow `skills/libra-git-workflow-and-versioning/references/branch-protection.md`:
  file first, apply only after approval, read back. The docs imitate
  `docs/specs/ship-changelog.md`.

## Test plan
- `ruby -ryaml -e 'YAML.load_file(".github/workflows/check.yml")'` — the
  workflow parses; `python3 -m json.tool` on each ruleset — the JSON parses.
- `bash scripts/check-docs.sh` on every document written or edited.
- `bash scripts/test.sh` — the repo's own check still exits 0; the workflow
  runs this unchanged.
- failure path: a PR touching only `docs/` reports green without the six
  suites; a delete of `main` or a `v*` tag is refused.

## Acceptance criteria
- [ ] `gh api repos/nihmtaho/libra-agent-skills/rulesets` lists the three
      rulesets as `active`, and the read-back matches the files.
- [ ] The PR's `check / test` is green; a docs-only follow-up reports green
      with the suite step skipped.
- [ ] `gh api repos/nihmtaho/libra-agent-skills` returns
      `allow_merge_commit: true`, `allow_squash_merge: false`,
      `allow_rebase_merge: false`.
- [ ] `bash scripts/test.sh` exits 0 on the branch before the merge.

## Out of scope
- No required approvals: one contributor; a review rule would block every PR.
- No linear-history rule, no merge queue, no auto-merge.
- No CI change to `scripts/test.sh` itself; the workflow runs it as-is.
- No ruleset on ordinary feature branches beyond the default branch and
  `release/**`.
