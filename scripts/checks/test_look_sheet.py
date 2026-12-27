#!/usr/bin/env python3
# ───────────────────────────────────────────────────────────────
# MODULE: Look Sheet Tests
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
"""Tests for look-sheet.py with planted picture differences in temporary folders."""
from __future__ import annotations

import struct
import subprocess
import sys
import tempfile
import unittest
import zlib
from pathlib import Path

HELPER = Path(__file__).resolve().parent / "look-sheet.py"
HEAD = "abc1234abc1234abc1234abc1234abc1234abcd"


def write_png(path: Path, width: int, height: int, pixels: list[tuple[int, int, int, int]],
              filter_type: int = 0) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    raw_rows: list[bytes] = []
    previous = bytes(width * 4)
    for y in range(height):
        row = bytearray()
        for pixel in pixels[y * width:(y + 1) * width]:
            row += bytes(pixel)
        if filter_type == 0:
            raw_rows.append(b"\x00" + bytes(row))
        elif filter_type == 1:
            filtered = bytearray(row)
            for i in range(len(row) - 1, 3, -1):
                filtered[i] = (row[i] - row[i - 4]) & 0xFF
            raw_rows.append(b"\x01" + bytes(filtered))
        elif filter_type == 2:
            raw_rows.append(b"\x02" + bytes((row[i] - previous[i]) & 0xFF for i in range(len(row))))
        else:
            raise AssertionError(filter_type)
        previous = bytes(row)
    header = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)

    def chunk(kind: bytes, body: bytes) -> bytes:
        crc = zlib.crc32(kind + body) & 0xFFFFFFFF
        return struct.pack(">I", len(body)) + kind + body + struct.pack(">I", crc)

    data = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + chunk(b"IDAT", zlib.compress(b"".join(raw_rows))) + chunk(b"IEND", b"")
    path.write_bytes(data)


def write_file(path: Path, text: str) -> Path:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8")
    return path


def solid(width: int, height: int, pixel: tuple[int, int, int, int]) -> list[tuple[int, int, int, int]]:
    return [pixel] * (width * height)


