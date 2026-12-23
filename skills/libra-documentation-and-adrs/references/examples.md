# Examples: libra-documentation-and-adrs

Concrete shape of a stale-doc check and correction.

## Good

```text
Doc: README.md:42 says "run npm test".
Code last changed 2026-12-20: package.json now runs `bash scripts/test.sh`.
Action: quote README.md:42, update the command to match code, run check-docs.sh.
Decision changed? No, only a command; no ADR needed.
Unclear? Write "unknown — cannot tell from shallow history"; never claim current.
```

## Avoid

```text
- Rewriting the whole README so one wrong command disappears.
- Marking a stale doc "current" because its date is newer than the code commit.
- Recording the same decision in both an ADR and a second duplicate page.
```

Correct the doc when the code is right; hand a changed decision to
`libra-decide` and link the ADR.
