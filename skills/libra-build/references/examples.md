# Examples: libra-build

Concrete shape of one task moving through the Build dispatcher.

## Good

```text
Enter: T1 on feature/import, branch feat/import; Done means: bash test.sh exits 0.
Cook:  write the failing import test, see it fail, write the smallest pass.
Slice: one commit, tick T1, ask: "What did you try, and what felt wrong or slow?"
Close: before Pass, list src/import.js and test/import-test.js; ask: "What single
       thing would improve docs/PROJECT.md most?"
Pass:  run libra-code-review-and-quality; fresh session libra-pr-review returns
       PASS <full sha>; ship only on that sha.
```

## Avoid

```text
- Editing src/import.js before a task file and branch exist.
- Skipping the red test because the suite is already green.
- Polishing spacing before the human has tried the working slice.
- Self-issuing a merge PASS, or shipping a different sha than the reviewed one.
```

Spike mode is different: throwaway, no tests, off the main branch, record what
was learned.
