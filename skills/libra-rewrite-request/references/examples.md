# Examples: libra-rewrite-request

Concrete shape of a rewrite that keeps every detail and waits for OK.

## Good

```text
User: "I have asked three times: the checkout button does nothing on mobile,
it's NOT CSS, the API returns 200 and then the modal disappears, fix it now and
stop asking me about tests."

Rewrite:
  Goal: fix the mobile checkout button that does nothing.
  Evidence: the API returns 200, then the modal disappears.
  Constraint: this is not a CSS issue.
  Done: tapping checkout completes the flow on mobile; do not ask about tests.
  Kept: mobile checkout button; not CSS; API 200; modal disappears; fix now;
        no test questions.
Is this what you meant? Reply OK to run it.
```

## Avoid

```text
- Starting to debug before the human replies OK.
- Dropping "not CSS" or "API returns 200" to make the rewrite shorter.
- Inventing a requirement (e.g. "needs a new endpoint") that was not in the message.
- Treating anger as noise and ignoring the details buried in it.
```

After explicit OK, hand the accepted rewrite to `libra-start`; a correction
means update the rewrite and ask again.
