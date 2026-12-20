# Match a reference

A reference is the target, not a mood board. Anything visual starts from one:
a screenshot, a link or an image the human gives. A picture the human can
interpret is the spec; replicate it exactly unless they say otherwise.

## When to use

Use when a screenshot, link or image is the visual target, when a result looks
close but not right, or when a design source has no design-system page yet.
Not for a copy change or a token tweak the design system already names.

## Steps

1. Name the reference: a file path, URL or attachment. If there is none, ask
   for one before building; do not invent a reference from memory.
2. Read the reference before coding: layout regions, type, colour, spacing,
   states, copy, icons and motion. If two readings remain, ask one question.
3. Build from the project's own components and tokens. A reference that
   disagrees with `docs/design-system.md` is a decision to surface, not a silent
   fork of the system.
4. Capture the result at the reference's width and state with the project's
   screenshot command; when the project has none, capture it by hand and say so.
5. Compare side by side at the same size. List every visible difference in one
   numbered list: layout, spacing, size, type, colour, radius, shadow, copy,
   icon and state.
6. Fix the differences in one pass, largest visible gap first. Capture and
   compare again. Repeat until no visible differences remain, or name the
   differences you cannot close.
7. Keep accessibility: a match never overrides keyboard reachability,
   accessible names, contrast or reduced motion. A reference that breaks a rule
   gets a one-line conflict, not a silent violation.
8. When a visual choice changes the system, record the token or component in
   `docs/design-system.md` in the same session.

## Stop

Stop when no reference exists and one is needed, when the reference depends on
an asset the project cannot use (a licensed font, a stock photo, a 3D render),
or when exact matching would break accessibility or the design system. Say what
you cannot match and offer the closest version; never claim a match you did not
compare.
