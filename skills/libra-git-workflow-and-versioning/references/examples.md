# Examples: libra-git-workflow-and-versioning

Concrete shapes for the four git decisions and the local hook.

## Good

```markdown
<!-- docs/GIT.md -->
## Branching model
Trunk-based; short `feat/<slug>` branches merge at least daily.
## Merge policy
Keep commits that each build and pass; squash a WIP branch before review.
## Version scheme
semver; the version is the git tag and the CHANGELOG heading.
## Commit format
Conventional Commits; header only (`feat: add the export button`), no trailers.
```

```bash
git config core.hooksPath .githooks
git switch -c feat/export-button
git commit -m "feat: add the export button"
```

## Avoid

```text
- A long-lived develop branch with no written reason.
- Squashing a branch whose commits each passed the suite, after review.
- Adding a Co-Authored-By or AI signature line the hook refuses.
- Committing directly on main when docs/GIT.md does not allow it.
```

Clean the history before review, never after a verdict: a rebase or
fast-forward rewrites the sha a review was bound to.
