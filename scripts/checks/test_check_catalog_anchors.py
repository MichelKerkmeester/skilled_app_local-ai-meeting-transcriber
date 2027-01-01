#!/usr/bin/env python3
# ───────────────────────────────────────────────────────────────
# MODULE: Check Catalog Anchors Tests
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
"""Tests for check_catalog_anchors.py built in temporary folders.

The catalog holds an index (feature-catalog.md) and category files
(<group>.md). Each feature is an H2 heading in a category file.
The index links each feature with "See [file](file#slug)" under an H3 heading
inside an H2 category section.
"""
from __future__ import annotations

import contextlib
import io
import sys
import tempfile
import unittest
from pathlib import Path
from typing import Sequence

sys.path.insert(0, str(Path(__file__).resolve().parent))

import check_catalog_anchors

APP_SOURCE = "// The app module.\nfunc startApp() {\n    run()\n}\n"
LONG_WORD_SOURCE = "// The app module.\nfunc startApplication() {\n    run()\n}\n"
TABLE_HEADER = "| File | Layer | Role |"
TABLE_RULE = "| --- | --- | --- |"
UPSTREAM_ORIGINS = ("- Origin: upstream",)
ANCHOR_ROW = "| `src/app.swift` | Handler | line 2: startApp begins the app |"


def write_file(path: Path, content: str) -> Path:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8")
    return path


def feature_section(
    title: str,
    rows: Sequence[str],
    origin_lines: Sequence[str] = UPSTREAM_ORIGINS,
    with_table: bool = True,
) -> str:
    lines = [f"## {title}", ""]
    if with_table:
        lines.extend(["### Implementation", "", TABLE_HEADER, TABLE_RULE, *rows, ""])
    lines.extend(["### Related", "", *origin_lines, ""])
    return "\n".join(lines)


def category_file(sections: Sequence[str]) -> str:
    return "---\ntitle: Category\n---\n\n# Category\n\n" + "\n".join(sections)


def root_text(entries: Sequence[tuple[str, str, str, str]]) -> str:
    """Build an index. Each entry is (h2_section, h3_title, filename, slug)."""
    lines = ["# Feature Catalog", ""]
    current_section = ""
    for h2_section, h3_title, filename, slug in entries:
        if h2_section != current_section:
            current_section = h2_section
            lines.extend([f"## {h2_section}", ""])
        lines.extend(
            [
                f"### {h3_title}",
                "",
                f"See [{filename}]({filename}#{slug})",
                "",
            ]
        )
    return "\n".join(lines)


def run_tool(*args: str) -> tuple[int, list[str]]:
    code, lines, _error = run_tool_with_stderr(*args)
    return code, lines


def run_tool_with_stderr(*args: str) -> tuple[int, list[str], str]:
    stdout = io.StringIO()
    stderr = io.StringIO()
    with contextlib.redirect_stdout(stdout), contextlib.redirect_stderr(stderr):
        code = check_catalog_anchors.main([str(arg) for arg in args])
    return code, stdout.getvalue().splitlines(), stderr.getvalue()


