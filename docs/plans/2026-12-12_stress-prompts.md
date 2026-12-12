---
title: Four stress prompts with an interview gate
updated: 2026-12-12
spec: ../specs/stress-prompts.md
---
# Four stress prompts with an interview gate

## Goal
Four high-leverage prompts route to the skill that owns the work, and each skill
asks before it edits: performance needs a baseline, a bulk deletion needs a
scope, a property sweep needs an oracle, and an invariant sweep needs a domain
and a proof system.

## Architecture
The prompt is a description trigger, so it lives in exactly one skill's
`description`. The gate lives in that skill's `## When to use` and `## Steps`;
it names `libra-interview-me`, which writes nothing and hands back a four-line
summary. Routing tests pin one owner per phrase, and the live routing eval
proves a model finds that owner. The four new per-skill cases test the gate.

## Tech Stack
Markdown skills, Bash routing fixtures, the existing `evals/run.sh` contract
checks, and the manual per-skill eval harness.

## Spec
[the spec](../specs/stress-prompts.md)

## Global Constraints
- No new skill; the set stays 27.
- Each prompt appears in one description; no second skill answers the same words.
- A gate names `libra-interview-me`; a gate that only says "ask" is not enough.
- The contract suite owns the written rule; the live evals own the model run.
- The `0.4.0` plan is untouched.

## Review Focus
- A prompt is added to two descriptions and the router has two owners: the
  routing test must fail.
- A gate is softened to a conditional and an agent edits before asking: the
  contract check and the eval case must fail.
- `libra-start` steals a request that names a problem but not the change:
  `r4` is the live guard.
- The live pass is claimed from one run: the README requires three consecutive
  runs.

## File Structure
- `docs/specs/stress-prompts.md` — this feature's contract.
- `docs/plans/2026-12-12_stress-prompts.md` — this plan.
- `docs/tasks/stress-prompts.md` — the task entry and status; deleted when the
  feature ships.
- `skills/libra-root-cause/SKILL.md`, `skills/libra-simplify-change/SKILL.md`,
  `skills/libra-test-driven-development/SKILL.md`,
  `skills/libra-doubt-driven-development/SKILL.md` — the four prompts and gates.
- `skills/libra-start/SKILL.md`, `skills/libra-interview-me/SKILL.md` — the
  routing split.
- `skills/libra-start/references/routing.md` — the same split in the table.
- `scripts/test-routing.sh`, `evals/routing/cases.tsv` — the deterministic
  routes and the live cases.
- `evals/run.sh`, `evals/skills/*/evals.json` — the contract checks and the
  per-skill cases.
- `evals/README.md`, `docs/PROJECT.md` — the live record and the state.

<a id="task-1"></a>
### Task 1: Add the four prompts and their gates

**Interfaces:** Consumes: the four existing skills and `libra-interview-me`.
Produces: one description trigger and one interview gate per skill.

1. Add the exact prompt to each of the four descriptions.
2. Add the gate to `## When to use` and the steps: root-cause asks for the
   baseline, simplify always interviews before a bulk deletion, TDD asks for the
   invariant and oracle, doubt asks for the domain and proof system.
3. Split `libra-start` from `libra-interview-me`: a concrete target goes to
   start, a problem without the change goes to interview.
4. Run `bash scripts/check.sh`; every skill stays within the 80-line contract.

<a id="task-2"></a>
### Task 2: Pin the routes and the gates

**Interfaces:** Consumes: the four descriptions and the four gates. Produces:
one route per prompt and one contract check per gate.

1. Add `r22`-`r25` to `evals/routing/cases.tsv`.
2. Add one `route` line per prompt to `scripts/test-routing.sh`.
3. Add a contract check for each of the four gates to `evals/run.sh`; the
   simplify, TDD and doubt gates use `has_unconditional`.
4. Add one case per skill to `evals/skills/*/evals.json`.
5. Run `bash scripts/test-routing.sh` and `bash evals/run.sh`.

<a id="task-3"></a>
### Task 3: Prove it live and record it

**Interfaces:** Consumes: the routes and the four eval cases. Produces: three
routing runs, three runs per stress case, and the recorded result.

1. Run the 25-request routing eval in three fresh sandboxes.
2. Run each of the four stress cases in three fresh sandboxes.
3. Fix any run that edits before asking; rerun that case three times.
4. Record the results in `evals/README.md` and update `docs/PROJECT.md`.
5. Run `bash scripts/test.sh` on the final commit.
