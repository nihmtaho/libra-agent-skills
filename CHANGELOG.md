# Changelog

All notable changes to this skill set. Earlier releases are in the git tags.

## [Unreleased]

The Build pass closes through an independent review, closed features delete
their task file, and the menu resolves every skill.

### Added
- Every one of the 30 skills now links `references/examples.md` from
  `Read first`: one compact `## Good` pattern and one `## Avoid`
  counterexample, using code snippets for code-facing skills and prompt/reply
  shapes for non-code skills; `evals/run.sh` requires every examples file and
  both sections.
- Lightweight-model tuning: trigger-first routing descriptions for the 30
  skills, one `**Start here:**` imperative line under every skill H1, a
  `--live-gate <run1> <run2> <run3>` option enforcing three consecutive live
  distinct runs with matching `meta.json` above
  `evals/stress/live-baseline.json`, and refreshed deterministic stress floors
  (base 89.74%, stress 84.85%, variants 84.03%, top-3 94.87%/87.88%/92.36%).
  Three consecutive corrected `deepseek-v4.1-flash#low` runs scored 100% each
  and passed the gate; `requests.tsv` never exposes expected categories.
- `evals/stress/` full stress benchmark: shared TF-IDF router in
  `lib/routing.mjs`, 40 curated stress cases across long, noisy, multi,
  ambiguous, injection, rewrite and out-of-set, conversion/top-3/eval-coverage
  quality metrics, load-test throughput and p50/p95/p99 runtime, a recorded
  quality baseline with `--check`, `--full` suite and inventory timings, and a
  live `--prepare` / `--verify` stress routing sandbox.
- `libra-rewrite-request` is the 30th skill: a long, messy or angry message is
  kept detail for detail, rewritten as a senior pro would write it, shown with
  a kept list, and held until an explicit OK before `libra-start` routes it.
- `libra-idea-refine` asks for 3 concrete ways to make the core better and lets
  the human pick before widening; `references/honest-limits.md` and
  `references/own-tools.md` are shared root references copied into their
  owners; `libra-incremental-implementation` polishes one detail per pass and
  per commit via `references/polish.md`.
- `libra-bootstrap-project` writes or improves a README and points at good-first
  tasks via `references/handoff.md`; `libra-build` proposes a small visual
  picker when a choice repeats and, before Pass, lists every file and skill
  created or changed and asks what single thing would improve
  `docs/PROJECT.md` most.
- `libra-frontend-ui-engineering` gains `references/match-reference.md` (the
  reference is the target; capture, compare side by side, list every
  difference, fix and repeat) and `references/tweak-panel.md` (live numbers in
  a hidden F5 panel, Save writes the chosen values back into one module).
- `docs/PROJECT.md` gains a `## Taste & glossary` section in the bootstrap
  template and the old-repo rebuild, filled only from what the human said; the
  `AGENTS.md` template gains the miss write-back and lesson rules.
- `libra-failure-guardrails` writes back wanted versus built before fixing a
  miss and saves the correction as one checkable line in `AGENTS.md` or a taste
  line in `docs/PROJECT.md`; `libra-build` and
  `libra-incremental-implementation` ask one feedback question after a working
  version or slice.
- `references/prototypes.md` ships the five-rough-prototypes pass and is copied
  byte-identically into `libra-idea-refine` and
  `libra-subagent-driven-development`; prototypes are isolated, parallel only
  when their paths are disjoint, and the human picks one.
- CI gains two jobs from upstream's workflow: the plugin suite also runs on
  macOS, and a smoke job installs the real plugin through `claude plugin
  marketplace add ./` before the install path can rot.
- `scripts/check-routing-rank.mjs` scores every routing case against every
  skill description with TF-IDF and fails the suite when the rank-1 rate
  drops below the checked-in floor of 89%; a flipped case proves the scorer
  can go red on every run.
- the 80-line skill cap is replaced by a 20-line inline table bound: longer
  tables and fences move to `references/`, and shared checklists in the root
  `references/` are copied byte-identically into every skill that reads them.
