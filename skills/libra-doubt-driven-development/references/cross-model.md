# Cross-model doubt

Use when a second model is offered to challenge a claim, or when objections
keep returning without converging.

## Reconcile precedence

Take objections in this order; stop at the first that applies:
1. The objection misread the contract: correct the contract in one line.
2. The objection is valid and actionable: fix it and run another doubt loop.
3. The objection is valid but a trade-off: record the trade-off and who chose.
4. The objection is noise: note it and ask what the contract is missing that
   let noise look like a finding.

Bound the loop at three cycles, then escalate to the human. There is no fourth
cycle. If two cycles produce substantive findings but zero actionable ones, the
doubt has become theater: stop and escalate with both findings.

## Cross-model offer protocol (interactive only)

1. List the available CLIs the human could run (for example `claude`, `codex`,
   `gemini`) and ask which one.
2. Preflight it: `which <cli>` and `<cli> --version`.
3. Confirm the exact invocation and authentication with the human each time;
   never assume a stored login.
4. Pass the prompt on stdin or a heredoc; never interpolate untrusted text
   into shell arguments.
5. Require a read-only sandbox for the reviewer: it inspects, never edits.
6. If the CLI fails, surface its error; do not fall back silently to yourself.
7. If the human skips the cross-model step, say in one line that it was
   skipped.
