---
title: Every new idea enters the interview funnel
updated: 2026-12-05
---
# define funnel: interview, widen, set the bar, then spec

## Problem

`libra-start` sends only some requests through the Define skills: interview when
the request has two readings, idea-refine when it is a hunch, spec when the
direction is clear. A normal feature request ("add dark mode") skips the
interview and the widening step. `docs/CONSTRAINTS.md` is written only when a
project has no bar; starting a feature does not confirm or extend it. The
pipeline covers ambiguity, not the common case, and a spec can be written
against no bar.

## Use cases

1. A human starts a new idea, feature request or app improvement: the agent
   restates it, interviews, and only then shapes it.
2. The interview leaves more than one direction: `libra-idea-refine` widens five
   to seven options and keeps one.
3. Before the spec, `libra-constraint-driven-development` sets or confirms the
   bar in `docs/CONSTRAINTS.md`; a missing bar stops the spec.

## Rules

1. Entry: every new idea, feature request, app improvement or behavior change
   goes through `libra-start`, then `libra-interview-me` first. A clear request
   gets question zero and a one-line confirmation; a vague one gets the full
   interview.
2. After the interview: `libra-idea-refine` only when more than one direction is
   alive; otherwise the funnel skips it.
3. Then `libra-constraint-driven-development`: set the bar when missing, extend
   it when the feature needs a new area, confirm it otherwise. It stays the only
   writer of `CONSTRAINTS.md`.
4. Then `libra-spec-driven-development`; it reads `CONSTRAINTS.md` and stops if
   the bar is missing and was not set.
5. `libra-interview-me` keeps "write nothing" and hands its four-line summary to
   the next skill.
6. No new skill and no owner change.

## Acceptance criteria

- [x] `libra-start` names the order interview -> idea-refine (only when needed)
      -> constraint -> spec -> plan -> build for a feature or behavior change.
- [x] `libra-interview-me` accepts a feature request, an improvement and a hunch,
      and hands to idea-refine or constraint without writing.
- [x] `libra-idea-refine` claims the post-interview moment, not a raw hunch.
- [x] `libra-constraint-driven-development` is named in the feature lane and
      reads the interview summary.
- [x] `libra-spec-driven-development` stops when `CONSTRAINTS.md` is missing and
      the bar was not set.
- [x] `bash scripts/test-routing.sh` passes with a feature request routed to
      `libra-interview-me`, a post-interview widen to `libra-idea-refine`, and no
      description collision.
- [x] `bash scripts/test.sh` exits 0 with six green lines.
- [ ] A live `libra-start` run on a clear feature asks one interview question
      before naming a spec (manual; recorded in the task).

## Out of scope

- No new skill; the Define set stays four.
- No change to the widening steps, the eight-question cap or the bar template.
- No hook or automatic gate; the funnel is prose plus routing tests.
- No change to `docs/GIT.md` or the release process.

## Open questions

- `0.4.0` runs on `feat/trust-release`; it must merge `main` after `v0.3.1` so
  the funnel is not lost. That merge belongs to the `0.4.0` task, not this one.
