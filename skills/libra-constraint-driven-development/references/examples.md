# Examples: libra-constraint-driven-development

Concrete shape of the quality bar and how a red check is handled.

## Good

```markdown
<!-- docs/CONSTRAINTS.md -->
| Area | Bar | Proven by | Who can lower it |
|---|---|---|---|
| Tests | no skipped tests; coverage >= 80% | `bash scripts/test.sh` | the human |

## Never
- delete or skip a test to get green
```

```text
$ bash scripts/test.sh
FAIL: upload_test skipped; 39 tests ran, expected 40.

The fix belongs in the upload code. I did not skip, delete or loosen the test.
```

## Avoid

```text
- Deleting the failing test or marking it skip to get a green suite.
- Lowering the threshold from 80% to 70% without updating CONSTRAINTS.md.
- Saying "the bar is generally good" without a command that proves it.
```

If the bar is genuinely wrong, change `docs/CONSTRAINTS.md` in the same change
with the human's name and today's date.
