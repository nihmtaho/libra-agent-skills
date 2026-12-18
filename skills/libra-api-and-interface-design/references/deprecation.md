# Deprecation

Deprecation is a migration, not an announcement. Know why you are removing
something, who still uses it and how they move before saying it is deprecated.

## Five questions before deprecating

1. What is replaced, and is the replacement complete?
2. Who still calls it, and how do we know?
3. What is the removal date, and what happens if they miss it?
4. What is the migration guide and tooling?
5. Who supports users during the transition?

## Advisory by default

Default to advisory: a notice with a replacement and no forced break. Make a
deprecation compulsory only with all four: a deadline, tooling or a migration
path, updated docs, and support for users who cannot migrate yet.

## The Churn Rule

Either migrate the users yourself or ship compatibility. Announcing a breaking
removal while doing neither is churn.

## Notice template
- Status: deprecated or removal date.
- Replacement: the new path and its documentation.
- Removal date: exact version or date.
- Reason: one line, honest.
- Migration guide: concrete steps or command.

## Remove only when measured

Remove only after usage is measured at zero with metrics, logs or dependency
analysis. A guess from silence is not zero usage.

## Expand and contract worked example
Adding a required field to an existing API:
1. Expand: add the nullable column or field; old clients still work.
2. Dual-write both old and new paths.
3. Backfill in batches off the hot path; make it idempotent.
4. Switch reads to the new path behind a flag.
5. Contract in a separate deploy: drop the old path once reads measure zero.

Create indexes concurrently (`CREATE INDEX CONCURRENTLY`); every migration ships with a tested `down` step before merge.
