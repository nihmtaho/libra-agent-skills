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
  cp -R "$root/skills" "$root/evals" "$root/scripts" "$root/references" "$root/lib" "$1/"
  cp -R "$root/.githooks" "$1/"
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

breaks "softened rule" \
  "sed 's|Keep the pyramid 80/15/5:|Keep the pyramid 80/15/5 in spirit:|' skills/libra-test-driven-development/SKILL.md > x && mv x skills/libra-test-driven-development/SKILL.md"

breaks "unanchored unconditional rule" \
  "sed 's|first and write nothing:|first and write nothing in spirit:|' skills/libra-simplify-change/SKILL.md > x && mv x skills/libra-simplify-change/SKILL.md"

breaks "shared reference drift" \
  "printf '\nmanual edit\n' >> skills/libra-code-review-and-quality/references/shared/code-review.md"

breaks "interview guess removed" \
  "sed '/Every question carries/,+2d' skills/libra-interview-me/SKILL.md > x && mv x skills/libra-interview-me/SKILL.md"

breaks "pre-commit secret refusal removed" \
  "for f in .githooks/pre-commit skills/libra-git-workflow-and-versioning/templates/githooks/pre-commit; do sed '/staged value-shaped secret/d' \"\$f\" > x && mv x \"\$f\"; done"

breaks "hook copy drift" \
  "printf '\n# drift\n' >> .githooks/pre-commit"

breaks "dead skill name in eval data" \
  "sed 's/planning-and-task-breakdown/plan-work/' evals/skills/libra-build/evals.json > x && mv x evals/skills/libra-build/evals.json"

breaks "examples missing Good section" \
  "sed 's/^## Good$/## Goodness/' skills/libra-test-driven-development/references/examples.md > x && mv x skills/libra-test-driven-development/references/examples.md"

breaks "examples missing Avoid section" \
  "sed 's/^## Avoid$/## Avoided/' skills/libra-test-driven-development/references/examples.md > x && mv x skills/libra-test-driven-development/references/examples.md"

breaks "examples file missing" \
  "rm -f skills/libra-test-driven-development/references/examples.md"

breaks "examples not named by skill" \
  "grep -v 'references/examples.md' skills/libra-test-driven-development/SKILL.md > x && mv x skills/libra-test-driven-development/SKILL.md"

# --- record / regrade: a stored trace is graded by the current rubric ---------
# Run in a throwaway copy so the real evals/results/ and eval files are untouched.
t=$(mktemp -d)
copy_repo "$t"
sandbox="$t/sandbox/libra-skill-libra-interview-me-1-with"
mkdir -p "$sandbox"
python3 - "$t/evals/skills/libra-interview-me/evals.json" "$sandbox/grading.json" <<'PY'
import json, sys
e = json.load(open(sys.argv[1]))['evals'][0]
rows = [{"text": x, "passed": True, "evidence": "self-test"} for x in e['expectations']]
json.dump({"expectations": rows}, open(sys.argv[2], 'w'))
PY
record=""
if rec_out=$(bash "$t/evals/skills/run.sh" --record "$sandbox" 2>&1); then
  record=$(printf '%s\n' "$rec_out" | sed -n 's/^record: //p')
  if [ -z "$record" ] || [ ! -f "$record/record.json" ] ||
     [ ! -f "$record/evals.json" ] || [ ! -f "$record/grading.json" ]; then
    echo "FAIL self-test/record: --record did not store record.json, evals.json and grading.json"
    bad=1
  fi
else
  echo "FAIL self-test/record: --record failed: $rec_out"
  bad=1
fi

# (a) delete the record file: --regrade must go red with a clear message.
missing="$t/missing-record"
cp -R "$record" "$missing" 2>/dev/null
rm -f "$missing/record.json"
if bash "$t/evals/skills/run.sh" --regrade "$missing" >"$t/out" 2>&1; then
  echo "FAIL self-test/missing record: --regrade stayed green after the record file was deleted"
  bad=1
fi
grep -qi "record" "$t/out" ||
  { echo "FAIL self-test/missing record: --regrade did not name the missing record"; bad=1; }

# (b) change an expectation in the copy's evals.json; the old record must
# regrade against the new rubric without a sandbox or a second executor run.
rm -rf "$sandbox"
python3 - "$t/evals/skills/libra-interview-me/evals.json" <<'PY'
import json, sys
p = sys.argv[1]
d = json.load(open(p))
d['evals'][0]['expectations'][0] += ' (tightened)'
json.dump(d, open(p, 'w'), indent=2)
PY
mkdir -p "$t/regrade-tmp"
regrade_out=$(TMPDIR="$t/regrade-tmp" bash "$t/evals/skills/run.sh" --regrade "$record" 2>&1)
regrade_rc=$?
if ! printf '%s\n' "$regrade_out" | grep -q "score changed: 4/4 -> 3/4"; then
  echo "FAIL self-test/regrade rubric: a changed expectation did not change the old record's grade"
  bad=1
fi
[ "$regrade_rc" -ne 0 ] ||
  { echo "FAIL self-test/regrade rubric: the old record stayed green on the tightened rubric"; bad=1; }
[ -z "$(ls -A "$t/regrade-tmp")" ] ||
  { echo "FAIL self-test/regrade rubric: --regrade prepared a sandbox"; bad=1; }
rm -rf "$t"

[ "$bad" -eq 0 ] && echo "self-test passed"
exit "$bad"
