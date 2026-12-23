# Agent-first command use

A command a skill recommends must run without a human and speak a form the
caller can parse. Use this when a step names a CLI tool, changes its flags, or
hands its output to another command. Use alongside `libra-code-review-and-quality`,
`libra-context-engineering`, `libra-debugging-and-error-recovery` and
`libra-git-workflow-and-versioning`, which name this file in `## Read first`.

## Six gates for a default command

1. Non-interactive: it finishes without prompts, a TTY, a pager or user input.
2. Parseable: it has a documented machine-readable format, and color, progress
   bars and decoration can be turned off.
3. Explicit exits: success, an empty result and a failure are three different
   documented states; no prose is parsed to tell them apart.
4. Deterministic: the same inputs give the same fields and order, or the
   caller applies a stable sort.
5. Safe to probe: a read-only, dry-run or idempotent form exists and runs
   before any mutation.
6. Maintained: the upstream is active, the license fits, and the flags work on
   the minimum version the step names.

A tool that misses one gate is an optional enhancement: probe for it, name a
portable fallback, and never let the workflow depend on it.
Never invent a binary, a flag or a fallback; record the version the
recommendation was verified against. No dependency is added to make output
prettier: the repository's own tools, the standard library and native platform
commands come first.

## Patterns

- `rg`: exit 1 is an empty search and exit 2 the failure; an empty result is
  data, not a crash. A script parses `rg --json`; an agent reading directly
  costs less with plain `rg -n`. Bound the scan with a path or `--glob`, and
  do not scan generated output or dependency trees unless the task asks.
- git: what another command consumes uses the stable forms — `git status
  --porcelain=v1`, `git diff --numstat`, `git log --format=<fields>` — and
  captured output adds `--no-pager` and `--no-color`. A parseable status
  authorizes nothing: read-only inspection never licenses `add`, `commit`,
  `push` or history rewriting.
- `gh`: request only the fields consumed with `--json <fields>` and filter
  with `--jq`; run `gh auth status` before authenticated work; pass the
  repository and the branch explicitly, never an interactive picker.
- Analyzers: use the repository's configured analyzer; prefer its JSON, JSON
  Lines or SARIF mode when another tool reads the result, and keep its exit
  code and stderr — a failed analysis is not an empty findings list. No
  structured mode: keep the native text output and say its limits instead of
  parsing unstable prose.

## Preflight

An optional tool is proven before it runs, and the fallback is named in the
same block:

```bash
if command -v <tool> >/dev/null 2>&1 && <tool> --version >/dev/null 2>&1; then
  <tool> <machine-readable flags>
else
  <the portable fallback>
fi
```

That is the shape, not the command: each skill fills in the real tool, the
flags and the fallback it verified.

## Before recommending

- The command runs non-interactive in the environment that will run it.
- The structured mode and the exit codes come from the tool's documentation.
- An empty result stays distinguishable from a failure.
- A mutation has an explicit authorization boundary before it runs.
- An optional tool carries the preflight and a named fallback.
