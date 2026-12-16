---
title: upstream-ci-adoption
updated: 2026-12-16
spec: ../specs/upstream-ci-adoption.md
---
# upstream-ci-adoption

## Goal

Adopt the three upstream CI practices this repository lacks — the rank-1
ratchet, the macOS job for the bash suites, the real plugin install smoke —
and record the owner's branch-hygiene rule in the merge policy.

## Architecture

One new zero-dependency node scorer reads the one skill definition
(`lib/skills.mjs`) and the routing cases, and joins `scripts/test.sh` as the
seventh suite. Two new workflow jobs hang off the existing `test` job's
docs-only output and stay non-required; the ruleset and the required check
`test` are untouched. One sentence joins the merge policy.

## Tech Stack

Node ESM (`node:fs`, `node:path`), GitHub Actions (`actions/checkout@v4`,
`actions/setup-node@v4`, `@anthropic-ai/claude-code`), bash.

## Spec

[upstream-ci-adoption](../specs/upstream-ci-adoption.md).

## Global Constraints

- The floor is the measured baseline, 89; it only rises, and lowering it
  needs a line in `docs/CONSTRAINTS.md`.
- No required-check change in this feature.
- The parallel `feat/upstream-adoption` branch renames skills; the floor is
  re-measured when that branch merges.

## Review Focus

The ratchet must be able to go red: the built-in flipped case proves the
grader fails. A scorer that cannot fail is a green wall.

## File Structure

- `scripts/check-routing-rank.mjs` — new.
- `scripts/test.sh` — one line.
- `.github/workflows/check.yml` — two jobs.
- `docs/GIT.md`, `docs/CONSTRAINTS.md`, `CHANGELOG.md`, `docs/PROJECT.md` —
  records.

<a id="task-1"></a>
### Task 1: the rank-1 ratchet

Interfaces:
- Consumes: `lib/skills.mjs` skills, `evals/routing/cases.tsv` cases.
- Produces: `routing rank passed (34/38 at #1, floor 89%)` in
  `scripts/test.sh`.

1. Write `scripts/check-routing-rank.mjs`: tokenize, TF-IDF cosine with the
   name weighted 2x, rank every case, fail below the floor 89.
2. Build in the mutation: one case flipped must turn the scorer red on every
   run, before the real pass.
3. Wire it into `scripts/test.sh` after `test-routing.sh` and run the suite.

<a id="task-2"></a>
### Task 2: the macOS and smoke jobs

Interfaces:
- Consumes: the `test` job's docs-only output.
- Produces: `plugin-macos` and `smoke` reporting on every non-docs push.

1. Give the `test` job an output for the docs-only verdict.
2. Add `plugin-macos` on `macos-latest` running `scripts/test-plugins.sh`.
3. Add `smoke` installing `@anthropic-ai/claude-code`, then `claude plugin
   validate .`, `marketplace add ./` and `plugin install
   libra@libra-agent-skills --scope user`.
4. Validate the YAML with ruby and watch the three jobs on the PR.

<a id="task-3"></a>
### Task 3: the records

Interfaces:
- Consumes: the decisions from Tasks 1 and 2.
- Produces: the merge-policy sentence, the CONSTRAINTS line, the changelog
   entries and the `docs/PROJECT.md` rows.

1. Add the branch-hygiene sentence to the `docs/GIT.md` merge policy.
2. Add the Never line pinning the floor to `docs/CONSTRAINTS.md`.
3. Write the changelog entries and update the `docs/PROJECT.md` run list,
   the sign of success (seven lines) and the feature row.
