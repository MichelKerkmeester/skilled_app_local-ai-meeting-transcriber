#!/usr/bin/env python3
# ───────────────────────────────────────────────────────────────
# COMPONENT: EXPORT FOOTER TESTS
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0

"""The export footer is a repository asset read by sk-cli--skilled-transcriber/scripts/export_notes.py,
outside the app tree the app tests copy.

Usage: python3 -m unittest discover -s sk-cli--skilled-transcriber/tests
Output: the unittest result on stderr, ending in OK when the test passes.
"""

import unittest
from pathlib import Path

# ───────────────────────────────────────────────────────────────
# 1. CONFIGURATION
# ───────────────────────────────────────────────────────────────

ROOT = Path(__file__).resolve().parent.parent
FOOTER = ROOT / "assets" / "export-footer.txt"

# ───────────────────────────────────────────────────────────────
# 2. EXPORT FOOTER TESTS
# ───────────────────────────────────────────────────────────────


class ExportFooterTests(unittest.TestCase):
    def test_footer_links_the_repository_not_the_unverified_domain(self) -> None:
        footer = FOOTER.read_text(encoding="utf-8")
        self.assertIn("https://github.com/MichelKerkmeester/skilled_meeting-transcriber-app", footer)
        self.assertNotIn("skilled" + "transcriber.com", footer)


if __name__ == "__main__":
    unittest.main()
