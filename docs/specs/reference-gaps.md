---
title: reference-gaps
updated: 2026-12-16
---
# reference-gaps

## Problem
The upstream adoption condensed the shared checklists into laws but left two
upstream references with no libra counterpart: `agent-first-clis.md`, the six
gates a recommended command must pass, and `orchestration-patterns.md`, the
endorsed patterns and the anti-patterns for running work in fresh contexts.
Every libra skill recommends a command, and two skills dispatch fresh contexts,
so both laws are load-bearing here. The adoption spec also still names
observability among the adopted shared checklists, but `references/` holds five
files and observability was never shipped.

## Use cases
1. A step recommends or changes a CLI call; the reading skill opens
   `references/agent-first.md`, and the six gates decide default versus
   optional with a fallback, including the preflight.
2. A diff adds a command whose output another tool consumes;
   `libra-code-review-and-quality` names `references/shared/agent-first.md` and
   checks the stable-form and exit laws.
3. A request needs more than one fresh context;
   `libra-subagent-driven-development` reads `references/orchestration.md`,
   picks its pattern from the decision flow, and refuses the anti-patterns.
4. A reader counts the shared checklists the adoption spec claims and finds
   exactly the five files in `references/`.

## Structure
- `references/agent-first.md` — the six gates, the `rg`, git, `gh` and
  analyzer patterns, the preflight shape, the questions to ask before
  recommending; read by `libra-code-review-and-quality`,
  `libra-context-engineering`, `libra-debugging-and-error-recovery` and
  `libra-git-workflow-and-versioning` through
  `scripts/sync-shared-references.sh`.
- `skills/libra-subagent-driven-development/references/orchestration.md` —
  the five patterns, the four anti-patterns and the decision flow, in libra's
  terms; upstream's host-only mechanics (personas, agent teams, slash
  commands) stay out.
- `scripts/sync-shared-references.sh` — one new checklist row and its four
  readers.
- `evals/run.sh` — two owner rows and two anchor pairs.
- `docs/specs/upstream-adoption.md` — the shared-checklist list drops
  `observability`; the routing table already sends that domain to the
  upstream skill.
- `docs/PROJECT.md`, `CHANGELOG.md` — the module-map line, the feature row
  and the Unreleased entry.

## Code style
Imitate `references/performance.md` for the shared checklist and
`skills/libra-constraint-driven-development/references/floor-guard.md` for the
per-skill reference: laws, one rule per line, English, no host tokens.
Upstream's teaching apparatus (checkboxes, review dates, host mechanics) stays
out.

## Test plan
- `bash scripts/sync-shared-references.sh` then `bash scripts/check.sh` —
  the four copies are byte-identical.
- `bash evals/run.sh` — the owner rows and the anchor pairs pass.
- failure path: an owner `SKILL.md` that does not name its reference, a
  drifted shared copy, or a missing anchor each turn the suite red.
- `bash scripts/test.sh` — exit 0, seven pass lines.

## Acceptance criteria
- [ ] `references/agent-first.md` exists, the four owners name it in
      `## Read first`, and `scripts/sync-shared-references.sh --check` passes.
- [ ] `skills/libra-subagent-driven-development/references/orchestration.md`
      exists and its owner names it.
- [ ] `docs/specs/upstream-adoption.md` lists exactly the five shipped
      checklists.
- [ ] `bash scripts/test.sh` exits 0 with the seven pass lines.

## Out of scope
- No new skill and no routing change: the seven out-of-set domains keep their
  upstream route; the two references sit behind skills this set already ships.
- No depth port of `hardening-patterns.md` or `optimization-patterns.md`:
  `security.md` and `performance.md` keep their law form, and the domain depth
  stays with the upstream skills the routing table names.
- No style change to the existing five checklists: checkboxes, review dates
  and cross-links are separate decisions, each with an ADR when taken.
