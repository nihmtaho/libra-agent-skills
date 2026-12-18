# Floor guard

The floor guard proves a diff did not lower the project's quality bar. It reads
the diff and reports; it changes no files.

## Input

The diff from the merge base to the working tree, including untracked files:

- base: `git merge-base HEAD <default-branch>`
- tracked changes: `git diff <base> --` plus staged changes
- untracked files from `git ls-files --others --exclude-standard`

## What it detects

The five bar-lowering moves:
1. threshold lowered (coverage, performance, lint rule severity);
2. test made easier (skip, removed assertions, deleted test file);
3. checker silenced (ignore comment, disabled rule, removed check);
4. unfinished work (stub, TODO, empty catch, `throw new Error("Not implemented")`);
5. a new exception nobody discussed (added ignore or disabled check with no
   note in `docs/CONSTRAINTS.md`).

## Output and exit codes

- exit 0: no violation.
- exit 1: at least one violation.
- exit 2: cannot run (not a git repo, missing base, tool failure).

Report one line per finding: `${file}:${line}` plus the rule name. Never print
the matched secret value or the whole file.

## Patterns to match

- `@ts-ignore`, `@ts-expect-error`, `eslint-disable`, `biome-ignore`
- `# noqa`, `# type: ignore`, `pylint: disable`
- an empty `catch` block or `except: pass`
- `TODO`, `FIXME`, `throw ... Not implemented`
- `.skip`, `.only`, `xit`, `xdescribe` without a linked reason