class LookSheetTest(unittest.TestCase):
    def setUp(self) -> None:
        self._temp = tempfile.TemporaryDirectory()
        self.addCleanup(self._temp.cleanup)
        self.root = Path(self._temp.name)
        self.assets = self.root / "app" / "assets" / "screenshots"
        self.drawn = self.root / "drawn"
        self.sheet = self.root / "sheet"
        self.manifest = self.assets / "manifest.tsv"
        write_file(
            self.manifest,
            "kind\tname\ttheme\tfile\twidth\theight\tstable\tstate\n"
            "screens\t17-dictionary\tdark\tscreens/dark/17-dictionary.png\t2\t2\tstable\tFake dictionary page\n"
            "screens\t18-dictionary-empty\tdark\tscreens/dark/18-dictionary-empty.png\t1\t1\tstable\tFake empty page\n"
            "screens\t19-chat-moving\tdark\tscreens/dark/19-chat-moving.png\t1\t1\tmoving\tFake moving page\n"
            "components\tdictionary-parts\tdark\tcomponents/dark/dictionary-parts.png\t1\t1\tstable\tFake parts\n",
        )
        write_file(
            self.assets / "screens" / "index.md",
            "# Screen captures\n\nHead: oldheadoldhead\n\n"
            "| Shot | State | Size | Moving | Picture |\n|---|---|---|---|---|\n"
            "| 17-dictionary | Fake dictionary page | 2x2 | - | [dark](./dark/17-dictionary.png) |\n"
            "| 18-dictionary-empty | Fake empty page | 1x1 | - | [dark](./dark/18-dictionary-empty.png) |\n"
            "| 19-chat-moving | Fake moving page | 1x1 | moving | [dark](./dark/19-chat-moving.png) |\n",
        )
        write_file(
            self.assets / "components" / "index.md",
            "# Component reference\n\nHead: oldheadoldhead\n\n## Tier 1\n\n"
            "| # | Gallery | Component | Folder | Source | Picture |\n|---|---|---|---|---|---|\n"
            "| 1 | dictionary-parts | Dictionary parts | `app/design-system/components/dictionary-parts/README.md` | "
            "`app/native/sources/native-app/design-system/atoms/dictionary-parts.swift` | [dark](./dark/dictionary-parts.png) |\n",
        )
        write_file(self.assets / "screens" / "contact-sheet.html", "<html>old screens</html>\n")
        write_file(self.assets / "components" / "contact-sheet.html", "<html>old components</html>\n")
        write_png(self.assets / "screens/dark/17-dictionary.png", 2, 2, solid(2, 2, (10, 20, 30, 255)))
        write_png(self.assets / "screens/dark/18-dictionary-empty.png", 1, 1, solid(1, 1, (40, 50, 60, 255)))
        write_png(self.assets / "screens/dark/19-chat-moving.png", 1, 1, solid(1, 1, (70, 80, 90, 255)))
        write_png(self.assets / "components/dark/dictionary-parts.png", 1, 1, solid(1, 1, (1, 2, 3, 255)))

    def run_helper(self, *args: str) -> tuple[int, str]:
        result = subprocess.run(
            [sys.executable, "-I", str(HELPER), *args],
            capture_output=True,
            text=True,
        )
        return result.returncode, (result.stdout or "") + (result.stderr or "")

    def draw_same(self) -> None:
        write_png(self.drawn / "screens/dark/17-dictionary.png", 2, 2, solid(2, 2, (10, 20, 30, 255)), filter_type=1)
        write_png(self.drawn / "screens/dark/18-dictionary-empty.png", 1, 1, solid(1, 1, (40, 50, 60, 255)), filter_type=2)
        write_png(self.drawn / "screens/dark/19-chat-moving.png", 1, 1, solid(1, 1, (70, 80, 90, 255)))
        write_png(self.drawn / "components/dark/dictionary-parts.png", 1, 1, solid(1, 1, (1, 2, 3, 255)))

    def compare(self, key: str = "dictionary", keep: bool = False) -> tuple[int, str]:
        args = [
            "compare", "--manifest", str(self.manifest), "--key", key,
            "--drawn-root", str(self.drawn), "--assets-root", str(self.assets), "--sheet", str(self.sheet),
        ]
        if keep:
            args += ["--keep", "--repo-root", str(self.root), "--head", HEAD]
        return self.run_helper(*args)

    def test_match_lists_substring_names(self) -> None:
        code, output = self.run_helper("match", "--manifest", str(self.manifest), "--key", "dictionary")
        self.assertEqual(code, 0, output)
        self.assertIn("17-dictionary\n", output)
        self.assertIn("dictionary-parts", output)
        self.assertNotIn("19-chat-moving", output)

    def test_unknown_key_is_refused_with_known_keys(self) -> None:
        code, output = self.run_helper("match", "--manifest", str(self.manifest), "--key", "nosuchpage")
        self.assertEqual(code, 2, output)
        self.assertIn("Known keys:", output)
        self.assertIn("dictionary", output)
        self.assertIn("run look again", output)

    def test_identical_pictures_pass_and_change_nothing(self) -> None:
        self.draw_same()
        committed_before = (self.assets / "screens/dark/17-dictionary.png").read_bytes()
        code, output = self.compare()
        self.assertEqual(code, 0, output)
        self.assertIn("3 pictures are the same as the committed ones.", output)
        self.assertIn("Nothing differs, so there is nothing to keep.", output)
        self.assertEqual((self.assets / "screens/dark/17-dictionary.png").read_bytes(), committed_before)
        sheet = (self.sheet / "index.html").read_text(encoding="utf-8")
        self.assertIn("17-dictionary", sheet)
        self.assertFalse((self.sheet / "diff/screens/dark/17-dictionary.png").exists())

    def test_one_planted_pixel_differs_once(self) -> None:
        self.draw_same()
        pixels = solid(2, 2, (10, 20, 30, 255))
        pixels[1] = (200, 20, 30, 255)
        write_png(self.drawn / "screens/dark/17-dictionary.png", 2, 2, pixels)
        code, output = self.compare()
        self.assertEqual(code, 0, output)
        self.assertIn("1 picture differs from the committed ones", output)
        self.assertIn("17-dictionary differs in 1 pixels.", output)
        self.assertTrue((self.sheet / "before/screens/dark/17-dictionary.png").is_file())
        self.assertTrue((self.sheet / "after/screens/dark/17-dictionary.png").is_file())
        self.assertTrue((self.sheet / "diff/screens/dark/17-dictionary.png").is_file())
        sheet = (self.sheet / "index.html").read_text(encoding="utf-8")
        self.assertIn("17-dictionary: 1 pixels differ.", sheet)

    def test_size_change_counts_as_a_difference(self) -> None:
        self.draw_same()
        write_png(self.drawn / "screens/dark/18-dictionary-empty.png", 2, 1, solid(2, 1, (40, 50, 60, 255)))
        code, output = self.compare()
        self.assertEqual(code, 0, output)
        self.assertIn("18-dictionary-empty differs in 1 pixels. Its size changed from 1x1 to 2x1.", output)

    def test_moving_difference_is_named_not_counted(self) -> None:
        self.draw_same()
        code, output = self.compare(key="chat-moving")
        self.assertEqual(code, 0, output)
        write_png(self.drawn / "screens/dark/19-chat-moving.png", 1, 1, solid(1, 1, (71, 80, 90, 255)))
        code, output = self.compare(key="chat-moving")
        self.assertEqual(code, 0, output)
        self.assertIn("19-chat-moving is a moving picture, so its difference does not count as your change.", output)
        self.assertNotIn("may be your change", output)

    def test_missing_drawn_picture_fails_in_plain_words(self) -> None:
        code, output = self.compare()
        self.assertEqual(code, 1, output)
        self.assertIn("Look could not finish.", output)
        self.assertIn("did not draw. Run look again", output)

    def test_keep_files_pictures_and_rebuilds_the_lists(self) -> None:
        self.draw_same()
        pixels = solid(2, 2, (10, 20, 30, 255))
        pixels[0] = (99, 20, 30, 255)
        write_png(self.drawn / "screens/dark/17-dictionary.png", 2, 2, pixels)
        code, output = self.compare(keep=True)
        self.assertEqual(code, 0, output)
        self.assertIn("Kept 3 pictures at the committed paths.", output)
        self.assertIn("Updated app/assets/screenshots/screens/dark/17-dictionary.png.", output)
        after = self.assets / "screens/dark/17-dictionary.png"
        self.assertEqual(after.read_bytes(), (self.drawn / "screens/dark/17-dictionary.png").read_bytes())
        screens_index = (self.assets / "screens/index.md").read_text(encoding="utf-8")
        self.assertIn(f"Head: {HEAD}", screens_index)
        components_index = (self.assets / "components/index.md").read_text(encoding="utf-8")
        self.assertIn(f"Head: {HEAD}", components_index)
        screens_sheet = (self.assets / "screens/contact-sheet.html").read_text(encoding="utf-8")
        self.assertIn("3 screen states.", screens_sheet)
        self.assertIn('src="dark/17-dictionary.png"', screens_sheet)
        components_sheet = (self.assets / "components/contact-sheet.html").read_text(encoding="utf-8")
        self.assertIn("Dictionary parts · dictionary-parts", components_sheet)

    def test_pinned_200_shot_maps_through_the_drawn_manifest(self) -> None:
        write_file(
            self.manifest,
            (self.manifest).read_text(encoding="utf-8")
            + "screens\t17f-dictionary-200\tdark\tscreens/dark/17f-dictionary-200.png\t1\t1\tstable\tFake 200 page\n",
        )
        write_png(self.assets / "screens/dark/17f-dictionary-200.png", 1, 1, solid(1, 1, (9, 9, 9, 255)))
        write_png(self.drawn / "screens/dark/17f-dictionary-200--200.png", 1, 1, solid(1, 1, (9, 9, 9, 255)))
        write_file(
            self.drawn / "manifest.tsv",
            "kind\tname\ttheme\tfile\twidth\theight\tstable\tstate\n"
            "screens\t17f-dictionary-200--200\tdark\tscreens/dark/17f-dictionary-200--200.png\t1\t1\tstable\tFake 200 page\n",
        )
        code, output = self.compare(key="dictionary-200")
        self.assertEqual(code, 0, output)
        self.assertIn("1 picture is the same as the committed ones.", output)

    def test_keep_refuses_before_copying_when_a_row_is_missing(self) -> None:
        self.draw_same()
        index = self.assets / "screens/index.md"
        text = index.read_text(encoding="utf-8")
        index.write_text(text.replace("| 18-dictionary-empty | Fake empty page | 1x1 | - | [dark](./dark/18-dictionary-empty.png) |\n", ""), encoding="utf-8")
        committed_before = (self.assets / "screens/dark/18-dictionary-empty.png").read_bytes()
        code, output = self.compare(keep=True)
        self.assertEqual(code, 1, output)
        self.assertIn("has no row in", output)
        self.assertIn("then run look with --keep again", output)
        self.assertEqual((self.assets / "screens/dark/18-dictionary-empty.png").read_bytes(), committed_before)


def main() -> int:
    suite = unittest.defaultTestLoader.loadTestsFromTestCase(LookSheetTest)
    result = unittest.TextTestRunner(verbosity=1).run(suite)
    issues = len(result.failures) + len(result.errors)
    print(f"issues {issues}")
    return 0 if issues == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
