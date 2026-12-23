# Examples: libra-subagent-driven-development

Concrete overlap table and dispatch brief.

## Good

```text
Overlap table:
  T1 touches src/a.js, test/a.test.js
  T2 touches src/b.js, test/b.test.js     -> disjoint: run T1 and T2 in parallel
  T3 touches src/a.js                      -> shares a path: run after T1

Dispatch (one subagent):
  Task: docs/tasks/import.md T1
  Spec clause: "A valid CSV row creates exactly one task."
  Command to go green: bash scripts/test.sh
  Limit (quoted): Touches: `src/a.js`, `test/a.test.js`
  Return: files changed, real command output, what you could not verify.
```

The parent runs the suite after each return and commits one slice at a time;
subagents never commit, push or tick boxes.

## Avoid

```text
- Dispatching two tasks that share a file, however small the shared change.
- Omitting the Touches limit, or letting a subagent inherit the whole repo.
- Trusting "tests pass" without running the suite in the parent.
```

For a prototype pass, the overlap table uses prototype directories and the
parent merges none of them.
