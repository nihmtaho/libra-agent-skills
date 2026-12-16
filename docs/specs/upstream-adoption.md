---
title: Upstream adoption - no line cap, shared references, and the 29-skill restructure
updated: 2026-12-16
---
# Upstream adoption

## Problem

The deep comparison with `addyosmani/agent-skills` (six per-skill reports, 2026-12-16) found the
same three losses everywhere. The 80-line cap keeps the concrete layer out: thresholds, decision
trees and the tables that make a law checkable do not fit, and about fourteen of them have no home
in this set. Seven domains (security, observability, performance, accessibility, browser testing,
CI/CD depth, deprecation) have no libra skill by design, but the routing table never says where
such a request goes, and the routing eval holds only positive cases, so a description that
swallows an out-of-set request cannot be caught. And the names no longer match how the work is
asked: review and verify are one question answered by two entries, ship and release are one
corridor, and `libra-github` is CI. The owner decided on 2026-12-16: drop the cap, adopt
shared references, restructure into 29 skills aligned with upstream names, and adopt the routing
and measurement work. The decisions are recorded in
[ADR-0012](../adr/0012-no-line-cap-shared-references.md) and
[ADR-0013](../adr/0013-align-names-with-upstream.md).

## Use cases

1. A merged skill carries its whole method inline with no line cap, and every table or fence
   longer than 20 lines lives in `references/` or `references/shared/`; `scripts/check.sh` fails
   an oversized inline table.
2. A request from one of the seven out-of-set domains matches no libra description; the routing
   table's `Beyond the set` section names the upstream skill and its one-line install, and a
   negative routing case proves no description swallows the request.
3. Asking which skill reviews code gets two names with two jobs:
   `libra-code-review-and-quality` for the judgment, `libra-pr-review` for the merge gate.
4. A project that installed 0.4.x removes the set with the README loop, which lists exactly the
   29 current names; `docs/PROJECT.md` records every rename and merge.
5. A fresh session reads `docs/PROJECT.md` and sees 29 skills and the updated module map; every
   registry that parsed 30 now parses 29.
6. An eval case records its trace once and regrades a changed rubric without a second executor
   run; a delta case runs the same prompt with and without the skills and reports what the set
   added.

## Structure

- `scripts/check.sh` — the 80-line rule is removed; a table or fenced block longer than 20 lines
  inside a `SKILL.md` fails with `move it to references/`; the shared-copy byte check is added.
- `scripts/sync-shared-references.sh`, `references/` — the root directory is the source of truth;
  each skill's `references/shared/` holds generated copies; the sync script regenerates them and
  proves them identical.
- Skill moves — `libra-plan-work` becomes `libra-planning-and-task-breakdown`;
  `libra-root-cause` becomes `libra-debugging-and-error-recovery`; `libra-ship` and `libra-release`
  merge into `libra-ship-and-release`; `libra-github` becomes `libra-ci-cd-and-automation`;
  `libra-change-review` and `libra-verify-work` merge into `libra-code-review-and-quality`, whose
  process half splits into `libra-pr-review`; `libra-simplify-change` stays its own skill. 30
  skills become 29.
- `skills/libra-start/references/routing.md`, `evals/routing/cases.tsv`,
  `scripts/test-routing.sh` — 29 rows, the `Beyond the set` section, negative cases for the seven
  domains, and the coverage guard over 29.
- `adapters/opencode/index.ts`, `adapters/pi/index.ts`, `lib/skills.mjs`, `package.json`,
  `.claude-plugin/marketplace.json`, `scripts/test-plugins.sh`, `scripts/test-install.sh`,
  `README.md` — every registry that counted or listed 30 skills counts and lists 29.
- `evals/impact/` — the delta runner with two to three cases; `evals/skills/run.sh` — `--record`
  and `--regrade`.
- About fourteen `references/` files under the skills that own them, and the shared checklists
  (code review, testing, security, performance, accessibility, observability) in the root
  `references/`.
- The upstream laws, one to three lines each, in the skills that own them: the interview guess and
  the yes gate, the no-overwrite rule for an unfinished plan, the noticed-but-not-touching block,
  the neutral-is-revert rule for performance, WCAG 2.2, the change-sizing and mutation checks, the
  can't-tell rule for doc drift, the missing changelog groups, browser and error output as
  untrusted data, the pre-commit secret grep, the convention-first ADR rule.

## Code style

- Skill prose stays imperative, one rule per line, five fixed headings; length is free, tables are
  not. Imitate `skills/libra-ship/SKILL.md` until `skills/libra-ship-and-release/SKILL.md`
  exists.
- Shell checks are bash and awk, one `FAIL` line per problem, no new dependency. Imitate
  `scripts/check.sh`.
- Documents are English and every link resolves.

## Test plan

- `bash scripts/test.sh` — the six green lines over 29 skills.
- `bash scripts/test-routing.sh` — positive and negative cases, coverage over 28.
- `bash evals/run.sh` — the contract assertions, including the inline-table and shared-copy
  rules.
- failure path: an oversized inline table, a drifted shared copy, an old name surviving in the
  README loop, and a description that swallows an out-of-set request each turn the suite red.

## Acceptance criteria

- [ ] `bash scripts/test.sh` exits 0 and prints the six green lines over 29 skills.
- [ ] A `SKILL.md` over 80 lines passes `scripts/check.sh`; the same file with a 25-line inline
      table fails it.
- [ ] `bash evals/impact/run.sh` reports a delta for its cases, and a recorded case regrades
      without a second executor run.
- [ ] The README uninstall loop lists exactly the 28 names, and `docs/PROJECT.md` records every
      rename and merge.

## Out of scope

- Porting the seven upstream Ops skills; they stay ad-hoc installs, and the `Beyond the set`
  section says so.
- Slash-command files, host hooks and persona fan-out; rejected with reasons in the README.
- A second memory store; the state file stays the only one.
