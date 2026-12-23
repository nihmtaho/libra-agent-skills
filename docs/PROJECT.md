---
title: libra-agent-skills
updated: 2026-12-23
---
# 30 skills for coding agents, built around one state file so a project can be reopened six months later

## Run & verify
- `bash scripts/test.sh` — the skill contract, the markdown fixtures, the routing fixtures, the rank-1 ratchet, the skill evals, the plugin package tests, then the install tests.
- `bash scripts/check.sh` — the skill contract: frontmatter, inline tables, shared copies, headings, forbidden tokens, the `check-docs.sh` line in every `## Write`, byte-identical checker copies, the README uninstall loop, and the empty sections of `PROJECT.md`.
- `bash scripts/check-docs.sh <file>` — one document against the rules in `docs/specs/markdown-check.md`.
- `bash scripts/test-routing.sh` — a request a human would type must match exactly one skill description; two skills answering the same words fail.
- `bash scripts/check-routing-rank.mjs` — the rank-1 ratchet: TF-IDF scores every routing case against all 30 descriptions, and the suite fails below the checked-in floor.
- `bash evals/run.sh` — contract evals for the Define and Build skills, one owner per artifact, and a mutation self-test that proves the suite can go red.
- `bash evals/skills/run.sh --inventory` — build every per-skill eval sandbox; `run.sh <skill> <id> with|without` prepares one; `--record <sandbox>` stores a graded trace under `evals/results/` and `--regrade <record>` re-grades it against the current rubric without another run.
- `bash evals/impact/run.sh` — list the delta cases with `--inventory`; `run.sh <case> prepare` builds one `with` and one `without` sandbox, and `--verify <dir>` grades both and prints the delta.
- `bash evals/stress/run.sh` — full stress benchmark: conversion rates for base routing, 40 stress cases and generated variants, eval coverage, router and load-test timings; `--full` adds `scripts/test.sh` and eval inventory times; `--check` enforces quality floors in `evals/stress/baseline.json`; `--prepare` / `--verify` run a live routing stress sandbox; `--live-gate <run1> <run2> <run3>` requires three distinct runs with matching `meta.json` above `evals/stress/live-baseline.json`.
- `bash evals/behavior/run.sh <case>` — prepares a sandbox and prints the prompt; `--verify <dir>` grades it, `--self-test` proves the grader can fail.
- `bash evals/routing/run.sh` — the requests a model must route to the right skill; `--verify <dir>` grades the answers, `--self-test` proves the grader can fail.
- `bash scripts/test-plugins.sh` — the plugin package: 30 skills parsed, the commit, edit and state matrices, and the `npm pack` contents.
- Sign of success: exit 0, and seven lines `all checks passed`, `fixtures passed`, `routing passed`, `routing rank passed`, `evals passed`, `plugin tests passed`, `install tests passed`.

