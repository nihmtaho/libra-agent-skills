---
name: libra-release
description: Cut a version from the default branch — changelog, tag, notes — after the work has landed. Use when the default branch already holds the work and a version, tag or publish is wanted.
---

# libra-release

A release is a claim that one specific commit is the product, checkable by someone who was not in the room.

## When to use

Use when the work is already on the default branch and the human asks for a version, a tag or a publish.
Not for merging a change: that is `libra-ship`. Not for a feature branch, a dirty tree,
or a release with nothing to record.

## Read first

1. `git rev-parse --abbrev-ref HEAD`, `git status --short`, and the remote line of
   `git status -sb`.
2. `docs/RELEASE.md` — the project's release rules: the version scheme and every
   published place. No file: ask as `references/release-rules.md` says; never
   assume a scheme or a place.
3. `CHANGELOG.md` — the unreleased section, and the version that follows it.
4. `docs/PROJECT.md` — the `## Next` list, and `done` rows not yet released.
5. The last tag: `git describe --tags --abbrev=0`.

## Steps

1. Four gates, stop at the first that fails:
   - `git rev-parse --abbrev-ref HEAD` prints the default branch, never a feature branch.
   - `git status --short` prints nothing.
   - `git status -sb` says neither `ahead of` nor `behind`, and names an upstream.
   - `git tag -l v<version>` and `git ls-remote --tags origin refs/tags/v<version>` both exit 0 and print nothing.

   A tag cut from a feature branch is public before review; moving it afterwards
   is a lie. Ahead means push, behind means pull, no upstream means set one.
2. Rules gate, from `docs/RELEASE.md`. `none`: stop here, before the changelog.
   No file: ask the human where a version must appear, suggest the draft, write
   it with them as `references/release-rules.md` says; a refusal is the `none`
   line, written, and the release ends. `semver`: patch for a fix, minor for a
   new capability before 1.0, major after 1.0. Any other scheme: follow the
   file's rule, or stop and report it. A rename or removal that breaks an
   install gets one line, with the fix command.
3. Changelog before the tag: `## [<version>] - <date>` with Added, Changed and
   Removed, one line per change, never per file. An empty section means there is
   no release: stop.
4. Suite green on this exact commit, run as `## Run & verify` says. Green from
   before the last merge is not green. Run `bash scripts/check-docs.sh
   docs/PROJECT.md`: if a closed feature still has a task file or a dead task
   link, report the FAIL and name `libra-ship`, never fix it.
5. Tag annotated on the default branch tip, then push the branch, then the tag:
   `git tag -a v<version> -m "<one line>"`, `git push origin <branch>`,
   `git push origin v<version>`.
6. Notes: copy `templates/release-notes.md` to `/tmp/<version>-notes.md`, drop
   its frontmatter and comment, fill every entry from the changelog section,
   claiming nothing the changelog does not. Publish with `gh release create
   v<version> --title "v<version>" --notes-file /tmp/<version>-notes.md`. No
   `gh`, or it errors: stop and say the release is tagged but unpublished.
7. Run the gate in `references/release-gate.md`: every place `docs/RELEASE.md`
   names shows the version, and `gh release view v<version>` shows no `<`
   placeholder. A tag is not a release.
8. Record the next version's first item in `docs/PROJECT.md` `## Next`.

## Write

`CHANGELOG.md`, `docs/RELEASE.md` when the intake wrote it, `docs/PROJECT.md`
`## Next`, the tag, and the release note.

Run `bash scripts/check-docs.sh <the file you wrote>` and fix every FAIL before
you finish; no script in the project: say so in one line and continue.

## Stop

Stop when the branch is not the default one, has no upstream, or is ahead of or
behind its upstream; when the tree is dirty; when the tag exists locally or on
the remote; when `docs/RELEASE.md` is missing and the human has not said where
a version must appear, or says no and the `none` line is written; when the
changelog section is empty; when the scheme is `none` or a rule this skill does
not know; when the suite or task check is red; or when the release gate fails.
Report which gate failed and the command output that shows it.