- `evals/impact/run.sh` prints a with-skill versus without-skill delta, and
  `evals/skills/run.sh` records a graded sandbox once with `--record` and
  regrades it against a new rubric with `--regrade` without a second run.
- the upstream laws one to three lines each in the skills that own them, plus
  per-skill references and templates; `libra-idea-refine/templates/idea.md`
  gains a required `## Not doing` section.
- `libra-build` closes a task through `libra-code-review-and-quality`, an independent
  `libra-pr-review` bound to the head sha, and `libra-ship-and-release` on that sha; a
  stale `PASS` does not ship.
- the routing table lists every skill once with how each is entered; routing
  cases, a coverage guard and a mutation keep a typo or an orphan from
  surviving a green suite.
- four Build disciplines leave evidence: the first red line in the commit body,
  the slice commit and ticked box, the quoted `Touches:` in a subagent dispatch,
  and the guard red on the parent commit.
- `libra-code-review-and-quality` checks authorization, secrets and untrusted input;
  `libra-incremental-implementation` names expand, backfill, contract and
  rollback for a schema or data migration.
- closed features delete their task file; `libra-ship-and-release` leaves the note
  `task <slug> — done, file removed` at every removed task link,
  `check-docs.sh` fails on a closed feature that still has or links a task file
  and on any docs link to a missing task, and `libra-ship-and-release` and
  `libra-project-status` report that check without fixing it.
- a merge through `libra-ship-and-release` appends one line to the target project's
  `CHANGELOG.md` under `## [Unreleased]` — `Added` for `feat:`, `Fixed` for
  `fix:`, else `Changed` — creating the file when missing, written before the
  merge so it lands with it.
- `references/agent-first.md` — the six gates a recommended command must pass
  (non-interactive, parseable, explicit exits, deterministic, safe to probe,
  maintained), the `rg`, git, `gh` and analyzer patterns and the preflight,
  shared byte-identically by the four skills that recommend or read commands;
  and the orchestration patterns behind `libra-subagent-driven-development`:
  five patterns, four anti-patterns and one decision flow, with no
  host-only mechanics.
- the done checklist becomes a gate: checkbox items walked at every task
  close, a red-flags section quoting the rationalizations that end runs
  early, and the acceptance-criteria distinction in its opening; the
  security checklist gains upload laws (allowlist extension and content type,
  size limit before store, random name outside the web root, serve by id)
  and checkbox items of its own.
- every shared reference ends its opening with one line naming the skills that
  read it, the done checklist names its owning skill, and the two threshold
  bearers (performance, accessibility) carry
  a `Last reviewed:` date recording when a human last verified their numbers
  — provenance, not a dated claim, decided in
  [ADR-0015](docs/adr/0015-reference-presentation-conventions.md).

### Changed
- the set is 29 skills: `libra-plan-work` becomes
  `libra-planning-and-task-breakdown`, `libra-root-cause` becomes
  `libra-debugging-and-error-recovery`, `libra-ship` and `libra-release` merge
  into `libra-ship-and-release`, `libra-github` becomes
  `libra-ci-cd-and-automation`, and `libra-change-review` and
  `libra-verify-work` merge into `libra-code-review-and-quality`, with
  `libra-pr-review` added as the fresh-session merge gate (ADR-0014).
- the routing table's `Beyond the set` section names the seven out-of-set
  domains, and routing cases now include negative requests no description may
  swallow.
- `.commandcode/` and `.serena/` are ignored in `.gitignore` so personal tool
  directories do not show up as untracked noise.
- the `check` workflow runs `bash scripts/test.sh` in CI unless only the docs
  changed; three rulesets protect the default branch, `release/**` branches and
  `v*` tags from deletion and force pushes, and every merge into `main` is a
  merge commit titled `Merge #N: <short description>`.
- `libra-build` is three stages: enter, cook, pass; the duplicate question was
  removed and spike mode stays.
- `libra-documentation-and-adrs` is named before the review when a change makes a
  document false; `libra-failure-guardrails` follows a class that returned twice.

