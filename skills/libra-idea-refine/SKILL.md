---
name: libra-idea-refine
description: Widen a chosen problem into a set of options, then keep one and record why the rest died. Use when, after the interview, more than one direction is still alive.
---

# libra-idea-refine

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

1. `docs/PROJECT.md` — what exists, so the idea is not already built.
2. `docs/ideas/` for an earlier pass at this idea. Extend that file; do not open
   a second one for the same idea.
3. The four-line summary from `libra-interview-me` — required; without it, go
   back to the interview first.
4. `references/criteria.md` when comparing options or checking the riskiest assumption.
5. `references/shared/prototypes.md` when the options are easier to feel than
   to read, or when the human wants to see them before picking.

## Steps

Widen, without judging yet:

1. Name the problem under the idea: who hurts, how often, what they do today
   instead.
2. Write 5 to 7 different answers. Vary scope (tweak vs rebuild), kind (product,
   process, policy) and timing. Include one that removes something and one that
   does the opposite of the obvious move.
3. For each, one line: what it costs and what it assumes.

Narrow:

4. When prose is too thin to judge, build five rough prototypes from the list
   per `references/shared/prototypes.md`, in parallel only when they touch
   disjoint paths; the human picks one and that choice narrows the list.
5. Kill options on the assumption that is cheapest to test, not on taste. One line
   per death, so the next reader does not revive it.
6. Keep one direction, the runner-up, and the condition under which the runner-up
   wins.
7. Name the riskiest assumption — the one that, if false, kills the direction —
   and the cheapest test that would show it false before any code.
8. Hand off: `libra-constraint-driven-development` for the bar, then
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
