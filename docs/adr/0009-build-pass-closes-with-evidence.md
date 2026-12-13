---
title: The Build pass closes through an independent review and leaves evidence
updated: 2026-12-13
---
# ADR-0009: The Build pass closes through an independent review and leaves evidence

## Context

`libra-build` is the Build entry point. Its order ends at
`libra-doubt-driven-development`: `libra-verify-work`, `libra-change-review` and
`libra-ship` exist, but no Build file hands the task to them. `change-review`
also forbids reviewing the session's own work, so the exit cannot happen in the
same session without breaking that rule.

The eval notes record the same shape in four places: `build` does not commit the
slice, `subagent-driven-development` does not pass the `Touches:` limit,
`root-cause` proposes but does not apply the shared fix, and `simplify-change`
batches changes. The rules are written; the evidence is not.

The routing table calls itself full, but `docs/PROJECT.md` points at it and one
row says `ship` instead of `libra-ship`; three skills have no row at all. The
contract suite stays green because nothing resolves the names.

## Decision

- Build has three stages: **enter** the task and branch, **cook** with TDD,
  incremental slices and the conditional skills, then **pass** through
  `libra-verify-work`, a fresh-session `libra-change-review` bound to the head
  sha, and `libra-ship` on that same sha. A stale `PASS` does not ship.
- `libra-documentation-and-adrs` runs before the review when the change makes a
  document false.
- The four disciplines leave their evidence in an artifact that already exists:
  the first red line in the commit body (TDD), the slice commit and its ticked
  box (incremental), the quoted `Touches:` in the subagent dispatch, and the
  guard red on the parent commit (root-cause). No new run-log document.
- The routing table lists every skill once, with how it is entered. The suite
  resolves every row and every skill, and a mutation proves the check can fail.
- Security (authorization, secrets, untrusted input) is a review lens, not a new
  skill. A schema or data migration is a contract inside
  `libra-incremental-implementation`, not a new skill in this version.

## Rejected options

- **A per-feature `docs/build/<feature>.md` run log.** Rejected: a second state
  file that drifts from the task file and the commit history; the evidence
  already has homes.
- **Self-review in the same session.** Rejected: `libra-change-review` forbids
  it, and a review of your own reasoning is not independent.
- **Fold verify and review into `ship`.** Rejected: verify runs in the working
  session, review must be fresh, and ship is the merge; they judge different
  commits.
- **Leave the routing table entry-only.** Rejected: it calls itself full, and a
  typo plus three orphan skills survived a green suite.
- **Add `libra-security-review` and `libra-data-migration` now.** Rejected: two
  new descriptions for one-line lenses, and the routing set grows past what the
  evidence asks for. Add them when a project hits each case twice.

## Consequences

- A finished task needs a second session or a subagent before it can ship. That
  is the price of an independent review.
- `libra-build` is at 78 of 80 lines. The pass and the hand-off must replace
  duplicate text (the question rule and the spike rule) rather than raise the
  cap.
- The routing table grows to 30 rows and 10 cases. The coverage guard is green
  on day one only because the cases land first.
- The commit body and the subagent dispatch get longer by one line. The task
  file and the commit stay the only state.
- A project with no subagent must use a human or a fresh session; `build` stops
  rather than review itself.
