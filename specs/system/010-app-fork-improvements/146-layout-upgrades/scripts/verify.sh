#!/usr/bin/env bash
# Verify one loop item of the layout phases: verify.sh <three digit phase number> [build]
# build: joined, tested, committed, validated and judged by a reviewer. Only the criteria that
#        criteria.json lists for the phase may be open, and they are printed.
# Without build: the same, and the phase is Complete with the accepting answer of the operator and every criterion Met.
# The resizable panels stand beside this folder and not in it, because one page here needs them first.
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
repo="$(git -C "$here" rev-parse --show-toplevel)"
number="${1:-}"; stage="${2:-close}"
if [[ "$number" == 144 ]]; then folder="$(dirname "$here")/144-resizable-panels"
else folder="$(find "$here" -maxdepth 1 -type d -name "$number-*")"; fi
[[ "$number" =~ ^[0-9]{3}$ && -d "$folder" && "$stage" =~ ^(build|close)$ ]] || { echo "unknown phase or stage: $*"; exit 1; }
phase="$(basename "$folder")"
fail=0
note() { echo "$phase: $1"; fail=1; }
rows="$(grep -E '^\| AC-[0-9]+ \|' "$folder/acceptance-criteria.md")"
[[ -n "$rows" ]] || note "no acceptance criteria"
unmet="$(grep -vE '\| Met \| [^|]* \| [^|]* \|$' <<< "$rows" | grep -oE '^\| AC-[0-9]+' | cut -c3-)"
stage_word=()
if [[ "$stage" == build ]]; then
  stage_word=(build)
  waits="$(python3 -c 'import json,sys; e=json.load(open(sys.argv[1])).get(sys.argv[2],{}); print(*e.get("tries",[]),e.get("answer",""),sep="\n")' "$here/scripts/criteria.json" "$number")"
  grep -xF "$waits" <<< "$unmet" | sed 's/^/open for the operator: /'
  unmet="$(grep -vxF "$waits" <<< "$unmet")"
else
  grep -qE '^\| \*\*Status\*\* \| Complete \|$' "$folder/spec.md" || note "the status is not Complete"
  if [[ "$number" == 001 ]]; then
    used=0
    for other in "$here"/0[0-9][0-9]-*/drawing-check.json; do
      other="$(basename "$(dirname "$other")")"
      [[ "$other" == 001-* ]] || { python3 "$here/scripts/drawing-check.py" check "${other:0:3}" build > /dev/null 2>&1 && used=1 && break; }
    done
    [[ $used -eq 1 ]] || note "no page phase that uses the parts passes its drawing check"
  fi
fi
[[ -z "$unmet" ]] || note "a criterion is not Met: $(tr '\n' ' ' <<< "$unmet")"
python3 "$here/scripts/drawing-check.py" check "$number" ${stage_word[@]+"${stage_word[@]}"} || note "the review fails"
python3 "$here/scripts/test-receipt.py" check "$number" || note "the tests are not proven"
(cd "$repo" && python3 -I scripts/checks/convention_check.py app | grep -q '^violations=0$') || note "the convention check fails"
(cd "$repo" && python3 -I scripts/checks/check_catalog_anchors.py --catalog app/feature-catalog --root app | grep -q 'violations=0$') || note "a catalogue reference is wrong"
[[ -z "$(git -C "$repo" status --porcelain -- app "$folder" "$here/scripts" "$here/mockups")" ]] || note "changes are not committed"
git -C "$repo" log -1 --format=%h --grep="Spec: .*$(basename "$(dirname "$folder")")/$phase" -- app | grep . > /dev/null || note "no app commit names this phase"
(cd "$repo" && bash .skilled/skills/system-spec-kit/runtime/cli/spec/validate.sh "$folder" --strict --quiet | grep 'RESULT: PASSED' > /dev/null) || note "strict validation fails"
[[ $fail -eq 0 ]] && echo "RESULT: PASSED" || echo "RESULT: FAILED"
exit "$fail"
