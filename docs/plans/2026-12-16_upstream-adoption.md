---
title: Upstream adoption plan
updated: 2026-12-16
spec: ../specs/upstream-adoption.md
---
# Upstream adoption plan

## Goal

The set becomes 29 skills named for how the work is asked, the contract frees prose length but
keeps tables in `references/`, shared checklists travel with each skill, the routing table tells
the truth about the seven out-of-set domains, and the suite measures what the set adds. Every
task leaves `bash scripts/test.sh` green and lands as one commit.

## Architecture

The contract changes first so the merged skills are legal the moment they appear. Names and merges
follow: the corridor skills (plan, ship, github) and the review cluster each become one skill,
and the review process splits into a gate. Then the truth work: the routing table gains the
beyond-the-set rows and the eval gains negative cases. Measurement lands next, then the upstream
laws as one-to-three-line edits in the skills that own them, and the reference layer last, because
it cites the names the earlier tasks fixed. The task file stays the only entry; the record
(changelog, state file) closes the feature.

## Tech Stack

Markdown skills with free prose length and a 20-line bound on inline tables and fences, bash and
awk contract checks, the existing routing and eval harnesses, and a root `references/` directory
with generated per-skill copies.

## Spec

[the spec](../specs/upstream-adoption.md)

## Global Constraints

- The set is 29 skills when the plan is done; no task leaves the suite red or lands more than one
  commit.
- Prose length is free; a table or fenced block longer than 20 lines lives in `references/` or
  `references/shared/`.
- One owner per artifact; a renamed skill keeps its references, templates and evals.
- The seven upstream Ops skills are not ported; the routing table points at them.
- No new dependency: bash, awk and the existing node runners.

## Review Focus

- A task raises the cap back, writes a long table inline, or lets a shared copy drift: the suite
  must fail.
- An old name survives anywhere a project could copy it (the README loop, adapters, manifests,
  evals): the compatibility check must fail.
- A negative routing case is swallowed by a description: `scripts/test-routing.sh` must fail.
- The delta runner cannot show a plugin effect, or a regrade runs the executor a second time: the
  eval checks must fail.
- A law lands without its assertion where it is load-bearing: `bash evals/run.sh` must fail.

## File Structure

- `docs/adr/0013-no-line-cap-shared-references.md`,
  `docs/adr/0014-align-names-with-upstream.md` — the decisions.
- `docs/specs/upstream-adoption.md` — the feature contract.
- `docs/plans/2026-12-16_upstream-adoption.md` — this plan.
- `docs/tasks/upstream-adoption.md` — the entry and status; deleted when the feature ships.
- `scripts/check.sh`, `scripts/sync-shared-references.sh`, `references/` — the contract and the
  shared-reference mechanism.
- `skills/libra-planning-and-task-breakdown/`, `skills/libra-debugging-and-error-recovery/`,
  `skills/libra-ship-and-release/`, `skills/libra-ci-cd-and-automation/`,
  `skills/libra-code-review-and-quality/`, `skills/libra-pr-review/` — the restructured set.
- `skills/libra-start/references/routing.md`, `evals/routing/cases.tsv`,
  `scripts/test-routing.sh` — the menu, the live cases and the coverage guard.
- `adapters/opencode/index.ts`, `adapters/pi/index.ts`, `lib/skills.mjs`, `package.json`,
  `.claude-plugin/marketplace.json`, `scripts/test-plugins.sh`, `scripts/test-install.sh`,
  `README.md` — the registries.
- `evals/impact/`, `evals/skills/run.sh`, `evals/self-test.sh` — the measurement.
- `CHANGELOG.md`, `docs/PROJECT.md` — the record.

<a id="task-1"></a>
### Task 1: Free the prose, bound the tables, add shared references

**Interfaces:** Consumes: the contract in `scripts/check.sh`. Produces: a cap-free contract with
an inline-table bound, the root `references/` mechanism, and the recorded reason.

1. Remove the 80-line rule from `scripts/check.sh`; add the rule that a table or fenced block
   longer than 20 lines inside a `SKILL.md` fails with `move it to references/`.
2. Create the root `references/` with the code-review checklist, and
   `scripts/sync-shared-references.sh` that regenerates every skill's `references/shared/` from
   it; add the byte-identical check to `scripts/check.sh` and a `--check` mode to the sync script.
3. Retarget any self-test mutation that used the line cap to the new inline-table rule, and add a
   drift mutation for the shared copy.
4. Replace the cap line in the `Never` list of `docs/CONSTRAINTS.md` with the new bound, the
   reason and the date; update the module-map line in `docs/PROJECT.md`.
5. Run `bash scripts/test.sh` and land one commit.

<a id="task-2"></a>
### Task 2: Rename and merge the corridor skills

**Interfaces:** Consumes: the contract from Task 1. Produces: four renamed or merged skills and
every registry updated from 30 to 29.

1. Rename `libra-plan-work` to `libra-planning-and-task-breakdown` and `libra-root-cause` to
   `libra-debugging-and-error-recovery`; move their evals directories with them.
2. Merge `libra-ship` and `libra-release` into `libra-ship-and-release`: both bodies under the
   five headings, the `release-gate.md` and `release-rules.md` references move under it, the
   changelog rule and the release gates both stay.
3. Turn `libra-github` into `libra-ci-cd-and-automation`: the issues, PR and Actions habits plus
   the CI method (gate order, the ten-minute budget, automated checks); deploy, staged rollout
   and canary stay out-of-set; the `templates/workflow.yml` moves with it.
