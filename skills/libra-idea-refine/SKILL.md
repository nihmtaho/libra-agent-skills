---
name: libra-idea-refine
description: Widen a settled problem into 5 to 7 options, then keep one and record why the rest died. Use when after the interview more than one direction is still alive and the human wants to compare options or build prototypes.
---

# libra-idea-refine

**Start here:** After the interview, name the core, give 3 ways to improve it, widen to 5 to 7 options, prototype if needed, and kill all but one with one-line reasons.

Widen first, or you will polish the first idea. Narrow second, or you will ship a
list. The output is one direction, the options it beat, and the assumption that
could kill it.

## When to use

Use after `libra-interview-me` when more than one direction is still alive, when a
solution arrived before the problem, or when the first proposal is suspiciously
easy.
Not for a raw hunch or a request you cannot restate yet (`libra-interview-me`
restates it first) or a direction already chosen (`libra-spec-driven-development`).

## Read first

Read `references/examples.md` when you want a concrete good/avoid example of these steps.

1. `docs/PROJECT.md` — what exists, so the idea is not already built.
2. `docs/ideas/` for an earlier pass at this idea. Extend that file; do not open
   a second one for the same idea.
3. The four-line summary from `libra-interview-me` — required; without it, go
   back to the interview first.
4. `references/criteria.md` when comparing options or checking the riskiest assumption.
5. `references/shared/prototypes.md` when the options are easier to feel than
   to read, or when the human wants to see them before picking.
6. `references/shared/own-tools.md` when the same manual choice has repeated
   and a small visual picker could show the options.
7. `references/shared/honest-limits.md` when a direction needs a style, medium
   or asset the team cannot pull off at the bar.

## Steps

Widen, without judging yet:

1. Name the problem under the idea: who hurts, how often, what they do today
   instead, and the one core part that has to feel great.
2. Before widening, give 3 concrete ways to make the core better and let the
   human pick. They pick one or say widen; never choose for them.
3. Write 5 to 7 different answers. Vary scope (tweak vs rebuild), kind (product,
   process, policy) and timing. Include one that removes something and one that
   does the opposite of the obvious move.
4. For each, one line: what it costs and what it assumes.

Narrow:

5. When prose is too thin to judge, build five rough prototypes from the list
   per `references/shared/prototypes.md`, in parallel only when they touch
   disjoint paths; the human picks one and that choice narrows the list.
6. When the same manual choice repeats across sessions, include a small visual
   picker per `references/shared/own-tools.md` as one option; building it is a
   separate task.
7. Kill options on the assumption that is cheapest to test, not on taste. One line
   per death, so the next reader does not revive it.
8. Keep one direction, the runner-up, and the condition under which the runner-up
   wins.
9. If the direction needs a style or medium that cannot be pulled off well, apply
   `references/shared/honest-limits.md`: say the limit, offer the closest version
   or a ready-made asset, and record it with the direction.
10. Name the riskiest assumption — the one that, if false, kills the direction —
   and the cheapest test that would show it false before any code.
11. Hand off: `libra-constraint-driven-development` for the bar, then
   `libra-spec-driven-development`; `libra-decide` if two directions are still
   alive; `libra-interview-me` if the problem itself is still fuzzy.

## Write

`docs/ideas/<slug>.md` from the template, including the picked prototype and
its runner-up when prototypes were built. Nothing else unless the human wants
it tracked, then one row in `docs/PROJECT.md` `## Features` with status `idea`.

Run `bash scripts/check-docs.sh <the file you wrote>` and fix every FAIL before
you finish; no script in the project: say so in one line and continue.

## Stop

Stop when the problem cannot be stated without the solution inside it: that is an
`libra-interview-me` problem, not an idea. Stop also when the direction needs a decision
only the human can make; write both options into the file and say so.
Stop when five prototypes cannot be isolated; use written options instead.
