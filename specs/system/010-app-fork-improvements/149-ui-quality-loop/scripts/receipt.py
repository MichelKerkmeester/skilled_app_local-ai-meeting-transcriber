#!/usr/bin/env python3
"""Keep and check the proof that the tests of a loop item ran on a joined commit.

  receipt.py write <key> <run folder>   name the run that proves the item
  receipt.py check <key>                exit 1 unless the run covers the item as it is now

The receipt holds no verdict. It names the run folder and the digest of each log, and
`check` reads the suites, the test count and the commit from the logs again. A receipt
expires when a commit of the item touches the app after the tested commit, or when a
source file that commit touched changes after it.
"""
import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

sys.dont_write_bytecode = True

SCRIPTS = Path(__file__).resolve().parent
PACKET = SCRIPTS.parent
REPO = PACKET.parents[3]
RECEIPTS = PACKET / "receipts"


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def short(path):
    return str(path).replace(str(Path.home()), "~", 1)


def git(*words):
    return subprocess.run(["git", "-C", str(REPO), *words], capture_output=True, text=True)


def run_commit(run):
    """The commit a passed run was built from, as the lane prints it."""
    result = (run / "result.txt").read_text(errors="replace") if (run / "result.txt").exists() else ""
    ended = (run / "ended").read_text().split("\n") if (run / "ended").exists() else []
    commit = re.findall(r"^COMMIT ([0-9a-f]{40})$", result, re.M)
    if len(commit) != 1 or "RUN-ENDED 0" not in ended or not re.search(r"^RESULT PASSED$", result, re.M):
        return None
    return commit[0]


def logs(run):
    return sorted(path for path in run.glob("*.log")
                  if path.name != "build.log" and not path.name.startswith("shots-"))


def read(run):
    """Suites that passed, tests counted and faults, read from the raw logs."""
    passed, tests, faults = set(), 0, []
    for path in logs(run):
        text = re.sub(r"\x1b\[[0-9;]*m", "", path.read_text(errors="replace"))
        ends = re.findall(r"Test run with (\d+) tests? .*?(passed|failed) after", text)
        if len(ends) != 1 or ends[0][1] != "passed" or "recorded an issue" in text:
            faults.append(f"{path.name} did not pass")
            continue
        tests += int(ends[0][0])
        for title, name in re.findall(r'Suite (?:"(.*?)"|(\w+)) passed after', text):
            if title:
                passed.add(title)
            if name:
                passed.add(name)
    if not tests:
        faults.append("the run holds no test")
    return passed, tests, faults


def is_ancestor(older, newer):
    return git("merge-base", "--is-ancestor", older, newer).returncode == 0


def tested_too_early(trailer, commit):
    """Faults when the run commit is not on this branch or misses later app work."""
    if not is_ancestor(commit, "HEAD"):
        return ["the commit of the run is not part of this branch"]
    last = git("log", "-1", "--format=%H", f"--grep={trailer}", "--", ":/app").stdout.strip()
    if last and not is_ancestor(last, commit):
        return ["the item changed the app after the commit of the run"]
    return []


def write(key, run):
    commit = run_commit(run)
    if not commit:
        return "the run did not pass, has not ended or was built from changes that are not committed"
    RECEIPTS.mkdir(parents=True, exist_ok=True)
    receipt = {"run": short(run.resolve()), "commit": commit,
               "logs": {path.name: sha(path) for path in logs(run)}}
    (RECEIPTS / f"{key}.json").write_text(json.dumps(receipt, indent=1) + "\n")
    return check(key)


def check(key, trailer=None):
    path = RECEIPTS / f"{key}.json"
    if not path.exists():
        print(f"{key}: no receipt")
        return 1
    receipt = json.loads(path.read_text())
    run = Path(receipt["run"]).expanduser()
    commit = run_commit(run)
    if not commit:
        print(f"{key}: the run is gone, did not pass or names no commit")
        return 1
    passed, tests, faults = read(run)
    if receipt.get("commit") != commit:
        faults.append("the commit of the run changed")
    if receipt["logs"] != {log.name: sha(log) for log in logs(run)}:
        faults.append("the logs changed after the receipt was written")
    if trailer:
        faults += tested_too_early(trailer, commit)
        last = git("log", "-1", "--format=%H", f"--grep={trailer}", "--", ":/app").stdout.strip()
        touched = git("show", "--format=", "--name-only", last, "--", ":/app/native/sources").stdout.split()
        later = git("diff", "--name-only", commit, "HEAD", "--",
                    *[":/" + name for name in touched if name]).stdout.split() if touched else []
        if later:
            faults.append(f"{len(later)} source files changed after the tested commit, such as {later[0]}")
    for fault in faults:
        print(f"{key}: {fault}")
    print(f"{key}: tests={tests} suites={len(passed)} commit={commit[:9]} faults={len(faults)}")
    return 1 if faults else 0


def main():
    words = sys.argv[1:]
    if len(words) < 2 or words[0] not in ("write", "check"):
        sys.exit(__doc__)
    if words[0] == "write":
        if len(words) != 3:
            sys.exit("write takes a key and the folder of the run")
        result = write(words[1], Path(words[2]).expanduser())
        return 1 if isinstance(result, str) else result
    return check(words[1])


if __name__ == "__main__":
    sys.exit(main())
