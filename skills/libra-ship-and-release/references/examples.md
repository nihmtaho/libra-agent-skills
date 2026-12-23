# Examples: libra-ship-and-release

Concrete merge and release checkpoints.

## Good

```bash
git rev-parse HEAD                      # must equal the PASS <sha>
bash scripts/test.sh                    # exact ## Run & verify command
# Update PROJECT.md row to done, append CHANGELOG under [Unreleased], delete task file
git switch main && git merge --no-ff feat/import   # mechanism docs/GIT.md names

# Release only from the default branch after the merge
git rev-parse --abbrev-ref HEAD         # main
git status --short                      # empty
git status -sb                          # neither ahead nor behind
git tag -l v1.4.0 && git ls-remote --tags origin refs/tags/v1.4.0
git tag -a v1.4.0 -m "Import flow"
git push origin main && git push origin v1.4.0
gh release create v1.4.0 --title "v1.4.0" --notes-file /tmp/1.4.0-notes.md
```

## Avoid

```text
- Tagging or publishing from a feature branch, or with a dirty tree.
- Merging a PASS for a different sha, or bypassing a red required check with --admin.
- An empty changelog section, or release notes that claim more than the changelog.
- Leaving a closed feature's task file or its markdown links behind.
```

Read the release rules from `docs/RELEASE.md`; no file, no inferred scheme.
