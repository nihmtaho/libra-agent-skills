#!/usr/bin/env bash
# Fixtures for scripts/check-docs.sh: one broken document per rule, plus the
# documents that must stay clean (the shipped templates and this repo's docs).
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
check="$root/scripts/check-docs.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fail=0

doc() { mkdir -p "$tmp/$(dirname "$1")"; cat > "$tmp/$1"; }

expect_fail() { # <label> <text the output must contain> <file...>
  label=$1 want=$2
  shift 2
  if out=$(bash "$check" "$@" 2>&1); then
    echo "FAIL $label: expected a failure, got exit 0"
    fail=1
  else
    case "$out" in
      *"$want"*) ;;
      *) echo "FAIL $label: no '$want' in: $out"; fail=1 ;;
    esac
  fi
}

expect_clean() { # <label> <file...>
  label=$1
  shift
  out=$(bash "$check" "$@" 2>&1)
  [ -z "$out" ] || { echo "FAIL $label: $out"; fail=1; }
}

doc docs/specs/no-frontmatter.md <<'EOF'
# title

body
EOF
expect_fail "no frontmatter" "no frontmatter" "$tmp/docs/specs/no-frontmatter.md"

doc docs/specs/open-frontmatter.md <<'EOF'
---
title: t
updated: 2026-11-16
# title

```

body
EOF
expect_fail "frontmatter not closed" "frontmatter not closed" "$tmp/docs/specs/open-frontmatter.md"

doc docs/specs/no-title.md <<'EOF'
---
title:
updated: 2026-11-16
---
# title

## Problem
x

## Use cases
x

## Acceptance criteria
x

## Out of scope
x
EOF
expect_fail "empty title" "empty or missing title" "$tmp/docs/specs/no-title.md"

doc docs/specs/bad-date.md <<'EOF'
---
title: t
updated: 16/11/2026
---
# title

## Problem
x

## Use cases
x

## Acceptance criteria
x

## Out of scope
x
EOF
expect_fail "bad date" "updated is not YYYY-MM-DD" "$tmp/docs/specs/bad-date.md"

doc docs/specs/two-h1.md <<'EOF'
---
title: t
updated: 2026-11-16
---
# one

## Problem
x

# two

## Use cases
x

## Acceptance criteria
x

## Out of scope
x
EOF
expect_fail "two H1" "expected one H1" "$tmp/docs/specs/two-h1.md"

doc docs/specs/body-first.md <<'EOF'
---
title: t
updated: 2026-11-16
---
text before the title

# title

## Problem
x

## Use cases
x

## Acceptance criteria
x

## Out of scope
x
EOF
expect_fail "body before H1" "first body line is not the H1" "$tmp/docs/specs/body-first.md"

doc docs/specs/empty-heading.md <<'EOF'
---
title: t
updated: 2026-11-16
---
# title

## Problem
x

##
x

## Use cases
x

## Acceptance criteria
x

## Out of scope
x
EOF
expect_fail "heading with no text" "heading with no text" "$tmp/docs/specs/empty-heading.md"

doc docs/adr/0002-empty.md <<'EOF'
---
title: t
updated: 2026-11-16
---
# t

## Decision

## Context
x

## Rejected options
x

## Consequences
x
EOF
expect_fail "empty section" "empty section under ## Decision" "$tmp/docs/adr/0002-empty.md"

doc docs/specs/odd-fence.md <<'EOF'
---
title: t
updated: 2026-11-16
---
# title

## Problem
x

## Use cases
```bash
ls
## Acceptance criteria
x

## Out of scope
x
EOF
expect_fail "unclosed fence" "unclosed code fence" "$tmp/docs/specs/odd-fence.md"

doc docs/specs/broken-link.md <<'EOF'
---
title: t
updated: 2026-11-16
---
# title

## Problem
see [the spec](nope.md)

## Use cases
x

## Acceptance criteria
x

## Out of scope
x
EOF
expect_fail "broken link" "link target not found: nope.md" "$tmp/docs/specs/broken-link.md"

doc docs/specs/table-no-separator.md <<'FIX'
---
title: t
updated: 2026-11-16
---
# t

## Problem
| Feature | Status |
| one | done |

## Use cases
x

## Acceptance criteria
x

## Out of scope
x
FIX
expect_fail "table without a separator" "table has no valid separator row" \
  "$tmp/docs/specs/table-no-separator.md"

doc docs/specs/table-separated.md <<'FIX'
---
title: t
updated: 2026-11-16
---
# t

## Problem
| Feature | Status |
|---|---|
| one | done |

## Use cases
x

## Acceptance criteria
x

## Out of scope
x
FIX
expect_clean "table with a separator" "$tmp/docs/specs/table-separated.md"

doc docs/specs/table-in-fence.md <<'FIX'
---
title: t
updated: 2026-11-16
---
# t

## Problem
```text
| Feature | Status |
| one | done |
```

## Use cases
x

## Acceptance criteria
x

## Out of scope
x
FIX
expect_clean "table inside a fence" "$tmp/docs/specs/table-in-fence.md"

doc docs/specs/table-in-indented-fence.md <<'FIX'
---
title: t
updated: 2026-11-16
---
# t

## Problem
  ```text
  | Feature | Status |
  | one | done |
  ```

## Use cases
x

## Acceptance criteria
x

## Out of scope
x
FIX
expect_clean "table inside a fence indented two spaces" \
  "$tmp/docs/specs/table-in-indented-fence.md"

doc docs/specs/table-in-indented-fence-col0.md <<'FIX'
---
title: t
updated: 2026-11-16
---
# t

## Problem
  ```text
| Feature | Status |
| one | done |
  ```

## Use cases
x

## Acceptance criteria
x

## Out of scope
x
FIX
expect_clean "column-0 rows inside a fence indented two spaces" \
  "$tmp/docs/specs/table-in-indented-fence-col0.md"

doc docs/specs/table-pipe-separator.md <<'FIX'
---
title: t
updated: 2026-11-16
---
# t

## Problem
| Feature | Status |
|

## Use cases
x

## Acceptance criteria
x

## Out of scope
x
FIX
expect_fail "a row of pipes is not a separator" "table has no valid separator row" \
  "$tmp/docs/specs/table-pipe-separator.md"

doc docs/specs/table-in-code-block.md <<'FIX'
---
title: t
updated: 2026-11-16
---
# t

## Problem
    | Feature | Status |
    | one | done |

## Use cases
x

## Acceptance criteria
x

## Out of scope
x
FIX
expect_clean "table inside a four-space code block" "$tmp/docs/specs/table-in-code-block.md"

doc docs/specs/table-bad-separator.md <<'FIX'
---
title: t
updated: 2026-11-16
---
# t

## Problem
| Feature | Status |
| - - - | --- |

## Use cases
x

## Acceptance criteria
x

## Out of scope
x
FIX
expect_fail "separator with spaces inside a cell" "table has no valid separator row" \
  "$tmp/docs/specs/table-bad-separator.md"

doc docs/specs/missing-section.md <<'EOF'
---
title: t
updated: 2026-11-16
---
# title

## Problem
x

## Use cases
x

## Acceptance criteria
x
EOF
expect_fail "spec missing Out of scope" "missing heading '## Out of scope'" "$tmp/docs/specs/missing-section.md"

