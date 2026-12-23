---
title: Product craft feedback loops
updated: 2026-12-20
---
# Product craft feedback loops

## Problem

The set enforces engineering discipline but has no place for visual taste,
reference matching, live numeric tuning, prototype passes or the human's
corrections. Visual work stalls when the design source is only an image, and a
correction that repeats every session is never written down as a rule.

## Use cases

1. A frontend task starts from a screenshot or link: the agent builds, captures
   the result, compares it side by side with the reference, lists every
   difference, fixes them and repeats until it matches or names what it cannot.
2. A number that changes how the result feels is wrong: the human opens a
   hidden tweak panel with F5, changes it live, and Save writes the chosen value
   back into one place in the code.
3. The human says a result is wrong: the reply first writes what they wanted
   versus what was built, fixes it, and saves the correction as one checkable
   lesson line in `AGENTS.md` or a taste line in `docs/PROJECT.md`.
4. A working slice can be tried: the agent asks one concrete feedback question,
   and the answer becomes the next slice or a recorded lesson.
5. After the interview, five rough prototypes of an idea are built in parallel
   when they do not depend on each other; the human picks one and the choice is
   recorded in `docs/ideas/`.
6. A new project's `docs/PROJECT.md` carries a `## Taste & glossary` section,
   filled only from what the human said and updated when they react.

## Structure

- `skills/libra-frontend-ui-engineering/references/match-reference.md` and
  `tweak-panel.md` — the two craft loops, named from the skill's `Read first`
  and `Steps`.
- `skills/libra-failure-guardrails/SKILL.md` — wanted-versus-built write-back
  for a miss and the lesson rule; `## Write` gains `AGENTS.md` and the taste
  section of `docs/PROJECT.md`.
- `skills/libra-bootstrap-project/templates/project.md`, `SKILL.md`,
  `references/old-repo.md` and `references/agents-md.md` — the
  `## Taste & glossary` section and the lesson and miss rules in the
  `AGENTS.md` template.
- `skills/libra-build/SKILL.md` and
  `skills/libra-incremental-implementation/SKILL.md` — one concrete feedback
  question after a working version or slice.
- `references/prototypes.md` — the shared prototype pass, copied byte-identically
  into `libra-idea-refine` and `libra-subagent-driven-development` by
  `scripts/sync-shared-references.sh`; each skill names its copy.
- `evals/run.sh` and `evals/skills/*/evals.json` — anchored contract rules and
  eval cases for the new behavior.
- `docs/PROJECT.md`, `CHANGELOG.md`, `README.md` and
  `docs/adr/0017-craft-loops-in-existing-skills.md` — the feature record.

## Code style

- Skill prose keeps the existing shape: short declarative sentences, one
  checkable rule per sentence, and the five fixed headings.
- Shared content lives once in root `references/` and is copied into each
  owner's `references/shared/`; harness-specific details stay out of skills.
- References use one H1 and `##` sections, matching the existing references.

## Test plan

- `bash scripts/test.sh` — exit 0 with the seven pass lines.
- `bash evals/run.sh` — anchored rules for match-reference, tweak-panel,
  prototypes, lessons, misses and feedback questions; the mutation self-test
  still goes red.
- `bash scripts/check-docs.sh <file>` on the spec, plan, task, ADR, template and
  `docs/PROJECT.md` — silent and exit 0.

## Acceptance criteria

- [ ] `libra-frontend-ui-engineering` names `match-reference.md` and
      `tweak-panel.md`; the references state the exact-reference target, the
      side-by-side compare-and-fix loop, live numbers, the hidden F5 panel and
      Save writing values back into the code.
- [ ] `templates/project.md` and `libra-bootstrap-project` document
      `## Taste & glossary`, and this repo's `docs/PROJECT.md` carries the
      section.
- [ ] `libra-failure-guardrails` writes wanted versus built first and saves a
      correction as one checkable lesson line in `AGENTS.md` or a taste line in
      `docs/PROJECT.md`; the `AGENTS.md` template states both the lesson and
      miss rules.
- [ ] `libra-build` and `libra-incremental-implementation` ask one concrete
      feedback question after a working version or slice.
- [ ] `references/prototypes.md` is byte-identical in the two owning skills'
      `references/shared/`, both skills name it, and both state five rough
      prototypes, isolated work, parallel only when independent, and the human
      picking one.
- [ ] `bash scripts/test.sh` exits 0 with the seven pass lines.

## Out of scope

- No new skill: the craft loops belong to existing owners (ADR-0017).
- No screenshot or browser automation command is shipped; the reference uses
  the project's own command and says what to do when none exists.
- No separate `bible.md` or second state file (ADR-0017).
- No persisted user preferences beyond the repository's markdown files.
