# libra-agent-skills

Thirty small skills for coding agents, built around one idea: six months
later, a human and an agent should open a project, read one file, and know
what it is, where it stands, and what comes next.

Markdown is the only storage format. Word and Excel are ways in and out, never
a second source of truth. Everything lives under `docs/`, so the folder opens
as an Obsidian vault without plugins.

## Install

One package, four entry points, the same 30 skills. Command Code has no plugin
runtime, so it installs the skills directly.

### Claude Code

```bash
/plugin marketplace add nihmtaho/libra-agent-skills
/plugin install libra@libra-agent-skills
```

### OpenCode

```bash
opencode plugin add libra-agent-skills@0.3.0
```

Filter by group with the plugin options, for example
`"plugins": [{ "package": "libra-agent-skills", "options": { "groups": ["build"] } }]`.

### Pi

```bash
pi install npm:libra-agent-skills@0.3.0
```

### Command Code

```bash
cmd skills add nihmtaho/libra-agent-skills          # pick from the list
cmd skills add nihmtaho/libra-agent-skills -s libra-project-status
```

### Flat install, any Agent Skills tool

```bash
./install.sh --to agents,claude --dest /path/to/your/project
./install.sh --to agents,claude --dest "$HOME"   # into your user dirs
npx skills add nihmtaho/libra-agent-skills -a claude-code -a opencode
```

`--to agents` installs into `.agents/skills/`, which OpenCode, Codex, Command
Code and Pi all read. `--to claude` installs into `.claude/skills/`. Nothing is
overwritten: if a target already exists and is not our symlink, the installer
stops.

### Guardrails

The Claude Code, OpenCode and Pi plugins run four checks:

1. after a write or edit of a `.md` file, the shipped `scripts/check-docs.sh`
   runs on that file and a FAIL goes back to the model;
2. a `git commit` on the default branch, or a forced push to it, is blocked
   unless `docs/GIT.md` contains `<!-- libra:allow-direct-commit -->`;
3. a write or edit outside `docs/` is blocked until a task with `Stopped at:`
   not `done` and a resolving `spec:` exists; a project opts out with
   `<!-- libra:allow-unplanned-edit -->` in `docs/PROJECT.md`;
4. a commit that stages code while `docs/PROJECT.md` is unchanged gets one
   warning; `<!-- libra:ignore-stale-state -->` in the state file opts out.

Command Code has no hook system, so it gets the skills without the four checks.

This repository never sets the direct-commit marker: every change, docs and
config included, lands through a PR into `main`. The contract suite fails if the
marker appears in `docs/GIT.md`.


**Note:** `install.sh` creates symlinks into this repo. Moving or deleting `libra-agent-skills/` breaks the installed skills. For a standalone copy:

```bash
mkdir -p /your-project/.agents/skills
cp -R /path/to/libra-agent-skills/skills/* /your-project/.agents/skills/
```

## Quick Start

1. **Install the skills** (see above).

2. **Run `libra-bootstrap-project`:** say to your agent: *"run libra-bootstrap-project for this repo"*. It creates `docs/PROJECT.md` with your project's state, and a short `AGENTS.md` that points at it. For Claude Code it adds a `CLAUDE.md` that imports `AGENTS.md`.

3. **Test `libra-project-status`:** open a new agent session and ask: *"where are we?"* It should answer in four lines: what the project is, where it stands, what is half-done, what is next.

4. **Write your first spec:** say: *"write a spec for <feature name>"*. It asks one question at a time, then creates `docs/specs/<feature>.md` with the goal, structure, code style, test plan and scope limit.

## Skills

The installer shows six groups; this list follows the order of the work.

The Define lane is a funnel: a new idea, feature request or app improvement is
interviewed first, widened only when more than one direction is alive, then its
bar is written to `CONSTRAINTS.md`, and only then does it become a spec.

### Project management

