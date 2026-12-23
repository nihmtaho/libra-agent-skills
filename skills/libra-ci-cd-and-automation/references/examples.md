# Examples: libra-ci-cd-and-automation

Concrete policy and workflow shapes for the GitHub/CI skill.

## Good

```markdown
<!-- docs/GITHUB.md -->
Issues: one per feature, opened only when docs/PROJECT.md says issues: on.
Pull requests: Conventional Commit title; goal, spec link, verify command, Closes #12.
Required check: `test` on every PR; no `--admin`.
Actions: .github/workflows/check.yml runs lint -> type -> test -> build;
          same commands as ## Run & verify; runtime budget 10 minutes.
```

```yaml
name: check
on: [pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: bash scripts/test.sh
```

## Avoid

```text
- A workflow that deploys to production or holds secrets without the human's
  approval.
- Adding a second, slower check that skips a failing gate.
- Copying the task checklist into the PR body or creating one issue per task.
```

Stop when `gh` is unauthenticated or the required check needs a credential the
project does not have.
