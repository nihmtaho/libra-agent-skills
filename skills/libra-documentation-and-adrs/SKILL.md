---
name: libra-documentation-and-adrs
description: Find documentation that no longer matches the code and decide what needs an ADR. Use when docs may be stale, or when a change needs a durable record.
---

# libra-documentation-and-adrs

**Start here:** Compare stale docs and the README with the code they claim, correct false claims, and hand decisions to `libra-decide`.

A document is a claim about code at a moment. This skill finds the claims that
have expired and either corrects them or records the decision that made them
expire.

## When to use

Use after a release, before a handoff, when the human asks whether the docs are
still true, or when a decision was made without a record. Not for writing a new
spec, and not for deciding between options: that is `libra-decide`.

## Read first

Read `references/examples.md` when you want a concrete good/avoid example of these steps.

1. `docs/PROJECT.md`, the root `README.md`, and the files under `docs/` that
   describe code.
2. `git log -1 --format=%cs -- <doc>` and the same for the code path it names.
3. `docs/adr/`, so a decision already recorded is not recorded twice.

## Steps

1. List the code paths the docs claim to describe. A doc with no code path is a
   policy or history; skip it.
2. Compare the last change date of each doc with the code it describes. A doc
   older than a behaviour change is a suspect, not a verdict.
3. Read the suspect doc and quote the stale sentence with its line. If you cannot
   tell whether it is stale, write "unknown" and the question; do not guess. When
   history diverged, was rebased or is shallow, a drift answer of `can't tell` is
   never reported as current: say explicitly that it cannot be concluded.
4. Correct the doc when the code is right. When the code changed a decision, hand
   the decision to `libra-decide` and link the ADR from the doc.
5. Update `README.md` and `docs/PROJECT.md` only when the change made them false;
   never restate the same fact in a third place.
6. Run the checker on every file you touched and report the stale list that
   remains, with the reason it was left.

## Write

The stale documents under `docs/` and the root `README.md`; an ADR only through
`libra-decide`. Run `bash scripts/check-docs.sh <each file you wrote>` and fix
every FAIL; no script: say so in one line and continue.

## Stop

Stop when a stale claim depends on a decision nobody recorded, when two docs
disagree and neither is newer, or when the code path cannot be found. Name the
doc and the sentence; do not rewrite the whole file to hide one gap.
