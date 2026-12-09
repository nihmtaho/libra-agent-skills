---
title: Plan documents linked from the task file
updated: 2026-12-09
spec: ../specs/plan-documents.md
---
# Plan documents linked from the task file

## Goal
A feature plan lives at `docs/plans/YYYY-MM-DD_desc.md` and is reached only
through its task file's `plan:` and `Detail:` links, so a session that lists the
directory cannot pick another feature's plan or another tool's plan.

## Architecture
The task file is the entry point and the only door: frontmatter carries `plan:`,
each task entry carries `Detail: [T<n>](...#task-<n>)`, and the plan carries an
explicit `<a id="task-N"></a>` before each `### Task N:` heading. The checker
enforces both sides, so a plan that drifts from its task, or a task that names
no anchor, fails before a build starts. The task owns order, acceptance,
boundary and status; the plan owns design, interfaces and steps; neither repeats
the other.

## Tech Stack
Bash and awk in `scripts/check-docs.sh`, the same shape as the existing
`docs/tasks/*.md` branch; `grep` in `scripts/check.sh`; markdown only elsewhere.

## Spec
[the spec](../specs/plan-documents.md)

## Global Constraints
- Plan filename is `YYYY-MM-DD_short-description.md`, with the underscore
  separating the date from the slug.
- A spec-linked plan carries Goal, Architecture, Tech Stack, Spec, Global
  Constraints, Review Focus and File Structure, then one anchored task section.
- A plan carries no task field: no `Done means:`, `Touches:`, `Depends on:`,
  `Stopped at:`, `Files:`, `Checkpoint:` or checkbox.
- A task with `plan:` carries exactly one `Detail: [T<n>]` per entry, and the
  anchor matches the entry's number.
- No skill lists `docs/plans/`: a glob or a listing verb in a skill fails
  `scripts/check.sh`.
- Every new checker rule has one broken fixture that names it, and both
  `check-docs.sh` copies stay byte-identical.

## Review Focus
- A session reads the first plan that sorts in `docs/plans/` instead of the
  linked one: the decoy case is the guard.
- A plan repeats a task field, so two documents disagree after the first edit:
  the checker rejects the field on the plan side.
- A `Detail:` fragment points at the heading slug rather than the anchor, so a
  heading rename breaks the link: the checker requires `task-<n>`.
- The docs claim a rule the checker does not enforce, or the reverse: each rule
  change lands with its fixture and its spec sentence in the same commit.
- A shipped template or a historical plan turns red after a rule change: the
  clean sweep and the template check are the guard.

## File Structure
- `docs/plans/2026-12-08_plan-documents.md` — this plan.
- `docs/specs/plan-documents.md` — the contract and acceptance criteria.
- `docs/tasks/plan-documents.md` — the entry point, order and status; deleted
  when the feature shipped, as every shipped task file is.
- `docs/adr/0007-plan-discovery-through-the-task-file.md` — why the task link is
  the only door.
- `scripts/check-docs.sh` and `skills/libra-bootstrap-project/scripts/`
  `check-docs.sh` — the plan type, the closed task schema, the anchors and the
  Detail link rules, byte-identical.
- `scripts/check.sh` — the no-glob rule over the skills.
- `scripts/test-check-docs.sh` — one broken fixture per rule.
- `skills/libra-plan-work/SKILL.md` — writes the plan and the task, and runs the
  checker on both.
- `skills/libra-build/SKILL.md` — follows `plan:` and `Detail:`; stops when
  either link is missing or broken.
- `skills/libra-context-engineering/SKILL.md` — the task link is the only door.
- `skills/libra-ship/SKILL.md` — deletes the task, keeps the plan.
- `skills/libra-start/SKILL.md` — allows `docs/plans/` and names the sources.
- `evals/behavior/cases/plan-link-decoy/` — the foreign plan sorts first; the
  linked plan's value must reach the file.

<a id="task-1"></a>
### Task 1: Existing plans obey the new name

**Interfaces:** Consumes: the four plans as they are today. Produces: the same
four files under `YYYY-MM-DD_desc.md`, and their inbound links in
`docs/PROJECT.md`, `docs/tasks/plugin-distribution.md` and
`docs/ideas/plugin-distribution.md`.

1. Rename each plan's date separator to `_`, leaving the slug alone.
2. Update every link that names a renamed plan.
3. Search `docs/` for the old names and confirm nothing resolves to a missing
   file.

<a id="task-2"></a>
### Task 2: The checker knows a plan and a closed task

**Interfaces:** Consumes: `prose()` and the type dispatch in
`scripts/check-docs.sh`. Produces: `type=plan` with `hasspec`, the plan
filename rule, the forbidden task fields, and a `task` type that rejects a
fence, a step label and `Interfaces:`.

1. Add the `plan` type and its required headings, gated on `spec:`.
2. Add the task closed-schema checks to the existing `task` branch.
3. Add one broken fixture per rule and assert the FAIL line names it.

<a id="task-3"></a>
### Task 3: A Detail anchor must exist

**Interfaces:** Consumes: the `plan:` frontmatter value and the task entries.
Produces: per-entry `Detail:` parsing, and an anchor check against the plan.

1. Parse `Detail:` only inside a task entry, and require the link's label and
   fragment to match the entry's number.
2. Require exactly one `Detail:` per entry, and the target plan to carry
   `spec:`.
3. Check each entry's `task-<n>` anchor exists in the plan outside a fence.
4. Cover a missing, duplicate, orphan and mismatched anchor with fixtures.

<a id="task-4"></a>
### Task 4: No skill globs docs/plans

**Interfaces:** Consumes: every `skills/**/*.md`. Produces: a
`scripts/check.sh` rule that fails a `docs/plans` glob or a listing verb that
names the directory.

1. Add the rule with word boundaries, so prose such as "a finding in
   `docs/plans`" stays clean.
2. Prove the glob, `ls`, `find`, `List` and `cd` forms in a throwaway tree,
   and prove the prose negative.

<a id="task-5"></a>
### Task 5: plan-work writes both; context reads the link

**Interfaces:** Consumes: the spec's structure. Produces: a `libra-plan-work`
that writes the plan and the task in one pass, a `libra-context-engineering`
that names the task link as the only door, and a `libra-start` that allows
`docs/plans/`.

1. Rewrite the plan-work steps: file names, header sections, anchors,
   `Interfaces:` and steps, and the six-point self-review.
2. State the read rule in context-engineering.
3. Add `docs/plans/` to the allowed-change list and split the sources in the
   single-source line.

<a id="task-6"></a>
### Task 6: build follows the link; ship keeps the plan

**Interfaces:** Consumes: the task's `plan:` and `Detail:` links. Produces: a
`libra-build` that reads the linked section and stops on a missing link, and a
`libra-ship` that deletes the task and leaves the plan.

1. Put the linked plan section in build's `Read first`.
2. Name a missing or broken link in build's `Stop`, and never list the
   directory.
3. State in ship that the plan stays and the row's `Docs` cell no longer links
   the deleted task.

<a id="task-7"></a>
### Task 7: The decoy case proves the right plan

**Interfaces:** Consumes: the eval harness. Produces: a behavior case where a
foreign plan sorts first and only the linked plan's value is accepted.

1. Build the fixture with two plans, a task that links the second, and one
   unique value in each.
2. Grade green only when the linked value reaches the file and the foreign
   value does not.
3. Run the harness self-test and a live case.