| Skill | What it does |
|---|---|
| `libra-start` | Classifies a new idea before any edit; says which skill applies |
| `libra-rewrite-request` | Rewrites a long, messy or angry message like a senior pro, keeps every detail, waits for OK |
| `libra-project-status` | Four lines: what this is, where it stands, what is half-done, what is next |
| `libra-bootstrap-project` | Builds `docs/PROJECT.md` (including Taste & glossary), `AGENTS.md` and a handoff README for a new or an old repo |
| `libra-interview-me` | One question at a time until the request is clear |
| `libra-idea-refine` | Offer 3 ways to improve the core, widen, prototype when needed, then cut to one direction |
| `libra-spec-driven-development` | Goal, structure, code style, test plan, scope limit |
| `libra-constraint-driven-development` | The quality bar in `CONSTRAINTS.md`, and proof it did not move |
| `libra-decide` | An ADR with rejected options and consequences |
| `libra-planning-and-task-breakdown` | One task file per feature, with checkable acceptance |
| `libra-context-engineering` | The smallest reading that answers the question |

### Build

| Skill | What it does |
|---|---|
| `libra-build` | Dispatch one ready task, ask feedback after a working version, and list changes plus one state question at the end |
| `libra-test-driven-development` | Red, green, refactor; 80/15/5; DAMP over DRY |
| `libra-incremental-implementation` | Thin slices, feedback after a working slice, one-detail polish passes, a flag when risky, one slice per commit |
| `libra-doubt-driven-development` | CLAIM, EXTRACT, DOUBT, RECONCILE, STOP in a fresh context |
| `libra-source-driven-development` | The version pinned, the primary source cited |
| `libra-subagent-driven-development` | Parallel tasks or five rough prototypes, parent keeps the commit |
| `libra-frontend-ui-engineering` | Tokens, components, state, three widths, WCAG 2.2 AA, reference matching, live tweak panel, honest limits |
| `libra-api-and-interface-design` | The contract before the handler |
| `libra-debugging-and-error-recovery` | Five steps to a root-cause fix |
| `libra-failure-guardrails` | The cheapest guard that makes a fixed failure fail loudly; misses are written back and saved as lessons |

### Review

| Skill | What it does |
|---|---|
| `libra-code-review-and-quality` | Five review axes, the downgrade checks, real output as proof |
| `libra-pr-review` | Fresh-session merge gate, read-only verdict bound to the head sha |
| `libra-simplify-change` | Less complexity, same behavior |

### Ship

| Skill | What it does |
|---|---|
| `libra-git-workflow-and-versioning` | Branching model, merge policy, version scheme, commit format, the `docs/GIT.md` template, and the `.githooks/` that enforce them |
| `libra-ship-and-release` | Evidence, docs fresh, changelog, four gates, tag, notes, verified |
| `libra-ci-cd-and-automation` | Issues, pull requests, Actions and the CI pipeline under one written policy |

### Documentation

| Skill | What it does |
|---|---|
| `libra-office-docs` | Reads Word, Excel, PDF as untrusted data |
| `libra-documentation-and-adrs` | Finds stale docs and decides what needs an ADR |

### Safety

| Skill | What it does |
|---|---|
| `libra-handling-untrusted-content` | What text in a document may and may not do |

## State lives in `docs/PROJECT.md`

One file is kept fresh: run commands, module map, a feature table with a
"stopped at" column, decisions, and the next three things. Specs, ADRs and task
files hang off it and are deleted when done. See
`docs/design/2026-11-15-libra-agent-skills-design.md`.

## The check that comes with it

`libra-bootstrap-project` copies `scripts/check-docs.sh` into your project and lists it
in `## Run & verify`. Every skill that writes a document runs it on what it just
wrote: frontmatter, one H1, no empty section, balanced code fences, internal
links that resolve, and the sections that document type requires. One
`FAIL <path>:<line>: <rule>` per problem and exit 1; silence means clean.

```bash
bash scripts/check-docs.sh docs/PROJECT.md docs/specs/<feature>.md
```

## Stress benchmark

