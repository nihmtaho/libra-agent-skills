# Examples: libra-code-review-and-quality

Concrete review output that proves a claim with the project's own command.

## Good

```text
$ bash scripts/test.sh
...
12 passed, 0 failed

Content verdict: clear for merge (not a merge PASS; libra-pr-review gives that
in a fresh session).

Findings:
- Required — tests: the new error branch has no failure-path test.
- Nit — readability: `tmp` is the parsed response; rename it `transfer`.

I ran the exact ## Run & verify command above. I did not edit code.
```

## Avoid

```text
Looks good to me.
The relevant unit tests pass.
I fixed the failing assertion so the suite is green now.
```

A skipped test is not a pass, a green suite with a lowered bar is a finding,
and the reviewer changes no code.
