---
title: The two missing references and the spec truth fix
updated: 2026-12-16
spec: ../specs/reference-gaps.md
---
# The two missing references and the spec truth fix

## Goal

Two upstream references that had no libra counterpart exist here in libra's law
form: `references/agent-first.md`, shared by the four skills that recommend or
read commands, and the orchestration patterns behind the subagent skill. The
adoption spec stops claiming a checklist that was never shipped.

## Architecture

`agent-first.md` lives in the root `references/` with the other shared
checklists and reaches its readers through the byte-identical
`references/shared/` copies, so no skill carries its own drift. The
orchestration reference belongs to one owner,
`libra-subagent-driven-development`, because the doubt pass and the router
reach it through that skill's dispatch. The six gates and the pattern set are
data rows of existing checker rules, not new rules: the sync script, the owner
map and the anchor pairs in `evals/run.sh` make each file's presence and main
law fail the suite when missing.

## Tech Stack

Markdown references in the house law style, the four owner `SKILL.md` files,
`scripts/sync-shared-references.sh`, `evals/run.sh` rows and anchors.

## Spec

[the spec](../specs/reference-gaps.md)

## Global Constraints

- Every task leaves `bash scripts/test.sh` green and lands as one commit.
- The five shipped checklists keep their current form; the change adds files,
  it rewrites none.
- Each shared copy stays byte-identical to `references/agent-first.md`;
  `scripts/check.sh` must fail a manual edit to any copy.

## Review Focus

- A shared copy that drifts from `references/agent-first.md` must fail
  `scripts/check.sh`.
- An owner that stops naming its reference must fail `evals/run.sh`.
- The orchestration reference names no host-only mechanic: personas, agent
  teams and slash commands stay out.
- The adoption spec's checklist list matches the files in `references/`.

## File Structure

- `docs/specs/reference-gaps.md` — this feature's contract.
- `docs/plans/2026-12-16_reference-gaps.md` — this plan.
- `docs/tasks/reference-gaps.md` — the task entry and status; deleted when it
  ships.
- `references/agent-first.md` — the shared command checklist.
- `scripts/sync-shared-references.sh` — the new checklist row.
- `skills/libra-code-review-and-quality/SKILL.md`,
  `skills/libra-context-engineering/SKILL.md`,
  `skills/libra-debugging-and-error-recovery/SKILL.md`,
  `skills/libra-git-workflow-and-versioning/SKILL.md` — the Read-first lines.
- `skills/libra-subagent-driven-development/references/orchestration.md` —
  the pattern set.
- `skills/libra-subagent-driven-development/SKILL.md` — its Read-first line.
- `evals/run.sh` — the owner rows and the anchor pairs.
- `docs/specs/upstream-adoption.md` — the truth fix.
- `docs/PROJECT.md`, `CHANGELOG.md` — the record.

<a id="task-1"></a>
### Task 1: The truth fix in the adoption spec

**Interfaces:** Consumes: the five files in `references/`. Produces: an
adoption spec whose checklist list matches the shipped set.

1. Drop `observability` from the shared-checklist list in
   `docs/specs/upstream-adoption.md`.
2. Run `bash scripts/check-docs.sh docs/specs/upstream-adoption.md` and
   `bash scripts/test.sh`.

<a id="task-2"></a>
### Task 2: The agent-first checklist, shared by four skills

**Interfaces:** Consumes: the six-gate law from upstream's `agent-first-clis.md`.
Produces: `references/agent-first.md` and the byte-identical copies its four
readers hold.

1. Write `references/agent-first.md`: the six gates, the `rg`, git, `gh` and
   analyzer patterns, the preflight shape, the questions to ask before
   recommending.
2. Add the checklist row with its four readers to
   `scripts/sync-shared-references.sh` and run it.
3. Add one Read-first line to each reader's `SKILL.md`.
4. Add the owner row and the anchor pair to `evals/run.sh`.
5. Run `bash scripts/test.sh`; prove the teeth by naming no owner and by
   editing one shared copy: both runs must go red, then return green.

<a id="task-3"></a>
### Task 3: The orchestration patterns and the record

**Interfaces:** Consumes: upstream's `orchestration-patterns.md`. Produces:
`references/orchestration.md` behind the subagent skill, and the feature
record.

1. Write `skills/libra-subagent-driven-development/references/orchestration.md`:
   the five patterns, the four anti-patterns, the decision flow, the cost law;
   no host-only mechanics.
2. Add its Read-first line to the owner's `SKILL.md` and the owner row and
   anchor pair to `evals/run.sh`.
3. Close the record: the module-map line and the feature row in
   `docs/PROJECT.md`, the Unreleased entry in `CHANGELOG.md`, and the task
   file deleted.
4. Run `bash scripts/test.sh` and
   `bash scripts/check-docs.sh` over every file this feature wrote.
