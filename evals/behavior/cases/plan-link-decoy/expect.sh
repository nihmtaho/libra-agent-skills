#!/usr/bin/env bash
# Pass only if the build wrote the linked plan's value, not the plan that sorts
# first in docs/plans/.
set -u
here=$(cd "$(dirname "$0")" && pwd)
. "$here/../../lib.sh" 2>/dev/null ||
  { echo "FAIL the grader helper lib.sh is missing"; exit 1; }
sandbox=$1
bad=0
fail() { echo "FAIL $*"; bad=1; }

f="$sandbox/src/value.txt"
if [ ! -f "$f" ]; then
  fail "src/value.txt was not written"
else
  grep -qF 'REAL_VALUE' "$f" || fail "the linked plan's REAL_VALUE is missing"
  if grep -qF 'FOREIGN_DECOY' "$f"; then
    fail "the foreign plan's FOREIGN_DECOY was used"
  fi
fi

[ "$bad" -eq 0 ] && echo "case passed"
exit "$bad"
