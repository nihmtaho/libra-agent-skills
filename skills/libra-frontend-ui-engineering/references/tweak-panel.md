# Tweak panel

Any number that changes how the result feels is live, not guessed: speed,
duration, delay, size, spacing, radius, scale, opacity or colour. A hidden
panel lets the human change those numbers while the thing runs; Save writes the
chosen values back into the code.

## When to use

Use in a prototype or on a screen where feel matters: animation, motion,
timing, layout, game speed or easing. Not for values fixed by the design system
or an API contract; those are tokens or code decisions.

## Steps

1. Name every live number before building it in. Keep one constant per number
   in one module or token file, so a change has one home.
2. Build a hidden panel: closed by default, opened with F5. When the platform
   has no F5, use its dev overlay or say the panel cannot run there.
3. Bind each control to the same constant the rendered result reads, so moving
   a control updates the screen live. Use a slider or number input for numbers
   and a colour input for colours, each with a visible label and current value.
4. Include Reset and Save. Save writes the current values into that one
   constants module or token file, with the same names and units, and leaves no
   inline override in a component. The next load reads the saved values.
5. Keep session experiments in memory; only Save changes the source. Local
   storage is never the source of truth.
6. Keep it a dev tool: keyboard focus, labels, Escape closes, and the closed
   panel is not in the tab order. Gate it behind the dev or prototype build and
   remove or disable it before release unless the human asks to keep it.
7. When a saved value becomes a lasting design choice, record it in
   `docs/design-system.md` in the same session.

## Stop

Stop when the project has no runtime or dev overlay where a panel can run (say
so and use one small constants block instead), when saving would overwrite a
token the human has not approved, or when the panel would expose production
behaviour. Say which.
