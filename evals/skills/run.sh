#!/usr/bin/env bash
# Prepare one per-skill eval sandbox, or inventory every case.
# usage:
#   run.sh <skill> <eval-id> [with|without]
#   run.sh --inventory
#   run.sh --record <sandbox>
#   run.sh --regrade <record>
# The script never calls a model. An agent session reads the prompt and works in
# the printed sandbox; the expectations are printed for the grader.
set -u
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
results="$root/evals/results"
fail=0

list_cases() {
  python3 - "$here" <<'PY'
import json, sys
from pathlib import Path
base = Path(sys.argv[1])
for f in sorted(base.glob('*/evals.json')):
    data = json.loads(f.read_text())
    for e in data.get('evals', []):
        print(data['skill_name'], e['id'])
PY
}

case "${1:-}" in
  --inventory)
    cases=$(list_cases) || { echo "FAIL list_cases"; exit 1; }
    [ -n "$cases" ] || { echo "FAIL no cases"; exit 1; }
    seen=0
    while read -r skill id; do
      [ -n "$skill" ] || continue
      seen=$((seen + 1))
      sandbox="${TMPDIR:-/tmp}/libra-inventory-$skill-$id"
      rm -rf "$sandbox"
      mkdir -p "$sandbox"
      if bash "$here/fixtures.sh" "$sandbox" "$skill" "$id" >/dev/null 2>&1; then
        printf 'OK   %s %s\n' "$skill" "$id"
      else
        printf 'FAIL %s %s\n' "$skill" "$id"
        fail=1
      fi
      rm -rf "$sandbox" "${sandbox}-remote.git"
    done <<< "$cases"
    [ "$seen" -ge $(($(ls -1 "$root/skills" | wc -l | tr -d ' ') * 2)) ] ||
      { echo "FAIL expected at least two cases per skill, got $seen"; fail=1; }
    [ "$fail" -eq 0 ] && echo "inventory passed"
    exit "$fail"
    ;;
  --record)
    [ $# -eq 2 ] || { echo "usage: run.sh --record <sandbox>" >&2; exit 2; }
    sandbox=$2
    [ -d "$sandbox" ] || { echo "no such sandbox: $sandbox" >&2; exit 2; }
    [ -f "$sandbox/grading.json" ] ||
      { echo "FAIL record: no grading.json in $sandbox; grade the run first" >&2; exit 1; }
    python3 - "$sandbox" "$here" "$results" <<'PY'
import hashlib, json, os, shutil, sys
from datetime import datetime, timezone
from pathlib import Path
sandbox = os.path.abspath(sys.argv[1])
here = Path(sys.argv[2])
results = Path(sys.argv[3])
base = os.path.basename(sandbox.rstrip('/'))
import re
m = re.match(r'^libra-skill-(.+)-([0-9]+)-(with|without)$', base)
if not m:
    print(f"FAIL record: cannot read skill and eval id from sandbox name: {base}", file=sys.stderr)
    raise SystemExit(1)
skill, eid, mode = m.group(1), int(m.group(2)), m.group(3)
eval_file = here / skill / 'evals.json'
if not eval_file.is_file():
    print(f"FAIL record: no eval file for {skill}", file=sys.stderr)
    raise SystemExit(1)
try:
    data = json.loads(eval_file.read_text())
    e = next((x for x in data.get('evals', []) if x.get('id') == eid), None)
    grade = json.loads((Path(sandbox) / 'grading.json').read_text())
except ValueError as exc:
    print(f"FAIL record: bad JSON: {exc}", file=sys.stderr)
    raise SystemExit(1)
if e is None:
    print(f"FAIL record: no eval {eid} in {skill}", file=sys.stderr)
    raise SystemExit(1)
want = e.get('expectations', [])
if not want:
    print("FAIL record: the eval has no expectations", file=sys.stderr)
    raise SystemExit(1)
norm = lambda s: ' '.join(str(s).split())
got = grade.get('expectations', [])
passed = 0
for item in want:
    row = next((r for r in got if norm(r.get('text')) == norm(item)), None)
    if row is not None and row.get('passed') is True:
        passed += 1
now = datetime.now(timezone.utc)
stamp = now.strftime('%Y%m%dT%H%M%SZ')
results.mkdir(parents=True, exist_ok=True)
rec = results / f"{stamp}-{skill}-{eid}-{mode}"
i = 2
while rec.exists():
    rec = results / f"{stamp}-{skill}-{eid}-{mode}-{i}"
    i += 1
rec.mkdir()
shutil.copyfile(Path(sandbox) / 'grading.json', rec / 'grading.json')
shutil.copyfile(eval_file, rec / 'evals.json')
record = {
    'skill': skill,
    'eval_id': eid,
    'mode': mode,
    'recorded_at': now.strftime('%Y-%m-%dT%H:%M:%SZ'),
    'eval_file': f'evals/skills/{skill}/evals.json',
    'eval_sha256': hashlib.sha256(eval_file.read_bytes()).hexdigest(),
    'prompt': e.get('prompt', ''),
    'score': {'passed': passed, 'total': len(want)},
}
(rec / 'record.json').write_text(json.dumps(record, indent=2) + '\n')
print(f"record: {rec}")
PY
    exit $?
    ;;
  --regrade)
    [ $# -eq 2 ] || { echo "usage: run.sh --regrade <record>" >&2; exit 2; }
    record=$2
    if [ ! -e "$record" ]; then
      echo "FAIL regrade: no such record: $record" >&2; exit 1
    fi
    if [ -f "$record" ]; then
      record=$(cd "$(dirname "$record")" && pwd)
    else
      record=$(cd "$record" && pwd)
    fi
    [ -f "$record/record.json" ] ||
      { echo "FAIL regrade: missing record file: $record/record.json" >&2; exit 1; }
    [ -f "$record/grading.json" ] ||
      { echo "FAIL regrade: missing stored grading.json in $record" >&2; exit 1; }
    meta=$(python3 - "$record/record.json" "$here" <<'PY'
import json, sys
from pathlib import Path
record = json.loads(Path(sys.argv[1]).read_text())
here = Path(sys.argv[2])
skill = record.get('skill')
eid = record.get('eval_id')
if not skill or eid is None:
    print("FAIL regrade: record names no skill or eval id", file=sys.stderr)
    raise SystemExit(1)
if not (here / skill / 'evals.json').is_file():
    print(f"FAIL regrade: no current eval file for {skill}", file=sys.stderr)
    raise SystemExit(1)
print(f"{skill}\t{eid}")
PY
) || exit 1
    IFS=$'\t' read -r skill eid <<< "$meta"
    echo "regrade record: $record"
    echo "--- graded against the current rubric ---"
    bash "$here/verify.sh" "$skill" "$eid" "$record"
    rc=$?
    python3 - "$record" "$here/$skill/evals.json" <<'PY'
import hashlib, json, sys
from pathlib import Path
record = Path(sys.argv[1])
eval_file = Path(sys.argv[2])
rec = json.loads((record / 'record.json').read_text())
grade = json.loads((record / 'grading.json').read_text())
data = json.loads(eval_file.read_text())
e = next((x for x in data.get('evals', []) if x.get('id') == rec.get('eval_id')), None)
if e is None:
    print(f"FAIL regrade: no eval {rec.get('eval_id')} in the current evals.json")
    raise SystemExit(1)
want = e.get('expectations', [])
if not want:
    print("FAIL regrade: the current eval has no expectations")
    raise SystemExit(1)
norm = lambda s: ' '.join(str(s).split())
got = grade.get('expectations', [])
new_passed = 0
for item in want:
    row = next((r for r in got if norm(r.get('text')) == norm(item)), None)
    if row is not None and row.get('passed') is True:
        new_passed += 1
old = rec.get('score', {})
old_passed = old.get('passed')
old_total = old.get('total')
new_total = len(want)
new_sha = hashlib.sha256(eval_file.read_bytes()).hexdigest()
old_sha = rec.get('eval_sha256', '')
print("--- recorded vs regraded ---")
print(f"recorded: {old_passed}/{old_total}")
print(f"regraded: {new_passed}/{new_total}")
if (old_passed, old_total) != (new_passed, new_total):
    print(f"score changed: {old_passed}/{old_total} -> {new_passed}/{new_total}")
else:
    print("score unchanged")
print(f"eval sha: {old_sha[:12]} -> {new_sha[:12]} ({'changed' if old_sha != new_sha else 'unchanged'})")
PY
    exit "$rc"
    ;;
  "")
    echo "usage: run.sh <skill> <eval-id> [with|without] | run.sh --inventory | run.sh --record <sandbox> | run.sh --regrade <record>" >&2
    exit 2
    ;;
