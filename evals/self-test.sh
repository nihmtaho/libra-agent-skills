#!/usr/bin/env bash
# Prove evals/run.sh can fail. Each case copies the repository, breaks one rule,
# and expects the contract suite to go red. A suite that stays green when a rule
# is negated or a path is removed is the bug this file exists to catch.
# evals/run.sh calls this, and sets LIBRA_EVAL_SELF_TEST so the copy does not
# call it again.
set -u
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)
bad=0

copy_repo() { # <dir>; the parts evals/run.sh and scripts/check.sh read, without the 758M docs/
  cp -R "$root/skills" "$root/evals" "$root/scripts" "$root/references" "$1/"
  cp "$root/AGENTS.md" "$root/README.md" "$1/"
  mkdir -p "$1/docs" && cp "$root/docs/GIT.md" "$1/docs/"
}

# An unmutated copy must be green first: a copy that is already red proves
# nothing about the mutation.
t=$(mktemp -d)
copy_repo "$t"
if ! LIBRA_EVAL_SELF_TEST=1 bash "$t/evals/run.sh" >/dev/null 2>&1 ||
   ! bash "$t/scripts/check.sh" >/dev/null 2>&1; then
  echo "FAIL self-test: the unmutated copy is already red"
  exit 1
fi
rm -rf "$t"

breaks() { # <label> <shell run inside the copy>
  label=$1
  t=$(mktemp -d)
  copy_repo "$t"
  ( cd "$t" && eval "$2" ) >/dev/null 2>&1
  if LIBRA_EVAL_SELF_TEST=1 bash "$t/evals/run.sh" >/dev/null 2>&1 &&
     bash "$t/scripts/check.sh" >/dev/null 2>&1; then
    echo "FAIL self-test/$label: the suite stayed green after the rule broke"
    bad=1
  fi
  rm -rf "$t"
}

breaks "negated rule" \
  "sed 's/^One question per turn/Never ask one question per turn/' skills/libra-interview-me/SKILL.md > x && mv x skills/libra-interview-me/SKILL.md"

breaks "Write names no docs path" \
  "sed 's|docs/specs/|docs/notes/|g' skills/libra-spec-driven-development/SKILL.md > x && mv x skills/libra-spec-driven-development/SKILL.md"

breaks "template missing" \
  "rm -f skills/libra-idea-refine/templates/*.md"

breaks "second owner" \
  "awk '/^## Write\$/{print; print \"docs/specs/\"; next} {print}' skills/libra-interview-me/SKILL.md > x && mv x skills/libra-interview-me/SKILL.md"

breaks "eval file missing" \
  "rm -f evals/skills/libra-decide/evals.json"

breaks "direct-commit marker" \
  "printf '\n<!-- libra:allow-direct-commit -->\n' >> docs/GIT.md"

breaks "routing row loses its prefix" \
  "sed 's/| libra-ship-and-release |/| ship-and-release |/' skills/libra-start/references/routing.md > x && mv x skills/libra-start/references/routing.md"

breaks "routing table omits a skill" \
  "sed '/| libra-ci-cd-and-automation |/d' skills/libra-start/references/routing.md > x && mv x skills/libra-start/references/routing.md"

breaks "negative case retargeted to a skill" \
  "awk -F'\t' -v OFS='\t' '\$1 == \"r39\" { \$3 = \"libra-build\" } { print }' evals/routing/cases.tsv > x && mv x evals/routing/cases.tsv"

breaks "description swallows an out-of-set domain" \
  "sed 's/^description: /description: OWASP /' skills/libra-start/SKILL.md > x && mv x skills/libra-start/SKILL.md"

breaks "security lens removed" \
  "sed 's/authorization on every new path, //' skills/libra-code-review-and-quality/SKILL.md > x && mv x skills/libra-code-review-and-quality/SKILL.md"

breaks "migration contract removed" \
  "sed 's/, then contract (drop) in a later slice//' skills/libra-incremental-implementation/SKILL.md > x && mv x skills/libra-incremental-implementation/SKILL.md"

breaks "inline table over 20 lines" \
  "printf '\n| col | col |\n|---|---|\n' >> skills/libra-code-review-and-quality/SKILL.md; i=0; while [ \$i -lt 23 ]; do printf '| a | b |\n' >> skills/libra-code-review-and-quality/SKILL.md; i=\$((i+1)); done"

breaks "shared reference drift" \
  "printf '\nmanual edit\n' >> skills/libra-code-review-and-quality/references/shared/code-review.md"

[ "$bad" -eq 0 ] && echo "self-test passed"
exit "$bad"
