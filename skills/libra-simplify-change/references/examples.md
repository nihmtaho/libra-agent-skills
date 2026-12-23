# Examples: libra-simplify-change

Concrete good and bad simplification shapes.

## Good

```js
// Before: a wrapper that only forwards and has one caller
export function saveRecord(record) {
  return store.write(record)
}
// After: caller uses the boundary directly; same behavior, same tests
store.write(record)
```

```text
One removal, one full suite run. For a bulk deletion: interview fixes the
modules and evidence; remove one dead path; run the suite; stop before any
removal that changes behavior.
```

## Avoid

```text
- Deleting "half the codebase" because the number looks good.
- A refactor that also changes behavior in the same commit.
- Removing a line you cannot explain (Chesterton's fence) or batching five
  removals into one test run.
```

Stop when the next removal would change behavior or needs a new test to stay
safe; a red suite is not the time to simplify.
