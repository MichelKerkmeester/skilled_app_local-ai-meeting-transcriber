#!/usr/bin/env python3
# ───────────────────────────────────────────────────────────────
# COMPONENT: LOCAL SKILL TESTS
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0

"""Tests for the local skill scaffolder and check, on an invented library.

Usage: python3 -m unittest discover -s sk-setup--skilled-transcriber/tests
Output: the unittest report. Every case works in a temporary folder.
"""

import json
import os
import re
import sqlite3
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from typing import Dict, List

# ───────────────────────────────────────────────────────────────
# 1. CONFIGURATION
# ───────────────────────────────────────────────────────────────

SCRIPTS = Path(__file__).resolve().parent.parent / "scripts"
LOCAL = "sk-local--skilled-transcriber"


# ───────────────────────────────────────────────────────────────
# 2. TESTS
# ───────────────────────────────────────────────────────────────


class LocalSkillTests(unittest.TestCase):
    """The scaffold, the check and the changelog link."""

    def setUp(self) -> None:
        """Make a git repository that ignores the local skill and a library of three meetings."""
        self.folder = tempfile.TemporaryDirectory()
        self.addCleanup(self.folder.cleanup)
        self.root = Path(self.folder.name).resolve()
        self.skill = self.root / LOCAL
        subprocess.run(["git", "init", "-q", str(self.root)], check=True)
        (self.root / ".gitignore").write_text(f"/{LOCAL}/\n")
        self.db = self.root / "library.db"
        db = sqlite3.connect(self.db)
        db.executescript(
            "CREATE TABLE meeting_folders (id INTEGER, name TEXT, parent_id INTEGER);"
            "CREATE TABLE meetings (id INTEGER, folder_id INTEGER, deleted_at TEXT);"
            "INSERT INTO meeting_folders VALUES (1, 'Planning', NULL), (2, 'Roadmap', 1);"
            "INSERT INTO meetings VALUES (10, 2, NULL), (11, 2, NULL), (12, 1, NULL);")
        db.commit()
        db.close()

    def run_script(self, name: str, *extra: str) -> "subprocess.CompletedProcess[str]":
        """Run one script on the temporary root."""
        return subprocess.run([sys.executable, "-I", str(SCRIPTS / name), "--root", str(self.root), *extra],
                              capture_output=True, text=True)

    def check(self) -> "subprocess.CompletedProcess[str]":
        """Run the check on the invented library."""
        return self.run_script("check_local_skill.py", "--db", str(self.db))

    def build(self) -> None:
        """Scaffold a local skill and fill it so that the check passes."""
        self.assertEqual(self.run_script("init_local_skill.py").returncode, 0)
        for path in self.skill.rglob("*"):
            if path.suffix in (".md", ".json"):
                path.write_text(re.sub(r"\{\{[A-Z_]+\}\}", "Invented", path.read_text()))
        self.write_map(["Planning", "Planning / Roadmap"], {"10": "p1"}, {"11": "operator"})
        settings = json.dumps({"filing_rules": [{"rule": 1, "folder": "Roadmap", "title_contains": "roadmap"}]})
        (self.root / "local-settings.json").write_text(settings)
        (self.skill / "assets/local-settings.backup.json").write_text(settings)

    def write_map(self, paths: List[str], pages: Dict[str, str], left_out: Dict[str, str]) -> None:
        """Write a folder map in which every subfolder is shared."""
        folders = [{"path": path, "page": "f1" if "/" in path else None, "url": None} for path in paths]
        (self.skill / "assets/folder-map.json").write_text(
            json.dumps({"folders": folders, "pages": pages, "left_out": left_out}))

    def test_a_checkout_without_the_folder_is_fine(self) -> None:
        done = self.check()
        self.assertEqual((done.returncode, done.stderr), (0, ""))
        self.assertIn("nothing to check", done.stdout)

    def test_a_fresh_scaffold_fails_until_it_is_filled(self) -> None:
        self.assertEqual(self.run_script("init_local_skill.py").returncode, 0)
        self.assertIn("PLACEHOLDER", self.check().stdout)
        self.assertEqual(self.check().returncode, 1)

    def test_a_filled_skill_passes_and_git_sees_nothing(self) -> None:
        self.build()
        done = self.check()
        self.assertEqual(done.returncode, 0, done.stdout)
        self.assertNotIn("note", done.stdout)
        status = subprocess.run(["git", "-C", str(self.root), "status", "--short"], capture_output=True, text=True)
        self.assertNotIn(LOCAL, status.stdout)

    def test_nothing_is_overwritten(self) -> None:
        self.build()
        before = (self.skill / "SKILL.md").read_text()
        self.assertEqual(self.run_script("init_local_skill.py").returncode, 1)
        self.assertEqual((self.skill / "SKILL.md").read_text(), before)

    def test_a_folder_git_would_pick_up_is_refused(self) -> None:
        (self.root / ".gitignore").write_text("")
        self.assertEqual(self.run_script("init_local_skill.py").returncode, 1)
        self.assertFalse(self.skill.exists())

    def test_a_dry_run_writes_nothing(self) -> None:
        self.assertEqual(self.run_script("init_local_skill.py", "--dry-run").returncode, 0)
        self.assertFalse(self.skill.exists())

    def test_the_scaffold_links_the_changelog_when_the_folder_stands_there(self) -> None:
        (self.root / "changelog").mkdir()
        self.assertEqual(self.run_script("init_local_skill.py").returncode, 0)
        link = self.root / "changelog" / LOCAL
        self.assertTrue(link.is_symlink())
        self.assertEqual(os.readlink(link), f"../{LOCAL}/changelog")

    def test_no_changelog_folder_means_no_link(self) -> None:
        self.assertEqual(self.run_script("init_local_skill.py").returncode, 0)
        self.assertFalse(os.path.lexists(self.root / "changelog" / LOCAL))

    def test_an_existing_link_is_left_alone(self) -> None:
        (self.root / "changelog").mkdir()
        link = self.root / "changelog" / LOCAL
        os.symlink("../elsewhere", link)
        self.assertEqual(self.run_script("init_local_skill.py").returncode, 0)
        self.assertEqual(os.readlink(link), "../elsewhere")

    def test_a_dry_run_links_nothing(self) -> None:
        (self.root / "changelog").mkdir()
        done = self.run_script("init_local_skill.py", "--dry-run")
        self.assertEqual(done.returncode, 0)
        self.assertIn("would link", done.stdout)
        self.assertFalse(os.path.lexists(self.root / "changelog" / LOCAL))

    def test_the_check_hints_when_the_link_is_missing(self) -> None:
        self.build()
        (self.root / "changelog").mkdir()
        done = self.check()
        self.assertEqual(done.returncode, 0, done.stdout)
        self.assertIn(f"changelog/{LOCAL} is missing", done.stdout)
        self.assertNotIn("FAIL", done.stdout)

    def test_the_check_is_quiet_when_the_link_stands(self) -> None:
        self.build()
        (self.root / "changelog").mkdir()
        os.symlink(f"../{LOCAL}/changelog", self.root / "changelog" / LOCAL)
        done = self.check()
        self.assertEqual(done.returncode, 0, done.stdout)
        self.assertNotIn("is missing", done.stdout)

    def test_a_renamed_folder_fails_the_map_and_the_rule(self) -> None:
        self.build()
        db = sqlite3.connect(self.db)
        db.execute("UPDATE meeting_folders SET name = 'Plans' WHERE id = 2")
        db.commit()
        db.close()
        done = self.check()
        self.assertEqual(done.returncode, 1)
        self.assertIn("filing rule 1 names 'Roadmap', and 0 folders", done.stdout)
        self.assertIn("'Planning / Roadmap', which is not one live folder", done.stdout)

    def test_a_meeting_without_a_page_is_a_note(self) -> None:
        self.build()
        self.write_map(["Planning", "Planning / Roadmap"], {"10": "p1"}, {})
        done = self.check()
        self.assertEqual(done.returncode, 0)
        self.assertIn("meeting 11 is in shared folder", done.stdout)

    def test_a_stale_settings_copy_and_a_missing_routed_file_fail(self) -> None:
        self.build()
        (self.skill / "assets/local-settings.backup.json").write_text("{}")
        (self.skill / "references/people.md").unlink()
        done = self.check()
        self.assertEqual(done.returncode, 1)
        self.assertIn("backup.json differs", done.stdout)
        self.assertIn("references/people.md, which does not exist", done.stdout)


if __name__ == "__main__":
    unittest.main()
