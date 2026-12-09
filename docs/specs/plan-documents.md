---
title: Feature plans linked from the task file
updated: 2026-12-09
---
# Feature plans linked from the task file

## Problem
The set writes a spec and a task checklist, but no implementation plan: the exact
files, interfaces, test code and step order have nowhere to live except the
checklist, so a build task guesses or the plan is written ad hoc. Adding plan
documents to `docs/plans/` creates the second half of the problem: several plans
— other features, other tools — share the directory, and a fresh session that
lists it reads the wrong one. The human reports that misread; the field test's
wrong `project-status` runs show the same shape, a session trusting a file it
found instead of the one the state links. Discovery is decided in
[ADR-0007](../adr/0007-plan-discovery-through-the-task-file.md).

## Use cases
1. `libra-plan-work` after an approved spec: writes the plan at
   `docs/plans/YYYY-MM-DD_short-description.md` and the task file at
   `docs/tasks/<feature>.md`, links each task to its anchor, sets the feature row
   `in progress`, and runs the six-point self-review.
2. `libra-build` with a ready task: reads the task file, follows `plan:` to the
   plan and `Detail:` to the task's anchor, implements from that section, and
   never lists `docs/plans/`.
3. A fresh session or `libra-ship` where `docs/plans/` holds several plans,
   including another tool's: resolves the feature's plan only through the task
   link; a missing or broken link stops and names `libra-plan-work`; ship deletes
   the task file and keeps the plan as history.

## Structure
- `docs/plans/YYYY-MM-DD_short-description.md` — new document type owned by
  `libra-plan-work`. Header: Goal, Architecture, Tech Stack, `Spec:` link,
  Global Constraints, Review Focus; then File Structure; then one
  `### Task N: <name>` per task, immediately preceded by
  `<a id="task-N"></a>`, carrying
  `Interfaces:` (Consumes/Produces) and numbered steps. It carries no task
  field — `Done means:`, `Touches:`, `Depends on:`, `Stopped at:`, `Files:`,
  `Checkpoint:` — no `## Checkpoint`, and no `- [ ]`, whatever wrapper carries
  it.
- `docs/tasks/<feature>.md` — stays the entry point and status file. Frontmatter
  gains `plan:`; each task entry gains
  `Detail: [T<n>](../plans/<date>_<slug>.md#task-<n>)`.
  `Done means:`, `Touches:`, `Depends on:` and the checkbox stay. The type is a
  closed schema: frontmatter, task entries, `Stopped at:`, `## Checkpoint`; a
  fence or a step label fails.
- `skills/libra-plan-work/SKILL.md` — writes both files in one pass, generates
  anchors from the task headings, and names the self-review; the 80-line limit
  means replacing words, not adding lines.
- `skills/libra-build/SKILL.md` — Read first follows `plan:` and `Detail:`;
  Stop when the link is missing or broken; never lists `docs/plans/`.
- `skills/libra-context-engineering/SKILL.md` — the read rule: the task link is
  the only door; a directory listing is not a source.
- `skills/libra-ship/SKILL.md` — deletes the task file, leaves the plan; the
  plan names the task file as text, so no link dangles.
- `skills/libra-start/SKILL.md` — the allowed-change list gains `docs/plans/`;
  the routing line is unchanged.
- `scripts/check-docs.sh` and the byte-identical copy in
  `skills/libra-bootstrap-project/scripts/` — new plan type and strict task
  schema; forbidden fields; a `Detail:` fragment must match exactly one
  `<a id>`; the two copies stay identical.
- `scripts/test-check-docs.sh` — one broken fixture per new rule; the FAIL line
  names it.
- `evals/self-test.sh` — the existing mutations stay green; the new checker
  rules are proven by the `test-check-docs.sh` fixtures, one broken document per
  rule.
- `evals/behavior/` — decoy case: a foreign plan sorts first in `docs/plans/`,
  the linked plan second; the grader requires the linked plan's unique value and
  rejects the foreign one's.
- `scripts/check.sh` — no-glob rule over `skills/`: a `docs/plans` glob, or a
  listing verb (`ls`, `list`, `find`, `glob`, `cd`) directly before the
  directory, fails, even in a sentence that forbids the listing and whether the
  directory is bare or written as a code span. A concrete path, and a mention
  with no verb before it, stay allowed, because the read rule has to name the
  directory it forbids.
