---
title: Upstream adoption
updated: 2026-12-16
spec: ../specs/upstream-adoption.md
plan: ../plans/2026-12-16_upstream-adoption.md
---
# Upstream adoption

Stopped at: T7 done; feature ready for fresh review and ship

## Checkpoint — after T1
`bash scripts/test.sh` exits 0 with the six green lines, and a `SKILL.md` over 80 lines passes
while one with a 25-line inline table fails.

- [x] **T1 — Free the prose, bound the tables, add shared references**
      Done means: `bash scripts/test.sh` exits 0 with the six green lines
      Touches: `scripts/check.sh`, `scripts/sync-shared-references.sh`, `references/`,
      `docs/CONSTRAINTS.md`, `docs/PROJECT.md`
      Detail: [T1](../plans/2026-12-16_upstream-adoption.md#task-1)
- [x] **T2 — Rename and merge the corridor skills**
      Done means: `bash scripts/test.sh` exits 0 with the six green lines over 29 skills
      Touches: `skills/`, `evals/skills/`, `skills/libra-start/references/routing.md`, `adapters/`,
      `lib/skills.mjs`, `package.json`, `.claude-plugin/marketplace.json`, `scripts/test-plugins.sh`,
      `README.md`
      Depends on: T1
      Detail: [T2](../plans/2026-12-16_upstream-adoption.md#task-2)
- [x] **T3 — One review skill, one gate skill**
      Done means: `bash scripts/test.sh` exits 0 with the six green lines over 29 skills
      Touches: `skills/libra-code-review-and-quality/`, `skills/libra-pr-review/`, `evals/`,
      `skills/libra-start/references/routing.md`, the registries
      Depends on: T2
      Detail: [T3](../plans/2026-12-16_upstream-adoption.md#task-3)
- [x] **T4 — Routing truth: the beyond-the-set rows and negative cases**
      Done means: `bash scripts/test-routing.sh` exits 0 with positive and negative cases
      Touches: `skills/libra-start/references/routing.md`, `evals/routing/cases.tsv`,
      `scripts/test-routing.sh`, `evals/self-test.sh`, `README.md`
      Depends on: T3
      Detail: [T4](../plans/2026-12-16_upstream-adoption.md#task-4)
- [x] **T5 — Measurement: the delta runner and regrade**
      Done means: `bash evals/impact/run.sh` prints a delta and a recorded case regrades without
      a second executor run
      Touches: `evals/impact/`, `evals/skills/run.sh`, `evals/self-test.sh`
      Depends on: T4
      Detail: [T5](../plans/2026-12-16_upstream-adoption.md#task-5)
- [x] **T6 — The upstream laws, one to three lines each**
      Done means: `bash evals/run.sh` exits 0 with the new assertions
      Touches: the eleven skills that take a law, `evals/run.sh`
      Depends on: T3
      Detail: [T6](../plans/2026-12-16_upstream-adoption.md#task-6)
- [x] **T7 — The reference layer and the record**
      Done means: `bash scripts/test.sh` exits 0 and `bash evals/skills/run.sh --inventory` builds
      every sandbox
      Touches: the sixteen reference files, `references/`, the templates, `CHANGELOG.md`,
      `docs/PROJECT.md`
      Depends on: T6
      Detail: [T7](../plans/2026-12-16_upstream-adoption.md#task-7)
