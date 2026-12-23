#!/usr/bin/env bash
# Regenerate each skill's references/shared/ copies from the root references/.
# Usage: sync-shared-references.sh [--check]
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
mode=${1:-}
case "$mode" in
  ""|--check) ;;
  *) echo "usage: sync-shared-references.sh [--check]" >&2; exit 2 ;;
esac
[ $# -le 1 ] || { echo "usage: sync-shared-references.sh [--check]" >&2; exit 2; }

# Checklist -> skills that read it.
code_review_skills=(libra-code-review-and-quality libra-pr-review)
testing_skills=(libra-test-driven-development)
security_skills=(libra-code-review-and-quality)
performance_skills=(libra-debugging-and-error-recovery libra-frontend-ui-engineering)
accessibility_skills=(libra-frontend-ui-engineering)
agent_first_skills=(libra-code-review-and-quality libra-context-engineering libra-debugging-and-error-recovery libra-git-workflow-and-versioning)
prototypes_skills=(libra-idea-refine libra-subagent-driven-development)
honest_limits_skills=(libra-frontend-ui-engineering libra-idea-refine libra-build)
own_tools_skills=(libra-idea-refine libra-build)

check=0
[ "$mode" = "--check" ] && check=1
fail=0
expected=""

sync_one() { # <file> <skill>...
  file=$1
  shift
  src="$root/references/$file"
  if [ ! -f "$src" ]; then
    echo "FAIL references/$file: missing"
    fail=1
    return
  fi
  for skill in "$@"; do
    if [ ! -d "$root/skills/$skill" ]; then
      echo "FAIL skills/$skill: no such skill"
      fail=1
      continue
    fi
    dest="$root/skills/$skill/references/shared/$file"
    rel=${dest#$root/}
    expected="$expected $rel"
    if [ "$check" = 1 ]; then
      if [ ! -f "$dest" ]; then
        echo "FAIL $rel: missing; run scripts/sync-shared-references.sh"
        fail=1
      elif ! cmp -s "$src" "$dest"; then
        echo "FAIL $rel: differs from references/$file; run scripts/sync-shared-references.sh"
        fail=1
      fi
    else
      mkdir -p "$(dirname "$dest")" && cp "$src" "$dest" ||
        { echo "FAIL $rel: cannot write"; fail=1; }
    fi
  done
}

sync_one code-review.md "${code_review_skills[@]}"
sync_one testing.md "${testing_skills[@]}"
sync_one security.md "${security_skills[@]}"
sync_one performance.md "${performance_skills[@]}"
sync_one accessibility.md "${accessibility_skills[@]}"
sync_one agent-first.md "${agent_first_skills[@]}"
sync_one prototypes.md "${prototypes_skills[@]}"
sync_one honest-limits.md "${honest_limits_skills[@]}"
sync_one own-tools.md "${own_tools_skills[@]}"

if [ "$check" = 1 ]; then
  while IFS= read -r dest; do
    rel=${dest#$root/}
    case " $expected " in
      *" $rel "*) ;;
      *) echo "FAIL $rel: no root reference or map entry"; fail=1 ;;
    esac
  done < <(find "$root/skills" -path '*/references/shared/*' -type f 2>/dev/null | sort)
fi

[ "$fail" -eq 0 ] || exit 1
exit 0
