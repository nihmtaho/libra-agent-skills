# Release gate

A version is one number in every published place. The release is not done until
all of them name it.

| Place | Command | Pass |
|---|---|---|
| `package.json` | `node -p "require('./package.json').version"` | the version |
| Claude plugin | `node -p "require('./.claude-plugin/plugin.json').version"` | the version |
| Claude marketplace | `node -p "require('./.claude-plugin/marketplace.json').metadata.version"` | the version |
| npm | `npm view <package> version` | the version |
| git tag | `git ls-remote --tags origin refs/tags/v<version>` | one ref |
| GitHub release | `gh release view v<version> --json tagName --jq .tagName` | `v<version>` |

Run the gate after the tag is pushed, the GitHub release is created, and npm is
published. When a human publishes to npm, wait for them and rerun; a release
called done before npm moves is the mismatch this gate exists to catch.

A project that publishes nothing skips npm in one line, and a project without a
Claude plugin skips those two rows. Any other missing place is a half-release:
report which one and do not record the version as done in `docs/PROJECT.md`. A
tag is not a release, npm alone is not one, and a plugin manifest that lags keeps
Claude on the old version.