class CheckCatalogAnchorsTest(unittest.TestCase):
    def setUp(self) -> None:
        self._temp = tempfile.TemporaryDirectory()
        self.addCleanup(self._temp.cleanup)
        self.base = Path(self._temp.name)
        self.catalog = self.base / "catalog"
        self.app = self.base / "app"
        self.catalog.mkdir()
        self.app.mkdir()

    def write_app(self, source: str = APP_SOURCE) -> None:
        write_file(self.app / "src" / "app.swift", source)

    def write_category(
        self,
        group: str,
        sections: Sequence[str],
    ) -> None:
        filename = f"{group}.md"
        write_file(self.catalog / filename, category_file(sections))

    def write_root(self, entries: Sequence[tuple[str, str, str, str]]) -> None:
        write_file(self.catalog / "feature-catalog.md", root_text(entries))

    def catalog_args(self) -> list[str]:
        return ["--catalog", str(self.catalog), "--root", str(self.app)]

    def test_good_catalog_prints_only_the_summary(self) -> None:
        self.write_app()
        self.write_category(
            "group",
            [feature_section("Entry", [ANCHOR_ROW])],
        )
        self.write_root([("Group", "Entry", "group.md", "entry")])
        code, lines, error = run_tool_with_stderr(*self.catalog_args())
        self.assertEqual(lines, ["entries=1 anchors=1 violations=0"])
        self.assertEqual(error, "")
        self.assertEqual(code, 0)

    def test_file_cell_that_names_no_file_is_reported(self) -> None:
        self.write_app()
        self.write_category(
            "group",
            [
                feature_section(
                    "Entry",
                    ["| `src/absent.swift` | Handler | line 1: startApp begins the app |"],
                )
            ],
        )
        self.write_root([("Group", "Entry", "group.md", "entry")])
        code, lines = run_tool(*self.catalog_args())
        self.assertEqual(
            lines,
            [
                "group/entry: not a file: src/absent.swift",
                "entries=1 anchors=1 violations=1",
            ],
        )
        self.assertEqual(code, 1)

    def test_line_past_the_end_and_line_zero_are_out_of_range(self) -> None:
        self.write_app()
        self.write_category(
            "group",
            [
                feature_section(
                    "Entry",
                    [
                        "| `src/app.swift` | Handler | line 9: startApp begins the app |",
                        "| `src/app.swift` | Handler | line 0: startApp begins the app |",
                    ],
                )
            ],
        )
        self.write_root([("Group", "Entry", "group.md", "entry")])
        code, lines = run_tool(*self.catalog_args())
        self.assertEqual(
            lines,
            [
                "group/entry: line out of range: src/app.swift:9",
                "group/entry: line out of range: src/app.swift:0",
                "entries=1 anchors=2 violations=2",
            ],
        )
        self.assertEqual(code, 1)

    def test_symbol_that_stands_on_another_line_is_reported(self) -> None:
        self.write_app()
        self.write_category(
            "group",
            [
                feature_section(
                    "Entry",
                    ["| `src/app.swift` | Handler | line 2: run starts the work |"],
                )
            ],
        )
        self.write_root([("Group", "Entry", "group.md", "entry")])
        code, lines = run_tool(*self.catalog_args())
        self.assertEqual(
            lines,
            [
                "group/entry: symbol not on line: src/app.swift:2 run",
                "entries=1 anchors=1 violations=1",
            ],
        )
        self.assertEqual(code, 1)

    def test_symbol_inside_a_longer_word_is_not_on_the_line(self) -> None:
        self.write_app(LONG_WORD_SOURCE)
        self.write_category("group", [feature_section("Entry", [ANCHOR_ROW])])
        self.write_root([("Group", "Entry", "group.md", "entry")])
        code, lines = run_tool(*self.catalog_args())
        self.assertEqual(
            lines,
            [
                "group/entry: symbol not on line: src/app.swift:2 startApp",
                "entries=1 anchors=1 violations=1",
            ],
        )
        self.assertEqual(code, 1)

    def test_entries_without_an_anchored_row_are_reported(self) -> None:
        self.write_app()
        self.write_category(
            "group",
            [
                feature_section("Alpha", ["| `src/app.swift` | Handler | Handler layer |"]),
                feature_section("Beta", [], with_table=False),
            ],
        )
        self.write_root(
            [
                ("Group", "Alpha", "group.md", "alpha"),
                ("Group", "Beta", "group.md", "beta"),
            ]
        )
        code, lines = run_tool(*self.catalog_args())
        self.assertEqual(
            lines,
            [
                "group/alpha: no anchored row",
                "group/beta: no anchored row",
                "entries=2 anchors=0 violations=2",
            ],
        )
        self.assertEqual(code, 1)

    def test_origin_line_missing_malformed_and_repeated(self) -> None:
        self.write_app()
        self.write_category(
            "group",
            [
                feature_section(
                    "Double",
                    [ANCHOR_ROW],
                    ("- Origin: upstream", "* Origin: fork-added (alpha-feature)"),
                ),
                feature_section("Malformed", [ANCHOR_ROW], ("- Origin: fork-added",)),
                feature_section("Missing", [ANCHOR_ROW], ()),
            ],
        )
        self.write_root(
            [
                ("Group", "Double", "group.md", "double"),
                ("Group", "Malformed", "group.md", "malformed"),
                ("Group", "Missing", "group.md", "missing"),
            ]
        )
        code, lines = run_tool(*self.catalog_args())
        self.assertEqual(
            lines,
            [
                "group/double: malformed origin line",
                "group/malformed: malformed origin line",
                "group/missing: no origin line",
                "entries=3 anchors=3 violations=3",
            ],
        )
        self.assertEqual(code, 1)

    def test_three_origin_forms_are_accepted(self) -> None:
        self.write_app()
        self.write_category(
            "group",
            [
                feature_section("One", [ANCHOR_ROW], ("- Origin: upstream",)),
                feature_section("Two", [ANCHOR_ROW], ("* Origin: fork-added (beta-thing)",)),
                feature_section("Three", [ANCHOR_ROW], ("- Origin: fork-changed (ui2)",)),
            ],
        )
        self.write_root(
            [
                ("Group", "One", "group.md", "one"),
                ("Group", "Two", "group.md", "two"),
                ("Group", "Three", "group.md", "three"),
            ]
        )
        code, lines = run_tool(*self.catalog_args())
        self.assertEqual(lines, ["entries=3 anchors=3 violations=0"])
        self.assertEqual(code, 0)

    def test_bad_path_segments_name_the_folder_and_the_file(self) -> None:
        self.write_app()
        # The fallback label uses the filename stem when the index does not name
        # the feature. A stem with uppercase letters fails the segment check.
        self.write_category("BadGroup", [feature_section("Entry", [ANCHOR_ROW])])
        code, lines = run_tool(*self.catalog_args())
        self.assertEqual(
            lines,
            [
                "BadGroup/entry: bad path segment: BadGroup",
                "BadGroup/entry: no H3 in root file",
                "entries=1 anchors=1 violations=2",
            ],
        )
        self.assertEqual(code, 1)

    def test_entry_without_a_root_link_and_a_missing_root_file(self) -> None:
        self.write_app()
        self.write_category(
            "group",
            [
                feature_section("Linked", [ANCHOR_ROW]),
                feature_section("Unlinked", [ANCHOR_ROW]),
            ],
        )
        self.write_root([("Group", "Linked", "group.md", "linked")])
        code, lines = run_tool(*self.catalog_args())
        self.assertEqual(
            lines,
            [
                "group/unlinked: no H3 in root file",
                "entries=2 anchors=2 violations=1",
            ],
        )
        self.assertEqual(code, 1)

        (self.catalog / "feature-catalog.md").unlink()
        code, lines = run_tool(*self.catalog_args())
        self.assertEqual(
            lines,
            [
                "group/linked: no H3 in root file",
                "group/unlinked: no H3 in root file",
                "entries=2 anchors=2 violations=2",
            ],
        )
        self.assertEqual(code, 1)

    def test_root_link_to_no_entry_is_reported(self) -> None:
        self.write_app()
        self.write_category("group", [feature_section("Entry", [ANCHOR_ROW])])
        write_file(
            self.catalog / "feature-catalog.md",
            "\n".join(
                [
                    "# Feature Catalog",
                    "",
                    "## Group",
                    "",
                    "### Entry",
                    "",
                    "See [group.md](group.md#entry)",
                    "",
                    "### Gone",
                    "",
                    "See [group.md](group.md#gone)",
                    "",
                ]
            ),
        )
        code, lines = run_tool(*self.catalog_args())
        self.assertEqual(
            lines,
            [
                "feature-catalog.md: link to no entry: group.md#gone",
                "entries=1 anchors=1 violations=1",
            ],
        )
        self.assertEqual(code, 1)

    def test_inventory_reports_a_missing_entry_and_a_missing_row(self) -> None:
        self.write_app()
        self.write_category(
            "group",
            [
                feature_section("Entry", [ANCHOR_ROW]),
                feature_section("Lonely", [ANCHOR_ROW]),
            ],
        )
        self.write_root(
            [
                ("Group", "Entry", "group.md", "entry"),
                ("Group", "Lonely", "group.md", "lonely"),
            ]
        )
        inventory = write_file(
            self.base / "inventory.tsv",
            "category\tname\ttitle\n"
            "group\tentry\tThe entry\n"
            "group\tghost\tThe ghost\n",
        )
        code, lines = run_tool(*self.catalog_args(), "--inventory", str(inventory))
        self.assertEqual(
            lines,
            [
                "group/lonely: no inventory row",
                "group/ghost: no entry",
                "entries=2 anchors=2 violations=2",
            ],
        )
        self.assertEqual(code, 1)

    def test_features_check_unknown_names_and_unnamed_rows(self) -> None:
        self.write_app()
        self.write_category(
            "group",
            [
                feature_section(
                    "Known",
                    [ANCHOR_ROW],
                    ("- Origin: fork-added (alpha-feature)",),
                ),
                feature_section(
                    "Unknown",
                    [ANCHOR_ROW],
                    ("- Origin: fork-changed (unknown-thing)",),
                ),
            ],
        )
        self.write_root(
            [
                ("Group", "Known", "group.md", "known"),
                ("Group", "Unknown", "group.md", "unknown"),
            ]
        )
        features = write_file(
            self.base / "features.tsv",
            "name\tnumber\tkind\n"
            "alpha-feature\t1\tfeature\n"
            "ghost-feature\t2\tfeature\n"
            "test-batch\t3\ttests\n",
        )
        code, lines = run_tool(*self.catalog_args(), "--features", str(features))
        self.assertEqual(
            lines,
            [
                "group/unknown: unknown fork feature: unknown-thing",
                "features.tsv: fork feature not named: ghost-feature",
                "entries=2 anchors=2 violations=2",
            ],
        )
        self.assertEqual(code, 1)

    def test_origin_that_names_a_row_of_another_kind_is_unknown(self) -> None:
        self.write_app()
        self.write_category(
            "group",
            [
                feature_section(
                    "Feature Row",
                    [ANCHOR_ROW],
                    ("- Origin: fork-added (alpha-feature)",),
                ),
                feature_section(
                    "Tests Row",
                    [ANCHOR_ROW],
                    ("- Origin: fork-changed (test-batch)",),
                ),
            ],
        )
        self.write_root(
            [
                ("Group", "Feature Row", "group.md", "feature-row"),
                ("Group", "Tests Row", "group.md", "tests-row"),
            ]
        )
        features = write_file(
            self.base / "features.tsv",
            "name\tnumber\tkind\n"
            "alpha-feature\t1\tfeature\n"
            "test-batch\t2\ttests\n",
        )
        code, lines = run_tool(*self.catalog_args(), "--features", str(features))
        self.assertEqual(
            lines,
            [
                "group/tests-row: unknown fork feature: test-batch",
                "entries=2 anchors=2 violations=1",
            ],
        )
        self.assertEqual(code, 1)

    def test_test_table_file_that_does_not_exist_is_reported(self) -> None:
        self.write_app()
        write_file(self.app / "tests" / "app-tests.swift", "// A test file.\n")
        tests_table = "\n".join(
            [
                "### Validation And Tests",
                "",
                "| File | Type | Role |",
                "|---|---|---|",
                "| `tests/app-tests.swift` | Automated test | Exercises the entry |",
                "| `tests/missing-tests.swift` | Automated test | Names no file |",
                "",
            ]
        )
        section = "\n".join(
            [
                "## Entry",
                "",
                "### Implementation",
                "",
                TABLE_HEADER,
                TABLE_RULE,
                ANCHOR_ROW,
                "",
                tests_table,
                "### Related",
                "",
                "- Origin: upstream",
                "",
            ]
        )
        self.write_category("group", [section])
        self.write_category("plain", [feature_section("Plain", [ANCHOR_ROW])])
        self.write_root(
            [
                ("Group", "Entry", "group.md", "entry"),
                ("Plain", "Plain", "plain.md", "plain"),
            ]
        )
        code, lines = run_tool(*self.catalog_args())
        self.assertEqual(
            lines,
            [
                "group/entry: not a file: tests/missing-tests.swift",
                "entries=2 anchors=2 violations=1",
            ],
        )
        self.assertEqual(code, 1)

    def test_bad_arguments_exit_two_without_a_summary(self) -> None:
        self.write_app()
        self.write_category("group", [feature_section("Entry", [ANCHOR_ROW])])
        self.write_root([("Group", "Entry", "group.md", "entry")])
        plain_file = write_file(self.base / "plain.txt", "Not a folder.\n")
        bad_inventory = write_file(
            self.base / "inventory.tsv",
            "name\ttitle\nentry\tThe entry\n",
        )
        cases = [
            ["--catalog", str(self.catalog)],
            ["--catalog", str(plain_file), "--root", str(self.app)],
            [
                "--catalog",
                str(self.catalog),
                "--root",
                str(self.app),
                "--inventory",
                str(bad_inventory),
            ],
        ]
        for args in cases:
            with self.subTest(args=args):
                code, lines, error = run_tool_with_stderr(*args)
                self.assertEqual(code, 2, error)
                self.assertNotIn("entries=", "\n".join(lines))
                self.assertTrue(error.strip(), "expected a message on standard error")

    def test_non_anchored_row_with_a_missing_file_is_reported(self) -> None:
        self.write_app()
        self.write_category(
            "group",
            [
                feature_section(
                    "Entry",
                    [
                        ANCHOR_ROW,
                        "| `src/absent.swift` | Handler | Handler layer |",
                    ],
                )
            ],
        )
        self.write_root([("Group", "Entry", "group.md", "entry")])
        code, lines = run_tool(*self.catalog_args())
        self.assertEqual(
            lines,
            [
                "group/entry: not a file: src/absent.swift",
                "entries=1 anchors=1 violations=1",
            ],
        )
        self.assertEqual(code, 1)

    def test_findings_are_sorted_by_label_and_every_anchor_is_counted(self) -> None:
        self.write_app()
        self.write_category(
            "beta",
            [
                feature_section(
                    "Two",
                    [
                        "| `src/app.swift` | Handler | line 3: run starts the work |",
                        "| `src/app.swift` | Handler | line 99: startApp begins the app |",
                    ],
                )
            ],
        )
        self.write_category(
            "alpha",
            [
                feature_section(
                    "One",
                    [
                        ANCHOR_ROW,
                        "| `src/app.swift` | Handler | line 2: run starts the work |",
                    ],
                )
            ],
        )
        self.write_root(
            [
                ("Alpha", "One", "alpha.md", "one"),
                ("Beta", "Two", "beta.md", "two"),
            ]
        )
        code, lines = run_tool(*self.catalog_args())
        self.assertEqual(
            lines,
            [
                "alpha/one: symbol not on line: src/app.swift:2 run",
                "beta/two: line out of range: src/app.swift:99",
                "entries=2 anchors=4 violations=2",
            ],
        )
        self.assertEqual(code, 1)

    def test_multiple_features_in_one_category_file(self) -> None:
        self.write_app()
        self.write_category(
            "group",
            [
                feature_section("First", [ANCHOR_ROW]),
                feature_section("Second", [ANCHOR_ROW]),
                feature_section("Third", [ANCHOR_ROW]),
            ],
        )
        self.write_root(
            [
                ("Group", "First", "group.md", "first"),
                ("Group", "Second", "group.md", "second"),
                ("Group", "Third", "group.md", "third"),
            ]
        )
        code, lines = run_tool(*self.catalog_args())
        self.assertEqual(lines, ["entries=3 anchors=3 violations=0"])
        self.assertEqual(code, 0)


if __name__ == "__main__":
    unittest.main()
