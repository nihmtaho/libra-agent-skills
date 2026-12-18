# Tool table

Each dimension names one command that proves it. Prefer an external tool over
the project's own script over a hand-written check, and always include at least
one external tool.

| Dimension | Rule | Command |
|---|---|---|
| Types | no errors | `tsc --noEmit` or `mypy .` |
| Lint | no new warnings | `eslint .` or `biome check` or `ruff check` |
| Coverage | changed lines >= 80% | lcov + `git diff` lines |
| Secrets | no staged secret | `gitleaks detect --redact` |
| SAST | no new finding | `semgrep --error` |
| Dependencies | no known vulnerable dep | `osv-scanner` |
| Accessibility | zero critical or serious | axe on key pages |
| Performance | LCP <= 2500ms, CLS <= 0.1 | Lighthouse budget |
| Mutation | score >= 60% in diff | `stryker run --mutate <diff>` |

Ratchets may only move up: a threshold lowered today is a violation.

## Fragile points

- `--redact` is mandatory for secret scanners; never print the value.
- Omit a dimension that needs a URL when the project has none.
- Scope semgrep and mutation runs to the diff, not the whole repository.
- Coverage comes from lcov plus `git diff`; do not run the suite twice.
- Verify the guard with one intentional violation, one clean control, and one
  scanner error: each must produce the expected exit status.

## Budgets

- `check:fast` under 5 seconds (edit loop).
- `check:task` under 90 seconds (before a slice commit).
- `check:full` in CI.
