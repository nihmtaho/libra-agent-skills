# Examples: libra-idea-refine

Concrete shape of a compact idea document after the interview.

## Good

```markdown
## Problem
New users open the dashboard and never reach the first useful action.
Core that must feel great: creating the first project in under a minute.

Three ways to improve the core (human picked #1):
1. One-click starter template.
2. Inline sample project.
3. Guided empty state.

## Options considered
1. One-click starter templates — cost: build three templates; assumes: users
   know what they want to create. Chosen.
2. Guided empty state — cost: onboarding copy; assumes: users need a prompt.
   Runner-up; wins if templates cannot be maintained.
3. Inline sample project — cost: seed and demo data; assumes: people learn from
   an example. Killed: overlaps the starter direction at more cost and does not
   cut first-project time.
4. Remove the empty state and open a blank editor — cost: one layout change;
   assumes: an empty canvas is enough. Killed: guidance disappears and the
   drop-off stays at its current level (the remove-something option).
5. Full-screen guided wizard before the dashboard — cost: a multi-step flow;
   assumes: users need hand-holding. Killed: adds screens before the first
   project, the opposite of faster (the opposite-move option).

## Chosen direction
Offer three starter templates on the empty dashboard; runner-up is the guided
empty state, which wins if templates cannot be maintained.

## Not doing
No guided tour, no wizard, and no seed data before the first project.

## Riskiest assumption
Users already know what they want to create.

## Cheapest test
Ask five new users to pick a template before building it; if they cannot choose,
switch to the guided empty state.
```

Each option has one line of cost and assumptions; one line per death.

## Avoid

```text
- Jumping straight to the first idea and polishing it.
- Killing an option because it "feels worse" with no assumption or evidence.
- Picking for the human when they have not chosen, or skipping the riskiest
  assumption and its cheapest test.
```

If the problem cannot be stated without the solution inside it, go back to
`libra-interview-me`.
