# Definition of done

Acceptance criteria answer whether this task built the thing asked; this list
is the standing floor every change clears to count as done, and a task is
done only when both hold. Use each group at the level that applies: a task
needs Correctness and Quality; a feature adds Integration and Documentation;
a release needs all five. Use alongside `libra-incremental-implementation`.

## Correctness

- [ ] Every acceptance criterion is met and shown by a command or observation.
- [ ] The code runs for real, not just compiles or type-checks.
- [ ] Each new test fails without the change and passes with it.
- [ ] No existing test or behavior regressed.
- [ ] Edge cases and error paths are handled, not only the happy path.

## Quality

- [ ] Names reveal intent; no misleading or abbreviated names.
- [ ] Business logic is not duplicated across callers.
- [ ] No dead code, debug output or commented-out blocks left behind.
- [ ] The diff stays within the agreed scope; adjacent cleanup is a separate task.
- [ ] Formatter, linter and type check pass on the changed code.

## Integration

- [ ] The change runs inside the whole system, not only its unit test.
- [ ] Migration, configuration and feature flag steps are present and reversible.
- [ ] Backward compatibility holds for existing callers and stored data.

## Documentation

- [ ] Changed API or user-visible behavior is documented.
- [ ] An ADR records the decision when it is hard to reverse.
- [ ] Wording stays timeless: no "now", "currently" or dated claims.

## Ship-readiness

- [ ] Untrusted input is validated, authorization is checked, data is handled
      safely.
- [ ] Critical paths emit the logs or metrics needed to notice failure.
- [ ] A rollback path exists and is named.
- [ ] A human has approved the change or its review verdict.

## Red flags

- [ ] "Done, I just have not run it yet" — unverified work is not done.
- [ ] "The tests pass" as the whole answer while docs, regressions or runtime
      checks were skipped.
- [ ] A bar that moves with deadline pressure; done is done at any speed.
- [ ] Acceptance criteria treated as the whole bar, with no quality floor.
- [ ] "Done" declared where a human verdict is needed and none was given.