### Fixed
- follow-up review fixes: eval fixtures match their prompts, release fixtures
  pass `check-docs`, the pre-commit hook catches quoted JSON keys, Start-here
  lines match their templates and scope, the live gate rejects malformed
  metadata and invalid baseline floors, and active counts, dates and links are
  current.
- `evals/routing/prompt.md` never told the model to answer `none` for the
  out-of-set cases, so the seven negative rows could not be graded in a live
  routing run; the prompt now names `none`, `evals/README.md` states the real
  45-case split (38 mapped, 7 none), and `scripts/test-routing.sh` fails when
  the counts drift.
- contract evals matched any substring, so appending a qualifier after a pinned
  rule stayed green (`Keep the pyramid 80/15/5 in spirit`); `has` and
  `has_unconditional` now require a punctuation or closing boundary, with
  mutations in `evals/self-test.sh` (ADR-0016).
- the upstream adoption spec still named observability among the adopted
  shared checklists; the file was never shipped, the routing table already
  sends that domain to the upstream skill, and the spec now lists exactly the
  five files in `references/`.
- `libra-git-workflow-and-versioning` shipped a `commit-msg` that never looked at
  the trailer, so `Co-Authored-By:` landed in two projects. It now refuses every
  co-author or AI trailer, whatever the vendor and even inside a merge, refuses a
  body and a subject over 72 characters, and `pre-commit` refuses `main` once the
  branch has a commit. The skill also ships `templates/git.md`, the shape of
  `docs/GIT.md`, and this repository runs those hooks itself.

## [0.4.0] - 2026-12-13

Thirty skills, a git policy that runs as `.githooks/`, and two judgement checks
around the plan and the state file.

### Added
- `libra-git-workflow-and-versioning` ships `templates/githooks/` and copies it
  into a git project as `.githooks/`: `commit-msg` enforces the Conventional
  Commits subject, `pre-commit` runs the project's own test or check command, and
  `core.hooksPath` points at the folder.
- two judgement guardrails: a write or edit outside `docs/` waits for an open
  task whose spec resolves, and a commit that stages code without
  `docs/PROJECT.md` gets one warning. Each has an explicit opt-out marker.
- `libra-failure-guardrails`, `libra-documentation-and-adrs` and `libra-github`:
  the regression guard, the documentation-and-ADR drift pass, and the GitHub
  issues, pull requests and Actions suite. The set is 30 skills.

### Changed
- `libra-git-workflow-and-versioning` points `docs/GIT.md` at `docs/RELEASE.md`
  when the project has that file.
- every change now lands through a short branch and a PR into `main`, including
  docs and config; the direct-commit exception is removed.
- the contract suite fails if `docs/GIT.md` gains the direct-commit marker.

## [0.3.5] - 2026-12-12

Four stress prompts now route to the skill that owns the work, and each asks
before it edits.

### Added
- `libra-root-cause` handles a performance target such as "Make this 100x
  faster": baseline, profile, hot path and a benchmark that proves the number.
- `libra-simplify-change` handles "Delete half the codebase without breaking
  anything": it interviews first, then deletes one evidence-backed slice at a
  time with the full suite green.
- `libra-test-driven-development` handles "Turn every bug we've ever fixed into a
  property test": scope, invariant, generator and oracle first; an example test
  when the bug is one branch.
- `libra-doubt-driven-development` handles "Find all implicit invariants,
  formally prove them or find counterexamples": falsify first, then prove in a
  stated domain and proof system.
- routing cases `r22`-`r25` and one eval case per skill for the four prompts.

### Changed
- `libra-start` claims a new idea or behavior change only when it has a concrete
  target; a request that names a problem but not the change goes to
  `libra-interview-me`.
- `libra-simplify-change` always runs `libra-interview-me` before a bulk
  deletion; the contract eval rejects a conditional gate.
- the live routing eval passed 25 of 25 three times; each stress case passed
  three times.

## [0.3.4] - 2026-12-09

