# Release gate

A version is one number in every place the project's `docs/RELEASE.md` names.
The release is not done until all of them show it.

Run the gate after the tag is pushed and the GitHub release is created, and
after any publish a human did by hand. Every named place is checked by the
command recorded with it. A place named without a command: ask the human for
the command that reads it, never guess one.

A place that still shows the old version is a half-release: name the place in
one line, do not record the version as done in `docs/PROJECT.md`, and wait or
rerun. A tag alone is not a release, and one green place among the named ones
is not one either; a manifest that lags keeps every client on the old version.
`none` in the file means there is no gate to run: the project does not
release.
