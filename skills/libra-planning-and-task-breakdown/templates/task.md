---
title: <feature name>
updated: YYYY-MM-DD
spec: ../specs/<slug>.md
plan: ../plans/<date>_<slug>.md
# issue: <issue number> — only when PROJECT.md has `issues: on`
---
# <feature name>

Stopped at: <task and stop point, or "not started">

## Checkpoint — after <T1>
<the command that must be green, or what must be observable before the next task>

- [ ] **T1 — <task name>**
      Done means: <one command or one observation>
      Touches: `<path>`
      Detail: [T1](../plans/<date>_<slug>.md#task-1)
- [ ] **T2 — <task name>**
      Done means: <...>
      Touches: `<path>`
      Depends on: T1
      Detail: [T2](../plans/<date>_<slug>.md#task-2)
