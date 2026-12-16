# Code review checklist

Judge the diff on the five axes; every finding names its axis. Security is the
safety axis: authorization on every new path, no secret in the diff or a log,
untrusted input validated at the boundary, and a new dependency is a
supply-chain decision.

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
moved without a line there is a finding. Label every finding `Critical`,
`Required`, `Nit`, `Optional` or `FYI`; `Critical` and `Required` are blocking
and make a FAIL, and `PASS` carries the full sha.