## Module map
- `skills/<name>/SKILL.md` — the single source of the skill set; prose is free, tables or fenced blocks over 20 lines move to `references/`, shared copies are byte-identical, five fixed sections; renaming the file means renaming `name`.
- `package.json` — the package manifest: `exports` for OpenCode, `pi.skills` and `pi.extensions` for Pi, `files` for the tarball; changing it changes every install path.
- `adapters/opencode/index.ts` — registers the 30 skills, the `groups` filter and the four guards.
- `adapters/pi/index.ts` — the Pi extension: the commit block, the edit block, the state warning and the markdown feedback; skills come from `pi.skills`.
- `hooks/hooks.json` — the Claude Code hook wiring; `hooks/guardrails/` holds the guard scripts. `edit-guard.mjs` blocks an unplanned edit; `git-guard.mjs` blocks a direct commit and warns on a stale state file.
- `lib/` — `skills.mjs`, `guardrails.mjs`, `groups.mjs` and `routing.mjs`, the one definition the adapters, hooks, rank ratchet and stress benchmark share.
- `scripts/test-plugins.sh` — parses 30 skills, table-tests the commit, edit and state rules, and checks `npm pack`; wired into `test.sh`.
- `.claude-plugin/marketplace.json` — ships the one plugin entry; skills are discovered from `skills/`, so a rename needs no edit here.
- `.github/workflows/check.yml` — the one CI workflow, the required check `test`; it runs `bash scripts/test.sh` unless the change touched only `docs/`, `README.md` or `CHANGELOG.md`; `plugin-macos` runs the plugin suite on macOS and `smoke` installs the real plugin through the Claude marketplace, both non-required.
- `scripts/check-routing-rank.mjs` — the rank-1 ratchet over the routing cases: the floor is the measured baseline and lives in the file; changing it changes the CI bar.
- `.github/rulesets/` — the three protection files: the default branch (PR and check required, no deletion), `release/**` and `v*` (no deletion, no force push); applied with `gh api` after approval.
- `skills/libra-bootstrap-project/references/` — the `AGENTS.md` template, the old-repo rebuild steps and the README/handoff guide.
- `skills/libra-start/references/routing.md` — the full routing table behind the classifier.
- `skills/libra-git-workflow-and-versioning/references/branch-protection.md` — checks, reviews, rulesets and auto-merge.
- `skills/libra-git-workflow-and-versioning/templates/githooks/` — the two hooks copied into `.githooks/`; `commit-msg` blocks an AI trailer and enforces the format, `pre-commit` refuses `main` and staged value-shaped secrets, warns on secret words, then runs the project's check.
- `skills/libra-git-workflow-and-versioning/templates/git.md` — the shape of `docs/GIT.md`: the four decisions, the commit format, the hooks and the check.
- `skills/libra-ci-cd-and-automation/templates/workflow.yml` — the Actions workflow the GitHub suite copies; the check command is the project's own.
- `install.sh` — symlinks into the destination; the fragile parts are overwriting and paths with spaces.
- `scripts/check.sh` — the skill contract (frontmatter, inline tables, shared copies, headings, forbidden tokens, empty sections); changing a rule here changes it for all 30 skills.
- `scripts/sync-shared-references.sh` — regenerates each skill's `references/shared/` copy from the root `references/`; `--check` fails on drift.
- `references/` — the shared checklists (code review, testing, security,
  performance, accessibility, command use, prototypes, honest limits, own tools); copied byte-identically into each owning skill's
  `references/shared/` and checked by `sync-shared-references.sh --check`.
- `skills/*/references/` and `skills/*/templates/` — each skill's own
  decision tables, checklists and document templates.
- `skills/*/references/examples.md` — one Good/Avoid example per skill, linked
  from `Read first`; code snippets for code skills, prompt/reply shapes for the
  rest.
