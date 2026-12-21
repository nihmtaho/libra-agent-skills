---
title: Rewrite request and remaining craft rules
updated: 2026-12-21
spec: ../specs/rewrite-and-craft-rules.md
---
# Rewrite request and remaining craft rules

## Goal

Add the selected remaining priority points: the `libra-rewrite-request` skill,
brainstorm-first in idea refinement, honest limits and own tools shared
references, polish passes, the bootstrap README and handoff reference, and the
end-of-task list plus state question in `libra-build`.

## Architecture

A new skill and its registries carry the rewrite flow. Two root shared
references are synced into their owners; two skill-owned references sit beside
their owning skills. Existing skills gain one step each. Contract anchors,
per-skill evals and routing cases pin the new rules, and all public counts move
from 29 to 30 skills.

## Tech Stack

Markdown skills, references and docs; Bash contract checks; JSON eval cases;
Node plugin tests.

## Spec

[the spec](../specs/rewrite-and-craft-rules.md)

## Global Constraints

- The skill contract in `scripts/check.sh` stays green for all 30 skills.
- Every new skill has a routing row, a positive routing case, an eval file with
  at least two cases and a sandbox fixture.
- Shared references keep one source in root `references/` and byte-identical
  copies; skill-owned references stay beside their owner.
- No video-notes, no model-switch task, no second state file.

## Review Focus

- `libra-rewrite-request` drops no detail, never writes before explicit OK, and
  hands the accepted rewrite to `libra-start`.
- Honest limits names what cannot be done, offers the closest version or a
  ready-made asset, and never silently downgrades.
- Polish waits for the core to work and changes one detail per pass and commit.
- The closing question in `libra-build` runs before Pass and its answer is
  applied through the state-file owner, not left in chat.
- Every 29-skill count in active descriptions and tests becomes 30.

## File Structure

- `docs/specs/rewrite-and-craft-rules.md`, this plan, the task file.
- `docs/adr/0018-rewrite-skill-and-craft-references.md`.
- `skills/libra-rewrite-request/SKILL.md`.
- `references/honest-limits.md`, `references/own-tools.md`.
- `skills/libra-incremental-implementation/references/polish.md`.
- `skills/libra-bootstrap-project/references/handoff.md`.
- `skills/libra-idea-refine/SKILL.md`, `skills/libra-build/SKILL.md`,
  `skills/libra-incremental-implementation/SKILL.md`,
  `skills/libra-bootstrap-project/SKILL.md`,
  `skills/libra-frontend-ui-engineering/SKILL.md`,
  `skills/libra-start/SKILL.md`, `skills/libra-start/references/routing.md`.
- `scripts/sync-shared-references.sh`, `scripts/test-routing.sh`,
  `scripts/test-plugins.mjs`, `evals/run.sh`, `evals/skills/`,
  `evals/skills/fixtures.sh`, `evals/routing/cases.tsv`, `evals/README.md`.
- `README.md`, `package.json`, `.claude-plugin/plugin.json`,
  `.claude-plugin/marketplace.json`, `lib/groups.mjs`, `docs/PROJECT.md`,
  `CHANGELOG.md`.

<a id="task-1"></a>
### Task 1: Add `libra-rewrite-request` and its registries

**Interfaces:** Consumes: the routing table, group map and plugin test count.
Produces: one 30th skill, its routing row, group entry, routing case, eval file
and fixture mapping, plus 30-skill counts in registries.

1. Write `skills/libra-rewrite-request/SKILL.md` with the five fixed headings:
   detail checklist, senior-pro rewrite, explicit OK, handoff to `libra-start`.
2. Add the route row in `skills/libra-start/references/routing.md` and the
   long/messy/angry branch in `skills/libra-start/SKILL.md`.
3. Add the group entry, plugin test count, fixtures mapping, routing test and
   routing case; update the routing README count.
4. Add `evals/skills/libra-rewrite-request/evals.json` with three cases.

<a id="task-2"></a>
### Task 2: Add brainstorm, honest limits and own tools

**Interfaces:** Consumes: `libra-idea-refine`, `libra-build` and
`libra-frontend-ui-engineering`. Produces: the brainstorm step, two shared
references and their synced copies.

1. Write `references/honest-limits.md` and `references/own-tools.md`.
2. Register both in `scripts/sync-shared-references.sh` and sync owners.
3. Add the 3-ways-to-improve-core step and own-tools/honest-limits reads to
   `libra-idea-refine/SKILL.md`.
4. Add honest-limits and own-tools reads to `libra-frontend-ui-engineering` and
   `libra-build`.

<a id="task-3"></a>
### Task 3: Add polish, open door and the build close loop

**Interfaces:** Consumes: `libra-incremental-implementation`,
`libra-bootstrap-project`, `libra-build`. Produces: polish step and reference,
README step and handoff reference, and the end-of-task list plus question.

1. Write `skills/libra-incremental-implementation/references/polish.md` and add
   the polish step to its `SKILL.md`.
2. Write `skills/libra-bootstrap-project/references/handoff.md`, add the README
   step and update `## Write`.
3. Add the own-tools proposal, close-loop list plus state question before Pass
   to `libra-build/SKILL.md`.

<a id="task-4"></a>
### Task 4: Pin rules, update records and close

**Interfaces:** Consumes: tasks 1-3. Produces: contract anchors, reference
layer entries, eval cases, docs, changelog, 30-skill descriptions and the
closed feature record.

1. Extend `evals/run.sh` with anchors and reference-layer entries; add the new
   eval cases to the owner skills.
2. Update `README.md`, `CHANGELOG.md`, `docs/PROJECT.md`, `package.json` and
   plugin manifests to 30 skills and the new behavior.
3. Mark the feature done, delete the task file and link the spec, plan and ADR.
4. Run `bash scripts/test.sh` and `bash evals/skills/run.sh --inventory`.
