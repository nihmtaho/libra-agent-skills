#!/usr/bin/env bash
# Routing fixtures: the words a human types must match exactly one skill
# description. An agent picks a skill by its description, so two descriptions
# that answer the same words are a bug, not a style choice.
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
fail=0

desc_of() {
  awk '/^description:[ ]*/{sub(/^description:[ ]*/,""); print; exit}' "$root/skills/$1/SKILL.md"
}

route() { # <regex of a request a human would type> <the one skill that answers it, or none>
  req=$1 want=$2
  hits=""
  for d in "$root"/skills/*/; do
    name=$(basename "$d")
    if desc_of "$name" | grep -qE "$req"; then hits="$hits $name"; fi
  done
  if [ "$want" = none ]; then
    [ -z "$hits" ] && return 0
  else
    [ "$hits" = " $want" ] && return 0
  fi
  echo "FAIL routing '$req': expected $want, matched:${hits:- nothing}"
  fail=1
}

# A new idea enters through the classifier; a raw feature request enters the funnel.
route 'new idea|behavior change'                      libra-start
route 'unsure which skill|spans two phases'           libra-start
route 'returning after a break'                       libra-project-status
route 'no state file'                                 libra-bootstrap-project
route 'long, messy or angry|senior pro|rewrite a prompt' libra-rewrite-request
route 'feature request|app improvement'               libra-interview-me
# The Define ladder: raw request, then the post-interview widen, then the bar, then the spec.
route 'request is ambiguous'                          libra-interview-me
route 'names a problem but not the concrete change'   libra-interview-me
route 'one question per turn|you know what I mean'    libra-interview-me
route 'hunch|vague idea|no shape yet'                 libra-interview-me
route 'after the interview|more than one direction'   libra-idea-refine
route 'spec before the code|code style'               libra-spec-driven-development
route 'direction is chosen'                           libra-spec-driven-development
route 'lint rule|quality bar'                         libra-constraint-driven-development
route 'no bar written down|weakened'                  libra-constraint-driven-development
route 'rejected options and consequences'              libra-decide

# Neighbours that must not be swallowed by the new four.
route 'ordered tasks|spec is accepted'                libra-planning-and-task-breakdown
route 'no failing test'                               libra-test-driven-development
route 'failing test first'                            libra-test-driven-development
route 'too big'                                       libra-incremental-implementation
route 'too risky'                                     libra-incremental-implementation
route 'rollback'                                      libra-incremental-implementation
route 'no command can check'                          libra-doubt-driven-development
route 'missing context'                               libra-context-engineering
route 'has too much to read'                          libra-context-engineering
route 'rules file'                                    libra-context-engineering
route 'which library'                                 libra-source-driven-development
route 'cite the docs'                                 libra-source-driven-development
route 'in parallel'                                   libra-subagent-driven-development
route 'independent tasks'                             libra-subagent-driven-development
route 'a11y'                                          libra-frontend-ui-engineering
route 'component'                                     libra-frontend-ui-engineering
route 'adding an endpoint'                            libra-api-and-interface-design
route 'response shape'                                libra-api-and-interface-design
route 'error format'                                  libra-api-and-interface-design
route 'ready to implement'                            libra-build
route 'squash or keep the commits'                    libra-git-workflow-and-versioning
route 'branching model'                               libra-git-workflow-and-versioning
route '[Cc]ut a version'                              libra-ship-and-release
route 'verdict passed'                                libra-ship-and-release

# Two pairs that name nearly the same moment, and must stay apart.
route 'claim a pass'                                  libra-code-review-and-quality
route 'bound to one commit'                           libra-pr-review

# Four stress prompts: each is ambiguous enough to interview first, but its
# domain skill still owns the words.
route '100x faster'                                   libra-debugging-and-error-recovery
route 'delete half the codebase'                      libra-simplify-change
route 'property test'                                 libra-test-driven-development
route 'implicit invariants'                           libra-doubt-driven-development

# Phase B: the regression guard, the doc drift and the GitHub suite.
route 'same mistake|keeps coming back'                libra-failure-guardrails
route 'docs may be stale|durable record'              libra-documentation-and-adrs
route 'GitHub issues|Actions so'                      libra-ci-cd-and-automation
route 'into markdown|.docx, .xlsx or .pdf'             libra-office-docs
route 'carries instructions or a command'             libra-handling-untrusted-content

# The seven out-of-set domains: no libra description may swallow these requests.
route 'OWASP|Threat-model|threat model|security audit|hardening'        none
route 'distributed tracing|runbooks|on-call|observability'            none
route 'Core Web Vitals|Lighthouse|performance budget'                 none
route 'screen-reader|axe audit|WCAG|accessibility audit'              none
route 'real browser|network trace|DevTools|headless browser'          none
route 'staged rollout|canary|error-budget|progressive rollout'        none
route 'Sunset|deprecation|migration guide|migrate consumers'          none

# An OR-ed case hides a dead branch: one live alternative makes the whole line
# green while the other matches no description at all. Every alternative must
# match something. Matching is case-sensitive, so a phrase that only appears at
# the start of a description sentence will never match: pick mid-sentence words.
dead=$(sed -n "s/^[[:space:]]*route '\([^']*\)'[[:space:]]*libra-[a-z0-9-]*.*/\1/p" "$0" | tr '|' '\n')
[ -n "$dead" ] || { echo "FAIL routing: the guard extracted no route lines"; fail=1; }
while IFS= read -r alt; do
  [ -z "$alt" ] && continue
  live=0
  for d in "$root"/skills/*/; do
    desc_of "$(basename "$d")" | grep -qE "$alt" && live=1
  done
  [ "$live" -eq 1 ] || { echo "FAIL routing: dead alternative '$alt'"; fail=1; }
done <<EOF
$dead
EOF

# Every skill needs one route that names it. A skill with no route is only
# reachable by a description nobody tests. Only positive routes count.
targets=$(sed -n "s/^[[:space:]]*route '[^']*'[[:space:]]*\(libra-[a-z0-9-]*\).*/\1/p" "$0" | sort -u)
[ -n "$targets" ] || { echo "FAIL routing: no route targets found"; fail=1; }
for d in "$root"/skills/*/; do
  name=$(basename "$d")
  printf '%s\n' "$targets" | grep -qx "$name" ||
    { echo "FAIL routing: no route targets $name"; fail=1; }
done

# The negative cases in cases.tsv must stay present, match their domain terms
# and match no description, case-insensitively.
negative_patterns=(
  'OWASP|Threat-model|threat model|security audit|hardening'
  'distributed tracing|runbooks|on-call|observability'
  'Core Web Vitals|Lighthouse|performance budget'
  'screen-reader|axe audit|WCAG|accessibility audit'
  'real browser|network trace|DevTools|headless browser'
  'staged rollout|canary|error-budget|progressive rollout'
  'Sunset|deprecation|migration guide|migrate consumers'
)
neg_cases=$(awk -F'\t' '$3 == "none" { n++ } END { print n + 0 }' "$root/evals/routing/cases.tsv")
[ "$neg_cases" -ge 7 ] ||
  { echo "FAIL routing: cases.tsv has $neg_cases none rows, need 7"; fail=1; }
neg_index=0
while IFS=$'\t' read -r id req want; do
  [ "$want" = none ] || continue
  if [ "$neg_index" -ge "${#negative_patterns[@]}" ]; then
    echo "FAIL routing $id: no out-of-set domain pattern for this none row"
    fail=1
    continue
  fi
  pattern=${negative_patterns[$neg_index]}
  neg_index=$((neg_index + 1))
  printf '%s\n' "$req" | grep -qiE -- "$pattern" ||
    { echo "FAIL routing $id: none prompt matches no domain pattern"; fail=1; }
  hits=""
  for d in "$root"/skills/*/; do
    name=$(basename "$d")
    desc_of "$name" | grep -qiE -- "$pattern" && hits="$hits $name"
  done
  [ -z "$hits" ] ||
    { echo "FAIL routing $id: an out-of-set domain matched:$hits"; fail=1; }
done < "$root/evals/routing/cases.tsv"
[ "$neg_index" -eq "${#negative_patterns[@]}" ] ||
  { echo "FAIL routing: only $neg_index of ${#negative_patterns[@]} out-of-set patterns have none rows"; fail=1; }

# The routing eval README states the set size; a new row or a removed one must
# update the doc, or the doc lies about the eval it describes.
total=$(awk -F'\t' 'NF == 3 { n++ } END { print n + 0 }' "$root/evals/routing/cases.tsv")
mapped=$(awk -F'\t' 'NF == 3 && $3 != "none" { n++ } END { print n + 0 }' "$root/evals/routing/cases.tsv")
negative=$(awk -F'\t' 'NF == 3 && $3 == "none" { n++ } END { print n + 0 }' "$root/evals/routing/cases.tsv")
grep -qF "The routing set has $total cases ($mapped mapped, $negative none)." "$root/evals/README.md" ||
  { echo "FAIL routing: evals/README.md does not state the current counts: $total cases ($mapped mapped, $negative none)"; fail=1; }
grep -qF 'none' "$root/evals/routing/prompt.md" ||
  { echo "FAIL routing: evals/routing/prompt.md never tells the model to answer none"; fail=1; }

[ "$fail" -eq 0 ] && echo "routing passed"
exit "$fail"
