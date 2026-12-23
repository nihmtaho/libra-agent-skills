# Release rules

`docs/RELEASE.md` is one project's release record: what a version is called,
and every place it must appear before the release is done. The skill owns the
flow; the file owns the facts. Nothing here may be inferred from a file that
happens to exist.

## Shape

- The version scheme: `semver`, `none`, or the project's own rule in one
  line. `none` means this project does not release.
- The published places, one line each: the place, and the command that reads
  its version. The git tag and the GitHub release are the minimum; npm, a
  plugin manifest, a store listing are extras the file names.

## When the file is missing

Ask the human: where must a version appear before this release is done? Never
assume a scheme, and never guess a place from a `package.json` that exists.
Suggest a draft from what is visible — the tag and the GitHub release always;
npm when the project publishes one; anything else they name. Write the file
with the human's answer, and continue the release from it.

## When the human says no

A refusal is an answer, and it must survive this session: write the one line
into `docs/RELEASE.md` — `none`, the reason in the human's words — say the
project does not release, and stop. The next session must not have to ask
again.
