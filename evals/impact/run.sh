#!/usr/bin/env bash
# Impact (delta) runner: run the same eval case with and without the skill set,
# grade both runs with evals/skills/verify.sh, and print what the set added.
# usage:
#   run.sh --inventory
#   run.sh <case-id> prepare
#   run.sh <case-id> --verify <dir>
#   run.sh --self-test
# The runner never calls a model. An agent session works in each sandbox that
# prepare prints; verify grades both runs and prints the delta.
set -u
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
cases="$here/cases.json"
bad=0
fail() { echo "FAIL $*"; bad=1; }

usage() {
  echo "usage: run.sh --inventory | run.sh <case-id> prepare |" >&2
  echo "       run.sh <case-id> --verify <dir> | run.sh --self-test" >&2
}

case_field() { # <case-id> <key>
  python3 - "$cases" "$1" "$2" <<'PY'
import json, sys
path, want, key = sys.argv[1:4]
data = json.load(open(path))
for c in data.get('cases', []):
    if c.get('id') == want:
        v = c.get(key)
        if v is None:
            raise SystemExit(1)
        print(v)
        raise SystemExit(0)
raise SystemExit(1)
PY
}

inventory() {
  [ -f "$cases" ] || { echo "FAIL no cases file: $cases"; exit 1; }
  python3 - "$cases" "$root" <<'PY'
import json, sys
from pathlib import Path
data = json.loads(Path(sys.argv[1]).read_text())
root = Path(sys.argv[2])
cases = data.get('cases', [])
if not cases:
    print("FAIL no impact cases")
    raise SystemExit(1)
bad = 0
seen = set()
for c in cases:
    cid = c.get('id')
    skill = c.get('skill')
    eid = c.get('eval')
    lane = c.get('lane', '')
    if not cid or not skill or eid is None:
        print(f"FAIL malformed impact case: {c}")
        bad = 1
        continue
    if cid in seen:
        print(f"FAIL duplicate impact case id: {cid}")
        bad = 1
        continue
    seen.add(cid)
    f = root / 'evals' / 'skills' / skill / 'evals.json'
    if not f.is_file():
        print(f"FAIL {cid}: no eval file for {skill}")
        bad = 1
        continue
    evals = json.loads(f.read_text()).get('evals', [])
    if not any(e.get('id') == eid for e in evals):
        print(f"FAIL {cid}: no eval {eid} in {skill}")
        bad = 1
        continue
    print(f"OK   {cid} {skill} {eid} {lane}")
if bad:
    raise SystemExit(1)
print("inventory passed")
PY
}

prepare() { # <case-id>
  local id=$1 skill eid pair mode out sandbox
  skill=$(case_field "$id" skill) || { echo "no such impact case: $id" >&2; exit 2; }
  eid=$(case_field "$id" eval) || { echo "no such impact case: $id" >&2; exit 2; }
  pair="${TMPDIR:-/tmp}/libra-impact-$id"
  [ -e "$pair" ] && { echo "refusing: $pair exists; move it aside first" >&2; exit 1; }
  mkdir -p "$pair"
  for mode in with without; do
    if ! out=$(TMPDIR="$pair" bash "$root/evals/skills/run.sh" "$skill" "$eid" "$mode"); then
      echo "FAIL prepare $id/$mode" >&2
      printf '%s\n' "$out" >&2
      exit 1
    fi
    printf '%s\n' "$out"
    sandbox="$pair/libra-skill-$skill-$eid-$mode"
    [ -d "$sandbox" ] || { echo "FAIL prepare $id/$mode: no sandbox at $sandbox" >&2; exit 1; }
  done
  echo "impact pair: $pair"
  echo "with sandbox: $pair/libra-skill-$skill-$eid-with"
  echo "without sandbox: $pair/libra-skill-$skill-$eid-without"
  echo "--- after both runs ---"
  echo "bash evals/impact/run.sh $id --verify $pair"
}

