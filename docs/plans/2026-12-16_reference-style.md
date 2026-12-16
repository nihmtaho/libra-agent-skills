---
title: Gate checklists, review dates and the done checklist's red flags
updated: 2026-12-16
spec: ../specs/reference-style.md
---
# Gate checklists, review dates and the done checklist's red flags

## Goal

The done checklist names the rationalizations that end runs early and is
walked as checkboxes; the security checklist gains the upload laws it lacked;
every reference names its readers and the threshold bearers carry a review
date. The three presentation conventions are decided once, in ADR-0014.

## Architecture

The conventions live in one ADR and are applied by hand to the references
that match them: gates get checkboxes (done, security, code review),
threshold bearers get a review date (performance, accessibility), and every
reference gets one owner line. No checker rule changes; the sync script
keeps the shared copies byte-identical after each edit.

## Tech Stack

Markdown references in the house law style, the per-skill done checklist,
`scripts/sync-shared-references.sh`, `evals/run.sh` anchors unchanged.

## Spec

[the spec](../specs/reference-style.md)

## Global Constraints

- Every task leaves `bash scripts/test.sh` green and lands as one commit.
- The anchor words (`rotate`, `neutral`, `24x24`, `Real > Fake > Stub >
  Mock`, `Never invent a binary`, `Route, then stop`) survive every edit.
- No checker or eval rule changes: the conventions are recorded in the ADR,
  not enforced by a script.

## Review Focus

- A shared copy that drifts after an edit must fail `scripts/check.sh`.
- The red-flags quotes must name the failure mode, not moralize about it.
- The review dates must sit on the two threshold bearers only.

## File Structure

- `docs/specs/reference-style.md` — this feature's contract.
- `docs/plans/2026-12-16_reference-style.md` — this plan.
- `docs/tasks/reference-style.md` — the task entry and status; deleted when
  it ships.
- `docs/adr/0014-reference-presentation-conventions.md` — the conventions.
- `skills/libra-incremental-implementation/references/definition-of-done.md`
  — checkboxes, red flags, the acceptance-criteria distinction.
- `references/security.md` and its four byte-identical copies — the upload
  section and checkbox items.
- `references/code-review.md`, `references/testing.md`,
  `references/performance.md`, `references/accessibility.md`,
  `references/agent-first.md` and their copies — the owner lines and the two
  review dates.
- `docs/PROJECT.md`, `CHANGELOG.md` — the record.

<a id="task-1"></a>
### Task 1: The done checklist becomes a gate with red flags

**Interfaces:** Consumes: the upstream red-flags list and the
acceptance-criteria distinction. Produces: a checkbox checklist that names
its own failure mode.

1. Open with the acceptance-criteria distinction in two lines, and end the
   opening with the owner line for `libra-incremental-implementation`.
2. Convert every group's items to `- [ ]`.
3. Add a `## Red flags` section quoting the five rationalizations.
4. Run `bash scripts/check-docs.sh` on the file and `bash scripts/test.sh`.

<a id="task-2"></a>
### Task 2: The security checklist gains uploads and checkboxes

**Interfaces:** Consumes: the upload laws from upstream's
`hardening-patterns.md`. Produces: a walked safety axis with an upload
section.

1. Add the upload section: allowlist extension and content type, size limit
   before store, random name outside the web root with no execute
   permission, serve by generated id and never by the stored path.
2. Convert the checklist items to `- [ ]` and end the opening with the
   owner line.
3. Run `bash scripts/sync-shared-references.sh`, then
   `bash scripts/check.sh` and `bash scripts/test.sh`.

<a id="task-3"></a>
### Task 3: Owner lines, review dates and the record

**Interfaces:** Consumes: ADR-0014. Produces: no orphan references, two
stamped thresholds, and the feature record.

1. End each opening paragraph with one line naming the readers: code-review,
   testing, performance, accessibility and agent-first.
2. Add `Last reviewed: 2026-12-16` to performance and accessibility, the two
   threshold bearers.
3. Run `bash scripts/sync-shared-references.sh`, then the full suite.
4. Close the record: the feature row in `docs/PROJECT.md`, the Unreleased
   entries in `CHANGELOG.md`, and the task file deleted.
