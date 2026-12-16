# Testing checklist

A test earns its place by the failure it can report, not by the coverage it
adds. Prefer the smallest double that still tells the truth, and keep the test
at the level where the behavior lives. Use alongside
`libra-test-driven-development`.

## Doubles ladder

Use the highest rung that works: `Real > Fake > Stub > Mock`.

- Real: the actual implementation in memory. Default for pure logic.
- Fake: a working in-memory substitute (map for a store, queue for a bus).
- Stub: a canned response for one call; no behavior to verify.
- Mock: records calls and returns scripted values; last resort.

Mock only what is slow, non-deterministic or an external side effect: a network
API, email, clock, filesystem outside the sandbox. Never mock an internal
utility, validation or a pure function; test the real one.

An injected exception is not process termination, and a mocked transaction is
not a database rollback. Verify those properties against the real boundary.

## Size and placement

- Small: no I/O, milliseconds; pure logic goes here.
- Medium: crosses one boundary (DB, HTTP, filesystem); integration tests.
- Large: full app path through the UI or process; only critical flows.
- Pyramid: 80% small, 15% medium, 5% large.
- Logic to unit, boundary crossing to integration, critical user flow to E2E.

## Shape

- Arrange, Act, Assert — one blank line between the phases.
- One assertion or one concept per test; a second concept is a second test.
- Name the behavior: "refuses a second transfer in the same minute", not
  "testTransfer".
- Keep setup DAMP: repeat the data that says what this test proves.

## Anti-patterns

- Testing the test framework or a mock's own return value.
- Snapshot abuse: approving a snapshot without reading every changed line.
- No isolation: tests that pass alone fail together because they share state.
- A permanent `skip` or `todo`; delete it or name the issue that reopens it.
