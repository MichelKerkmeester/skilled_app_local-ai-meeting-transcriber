#!/usr/bin/env python3
# ───────────────────────────────────────────────────────────────
# COMPONENT: LOCAL SKILL CHECK
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0

"""
Read-only check of a local skill against git, its own files and the live library.

Usage: python3 -I check_local_skill.py [--root DIR] [--db PATH]
Output: one line per finding, starting with ok, note or FAIL. A note is something to look
        at, such as a meeting without a shared page. Exit 0, or 1 on any FAIL. Without a
        local skill it says so and exits 0.
"""

import argparse
import json
import os
import re
import sqlite3
import sys
from pathlib import Path
from typing import Dict, List, Tuple

sys.path.insert(0, str(Path(__file__).resolve().parent))
from init_local_skill import LOCAL_NAME, git_problem  # noqa: E402

# ───────────────────────────────────────────────────────────────
# 1. CONFIGURATION
# ───────────────────────────────────────────────────────────────

DEFAULT_DB = Path.home() / "Library/Application Support/Skilled Transcriber/transcriber.db"
Finding = Tuple[str, str]


# ───────────────────────────────────────────────────────────────
# 2. CHECKS
# ───────────────────────────────────────────────────────────────


def check_files(skill: Path) -> List[Finding]:
    """Check the package: required files, leftover placeholders and router paths.

    Args:
        skill: The local skill folder.

    Returns:
        One finding per problem, or a single ok finding.
    """
    found: List[Finding] = []
    for name in ("SKILL.md", "ROUTER.md"):
        if not (skill / name).is_file():
            found.append(("FAIL", f"{name} is missing"))
    for path in sorted(skill.rglob("*")):
        inside = path.relative_to(skill)
        if ".git" in inside.parts or path.suffix not in (".md", ".json"):
            continue
        if re.search(r"\{\{[A-Z_]+\}\}", path.read_text(encoding="utf-8")):
            found.append(("FAIL", f"{inside} still has a {{{{PLACEHOLDER}}}}"))
    router = skill / "ROUTER.md"
    if router.is_file():
        for name in sorted(set(re.findall(r'"((?:references|assets)/[^"]+\.md)"', router.read_text(encoding="utf-8")))):
            if not (skill / name).is_file():
                found.append(("FAIL", f"ROUTER.md names {name}, which does not exist"))
    return found or [("ok", "files: complete, no placeholder, every routed file exists")]


def folder_paths(db: sqlite3.Connection) -> Dict[int, str]:
    """Map each folder id to its 'Parent / Child' path.

    Args:
        db: The library, open read-only.

    Returns:
        The path of every live folder. A parent loop ends instead of running on.
    """
    rows = {fid: (name, parent) for fid, name, parent in db.execute("SELECT id, name, parent_id FROM meeting_folders")}
    paths = {}
    for fid in rows:
        parts, current = [], fid
        while current in rows and len(parts) <= len(rows):
            name, current = rows[current]
            parts.append(name)
        paths[fid] = " / ".join(reversed(parts))
    return paths


def check_rules(root: Path, skill: Path, paths: Dict[int, str]) -> List[Finding]:
    """Check that each filing rule names exactly one folder and that the copy is current.

    Args:
        root: The repository root, which holds local-settings.json.
        skill: The local skill folder, which holds the copy.
        paths: The folder paths from folder_paths.

    Returns:
        One finding per problem, or a single ok finding.
    """
    live = root / "local-settings.json"
    if not live.is_file():
        return [("note", "local-settings.json is absent, so no filing rule applies")]
    settings = json.loads(live.read_text(encoding="utf-8"))
    leaves = [path.split(" / ")[-1] for path in paths.values()]
    found: List[Finding] = []
    for rule in settings.get("filing_rules", []):
        name = rule.get("folder") or settings.get("company_folder", "")
        if leaves.count(name) != 1:
            found.append(("FAIL", f"filing rule {rule.get('rule')} names {name!r}, "
                                  f"and {leaves.count(name)} folders have that name"))
    copy = skill / "assets/local-settings.backup.json"
    if not copy.is_file():
        found.append(("note", "no copy of local-settings.json in assets/"))
    elif json.loads(copy.read_text(encoding="utf-8")) != settings:
        found.append(("FAIL", "assets/local-settings.backup.json differs from local-settings.json"))
    return found or [("ok", "filing rules: each names one folder, copy is current")]


