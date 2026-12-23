---
title: Reference presentation - gate checkboxes, review dates, and owner cross-links
updated: 2026-12-16
---
# ADR-0015: Reference presentation - gate checkboxes, review dates, and owner cross-links

## Context

Upstream's checklists ship as fillable documents: checkbox items, a review
date, and a line naming the skill that owns them. The condensation into law
form kept every rule but dropped that apparatus, and two losses remain. A
checklist walked item by item at a decision point reads like consultable law,
so nothing marks it as a gate. And references that carry numbers from
external standards (Core Web Vitals, WCAG 2.2) hold no provenance, so a
reader cannot tell how old the numbers are.

## Decision

- A reference walked item by item at a decision point — the done checklist,
  the security checklist — uses checkbox items
  `- [ ]`. A reference consulted as laws mid-work, or one that mixes walked
  gates with consultable menus like the code-review checklist, keeps plain
  bullets.
- A reference whose numbers come from an external standard carries a
  `Last reviewed: YYYY-MM-DD` line recording when a human last verified the
  numbers. This is provenance, not a dated claim: the timeless-wording rule
  bans statements that rot about the project, and a review date asserts a
  fact about the file.
- Every shared reference in the root `references/` ends its opening paragraph
  with one line naming the skills that read it, and the done checklist names
  its owning skill, so no shared reference is an orphan page.

## Rejected options

- **Checkboxes on all six shared checklists.** Rejected: performance,
  accessibility and testing are consulted while working, not walked at a
  gate; a checkbox that is never ticked is noise. The code-review checklist
  joins them: its axes and bar-lowering moves are walked, but its remedies
  and severity labels are consultable menus.
- **A review date on every reference.** Rejected: most files carry laws, not
  numbers; a date on a law asserts nothing and becomes stale the day it is
  written.
- **Upstream's table of contents.** Rejected: libra references stay short
  enough to read in one pass; a ToC would be ceremony.

## Consequences

- No checker rule changes: `check-docs.sh` holds no checkbox or date rule, and
  the shared copies stay byte-identical through the sync script.
- The done checklist's red-flags section quotes rationalizations in the
  author's voice — the one place a libra document quotes the failure instead
  of naming it.
