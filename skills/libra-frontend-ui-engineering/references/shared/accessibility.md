# Accessibility checklist

Accessible means operable without a mouse and understandable by a screen
reader. A clean axe run is necessary, not sufficient: axe pass is not
conformance. Use alongside `libra-frontend-ui-engineering`.
Last reviewed: 2026-12-16

## Keyboard

- Tab reaches every control in a logical order and focus is visible.
- Enter or Space activates a button; Escape closes a dialog or menu.
- Arrow keys move inside a list, tablist, menu or grid.
- Focus never escapes a modal trap; closing returns it to the trigger.

## Screen reader

- Heading levels do not skip; one H1 per page.
- Landmarks, links and forms are reachable from the rotor.
- Dynamic changes announce through `aria-live`; choose `polite` for status,
  `assertive` or `role="alert"` only for an urgent error.

## Visual

- Text contrast at least 4.5:1; large text and UI controls at least 3:1.
- Content remains usable at 200% zoom without horizontal scrolling.
- Respect `prefers-reduced-motion`; never rely on motion alone.

## Forms and markup

- Every input has a real `<label>` bound to it; the error message is tied to
  the field with `aria-describedby` and `aria-invalid`.
- Use a real `<button>` for actions, never a clickable `<div>`.
- Images have `alt`; decorative images use `alt=""`.
- Tables use `<th scope>` and a caption; no layout tables.
- Touch targets are at least 24x24 CSS pixels (WCAG 2.2 SC 2.5.8); 44x44 is
  AAA and a good default.

## Record how it was checked

State the browser and assistive-technology pair you tested, or write "manual,
untested" when you did not. Never claim conformance from a tool run alone.
