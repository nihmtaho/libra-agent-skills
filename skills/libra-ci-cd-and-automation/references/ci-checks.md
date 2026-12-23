# CI checks

CI exists to say whether a change is safe to merge. It must run the same
command the project runs locally and finish fast enough to read.

## Gate order

Run in one order, failing the run at the first gate:
1. lint
2. type check
3. unit tests
4. build
5. integration tests
6. end-to-end tests
7. dependency or security audit
8. bundle size budget

No gate may be skipped to get green. When a gate fails, fix the code, not the
rule: "fix lint, don't disable the rule".

## Budget and speed

Keep CI under 10 minutes. In order, optimize by:
1. caching dependencies and build artifacts;
2. splitting independent jobs in parallel;
3. path filters for docs-only or unrelated changes;
4. a matrix only where targets genuinely differ;
5. moving slow tests off the critical path after the rest is known safe.

## Secrets

CI secrets come from the platform's secret store, never hardcoded in the
workflow or a script. Least privilege per job; no secret in logs.

## Failure feedback

Give the agent the exact failing CI line and command, not a summary. A lint
failure goes back to lint fixes; a test failure goes to
`libra-debugging-and-error-recovery`.

## Artifact builds

Build each version once and keep the artifact immutable, so a rollback points
at the same build instead of rebuilding it. Deploying and staged rollout stay
outside this skill and route to the upstream `ci-cd-and-automation` skill.
