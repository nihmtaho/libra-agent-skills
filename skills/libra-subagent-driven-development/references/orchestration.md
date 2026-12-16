# Orchestration patterns

Use this when a step would run work outside this session: a fresh context, a
parallel dispatch, or a second skill asked to do part of the job. The patterns
say when; the anti-patterns say what never to build.

## The five patterns

1. Direct invocation. The request fits one skill and this session runs it. The
   default answer: no dispatch, no fan-out.
2. One routed call. The request names its skill; the router classifies and
   hands off, and the named skill does all the work. The router never answers
   the request it routed.
3. Parallel fan-out with merge. Independent tasks on disjoint paths run in
   fresh contexts at once; the parent merges, verifies and commits.
   `libra-subagent-driven-development` is this pattern; its overlap table is
   the entry gate.
4. Sequential pipeline. Steps that need each other's output run in order, one
   per turn, each writing its own artifact: the Define funnel, interview to
   refine to constraints to spec. The human drives; no step calls the next.
5. Research isolation. A fresh context explores or answers and returns a
   report, so the parent's context stays clean. The doubt pass through
   `libra-doubt-driven-development` is this pattern.

## Anti-patterns

- The router that answers. A classifier that starts doing the work it routed
  stops being a router: its description swallows other skills' requests and
  the routing check goes red. Route, then stop.
- The skill that calls another skill to do its job. Each skill owns its
  artifact; a skill that delegates its own step leaves two owners for one
  fact. The router redirects a mislabeled request; it never chains.
- The paraphrasing orchestrator. Results passed through a layer that
  summarizes them lose the artifact's exact words. Hand over the file or the
  quoted block, not a retelling.
- Deep trees. A subagent that spawns subagents spreads one job over contexts
  nobody reviews; dispatch happens from the parent only, one level deep, and
  the parent commits.

## Decision flow

Need another step's output first? Pattern 4, in series. Independent tasks on
disjoint paths? Pattern 3. The parent's context must stay clean? Pattern 5.
Neither? Pattern 1, or pattern 2 when the request names the wrong session.

## Cost

Every fresh context re-reads its inputs, so a parallel bet that saves nothing
is a loss: stop when the run is slower than doing the work. Add a pattern to
this list only when two shipped skills cannot express the need, and write the
anti-pattern it prevents next to it.
