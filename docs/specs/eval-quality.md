---
title: eval-quality
updated: 2026-12-18
---
# eval-quality

## Problem

The eval docs and checks drift from the data they describe.
`evals/README.md` says the routing eval covers twenty-five requests while
`evals/routing/cases.tsv` holds forty-five rows: thirty-eight mapped to one
skill and seven out-of-set rows whose answer is `none`. `evals/routing/prompt.md`
never tells the model to answer `none` for those rows. In `evals/run.sh`,
`has` and `has_unconditional` match any contiguous run of text, so a rule can
be softened by appending a qualifier after the pinned fragment
(`Keep the pyramid 80/15/5 in spirit`) and the suite stays green. Personal
tool directories `.commandcode/` and `.serena/` show up as untracked noise in
every status.

## Use cases

1. A reader opens `evals/README.md` and sees the current routing set size and
   the split between mapped and `none` cases; adding or removing a row without
   updating the doc fails `bash scripts/test-routing.sh`.
2. A live routing run sees `evals/routing/prompt.md` say to answer `none`
   when no skill fits, so the seven out-of-set rows are gradeable.
3. A pinned rule is edited to append a qualifier after the fragment; the
   anchored check fails and `evals/self-test.sh` proves the mutation goes red.
4. A contributor runs `git status` and `.commandcode/` and `.serena/` stay out
   of the output.

## Structure

- `evals/run.sh` — an `anchored` boundary check after the fixed-string match in
  `has` and `has_unconditional`; fragments extended so each ends at a
  punctuation or closing boundary.
- `evals/self-test.sh` — a softened-rule mutation and an unanchored
  `has_unconditional` mutation that must turn the contract suite red.
- `evals/README.md` — the routing set counts and the anchor description replace
  the stale twenty-five count and the old structural-weakness paragraph.
- `evals/routing/prompt.md` — the `none` answer instruction for out-of-set
  requests.
- `scripts/test-routing.sh` — a guard comparing the counts stated in
  `evals/README.md` with `evals/routing/cases.tsv`.
- `.gitignore` — `.commandcode/` and `.serena/`.
- `docs/adr/0015-anchor-contract-eval-rules.md` — the punctuation boundary and
  the rejected semantic eval.
- `docs/PROJECT.md`, `CHANGELOG.md` — the feature row, the decision and the
  Unreleased entries.

## Code style

Bash and awk in the existing `evals/run.sh` and `scripts/test-routing.sh`
style: one helper per rule, fixed-string checks, explicit `FAIL` lines naming
the skill and rule. `evals/README.md` keeps its prose and table style.

## Test plan

- `bash scripts/test.sh` — exit 0 with the seven pass lines.
- `bash scripts/test-routing.sh` — fails when the README counts do not match
  `cases.tsv`.
- `bash evals/self-test.sh` — the softened-rule mutations must turn the suite
  red; the unmutated copy stays green.

## Acceptance criteria

- [ ] `evals/README.md` states the current routing set counts and
      `bash scripts/test-routing.sh` fails when they do not match `cases.tsv`.
- [ ] `evals/routing/prompt.md` tells the model to answer `none` when no skill
      fits.
- [ ] A rule softened by a qualifier after a `has` or `has_unconditional`
      fragment fails `bash evals/run.sh`, proven by `evals/self-test.sh`.
- [ ] `bash scripts/test.sh` exits 0 with seven pass lines.
- [ ] `.commandcode/` and `.serena/` are ignored by git.

## Out of scope

- No semantic eval: the anchor is a deterministic punctuation boundary, not a
  model grader.
- Direct `grep` checks in `evals/run.sh` stay structural substring checks; this
  change anchors the pinned rule helper only.
- No history rewrite of the `Runs` table: earlier run counts stay as written.
