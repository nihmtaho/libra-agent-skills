# Examples: libra-doubt-driven-development

Concrete shapes of the five rungs and a useful objection.

## Good

```text
CLAIM:   The in-memory limiter is safe when the worker runs single-threaded.
EXTRACT: Assumes one process, no second writer, and no async overlap.
DOUBT:   Ask a fresh context only the claim and its inputs: "What is the strongest
         case against this claim?" Do not send your conclusion.
RECONCILE:
  - Refuted: a second worker process exists -> narrow claim to one process.
  - Open: async retry can re-enter the limiter -> not settled yet.
STOP: one open objection remains; do not say "probably fine".
```

## Avoid

```text
"I checked it myself and I think it is safe."
"Please confirm my answer: the limiter is safe, right?"
"Probably fine, let's ship."
```

A fresh context must never receive your preferred answer, and a proof without a
stated domain proves nothing.
