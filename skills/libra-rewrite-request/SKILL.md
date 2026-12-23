---
name: libra-rewrite-request
description: First rewrite and confirm a long, messy or angry request before any other skill runs — keep every detail in senior pro wording even if it mentions a bug or fix, and wait for explicit OK. Use when the human asks to rewrite a prompt, or when a message is rambling, emotionally charged or mixes asks so it needs restating first.
---

# libra-rewrite-request

**Start here:** For a long, messy or angry message, keep every detail, rewrite it as a senior pro would, show the kept list, and wait for explicit OK before any other work.

A long, messy or angry message is information, not noise. This skill turns it
into the request a senior pro in the field would write, keeps every detail,
shows the rewrite, and waits for an explicit OK before any work starts.

## When to use

Use when a request is long, messy, angry or mixes several asks and every detail
must survive before anything is acted on. Use also when the human says "rewrite
this" or asks what they are actually asking for.
Not for a short clear instruction (`libra-start` classifies it), a pure question
(answer it), or a raw hunch with no shape (`libra-interview-me`).

## Read first

Read `references/examples.md` when you want a concrete good/avoid example of these steps.

1. The human's message word for word, including examples, names, numbers, tone
   and every ask. Do not summarize it away before the rewrite.
2. `docs/PROJECT.md` if it exists: the goal, constraints and
   `## Taste & glossary` terms so the rewrite uses the project's vocabulary.
3. `docs/CONSTRAINTS.md` if it exists: a constraint in the message is not
   negotiable and must appear in the rewrite.
4. `docs/adr/` or `docs/specs/` only when the message names a decision or doc;
   do not read the whole repo.

## Steps

1. Extract every detail from the message into a checklist: asks, constraints,
   examples, names, numbers, deadlines, things to keep, things to avoid, and the
   emotion behind them. Do not drop, merge or flatten a detail.
2. Name the field and the senior pro who would write the request. Use their
   plain, precise terms; when a vague phrase has a pro term, put it in
   parentheses and keep the human's phrase beside it; name the term for the
   glossary the routed skill may update after the human accepts the rewrite.
3. Rewrite in the short, ordered form a senior pro would send: goal, context,
   constraints, what done looks like, what is out of scope, and open questions.
   Keep the human's exact words where precision matters. Mark anything you
   inferred as an ASSUMPTION; never invent a requirement and never silently drop
   one.
4. Show the rewrite and a short "kept" list naming every detail that survived.
   Ask one question: "Is this what you meant? Reply OK to run it."
5. Wait for an explicit OK before running anything. On a correction, update the
   rewrite, check the detail list again, show it, and ask again. "Whatever you
   think" is delegation: offer two concrete rewrites to pick from.
6. After an explicit OK, hand the accepted rewrite to `libra-start` to classify
   and route it. Do not start building during the rewrite turn.

## Write

`none` — the rewrite is a reply; this skill writes no file before or after OK.
After explicit OK, hand the accepted request to `libra-start`; any glossary
term belongs to the routed skill after classification and the branch exist.

## Stop

Stop when the message is already short and clear (let `libra-start` route it
without a rewrite ceremony), when the human does not want a rewrite, when the
field or an essential detail cannot be known without guessing (ask one
question), or when a correction changes the goal (start a fresh interview
instead of polishing the rewrite).
