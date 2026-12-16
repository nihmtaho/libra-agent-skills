---
title: upstream-ci-adoption
updated: 2026-12-16
---
# upstream-ci-adoption

## Problem
CI checks the plugin package on Linux alone, never proves the real install
path (`claude plugin marketplace add`) works, and has no gate that notices a
skill description drifting until a human runs the live evals. Upstream
`addyosmani/agent-skills` already runs these: a macOS matrix for the
bash-hook suites, a real plugin validate-and-install smoke job, and a
deterministic TF-IDF rank-1 ratchet over its routing cases with a checked-in
floor.

## Use cases
1. A description edit that makes routing drift lands on a PR: the rank-1
   rate falls below the checked-in floor and the suite goes red.
2. A bash change that works on the runner's Linux bash but breaks on a Mac's
   stock bash is caught by the macOS job before the merge.
3. The `claude plugin marketplace add ./` path breaks on a manifest change:
   the smoke job installs the real plugin and the PR shows it.

## Structure
- `scripts/check-routing-rank.mjs` — new, zero dependencies: TF-IDF cosine
  over each skill's name tokens (weighted 2x) plus description, ported from
  upstream's deterministic tier. Every case in `evals/routing/cases.tsv`
  must rank its skill #1; the suite fails when the rank-1 rate drops below
  the floor `89` (the measured baseline: 34/38). A built-in mutation — one
  case flipped to a skill that cannot rank #1 — must turn the scorer red on
  every run, the same pattern as `evals/run.sh`.
- `scripts/test.sh` — runs the scorer after `test-routing.sh`; the sign of
  success becomes seven lines.
- `.github/workflows/check.yml` — two new jobs, both skipping docs-only
  changes through the `test` job's output: `plugin-macos` runs
  `scripts/test-plugins.sh` on `macos-latest`; `smoke` installs
  `@anthropic-ai/claude-code`, runs `claude plugin validate .`, then
  `marketplace add ./` and `plugin install libra@libra-agent-skills`.
  Neither is a required check yet; the ruleset keeps requiring `test`.
- `docs/GIT.md` — the merge policy gains the owner's branch-hygiene rule: a
  branch whose history reads as noise — more than five commits — is squashed
  into one on the branch before the review; the merge itself is never the
  cleanup.
- `docs/CONSTRAINTS.md` — a Never line pins the floor.

## Code style
- The scorer imitates upstream `scripts/run-evals.js` (tokenize, TF-IDF
  cosine, rank-1 ratchet) in this repo's `.mjs` style (`lib/skills.mjs`);
  the workflow imitates `.github/workflows/check.yml`'s existing job.

## Test plan
- `node scripts/check-routing-rank.mjs` — prints the rate and passes at
  34/38; `bash scripts/test.sh` exits 0 with seven lines.
- failure path: the built-in flipped case must fail the scorer; a description
  edit that drops the rate below 89 fails the suite.
- `ruby -ryaml` on the workflow; the PR shows the three jobs green.

## Acceptance criteria
- [ ] `bash scripts/test.sh` exits 0 and prints seven pass lines, the new one
      reading the rank-1 rate and the floor.
- [ ] The PR's checks show `test`, `plugin-macos` and `smoke` green; a
      docs-only push skips all three.
- [ ] `bash scripts/check-docs.sh` passes on every document written or
      edited.

## Out of scope
- No required-check change: the ruleset keeps requiring `test` only until
  the new jobs prove stable.
- No description rewrite to raise the floor; r2 and r4 score outside the
  top 3 today and stay as recorded drift, not CI failures.
- No windows job: the suite is bash, and macOS covers the Mac bash case.
- No merge-method change: `Merge #N: <short description>` stays, per
  ADR-0012.
