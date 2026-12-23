# Examples: libra-interview-me

Concrete shape of question zero and one-question turns.

## Good

```text
User: "Make onboarding better."
Agent: "You want new users to reach their first useful action faster. Is that
       right? GUESS: the first-run empty state is the friction — because the
       dashboard currently opens with no prompt."

User: "Yes, the empty state."
Agent: "What do users do today when they land on that empty dashboard?"
```

At the end, write the four-line summary and ask "anything wrong in this?":

```text
Goal: new users reach a first created project in their first session.
Use cases: open dashboard -> pick a starter -> create project.
Acceptance: a new user creates a project without leaving the empty state.
Could make this wrong: users arrive with a project already imported.
```

## Avoid

```text
- Sending six questions in one message.
- Writing a spec, branch or code during the interview.
- Filling a missing answer with a plausible guess, or closing without an
  explicit yes ("whatever you think" means offer two concrete options).
```

One question per turn; cap at eight; hand off to `libra-idea-refine` only when
more than one direction is alive.
