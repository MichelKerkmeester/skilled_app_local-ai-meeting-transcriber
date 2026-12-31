#!/usr/bin/env python3
"""Verify one item of the finish loop: finish_proof.py <item>

evidence.json beside loop.md names things only: {"<item>": {"commit": "<sha>", "runs": ["<run folder>"]},
"full-test": {"commit", "runs", "release": "<build log>", "alone": ["<run folder>"]}, "publish": {"clones": [["<folder>", "<remote>"]]},
"install": {"built": "<app bundle>"}}. The verdict comes from git and the raw logs.
"""
import json
import re
import subprocess
import sys
from pathlib import Path

PACKET = Path(__file__).resolve().parent.parent
REPO = PACKET.parents[4]
WORK = {
    "calendar-feel": "app/native/sources/native-app/calendar-screen-event-form.swift",
    "calendar-pictures": "app/native/sources/native-app/calendar-screen-panel-view.swift",
    "every-calendar": "app/native/sources/native-app/calendar-screen-column-model.swift",
    "calendar-saving": "app/native/sources/native-app/calendar-commit-gate.swift",
}
INSTALLED = Path("/Applications/Skilled Transcriber.app/Contents/MacOS/Transcriber")


def git(*words, at=REPO):
    return subprocess.run(["git", "-C", str(at), *words], capture_output=True, text=True)


def runs_pass(folders, alone=()):
    """Every log passed, or each failed test passed in all of at least three runs by itself."""
    logs = [p for f in folders for p in Path(f).expanduser().glob("*.log") if not p.name.startswith(("build", "shots-"))]
    failed, tests = set(), 0
    for path in logs:
        text = re.sub(r"\x1b\[[0-9;]*m", "", path.read_text(errors="replace"))
        ends = re.findall(r"Test run with (\d+) tests? .*?(passed|failed) after", text)
        if len(ends) != 1:
            return f"{path} has no end"
        tests += int(ends[0][0])
        if ends[0][1] == "failed":
            failed |= set(re.findall(r'Test "?([^"\n]+?)"? recorded an issue', text)) or {path.name}
    if not tests:
        return "no test ran"
    if failed:
        texts = [p.read_text(errors="replace") for f in alone for p in Path(f).expanduser().glob("*.log") if not p.name.startswith("build")]
        for name in failed:
            seen = [t for t in texts if name in t]
            if len(seen) < 3 or any("recorded an issue" in t for t in seen):
                return f"failed and not proven alone: {name}"
    return None


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    item, path = sys.argv[1], PACKET / "evidence.json"
    facts = json.loads(path.read_text()) if path.exists() else {}
    mine, tested = facts.get(item, {}), facts.get("full-test", {}).get("commit", "")
    fault = None
    if item in WORK:
        commit = mine.get("commit", "")
        if not commit or git("merge-base", "--is-ancestor", commit, "HEAD").returncode:
            fault = "its commit is not joined"
        elif WORK[item] not in git("diff", "--name-only", f"{commit}^1", commit).stdout.split():
            fault = f"its commit does not change {WORK[item]}"
        else:
            fault = runs_pass(mine.get("runs", []))
    elif item == "full-test":
        log = Path(mine.get("release", "")).expanduser()
        if not tested or git("merge-base", "--is-ancestor", tested, "HEAD").returncode:
            fault = "no joined commit is named"
        elif any(git("merge-base", "--is-ancestor", facts.get(i, {}).get("commit") or "none", tested).returncode for i in WORK):
            fault = "the tested commit does not hold all of the work"
        elif not log.is_file() or f"BUILT {tested}" not in log.read_text(errors="replace"):
            fault = "the release build of that commit does not stand"
        else:
            fault = runs_pass(mine.get("runs", []), mine.get("alone", []))
    elif item == "screenshots":
        done = subprocess.run([sys.executable, "-I", "scripts/checks/check_readme_images.py"], cwd=REPO, capture_output=True, text=True)
        fault = (done.stdout + done.stderr).strip()[-400:] if done.returncode else None
        if not fault and (not tested or git("diff", "--quiet", tested, "HEAD", "--", "app/native/sources").returncode):
            fault = "the app changed after its test"
    elif item == "publish":
        clones = mine.get("clones", [])
        if len(clones) != 2 or not tested:
            fault = "two remotes and a tested commit are needed"
        for folder, remote in clones:
            here = git("rev-parse", "HEAD", at=folder).stdout.strip()
            if not here or here not in git("ls-remote", remote, "main", at=folder).stdout:
                fault = "a remote does not hold the local commit"
        if not fault:
            want = git("rev-parse", f"{tested}:app/native/sources").stdout.strip()
            if not want or git("rev-parse", "HEAD:app/native/sources", at=clones[0][0]).stdout.strip() != want:
                fault = "the published app is not the tested one"
    elif item == "install":
        def ids(binary):
            return set(re.findall(r"UUID: (\S+)", subprocess.run(["dwarfdump", "--uuid", str(binary)], capture_output=True, text=True).stdout))
        built = ids(Path(mine.get("built", "")).expanduser() / "Contents/MacOS/Transcriber")
        if not built or built != ids(INSTALLED):
            fault = "the installed app is not the tested build"
    else:
        sys.exit(__doc__)
    print(f"{item}: {'FAILED, ' + fault if fault else 'PASSED'}")
    sys.exit(1 if fault else 0)


if __name__ == "__main__":
    main()
