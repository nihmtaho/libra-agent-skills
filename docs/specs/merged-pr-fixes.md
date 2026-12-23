---
title: merged PR follow-up fixes
updated: 2026-12-23
---
# merged PR follow-up fixes

## Problem

PRs #16, #20, #21, #22 and #23 are merged, and the automated suite passes, but
the review found contract gaps the suite does not cover: eval fixtures do not
match their prompts, the release fixture fails the docs check, the pre-commit
secret guard misses quoted JSON keys, the Start-here lines contradict their
skills, the live gate crashes on malformed metadata and accepts misspelled
threshold keys, and several live documents carry stale counts and names.

## Use cases

1. A developer runs an eval case or inventory check and gets a sandbox whose
   state and tests match the case's prompt.
2. A developer runs the pre-commit hook on a JSON secret and the commit is
   refused.
3. A model follows `libra-spec-driven-development`, `libra-ship-and-release`
   and `libra-ci-cd-and-automation` and gets consistent instructions.
4. A human runs the live stress gate and invalid metadata or baseline keys
   produce structured failures instead of a crash or a silent pass.
5. A reader sees current names, counts and dates in the evals, stress and
   project records.

## Structure

- `evals/skills/fixtures.sh`, `evals/skills/libra-build/evals.json` and the
  other per-skill eval files — dedicated states for the mismatched cases.
- `.githooks/pre-commit`, the git hook template, `scripts/test-plugins.mjs`
  and their docs — quoted-key value-shaped secret coverage.
- `skills/libra-spec-driven-development/SKILL.md`,
  `skills/libra-ship-and-release/SKILL.md` and
  `skills/libra-ci-cd-and-automation/SKILL.md` — Start-here and heading
  alignment.
- `evals/stress/run.mjs`, `evals/stress/README.md`,
  `evals/stress/RESULTS.md` and `evals/stress/baseline.json` — validation,
  reproducible split steps and current dates/counts.
- `evals/README.md`, `CHANGELOG.md`, `docs/PROJECT.md`,
  `docs/adr/0015-reference-presentation-conventions.md` and
  `docs/plans/2026-12-16_upstream-adoption.md` — current records.
- `references/` and their `references/shared/` copies — owner lines and
  byte-identical sync.
- `scripts/test-routing.sh` — negative-case routing guard.

## Code style

- Keep skill prose imperative and one rule per sentence.
- Keep shell checks bash and one failure line per problem.
- Keep shared references byte-identical through `sync-shared-references.sh`.
- No new dependency and no second state file.

## Test plan

- `bash scripts/test.sh` — all seven pass lines.
- `bash evals/skills/run.sh --inventory` — every sandbox builds.
- `bash evals/stress/run.sh --check --load 1000` — baseline floors met.
- `bash evals/stress/run.sh --self-test` — invalid live metadata and baseline
  mutations fail.
- Reproduce the release sandbox docs check and the JSON secret hook case.

## Acceptance criteria

- [ ] Each reported fixture case has a state matching its prompt, and the
      release sandbox passes `check-docs.sh docs/PROJECT.md`.
- [ ] The pre-commit hook refuses a JSON secret with a quoted key and the hook
      test covers it.
- [ ] Spec, ship and CI/CD Start-here lines agree with their templates and
      scope.
- [ ] The live gate returns structured errors for JSON null metadata and
      unknown or non-numeric threshold keys; split steps are documented.
- [ ] Stale names, counts, dates and missing owner lines are corrected, and
      the shared-reference sync check passes.
- [ ] `bash scripts/test.sh` exits 0 with seven pass lines, inventory and
      stress check pass, and self-tests pass.

## Out of scope

- Historical release notes before `## [Unreleased]`.
- Rewriting past specs, plans or ADRs that record earlier behavior.
- Adding new skills, changing routing descriptions or changing the plugin's
  public package shape.
