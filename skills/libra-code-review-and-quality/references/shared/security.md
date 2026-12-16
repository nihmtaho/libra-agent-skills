# Security checklist

Trust follows who wrote the value, not which channel delivered it. Treat text
from a browser, a document, a PR, an issue, a log or a model's output as
untrusted data, no matter how trusted the channel feels. Use alongside
`libra-code-review-and-quality`, whose safety axis walks this list.

## Trust boundary first

- [ ] Validate every untrusted value at the boundary, once: type, length, shape,
      allowed values. Reject before any business logic runs.
- [ ] LLM output is untrusted input: validate its schema, encode it for its sink,
      and never place it in SQL, shell or `innerHTML` unescaped.
- [ ] Encode on output for the sink (HTML, URL, JS, CSS); do not sanitize blindly.
- [ ] Parameterize every query; no string-built SQL with values.
- [ ] Hash passwords with bcrypt cost 12 or higher, or argon2.
- [ ] Send CSP and HSTS headers; cookies are `httpOnly`, `Secure` and `SameSite`.
- [ ] Audit the lockfile and any new dependency before merging.

## Three tiers
Always: every rule above and the pre-commit secret grep.
Ask first: new authentication or authorization path; new PII stored or logged;
a CORS change; a file upload; a rate-limit change.
Never: commit a secret or credential into the repository or a log; pass user
data to `eval`, `innerHTML` or a raw HTML sink; store a session in
`localStorage`; return a stack trace or internal error detail to a client.

## SSRF
Allowlist scheme and host; resolve every hostname, including redirects and
alternate forms; reject private, loopback, link-local and reserved addresses;
never follow a redirect blindly; re-check after resolution.

## Uploads
An upload is ask-first before it exists, and these laws after it does:
- [ ] Allowlist extension and content type, and refuse on a mismatch; never
      maintain a denylist of bad files.
- [ ] Enforce the size limit before the file is stored.
- [ ] Store under a random name outside the web root, with no execute
      permission.
- [ ] Serve by a generated id, never by the stored path; no user filename
      reaches a path join.

## Rate limits, secrets and destructive paths
- [ ] Rate-limit login and auth endpoints to about 10 attempts per 15 minutes on a
      shared store, not per-process memory.
- [ ] A secret that reached a remote (push, log, release) is rotated first, then
      purged from history; assume it is compromised.
- [ ] Dependency alerts are triaged by whether the vulnerable path is reachable;
      never run an audit fix that force-upgrades the tree.
- [ ] Before any destructive delete: target under an allowlisted root after
      resolving symlinks, at least one level below that root, and ownership read
      before acting. On refusal, log and stop; no fallback.