def check_map(skill: Path, db: sqlite3.Connection, paths: Dict[int, str]) -> List[Finding]:
    """Check the folder map and list meetings in shared folders that have no page.

    Args:
        skill: The local skill folder, which holds assets/folder-map.json.
        db: The library, open read-only.
        paths: The folder paths from folder_paths.

    Returns:
        The findings, with an ok finding first when nothing fails.
    """
    source = skill / "assets/folder-map.json"
    if not source.is_file():
        return [("note", "no assets/folder-map.json")]
    data = json.loads(source.read_text(encoding="utf-8"))
    pages, left_out = data.get("pages", {}), data.get("left_out", {})
    mapped = {entry["path"]: entry for entry in data.get("folders", [])}
    found: List[Finding] = []
    for path in mapped:
        if list(paths.values()).count(path) != 1:
            found.append(("FAIL", f"folder-map.json names {path!r}, which is not one live folder"))
    for path in sorted(set(paths.values()) - set(mapped)):
        found.append(("note", f"live folder {path!r} is not in folder-map.json"))
    meetings = {str(mid): fid for mid, fid in db.execute("SELECT id, folder_id FROM meetings WHERE deleted_at IS NULL")}
    for mid in sorted(set(pages) & set(left_out), key=int):
        found.append(("FAIL", f"meeting {mid} has a page and is also left out"))
    for mid in sorted(set(pages) - set(meetings), key=int):
        found.append(("note", f"meeting {mid} has a page but is not in the library"))
    for mid, fid in sorted(meetings.items(), key=lambda item: int(item[0])):
        shared = bool(mapped.get(paths.get(fid, ""), {}).get("page"))
        if shared and mid not in pages and mid not in left_out:
            found.append(("note", f"meeting {mid} is in shared folder {paths[fid]!r} without a page"))
        if mid in pages and not shared:
            found.append(("FAIL", f"meeting {mid} has a page but its folder {paths.get(fid)!r} is not shared"))
    if not any(kind == "FAIL" for kind, _ in found):
        found.insert(0, ("ok", f"folder map: {len(mapped)} folders and {len(pages)} pages match the library"))
    return found


def check_changelog_link(root: Path) -> List[Finding]:
    """Hint when the root changelog folder holds no link to the local skill's changelog.

    Args:
        root: The repository root.

    Returns:
        One note with the command that makes the link, or nothing.
    """
    folder = root / "changelog"
    if not folder.is_dir() or os.path.lexists(folder / LOCAL_NAME):
        return []
    return [("note", f"changelog/{LOCAL_NAME} is missing. "
                     f"Link it with: ln -s ../{LOCAL_NAME}/changelog changelog/{LOCAL_NAME}")]


# ───────────────────────────────────────────────────────────────
# 3. MAIN
# ───────────────────────────────────────────────────────────────


def main() -> int:
    """Run every check.

    Returns:
        0 without a FAIL line and also without a local skill, otherwise 1.
    """
    parser = argparse.ArgumentParser(description="Check a local skill, read-only.")
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[2])
    parser.add_argument("--db", type=Path, default=DEFAULT_DB)
    args = parser.parse_args()
    skill = args.root / LOCAL_NAME
    if not skill.is_dir():
        print(f"ok    no {LOCAL_NAME}/ here, nothing to check")
        return 0
    problem = git_problem(args.root)
    found = [("FAIL", problem) if problem else ("ok", "git: the outer repository does not pick the folder up")]
    found += check_files(skill)
    found += check_changelog_link(args.root)
    try:
        db = sqlite3.connect(f"{args.db.resolve().as_uri()}?mode=ro", uri=True)
        paths = folder_paths(db)
        found += check_rules(args.root, skill, paths) + check_map(skill, db, paths)
        db.close()
    except (sqlite3.Error, ValueError, KeyError, AttributeError, TypeError) as error:
        found.append(("FAIL", f"library, settings or folder map could not be read: {error}"))
    for kind, text in found:
        print(f"{kind:<6}{text}")
    return int(any(kind == "FAIL" for kind, _ in found))


if __name__ == "__main__":
    sys.exit(main())
