#!/usr/bin/env python3
# ───────────────────────────────────────────────────────────────
# MODULE: Component Links Tests
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
"""Tests for component-links.py on an invented tree."""

from __future__ import annotations

import importlib.util
import json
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
        }.items():
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text)
        manifest = self.root / component_links.MANIFEST
        manifest.parent.mkdir(parents=True, exist_ok=True)
        part = {"page": "design-system/atoms/badge.md", "file": "design-system/atoms/badge.swift", "gallery": "badges"}
        manifest.write_text(json.dumps({"components": [part]}))
        component_links.apply_links(self.root)

    def test_part_folder_shows_page_code_and_picture(self) -> None:
        folder = self.links / "atoms/badge"
        self.assertEqual({p.name for p in folder.iterdir()}, {"README.md", "badge.swift", "badges.png"})
        links = [folder / "badge.swift", folder / "badges.png"]
        self.assertEqual([p.read_text() for p in links], ["badge code", "picture"])
        self.assertTrue(all(p.is_symlink() and not p.readlink().is_absolute() for p in links))
        first, text = (folder / "README.md").read_text().split("\n", 1)
        self.assertIn("atoms/badge.md", first)
        self.assertEqual(text, "![b](badges.png) [s](../README.md#top) [w](https://x.test)")
        self.assertEqual(component_links.link_problems(self.root), [])

    def test_helper_shows_code_with_layer_readme(self) -> None:
        self.assertEqual((self.links / "atoms/spinner/README.md").read_text().split("\n")[1], "atoms")

    def test_check_names_missing_broken_and_unexpected_entries(self) -> None:
        (self.links / "atoms/badge/README.md").unlink()
        (self.source / "atoms/badge.swift").unlink()
        (self.links / "atoms/note.txt").write_text("mine")
        problems = " ".join(component_links.link_problems(self.root))
        for word in ("missing README", "missing source", "unexpected"):
            self.assertIn(word, problems)

    def test_a_hand_edit_or_a_changed_source_makes_a_written_readme_stale(self) -> None:
        readme = self.links / "atoms/badge/README.md"
        readme.write_text(readme.read_text() + "edited here")
        self.assertIn("stale README", " ".join(component_links.link_problems(self.root)))
        component_links.apply_links(self.root)
        (self.source / "atoms/badge.md").write_text("new words")
        self.assertIn("stale README", " ".join(component_links.link_problems(self.root)))
        component_links.apply_links(self.root)
        self.assertTrue(readme.read_text().endswith("new words"))
        self.assertEqual(component_links.link_problems(self.root), [])

    def test_a_real_document_may_stand_in_place_of_the_link(self) -> None:
        readme = self.links / "atoms/badge/README.md"
        readme.unlink()
        readme.write_text("own words")
        (self.links / "atoms/badge/examples.md").write_text("more")
        component_links.apply_links(self.root)
        self.assertEqual(readme.read_text(), "own words")
        self.assertEqual(component_links.link_problems(self.root), [])

    def test_page_folder_links_code_and_pictures_and_needs_a_readme(self) -> None:
        picture = self.root / component_links.SCREENS / "01-people-list.png"
        picture.parent.mkdir(parents=True)
        picture.write_text("list")
        (self.root / component_links.SWIFT_ROOT / "people-view.swift").write_text("code")
        page = {"folder": "people", "code": ["people-*.swift"], "screenshots": ["*-people-*.png", "gone-*.png"]}
        folder = self.root / component_links.PAGES / "people"
        folder.mkdir(parents=True)
        (self.root / component_links.PAGE_MANIFEST).write_text(json.dumps({"pages": [page]}))
        component_links.apply_links(self.root)
        self.assertEqual((folder / "code/people-view.swift").read_text(), "code")
        self.assertEqual((folder / "screenshots/01-people-list.png").read_text(), "list")
        problems = " ".join(component_links.link_problems(self.root))
        self.assertIn("missing page", problems)
        self.assertIn("gone-*.png", problems)

    def test_apply_repairs_links_and_keeps_real_files(self) -> None:
        (self.source / "atoms/spinner.swift").unlink()
        note = self.links / "atoms/note.md"
        note.write_text("mine")
        component_links.apply_links(self.root)
        self.assertFalse((self.links / "atoms/spinner").exists())
        self.assertEqual(note.read_text(), "mine")


if __name__ == "__main__":
    unittest.main()
