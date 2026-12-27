#!/usr/bin/env python3
# ───────────────────────────────────────────────────────────────
# MODULE: Component Links Tests
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
"""Tests for component-links.py on an invented tree."""

from __future__ import annotations

import importlib.util
import json
import os
import subprocess
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().with_name("component-links.py")
SPEC = importlib.util.spec_from_file_location("component_links", SCRIPT)
component_links = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(component_links)


class ComponentLinksTests(unittest.TestCase):
    def setUp(self) -> None:
        holder = tempfile.TemporaryDirectory()
        self.addCleanup(holder.cleanup)
        self.root = Path(holder.name).resolve()
        self.source = self.root / component_links.SWIFT_ROOT / "design-system"
        self.links = self.root / component_links.LINKS
        for path, text in {
            self.source / "atoms/README.md": "atoms",
            self.source / "atoms/badge.md": "![b](../../../../../assets/screenshots/components/dark/badges.png) [s](README.md#top) [w](https://x.test)",
            self.source / "atoms/badge.swift": "badge code",
            self.source / "atoms/spinner.swift": "helper code",
            self.root / component_links.PICTURES / "badges.png": "picture",
            self.links / "atoms/spinner/README.md": "helper words",
        }.items():
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text)
        for folder in ("", "components", "components/atoms/badge"):
            path = self.root / component_links.MANIFEST.parent / folder / "README.md"
            path.parent.mkdir(parents=True, exist_ok=True)
            if folder != "components/atoms/badge":
                path.write_text("words")
        manifest = self.root / component_links.MANIFEST
        manifest.parent.mkdir(parents=True, exist_ok=True)
        part = {"page": "design-system/atoms/badge.md", "file": "design-system/atoms/badge.swift", "gallery": "badges"}
        manifest.write_text(json.dumps({"components": [part]}))
        component_links.apply_links(self.root)

    def test_readme_and_picture_stand_in_the_folder_and_code_is_a_link(self) -> None:
        folder = self.links / "atoms/badge"
        self.assertEqual({p.name for p in folder.iterdir()}, {"README.md", "badge.swift", "badges.png"})
        originals = {folder / "README.md": self.source / "atoms/badge.md",
                     folder / "badges.png": self.root / component_links.PICTURES / "badges.png"}
        for original, source in originals.items():
            self.assertFalse(original.is_symlink())
            self.assertTrue(source.is_symlink() and not source.readlink().is_absolute())
            self.assertEqual(source.resolve(), original)
        self.assertTrue((folder / "badge.swift").is_symlink())
        self.assertEqual((folder / "badge.swift").read_text(), "badge code")
        self.assertEqual((folder / "README.md").read_text(), "![b](badges.png) [s](../README.md#top) [w](https://x.test)")
        self.assertEqual(component_links.link_problems(self.root), [])
        self.assertEqual(component_links.apply_links(self.root), 0)

    def test_check_names_missing_broken_and_unexpected_entries(self) -> None:
        (self.links / "atoms/badge/README.md").unlink()
        (self.links / "atoms/spinner/README.md").unlink()
        (self.source / "atoms/badge.swift").unlink()
        (self.links / "atoms/note.txt").write_text("mine")
        problems = " ".join(component_links.link_problems(self.root))
        for word in ("missing original", "missing README", "missing source", "unexpected"):
            self.assertIn(word, problems)

    def test_a_document_that_shows_a_linked_picture_is_named_and_repaired(self) -> None:
        guide = self.root / "app/design-system/guides/colour.md"
        guide.parent.mkdir()
        (guide.parent / "README.md").write_text("words")
        guide.write_text('![b](../../assets/screenshots/components/dark/badges.png) <img src="../components/atoms/badge/badges.png">')
        self.assertIn("reaches a file through a link", " ".join(component_links.link_problems(self.root)))
        component_links.apply_links(self.root)
        self.assertEqual(guide.read_text(), '![b](../components/atoms/badge/badges.png) <img src="../components/atoms/badge/badges.png">')
        self.assertEqual(component_links.link_problems(self.root), [])

    def test_a_new_picture_in_the_library_takes_the_place_of_the_old_one(self) -> None:
        picture = self.root / component_links.PICTURES / "badges.png"
        picture.unlink()
        picture.write_text("drawn again")
        self.assertIn("picture not filed yet", " ".join(component_links.link_problems(self.root)))
        component_links.apply_links(self.root)
        self.assertTrue(picture.is_symlink())
        self.assertEqual((self.links / "atoms/badge/badges.png").read_text(), "drawn again")

    def test_two_readmes_of_one_part_are_named_and_neither_is_lost(self) -> None:
        source = self.source / "atoms/badge.md"
        source.unlink()
        source.write_text("words of a second person")
        component_links.apply_links(self.root)
        self.assertEqual(source.read_text(), "words of a second person")
        self.assertIn("[w](https://x.test)", (self.links / "atoms/badge/README.md").read_text())
        self.assertIn("two READMEs", " ".join(component_links.link_problems(self.root)))

    def test_a_generated_block_gets_the_links_of_its_folder(self) -> None:
        page = component_links.SWIFT_ROOT / "design-system/atoms/badge.md"
        block = component_links.block_for_folder(self.root, "[code](badge.swift) [layer](README.md)", page)
        self.assertEqual(block, "[code](../../../../native/sources/native-app/design-system/atoms/badge.swift) [layer](../README.md)")

    def add_page(self, folder: str, pictures: list[str], pages: list[dict]) -> None:
        for name in pictures:
            picture = self.root / component_links.SCREENS / name
            picture.parent.mkdir(parents=True, exist_ok=True)
            if not picture.exists():
                picture.write_text(name)
        pages.append({"folder": folder, "code": ["people-*.swift"], "screenshots": pictures})
        (self.root / component_links.PAGES / folder).mkdir(parents=True, exist_ok=True)
        (self.root / component_links.PAGE_MANIFEST).write_text(json.dumps({"pages": pages}))

    def test_a_picture_of_two_pages_stands_once_and_returns_when_no_page_asks(self) -> None:
        (self.root / component_links.SWIFT_ROOT / "people-view.swift").write_text("code")
        pages: list[dict] = []
        self.add_page("people", ["01-list.png"], pages)
        self.add_page("folders", ["01-list.png"], pages)
        component_links.apply_links(self.root)
        first, second = (self.root / component_links.PAGES / name / "screenshots/01-list.png" for name in ("people", "folders"))
        self.assertEqual((first.is_symlink(), second.is_symlink(), second.resolve()), (False, True, first))
        self.assertEqual((first.parents[1] / "code/people-view.swift").read_text(), "code")
        self.assertIn("missing page", " ".join(component_links.link_problems(self.root)))
        for page in pages:
            page["screenshots"] = []
        (self.root / component_links.PAGE_MANIFEST).write_text(json.dumps({"pages": pages}))
        component_links.apply_links(self.root)
        library = self.root / component_links.SCREENS / "01-list.png"
        self.assertEqual((library.is_symlink(), library.read_text(), first.exists()), (False, "01-list.png", False))

    def test_what_nobody_added_yet_is_named(self) -> None:
        self.add_page("people", ["01-list.png"], [])
        for name, place in (("02-new.png", component_links.SCREENS), ("people-copy.swift", component_links.SWIFT_ROOT),
                            ("folders-copy.swift", component_links.SWIFT_ROOT)):
            (self.root / place / name).write_text("new")
        (self.root / component_links.PAGES / "README.md").write_text("words")
        (self.root / component_links.PAGES / "people/README.md").write_text("words")
        (self.links / "atoms/empty").mkdir()
        component_links.apply_links(self.root)
        (self.links / "atoms/bare").mkdir()
        problems = " ".join(component_links.link_problems(self.root))
        self.assertIn("no page shows app/assets/screenshots/screens/dark/02-new.png", problems)
        self.assertIn("folders-copy.swift", problems)
        self.assertNotIn("people-copy.swift", problems)
        self.assertNotIn("01-list.png", problems)
        self.assertIn("missing README app/design-system/components/atoms/bare/README.md", problems)
        (self.root / component_links.PAGE_MANIFEST).write_text(
            json.dumps({"pages": [{"folder": "people", "code": ["people-*.swift"], "screenshots": []}]}))
        self.assertIn("no picture for app/design-system/pages/people", " ".join(component_links.link_problems(self.root)))

    def test_the_folders_of_a_page_get_a_written_readme(self) -> None:
        (self.root / component_links.SWIFT_ROOT / "people-view.swift").write_text("code")
        self.add_page("people", ["01-first-list.png"], [])
        component_links.apply_links(self.root)
        folder = self.root / component_links.PAGES / "people"
        self.assertIn("![first list](01-first-list.png)", (folder / "screenshots/README.md").read_text())
        self.assertIn("people-view.swift", (folder / "code/README.md").read_text())
        (folder / "code/README.md").write_text("by hand")
        self.assertIn("stale app/design-system/pages/people/code/README.md", " ".join(component_links.link_problems(self.root)))
        component_links.apply_links(self.root)
        self.assertNotIn("by hand", (folder / "code/README.md").read_text())

    def test_a_picture_older_than_its_code_is_listed(self) -> None:
        def git(*words: str, day: str = "2026-01-01") -> None:
            stamp = f"{day}T12:00:00"
            subprocess.run(["git", "-C", str(self.root), "-c", "user.name=t", "-c", "user.email=t@example.com", *words],
                           check=True, capture_output=True, env={**os.environ, "GIT_AUTHOR_DATE": stamp, "GIT_COMMITTER_DATE": stamp})
        git("init", "-q")
        git("add", "-A")
        git("commit", "-q", "--no-verify", "-m", "a")
        self.assertEqual(component_links.older_pictures(self.root), [])
        (self.source / "atoms/badge.swift").write_text("new code")
        git("commit", "-q", "--no-verify", "-am", "b", day="2026-01-05")
        self.assertEqual(component_links.older_pictures(self.root),
                         ["app/design-system/components/atoms/badge/badges.png drawn 2026-01-01, code changed 2026-01-05"])

    def test_the_export_folder_links_every_token_file(self) -> None:
        sources = self.root / component_links.SWIFT_ROOT / "design-system/tokens"
        sources.mkdir(parents=True, exist_ok=True)
        (sources / "gap.swift").write_text("enum Gap {}")
        entry = component_links.TOKENS / "gap.swift"
        self.assertTrue(any(str(entry) in problem for problem in component_links.link_problems(self.root)))
        component_links.apply_links(self.root)
        self.assertTrue(component_links.points_at(self.root, entry, component_links.SWIFT_ROOT / "design-system/tokens/gap.swift"))
        (sources / "gap.swift").unlink()
        self.assertIn(f"unexpected {entry}", component_links.link_problems(self.root))
        component_links.apply_links(self.root)
        self.assertFalse((self.root / entry).is_symlink())

    def test_a_pattern_without_a_file_is_named(self) -> None:
        self.add_page("people", [], [])
        (self.root / component_links.PAGE_MANIFEST).write_text(
            json.dumps({"pages": [{"folder": "people", "code": [], "screenshots": ["gone-*.png"]}]}))
        self.assertIn("gone-*.png", " ".join(component_links.link_problems(self.root)))

    def test_apply_repairs_links_and_keeps_real_files(self) -> None:
        (self.source / "atoms/spinner.swift").unlink()
        (self.links / "atoms/badge/badge.swift").unlink()
        note = self.links / "atoms/note.md"
        note.write_text("mine")
        component_links.apply_links(self.root)
        self.assertFalse(os.path.lexists(self.links / "atoms/spinner/spinner.swift"))
        self.assertEqual((self.links / "atoms/spinner/README.md").read_text(), "helper words")
        self.assertEqual((self.links / "atoms/badge/badge.swift").read_text(), "badge code")
        self.assertEqual(note.read_text(), "mine")


if __name__ == "__main__":
    unittest.main()