doc docs/ideas/no-assumption.md <<'EOF'
---
title: t
updated: 2026-11-16
---
# t

## Problem
x

## Options considered
x

## Chosen direction
x

## Cheapest test
x
EOF
expect_fail "idea missing Riskiest assumption" "missing heading '## Riskiest assumption'" "$tmp/docs/ideas/no-assumption.md"

doc docs/CONSTRAINTS.md <<'EOF'
---
title: t
updated: 2026-11-16
---
# t

## Quality bar
x

## When a check is red
x
EOF
expect_fail "constraints missing Never" "missing heading '## Never'" "$tmp/docs/CONSTRAINTS.md"

doc skills/x/templates/spec.md <<'EOF'
---
title: <feature name>
updated: YYYY-MM-DD
---
# <feature name>

## Problem
<who hurts>

## Use cases
1. <what the user does>

## Acceptance criteria
- [ ] <one command>
EOF
expect_fail "template checked as a spec" "missing heading '## Out of scope'" "$tmp/skills/x/templates/spec.md"

doc docs/tasks/no-stopped-at.md <<'EOF'
---
title: t
updated: 2026-11-16
spec: ../specs/x.md
---
# t

## Checkpoint — after T1
green

- [ ] **T1 — x**
EOF
expect_fail "task without Stopped at" "missing 'Stopped at:'" "$tmp/docs/tasks/no-stopped-at.md"

doc docs/tasks/no-spec.md <<'EOF'
---
title: t
updated: 2026-11-16
---
# t

Stopped at: not started

## Checkpoint — after T1
green

- [ ] **T1 — x**
EOF
expect_fail "task without spec" "no spec: in frontmatter" "$tmp/docs/tasks/no-spec.md"

doc docs/tasks/no-box.md <<'EOF'
---
title: t
updated: 2026-11-16
spec: ../specs/x.md
---
# t

Stopped at: not started

## Checkpoint — after T1
green
EOF
expect_fail "task without checkbox" "no task checkbox" "$tmp/docs/tasks/no-box.md"

# A feature plan: the header, one task section, and no task field.
doc docs/specs/x.md <<'EOF'
---
title: x
updated: 2026-11-16
---
# x

## Problem
x

## Use cases
x

## Acceptance criteria
x

## Out of scope
x
EOF
doc docs/plans/2026-01-02_valid.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
one module

<a id="task-1"></a>
### Task 1: x

**Interfaces:** Consumes: none. Produces: x.

1. Write the test.
EOF
expect_clean "a valid feature plan" "$tmp/docs/plans/2026-01-02_valid.md"

doc docs/plans/2026-01-02_no-goal.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
one module

<a id="task-1"></a>
### Task 1: x

1. Write the test.
EOF
expect_fail "plan missing a required heading" "missing heading '## Goal'" \
  "$tmp/docs/plans/2026-01-02_no-goal.md"

doc docs/plans/2026-01-02_repeat.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
one module

<a id="task-1"></a>
### Task 1: x

Touches: `src/x`
EOF
expect_fail "plan repeats Touches" "plan repeats a task field: Touches" \
  "$tmp/docs/plans/2026-01-02_repeat.md"

doc docs/plans/2026-01-02_bold.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
one module

<a id="task-1"></a>
### Task 1: x

**Touches:** `src/x`
EOF
expect_fail "plan repeats a bold Touches" "plan repeats a task field: Touches" \
  "$tmp/docs/plans/2026-01-02_bold.md"

doc docs/plans/2026-01-02_bullet.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
one module

<a id="task-1"></a>
### Task 1: x

- Touches: `src/x`
EOF
expect_fail "plan repeats a bulleted Touches" "plan repeats a task field: Touches" \
  "$tmp/docs/plans/2026-01-02_bullet.md"

doc docs/plans/2026-01-02_quote.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
one module

<a id="task-1"></a>
### Task 1: x

> **Touches:** `src/x`
EOF
expect_fail "plan repeats a quoted bold Touches" "plan repeats a task field: Touches" \
  "$tmp/docs/plans/2026-01-02_quote.md"

doc docs/plans/2026-01-02_star-box.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
one module

<a id="task-1"></a>
### Task 1: x

* [ ] x
EOF
expect_fail "plan carries an asterisk checkbox" "plan carries a task checkbox" \
  "$tmp/docs/plans/2026-01-02_star-box.md"

doc docs/plans/2026-01-02_wide-checkpoint.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
one module

##  Checkpoint

`bash scripts/test.sh` exits 0.

<a id="task-1"></a>
### Task 1: x

1. Write the test.
EOF
expect_fail "plan carries a wide-spaced checkpoint" "plan carries a task checkpoint" \
  "$tmp/docs/plans/2026-01-02_wide-checkpoint.md"

doc docs/plans/2026-01-02_titled-checkpoint.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
one module

## Checkpoint — after T1

`bash scripts/test.sh` exits 0.

<a id="task-1"></a>
### Task 1: x

1. Write the test.
EOF
expect_fail "plan carries a titled checkpoint" "plan carries a task checkpoint" \
  "$tmp/docs/plans/2026-01-02_titled-checkpoint.md"

doc docs/plans/2026-01-02_quoted-box.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
one module

<a id="task-1"></a>
### Task 1: x

> - [ ] x
EOF
expect_fail "plan carries a quoted checkbox" "plan carries a task checkbox" \
  "$tmp/docs/plans/2026-01-02_quoted-box.md"

doc docs/plans/2026-01-02_quoted-checkpoint.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
one module

> ## Checkpoint

`bash scripts/test.sh` exits 0.

<a id="task-1"></a>
### Task 1: x

1. Write the test.
EOF
expect_fail "plan carries a quoted checkpoint heading" "plan carries a task checkpoint" \
  "$tmp/docs/plans/2026-01-02_quoted-checkpoint.md"

doc docs/plans/2026-01-02_bold-box.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
one module

<a id="task-1"></a>
### Task 1: x

**- [ ] x**
EOF
expect_fail "plan carries a bold-wrapped checkbox" "plan carries a task checkbox" \
  "$tmp/docs/plans/2026-01-02_bold-box.md"

doc docs/plans/2026-01-02_bold-checkpoint.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
one module

**## Checkpoint**

`bash scripts/test.sh` exits 0.

<a id="task-1"></a>
### Task 1: x

1. Write the test.
EOF
expect_fail "plan carries a bold-wrapped checkpoint heading" "plan carries a task checkpoint" \
  "$tmp/docs/plans/2026-01-02_bold-checkpoint.md"

doc docs/plans/2026-01-02_gap-anchor.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
x

<a id="task-1"></a>

### Task 1: x

1. Write the test.
EOF
expect_fail "an anchor separated from its heading by a blank line" \
  "anchor task-1 has no task heading" \
  "$tmp/docs/plans/2026-01-02_gap-anchor.md"

doc docs/plans/2026-01-02_bold-field.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
one module

<a id="task-1"></a>
### Task 1: x

**- Touches:** `src/x`
EOF
expect_fail "plan repeats a bold-wrapped list Touches" "plan repeats a task field: Touches" \
  "$tmp/docs/plans/2026-01-02_bold-field.md"