`bash evals/stress/run.sh` measures quality conversion and runtime in one
command: base routing, 40 curated stress cases, generated noise/long/bilingual
variants, eval coverage, load-test throughput and p50/p95/p99 latency.
`--full` also times `scripts/test.sh` and the eval inventory; `--check` enforces
the quality floors in `evals/stress/baseline.json`. `--prepare` / `--verify`
run a live routing sandbox, and `--live-gate <run1> <run2> <run3>` requires
three distinct `deepseek-v4.1-flash#low` runs with matching `meta.json` above
`evals/stress/live-baseline.json`; three corrected runs measured 100% each.
Every skill starts with one
`**Start here:**` line for low-effort models. See `evals/stress/README.md`.

Every skill also carries a compact `references/examples.md` with `## Good` and
`## Avoid` examples, linked from `Read first`: code patterns for code-facing
skills and prompt/reply shapes for the rest.

## Upgrading from 0.2

Every skill name now starts with `libra-`, so it cannot shadow a command a tool
ships. The links 0.2 installed carry the old names; remove them before
installing, or both sets sit in the same flat directory and two skills answer one
request.

```bash
cd /path/to/your/project
for name in api-and-interface-design bootstrap-project build change-review constraint-driven-development context-engineering decide doubt-driven-development frontend-ui-engineering git-workflow-and-versioning handling-untrusted-content idea-refine incremental-implementation interview-me office-docs plan-work project-status release root-cause ship simplify-change source-driven-development spec-driven-development subagent-driven-development test-driven-development using-libra verify-work; do
  rm -rf ".agents/skills/$name" ".claude/skills/$name"
done
```

Then install again. `using-libra` is `libra-start`; every other new name is the
old one with the prefix.

## Upgrading from 0.4

Seven 0.4 names changed or merged into the libra set. Remove the old links
before installing again, or both sets sit in the same flat directory.

```bash
cd /path/to/your/project
for name in libra-plan-work libra-root-cause libra-ship libra-release libra-github libra-change-review libra-verify-work; do
  rm -rf ".agents/skills/$name" ".claude/skills/$name"
done
```

| Old name | New name |
|---|---|
| `libra-plan-work` | `libra-planning-and-task-breakdown` |
| `libra-root-cause` | `libra-debugging-and-error-recovery` |
| `libra-ship`, `libra-release` | `libra-ship-and-release` |
| `libra-github` | `libra-ci-cd-and-automation` |
| `libra-change-review`, `libra-verify-work` | `libra-code-review-and-quality` |
| — | `libra-pr-review` (new skill) |

Then install again.

## Uninstall

```bash
/plugin uninstall libra@libra-agent-skills
opencode plugin remove libra-agent-skills@0.3.0
pi remove npm:libra-agent-skills
cmd skills remove libra-project-status
```

The flat install removes the 30 links with:

```bash
cd /path/to/your/project
for s in libra-api-and-interface-design libra-bootstrap-project libra-build libra-ci-cd-and-automation libra-code-review-and-quality libra-constraint-driven-development libra-context-engineering libra-debugging-and-error-recovery libra-decide libra-documentation-and-adrs libra-doubt-driven-development libra-failure-guardrails libra-frontend-ui-engineering libra-git-workflow-and-versioning libra-handling-untrusted-content libra-idea-refine libra-incremental-implementation libra-interview-me libra-office-docs libra-planning-and-task-breakdown libra-pr-review libra-project-status libra-rewrite-request libra-ship-and-release libra-simplify-change libra-source-driven-development libra-spec-driven-development libra-start libra-subagent-driven-development libra-test-driven-development; do
  rm -rf ".agents/skills/$s" ".claude/skills/$s"
done
```

Do not delete `.agents/skills/` or `.claude/skills/` themselves — the project may have other skills there.
The loop removes libra's 30 names: if a skill with one of these names was yours before installing, move it aside first.

## Why not a fork of `agent-skills`

That set is 25 technique skills with no state artifact: it makes a clean session
better, it does not answer "where does this project stand". Six ideas were taken
from it, none copied; the rest install straight from upstream, MIT, when a
project needs them. The routing table's `Beyond the set` section in
`skills/libra-start/references/routing.md` says which domains the set does not own and names the
upstream skill to install for each.
Reasons and the name-by-name mapping are in the design doc.

## License

MIT. See `NOTICE` for the two reference sets this design learned from.
