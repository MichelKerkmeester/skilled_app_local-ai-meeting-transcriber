#!/usr/bin/env python3
# ───────────────────────────────────────────────────────────────
# COMPONENT: LOCAL SKILL SCAFFOLDER
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0

"""
Write a new sk-local--skilled-transcriber/ folder from this skill's templates.

Usage: python3 -I init_local_skill.py [--root DIR] [--dry-run]
Output: one line per file. Exit 0, or 1 when the folder exists, when git does not
        ignore it or when git already tracks a file in it. Nothing is overwritten.
The script also links changelog/sk-local--skilled-transcriber to the skill's own
changelog folder, relative, only when the root changelog/ folder stands there and
the link does not.
"""

import argparse
import os
import subprocess
import sys
from pathlib import Path
from typing import Optional

# ───────────────────────────────────────────────────────────────
# 1. CONFIGURATION
# ───────────────────────────────────────────────────────────────

LOCAL_NAME = "sk-local--skilled-transcriber"
TEMPLATES = Path(__file__).resolve().parent.parent / "assets" / "templates"
SUFFIX = ".tmpl"
CHANGELOG_TARGET = f"../{LOCAL_NAME}/changelog"


# ───────────────────────────────────────────────────────────────
# 2. CHECKS BEFORE WRITING
# ───────────────────────────────────────────────────────────────


def missing_changelog_link(root: Path) -> Optional[Path]:
    """Return the link path when the root changelog folder stands there and the link does not.

    Args:
        root: The repository root the local skill goes into.

    Returns:
        The path of the missing link, or None when there is no changelog folder or the link stands.
    """
    folder = root / "changelog"
    link = folder / LOCAL_NAME
    if folder.is_dir() and not os.path.lexists(link):
        return link
    return None


def git_problem(root: Path) -> str:
    """Say why git would pick the local skill up.

    Args:
        root: The repository root the local skill goes into.

    Returns:
        A one-line problem, or an empty string when the folder is safe or there is no repository.
    """
    def git(*args: str) -> "subprocess.CompletedProcess[str]":
        """Run one git command in the root and keep its output."""
        return subprocess.run(["git", "-C", str(root), *args], capture_output=True, text=True)

    if git("rev-parse", "--is-inside-work-tree").returncode != 0:
        return ""
    if git("ls-files", "--", LOCAL_NAME).stdout.strip():
        return f"git already tracks files in {LOCAL_NAME}/"
    if git("check-ignore", "-q", f"{LOCAL_NAME}/SKILL.md").returncode != 0:
        return f"git does not ignore {LOCAL_NAME}/. Add /{LOCAL_NAME}/ to .gitignore first"
    return ""


# ───────────────────────────────────────────────────────────────
# 3. MAIN
# ───────────────────────────────────────────────────────────────


def main() -> int:
    """Scaffold the local skill.

    Returns:
        0 when every file is written, 1 when the folder exists or git would pick it up.
    """
    parser = argparse.ArgumentParser(description="Scaffold a git-ignored local skill.")
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[2])
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()
    target = args.root / LOCAL_NAME
    problem = f"{target} already exists" if target.exists() else git_problem(args.root)
    if problem:
        print(f"FAIL  {problem}", file=sys.stderr)
        return 1
    for source in sorted(TEMPLATES.rglob("*" + SUFFIX)):
        relative = source.relative_to(TEMPLATES).as_posix()[:-len(SUFFIX)]
        relative = ".gitignore" if relative == "gitignore" else relative
        print(("would write  " if args.dry_run else "wrote  ") + f"{LOCAL_NAME}/{relative}")
        if not args.dry_run:
            path = target / relative
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(source.read_text(encoding="utf-8"), encoding="utf-8")
    link = missing_changelog_link(args.root)
    if link is not None:
        print(("would link  " if args.dry_run else "linked  ") + f"changelog/{LOCAL_NAME} -> {CHANGELOG_TARGET}")
        if not args.dry_run:
            link.symlink_to(CHANGELOG_TARGET)
    return 0


if __name__ == "__main__":
    sys.exit(main())
