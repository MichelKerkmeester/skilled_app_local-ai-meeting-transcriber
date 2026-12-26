#!/usr/bin/env python3
"""Keep and check the proof that the tests of a layout phase ran on a joined commit.

  test-receipt.py write <phase> <run folder>   name the run that proves the phase
  test-receipt.py check <phase>                exit 1 unless that run covers the phase as it is now

The receipt holds no result. It names the run folder and the digest of each log, and `check` reads
the suites, the totals and the commit from the logs again. A receipt expires when the phase changes
the app, or when a source file of the phase changes after the tested commit.
"""
import json
import re
import sys
from pathlib import Path

sys.dont_write_bytecode = True
from common import digest, git, packet, run_commit, short, tested_too_early, trailer  # noqa: E402

CRITERIA = json.loads((Path(__file__).resolve().parent / "criteria.json").read_text())


def named_suites(folder):
    """The suites of the phase stand in the protected list, so a changed goal cannot drop one.
    A name without `Tests` at its end stands for a suite that begins with it and is still to be written."""
    return CRITERIA[folder.name[:3]]["suites"]


def titles(commit):
    """Display title of a suite to its type names, as the tests stood at the commit."""
    source = git("grep", "-h", "-A6", "-E", r"@Suite\(", commit, "--", ":/app/native").stdout
    found = {}
    for title, name in re.findall(r'@Suite\(\s*"((?:[^"\\]|\\.)*)"(?:(?!@Suite).)*?\b(?:struct|class|enum|actor) (\w+)', source, re.S):
        found.setdefault(title.replace('\\"', '"'), set()).add(name)
    return found


def logs(run):
    return sorted(path for path in run.glob("*.log") if path.name != "build.log" and not path.name.startswith("shots-"))


def read(run, commit):
    """Suites that passed, count of tests and faults, from the raw logs."""
    names, passed, tests, faults = titles(commit), set(), 0, []
    for path in logs(run):
        text = re.sub(r"\x1b\[[0-9;]*m", "", path.read_text(errors="replace"))
        ends = re.findall(r"Test run with (\d+) tests? .*?(passed|failed) after", text)
        if len(ends) != 1 or ends[0][1] != "passed" or "recorded an issue" in text:
            faults.append(f"{path.name} did not pass")
            continue
        tests += int(ends[0][0])
        for title, name in re.findall(r'Suite (?:"(.*?)"|(\w+)) passed after', text):
            passed |= names.get(title, {title}) if title else {name}
    if not tests:
        faults.append("the run holds no test")
    return passed, tests, faults


def write(folder, run):
    if not run_commit(run):
        sys.exit("the run did not pass, has not ended or was built from changes that are not committed")
    receipt = {"run": short(run.resolve()), "logs": {path.name: digest(path) for path in logs(run)}}
    (folder / "test-receipt.json").write_text(json.dumps(receipt, indent=1) + "\n")
    return check(folder)


def check(folder):
    path = folder / "test-receipt.json"
    if not path.exists():
        print(f"{folder.name}: no test receipt")
        return 1
    receipt = json.loads(path.read_text())
    run = Path(receipt["run"]).expanduser()
    commit = run_commit(run)
    if not commit:
        print(f"{folder.name}: the run is gone, did not pass or names no commit")
        return 1
    passed, tests, faults = read(run, commit)
    if receipt["logs"] != {log.name: digest(log) for log in logs(run)}:
        faults.append("the logs changed after the receipt was written")
    faults += [f"the suite {name} did not pass" for name in named_suites(folder)
               if not (name in passed if name.endswith("Tests") else any(suite.startswith(name) for suite in passed))]
    faults += tested_too_early(folder, commit)
    touched = git("log", "--format=", "--name-only", trailer(folder), "--", ":/app/native/sources").stdout.split("\n")
    touched = sorted({":/" + name for name in touched if name})
    later = git("diff", "--name-only", commit, "HEAD", "--", *touched).stdout.split() if touched else []
    if later:
        faults.append(f"{len(later)} source files of the phase changed after the tested commit, such as {later[0]}")
    for fault in faults:
        print(f"{folder.name}: {fault}")
    print(f"tests={tests} suites={len(passed)} commit={commit[:9]} faults={len(faults)}")
    return 1 if faults else 0


def main():
    if len(sys.argv) < 3 or sys.argv[1] not in ("write", "check"):
        sys.exit(__doc__)
    folder = packet(sys.argv[2])
    if sys.argv[1] == "check":
        return check(folder)
    if len(sys.argv) != 4:
        sys.exit("name the folder of the run")
    return write(folder, Path(sys.argv[3]).expanduser())


if __name__ == "__main__":
    sys.exit(main())
