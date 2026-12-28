#!/usr/bin/env python3
"""Verify one step of the sweep rotation for the area of the open unit.

  sweep-proof.py <find|refute|repair|check>

The rotation repeats over the areas of goal.md. The runner does not pass the area to a
verify command, so this script reads the latest open `started` row of loop-state.jsonl
for the step and its area. Without an open started row (as in a baseline run before
`start`) it exits 1.

Evidence for an area sits under 007-sweep/evidence/<area>/:
  find.json     raw output of the finder for the area: commit and findings
  refute.json   the findings that stand, with false_finds, total_p1 and open ids
  refind.json   the finder output after the repairs, with no open P0 or P1
A repair commit for finding F-... carries the footer `Fixes: <id>` and changes app code
and a test. Its test run is recorded with `receipt.py write sweep-<area>-repair <run>`
and the closing check with `receipt.py write sweep-<area>-check <run>`.
"""
import json
import subprocess
import sys
from pathlib import Path

sys.dont_write_bytecode = True
PACKET = Path(__file__).resolve().parent.parent
PARENT = PACKET.parent
REPO = PARENT.parents[3]
sys.path.insert(0, str(PARENT / "scripts"))
import receipt as rcpt  # noqa: E402

EVIDENCE = PACKET / "evidence"
TRAILER = "149-ui-quality-loop/007-sweep"
STEPS = ("find", "refute", "repair", "check")


def git(*words):
    return subprocess.run(["git", "-C", str(REPO), *words], capture_output=True, text=True)


def open_area(step):
    path = PACKET / "loop-state.jsonl"
    if not path.exists():
        return None
    rows = []
    for line in path.read_text(errors="replace").splitlines():
        try:
            rows.append(json.loads(line))
        except ValueError:
            continue
    area = None
    for index, row in enumerate(rows):
        if row.get("item") != step or row.get("kind") != "started":
            continue
        candidate = row.get("area")
        later_work = any(
            other.get("item") == step and other.get("area") == candidate
            and other.get("kind") not in ("started", "baseline", "rebind", "verify_review", "rollback")
            for other in rows[index + 1:])
        if not later_work:
            area = candidate
    return area


def load(area, name):
    path = EVIDENCE / area / name
    if not path.exists():
        return None
    try:
        return json.loads(path.read_text())
    except ValueError:
        return None


def valid_findings(data, allowed=("P0", "P1", "P2")):
    if not isinstance(data, dict) or not isinstance(data.get("findings"), list):
        return False
    seen = set()
    for finding in data["findings"]:
        if not isinstance(finding, dict):
            return False
        for field in ("id", "page", "element", "rule", "measured", "state", "picture", "weight"):
            if not finding.get(field):
                return False
        if finding["weight"] not in allowed or finding["id"] in seen:
            return False
        seen.add(finding["id"])
    return True


def commits_for(finding_id):
    out = git("log", "--format=%H%x00%B%x01", "--all").stdout
    found = []
    for block in out.split("\x01"):
        if "\x00" not in block:
            continue
        commit, body = block.split("\x00", 1)
        if f"Fixes: {finding_id}" in body.splitlines():
            found.append(commit.strip())
    return found


def main():
    if len(sys.argv) != 2 or sys.argv[1] not in STEPS:
        sys.exit(__doc__)
    step = sys.argv[1]
    area = open_area(step)
    if not area:
        print(f"no open started unit for {step}; baseline fails by design")
        return 1
    folder = EVIDENCE / area
    faults = []
    if step == "find":
        data = load(area, "find.json")
        if not data or not valid_findings(data):
            faults.append("find.json is missing or lacks the fields of a finding")
        elif data.get("area") != area:
            faults.append("find.json names another area")
    elif step == "refute":
        found = load(area, "find.json")
        data = load(area, "refute.json")
        if not found or not valid_findings(found):
            faults.append("find.json is missing or invalid")
        elif not isinstance(data, dict) or not isinstance(data.get("open"), list):
            faults.append("refute.json is missing or names no open list")
        else:
            total_p1 = [f["id"] for f in found["findings"] if f["weight"] == "P1"]
            seen = {f.get("id") for f in found["findings"]}
            if any(one not in seen for one in data["open"]):
                faults.append("refute.json opens an id that the finder did not report")
            false_finds = data.get("false_finds")
            if not isinstance(false_finds, int) or false_finds < 0:
                faults.append("refute.json has no count of false finds")
            elif total_p1 and false_finds / len(total_p1) > 0.1:
                faults.append("more than one in ten P1 finds is false")
            checked = data.get("checked_pictures")
            if not isinstance(checked, list) or len(checked) < len(total_p1):
                faults.append("each P1 find needs its picture opened and named")
    elif step == "repair":
        data = load(area, "refute.json")
        if not data or not isinstance(data.get("open"), list):
            faults.append("refute.json is missing or names no open list")
        else:
            for finding_id in data["open"]:
                commits = commits_for(finding_id)
                if not commits:
                    faults.append(f"no commit carries Fixes: {finding_id}")
                    continue
                files = git("show", "--format=", "--name-only", commits[0]).stdout.splitlines()
                if not any(path.startswith("app/native/sources/") for path in files):
                    faults.append(f"the commit of {finding_id} changes no app source")
                if not any(path.startswith("app/native/tests/") for path in files):
                    faults.append(f"the commit of {finding_id} changes no test")
            if rcpt.check(f"sweep-{area}-repair", TRAILER) != 0:
                faults.append("the repair receipt does not pass")
    elif step == "check":
        data = load(area, "refind.json")
        if not data or not valid_findings(data):
            faults.append("refind.json is missing or lacks the fields of a finding")
        elif any(f["weight"] in ("P0", "P1") for f in data["findings"]):
            faults.append("the finder still reports a P0 or P1 in the area")
        if rcpt.check(f"sweep-{area}-check", TRAILER) != 0:
            faults.append("the check receipt does not pass")
    for fault in faults:
        print(f"{step} in {area}: {fault}")
    print(f"{step} in {area}: {'PASS' if not faults else 'FAIL'}")
    return 1 if faults else 0


if __name__ == "__main__":
    sys.exit(main())
