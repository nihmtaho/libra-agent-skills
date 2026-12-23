---
title: reference-style
updated: 2026-12-16
---
# reference-style

## Problem
The reference layer carries the upstream laws but not the two parts that make
a checklist work at a decision point. The done checklist has no red flags:
the rationalizations that end runs early ("done, I just have not run it
yet") are exactly the failure mode it exists to stop, and it does not name
them. And the presentation apparatus upstream ships is gone: no checkbox
marks a reference as a gate walked item by item, threshold-bearing files
carry no provenance for their numbers, and no reference names the skills
that read it. One content gap remains in the security checklist: upstream
holds upload laws and libra only marks an upload as ask-first.

## Use cases
1. A task closes; the done checklist is walked as checkboxes, and the reply
   that says "done, I just have not run it yet" is met by its own red-flags
   section.
2. A review reaches the safety axis; the security checklist is walked as
   checkboxes, and a diff adding an upload is judged by upload laws, not
   only by the ask-first tier.
3. A fresh session opens a reference cold; its opening paragraph names the
   skills that read it, and a threshold-bearing file says when its numbers
   were last verified.
4. A reader of `docs/adr/0015` knows which references are gates, which carry
   review dates, and why the rest are not.

## Structure
- `skills/libra-incremental-implementation/references/definition-of-done.md`
  — the acceptance-criteria distinction in the opening, checkbox items in
  every group, and a red-flags section quoting the rationalizations.
- `references/security.md` — an upload section (allowlist extension and
  content type, size limit before store, random name outside the web root,
  serve by id), checkbox items, and the owner line.
- `references/code-review.md`, `references/testing.md`,
  `references/performance.md`, `references/accessibility.md`,
  `references/agent-first.md` — the owner line; `Last reviewed:` on
  performance and accessibility, the two threshold bearers.
- `scripts/sync-shared-references.sh` run after every shared edit.
- `docs/adr/0015-reference-presentation-conventions.md` — the three
  conventions and their rejected options.
- `docs/PROJECT.md`, `CHANGELOG.md` — the feature row and the Unreleased
  entries.

## Code style
Checkbox items and review dates follow ADR-0015; every other line keeps the
law form: imperative, one rule per line, English, no host tokens. The
red-flags quotes are the only place a libra document quotes the failure
instead of naming it.

## Test plan
- `bash scripts/check-docs.sh` over every file this feature edits.
- `bash scripts/sync-shared-references.sh` then `bash scripts/check.sh` —
  the shared copies stay byte-identical.
- failure path: a drifted shared copy, or a gate checklist whose anchor word
  disappears, turns the suite red.
- `bash scripts/test.sh` — exit 0, seven pass lines.

## Acceptance criteria
- [ ] The done checklist has checkbox items, the red-flags section and the
      acceptance-criteria distinction.
- [ ] The security checklist has the upload section, and its single shared
      copy in `libra-code-review-and-quality` is byte-identical to
      `references/security.md`.
- [ ] Every shared reference and the done checklist name their readers;
      performance and accessibility carry `Last reviewed:`.
- [ ] `bash scripts/test.sh` exits 0 with the seven pass lines.

## Out of scope
- No checker rule change: `check-docs.sh` holds no checkbox or date rule,
  and ADR-0015 records why none is added.
- No hardening depth beyond uploads: input validation, destructive paths,
  dependency triage and LLM output handling were already law in the security
  checklist; the remaining OWASP-by-OWASP material stays with the upstream
  skill the routing table names.
- No checkbox conversion for testing, performance, accessibility or
  agent-first: they are consulted mid-work, not walked at a gate, decided in
  ADR-0015.
