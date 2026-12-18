---
title: Release rules for libra-agent-skills
updated: 2026-12-16
---
# Release rules for libra-agent-skills

The release rules of this repository: the version scheme, and every published
place a version must reach. `libra-ship-and-release` reads this file and never assumes
a place it does not name. A scheme of `none` would mean this project does not
release; this one does.

## Version scheme

`semver`. The version is the git tag `vX.Y.Z` and the heading in
[CHANGELOG.md](../CHANGELOG.md); `libra-ship-and-release` is the only skill that writes
either. Before 1.0, a new skill is a minor and a fix is a patch.

## Published places

A release is one version in every published place below; a missing place is a
half-release, not a smaller one. The human may publish to npm by hand; the
gate waits and reruns.

| Place | Command |
|---|---|
| `package.json` | `node -p "require('./package.json').version"` |
| `.claude-plugin/plugin.json` | `node -p "require('./.claude-plugin/plugin.json').version"` |
| Marketplace metadata | `node -p "require('./.claude-plugin/marketplace.json').metadata.version"` |
| npm | `npm view libra-agent-skills version` |
| Git tag | `git ls-remote --tags origin refs/tags/v<version>` |
| GitHub release | `gh release view v<version> --json tagName --jq .tagName` |
