# Prototype pass

When an idea is easier to judge by trying than by reading, build five rough
prototypes before choosing a direction. They are spikes: each tests the core
interaction, none is production code, and the human picks the one to turn into
a spec. Use alongside `libra-idea-refine` and `libra-subagent-driven-development`.

## When to use

Use after `libra-interview-me` when five to seven directions are alive in
`libra-idea-refine`, or when `libra-subagent-driven-development` has several
prototypes that touch disjoint paths. Not for polishing one chosen direction:
that is `libra-build`.

## The pass

1. Pick five different answers from the widened list. Vary scope, flow, layout
   or tone; do not build five variants of one take.
2. Build each rough: the one core interaction or screen, hard-coded data, no
   polish and no production wiring. Mark it a prototype in its name and reply.
3. Isolate each prototype: its own directory or branch/worktree
   (`prototype/<slug>-<n>`), never committed to the default branch and never
   merged. Say how to open it in one command.
4. Parallel only when independent: if the five prototypes touch disjoint paths,
   a few subagents may build them at once through
   `libra-subagent-driven-development`; otherwise build them in series. The
   parent keeps the commits and runs each result.
5. Show the five to the human and ask them to pick one. Record the picked
   prototype, the runner-up and the condition where it wins in
   `docs/ideas/<slug>.md`.
6. Kill the rest: delete the losing prototypes or leave them unmerged, and say
   where they are. The picked one goes through `libra-spec-driven-development`
   and a fresh build; prototype code is evidence, not merged code.

## Stop

Stop when one direction is left (no need for five), when prototypes would share
files and cannot be isolated, or when the human asks for production quality
from a prototype: that is a spec and a build, not a prototype pass.
