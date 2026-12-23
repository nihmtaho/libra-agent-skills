# Own tools

When the same choice is made over and over in prose, stop asking and build a
small visual tool that shows the options side by side and lets the human pick.
The tool serves the repeated task; it is not decoration. Use alongside
`libra-idea-refine` and `libra-build`.

## When to use

Use when the same choice (layout, colour, copy, timing, variant, config) has
been asked and answered more than once, or when the human asks to see options
instead of reading about them. Not for a one-off choice (reply with the
options), and not when building the tool costs more than the task it saves.

## Steps

1. Name the repeated decision: what changes between runs, what stays fixed, and
   what the pick needs to produce.
2. Keep the tool small: one screen or page, the real options rendered side by
   side (not descriptions of them), and one obvious way to pick.
3. Prefer a repo-local static file in the project's tooling folder, using the
   stack already in the repo; no new service or dependency unless the project
   already has it. Make it open with one command.
4. Show options from the real data or code; no mock if a real source exists.
   When a number changes how it feels, add the live controls from
   `libra-frontend-ui-engineering`'s tweak-panel rule.
5. Record the pick where the next task will read it (a copy or export value, a
   chosen config, or a line in the project's state file) and say how to re-run
   the tool next time.
6. Reuse it when the decision repeats; delete it like any unused tool when it
   stops being used.

## Stop

Stop when the choice happens once, when the tool would need a backend, service
or a build larger than the task it saves, or when no one will reuse it; offer
the options in the reply instead.
