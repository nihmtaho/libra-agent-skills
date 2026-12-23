# Examples: libra-bootstrap-project

Concrete shapes for bootstrapping state, agent rules and the handoff README.

## Good

```text
User: "New CLI that tracks my reading list. For me. Git with trunk-based
       branching."
Reply:
  The three questions are answered, so I will write:
  - docs/PROJECT.md: six sections from the template, Next says no git history
  - AGENTS.md: from references/agents-md.md, under 200 lines
  - README.md: what it is, how to run and test, where to start
  - CLAUDE.md: contains @AGENTS.md
```

```markdown
## Taste & glossary
- Taste — <only what the human actually said; otherwise a line saying none yet>
- Glossary — reading streak: consecutive days with at least one finished book
```

## Avoid

```text
- Marking a feature `done` with no code, test or path into it.
- Copying AGENTS.md into CLAUDE.md instead of importing it.
- Inventing a quality bar, ADR or spec the human did not ask for.
- Writing a long README that copies docs/PROJECT.md.
```

On an old repo, improve the existing files in a diff and never overwrite a rule
the human wrote.
