#!/usr/bin/env bash
# Check every skill against the repo contract.
# Prints one FAIL line per problem and exits 1 if any.
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
fail=0
shopt -s nullglob

skill_count=0

for dir in "$root"/skills/*/; do
  name=$(basename "$dir")
  f="$dir/SKILL.md"
  skill_count=$((skill_count+1))
  if [ ! -f "$f" ]; then
    echo "FAIL $name: missing SKILL.md"
    fail=1
    continue
  fi
  [ "$(head -1 "$f")" = "---" ] || { echo "FAIL $name: no frontmatter"; fail=1; }
  if ! sed -n '2,10p' "$f" | grep -qxF -- '---'; then
    echo "FAIL $name: frontmatter not closed by '---' on its own line"
    fail=1
  fi
  fmname=$(awk '/^name:[ ]*/{sub(/^name:[ ]*/,""); print; exit}' "$f")
  desc=$(awk '/^description:[ ]*/{sub(/^description:[ ]*/,""); print; exit}' "$f")
  [ "$fmname" = "$name" ] || { echo "FAIL $name: name field is '$fmname'"; fail=1; }
  [[ "$name" =~ ^[a-z0-9-]+$ ]] || { echo "FAIL $name: directory name not [a-z0-9-]"; fail=1; }
  # The prefix is the whole answer to a name shadowing a tool's own command: a
  # tool would have to ship libra-<name> to collide. See ADR-0004.
  case "$name" in
    libra-*) ;;
    *) echo "FAIL $name: name must start with libra-"; fail=1 ;;
  esac
  case "$desc" in
    *"Use when"*) ;;
    *) echo "FAIL $name: description lacks 'Use when'"; fail=1 ;;
  esac
  case "$desc" in
    *": "*)
      echo "FAIL $name: description contains ': ', which breaks YAML unless quoted"
      fail=1
      ;;
  esac
  # Prose length is free; an inline table or fenced block longer than 20 lines
  # must live in references/.
  awk -v name="$name" '
    function report(kind, n) {
      print "FAIL " name ": " kind " has " n " lines (max 20); move it to references/"
      bad = 1
    }
    {
      line = $0
      sub(/^ {0,3}/, "", line)
      if (fence != "") {
        if (match(line, /^(`{3,}|~{3,})/)) {
          ch = substr(line, 1, 1); w = RLENGTH; rest = substr(line, RLENGTH + 1)
          if (ch == fence && w >= fw && rest ~ /^[ \t]*$/) {
            if (fcnt > 20) report("fenced block", fcnt)
            fence = ""; fcnt = 0
            next
          }
        }
        fcnt++
        next
      }
      if (match(line, /^(`{3,}|~{3,})/)) {
        if (tcnt > 20) report("inline table", tcnt)
        tcnt = 0
        fence = substr(line, 1, 1); fw = RLENGTH; fcnt = 0
        next
      }
      if (line ~ /^\|/) {
        tcnt++
        next
      }
      if (tcnt > 0) {
        if (tcnt > 20) report("inline table", tcnt)
        tcnt = 0
      }
    }
    END {
      if (fence != "") {
        if (fcnt > 20) report("fenced block", fcnt)
      } else if (tcnt > 20) report("inline table", tcnt)
      exit bad ? 1 : 0
    }
  ' "$f" || fail=1
  for h in "## When to use" "## Read first" "## Steps" "## Write" "## Stop"; do
    grep -qxF "$h" "$f" || { echo "FAIL $name: missing heading '$h'"; fail=1; }
  done
  for t in 'Bash(' 'Read(' 'Edit(' 'Write(' 'Grep(' 'Glob(' 'Task(' '.claude/' '.agents/' 'opencode' 'skills/'; do
    if grep -qF -- "$t" "$f"; then
      echo "FAIL $name: forbidden token '$t'"
      fail=1
    fi
  done
  write_body=$(awk '/^## Write$/{f=1;next} /^## /{f=0} f' "$f")
  case "$write_body" in
    *docs/*|*none*) ;;
    *) echo "FAIL $name: '## Write' names no docs/ path and no 'none'"; fail=1 ;;
  esac
  case "$write_body" in
    *docs/*)
      case "$write_body" in
        *check-docs.sh*) ;;
        *) echo "FAIL $name: '## Write' names docs/ but never runs check-docs.sh"; fail=1 ;;
      esac
      ;;
  esac
  # A skill whose input includes outsider text must name the rule that makes that
  # text data: a stray "untrusted" in another sentence is not a policy.
  if grep -qiE '\bprs?\b|pull[- ]requests?|merge[- ]requests?|\bpdfs?\b|\bdocx\b|\bdocm\b|\bxlsx\b|\bxlsm\b|docs/imports|web page|ticket|issue thread|review comment' "$f" ||
     grep -qE 'Word|Excel|PDF' "$f"; then
    grep -q 'libra-handling-untrusted-content' "$f" ||
      { echo "FAIL $name: outside text is read but libra-handling-untrusted-content is never named"; fail=1; }
  fi
done

# A plan is reached through its task link, never by listing the directory: a
# listing can pick another feature's plan or another tool's plan. The directory
# may be written as a code span, which is the usual prose style here, so the
# quote class includes a backtick on both sides.
bt=$(printf '\140')
noglob="docs/plans/\\*|(^|[^[:alnum:]_])(ls|list|find|glob|cd)([[:space:]]+-{1,2}[^[:space:]]+([[:space:]]+[^[:space:]-][^[:space:]]*)?)*[[:space:]]+[\"'$bt]?([^[:space:]]*/)?docs/plans([/[:space:]\"'$bt]|$)|(^|[^[:alnum:]_])find[[:space:]]+([-.][^|;&]*[[:space:]])?[\"'$bt]?([^[:space:]]*/)?docs/plans([/[:space:]\"'$bt]|$)"
while IFS= read -r sf; do
  if grep -qiE "$noglob" "$sf"; then
    echo "FAIL ${sf#$root/}: names a docs/plans/ glob or directory listing; follow the task's plan: link"
    fail=1
  fi
done < <(find "$root/skills" -type f -name '*.md' | sort)

if [ "$skill_count" -eq 0 ]; then
  echo "FAIL skills/: no skill directories found"
  fail=1
fi

# The README uninstall loop is a command a user runs by hand. If a skill is
# renamed or added and the loop is not, the documented uninstall leaves a
# symlink behind and nobody notices until they try it.
readme_loop=$(sed -n 's/^for s in \(.*\); do$/\1/p' "$root/README.md" | tr ' ' '\n' | sort | tr '\n' ' ')
actual=$(ls -1 "$root/skills" | sort | tr '\n' ' ')
[ "$readme_loop" = "$actual" ] ||
  { echo "FAIL README.md: the uninstall loop does not list the skills that exist"; fail=1; }

# The checker ships inside libra-bootstrap-project and is copied into each project, so
# the repo copy and the bundled copy must stay byte-identical.
for f in scripts/check-docs.sh skills/libra-bootstrap-project/scripts/check-docs.sh; do
  [ -f "$root/$f" ] || { echo "FAIL $f: missing"; fail=1; }
done
if [ -f "$root/scripts/check-docs.sh" ] && [ -f "$root/skills/libra-bootstrap-project/scripts/check-docs.sh" ]; then
  cmp -s "$root/scripts/check-docs.sh" "$root/skills/libra-bootstrap-project/scripts/check-docs.sh" ||
    { echo "FAIL the two copies of check-docs.sh differ"; fail=1; }
fi

# The repo's own pre-commit hook is the shipped template copied into .githooks/,
# so the repo copy and the template must stay byte-identical.
pre_hook=skills/libra-git-workflow-and-versioning/templates/githooks/pre-commit
for f in .githooks/pre-commit "$pre_hook"; do
  [ -f "$root/$f" ] || { echo "FAIL $f: missing"; fail=1; }
done
if [ -f "$root/.githooks/pre-commit" ] && [ -f "$root/$pre_hook" ]; then
  cmp -s "$root/.githooks/pre-commit" "$root/$pre_hook" ||
    { echo "FAIL .githooks/pre-commit: differs from $pre_hook"; fail=1; }
fi

# Shared references live once in the root references/; each skill's copy in
# references/shared/ is generated by sync-shared-references.sh and must stay
# byte-identical to its root source.
if [ -f "$root/scripts/sync-shared-references.sh" ]; then
  bash "$root/scripts/sync-shared-references.sh" --check || fail=1
else
  echo "FAIL scripts/sync-shared-references.sh: missing"
  fail=1
fi

p="$root/docs/PROJECT.md"
if [ -f "$p" ]; then
  if ! awk '
    /^## / && last ~ /^## / { print "FAIL docs/PROJECT.md: empty section: " last; bad=1 }
    $0 ~ /[^ ]/ { last=$0 }
    END {
      if (last ~ /^## /) { print "FAIL docs/PROJECT.md: empty section at end: " last; bad=1 }
      exit bad?1:0
    }
  ' "$p"; then
    fail=1
  fi
fi

[ "$fail" -eq 0 ] && echo "all checks passed"
exit "$fail"
