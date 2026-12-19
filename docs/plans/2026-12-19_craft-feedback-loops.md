---
title: Product craft feedback loops
updated: 2026-12-19
spec: ../specs/craft-feedback-loops.md
---
# Product craft feedback loops

## Goal

Add the selected product-craft loops to the existing owners: reference matching
and live tuning for frontend work, taste and glossary in the state file,
lessons and misses from corrections, a feedback question after a working
version, and a parallel prototype pass.

## Architecture

Two new references live beside `libra-frontend-ui-engineering`. The bootstrap
template gains one state-file section and the `AGENTS.md` template gains the
lesson and miss rules. `libra-failure-guardrails` records corrections;
`libra-build` and `libra-incremental-implementation` ask for feedback. One root
`references/prototypes.md` is synced into the two prototype owners. Contract
anchors and eval cases pin the new behavior.

## Tech Stack

Markdown skills, references and templates; Bash contract checks and JSON eval
cases.

## Spec

[the spec](../specs/craft-feedback-loops.md)

## Global Constraints

- The skill contract in `scripts/check.sh` stays green for all 29 skills.
- Every new load-bearing rule has an eval case or a contract anchor.
- Shared references keep one source in root `references/` and byte-identical
  copies.
- No new skill and no second state file.

## Review Focus

- The tweak panel is hidden by default, opens with F5, and Save writes chosen
  values into one place in the code.
- A miss is written back as wanted versus built before it is fixed.
- Prototypes are rough, isolated, parallel only when independent, and never
  merged automatically.
- The feedback question follows a working version, not a failed build.

## File Structure

- `docs/specs/craft-feedback-loops.md` — the contract.
- `docs/plans/2026-12-19_craft-feedback-loops.md` — this plan.
- `docs/tasks/craft-feedback-loops.md` — task entry and status.
- `docs/adr/0016-craft-loops-in-existing-skills.md` — the ownership decision.
- `skills/libra-frontend-ui-engineering/` — match-reference and tweak-panel.
- `skills/libra-bootstrap-project/` — taste and glossary, lessons and misses.
- `skills/libra-failure-guardrails/`, `skills/libra-build/`,
  `skills/libra-incremental-implementation/` — correction and feedback loops.
- `references/prototypes.md`, `scripts/sync-shared-references.sh`,
  `skills/libra-idea-refine/`, `skills/libra-subagent-driven-development/` —
  the shared prototype pass.
- `evals/run.sh`, `evals/skills/*/evals.json` — anchors and cases.
- `docs/PROJECT.md`, `CHANGELOG.md`, `README.md` — the record.

<a id="task-1"></a>
### Task 1: Add match-reference and tweak-panel references

**Interfaces:** Consumes: the existing `libra-frontend-ui-engineering` skill.
Produces: two references and the skill's `Read first`, `Steps` and `Stop`
entries for them.

1. Write `references/match-reference.md` with the exact-target rule, the
   side-by-side compare, difference list, fix and repeat loop, and the limits.
2. Write `references/tweak-panel.md` with the live-numbers rule, the hidden
   F5 panel, Save back into code, and the non-web fallback.
3. Name both in `SKILL.md` and reconcile the old "picture only" stop line.

<a id="task-2"></a>
### Task 2: Add Taste & glossary and AGENTS lesson rules

**Interfaces:** Consumes: the bootstrap template and references. Produces: the
new state-file section, the lesson and miss rules in the `AGENTS.md` template,
and the section in this repo's `docs/PROJECT.md`.

1. Add `## Taste & glossary` to `templates/project.md` and `docs/PROJECT.md`.
2. Update `libra-bootstrap-project/SKILL.md` and `references/old-repo.md` to
   write and fill the section from evidence.
3. Add the lesson and miss rules to `references/agents-md.md`.

<a id="task-3"></a>
### Task 3: Wire corrections and feedback into the skills

**Interfaces:** Consumes: the guardrails, build and incremental skills.
Produces: wanted-versus-built write-back, lesson saving, and one feedback
question after a working version.

1. Update `libra-failure-guardrails/SKILL.md` for misses and lessons, including
   `## Write`.
2. Add the feedback question to `libra-build/SKILL.md`.
3. Add the feedback question to
   `libra-incremental-implementation/SKILL.md`.

<a id="task-4"></a>
### Task 4: Share the prototypes reference and close the record

**Interfaces:** Consumes: the new rules. Produces: `references/prototypes.md`,
the synced copies, the updated idea-refine and subagent skills, eval anchors and
cases, and the closed feature record.

1. Write `references/prototypes.md` and register it in
   `scripts/sync-shared-references.sh`; run the sync.
2. Name it in `libra-idea-refine` and `libra-subagent-driven-development` and
   add the prototype steps.
3. Add contract anchors, the reference-layer entries and eval cases.
4. Update `README.md`, `CHANGELOG.md` and `docs/PROJECT.md`; remove the task
   file and leave the `done, file removed` note.
5. Run `bash scripts/test.sh` and `bash scripts/check-docs.sh` on the edited
   documents.
