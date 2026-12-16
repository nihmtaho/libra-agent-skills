# Definition of done

A change is done at the smallest scope that was asked. Use each group at the
level that applies: a task needs Correctness and Quality; a feature adds
Integration and Documentation; a release needs all five.

## Correctness

- Every acceptance criterion is met and shown by a command or observation.
- The code runs for real, not just compiles or type-checks.
- Each new test fails without the change and passes with it.
- No existing test or behavior regressed.
- Edge cases and error paths are handled, not only the happy path.

## Quality

- Names reveal intent; no misleading or abbreviated names.
- Business logic is not duplicated across callers.
- No dead code, debug output or commented-out blocks left behind.
- The diff stays within the agreed scope; adjacent cleanup is a separate task.
- Formatter, linter and type check pass on the changed code.

## Integration

- The change runs inside the whole system, not only its unit test.
- Migration, configuration and feature flag steps are present and reversible.
- Backward compatibility holds for existing callers and stored data.

## Documentation

- Changed API or user-visible behavior is documented.
- An ADR records the decision when it is hard to reverse.
- Wording stays timeless: no "now", "currently" or dated claims.

## Ship-readiness

- Untrusted input is validated, authorization is checked, data is handled
  safely.
- Critical paths emit the logs or metrics needed to notice failure.
- A rollback path exists and is named.
- A human has approved the change or its review verdict.
