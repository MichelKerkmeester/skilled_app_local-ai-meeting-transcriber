#!/usr/bin/env python3
"""Verify one item of the graph loop of packet 149.

  verify_item.py <item>

The command prints the check it made and exits 1 until the work of the item stands in the
repository and its proof is readable. It never reads a typed verdict. For an item with
tests it re-reads the raw test logs that `receipt.py write <item> <run>` recorded, and
checks the commit that carries the item's Spec trailer against the repository. Other
items check the files, greps and scripts that the order names.
"""
import hashlib
import json
import os
import subprocess
import sys
from pathlib import Path

sys.dont_write_bytecode = True
SCRIPTS = Path(__file__).resolve().parent
sys.path.insert(0, str(SCRIPTS))
import receipt as rcpt  # noqa: E402

REPO = rcpt.REPO
BASE = REPO / "specs/system/010-app-fork-improvements"
TRAILER = {
    "finder": "149-ui-quality-loop/006-finder",
    "menus": "149-ui-quality-loop/001-menus-pointer-tooltip",
    "meetings-week": "149-ui-quality-loop/002-meetings-week-and-ready-rows",
    "people": "149-ui-quality-loop/003-people-and-dictionary-feedback",
    "rows": "149-ui-quality-loop/004-whole-rows",
    "notes": "149-ui-quality-loop/005-notes-bubble-and-colours",
    "hide": "149-ui-quality-loop/009-hide-recording-window",
    "veil": "149-ui-quality-loop/010-veil-every-monitor",
    "ready-rows": "149-ui-quality-loop/002-meetings-week-and-ready-rows",
    "speed-marks": "151-speed-and-memory",
    "memory": "151-speed-and-memory",
    "removal": "148-remove-quill-and-cotypist",
    "parts-build": "150-parts-on-untitled-ui",
    "rules-and-docs": "149-ui-quality-loop/008-rules-and-docs",
    "sweep": "149-ui-quality-loop/007-sweep",
}
DEPS = {
    "version-2": ["finder", "menus", "meetings-week", "people", "rows", "notes",
                  "hide", "veil", "ready-rows", "speed-marks", "memory", "removal"],
    "version-3": ["version-2", "parts-build", "sweep", "rules-and-docs"],
}
GATE_RECEIPTS = {
    "version-2": ["version-2-full", "version-2-speed"],
    "version-3": ["version-3-full", "version-3-speed"],
}


def git(*words):
    return subprocess.run(["git", "-C", str(REPO), *words], capture_output=True, text=True)


def last_commit(trailer):
    return git("log", "-1", "--format=%H", f"--grep=Spec: .*{trailer}", "--", ":/app").stdout.strip()


def changed_files(trailer):
    commit = last_commit(trailer)
    if not commit:
        return []
    out = git("show", "--format=", "--name-only", commit).stdout
    return [line for line in out.splitlines() if line]


def fail(faults, text):
    faults.append(text)
    print(f"FAIL {text}")


def need_receipt(faults, key, trailer):
    if rcpt.check(key, trailer) != 0:
        faults.append(f"the receipt of {key} does not pass")


def need_commit(faults, item, touches=()):
    trailer = TRAILER[item]
    commit = last_commit(trailer)
    if not commit:
        fail(faults, f"no commit of this item names Spec: .*{trailer}")
        return []
    files = changed_files(trailer)
    if not any("app/" in path for path in files):
        fail(faults, f"the commit of {item} changes nothing under app/")
    for needle in touches:
        if not any(needle in path for path in files):
            fail(faults, f"the commit of {item} changes nothing that names {needle}")
    return files


def check_hidden_list(faults):
    env = os.environ.get("FINDER_HIDDEN")
    if not env:
        fail(faults, "FINDER_HIDDEN is missing; the main session holds the hidden held-out list and runs it itself")
        return
    path = Path(env)
    if not path.is_file():
        fail(faults, "the file named by FINDER_HIDDEN is missing")
        return
    config_path = SCRIPTS / "finder-heldout.json"
    try:
        hidden = json.loads(config_path.read_text()).get("hidden", {})
    except (OSError, ValueError):
        hidden = {}
    expected = hidden.get("sha256")
    if not isinstance(expected, str) or len(expected) != 64:
        fail(faults, "scripts/finder-heldout.json names no hidden sha256")
        return
    actual = hashlib.sha256(path.read_bytes()).hexdigest()
    if actual != expected:
        fail(faults, "the file named by FINDER_HIDDEN does not match the hidden sha256 in scripts/finder-heldout.json")


def need_file(faults, rel):
    if not (REPO / rel).exists():
        fail(faults, f"{rel} is missing")


def need_grep(faults, term, path):
    if git("grep", "-q", "-e", term, "--", path).returncode != 0:
        fail(faults, f"no line under {path} names {term}")