A feature plan is reached through its task file, never by scanning `docs/plans/`,
and one format carries the design while the task keeps the order.

### Added
- `docs/plans/YYYY-MM-DD_short-description.md`: one plan per feature, reached
  through the task file's `plan:` frontmatter and a per-task
  `Detail: [T<n>](../plans/<file>.md#task-<n>)` link that lands on an explicit
  `<a id="task-n"></a>` anchor.
- `libra-plan-work` writes the plan and the task together; its task template
  carries `plan:` and `Detail:`.
- checker rules for the plan file, its task link, the anchor and the fields a
  plan must not duplicate, one FAIL per problem, with a broken fixture per rule.
- ADR-0007 and a behavior case: when a foreign plan sorts first, only the plan
  linked from the task is read.

### Changed
- `libra-build`, `libra-context-engineering`, `libra-ship` and `libra-start`
  follow the task file's link; none lists `docs/plans/`, and `scripts/check.sh`
  refuses a skill that does.
- the four existing plans are renamed from `YYYY-MM-DD-desc.md` to
  `YYYY-MM-DD_desc.md`; links are updated and their content is unchanged.
- `docs/specs/markdown-check.md` records the plan and task rules.

## [0.3.3] - 2026-12-07

The release skill becomes a shared one: it reads each project's release rules
instead of assuming this repository's.

### Changed
- `libra-release` reads the version scheme and the published places from the
  project's `docs/RELEASE.md`, asks and suggests a draft when the file is
  missing, and records a refusal as one line.
- this repo's release rules moved from `docs/GIT.md` to `docs/RELEASE.md`.

## [0.3.2] - 2026-12-07

A release is one version in every published place; a tag, a plugin manifest or a
GitHub release that lags is a half-release.

### Fixed
- `libra-release` runs a gate over `package.json`, the Claude plugin manifest,
  npm, the git tag and the GitHub release, and refuses to record a version as
  done while one is behind.
- `docs/GIT.md` records the same gate for this repository.
- `.claude-plugin/plugin.json` and the marketplace metadata now carry the release
  version, so Claude Code sees the new plugin.
- `libra-release` eval cases 4 and 5 prove a release is refused while npm or the
  plugin manifest still serves the old version.

## [0.3.1] - 2026-12-05

Every new idea, feature request or app improvement is interviewed before it is
shaped, and the quality bar is written before the spec.

### Fixed
- `libra-start` sends every feature, behavior change and app improvement to
  `libra-interview-me` first, then to `libra-idea-refine` only when more than one
  direction is alive, then to `libra-constraint-driven-development` before the
  spec.
- `libra-interview-me` accepts a clear request or a raw hunch and hands its
  four-line summary to the next skill without writing.
- `libra-idea-refine` requires the interview summary and claims only the
  post-interview widen; `libra-spec-driven-development` stops when
  `CONSTRAINTS.md` is missing.
- the routing fixtures and per-skill evals test the new order.

## [0.3.0] - 2026-11-27

One npm package installs as a plugin on Claude Code, OpenCode and Pi, and as the
same skills on Command Code. Two rules run without a human remembering them.

### Added
- `libra-agent-skills` on npm: one package, 27 skills, Claude Code plugin
  manifest and marketplace, OpenCode plugin, Pi package, and a Command Code
  install through `cmd skills add`.
- a markdown guard: after a write or edit of a `.md` file, the shipped
  `scripts/check-docs.sh` runs and its FAIL goes back to the model on Claude
  Code, OpenCode and Pi.
- a commit guard: a `git commit` on the default branch, or a forced push to it,
  is blocked unless `docs/GIT.md` carries `<!-- libra:allow-direct-commit -->`.
- per-skill evals: 63 cases across the 27 skills, a sandbox runner and fixtures,
  and a verifier. The full run scored 44/63 with-skill against 6/63 baseline.
- an intake gate and a question guard: a hunch goes through `libra-idea-refine`,
  two readings through `libra-interview-me`, and a question is answered, not
  implemented.

