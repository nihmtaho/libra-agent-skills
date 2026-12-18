# Performance checklist

Measure before changing code, and keep only changes that beat run-to-run noise.
A request to make something faster starts from a baseline command, a workload
and a machine; without all three it is a guess. Use alongside
`libra-debugging-and-error-recovery` for a target and
`libra-frontend-ui-engineering` for budgets.
Last reviewed: 2026-12-16

## Core Web Vitals

- LCP: good under 2.5s, poor over 4.0s.
- INP: good under 200ms, poor over 500ms.
- CLS: good under 0.1, poor over 0.25.

## Method: MEASURE -> IDENTIFY -> FIX -> VERIFY -> GUARD

1. MEASURE: same command, same workload, same machine; keep the number.
2. IDENTIFY: profile or query plan must name the hot path; no guessing.
3. FIX: change the named cause only.
4. VERIFY: rerun the same measurement; a neutral result is a revert.
5. GUARD: keep a test or budget that catches regression, and record every
   attempt in the ledger, including the ones reverted and why.

If TTFB is over 800ms, diagnose DNS, TLS and server time before touching code.

## Database

- N+1 queries: replace with a join or include; lists always paginate.
- Run EXPLAIN ANALYZE. A Seq Scan on a large table means a missing index. A row
  estimate off by an order of magnitude means run ANALYZE first; it does not
  call for a new index.
- Composite index: equality columns before range and sort columns. If the plan
  does not change after adding an index, revert it.
- Connection pool: one pool per process; instances times pool max must stay
  under the server's connection limit. Serverless goes through PgBouncer or RDS
  Proxy; never raise the database max to fit.
- Cache keys include tenant, viewer, locale and permissions. Choose one
  invalidation strategy and write down the staleness it allows. Protect against
  stampede, give negative results a shorter TTL, and never cache balances,
  permissions or checkout state.

## Browser budgets

- JavaScript under 200KB gzipped, CSS under 50KB; API p95 under 200ms.
- Every image declares width and height; the LCP image gets
  `fetchpriority="high"`; below-the-fold images load lazily.
- Fonts in WOFF2 with `font-display: swap`, 2-3 families and weights total.
