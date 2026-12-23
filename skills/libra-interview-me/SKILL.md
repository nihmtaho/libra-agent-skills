---
name: libra-interview-me
description: Ask one question per turn until an ambiguous request has one reading, and write nothing. Use when a feature request or app improvement starts, when a request is ambiguous, when a request names a problem but not the concrete change, when a vague idea or hunch has no shape yet, or when the human says you know what I mean. Use before any option widening.
---

# libra-interview-me

**Start here:** Ask one question per turn with a one-line guess and reason until the request has one reading; write nothing.

One question per turn. The interview ends when you can predict the answer to the
next question, not when you run out of questions.

## When to use

Use when a feature request or app improvement starts, when the request could mean
two different things, when a decision is expensive to reverse, or when someone
says "you know what I mean". A clear request still gets question zero.
Not for a hunch that already has more than one direction (`libra-idea-refine`), a
chosen direction (`libra-spec-driven-development`), or a request whose acceptance
line is already written (`libra-build`).

## Read first

Read `references/examples.md` when you want a concrete good/avoid example of these steps.

1. `docs/PROJECT.md` — what already exists, so you do not ask what the file
   already answers.
2. The sentence the human used, word for word. Quote it back before question one.
3. `docs/CONSTRAINTS.md` if it exists: the bar is not up for interview; if it is
   missing, the bar step follows this skill.

## Steps

1. Write the one sentence you think they want, in your own words, and ask them to
   correct it. That is question zero; it costs a turn and saves five.
2. Ask one question at a time. Never a list, never "and also": a list gets one
   answer for five questions. Every question carries a one-line guess with its
   reason (`GUESS: ... — because ...`): a wrong guess gets a faster answer than a
   right one.
3. Ask the question whose answer changes the most. Order: who is hurt, what they
   do today, what would prove it worked, what must not change, what the budget is
   (time, money, people).
4. After each answer, restate in one line what changed in your understanding. If
   nothing changed, the question was wrong; ask a sharper one.
5. Stop at 95%: you can state the goal, three use cases, the checkable acceptance
   line, and the one thing that would make it wrong — without guessing. Write
   those four lines and ask "anything wrong in this?".
6. Cap it at eight questions. Past that, the missing answer is usually a decision
   the human has not made, not a fact you can extract. Say which of the five
   answers is missing and stop.
7. Hand off: `libra-idea-refine` when more than one direction is alive, otherwise
   `libra-constraint-driven-development` for the bar;
   `libra-spec-driven-development` comes after the bar. Write nothing.

## Write

none — the four-line summary goes in the reply. The next skill is
`libra-idea-refine` when more than one direction is alive, otherwise
`libra-constraint-driven-development` for the bar; `libra-spec-driven-development`
comes after the bar. `libra-decide` takes a choice between options.

## Stop

Stop when an answer would change scope and only the human can give it, when the
question is really a decision (hand it to `libra-decide`), or at the eight-question cap.
Never fill a missing answer with a plausible one.
Only an explicit yes closes the interview; "whatever you think" is delegation —
re-ask with exactly two concrete options.
