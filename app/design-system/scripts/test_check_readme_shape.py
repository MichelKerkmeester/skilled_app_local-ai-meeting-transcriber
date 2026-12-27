#!/usr/bin/env python3
# ───────────────────────────────────────────────────────────────
# MODULE: README Shape Check Tests
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
"""Tests for check-readme-shape.py on the model page and on planted faults."""

from __future__ import annotations

import importlib.util
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().with_name("check-readme-shape.py")
SPEC = importlib.util.spec_from_file_location("check_readme_shape", SCRIPT)
shape = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(shape)

MODEL = (SCRIPT.parents[2] / "native/sources/native-app/design-system/atoms/badge.md").read_text(encoding="utf-8")


class ShapeTests(unittest.TestCase):
    def faults(self, text: str, form: str = "part") -> str:
        return "\n".join(fault for _line, fault in shape.shape_faults(text, form))

    def test_model_page_is_clean(self) -> None:
        self.assertEqual(self.faults(MODEL), "")

    def test_each_planted_fault_is_named(self) -> None:
        long_sentence = "This sentence goes on " + "and on " * 12 + "until nobody reads it."
        cases = {
            "paragraph has": "One fact. Two facts. Three facts.",
            "sentence has": long_sentence,
            "bullet has": "- One. Two. Three.",
            "bold label": "**Anatomy.** Three slots.",
            "semicolon": "It opens; it closes.",
            "level three": "#### Deep",
            "table cell has": "| " + "word " * 26 + "|",
            "more than 8 bullets": "- One fact.\n" * 9,
        }
        for word, planted in cases.items():
            with self.subTest(word):
                self.assertIn(word, self.faults(MODEL.replace("## Anatomy\n", f"## Anatomy\n\n{planted}\n", 1)))

    def test_sections_must_stand_in_order_and_be_known(self) -> None:
        self.assertIn("States is missing", self.faults(MODEL.replace("## States", "## Looks")))
        self.assertIn("Looks is not in the template", self.faults(MODEL.replace("## States", "## Looks")))
        swapped = MODEL.replace("## Anatomy", "## X").replace("## States", "## Anatomy").replace("## X", "## States")
        self.assertIn("another order", self.faults(swapped))
        self.assertIn("no picture", self.faults(MODEL.replace("![Badge", "[Badge")))

    def test_generated_blocks_and_code_are_not_measured(self) -> None:
        long_row = "| " + "word " * 60 + "|"
        marker = "<!-- component-pages:tokens:start -->"
        self.assertEqual(self.faults(MODEL.replace(marker, f"{marker}\n{long_row}")), "")
        self.assertEqual(self.faults(MODEL.replace("## States\n", f"## States\n\n```text\n{long_row}\n```\n")), "")

    def test_a_link_that_leads_nowhere_is_named(self) -> None:
        with tempfile.TemporaryDirectory() as folder:
            page = Path(folder) / "page.md"
            (Path(folder) / "there.md").write_text("x", encoding="utf-8")
            page.write_text("[a](there.md#part) [b](https://x.test) `[c](d.md)`\n[e](gone.md)\n", encoding="utf-8")
            self.assertEqual(shape.dead_links(page), [(2, "link to gone.md leads nowhere")])


if __name__ == "__main__":
    unittest.main()