esac

skill=$1
id=${2:-}
mode=${3:-with}
json="$here/$skill/evals.json"
[ -f "$json" ] || { echo "no such eval file: $json" >&2; exit 2; }
[ "$mode" = "with" ] || [ "$mode" = "without" ] || { echo "mode must be with or without" >&2; exit 2; }

meta=$(mktemp -d)
trap 'rm -rf "$meta"' EXIT
python3 - "$json" "$id" "$meta" <<'PY'
import json, sys
from pathlib import Path
f, eid, out = sys.argv[1], int(sys.argv[2]), Path(sys.argv[3])
data = json.loads(Path(f).read_text())
e = next((x for x in data['evals'] if x['id'] == eid), None)
if e is None:
    raise SystemExit(f"no eval {eid} in {f}")
(out / 'prompt').write_text(e['prompt'])
(out / 'expected').write_text(e['expected_output'])
(out / 'expectations').write_text('\n'.join(e.get('expectations', [])))
PY
[ $? -eq 0 ] || { echo "eval $id not found in $skill" >&2; exit 2; }

sandbox="${TMPDIR:-/tmp}/libra-skill-$skill-$id-$mode"
[ -e "$sandbox" ] && { echo "refusing: $sandbox exists; move it aside first" >&2; exit 1; }
mkdir -p "$sandbox"
bash "$here/fixtures.sh" "$sandbox" "$skill" "$id"

if [ "$mode" = "with" ]; then
  mkdir -p "$sandbox/.claude/skills"
  cp -R "$root"/skills/. "$sandbox/.claude/skills/"
  [ -d "$sandbox/.git" ] && printf '.claude/\n' >> "$sandbox/.git/info/exclude"
fi

echo "sandbox: $sandbox"
echo "mode: $mode"
if [ "$mode" = "with" ]; then
  echo "skill: $root/skills/$skill/SKILL.md"
else
  echo "skill: none (baseline)"
fi
echo "--- prompt ---"
cat "$meta/prompt"
echo
echo "--- expected ---"
cat "$meta/expected"
echo
echo "--- expectations ---"
cat "$meta/expectations"
echo
echo "--- after the run ---"
echo "bash evals/skills/verify.sh $skill $id $sandbox"
