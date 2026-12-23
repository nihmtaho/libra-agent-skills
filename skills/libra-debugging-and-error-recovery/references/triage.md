# Triage a failure

Use when a failure will not reproduce or its layer is not obvious.

## Non-reproducible failures

Walk the tree in order; stop at the first branch that explains it.

- Timing: log the exact timestamp, widen the race window, run under load or
  with a slower network; failure under load is a race or timeout.
- Environment: compare versions, environment variables, configuration and data
  between the working and failing machine.
- State: isolate from previous actions — fresh session, cleared cache, empty
  database; a failure after another action is leftover state.
- Random: log defensively around the error signature and keep the full input
  that triggered it; do not retry until it passes.

## Localize by layer

- UI: browser console, DOM state and network panel first.
- API: request and response logs, status code, correlation id.
- Database: the query, its plan, schema and the data it read.
- Build: compiler config, lockfile, dependency and environment versions.
- External: connectivity, DNS, authentication, rate limits, provider status.
- Test itself: a false negative — wrong fixture, stale mock, polluted state.

## Bisect and isolate

- `git bisect run <focused test command>` to find the commit that introduced it.
- Shrink to one input, one test and one command before changing code.
- If a test passes alone and fails with the suite, treat shared state as the
  cause, not the test.

## Branch by symptom

- Test failure: check the test expectation, isolation and fixture first.
- Build failure: reproduce the exact command and read the first error line.
- Runtime failure: capture stack, input and the last successful step.
