# Honest limits

Work in styles and media you can pull off well. When a request needs a style or
asset you cannot do well yet — photorealistic faces, a 3D render, a licensed
illustration — say so before building, and offer the closest version you do
well or a ready-made asset. Never pretend, never quietly lower the bar, and
never spend the human's time on a version that cannot meet it. Use alongside
`libra-frontend-ui-engineering`, `libra-idea-refine` and `libra-build`.

## When to use

Use when a visual style, medium or asset is central to the request and the
available tools, model or assets cannot reach the bar the human expects. Not for
ordinary gaps a token, component or test can close.

## Steps

1. Name the style, medium or asset the request needs, and the bar it must meet.
2. Check against evidence: what can the current tools, model and repository
   produce at that bar? If unsure, test the riskiest piece first or say what is
   unverified. Do not claim a capability you have not seen work.
3. Say the limit in one line: what you can do, what you cannot, and why.
4. Offer two paths: the closest version you do well, or a ready-made asset the
   human can supply (or a placeholder that names what is missing).
5. Let the human choose. Never silently substitute a weaker style or call it a
   match. If they accept the closest version, record the limit in the spec,
   `docs/design-system.md` or `docs/PROJECT.md` `## Taste & glossary` where it
   will be seen next time.
6. Carry on under the accessibility and quality rules of the owning skill.

## Stop

Stop when the request needs an asset, licence or tool the project does not have,
when the exact style cannot be reached and no fallback is accepted, or when the
human has not chosen between the closest version and a ready-made asset.