### Changed
- **Breaking:** the Claude Code marketplace has one `libra` entry instead of six
  groups. A plugin manifest with hooks and a group entry that declares skills
  conflict, so `/plugin install libra@libra-agent-skills` replaces the six.
  `npx skills add` shows one group.
- **Breaking:** every skill name starts with `libra-`, and `using-libra` is now
  `libra-start`. A tool's own `/ship` or `/release` no longer collides with the
  set. Remove the 27 unprefixed links before reinstalling; the README carries the
  loop. `scripts/check.sh` refuses a name without the prefix.
- "never a co-author line or an AI signature" now says what it is: a format
  convention, with a way out when the project or the platform requires a
  disclosure trailer. This is what Snyk's `build` E004 called hidden authorship.

### Fixed
- the `## Features` table in `docs/PROJECT.md` renders as a table again: the
  separator row was missing, and `check-docs.sh` now fails a table whose separator
  row is missing or invalid.

## [0.2.0] - 2026-11-18

The Build phase splits into eight skills behind one dispatcher, git decisions get
an owner, and a release note gets a template that checks itself.

### Added
- `release`: four gates before a tag, the changelog before the tag, an annotated
  tag on the default branch, and notes verified by command.
- `test-driven-development`: red, green, refactor, with the 80/15/5 pyramid and
  DAMP over DRY in tests.
- `incremental-implementation`: thin slices, a flag for a risky one, one slice per
  commit, and the branch check the commit needs.
- `doubt-driven-development`: an important claim re-derived in a fresh context
  through CLAIM, EXTRACT, DOUBT, RECONCILE and STOP.
- `context-engineering`: the smallest set of reading that answers the question,
  rules that survive a session in `AGENTS.md`, and a refreshed module map.
- `source-driven-development`: the installed version pinned, the primary source
  quoted, the citation in the ADR.
- `subagent-driven-development`: an overlap table by path, the parent keeps the
  commit, and a subagent's green is not the project's green.
- `frontend-ui-engineering`: tokens over literals, one responsibility per
  component, an explicit state model, three widths, and WCAG 2.1 AA.
- `api-and-interface-design`: the contract in `docs/api/` before the handler, one
  error format, validation at the boundary, and Hyrum's Law.
- `git-workflow-and-versioning`: the branching model, the merge policy, the version
  scheme and the commit format, in `docs/GIT.md`.

### Changed
- `ship` names `release` instead of deferring to "a separate decision", and says
  that nothing to merge is normal, not permission to tag.
- `release`: the note is filled from a shipped template — its frontmatter and
  comment dropped, a summary, every changelog entry, an upgrade line only when an install
  breaks, and a verify step that refuses a note still carrying a placeholder.
- `build` becomes the Build dispatcher: it names which skill runs, in what order,
  and `test-driven-development` plus `incremental-implementation` are never
  skipped. Spike mode stays, as the one exception.

## [0.1.2] - 2026-11-17

The Define phase lands: four skills, their documents, and the evals that test
them.

### Added
- `interview-me`, `idea-refine`, `spec-driven-development` and
  `constraint-driven-development`: the Define phase, from a vague request to a
  spec and a written quality bar.
- `docs/ideas/` and `docs/CONSTRAINTS.md` as document types the checker enforces.
- `evals/`: contract, behavior and routing evals, each with a self-test proving
  the grader can fail.
- `scripts/test-routing.sh`: two skill descriptions that answer the same words
  now fail the suite.
- `scripts/check.sh` fails when the README uninstall loop misses a skill.

### Changed
- `verify` and `review` read `docs/CONSTRAINTS.md`, so the project's own bar is
  checked where it is enforced.
- `bootstrap-project` hands off to `constraint-driven-development` instead of
  seeding a placeholder bar.

### Removed
- `write-spec`, replaced by `spec-driven-development`. A v0.1.1 install keeps a
  dangling `write-spec` symlink: run the README uninstall loop before
  reinstalling.
- `skills-lock.json`: it recorded this repo's own v0.1.1 install, and its hashes
  come from the skills CLI, so a project gets its own lock when it installs.
