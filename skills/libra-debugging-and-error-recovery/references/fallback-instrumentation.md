# Fallback and instrumentation

When a failure cannot be localized yet, keep the app usable and gather the
evidence that will locate it. Instrumentation is temporary unless listed below.

## Safe fallback

- On a recoverable failure return a safe default and log a warning; do not
  crash the process or hide the failure silently.
- Show an empty state in the UI with a retry; never render partial data as if
  it were complete.
- A fallback that changes a stated invariant is not safe: fail loudly instead.

## When to add instrumentation

Add a log, metric or trace when:
- the failure cannot be localized to one layer;
- it is intermittent or timing-dependent;
- it crosses several components or services.

Log the error signature, the request or operation id, and the decision taken.
Never log secrets, personal data or a whole request/response body.

## When to remove it

Remove temporary instrumentation when:
- the cause is fixed and a regression test guards it;
- it is development-only and not useful in production;
- it contains sensitive data — removal is mandatory and immediate.

Keep permanently only:
- error boundaries that prevent a blank screen;
- error reporting with request or trace context;
- performance metrics on key user flows.
