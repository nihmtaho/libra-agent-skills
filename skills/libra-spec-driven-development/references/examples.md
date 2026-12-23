# Examples: libra-spec-driven-development

Concrete compact spec before code.

## Good

```markdown
## Problem
A team cannot start from the work it already tracks elsewhere, so importing a
CSV into the task list matters.

## Use cases
1. A team member uploads a valid CSV and sees one task per row.
2. A row with no title is rejected and creates no task.
3. Re-uploading a corrected file creates only the missing tasks.

## Structure
- `src/import.js` — parse rows, reject invalid rows, expose `importRows`.
- `src/tasks.js` — persist accepted rows through the existing store.

## Code style
- Follow `src/tasks.js`: one exported function in `src/import.js`, plain
  objects, and `{ code, message }` errors like the existing parser.

## Test plan
- `bash scripts/test.sh` — proves the happy path and the invalid-row path.

## Acceptance criteria
- [ ] A valid CSV row creates exactly one task.
- [ ] A row with no title returns an error and creates no task.
- [ ] Re-uploading a corrected file creates only the tasks that were missing.

## Out of scope
- XLSX import; scheduled sync.
```

## Avoid

```text
- Acceptance: "It works."
- No `Use cases` or `Code style` section: the spec does not say who does what
  or which surrounding convention the code follows.
- No limits or out-of-scope line; no failure path in the test plan.
- Guessing a module seam or missing requirement into the body instead of
  listing it under Open questions.
```

Half a page plus acceptance; an ADR is needed before the spec is done when a
choice has a rejected alternative.
