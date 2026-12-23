---
title: Constraints for libra-agent-skills
updated: 2026-12-16
---
# Constraints

## Quality bar
| Area | Bar | Proven by | Who can lower it |
|---|---|---|---|
| Correctness | every skill satisfies the contract in `scripts/check.sh`, and the two copies of `check-docs.sh` are byte-identical | `bash scripts/test.sh` | the human |
| Tests | one broken fixture per checker rule, each asserting the rule is named; one routing case per Define skill; one eval per load-bearing rule; every behavior and routing case's grader self-test must pass; a new rule or a description edit that steals another skill's words without a test is unfinished | `bash scripts/test-check-docs.sh`, `bash scripts/test-routing.sh`, `bash evals/run.sh` | the human |
| Performance | n/a — no service, no latency budget; the whole suite is seconds | — | — |
| Security | no secrets in a document; never overwrite an existing `scripts/check-docs.sh` or a skill the project already had | `install.sh` refusing, the `## Stop` of each skill | the human |
| Compatibility | a skill may be renamed only with the README uninstall line and a note in `docs/PROJECT.md`; installed symlinks must not dangle silently | `bash scripts/test-install.sh` | the human |

## Never
- let the rank-1 routing rate fall below the floor in
  `scripts/check-routing-rank.mjs`, or lower the floor, without a line
  here saying why
- delete a fixture, a skill section or a heading to make `check.sh` pass
- raise the 20-line inline bound (a table or fenced block longer than 20 lines in
  a `SKILL.md` must move to `references/`, and shared copies stay byte-identical),
  drop a forbidden token, or remove a rule without a line here saying why. The
  80-line cap was replaced on 2026-12-16 (ADR-0013) because it kept thresholds
  and decision tables out, while unbounded inline tables cost every session their
  tokens.
- add a co-author line or an AI signature to a commit, unless the project or the
  platform requires a disclosure trailer. That project edits its own
  `.githooks/commit-msg` and says so in its `docs/GIT.md`; the shipped hook
  refuses every one, so the exception is never silent.
- copy `check-docs.sh` into a second place instead of keeping one rule set

## When a check is red
The fix is in the skill or the document, not in the checker. A rule changes only
in `scripts/check.sh` and `docs/specs/markdown-check.md` together, with the reason
written down and the human's agreement.