def check_item(item, seen):
    faults = []
    if item in ("version-2", "version-3"):
        for dep in DEPS[item]:
            check_item(dep, seen)
        for key in GATE_RECEIPTS[item]:
            need_receipt(faults, key, None)
        print(f"{item}: {'PASS' if not faults else 'FAIL'}")
        return not faults and all(not check_item(dep, seen) for dep in DEPS[item])

    if item == "finder":
        need_receipt(faults, "finder", TRAILER[item])
        need_commit(faults, item, ["app/native"])
        need_file(faults, "app/native/tests/transcriber-tests/ui-finder-tests.swift")
        need_grep(faults, "InterfaceFinderTests", "app/native")
        check_hidden_list(faults)
    elif item == "menus":
        need_receipt(faults, "menus", TRAILER[item])
        files = need_commit(faults, item, ["design-system"])
        if not any("/tests/" in path for path in files):
            fail(faults, "the commit of menus adds or changes no test")
    elif item == "meetings-week":
        need_receipt(faults, "meetings-week", TRAILER[item])
        files = need_commit(faults, item, ["meetings-week.swift"])
        if not any("folders-page.swift" in path for path in files):
            fail(faults, "the commit of meetings-week does not change folders-page.swift")
    elif item == "people":
        need_receipt(faults, "people", TRAILER[item])
        files = need_commit(faults, item, [])
        if not any(name in path for path in files for name in (
                "person-details-view.swift", "people-view.swift", "person-card-view.swift")):
            fail(faults, "the commit of people changes no People or Dictionary view")
    elif item == "rows":
        need_receipt(faults, "rows", TRAILER[item])
        files = need_commit(faults, item, ["design-system"])
        if not any("/tests/" in path for path in files):
            fail(faults, "the commit of rows adds or changes no test")
    elif item == "notes":
        need_receipt(faults, "notes", TRAILER[item])
        files = need_commit(faults, item, [])
        if not any(name in path for path in files for name in (
                "notes-block-editor.swift", "action-panel.swift", "notes-block-page.swift")):
            fail(faults, "the commit of notes changes no notes editor file")
    elif item == "hide":
        need_receipt(faults, "hide", TRAILER[item])
        files = need_commit(faults, item, [])
        if not any(name in path for path in files for name in (
                "floating-indicator-controller.swift", "meeting-recorder-view.swift",
                "settings-definitions.swift")):
            fail(faults, "the commit of hide changes no recorder or settings file")
    elif item == "veil":
        need_receipt(faults, "veil", TRAILER[item])
        files = need_commit(faults, item, [])
        if not any(name in path for path in files for name in (
                "meeting-now-overlay.swift", "veil-keyboard.swift", "controller.swift",
                "veil-displays.swift")):
            fail(faults, "the commit of veil changes no overlay, keyboard or controller file")
        if not any("/tests/" in path for path in files):
            fail(faults, "the commit of veil adds or changes no test")
    elif item == "ready-rows":
        need_receipt(faults, "ready-rows", TRAILER[item])
        need_commit(faults, item, ["ready-week-rows.swift"])
        need_file(faults, "app/native/sources/native-app/ready-week-rows.swift")
        need_file(faults, "app/native/tests/transcriber-tests/ready-week-rows-tests.swift")
        need_grep(faults, "struct ReadyWeek", "app/native/sources/native-app/ready-week-rows.swift")
        need_grep(faults, "struct ReadyRow", "app/native/sources/native-app/ready-week-rows.swift")
        source = (REPO / "app/native/sources/native-app/ready-week-rows.swift")
        if source.exists() and "View" in source.read_text(errors="replace"):
            # A plain value type carries no SwiftUI view. Import lines are not allowed either.
            text = source.read_text(errors="replace")
            if "import SwiftUI" in text or ": View" in text or "some View" in text:
                fail(faults, "ready-week-rows.swift carries a view")
    elif item == "speed-marks":
        need_commit(faults, item, ["scripts/speed"])
        need_file(faults, "app/scripts/speed/run.sh")
        need_file(faults, "app/scripts/speed/README.md")
        need_file(faults, "app/native/tests/transcriber-tests/speed-signpost-tests.swift")
        need_grep(faults, "OSSignposter", "app/native/sources")
        need_grep(faults, "SpeedSignpostTests", "app/native/tests")
        data_path = BASE / "151-speed-and-memory/reports/speed.json"
        if not data_path.exists():
            fail(faults, "reports/speed.json of packet 151 is missing")
        else:
            try:
                data = json.loads(data_path.read_text())
            except ValueError:
                data = {}
            actions = data.get("actions") if isinstance(data, dict) else None
            mac = data.get("mac") if isinstance(data, dict) else None
            memory = data.get("memory") if isinstance(data, dict) else None
            if not isinstance(actions, list) or len(actions) != 10:
                fail(faults, "reports/speed.json does not hold the ten actions")
            else:
                for action in actions:
                    if not isinstance(action, dict) or any(key not in action for key in (
                            "name", "median_ms", "p95_ms", "worst_ms", "p95_frames")):
                        fail(faults, "an action of reports/speed.json lacks its figures")
                        break
            if not isinstance(mac, dict) or any(key not in mac for key in ("load", "power", "builds")):
                fail(faults, "reports/speed.json lacks the state of the Mac")
            if not isinstance(memory, dict) or any(key not in memory for key in (
                    "start", "after_walk", "after_50_meetings")):
                fail(faults, "reports/speed.json lacks the memory readings")
        need_file(faults, "specs/system/010-app-fork-improvements/151-speed-and-memory/reports/speed.md")
    elif item == "memory":
        need_receipt(faults, "memory", TRAILER[item])
        need_commit(faults, item, ["app/native"])
        need_file(faults, "app/native/tests/transcriber-tests/memory-regression-tests.swift")
        need_grep(faults, "MemoryRegressionTests", "app/native/tests")
        findings = BASE / "151-speed-and-memory/reports/memory-findings.md"
        if not findings.exists():
            fail(faults, "reports/memory-findings.md of packet 151 is missing")
        else:
            text = findings.read_text(errors="replace")
            for number in range(1, 11):
                if f"M{number}" not in text:
                    fail(faults, f"reports/memory-findings.md lacks finding M{number}")
        scan = BASE / "151-speed-and-memory/reports/memory-scan.md"
        if not scan.exists():
            fail(faults, "reports/memory-scan.md of packet 151 is missing")
        else:
            text = scan.read_text(errors="replace")
            for word in ("addObserver", "Timer", "sqlite3_open", "grows"):
                if word.lower() not in text.lower():
                    fail(faults, f"reports/memory-scan.md names no {word}")
    elif item == "removal":
        need_receipt(faults, "removal", TRAILER[item])
        need_commit(faults, item, ["app/native"])
        script = BASE / "148-remove-quill-and-cotypist/scripts/check-removal.py"
        result = subprocess.run([sys.executable, str(script)], cwd=str(REPO), capture_output=True, text=True)
        if result.returncode != 0:
            fail(faults, "check-removal.py fails: " + (result.stdout + result.stderr).strip()[-300:])
        need_file(faults, "app/native/tests/transcriber-tests/legacy-data-preservation-tests.swift")
        need_grep(faults, "LegacyDataPreservationTests", "app/native/tests")
    elif item == "parts-build":
        need_receipt(faults, "parts-build", TRAILER[item])
        files = need_commit(faults, item, ["design-system"])
        if not any("/tests/" in path for path in files):
            fail(faults, "the commit of parts-build adds or changes no test")
        if (REPO / "app/native/sources/native-app/design-system/molecules/toolbar-tabs.swift").exists():
            fail(faults, "design-system/molecules/toolbar-tabs.swift still stands")
    elif item == "parts-drawing":
        for group in range(1, 5):
            folder = BASE / "150-parts-on-untitled-ui/drawings" / f"group-{group}"
            pictures = sorted(folder.glob("*.png")) if folder.exists() else []
            if len(pictures) < 3 or any(path.stat().st_size < 1000 for path in pictures):
                fail(faults, f"drawings/group-{group} holds fewer than three pictures")
        answers = BASE / "150-parts-on-untitled-ui/drawings/answers.md"
        if not answers.exists():
            fail(faults, "drawings/answers.md with the owner's answers is missing")
        else:
            text = answers.read_text(errors="replace")
            for group in range(1, 5):
                if f"group-{group}" not in text:
                    fail(faults, f"drawings/answers.md names no answer to group-{group}")
        print(f"parts-drawing: {'PASS' if not faults else 'FAIL'}")
        return not faults
    elif item == "rules-and-docs":
        need_commit(faults, item, ["design-system/DESIGN.md"])
        design = REPO / "app/design-system/DESIGN.md"
        skill_files = list((REPO / "sk-code--skilled-transcriber").rglob("*.md"))
        rules = [
            "Content sets the size",
            "One edge, one height",
            "One click, and you see it",
            "Nothing without a meaning",
            "Show what is used",
            "One row, one text size",
            "Gray is for what you may skip",
        ]
        for rule in rules:
            if not design.exists() or rule not in design.read_text(errors="replace"):
                fail(faults, f"DESIGN.md does not name the rule: {rule}")
            if not any(rule in path.read_text(errors="replace") for path in skill_files):
                fail(faults, f"the code skill does not name the rule: {rule}")
    elif item == "sweep":
        result = subprocess.run(
            ["node", ".skilled/skills/system-deep-loop/deep-loop/scripts/loop.cjs", "status",
             "--packet", str(BASE / "149-ui-quality-loop/007-sweep")],
            cwd=str(REPO), capture_output=True, text=True)
        if '"stop":"done"' not in (result.stdout or ""):
            fail(faults, "the loop of 007-sweep is not done")
    else:
        fail(faults, f"unknown item {item}")

    print(f"{item}: {'PASS' if not faults else 'FAIL'}")
    return not faults


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    ok = check_item(sys.argv[1], set())
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