- `scripts/check-docs.sh` — the document rules; the copy in `scripts/` and the one shipped in `skills/libra-bootstrap-project/scripts/` must stay byte-identical.
- `scripts/test-check-docs.sh` — one broken fixture per rule, every shipped template and every document type the checker owns; pre-convention plans without `spec:` are grandfathered.
- `scripts/test-install.sh` — symlink, run twice, refuse to overwrite, the Office-reading script must run from the installed destination.
- `docs/` — the backbone of this repo itself; this repo is the first place it is dogfooded.
- `docs/CONSTRAINTS.md` — this repo's own quality bar; `libra-constraint-driven-development` is dogfooded here first.
- `docs/api/` — the document type this set writes into a project, one file per interface; owner `libra-api-and-interface-design`. Not used in this repo.
- `docs/design-system.md` — the document type for tokens, components and where state lives; owner `libra-frontend-ui-engineering`. Not used in this repo.
- `docs/GIT.md` — this repository's branching model, merge policy and commit format; owner `libra-git-workflow-and-versioning`. The version scheme lives in `RELEASE.md`.
- `docs/plans/` — one implementation plan per feature, reached through its task file's `plan:` link; owner `libra-planning-and-task-breakdown`.
- `docs/RELEASE.md` — this repository's release rules: the version scheme and every published place; owner `libra-ship-and-release`. Read by the release gate.
- `evals/` — contract evals for the Define and Build skills, plus the live rubric a human runs by hand.
- `evals/skills/<name>/evals.json` — Anthropic-style prompts and expectations, two or more per skill; `evals/run.sh` checks every skill has one.
- `evals/skills/fixtures.sh` — builds a runnable sandbox for each case.
- `evals/skills/run.sh` — prepares one case, `--inventory` builds one sandbox per case, `--record` saves a graded trace under `evals/results/`, and `--regrade` grades it against the current rubric.
- `evals/skills/verify.sh` — grades a run's `grading.json` against the case expectations.
- `evals/impact/` — the delta runner: `cases.json` names the Define and Build pairs, and `run.sh` prepares the `with` and `without` pair, grades both with `evals/skills/verify.sh`, and prints what the set added.
- `evals/stress/` — 40 curated stress cases, `run.mjs` and `run.sh` for quality conversion, runtime benchmarking and the three-run live gate, `baseline.json` deterministic floors, `live-baseline.json` lightweight model floors, the live `prompt.md`, and the usage/result docs.
- `evals/self-test.sh` — mutations on a copied repo (contract, routing and regrade guards) that must turn the suite red.
- `evals/routing/cases.tsv` — one row per request: its id, the request, and the one skill that answers it.