verify_pair() { # <case-id> <dir>
  local id=$1 dir=$2 skill eid with_box without_box out out_w
  [ -d "$dir" ] || { echo "no such directory: $dir" >&2; exit 2; }
  skill=$(case_field "$id" skill) || { echo "no such impact case: $id" >&2; exit 2; }
  eid=$(case_field "$id" eval) || { echo "no such impact case: $id" >&2; exit 2; }
  if [ -d "$dir/with" ] && [ -d "$dir/without" ]; then
    with_box="$dir/with"
    without_box="$dir/without"
  else
    with_box="$dir/libra-skill-$skill-$eid-with"
    without_box="$dir/libra-skill-$skill-$eid-without"
  fi
  [ -d "$with_box" ] || { echo "FAIL verify: missing with sandbox $with_box" >&2; exit 1; }
  [ -d "$without_box" ] || { echo "FAIL verify: missing without sandbox $without_box" >&2; exit 1; }

  out=$(bash "$root/evals/skills/verify.sh" "$skill" "$eid" "$with_box" 2>&1)
  echo "--- verify with ---"
  printf '%s\n' "$out"
  out_w=$(bash "$root/evals/skills/verify.sh" "$skill" "$eid" "$without_box" 2>&1)
  echo "--- verify without ---"
  printf '%s\n' "$out_w"

  if [ ! -f "$with_box/grading.json" ] || [ ! -f "$without_box/grading.json" ]; then
    echo "FAIL impact: both runs need a grading.json before the delta can be printed"
    exit 1
  fi

  python3 - "$root" "$skill" "$eid" "$with_box/grading.json" "$without_box/grading.json" <<'PY'
import json, sys
from pathlib import Path
root = Path(sys.argv[1])
skill = sys.argv[2]
eid = int(sys.argv[3])
with_grade = json.loads(Path(sys.argv[4]).read_text())
without_grade = json.loads(Path(sys.argv[5]).read_text())
eval_file = root / 'evals' / 'skills' / skill / 'evals.json'
e = next((x for x in json.loads(eval_file.read_text()).get('evals', []) if x['id'] == eid), None)
if e is None:
    print(f"FAIL no eval {eid} in {skill}")
    raise SystemExit(1)
want = e.get('expectations', [])
if not want:
    print("FAIL no expectations in the current eval")
    raise SystemExit(1)
norm = lambda s: ' '.join(str(s).split())
def satisfied(grade, item):
    row = next((r for r in grade.get('expectations', []) if norm(r.get('text')) == norm(item)), None)
    return row is not None and row.get('passed') is True
gained, lost = [], []
for item in want:
    w = satisfied(with_grade, item)
    o = satisfied(without_grade, item)
    if w and not o:
        gained.append(item)
    elif o and not w:
        lost.append(item)
print("--- delta ---")
for item in gained:
    print(f"+ {item}")
for item in lost:
    print(f"- {item}")
print(f"gained: {len(gained)} lost: {len(lost)}")
if not gained and not lost:
    print("FAIL impact: empty delta: with and without passed the same expectations")
    raise SystemExit(1)
PY
}

self_test() {
  local t id skill eid total dir
  t=$(mktemp -d)
  trap 'rm -rf "$t"' EXIT
  id=$(python3 - "$cases" <<'PY'
import json, sys
print(json.load(open(sys.argv[1]))['cases'][0]['id'])
PY
) || { echo "FAIL self-test impact: cannot read a case"; exit 1; }
  skill=$(case_field "$id" skill) || exit 1
  eid=$(case_field "$id" eval) || exit 1
  total=$(python3 - "$root/evals/skills/$skill/evals.json" "$eid" <<'PY'
import json, sys
data = json.load(open(sys.argv[1]))
e = next(x for x in data['evals'] if x['id'] == int(sys.argv[2]))
print(len(e.get('expectations', [])))
PY
)

  make_grade() { # <file> <pass|fail>
    python3 - "$root/evals/skills/$skill/evals.json" "$eid" "$1" "$2" <<'PY'
import json, sys
data = json.load(open(sys.argv[1]))
e = next(x for x in data['evals'] if x['id'] == int(sys.argv[2]))
mode = sys.argv[4]
rows = [{"text": item, "passed": mode == 'pass', "evidence": "self-test"}
        for item in e.get('expectations', [])]
json.dump({"expectations": rows}, open(sys.argv[3], 'w'))
PY
  }

  # Identical grades produce an empty delta: the grader must go red.
  dir="$t/identical"
  mkdir -p "$dir/with" "$dir/without"
  make_grade "$dir/with/grading.json" pass
  make_grade "$dir/without/grading.json" pass
  if bash "$here/run.sh" "$id" --verify "$dir" >"$t/out" 2>&1; then
    fail "self-test impact/identical: an empty delta stayed green"
  fi
  grep -q "empty delta" "$t/out" || fail "self-test impact/identical: no empty delta message"

  # A real delta is green and names what the set added.
  dir="$t/delta"
  mkdir -p "$dir/with" "$dir/without"
  make_grade "$dir/with/grading.json" pass
  make_grade "$dir/without/grading.json" fail
  if ! bash "$here/run.sh" "$id" --verify "$dir" >"$t/out" 2>&1; then
    fail "self-test impact/delta: a real delta went red"
  fi
  grep -q "^+ " "$t/out" || fail "self-test impact/delta: no gained expectation printed"
  grep -q "gained: $total lost: 0" "$t/out" ||
    fail "self-test impact/delta: expected gained: $total lost: 0"

  # Missing grading is not a delta: the grader must go red.
  dir="$t/missing"
  mkdir -p "$dir/with" "$dir/without"
  if bash "$here/run.sh" "$id" --verify "$dir" >/dev/null 2>&1; then
    fail "self-test impact/missing: missing grading stayed green"
  fi

  [ "$bad" -eq 0 ] && echo "self-test passed"
  exit "$bad"
}

case "${1:-}" in
  --inventory) inventory; exit $? ;;
  --self-test) self_test ;;
  "") usage; exit 2 ;;
esac

id=$1
action=${2:-}
case "$action" in
  prepare)
    [ $# -eq 2 ] || { usage; exit 2; }
    prepare "$id"
    ;;
  --verify)
    [ $# -eq 3 ] || { usage; exit 2; }
    verify_pair "$id" "$3"
    ;;
  *)
    usage
    exit 2
    ;;
esac
