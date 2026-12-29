#!/usr/bin/env python3
"""Verify one track of the refinement rounds.

  round_proof.py <ui-ux|design-system|speed|logic|tests|join> [round]

Without a round it takes the latest open `started` row of loop-state.jsonl. The file
evidence/<round>.json names folders only: {"tests": {"<track>": "<run folder>"},
"join": "<run folder>", "release": "<build log>", "commit": "<sha>"}. The verdict is read
from the raw logs and from git, never from that file.
"""
import json
import re
import subprocess
import sys
from pathlib import Path

PACKET = Path(__file__).resolve().parent.parent
REPO = PACKET.parents[4]
TRACKS = ("ui-ux", "design-system", "speed", "logic", "tests")


def git(*words):
    return subprocess.run(["git", "-C", str(REPO), *words], capture_output=True, text=True)


def open_round(item):
    path = PACKET / "loop-state.jsonl"
    if not path.exists():
        return None
    for line in reversed(path.read_text(errors="replace").splitlines()):
        try:
            row = json.loads(line)
        except ValueError:
            continue
        if row.get("item") == item:
            return row.get("area") if row.get("kind") == "started" else None
    return None


def log_faults(folder):
    logs = [p for p in Path(folder).expanduser().glob("*.log") if not p.name.startswith(("build", "shots-"))]
    faults, tests = [], 0
    for path in logs:
        text = re.sub(r"\x1b\[[0-9;]*m", "", path.read_text(errors="replace"))
        ends = re.findall(r"Test run with (\d+) tests? .*?(passed|failed) after", text)
        if len(ends) != 1 or ends[0][1] != "passed" or "recorded an issue" in text:
            faults.append(f"{path.name} did not pass")
        else:
            tests += int(ends[0][0])
    return faults if tests else faults + [f"no passed test in {folder}"]


def track_commits(name, track):
    out = git("log", "--format=%H", "--extended-regexp", f"--grep=^Refine: {name}/{track}$", "HEAD").stdout.split()
    return out


def main():
    if len(sys.argv) not in (2, 3) or sys.argv[1] not in TRACKS + ("join",):
        sys.exit(__doc__)
    track = sys.argv[1]
    name = sys.argv[2] if len(sys.argv) == 3 else open_round(track)
    if not name:
        sys.exit(f"FAIL {track}: no open round")
    path = PACKET / "evidence" / f"{name}.json"
    if not path.exists():
        sys.exit(f"FAIL {track}: {path.name} is missing")
    named = json.loads(path.read_text())
    faults = []
    if track == "join":
        commit = named.get("commit", "")
        if git("merge-base", "--is-ancestor", commit or "none", "HEAD").returncode:
            faults.append("the joined commit is not on this branch")
        if not any(git("merge-base", "--is-ancestor", c, commit).returncode == 0
                   for t in TRACKS for c in track_commits(name, t)):
            faults.append("the joined commit holds no work of this round")
        faults += log_faults(named.get("join", "/nowhere"))
        release = Path(named.get("release", "/nowhere")).expanduser()
        if not release.is_file() or f"BUILT {commit}" not in release.read_text(errors="replace"):
            faults.append("the release build of this commit is missing")
    else:
        commits = track_commits(name, track)
        files = [f for c in commits for f in git("show", "--format=", "--name-only", c).stdout.split("\n") if f]
        if not commits:
            faults.append("no commit with the footer of this round")
        elif not any("/tests/" in f or f.startswith("scripts/") for f in files):
            faults.append("no commit of this round changes a test or a check")
        faults += log_faults(named.get("tests", {}).get(track, "/nowhere"))
    print(f"{'FAIL' if faults else 'PASS'} {name}/{track}" + "".join(f"\n  {f}" for f in faults))
    sys.exit(bool(faults))


if __name__ == "__main__":
    main()
