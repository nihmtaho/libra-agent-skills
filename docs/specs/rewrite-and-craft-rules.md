---
title: Rewrite request and remaining craft rules
updated: 2026-12-21
---
# Rewrite request and remaining craft rules

## Problem

After PR #19, the prompt's remaining priority points are still missing or only
partly present: a long, messy or angry message is not rewritten and confirmed
before work; `libra-idea-refine` does not ask for 3 ways to improve the core
before widening; there is no honest-limits rule, polish pass or own-tools
reference; new repositories get no README step or handoff/good-first-task
guidance; and `libra-build` has no end-of-task list and state question.

## Use cases

1. The human sends a long, messy or angry message: `libra-rewrite-request`
   preserves every detail, rewrites it as a senior pro in the field would write
   it, shows the rewrite and waits for an explicit OK before `libra-start` runs.
2. `libra-idea-refine` names the core that must feel great, gives 3 concrete
   ways to make it better, and lets the human pick one or say widen.
3. Before a feature is accepted, `libra-build` can name an honest limit from
   `references/honest-limits.md` and offer the closest version or a ready-made
   asset instead of faking it.
4. Once the core works and the human has tried it,
   `libra-incremental-implementation` polishes one detail per pass and per
   commit, per `references/polish.md`.
5. When the same manual choice repeats, `references/own-tools.md` turns it into
   a small visual picker that shows real options side by side and records the
   pick.
6. `libra-bootstrap-project` writes or reviews a short `README.md` and points
   at good-first tasks per `references/handoff.md`.
7. At the end of a task, `libra-build` lists every file created or changed and
   asks the one question that would improve `docs/PROJECT.md` most.

## Structure

- `skills/libra-rewrite-request/SKILL.md` — the 30th skill: raw message in,
  detail checklist, senior-pro rewrite, explicit OK, handoff to `libra-start`.
- `skills/libra-start/SKILL.md` and `references/routing.md` — route messy or
  angry messages to `libra-rewrite-request` before classification.
- `references/honest-limits.md` — shared reference copied to
  `libra-frontend-ui-engineering`, `libra-idea-refine` and `libra-build`.
- `references/own-tools.md` — shared reference copied to `libra-idea-refine` and
  `libra-build`.
- `skills/libra-incremental-implementation/references/polish.md` and
  `skills/libra-idea-refine/SKILL.md` — polish and brainstorm/own-tools steps.
- `skills/libra-bootstrap-project/SKILL.md` and `references/handoff.md` —
  README step and open-door guidance.
- `skills/libra-build/SKILL.md` — own-tools proposal, honest limits and the
  end-of-task list plus `docs/PROJECT.md` question before Pass.
- `scripts/sync-shared-references.sh` — sync owners for the two new shared
  references.
- `evals/run.sh`, `evals/skills/`, `evals/routing/cases.tsv`,
  `evals/README.md`, `scripts/test-routing.sh`, `scripts/test-plugins.mjs`,
  `evals/skills/fixtures.sh` — anchors, cases, routing and the 30-skill registry.
- `README.md`, `package.json`, `.claude-plugin/plugin.json`,
  `.claude-plugin/marketplace.json`, `lib/groups.mjs`, `docs/PROJECT.md`,
  `CHANGELOG.md`, `docs/adr/0018-rewrite-skill-and-craft-references.md` — the
  public record and registries.

## Code style

- Skill prose keeps the existing shape: one H1, five fixed headings, short
  declarative sentences, one checkable rule per sentence.
- Shared references live once in root `references/` and are copied by
  `scripts/sync-shared-references.sh`; skill-owned references stay in their
  skill's `references/`.
- Registries and counts follow the existing patterns; no new dependency and no
  second state file.

## Test plan

- `bash scripts/test.sh` — exit 0 with all seven pass lines.
- `bash scripts/test-routing.sh` and `node scripts/check-routing-rank.mjs` —
  the new skill routes uniquely and the rank-1 rate stays at or above the floor.
- `bash evals/run.sh` — new contract anchors and reference-layer entries pass.
- `bash evals/skills/run.sh --inventory` — every case, including the new skill's
  fixture, builds.
- `bash scripts/check-docs.sh <file>` on every new or edited document — clean.

## Acceptance criteria

- [ ] `skills/libra-rewrite-request/SKILL.md` exists with the five headings,
      preserves every detail, rewrites like a senior pro, and waits for an
      explicit OK before handing to `libra-start`; its eval file has at least
      two cases and the routing table plus routing tests include it.
- [ ] `libra-idea-refine` gives 3 concrete ways to make the core better and lets
      the human pick before widening; it names `own-tools.md` and
      `honest-limits.md`.
- [ ] `references/honest-limits.md` and `references/own-tools.md` exist once and
      are byte-identical in every owner's `references/shared/`.
- [ ] `libra-incremental-implementation` names `polish.md` and polishes one
      detail per pass and per commit after the core works.
- [ ] `libra-bootstrap-project` writes or reviews `README.md` per
      `references/handoff.md` and points at good-first tasks.
- [ ] `libra-build` asks one question to improve `docs/PROJECT.md` most at the
      end of the task after listing every file created or changed and where.
- [ ] All registries state 30 skills, `bash scripts/test.sh` exits 0 with seven
      pass lines, and `bash evals/skills/run.sh --inventory` passes.

## Out of scope

- No `video-notes` skill or video/audio handling; excluded by the human.
- No model-switch test task or comparison; excluded by the human.
- No `pro-words` loop, positive-taste capture, or new `core / references /
  platform / style` state-file fields; those were not selected for this pass.