- `docs/plans/2026-11-15-libra-agent-skills-plan.md`,
  `2026-11-15-next-phases-plan.md`, `2026-11-21-field-test.md` and
  `2026-11-25-plugin-distribution.md` — rename the date separator to `_`;
  update the links in `docs/PROJECT.md`, `docs/tasks/plugin-distribution.md`
  and `docs/ideas/plugin-distribution.md`; content unchanged apart from a
  plan's own path reference. The next-phases plan is another tool's and
  unlinked — the decoy shape this rule rejects.
- `docs/PROJECT.md` — the feature row, the plan row in the module map, and the
  ADR line.

## Code style
- `scripts/check-docs.sh`: bash and awk, one `report(n, rule)` per rule,
  `FAIL <path>:<line>: <rule>`, dispatch by path; imitate the existing
  `docs/tasks/*.md` branch.
- Skill prose: short declarative sentences, a command where one exists; imitate
  `skills/libra-plan-work/SKILL.md`.
- Markdown: the repository's rules; the only raw HTML is
  `<a id="task-N"></a>`, which the checker does not forbid.

## Test plan
- `bash scripts/test.sh` — six green lines: contract, fixtures, routing, evals,
  plugin, install.
- `bash scripts/test-check-docs.sh` — `fixtures passed`, one named FAIL per new
  rule.
- `bash evals/self-test.sh` — the existing mutations still turn the suite red;
  the new rules are proven in `test-check-docs.sh`.
- The decoy behavior case — the grader's self-test passes; the linked value
  reaches the code, the foreign value does not.
- Failure path: a plan with `Touches:`, a task with a fence, `Step` or
  `Interfaces:`, a `Detail:` that is outside a task, has no link or points at
  no anchor, a skill containing `docs/plans/*`, and a `plan:` pointing at a
  missing file must each fail a named check.

## Risk and assumption
- Biggest risk: a skill still lists `docs/plans/` at runtime despite the
  wording. The static check and the decoy case are the cheap proof. Assumption:
  `libra-plan-work` writes the task file and the plan together, so a plan that
  matters has a task; a plan without one is history and unreachable by design.
- Semantic prose duplication is not machine-checkable; the self-review and
  change-review checklist is the layer.

## Acceptance criteria
- [x] `bash scripts/test-check-docs.sh` exits 0 and prints `fixtures passed`;
      each new rule has a fixture whose FAIL line names it.
- [x] A plan containing `- [ ]`, `Done means:`, `Touches:` or `Depends on:`
      fails; a task containing a fenced block or `Step` fails.
- [x] `Detail: ...#task-2` with no `<a id="task-2">` fails; a duplicate or
      orphan anchor fails.
- [x] A skill containing `docs/plans/*`, `ls docs/plans`, `find docs/plans` or
      `glob` fails `bash scripts/check.sh`.
- [x] The decoy case resolves the linked plan: its unique value reaches the
      code, the foreign plan's value does not, and the grader's self-test
      passes.
- [x] `libra-build` stops and names `libra-plan-work` when the task's `plan:`
      is missing or the link is broken; it never lists `docs/plans/`.
- [x] All four existing plans are renamed to `YYYY-MM-DD_desc.md`, every link
      resolves, and their content is unchanged apart from a plan's own path
      reference.
- [x] `bash scripts/test.sh` exits 0 with six green lines.
- [x] `bash scripts/check-docs.sh docs/specs/plan-documents.md` exits 0.

## Out of scope
- Retrofitting the five historical task files and four historical plans: they
  have no feature plan and no `plan:`, so grandfathering keeps history
  unchanged.
- Generating the task file from the plan: rejected in the interview; the task
  file owns status and acceptance, and generation would reverse that.
- Changes to `libra-project-status`, `libra-incremental-implementation`,
  `libra-test-driven-development`, `libra-root-cause`,
  `libra-subagent-driven-development` and `libra-handling-untrusted-content`:
  they keep reading the task file. The last one's allowed-change list is a
  one-line follow-up.
- A plan renderer, HTML export, or a second plan template.

## Open questions
- None.
