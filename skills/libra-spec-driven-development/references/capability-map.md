# Capability map

Use when a request names several capabilities at once and one spec would hide
the seams. Recognize the case when all three hold:
1. the request names two or more distinct user outcomes;
2. each outcome has its own data or lifecycle;
3. the outcomes change for different reasons or can ship separately.

## Map table

Write one row per module, with a kebab-case id that never changes:

| module id | responsibility | depends on |
|---|---|---|
| user-auth | signs in and issues sessions | - |
| billing | charges and invoices | user-auth |

- One responsibility per module id; if a row needs "and", split it.
- Dependencies name module ids from this table only.
- The map is approved by the human before any module spec is written.

## Build order

Order modules so every module comes after its dependencies. Cite the order as
`1. <id> -> 2. <id>`. A dependency with no edge in the map is missing.

## Rules

- No cycles: two modules that depend on each other are one module.
- Each interface lives in the provider module's spec, not the consumer's.
- Each module gets its own spec (`docs/specs/<id>.md`) and task file.
- A new module or changed dependency updates this map in the same change.
