# Examples: libra-decide

Concrete shape of an ADR that a future reader can re-check.

## Good

```markdown
---
title: Store retry state in the job row
updated: 2026-12-22
---
# ADR-0004: Store retry state in the job row

## Context
Workers restart mid-upload; an in-memory counter resets and uploads retry forever.

## Decision
Persist retry_count on the job row and enforce the limit in the shared worker.

## Rejected options
- Redis counter: adds a service the project does not run; one more outage mode.
- Per-caller retry checks: the same bug returns in the next caller.

## Consequences
- One migration adds the column; old jobs backfill to 0.
- The job row becomes the source of retry truth; callers stop tracking retries.
```

## Avoid

```text
Decision: use Redis.
Rejected: SQL is slower.
No downsides.
```

"More complex" or "slower" without the concrete cost is not a reason, and an
ADR with no downside is marketing.
