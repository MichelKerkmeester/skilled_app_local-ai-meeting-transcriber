"""Shared by drawing-check.py and test-receipt.py: git, run folders and session files."""
import hashlib
import json
import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EXTRA = {"144": ROOT.parent / "144-resizable-panels"}
SESSIONS = Path.home() / ".claude/projects"


def git(*words):
    return subprocess.run(["git", "-C", str(ROOT), *words], capture_output=True, text=True)


def packet(number):
    """The folder of a phase, or of a packet outside this one that a phase waits for."""
    if number in EXTRA:
        return EXTRA[number]
    found = [path for path in ROOT.glob(f"{number}-*") if path.is_dir()]
    if not re.fullmatch(r"\d{3}", number) or len(found) != 1:
        raise SystemExit(f"unknown phase: {number}")
    return found[0]


def trailer(folder):
    return f"--grep=Spec: .*{folder.parent.name}/{folder.name}"


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def is_part_of(older, newer):
    return git("merge-base", "--is-ancestor", older, newer).returncode == 0


def tested_too_early(folder, commit):
    """Faults when the commit of a run is not on this branch or misses app work of the phase."""
    if not is_part_of(commit, "HEAD"):
        return ["the commit of the run is not part of this branch"]
    last = git("log", "-1", "--format=%H", trailer(folder), "--", ":/app").stdout.strip()
    if last and not is_part_of(last, commit):
        return ["the phase changed the app after the commit of the run"]
    return []


def run_commit(run):
    """The commit a passed run was built from. The lane prints it, and prints none for a tree with changes."""
    result = (run / "result.txt").read_text(errors="replace") if (run / "result.txt").exists() else ""
    ended = (run / "ended").read_text().split("\n") if (run / "ended").exists() else []
    commit = re.findall(r"^COMMIT ([0-9a-f]{40})$", result, re.M)
    if len(commit) != 1 or "RUN-ENDED 0" not in ended or not re.search(r"^RESULT PASSED$", result, re.M):
        return None
    return commit[0]


def short(path):
    return str(path).replace(str(Path.home()), "~", 1)


def session(name):
    """The entries of one Claude Code session file. The program writes that file, not the agent."""
    found = list(SESSIONS.glob(f"*/{name}.jsonl")) if re.fullmatch(r"[0-9a-f-]{36}", name or "") else []
    if len(found) != 1:
        return None
    entries = []
    for line in found[0].read_text(errors="replace").splitlines():
        try:
            entries.append(json.loads(line))
        except ValueError:
            continue
    return entries
