---
title: Four stress prompts with an interview gate
updated: 2026-12-12
spec: ../specs/stress-prompts.md
plan: ../plans/2026-12-12_stress-prompts.md
---
# Four stress prompts with an interview gate

Stopped at: done 2026-12-12.

## Checkpoint — after T1
`bash scripts/check.sh` passes and `bash scripts/test-routing.sh` still passes.

- [x] **T1 — the four prompts and their gates**
      Done means: each prompt is in exactly one description, each skill names
      `libra-interview-me` before an edit, and `bash scripts/check.sh` passes.
      Touches: `skills/libra-root-cause/SKILL.md`,
      `skills/libra-simplify-change/SKILL.md`,
      `skills/libra-test-driven-development/SKILL.md`,
      `skills/libra-doubt-driven-development/SKILL.md`,
      `skills/libra-start/SKILL.md`,
      `skills/libra-interview-me/SKILL.md`
      Detail: [T1](../plans/2026-12-12_stress-prompts.md#task-1)

      Done 2026-12-12: the live stress runs asked question zero and wrote no
      code; one first-pass simplify run deleted `src/wrappers.sh`, so the gate
      became unconditional and three reruns passed.

- [x] **T2 — the routes and the contract checks**
      Done means: `r22`-`r25` exist, `bash scripts/test-routing.sh` passes, and
      `bash evals/run.sh` pins all four gates.
      Touches: `scripts/test-routing.sh`, `evals/routing/cases.tsv`,
      `evals/run.sh`, `evals/skills/libra-root-cause/evals.json`,
      `evals/skills/libra-simplify-change/evals.json`,
      `evals/skills/libra-test-driven-development/evals.json`,
      `evals/skills/libra-doubt-driven-development/evals.json`
      Depends on: T1
      Detail: [T2](../plans/2026-12-12_stress-prompts.md#task-2)

      Done 2026-12-12: `bash scripts/test-routing.sh`, `bash evals/run.sh` and
      `bash evals/skills/run.sh --inventory` pass.

- [x] **T3 — the live evidence and the state**
      Done means: three live routing runs match 25 of 25, each stress case
      passes three times, `evals/README.md` records the result, and
      `bash scripts/test.sh` exits 0 with six green lines.
      Touches: `evals/README.md`, `docs/PROJECT.md`
      Depends on: T2
      Detail: [T3](../plans/2026-12-12_stress-prompts.md#task-3)

      Done 2026-12-12: routing 3 of 3; stress cases 3 of 3 each; full suite green.

## Checkpoint — after T3
`bash scripts/test.sh` exits 0 with six green lines.
