---
name: libra-frontend-ui-engineering
description: Build or change a UI component or screen in the app's code — design tokens, component structure, state, responsive layout and a11y fixes. Use when building or changing a component, page or layout, or fixing keyboard access in a control. Not for a review-only report about pages you are not changing.
---

# libra-frontend-ui-engineering

**Start here:** Build or change the component from design tokens and one state model, check 320/768/1280 and keyboard access, match references, and put live numbers in the tweak panel.

A screen is three decisions, not one: what it is made of, where its truth lives,
and who can use it. Made separately, in that order, each stays cheap. Made
together, every new screen costs the same as the first.

## When to use

Use when adding or changing a screen or a component, when a layout must work at
more than one width, or when someone reports that a control cannot be reached by
keyboard.
Not for a copy change or a colour tweak that the design system already names.

## Read first

Read `references/examples.md` when you want a concrete good/avoid example of these steps.

1. `docs/design-system.md` if it exists: tokens, existing components, where state
   lives.
2. The component the change replaces or sits beside, to follow its shape.
3. The state conventions already in the app: query library, store, or props only.
   A second pattern is a second bug surface.
4. `references/shared/accessibility.md` for a control or keyboard path; `references/shared/performance.md` when a screen is slow or images and fonts change.
5. `references/match-reference.md` when a screenshot, link or image is the
   visual target; `references/tweak-panel.md` when a number changes how the
   result feels.
6. `references/shared/honest-limits.md` when the ask needs a style, medium or
   asset you cannot pull off at the bar.

## Steps

1. Tokens before literals: colour, spacing, type and radius come from the design
   system, never from a hex value typed into a component. A token that does not
   exist is a change to the system, not a local exception.
2. One component, one responsibility. A component that fetches, formats and paints
   is three components: split by what changes for a different reason.
3. Props in, events out. A component that reaches into a global store, a router
   and a fetch is not reusable and cannot be tested alone.
4. Name the two states separately: server state (what the API said) and UI state
   (what this screen is doing). One source per value; derive the rest. Never copy
   server data into local state unless you also decide when it goes stale.
5. Every layout works at 320, 768 and 1280 pixels wide at least, with no fixed
   width on a container. Check with the viewport, not by eye.
6. Accessibility, WCAG 2.2 AA: every control is reachable and operable by keyboard,
   focus is visible, every input has a label, touch targets are at least 24 by 24
   CSS pixels (SC 2.5.8), images have alt text (empty when decorative), body text
   contrast is at least 4.5:1 and large text 3:1, meaning is never carried by
   colour alone, and `prefers-reduced-motion` is respected.
7. A screen is done when it works with the keyboard only and at the narrowest
   width. Not before.
8. A focus ring alone is not accessible: check the keyboard path, the accessible
   name, contrast and colour-independent meaning before calling a control done,
   and say which checks passed.
9. Every image declares `width` and `height`; the LCP image gets
   `fetchpriority="high"`, and images below the fold get `loading="lazy"`.
10. A visual reference is the target: replicate it exactly unless the human says
    otherwise. Run `references/match-reference.md`: build, capture, compare side
    by side, list every difference, fix and repeat until it matches or the
    differences are named.
11. Put every live number in the hidden tweak panel, per
    `references/tweak-panel.md`: closed by default, opened with F5, live
    controls, and Save writes the chosen values into one place in the code.
12. When the ask needs a style or medium you cannot pull off well (photoreal
    faces, 3D, licensed art), apply `references/shared/honest-limits.md`: say
    the limit and offer the closest version you do well or a ready-made asset;
    never fake it.

## Write

`docs/design-system.md` when the system does not exist yet or a token or component
was added to it: tokens, the components that exist, and where state lives. One
page; it is a reference, not a design document.

Run `bash scripts/check-docs.sh <the file you wrote>` and fix every FAIL before
you finish; no script in the project: say so in one line and continue.

## Stop

Stop when a reference needs an asset the project cannot use, when exact matching
would break accessibility or the design system (say which rule and what it
costs), when a token is missing and the human must choose its value, or when a
live number needs a decision the human has not made.

Coverage cut on purpose: animation choreography, internationalisation layout, and
design-tool integration are out of scope for this skill. Say so rather than
inventing a rule.
