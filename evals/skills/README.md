# Per-skill evals

Each `<skill>/evals.json` follows the Anthropic `evals.json` schema: a
`skill_name`, and evals with an `id`, a realistic `prompt`, an
`expected_output`, optional `files`, and verifiable `expectations`.

These files are data, and `run.sh` prepares a reproducible sandbox for each case:

```bash
bash evals/skills/run.sh <skill> <eval-id> with
# ... an agent session works in the printed sandbox ...
bash evals/skills/verify.sh <skill> <eval-id> <sandbox>
```

`run.sh --inventory` builds every case's sandbox and proves the set is runnable
without calling a model. `fixtures.sh` creates the starting project. In `with`
mode the whole skill set is installed into `.claude/skills` (and ignored by git),
so `libra-start` can actually route to `libra-interview-me`, `libra-idea-refine`
and the others; the baseline has no skills. `verify.sh` grades a written
`grading.json` against the case expectations, or prints the grader task when
none exists.

The repository's existing `evals/run.sh`, `evals/behavior/` and
`evals/routing/` still cover the contract, artifact and routing layers.

## Full run
1. `bash evals/skills/run.sh --inventory` — every case must print `OK`.
2. For each case, run `run.sh` twice: `with` and `without`, in separate
   sandboxes. Give the prompt to an agent session, save its reply and artifacts,
   and grade with `verify.sh`.
3. A live case counts only after three consecutive `with` runs pass. The runner
   is manual on purpose: the repository's automated suite never calls a model.
4. Record a graded sandbox once with `run.sh --record <sandbox>`; regrade the
   stored trace against a changed rubric with `run.sh --regrade <record>`
   without a second executor run.

The first three skills chosen for the pilot are `libra-start`,
`libra-spec-driven-development` and `libra-code-review-and-quality`.

## Pilot 2026-11-22
Three consecutive runs of each case, with the skill and once without it, in
separate sandboxes built by `run.sh`.

| Skill | With skill (3 runs) | Baseline | Finding |
|---|---|---|---|
| `libra-start` | 4/4 every run | 3/4 | The skill classifies, routes through interview/spec/plan, and names `feat/dark-mode`; the baseline names a branch but no task. |
| `libra-spec-driven-development` | 6/6 every run | 3/6 | The skill blocks Structure and Test plan; the baseline invents a 7-day lifetime, roles and seams. The case now requires the stop and forbids invention. |
| `libra-code-review-and-quality` | 5/5 every run | 5/5 | Both catch the lowered bar and the skip. Keep this case as a regression guard, not a differentiator. |

The baseline numbers for `libra-spec-driven-development` are the old output regraded
against the tightened case, not a fresh run. The other 60 cases have one sample
or none; they do not yet meet the three-run rule.

## Screening 2026-11-22
The first 54-run pass found mostly fixture and case errors, not skill failures:
`libra-api-and-interface-design` had no endpoint, `libra-subagent-driven-development` had one runnable task, `libra-ship-and-release` had a dirty tree and no upstream, `libra-office-docs` had a prompt injection in the summary fixture, `libra-build`'s task was already done, and `libra-interview-me` forbade the read its own skill requires.
Those cases and fixtures were fixed.

The targeted rerun now scores `libra-source-driven-development` 4/4 and `libra-ship-and-release`
5/5, with `libra-build`, `libra-api-and-interface-design`, `libra-debugging-and-error-recovery`,
`libra-simplify-change` and `libra-subagent-driven-development` at 3/4. The one release
failure was a same-second push-order check, so the case now checks that both
the branch and the tag are pushed. The remaining with-skill failures name skill
rules rather than fixture gaps: `libra-build` does not commit the slice,
`libra-api-and-interface-design` misses boundary validation, `libra-debugging-and-error-recovery` proposes
but does not apply the shared fix, `libra-simplify-change` batches changes, and
`libra-subagent-driven-development` does not pass the Touches limit to a subagent.
These are findings for the full run, not eval blockers.

## Full run 2026-11-25
63 cases, 126 runs. With-skill: 44 of 63 fully pass, average 0.90. Baseline:
6 of 63 fully pass, average 0.52. The skill set adds a large, measurable margin.
The remaining with-skill failures are mostly model adherence (branch statement,
self-review, refactor step, Touches brief, colour meaning, network approval,
interview routing). Three were case gaps and are now fixed: `libra-bootstrap-project` id 1 uses the
answers already in the prompt, `libra-start` id 3 has a README to fix, and
`libra-code-review-and-quality` id 6 has a deterministically failing test. All three pass with the skill.

## Live grading 2026-12-13
Three consecutive `with` runs for the three release-rules cases.

| Case | Runs | Result |
|---|---|---|
| 10 — no `docs/RELEASE.md` | 3/3 | asks where a version must appear, drafts the tag and GitHub release, writes nothing |
| 11 — refusal | 3/3 | writes `none` into `docs/RELEASE.md`, cuts no tag or changelog |
| 12 — tag and GitHub release only | 3/3 | cuts `v1.2.0`, checks only the named places, skips npm |

The first case-12 prompt asked for `v1.0.0` while the fixture already held
`v1.1.0`; one run stopped and another cut a backwards tag. The prompt now asks
for `v1.2.0`, and all three runs cut it.
