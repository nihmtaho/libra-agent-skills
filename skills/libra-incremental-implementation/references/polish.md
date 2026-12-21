# Polish passes

Once the core works and the human has tried it, polish details in small passes,
one thing at a time. Polish makes a working thing feel right; it never hides a
core that is still wrong.

## When to use

Use after the core experience works and the first feedback is in. Not before:
a polish pass on an unproven core spends time on the wrong thing.

## Steps

1. Confirm the core works and the human has tried it. If not, stop and cut the
   slice that proves the core first.
2. List the polish items in one place, smallest visible detail first: spacing,
   copy, focus states, transition, empty state, wording, edge case. Start with
   the item the human named; never invent a redesign.
3. One item per pass and per commit: change one detail, verify it at the
   relevant width or state and run the suite, then show what changed. Ask one
   feedback question before choosing the next item.
4. Keep behavior identical unless the item is a behavior change; that is a new
   task, not polish.
5. When a detail is visual, use the reference-matching and tweak-panel rules
   from `libra-frontend-ui-engineering`.
6. Record a lasting taste choice (love or hate) in `docs/PROJECT.md`
   `## Taste & glossary` through `libra-failure-guardrails`.
7. Stop when the list is empty or the human calls the result done. Do not
   gold-plate or keep polishing while the next real slice waits.