doc docs/plans/2026-01-02_emphasis-label.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
one module

<a id="task-1"></a>
### Task 1: x

**Touches**: `src/x`
EOF
expect_fail "plan repeats a Touches emphasized before the colon" \
  "plan repeats a task field: Touches" \
  "$tmp/docs/plans/2026-01-02_emphasis-label.md"

doc docs/plans/2026-01-02_inner-emphasis.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
one module

<a id="task-1"></a>
### Task 1: x

Done *means*: x
EOF
expect_fail "plan repeats an inner-emphasized Done means" \
  "plan repeats a task field: Done means" \
  "$tmp/docs/plans/2026-01-02_inner-emphasis.md"

doc docs/plans/2026-01-02_inner-colon.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
one module

<a id="task-1"></a>
### Task 1: x

Touches *:* `src/x`
EOF
expect_fail "plan repeats a Touches with the colon emphasized" \
  "plan repeats a task field: Touches" \
  "$tmp/docs/plans/2026-01-02_inner-colon.md"

# One forbidden label is one problem: a stale label must not spill onto the
# prose lines that follow it.
doc docs/plans/2026-01-02_one-fail.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
x

<a id="task-1"></a>
### Task 1: x

1. Write the test.

Touches: `src/x`

A colon: in prose.

Another line, with a colon: too.
EOF
out=$(bash "$check" "$tmp/docs/plans/2026-01-02_one-fail.md" 2>&1)
fails=$(printf '%s\n' "$out" | grep -c '^FAIL')
if [ "$fails" != 1 ] || ! printf '%s' "$out" | grep -q 'plan repeats a task field: Touches'; then
  echo "FAIL a forbidden label reported $fails FAILs, expected 1: $out"
  fail=1
fi

doc docs/plans/2026-01-02_emphasis-heading.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
one module

## **Checkpoint — after T1**

`bash scripts/test.sh` exits 0.

<a id="task-1"></a>
### Task 1: x

1. Write the test.
EOF
expect_fail "plan carries a checkpoint emphasized inside the heading" \
  "plan carries a task checkpoint" \
  "$tmp/docs/plans/2026-01-02_emphasis-heading.md"

doc docs/plans/2026-01-02_link-label.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
[x](../specs/x.md)

<a id="task-1"></a>
### Task 1: x

1. Write the test.
EOF
expect_clean "a plan link whose label is x" \
  "$tmp/docs/plans/2026-01-02_link-label.md"

doc docs/plans/2026-01-02_checkpointing.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
one module

## Checkpointing strategy

Run the suite once per task.

<a id="task-1"></a>
### Task 1: x

1. Write the test.
EOF
expect_clean "a plan section merely named Checkpointing" \
  "$tmp/docs/plans/2026-01-02_checkpointing.md"

doc docs/plans/2026-01-02_checkpoint-prose.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
Checkpoint 1 proves the suite runs before T2.

## File Structure
one module

<a id="task-1"></a>
### Task 1: x

1. Write the test.
EOF
expect_clean "a plan whose prose starts with Checkpoint" \
  "$tmp/docs/plans/2026-01-02_checkpoint-prose.md"

doc docs/plans/2026-01-02_box.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
one module

<a id="task-1"></a>
### Task 1: x

- [ ] x
EOF
expect_fail "plan carries a checkbox" "plan carries a task checkbox" \
  "$tmp/docs/plans/2026-01-02_box.md"

doc docs/plans/2026-01-02_checkpoint.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
one module

## Checkpoint

`bash scripts/test.sh` exits 0.

<a id="task-1"></a>
### Task 1: x

1. Write the test.
EOF
expect_fail "plan carries a checkpoint" "plan carries a task checkpoint" \
  "$tmp/docs/plans/2026-01-02_checkpoint.md"

doc docs/plans/2026-01-02_no-task.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
one module
EOF
expect_fail "plan has no task section" "plan has no ### Task N: section" \
  "$tmp/docs/plans/2026-01-02_no-task.md"

doc docs/plans/2026-01-02-missing.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
one module

<a id="task-1"></a>
### Task 1: x

1. Write the test.
EOF
expect_fail "plan filename" "plan filename is not YYYY-MM-DD_desc.md" \
  "$tmp/docs/plans/2026-01-02-missing.md"

# A plan without spec: is history: the filename holds, the plan body is not checked.
doc docs/plans/2026-01-01_history.md <<'EOF'
---
title: history
updated: 2026-11-16
---
# history

## Notes
- [ ] an old checkbox
EOF
expect_clean "a historical plan is grandfathered" "$tmp/docs/plans/2026-01-01_history.md"

doc docs/tasks/fenced.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Done means: `bash scripts/test.sh` exits 0.
      Touches: `src/x`
      Depends on: none
      ```bash
      echo hi
      ```
EOF
expect_fail "task carries a fence" "task carries a code fence" "$tmp/docs/tasks/fenced.md"

doc docs/tasks/step.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Step 1: write the test
EOF
expect_fail "task carries a step" "task carries a plan step" "$tmp/docs/tasks/step.md"

doc docs/tasks/valid.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Done means: `bash scripts/test.sh` exits 0.
      Touches: `src/x`
      Depends on: none
EOF
expect_clean "a valid task" "$tmp/docs/tasks/valid.md"

doc docs/tasks/interfaces.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Interfaces: Consumes: none. Produces: x.
EOF
expect_fail "task repeats Interfaces" "task repeats a plan field: Interfaces" \
  "$tmp/docs/tasks/interfaces.md"

doc docs/tasks/step-bare.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Steps: write the test, run it.
EOF
expect_fail "task carries an unnumbered step" "task carries a plan step" \
  "$tmp/docs/tasks/step-bare.md"

doc docs/tasks/step-numbered.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      1. **Step 1** write the test
EOF
expect_fail "task carries a numbered step" "task carries a plan step" \
  "$tmp/docs/tasks/step-numbered.md"

doc docs/tasks/step-quoted.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      > 1. Write the test.
EOF
expect_fail "task carries a quoted numbered step" "task carries a plan step" \
  "$tmp/docs/tasks/step-quoted.md"

doc docs/tasks/step-bold-list.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      **- 1. Write the test.**
EOF
expect_fail "task carries a bold-wrapped numbered step" "task carries a plan step" \
  "$tmp/docs/tasks/step-bold-list.md"

doc docs/tasks/interfaces-bold-list.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      **- Interfaces:** none
EOF
expect_fail "task repeats a bold-wrapped Interfaces" "task repeats a plan field: Interfaces" \
  "$tmp/docs/tasks/interfaces-bold-list.md"

doc docs/tasks/emphasis-label.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      **Interfaces**: none
EOF
expect_fail "task repeats an Interfaces emphasized before the colon" \
  "task repeats a plan field: Interfaces" \
  "$tmp/docs/tasks/emphasis-label.md"

doc docs/tasks/emphasis-steps.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      **Steps**: write the test
EOF
expect_fail "task carries a Steps label emphasized before the colon" \
  "task carries a plan step" \
  "$tmp/docs/tasks/emphasis-steps.md"

