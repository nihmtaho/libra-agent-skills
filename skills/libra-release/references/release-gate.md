# Release gate

A version is one number in four places. The release is not done until all four
name it.

| Place | Command | Pass |
|---|---|---|
| `package.json` | `node -p "require('./package.json').version"` | the version |
| npm | `npm view <package> version` | the version |
| git tag | `git ls-remote --tags origin refs/tags/v<version>` | one ref |
| GitHub release | `gh release view v<version> --json tagName --jq .tagName` | `v<version>` |

Run the gate after the tag is pushed, the GitHub release is created, and npm is
published. When a human publishes to npm, wait for them and rerun; a release
called done before npm moves is the mismatch this gate exists to catch.

A project that publishes nothing skips npm in one line. Any other missing place
is a half-release: report which one and do not record the version as done in
`docs/PROJECT.md`. A tag is not a release, and npm alone is not one either.