## Features
| Feature | Status | Stopped at | Docs |
|---|---|---|---|
| the 14-skill set | done | | [plan](plans/2026-11-15_libra-agent-skills-plan.md) |
| the Define pipeline (`libra-interview-me`, `libra-idea-refine`, `libra-spec-driven-development`, `libra-constraint-driven-development`) | done | | [readme](../README.md) |
| v0.1.2 release | done | | [changelog](../CHANGELOG.md) |
| v0.2.0 release | done | | [changelog](../CHANGELOG.md) |
| the release skill | done | | [spec](specs/release-skill.md) |
| the Build phase skills (nine behind one dispatcher) | done | | [spec](specs/build-phase-skills.md) · task build-phase-skills — done, file removed |
| the git workflow skill and the recorded exception | done | | [spec](specs/git-workflow-skill.md) · [adr](adr/0003-direct-commits-need-a-recorded-exception.md) |
| the `.githooks/` templates and the `docs/GIT.md` template that enforce the git policy | done | | [spec](specs/git-hooks.md) · task git-hooks — done, file removed |
| the evals stop passing on an inverted rule | done | | [evals](../evals/README.md) |
| reading Office documents | done | | [spec](specs/office-docs.md) |
| github distribution | done | | [readme](../README.md) |
| markdown check after every write | done | | [spec](specs/markdown-check.md) |
| Phase A: collision renames, installer groups, trust hierarchy, intake gate, `AGENTS.md` bootstrap, branch protection | done | | [spec](specs/phase-a-skill-hardening.md) |
| per-skill evals and a runnable sandbox per case | done | | [spec](specs/phase-a-skill-hardening.md) · [evals](../evals/skills/README.md) |
| the two-week field test on three projects | running | re-baselined 2026-12-17 on `washi-tasks` and `libra-kotoba`; day 1 pending | [plan](plans/2026-11-21_field-test.md) |
| `libra-` prefixed skill names | done | | [spec](specs/libra-prefixed-skill-names.md) · task libra-prefixed-skill-names — done, file removed · [adr](adr/0004-prefix-every-skill-name.md) |
| plugin distribution for Claude Code, OpenCode, CommandCode and Pi | done | | [spec](specs/plugin-distribution.md) · task plugin-distribution — done, file removed · [plan](plans/2026-11-25_plugin-distribution.md) · [adr](adr/0005-plugin-distribution-before-the-prune.md) |
| every change lands through a PR into `main` | done | | [git](GIT.md) · [adr](adr/0008-every-change-through-a-pr.md) |
| the Define funnel: interview -> widen -> bar -> spec | done | | [spec](specs/define-funnel.md) · task define-funnel — done, file removed · [changelog](../CHANGELOG.md) |
| release gate: npm, tag and GitHub release match | done | | [git](GIT.md) · [spec](specs/release-gate.md) · [skill](../skills/libra-ship-and-release/references/release-gate.md) |
| libra-release reads the target project's release rules | done | | [spec](specs/release-rules.md) · [adr](adr/0006-release-rules-doc.md) |
| feature plans linked from the task file | done | | [spec](specs/plan-documents.md) · [plan](plans/2026-12-08_plan-documents.md) · [adr](adr/0007-plan-discovery-through-the-task-file.md) |
| the four stress prompts and their interview gates | done | | [spec](specs/stress-prompts.md) · [plan](plans/2026-12-12_stress-prompts.md) · [evals](../evals/README.md) |
| guardrails and the GitHub suite for 0.4.0 | done | | [spec](specs/0.4.0-guardrails.md) · [pr](https://github.com/nihmtaho/libra-agent-skills/pull/2) |
| the Build pass closes and proves itself | done | | [spec](specs/build-pass.md) · [plan](plans/2026-12-13_build-pass.md) · [adr](adr/0009-build-pass-closes-with-evidence.md) |
| closed features delete their task file and keep links true | done | | [spec](specs/task-cleanup.md) · [plan](plans/2026-12-16_task-cleanup.md) · task task-cleanup — done, file removed · [adr](adr/0010-closed-feature-deletes-its-task-file.md) |
| libra-ship records every merge in the target project's changelog | done | | [spec](specs/ship-changelog.md) · [plan](plans/2026-12-16_ship-changelog.md) · [adr](adr/0011-ship-writes-the-changelog-line.md) · task ship-changelog — done, file removed |
| upstream ci adoption: rank-1 ratchet, macOS plugin job, install smoke, branch squash rule | in progress | | [spec](specs/upstream-ci-adoption.md) · [plan](plans/2026-12-16_upstream-ci-adoption.md) · task upstream-ci-adoption |
| upstream adoption: no line cap, shared references, the 29-skill restructure, routing truth, measurement, the upstream laws | done | | [spec](specs/upstream-adoption.md) · [adr 0013](adr/0013-no-line-cap-shared-references.md) · [adr 0014](adr/0014-align-names-with-upstream.md) · task upstream-adoption — done, file removed |
| branch, release and tag rulesets plus the docs-aware CI check | done | | [spec](specs/protected-refs-and-ci.md) · [plan](plans/2026-12-16_protected-refs-and-ci.md) · [adr](adr/0012-merges-name-their-pr.md) · task protected-refs-and-ci — done, file removed |
| the two upstream references with no libra counterpart: agent-first and orchestration | done | | [spec](specs/reference-gaps.md) · [plan](plans/2026-12-16_reference-gaps.md) · task reference-gaps — done, file removed |
| gate checklists, review dates and the done checklist's red flags | done | | [spec](specs/reference-style.md) · [plan](plans/2026-12-16_reference-style.md) · [adr](adr/0015-reference-presentation-conventions.md) · task reference-style — done, file removed |
| eval quality: anchored contract rules, routing eval docs and the none answer | done | | [spec](specs/eval-quality.md) · [plan](plans/2026-12-18_eval-quality.md) · [adr](adr/0016-anchor-contract-eval-rules.md) · task eval-quality — done, file removed |
| product craft loops: reference matching, tweak panel, taste and glossary, lessons and feedback, prototypes | done | | [spec](specs/craft-feedback-loops.md) · [plan](plans/2026-12-20_craft-feedback-loops.md) · [adr](adr/0017-craft-loops-in-existing-skills.md) · task craft-feedback-loops — done, file removed |
| rewrite request and remaining craft rules: rewrite skill, brainstorm, honest limits, polish, own tools, open door, build close loop | done | | [spec](specs/rewrite-and-craft-rules.md) · [plan](plans/2026-12-21_rewrite-and-craft-rules.md) · [adr](adr/0018-rewrite-skill-and-craft-references.md) · task rewrite-and-craft-rules — done, file removed |
| full stress benchmark: quality conversion and runtime under load | done | | [spec](specs/stress-benchmark.md) · [plan](plans/2026-12-21_stress-benchmark.md) · [adr](adr/0019-stress-benchmark-quality-and-runtime.md) · task stress-benchmark — done, file removed |
| lightweight-model tuning: trigger-first descriptions, Start here lines, three-run live gate | done | | [spec](specs/lightweight-model-tuning.md) · [plan](plans/2026-12-21_lightweight-model-tuning.md) · [adr](adr/0020-lightweight-model-descriptions-and-live-gate.md) · task lightweight-model-tuning — done, file removed |
| concrete examples in every skill reference | done | | [spec](specs/skill-examples.md) · [plan](plans/2026-12-22_skill-examples.md) · [adr](adr/0021-examples-in-references.md) · task skill-examples — done, file removed |
| merged PR follow-up fixes: eval fixtures, hooks, gates and records | done | | [spec](specs/merged-pr-fixes.md) · task merged-pr-fixes — done, file removed |

## Taste & glossary
- Taste — checkable rules over moods; every change lands through a pull request into `main`; no co-author or AI signature in a commit; visual work starts from a reference and matches it. Update when the human reacts.
- Glossary — state file: `docs/PROJECT.md`, the one file that must stay fresh; lane: one phase of the Define/Build/Review/Ship flow; Done means: the one command or observation that closes a task; rank-1 floor: the minimum TF-IDF routing accuracy `scripts/check-routing-rank.mjs` enforces.

## Decisions
- [ADR-0001](adr/0001-markdown-is-the-only-source.md) — markdown is the only source; Word/Excel are only the way in and the way out.
- [ADR-0002](adr/0002-four-define-skills-and-constraints-md.md) — `libra-spec-driven-development` replaces `write-spec`; the quality bar lives in `docs/CONSTRAINTS.md`.
- [ADR-0003](adr/0003-direct-commits-need-a-recorded-exception.md) — a direct commit to the default branch needs a recorded exception in `docs/GIT.md`; a single commit is judged, and the merge policy follows the commits. Superseded by ADR-0008.
- [ADR-0008](adr/0008-every-change-through-a-pr.md) — every change, including docs and config, lands through a short branch and a PR into `main`; no direct commits and no allow marker in this repository.
- [ADR-0004](adr/0004-prefix-every-skill-name.md) — every skill name carries the `libra-` prefix, and a check enforces it; a per-tool reserved-name list is rejected because it goes stale.
- [ADR-0005](adr/0005-plugin-distribution-before-the-prune.md) — 0.3.0 ships one plugin package and two deterministic guardrails; the prune and the two judgement guardrails move to 0.4.0.
- [ADR-0006](adr/0006-release-rules-doc.md) — every project records its release rules in `docs/RELEASE.md`; `libra-release` reads them, asks when the file is missing, and never assumes this repository's places.
- [ADR-0007](adr/0007-plan-discovery-through-the-task-file.md) — a plan is reached through its task file, never by scanning `docs/plans/`; explicit task anchors; the task file stays the only entry.
- [ADR-0009](adr/0009-build-pass-closes-with-evidence.md) — the Build pass closes through verify, a fresh review and a sha-bound ship; evidence lives in the commit, the task box and the dispatch, not a new run log.
- [ADR-0010](adr/0010-closed-feature-deletes-its-task-file.md) — a closed feature deletes its task file, replaces every markdown link to it with a fixed note, and `check-docs.sh` checks the whole task lifecycle; only `libra-ship` edits, release and status report.
- [ADR-0011](adr/0011-ship-writes-the-changelog-line.md) — a merge through `libra-ship` appends one line to the target project's `CHANGELOG.md` `## [Unreleased]` on the feature branch, so the merge carries it; the file is created when missing and `libra-release` is unchanged.
- [ADR-0013](adr/0013-no-line-cap-shared-references.md) — the 80-line cap is replaced by a 20-line inline table bound; shared checklists live in root `references/` and are copied byte-identically into every skill that reads them.
- [ADR-0014](adr/0014-align-names-with-upstream.md) — `libra-plan-work` becomes `libra-planning-and-task-breakdown`, `libra-root-cause` becomes `libra-debugging-and-error-recovery`, `libra-ship` and `libra-release` merge into `libra-ship-and-release`, `libra-github` becomes `libra-ci-cd-and-automation`, and `libra-change-review` and `libra-verify-work` merge into `libra-code-review-and-quality` while its process half splits into `libra-pr-review`, the read-only merge gate bound to the head sha; the set is 29 skills and every registry follows.
- [ADR-0015](adr/0015-reference-presentation-conventions.md) — gate checklists use checkboxes, external-standard references carry a `Last reviewed:` date, and shared references name the skills that read them.
- [ADR-0016](adr/0016-anchor-contract-eval-rules.md) — `has` and `has_unconditional` require pinned rules to end at a punctuation or closing boundary, so an appended qualifier fails; a semantic eval is rejected as non-deterministic.
- [ADR-0017](adr/0017-craft-loops-in-existing-skills.md) — the craft loops live in existing skills and in `docs/PROJECT.md`; no new skill and no second state file.
- [ADR-0018](adr/0018-rewrite-skill-and-craft-references.md) — `libra-rewrite-request` is a standalone skill; honest limits and own tools are shared root references; polish and handoff are skill-owned; the set grows to 30 skills.
- [ADR-0019](adr/0019-stress-benchmark-quality-and-runtime.md) — the stress benchmark uses the shared TF-IDF router for deterministic quality conversion, keeps `none` scoring in live mode, records quality floors in baseline JSON and reports runtime without gating it.
- [ADR-0020](adr/0020-lightweight-model-descriptions-and-live-gate.md) — lightweight models get trigger-first descriptions, one `**Start here:**` line per skill, and a deterministic live gate requiring three distinct metadata-bearing runs above `live-baseline.json` floors; three corrected low-effort runs measured 100% each.
- [ADR-0021](adr/0021-examples-in-references.md) — examples live in each skill's `references/examples.md` as Good/Avoid, linked from `Read first`; not inline in `SKILL.md`.
- Renamed `resume`, `review`, `verify`, `simplify` and `debug` to stop replacing built-in slash commands; that name-by-name method failed again, and the prefix replaced it.
- A new idea is classified by `libra-start` before any edit; a feature or behavior change gets a spec and a task first, and the branch is created before the first edit.
- On 2026-12-13 the owner chose the `libra-kotoba` hook over the shipped one, after a `Co-Authored-By:` trailer landed in `washi-tasks`: the hook refuses every co-author or AI line, even inside a merge, the header is the whole message apart from a `BREAKING CHANGE:` footer, `pre-commit` refuses the default branch, and the plugin ships `templates/git.md` for `docs/GIT.md`. The task-ID rule was dropped because it cannot tell `ABC-12` from `UTF-8`.
- On 2026-12-13 the owner removed the 0.4.0 prune and ordered the two judgement guardrails, Phase B and the `docs/RELEASE.md` pointer, with the release waiting for a PR review.

## Next
1. Re-run `libra-git-workflow-and-versioning` in `washi-tasks` and `libra-kotoba` so both pick up the fixed hook; `washi-tasks/.githooks/commit-msg` is a broken merge with dead variables.
2. Review the [two-week field test](plans/2026-11-21_field-test.md); the prune is removed, so it no longer blocks.
3. Start the next full per-skill live run; the release-rules cases 10-12 are 3/3, and most remaining cases still have one sample or none.