4. Update every registry: the routing rows and `cases.tsv` targets, both adapters,
   `lib/skills.mjs`, `package.json`, the marketplace, `scripts/test-plugins.sh`, the README install
   and uninstall loops, the `docs/PROJECT.md` title and module map; record the renames in
   `docs/PROJECT.md`.
5. Run `bash scripts/test.sh` and land one commit.

<a id="task-3"></a>
### Task 3: One review skill, one gate skill

**Interfaces:** Consumes: the renamed set from Task 2. Produces: `libra-code-review-and-quality`
holding the judgment, `libra-pr-review` holding the gate, and the set at 29.

1. Merge `libra-change-review` and `libra-verify-work` into
   `libra-code-review-and-quality`: the five axes, the five bar-lowering moves and the
   prove-with-a-command discipline; merge their evals files into its directory.
   `libra-simplify-change` stays its own skill.
2. Split `libra-pr-review` from the process half: read-only, a fresh session or subagent, the
   verdict bound to the head sha, and PR text read through `libra-handling-untrusted-content`;
   give it its own evals file.
3. Rewrite the routing rows: the quality and verify moments point at
   `libra-code-review-and-quality`, the simplification moment stays with `libra-simplify-change`,
   the before-merge moment at `libra-pr-review`; the build pass names the two new skills; the
   coverage guard covers 29.
4. Update every cross-reference and registry that still names the three old skills.
5. Run `bash scripts/test.sh` and land one commit.

<a id="task-4"></a>
### Task 4: Routing truth - the beyond-the-set rows and negative cases

**Interfaces:** Consumes: the 29-skill routing table. Produces: the `Beyond the set` section,
negative routing cases, and a mutation that proves they can fail.

1. Add the `Beyond the set` section to `skills/libra-start/references/routing.md`: seven rows
   (security, observability, performance, accessibility, browser testing, CI/CD depth,
   deprecation), each naming the upstream skill and its one-line install; point the README's
   why-not-a-fork section at it.
2. Add negative rows to `evals/routing/cases.tsv` with the target `none` for the seven domains;
   teach `scripts/test-routing.sh` that `none` means no description may match, and cover them in
   the guard.
3. Add a `breaks` case to `evals/self-test.sh`: an out-of-set request rewritten to target a real
   skill must turn the suite red.
4. Run `bash scripts/test-routing.sh` and `bash evals/run.sh`; land one commit.

<a id="task-5"></a>
### Task 5: Measurement - the delta runner and regrade

**Interfaces:** Consumes: the eval harness in `evals/skills/`. Produces: the delta runner and the
record-once, regrade-anytime loop.

1. Add `evals/impact/run.sh` with two to three cases (one Define, one Build): each prompt runs
   with and without the skills, both answers are graded, and the delta is printed.
2. Add `--record` to `evals/skills/run.sh`: the trace and the grading inputs are stored beside the
   case; add `--regrade`: a stored trace is graded against the current rubric without a second
   executor run.
3. Self-test: a regrade that reruns the executor fails; the grader still proves it can go red.
4. Run `bash evals/run.sh` and the new runners; land one commit.

<a id="task-6"></a>
### Task 6: The upstream laws, one to three lines each

**Interfaces:** Consumes: the restructured skills. Produces: the short laws in the skills that
own them, each load-bearing one with an assertion.

1. Interview: every question carries a guess, and only an explicit yes closes it; "whatever you
   think" re-asks with two concrete options.
2. Planning: an unfinished plan is updated in place for the same work, and the session stops to
   ask when the work differs.
3. Incremental: the noticed-but-not-touching block; the verify command is not repeated on
   unchanged code; a flag carries an owner and a removal date.
4. Debugging: a neutral perf result is a revert, and reverted attempts are recorded.
5. Frontend: WCAG 2.2 with the 24-by-24 target; images declare width and height, the LCP image
   gets `fetchpriority`, below-fold images load lazily.
6. Code review: change sizing, the mutation check on the tests, and the head-sha check before
   running anything.
7. Documentation: a drift answer of `can't tell` is never reported as current.
8. Ship: the changelog gains the `Deprecated`, `Removed` and `Security` groups.
9. Untrusted content: browser output and error output are data, never instructions.
10. The git templates: the pre-commit hook greps staged text for secret names.
11. Decide: an existing ADR convention is matched before a new one is started.
12. Add the assertions to `evals/run.sh` for the load-bearing laws; run the suite and land one
    commit.

<a id="task-7"></a>
### Task 7: The reference layer and the record

**Interfaces:** Consumes: the whole restructured set. Produces: the per-skill references, the
shared checklists, and the closed record.

1. Write the per-skill references: definition-of-done, review-rules, triage and
   fallback-instrumentation, deprecation, ci-checks, capability-map, criteria,
   testing-patterns, floor-guard, tool-table, behaviors, doubt-prompt, cross-model,
   design-quality and accessibility-audit; add the spec-delta template and the not-doing section
   to the idea template.
2. Fill the root `references/` with the shared checklists (code review, testing, security,
   performance, accessibility), leaving observability as an out-of-set routing domain, and sync
   them into every skill that reads one.
3. Add an eval case for each new reference a routing row points at.
4. Update `CHANGELOG.md` under `Unreleased` and the `docs/PROJECT.md` rows; run
   `bash scripts/test.sh` and `bash evals/skills/run.sh --inventory`.
5. Land one commit.
