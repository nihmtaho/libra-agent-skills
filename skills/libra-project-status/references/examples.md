# Examples: libra-project-status

Concrete four-line output and the drift check behind it.

## Good

```text
What it is: a task tracker that opens from one markdown state file.
Where it stands: import flow is in progress; 3 of 5 tasks checked.
Half-done: docs/tasks/import.md — T4 unchecked.
Next: add the invalid-row fixture before implementing T4.
```

```bash
git log -1 --format=%H -- docs/tasks/import.md
git log -1 --format=%H -- src/import.js
git merge-base --is-ancestor <doc> <code>   # behind code -> say stale: ...
```

## Avoid

```text
- A paragraph of project history instead of the four labels.
- Starting the next task or editing docs/PROJECT.md while reporting status.
- Printing "stale" when the doc commit is the same as the code commit, or
  claiming current when git is shallow or unavailable.
```

No `docs/PROJECT.md`: stop and say to run `libra-bootstrap-project`.
