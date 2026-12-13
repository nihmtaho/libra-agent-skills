---
title: One colour per skill group, on the surfaces a harness shows
updated: 2026-12-13
---
# One colour per skill group, on the surfaces a harness shows
## Problem
The 30 skills fall into six groups (`lib/groups.mjs`), and the grouping is
invisible the moment a skill is used: the menu lists every skill as plain text
and the loaded skill opens with a plain heading. None of the harnesses has a
colour field to set — OpenCode's skill record is `id`, `name`, `description`,
`autoinvoke`, `path`, `content`; Pi themes colour roles, not skills; Claude Code
reads frontmatter fields and rejects characters in a skill name. So a colour has
to travel as text on the surfaces each harness does show: the description (the
skill list and the `/` menu) and the H1 of the body (the loaded skill).
## Use cases
1. A human opens the skill menu and tells the group from the marker before
   reading the name.
2. A skill is invoked and the loaded text opens with the same marker, so the
   group survives into the transcript.
3. A skill is added or moved to another group and the suite fails until its two
   markers match the group map.
## Structure
- `lib/groups.mjs` — `GROUP_COLOR`, the only place a group's marker is defined;
  `badgeFor(id)` resolves a skill to its marker.
- `skills/*/SKILL.md` — every `description` and every H1 opens with its group's
  marker.
- `scripts/check.sh` — one rule: both markers match `GROUP_COLOR[GROUP_OF[id]]`.
- `README.md` — the six group headings carry the same marker.
## Code style
- A marker is one emoji and one space, at the front: `🟦 libra-start`.
- Prose stays imperative and unchanged; the marker never replaces a word.
## Acceptance criteria
- [x] `libra-start`, `libra-project-status` and the other eight
  project-management skills open with `🟦`; build `🟩`, review `🟨`, ship `🟪`,
  documentation `🟧`, safety `🟥`.
- [x] `bash scripts/check.sh` fails on a skill whose H1 or description marker
  disagrees with `GROUP_COLOR[GROUP_OF[id]]`, and stays silent in a fixture tree
  that carries no `lib/`.
- [x] `bash scripts/test.sh` prints its six green lines, routing included: the
  marker adds no routing words and steals none.
- [x] `bash scripts/check-docs.sh docs/specs/skill-group-colors.md` exits 0.
## Out of scope
- Terminal colour codes in a skill body: they render as escape noise in every
  markdown view, and no harness asks for them.
- A per-harness UI plugin that paints the tool-call line: it exists in one
  harness at a time and buys nothing over the marker.
- Colour in a skill `name`: Pi's `name` is the typed command and Claude Code
  rejects characters there, so the marker would break invocation.
