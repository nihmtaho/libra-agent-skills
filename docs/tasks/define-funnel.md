---
title: Define funnel — v0.3.1
updated: 2026-12-05
spec: ../specs/define-funnel.md
---
# Define funnel — v0.3.1

Stopped at: done 2026-12-05, released as `v0.3.1`.

## Checkpoint

`bash scripts/test.sh` exits 0 with six green lines, and every Define skill
description still matches exactly one routing case.

- [x] **T1 — the ladder in `libra-start` and the routing table**
      Done means: a feature request, app improvement or hunch starts at
      `libra-interview-me`; `libra-idea-refine` runs only when more than one
      direction is alive; `libra-constraint-driven-development` runs before the
      spec; the routing table says the same.
      Touches: `skills/libra-start/SKILL.md`,
      `skills/libra-start/references/routing.md`, `README.md`
      Depends on: none

      Done 2026-12-05: the feature lane names interview first, idea-refine only
      when needed, then constraint, then spec; the routing table and the README
      paragraph say the same.

- [x] **T2 — the four Define skills agree**
      Done means: interview claims the raw request and hands off without
      writing; idea-refine claims only the post-interview moment; constraint
      claims the bar step and reads the interview summary; spec stops on a
      missing bar.
      Touches: `skills/libra-interview-me/SKILL.md`,
      `skills/libra-idea-refine/SKILL.md`,
      `skills/libra-constraint-driven-development/SKILL.md`,
      `skills/libra-spec-driven-development/SKILL.md`
      Depends on: T1

      Done 2026-12-05: interview still writes nothing and hands off; idea-refine
      requires the four-line summary; constraint reads it and confirms an
      existing bar; spec stops when `CONSTRAINTS.md` is missing.

- [x] **T3 — tests say the new order**
      Done means: `scripts/test-routing.sh` and `evals/routing/cases.tsv` route
      a feature request to `libra-interview-me`, a post-interview widen to
      `libra-idea-refine`, and keep one skill per description; the `libra-start`
      and `libra-interview-me` evals expect the new order.
      Touches: `scripts/test-routing.sh`, `evals/routing/cases.tsv`,
      `evals/skills/libra-start/evals.json`,
      `evals/skills/libra-interview-me/evals.json`,
      `evals/skills/libra-idea-refine/evals.json`
      Depends on: T1, T2

      Done 2026-12-05: `bash scripts/test.sh` printed six green lines,
      `bash evals/skills/run.sh --inventory` printed `inventory passed`, and
      `bash evals/routing/run.sh --self-test` printed `self-test passed`.

- [x] **T4 — v0.3.1**
      Done means: `bash scripts/test.sh` is green, `CHANGELOG.md` has
      `## [0.3.1]`, `package.json` says `0.3.1`, the tag `v0.3.1` is on `main`,
      the GitHub release exists, and `npm view libra-agent-skills version`
      prints `0.3.1`.
      Touches: `CHANGELOG.md`, `package.json`, `docs/PROJECT.md`
      Depends on: T1–T3

      The untracked `opencode.json` must be moved aside before the release gate;
      it is local config, not part of the package.

      Done 2026-12-05: `npm view libra-agent-skills version` prints `0.3.1`, the
      tag `v0.3.1` is pushed, and `gh release view v0.3.1` shows the release.

## Checkpoint — after T4

`bash scripts/test.sh` exits 0, `npm view libra-agent-skills version` prints
`0.3.1`, and `gh release view v0.3.1` shows no placeholder.
