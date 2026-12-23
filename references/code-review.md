# Code review checklist

Judge the diff on the five axes; every finding names its axis. Security is the
safety axis: authorization on every new path, no secret in the diff or a log,
untrusted input validated at the boundary, and a new dependency is a
supply-chain decision. Use alongside `libra-code-review-and-quality`, and
`libra-pr-review` at the gate.

## The five axes

- Task fit: does it do what the task's acceptance line says?
- Safety: is it safe with bad input?
- Readability: can the next reader follow it?
- Tests: is the behavior tested, including one failure path?
- Truth: do `PROJECT.md`, the spec and the task file still tell the truth?

## The five bar-lowering moves

A green suite proves nothing if the bar moved. Check each move:

- A threshold or budget lowered.
- A test made easier: a `skip`, a deleted file, or assertions removed.
- A checker silenced: a new `@ts-ignore`, `eslint-disable` or coverage ignore.
- Unfinished work: a stub that throws, an empty catch, or a TODO.
- A new exception nobody discussed.

The project's own bar is `docs/CONSTRAINTS.md` when it exists; a number that
moved without a line there is a finding.

## Severity

- `Critical`: data loss, security hole, broken contract, regression. Blocks.
- `Required`: must fix before merge. Blocks.
- `Nit`, `Optional`, `FYI`: never blocking; suggestions and notes.
- Label every finding with one of these; `Critical` and `Required` make a
  FAIL, and `PASS` carries the full sha.

## Change sizing

- About 100 changed lines is a good review; about 300 is acceptable when it is
  one logical change; about 1000 must be split.
- A file near 1000 lines is a signal to inspect, not to wave through: look for
  mixed responsibilities and a split that keeps behavior identical.

## Structural remedies

- Replace a long conditional chain with a typed model or dispatcher.
- Merge duplicate branches; one branch, one reason.
- Separate orchestration from business logic.
- Move feature logic back to the package that owns it.
- Reuse the canonical helper instead of a near-copy.
- Make the type boundary explicit; convert at the edge, not everywhere.
- Delete pass-through wrappers that add nothing.
- Split an oversized file by responsibility.

## Presumptive blockers

- Complexity moved around rather than removed.
- A file grown past its size boundary.
- Feature logic added to a shared module.
- A near-duplicate of an existing canonical helper.
- A silent fallback that hides a violated invariant.

## Dependencies

- Read the changelog and release notes; never trust semver alone.
- One dependency per change.
- Tests green before and after the swap.
- Review the lockfile diff; never edit the lockfile by hand.

## Honesty

- Never a drive-by `LGTM`; name the evidence read.
- Quantify the cost — "N+1 adds ~50ms per item" — not "might be slow".
- Accept the human's override, but record it and what it moved.
