# Examples: libra-incremental-implementation

Concrete slice plan, migration order and polish rhythm.

## Good

```text
T1 — contract + failing test for import; suite green; commit; tick.
T2 — import endpoint behind `importEnabled` flag (default off); commit; tick.
T3 — settings UI behind the same flag; ask: "What did you try, what would you change first?"
T4 — enable the flag, verify the real flow, delete the flag in the same change.
Polish — one detail per pass/commit (empty state, then spacing, then hover).

Migration: expand (add nullable column, dual-write) -> backfill in batches ->
switch reads -> contract (drop) in a later slice; each step names its rollback.
```

## Avoid

```text
- One giant commit that changes the schema, API, UI and tests together.
- Ticking a task before the slice's commit exists, or skipping the feedback
  question because the next slice is already planned.
- A flag with no owner or removal date, or polishing before the core is proved.
```

When you notice unrelated work, write a `NOTICED BUT NOT TOUCHING:` block and
ask whether to open a task; do not fix it in this slice.