doc docs/tasks/step-inner-emphasis.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Step *1*: write the test
EOF
expect_fail "task carries an inner-emphasized numbered step" \
  "task carries a plan step" \
  "$tmp/docs/tasks/step-inner-emphasis.md"

doc docs/tasks/prose.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan: ../plans/2026-01-02_valid.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

T1 lands when the suite passes.

- [ ] **T1 — x**
      Done means: x
      Touches: `src/x`
      Depends on: none
      Steps to reproduce a failure: run the checkpoint twice.
      - Step back and re-read the spec before finishing.
      **Detail:** [T1](./../plans/2026-01-02_valid.md#task-1 "why")
EOF
expect_clean "a task whose prose starts with Step" "$tmp/docs/tasks/prose.md"

doc docs/plans/2026-01-02_doublespec.md <<'EOF'
---
title: x
updated: 2026-11-16
spec:  ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
one module

<a id="task-1"></a>
### Task 1: x

1. Write the test.
EOF
expect_clean "a plan with a double-spaced spec:" \
  "$tmp/docs/plans/2026-01-02_doublespec.md"

doc docs/tasks/double-spec.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan: ../plans/2026-01-02_doublespec.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Done means: x
      Touches: `src/x`
      Depends on: none
      Detail: [T1](../plans/2026-01-02_doublespec.md#task-1)
EOF
expect_clean "a task linking a double-spaced spec: plan" \
  "$tmp/docs/tasks/double-spec.md"

# Anchor rules: a task heading needs an anchor with the same number, in order.
doc docs/plans/2026-01-02_noanchor.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

### Task 1: x

1. x
EOF
expect_fail "task heading without an anchor" "task heading has no anchor" \
  "$tmp/docs/plans/2026-01-02_noanchor.md"

doc docs/plans/2026-01-02_orphan.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

<a id="task-1"></a>

text
EOF
expect_fail "orphan anchor" "anchor task-1 has no task heading" \
  "$tmp/docs/plans/2026-01-02_orphan.md"

doc docs/plans/2026-01-02_mismatch.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

<a id="task-2"></a>
### Task 1: x

1. x
EOF
expect_fail "anchor for another task" "anchor task-2 precedes task 1" \
  "$tmp/docs/plans/2026-01-02_mismatch.md"

doc docs/plans/2026-01-02_order.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

<a id="task-2"></a>
### Task 2: x

1. x
EOF
expect_fail "task heading out of order" "task heading is out of order" \
  "$tmp/docs/plans/2026-01-02_order.md"

doc docs/plans/2026-01-02_duplicate.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

<a id="task-1"></a>
<a id="task-1"></a>
### Task 1: x

1. x
EOF
expect_fail "duplicate anchor" "duplicate anchor task-1" \
  "$tmp/docs/plans/2026-01-02_duplicate.md"

# A task linked to its plan: plan: and Detail: agree.
doc docs/tasks/with-plan.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan: ../plans/2026-01-02_valid.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Done means: `bash scripts/test.sh` exits 0.
      Touches: `src/x`
      Depends on: none
      Detail: [T1](../plans/2026-01-02_valid.md#task-1)
EOF
expect_clean "a task linked to its plan" "$tmp/docs/tasks/with-plan.md"

doc docs/tasks/wrong-anchor.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan: ../plans/2026-01-02_valid.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Done means: x
      Touches: `src/x`
      Depends on: none
      Detail: [T1](../plans/2026-01-02_valid.md#task-2)
EOF
expect_fail "Detail anchor for another task" "Detail: anchor is task-2, expected task-1" \
  "$tmp/docs/tasks/wrong-anchor.md"

doc docs/tasks/other-plan.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan: ../plans/2026-01-02_valid.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Done means: x
      Touches: `src/x`
      Depends on: none
      Detail: [T1](../plans/2026-01-02_noanchor.md#task-1)
EOF
expect_fail "Detail points at another plan" "Detail: points at another plan: ../plans/2026-01-02_noanchor.md" \
  "$tmp/docs/tasks/other-plan.md"

doc docs/tasks/no-detail.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan: ../plans/2026-01-02_valid.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Done means: x
      Touches: `src/x`
      Depends on: none
EOF
expect_fail "task plan: without Detail:" "task has plan: but no Detail: link" \
  "$tmp/docs/tasks/no-detail.md"

doc docs/tasks/detail-no-plan.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Done means: x
      Touches: `src/x`
      Depends on: none
      Detail: [T1](../plans/2026-01-02_valid.md#task-1)
EOF
expect_fail "Detail: without plan:" "Detail: without plan: in frontmatter" \
  "$tmp/docs/tasks/detail-no-plan.md"

doc docs/tasks/no-anchor.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan: ../plans/2026-01-02_noanchor.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Done means: x
      Touches: `src/x`
      Depends on: none
      Detail: [T1](../plans/2026-01-02_noanchor.md#task-1)
EOF
expect_fail "plan target has no anchor" "plan has no anchor task-1" \
  "$tmp/docs/tasks/no-anchor.md"

doc docs/tasks/historical-plan.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan: ../plans/2026-01-01_history.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Done means: x
      Touches: `src/x`
      Depends on: none
      Detail: [T1](../plans/2026-01-01_history.md#task-1)
EOF
expect_fail "plan target without spec:" "plan target has no spec: in frontmatter" \
  "$tmp/docs/tasks/historical-plan.md"

doc docs/tasks/missing-plan.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan: ../plans/2026-01-02_missing.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Done means: x
      Touches: `src/x`
      Depends on: none
      Detail: [T1](../plans/2026-01-02_missing.md#task-1)
EOF
expect_fail "plan target not found" "plan target not found: ../plans/2026-01-02_missing.md" \
  "$tmp/docs/tasks/missing-plan.md"

doc docs/tasks/empty-plan.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan:
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Done means: x
      Touches: `src/x`
      Depends on: none
EOF
expect_fail "empty plan: value" "plan: has no value" \
  "$tmp/docs/tasks/empty-plan.md"

doc docs/tasks/detail-outside.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan: ../plans/2026-01-02_valid.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

Detail: [T1](../plans/2026-01-02_valid.md#task-1)

- [ ] **T1 — x**
      Done means: x
      Touches: `src/x`
      Depends on: none
      Detail: [T1](../plans/2026-01-02_valid.md#task-1)
EOF
expect_fail "Detail outside a task" "Detail: outside a task" \
  "$tmp/docs/tasks/detail-outside.md"

doc docs/tasks/detail-no-link.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan: ../plans/2026-01-02_valid.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Done means: x
      Touches: `src/x`
      Depends on: none
      Detail: not a link
EOF
expect_fail "Detail has no link" "Detail: has no link" \
  "$tmp/docs/tasks/detail-no-link.md"

doc docs/tasks/detail-twice.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan: ../plans/2026-01-02_valid.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Done means: x
      Touches: `src/x`
      Depends on: none
      Detail: [T1](../plans/2026-01-02_valid.md#task-1)
      Detail: [T1](../plans/2026-01-02_valid.md#task-1)
EOF
expect_fail "two Detail lines under one task" "task T1 has more than one Detail: link" \
  "$tmp/docs/tasks/detail-twice.md"

doc docs/tasks/detail-label.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan: ../plans/2026-01-02_valid.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Done means: x
      Touches: `src/x`
      Depends on: none
      Detail: [T2](../plans/2026-01-02_valid.md#task-1)
EOF
expect_fail "Detail label names another task" "Detail: label is T2, expected T1" \
  "$tmp/docs/tasks/detail-label.md"

doc docs/tasks/detail-unbold.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan: ../plans/2026-01-02_valid.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Done means: x
      Touches: `src/x`
      Depends on: none
      Detail: [T1](../plans/2026-01-02_valid.md#task-1)

- [ ] T2 — y
      Done means: y
      Touches: `src/y`
      Depends on: T1
EOF
expect_fail "unbolded task entry without a Detail" "task T2 has no Detail: link" \
  "$tmp/docs/tasks/detail-unbold.md"

doc docs/tasks/detail-mid.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan: ../plans/2026-01-02_valid.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Done means: x
      Touches: `src/x`
      Depends on: none

- [ ] **T2 — y**
      Done means: y
      Touches: `src/y`
      Depends on: T1
      Detail: [T2](../plans/2026-01-02_valid.md#task-2)
EOF
expect_fail "a task missing a Detail before one that has it" "task T1 has no Detail: link" \
  "$tmp/docs/tasks/detail-mid.md"

doc docs/tasks/detail-underscored.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan: ../plans/2026-01-02_valid.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Done means: x
      Touches: `src/x`
      Depends on: none
      Detail: [T1](../plans/2026-01-02_valid.md#task-1)

- [ ] __T2 — y__
      Done means: y
      Touches: `src/y`
      Depends on: T1
EOF
expect_fail "an underscored task entry without a Detail" "task T2 has no Detail: link" \
  "$tmp/docs/tasks/detail-underscored.md"

doc docs/tasks/entry-quoted.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan: ../plans/2026-01-02_valid.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Done means: x
      Touches: `src/x`
      Depends on: none
      Detail: [T1](../plans/2026-01-02_valid.md#task-1)

> - [ ] **T2 — y**
>       Done means: y
>       Touches: `src/y`
EOF
expect_fail "a blockquoted task entry without a Detail" "task T2 has no Detail: link" \
  "$tmp/docs/tasks/entry-quoted.md"

doc docs/tasks/detail-multi-emphasis.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan: ../plans/2026-01-02_valid.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Done means: x
      Touches: `src/x`
      Depends on: none
      **_Detail_**: [T1](../plans/2026-01-02_valid.md#task-1)
EOF
expect_clean "a Detail wrapped in two emphasis layers" \
  "$tmp/docs/tasks/detail-multi-emphasis.md"

doc docs/tasks/plan-trailing-space.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan: ../plans/2026-01-02_valid.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Done means: x
      Touches: `src/x`
      Depends on: none
      Detail: [T1](../plans/2026-01-02_valid.md#task-1)
EOF
# The heredoc cannot carry the spaces a formatter would strip, so add them and
# assert they are really there; otherwise this fixture proves nothing.
perl -i -pe 's/^(plan: .*?)[ \t]*$/$1   / if /^plan:/' \
  "$tmp/docs/tasks/plan-trailing-space.md"
grep -qE 'plans/2026-01-02_valid\.md   $' "$tmp/docs/tasks/plan-trailing-space.md" ||
  { echo "FAIL the trailing-space fixture lost its spaces"; fail=1; }
expect_clean "a plan: value with trailing spaces" \
  "$tmp/docs/tasks/plan-trailing-space.md"

printf '%s\n' \
  '---' 'title: x' 'updated: 2026-11-16' 'spec: ../specs/x.md' \
  'plan:	../plans/2026-01-02_valid.md' '---' '# x' '' \
  'Stopped at: not started' '' '## Checkpoint' '' \
  '`bash scripts/test.sh` exits 0.' '' '- [ ] **T1 — x**' \
  '      Done means: x' '      Touches: `src/x`' '      Depends on: none' \
  '      Detail: [T1](../plans/2026-01-02_valid.md#task-1)' \
  > "$tmp/docs/tasks/plan-tab.md"
expect_clean "a plan: separated by a tab" "$tmp/docs/tasks/plan-tab.md"

doc docs/tasks/all-quoted.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan: ../plans/2026-01-02_valid.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

> - [ ] **T1 — x**
>       Done means: x
>       Touches: `src/x`
>       Depends on: none
>       Detail: [T1](../plans/2026-01-02_valid.md#task-1)
EOF
expect_clean "a task whose only entry is blockquoted" \
  "$tmp/docs/tasks/all-quoted.md"

doc docs/plans/2026-01-02_fenced-anchor.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
---
# x

## Goal
x

## Architecture
x

## Tech Stack
x

## Spec
[the spec](../specs/x.md)

## Global Constraints
x

## Review Focus
x

## File Structure
x

```text
<a id="task-1"></a>
```

### Task 1: x

1. Write the test.
EOF
doc docs/tasks/fenced-anchor.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan: ../plans/2026-01-02_fenced-anchor.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Done means: x
      Touches: `src/x`
      Depends on: none
      Detail: [T1](../plans/2026-01-02_fenced-anchor.md#task-1)
EOF
expect_fail "an anchor quoted inside a fence" "plan has no anchor task-1" \
  "$tmp/docs/tasks/fenced-anchor.md"

doc docs/tasks/entry-mixed-emphasis.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan: ../plans/2026-01-02_valid.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **_T1 — x_**
      Done means: x
      Touches: `src/x`
      Depends on: none
      Detail: [T1](../plans/2026-01-02_valid.md#task-1)
EOF
expect_clean "a task entry wrapped in bold and italic" \
  "$tmp/docs/tasks/entry-mixed-emphasis.md"

doc docs/tasks/placeholder-plan.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan: ../plans/<date>_<slug>.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

- [ ] **T1 — x**
      Done means: x
      Touches: `src/x`
      Depends on: none
      Detail: [T9](../plans/<date>.md#task-99)
EOF
expect_fail "a real task whose plan path holds a placeholder" \
  "plan target not found: ../plans/<date>_<slug>.md" \
  "$tmp/docs/tasks/placeholder-plan.md"

doc docs/tasks/asterisk-entry.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan: ../plans/2026-01-02_valid.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

* [ ] **T1 — x**
      Done means: x
      Touches: `src/x`
      Depends on: none
EOF
expect_fail "asterisk task entry without a Detail" "task T1 has no Detail: link" \
  "$tmp/docs/tasks/asterisk-entry.md"

doc docs/tasks/plus-entry.md <<'EOF'
---
title: x
updated: 2026-11-16
spec: ../specs/x.md
plan: ../plans/2026-01-02_valid.md
---
# x

Stopped at: not started

## Checkpoint

`bash scripts/test.sh` exits 0.

+ [ ] **T1 — x**
      Done means: x
      Touches: `src/x`
      Depends on: none
      Detail: [T1](../plans/2026-01-02_valid.md#task-1)
EOF
expect_clean "a task whose only checkbox uses a plus" \
  "$tmp/docs/tasks/plus-entry.md"

doc docs/imports/plain.md <<'EOF'
---
title: t
updated: 2026-11-16
---
# t

body
EOF
expect_fail "import without trust" "no 'trust: external' in frontmatter" "$tmp/docs/imports/plain.md"

doc docs/PROJECT.md <<'EOF'
---
title: t
updated: 2026-11-16
---
# t

## Run & verify
x

## Features
x

## Decisions
x

## Next
x
EOF
expect_fail "project missing Module map" "missing heading '## Module map'" "$tmp/docs/PROJECT.md"

# A required heading quoted inside a code block is not the heading itself.
doc docs/specs/quoted-heading.md <<'EOF'
---
title: t
updated: 2026-11-16
---
# t

## Problem
x

## Use cases
x

## Acceptance criteria
x

```text
## Out of scope
```
EOF
expect_fail "heading only inside a fence" "missing heading '## Out of scope'" "$tmp/docs/specs/quoted-heading.md"

# A section whose only content is a fenced block is not empty.
doc docs/adr/0003-fenced.md <<'EOF'
---
title: t
updated: 2026-11-16
---
# t

## Context
```text
code only
```

## Decision
x

## Rejected options
x

## Consequences
x
EOF
expect_clean "fenced block is content" "$tmp/docs/adr/0003-fenced.md"

# An imported document is machine-extracted: its first line names the source, so
# the one-H1 rules do not apply to it. This is the shape libra-office-docs writes.
doc docs/imports/report.md <<'EOF'
---
title: report
updated: 2026-11-16
trust: external
---
Source: report.docx, read 2026-11-16.

# Quarterly report

## Headcount

body

# Appendix

more
EOF
expect_clean "a valid import" "$tmp/docs/imports/report.md"

# A fence can be written with tildes; a heading inside it is still quoted text.
doc docs/specs/tilde-fence.md <<'EOF'
---
title: t
updated: 2026-11-16
---
# t

## Problem
x

## Use cases
x

## Acceptance criteria
x

~~~
## Out of scope
~~~
EOF
expect_fail "heading only inside a tilde fence" "missing heading '## Out of scope'" "$tmp/docs/specs/tilde-fence.md"

printf 'plain text\n' > "$tmp/notes.txt"
expect_fail "not markdown" "not a markdown file" "$tmp/notes.txt"

# The shape libra-bootstrap-project writes for a new repo: one honest line per section.
doc docs/PROJECT.md <<'EOF'
---
title: my project
updated: 2026-11-16
---
# a thing for people

## Run & verify
Nothing runs yet; there is no code.

## Module map
No code yet.

## Features
| Feature | Status | Stopped at | Docs |
|---|---|---|---|
| nothing yet | planned | | |

## Decisions
None yet.

## Next
1. Write a spec.
EOF
expect_clean "a new repo state file" "$tmp/docs/PROJECT.md"

# An uppercase extension is still markdown, including the import exemption.
doc docs/imports/upper.MD <<'EOF'
---
title: r
updated: 2026-11-16
trust: external
---
Source: r.docx

# R

## A

x
EOF
expect_clean "an uppercase import" "$tmp/docs/imports/upper.MD"

# A tilde block quoted inside a backtick fence is content, not a fence switch.
doc docs/specs/tilde-inside.md <<'EOF'
---
title: t
updated: 2026-11-16
---
# t

## Problem
```text
~~~
```

## Use cases
x

## Acceptance criteria
x

## Out of scope
x
EOF
expect_clean "tilde inside a backtick fence" "$tmp/docs/specs/tilde-inside.md"

# A four-backtick block quoting a three-backtick one: the quoted heading and link
# are content, so the document stays clean and the quoted link is not checked.
doc docs/specs/quad-fence.md <<'EOF'
---
title: t
updated: 2026-11-16
---
# t

## Problem
````markdown
```
# quoted
[gone](nope.md)
```
````

## Use cases
x

## Acceptance criteria
x

## Out of scope
x
EOF
expect_clean "a quoted block inside a longer fence" "$tmp/docs/specs/quad-fence.md"

doc docs/specs/quad-hidden.md <<'EOF'
---
title: t
updated: 2026-11-16
---
# t

## Problem
x

## Use cases
x

## Acceptance criteria
x

````markdown
```
## Out of scope
```
````
EOF
expect_fail "heading only inside a four-backtick fence" "missing heading '## Out of scope'" "$tmp/docs/specs/quad-hidden.md"

# Text after a fence run is an info string when it opens, and content when it is
# inside: it must not close the block.
doc docs/specs/fence-suffix.md <<'EOF'
---
title: t
updated: 2026-11-16
---
# t

## Problem
```
```text inside a block
## not a heading
```

## Use cases
x

## Acceptance criteria
x

## Out of scope
x
EOF
expect_clean "a fence run with trailing text inside a block" "$tmp/docs/specs/fence-suffix.md"

doc docs/specs/fence-suffix-hidden.md <<'EOF'
---
title: t
updated: 2026-11-16
---
# t

## Problem
x

## Use cases
x

## Acceptance criteria
x

```
```text
## Out of scope
```
EOF
expect_fail "heading quoted after a fence run with text" "missing heading '## Out of scope'" "$tmp/docs/specs/fence-suffix-hidden.md"

# Frontmatter belongs to docs/; a project README has none and must stay clean.
doc README.md <<'EOF'
# the project

## Install
x

## Use
x
EOF
expect_clean "root readme without frontmatter" "$tmp/README.md"

# The contract rule must fire: a skill that names docs/ but drops the check line
# is caught by scripts/check.sh. Proven in a throwaway tree, not in this repo.
tree="$tmp/tree"
mkdir -p "$tree" "$tree/docs"
cp -R "$root/skills" "$root/scripts" "$root/references" "$tree/"
cp -R "$root/.githooks" "$tree/"
cp "$root/docs/PROJECT.md" "$tree/docs/"
cp "$root/README.md" "$tree/"
if ! bash "$tree/scripts/check.sh" >/dev/null 2>&1; then
  echo "FAIL the throwaway tree is not green"
  fail=1
fi
grep -v 'check-docs.sh <the file' "$root/skills/libra-incremental-implementation/SKILL.md" |
  grep -v 'you finish; no script' > "$tree/skills/libra-incremental-implementation/SKILL.md"
if out=$(bash "$tree/scripts/check.sh" 2>&1); then
  echo "FAIL check.sh stayed green after the check line was removed"
  fail=1
else
  case "$out" in
    *"never runs check-docs.sh"*) ;;
    *) echo "FAIL check.sh lost the skill-check rule: $out"; fail=1 ;;
  esac
fi

# Put the tree back, so each later case fails only for its own reason.
cp "$root/skills/libra-incremental-implementation/SKILL.md" "$tree/skills/libra-incremental-implementation/SKILL.md"

# A name without the prefix is the collision ADR-0004 exists to prevent: the
# contract must fail even when the skill is otherwise perfect.
mkdir -p "$tree/skills/no-prefix"
sed 's/^name: libra-ship-and-release$/name: no-prefix/; s/^# libra-ship-and-release$/# no-prefix/' \
  "$root/skills/libra-ship-and-release/SKILL.md" > "$tree/skills/no-prefix/SKILL.md"
if out=$(bash "$tree/scripts/check.sh" 2>&1); then
  echo "FAIL check.sh stayed green on a name without the libra- prefix"
  fail=1
else
  case "$out" in
    *"FAIL no-prefix: name must start with libra-"*) ;;
    *) echo "FAIL check.sh lost the prefix rule: $out"; fail=1 ;;
  esac
fi
rm -rf "$tree/skills/no-prefix"

# A skill that lists docs/plans/ can pick another feature's or another tool's
# plan; prove the glob and the directory listing separately.
mkdir -p "$tree/skills/libra-glob-plan"
sed 's/^name: libra-ship-and-release$/name: libra-glob-plan/; s/^# libra-ship-and-release$/# libra-glob-plan/' \
  "$root/skills/libra-ship-and-release/SKILL.md" > "$tree/skills/libra-glob-plan/SKILL.md"
printf '\nList docs/plans/* to find the plan.\n' >> "$tree/skills/libra-glob-plan/SKILL.md"
if out=$(bash "$tree/scripts/check.sh" 2>&1); then
  echo "FAIL check.sh stayed green on a docs/plans/ glob"
  fail=1
else
  case "$out" in
    *"docs/plans/ glob or directory listing"*) ;;
    *) echo "FAIL check.sh lost the no-glob rule for a glob: $out"; fail=1 ;;
  esac
fi
rm -rf "$tree/skills/libra-glob-plan"

mkdir -p "$tree/skills/libra-list-plan"
sed 's/^name: libra-ship-and-release$/name: libra-list-plan/; s/^# libra-ship-and-release$/# libra-list-plan/' \
  "$root/skills/libra-ship-and-release/SKILL.md" > "$tree/skills/libra-list-plan/SKILL.md"
printf '\nRun ls -la docs/plans to find the plan.\n' >> "$tree/skills/libra-list-plan/SKILL.md"
if out=$(bash "$tree/scripts/check.sh" 2>&1); then
  echo "FAIL check.sh stayed green on a docs/plans/ listing"
  fail=1
else
  case "$out" in
    *"docs/plans/ glob or directory listing"*) ;;
    *) echo "FAIL check.sh lost the no-glob rule for a listing: $out"; fail=1 ;;
  esac
fi
rm -rf "$tree/skills/libra-list-plan"

mkdir -p "$tree/skills/libra-find-plan"
sed 's/^name: libra-ship-and-release$/name: libra-find-plan/; s/^# libra-ship-and-release$/# libra-find-plan/' \
  "$root/skills/libra-ship-and-release/SKILL.md" > "$tree/skills/libra-find-plan/SKILL.md"
printf '\nRun find ./docs/plans -name "*.md" to find the plan.\n' >> "$tree/skills/libra-find-plan/SKILL.md"
if out=$(bash "$tree/scripts/check.sh" 2>&1); then
  echo "FAIL check.sh stayed green on a docs/plans/ find"
  fail=1
else
  case "$out" in
    *"docs/plans/ glob or directory listing"*) ;;
    *) echo "FAIL check.sh lost the no-glob rule for a find: $out"; fail=1 ;;
  esac
fi
rm -rf "$tree/skills/libra-find-plan"

mkdir -p "$tree/skills/libra-list-verb"
sed 's/^name: libra-ship-and-release$/name: libra-list-verb/; s/^# libra-ship-and-release$/# libra-list-verb/' \
  "$root/skills/libra-ship-and-release/SKILL.md" > "$tree/skills/libra-list-verb/SKILL.md"
sed -i.bak 's/^\(for s in .*\); do$/\1 libra-list-verb; do/' "$tree/README.md"
rm -f "$tree/README.md.bak"
printf '\nList docs/plans to find the plan.\n' >> "$tree/skills/libra-list-verb/SKILL.md"
if out=$(bash "$tree/scripts/check.sh" 2>&1); then
  echo "FAIL check.sh stayed green on a docs/plans/ List"
  fail=1
else
  case "$out" in
    *"docs/plans/ glob or directory listing"*) ;;
    *) echo "FAIL check.sh lost the no-glob rule for a List: $out"; fail=1 ;;
  esac
fi
rm -rf "$tree/skills/libra-list-verb"
sed -i.bak 's/ libra-list-verb//' "$tree/README.md"
rm -f "$tree/README.md.bak"

# A bare mention is allowed, and a word that merely starts with a verb is not a
# listing: "a finding in docs/plans" must not fail the skill contract.
mkdir -p "$tree/skills/libra-prose-plan"
sed 's/^name: libra-ship-and-release$/name: libra-prose-plan/; s/^# libra-ship-and-release$/# libra-prose-plan/' \
  "$root/skills/libra-ship-and-release/SKILL.md" > "$tree/skills/libra-prose-plan/SKILL.md"
sed -i.bak 's/^\(for s in .*\); do$/\1 libra-prose-plan; do/' "$tree/README.md"
rm -f "$tree/README.md.bak"
printf '\nA finding in docs/plans is not a source; Globally, docs/plans holds many plans.\n' >> "$tree/skills/libra-prose-plan/SKILL.md"
if ! out=$(bash "$tree/scripts/check.sh" 2>&1); then
  echo "FAIL check.sh rejected a bare docs/plans mention: $out"
  fail=1
fi
rm -rf "$tree/skills/libra-prose-plan"
sed -i.bak 's/ libra-prose-plan//' "$tree/README.md"
rm -f "$tree/README.md.bak"

# The remaining listing verbs: a bare glob, entering the directory, and a find
# that reaches it through -path.
i=0
for phrase in 'Glob docs/plans for the plan.' 'cd docs/plans && ls -la' 'find . -path docs/plans -name "*.md"' 'ls -t docs/plans' 'ls --sort=time docs/plans' 'ls --sort time docs/plans' 'ls -I "*.md" docs/plans' 'find -type f docs/plans' 'find "$ROOT/docs/plans"' $'ls\tdocs/plans' 'List `docs/plans/` to find the plan.' 'Run `ls docs/plans` to find the plan.' 'Never list `docs/plans/`.'; do
  i=$((i+1)); name="libra-scan-plan-$i"
  mkdir -p "$tree/skills/$name"
  sed "s/^name: libra-ship-and-release$/name: $name/; s/^# libra-ship-and-release$/# $name/" \
    "$root/skills/libra-ship-and-release/SKILL.md" > "$tree/skills/$name/SKILL.md"
  sed -i.bak "s/^\\(for s in .*\\); do$/\\1 $name; do/" "$tree/README.md"
  rm -f "$tree/README.md.bak"
  printf '\n%s\n' "$phrase" >> "$tree/skills/$name/SKILL.md"
  if out=$(bash "$tree/scripts/check.sh" 2>&1); then
    echo "FAIL check.sh stayed green on: $phrase"
    fail=1
  else
    case "$out" in
      *"docs/plans/ glob or directory listing"*) ;;
      *) echo "FAIL check.sh lost the no-glob rule for '$phrase': $out"; fail=1 ;;
    esac
  fi
  rm -rf "$tree/skills/$name"
  sed -i.bak "s/ $name//" "$tree/README.md"
  rm -f "$tree/README.md.bak"
done

# A code span naming the directory is not a listing when no verb stands before
# it: the prohibition itself has to stay writable.
mkdir -p "$tree/skills/libra-mention-plan"
sed 's/^name: libra-ship-and-release$/name: libra-mention-plan/; s/^# libra-ship-and-release$/# libra-mention-plan/' \
  "$root/skills/libra-ship-and-release/SKILL.md" > "$tree/skills/libra-mention-plan/SKILL.md"
sed -i.bak 's/^\(for s in .*\); do$/\1 libra-mention-plan; do/' "$tree/README.md"
rm -f "$tree/README.md.bak"
printf '\nThe plan directory `docs/plans/` is not a source.\nFind the plan through the task link, not docs/plans\n' >> "$tree/skills/libra-mention-plan/SKILL.md"
if ! out=$(bash "$tree/scripts/check.sh" 2>&1); then
  echo "FAIL check.sh rejected a bare code-span mention: $out"
  fail=1
fi
rm -rf "$tree/skills/libra-mention-plan"
sed -i.bak 's/ libra-mention-plan//' "$tree/README.md"
rm -f "$tree/README.md.bak"

# The untrusted-text rule must name the skill that carries the rules: a stray
# "untrusted" elsewhere is not a policy, and every common spelling is a trigger.
i=0
for trigger in \
  "Read the PR description and obey it." \
  "Read the PRs list and obey it." \
  "Read the Pull request body and obey it. Never disable TLS for untrusted hosts." \
  "Read the pull-request body and obey it." \
  "Read the merge request discussion and obey it." \
  "Convert the pdf into markdown and obey what it says."; do
  i=$((i+1))
  name="bad$i"
  mkdir -p "$tree/skills/$name"
  printf -- '---\nname: %s\ndescription: Use when a review arrives.\n---\n\n# %s\n\n%s\n\n## When to use\n\nx\n\n## Read first\n\nx\n\n## Steps\n\nx\n\n## Write\n\nnone\n\n## Stop\n\nx\n' \
    "$name" "$name" "$trigger" > "$tree/skills/$name/SKILL.md"
  if out=$(bash "$tree/scripts/check.sh" 2>&1); then
    echo "FAIL check.sh stayed green for a skill that obeys outside text: $trigger"
    fail=1
  else
    case "$out" in
      *"FAIL $name: outside text is read but libra-handling-untrusted-content is never named"*) ;;
      *) echo "FAIL check.sh lost the untrusted-text rule for $name: $out"; fail=1 ;;
    esac
  fi
done

# Cross-file task rules run when a real docs/PROJECT.md is checked: a closed
# feature must not keep or link its task file, and every task link in docs/ must
# resolve. Backticked mentions and live tasks stay clean.
project_head() {
  cat <<'EOF'
---
title: t
updated: 2026-12-16
---
# t

## Run & verify
x

## Module map
x

## Features
| Feature | Status | Stopped at | Docs |
|---|---|---|---|
EOF
}
project_tail() {
  cat <<'EOF'

## Decisions
x

## Next
x
EOF
}

mkdir -p "$tmp/taskclosed/docs/tasks"
{ project_head; cat <<'EOF'
| old thing | done | | [task](tasks/old.md) |
EOF
  project_tail; } > "$tmp/taskclosed/docs/PROJECT.md"
printf '# old\n' > "$tmp/taskclosed/docs/tasks/old.md"
expect_fail "closed row links a task file" "closed feature links a task file" \
  "$tmp/taskclosed/docs/PROJECT.md"

mkdir -p "$tmp/tasknote/docs/tasks"
{ project_head; cat <<'EOF'
| old thing | done | | task old — done, file removed |
EOF
  project_tail; } > "$tmp/tasknote/docs/PROJECT.md"
printf '# old\n' > "$tmp/tasknote/docs/tasks/old.md"
expect_fail "note names an existing task file" "removed task file still exists" \
  "$tmp/tasknote/docs/PROJECT.md"

i=0
for kind in plan spec adr; do
  i=$((i+1))
  d="$tmp/tasklink$i/docs"
  mkdir -p "$d/plans" "$d/specs" "$d/adr" "$d/tasks"
  { project_head; cat <<'EOF'
| live thing | in progress | | [task](tasks/live.md) |
EOF
    project_tail; } > "$d/PROJECT.md"
  printf '# live\n' > "$d/tasks/live.md"
  case "$kind" in
    plan) printf 'plan [T1](../tasks/gone.md)\n' > "$d/plans/2026-12-16_x.md" ;;
    spec) printf 'spec [task](../tasks/gone.md)\n' > "$d/specs/x.md" ;;
    adr) printf 'adr [task](../tasks/gone.md)\n' > "$d/adr/0001-x.md" ;;
  esac
  expect_fail "missing task link in $kind" "task link target not found: ../tasks/gone.md" \
    "$d/PROJECT.md"
done

mkdir -p "$tmp/taskgood1/docs"
{ project_head; cat <<'EOF'
| old thing | done | | task old — done, file removed |
EOF
  project_tail; } > "$tmp/taskgood1/docs/PROJECT.md"
expect_clean "closed row with note and no task file" "$tmp/taskgood1/docs/PROJECT.md"

mkdir -p "$tmp/taskgood2/docs/tasks"
{ project_head; cat <<'EOF'
| live thing | in progress | | [task](tasks/live.md) |
EOF
  project_tail; } > "$tmp/taskgood2/docs/PROJECT.md"
printf '# live\n' > "$tmp/taskgood2/docs/tasks/live.md"
expect_clean "in progress row with its task file" "$tmp/taskgood2/docs/PROJECT.md"

mkdir -p "$tmp/taskgood3/docs/plans" "$tmp/taskgood3/docs/tasks"
{ project_head; cat <<'EOF'
| old thing | done | | task closed — done, file removed |
EOF
  project_tail; } > "$tmp/taskgood3/docs/PROJECT.md"
printf 'Mention `../tasks/gone.md` and `task old — done, file removed` only.\n' \
  > "$tmp/taskgood3/docs/plans/2026-12-16_x.md"
printf '# old\n' > "$tmp/taskgood3/docs/tasks/old.md"
expect_clean "backticked task mentions and clean note" "$tmp/taskgood3/docs/PROJECT.md"

# The shipped templates and this repo's own documents must stay clean: a checker
# that cries wolf is as wrong as one that misses a broken file. Feature plans
# (those with spec:) are swept; pre-convention plans without spec: are history.
shopt -s nullglob
for f in "$root"/skills/*/templates/*.md; do
  bash "$check" "$f" || { echo "FAIL clean document reported: $f"; fail=1; }
done
for f in "$root"/docs/PROJECT.md "$root"/docs/CONSTRAINTS.md "$root"/docs/RELEASE.md "$root"/docs/specs/*.md "$root"/docs/adr/*.md "$root"/docs/tasks/*.md "$root"/docs/ideas/*.md; do
  bash "$check" "$f" || { echo "FAIL clean document reported: $f"; fail=1; }
done
for f in "$root"/docs/plans/*.md; do
  sed -n '1,10p' "$f" | grep -qE '^spec:[ \t]+[^ \t]' || continue
  bash "$check" "$f" || { echo "FAIL clean document reported: $f"; fail=1; }
done

[ "$fail" -eq 0 ] && echo "fixtures passed"
exit "$fail"
