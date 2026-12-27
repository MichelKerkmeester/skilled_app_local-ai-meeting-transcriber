#!/usr/bin/env python3
# ───────────────────────────────────────────────────────────────
# MODULE: Check Design Tests
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
"""Tests for check-design.py lanes and sentences, with planted faults in temporary folders."""
from __future__ import annotations

import importlib.util
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

HELPER = Path(__file__).resolve().parent / "check-design.py"
sys.dont_write_bytecode = True
_spec = importlib.util.spec_from_file_location("check_design", HELPER)
assert _spec is not None and _spec.loader is not None
check_design = importlib.util.module_from_spec(_spec)
sys.modules["check_design"] = check_design
_spec.loader.exec_module(check_design)

CATALOG_TEXT = """
enum TranscriberTokenCatalog {
    static let entries: [TranscriberTokenEntry] = [
        .init(name: "spacing16", family: .spacing, value: .length(TranscriberMetrics.fixed.spacing16), meaning: "A gap.", range: 12...20),
        .init(name: "cornerLarge", family: .radius, value: .length(TranscriberMetrics.fixed.cornerLarge), meaning: "A corner."),
        .init(name: "warmObsidian", family: .primitive, value: .hex(TranscriberPalette.warmObsidianHex), meaning: "Raised."),
    ]
}
"""

TOKENS = "app/native/sources/native-app/design-system/tokens/"


def change(path: str, *lines: str) -> "check_design.Change":
    return check_design.Change(path=path, added_lines=list(lines))


def write_file(path: Path, text: str) -> Path:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8")
    return path


def run_git(root: Path, *args: str) -> str:
    result = subprocess.run(
        ["git", "-C", str(root), "-c", "user.name=Test", "-c", "user.email=test@example.com",
         "-c", "commit.gpgsign=false", *args],
        capture_output=True, text=True, check=True,
    )
    return result.stdout.strip()


class LaneTest(unittest.TestCase):
    def setUp(self) -> None:
        self.entries = check_design.parse_catalog(CATALOG_TEXT)

    def lane(self, changes: list) -> str:
        lane, _sentences = check_design.lane_sentences(changes, self.entries)
        return lane

    def findings(self, one: object) -> list:
        return check_design.classify_change(one, self.entries)  # type: ignore[arg-type]

    def test_catalog_range_forms(self) -> None:
        by_name = {entry.name: entry for entry in self.entries}
        self.assertEqual(by_name["spacing16"].range, (12.0, 20.0, True))
        self.assertIsNone(by_name["cornerLarge"].range)
        half_open = check_design.parse_catalog('.init(name: "a", value: .number(1), range: 2..<9)')
        self.assertEqual(half_open[0].range, (2.0, 9.0, False))
        tuple_range = check_design.parse_catalog('.init(name: "b", value: .number(1), range: (3, 7))')
        self.assertEqual(tuple_range[0].range, (3.0, 7.0, True))
        min_max = check_design.parse_catalog('.init(name: "c", value: .number(1), rangeMin: 4, rangeMax: 8)')
        self.assertEqual(min_max[0].range, (4.0, 8.0, True))

    def test_token_ranges_json_forms(self) -> None:
        text = '{"Roles": {"spacing": {"spacing16": {"$value": 16, "$extensions": {"range": [12, 20]}}}}}'
        self.assertEqual(check_design.parse_token_ranges_json(text), {"spacing16": (12.0, 20.0, True)})

    def test_clean_tree_is_green(self) -> None:
        lane, sentences = check_design.lane_sentences([], self.entries)
        self.assertEqual(lane, "green")
        self.assertEqual(sentences, ["Lane: green. No changed files, so nothing needs a review."])

    def test_copy_and_page_files_are_green(self) -> None:
        for path in (
            "app/native/sources/native-app/dictionary-copy.swift",
            "app/native/sources/native-app/common-copy.swift",
            "app/design-system/START.md",
            "app/native/sources/native-app/design-system/atoms/button.md",
        ):
            with self.subTest(path=path):
                self.assertEqual(self.lane([change(path, "words")]), "green")

    def test_token_value_inside_its_range_is_green(self) -> None:
        found = self.findings(change(TOKENS + "step.swift", "    static let space16: CGFloat = 20"))
        self.assertEqual([f.lane for f in found], ["green"])

    def test_token_value_outside_its_range_is_amber(self) -> None:
        found = self.findings(change(TOKENS + "step.swift", "    static let space16: CGFloat = 24"))
        self.assertEqual(found[0].lane, "amber")
        self.assertIn("outside its range (12 to 20)", found[0].sentence)
        self.assertIn("Bring the value back inside the range", found[0].sentence)

    def test_token_value_without_a_range_is_amber(self) -> None:
        found = self.findings(change(TOKENS + "step.swift", "    static let cornerLarge: CGFloat = 18"))
        self.assertEqual(found[0].lane, "amber")
        self.assertIn("no catalog range stands for cornerLarge", found[0].sentence)

    def test_new_token_in_the_catalog_is_amber(self) -> None:
        line = '.init(name: "newThing", family: .size, value: .length(3), meaning: "New."),'
        found = self.findings(change(TOKENS + "token-catalog.swift", line))
        self.assertEqual(found[0].lane, "amber")
        self.assertIn("newThing is a new token", found[0].sentence)

    def test_shared_part_design_rule_and_icon_are_amber(self) -> None:
        cases = (
            "app/native/sources/native-app/design-system/atoms/button-style.swift",
            "app/design-system/DESIGN.md",
            "app/native/sources/native-app/design-system/atoms/phosphor-icon.swift",
        )
        for path in cases:
            with self.subTest(path=path):
                self.assertEqual(self.lane([change(path, "let changed = true")]), "amber")

    def test_controller_store_and_recording_files_are_red(self) -> None:
        for path in (
            "app/native/sources/native-app/config-store.swift",
            "app/native/sources/native-app/chat-window-controller.swift",
            "app/native/sources/native-app/meeting-recording-writer.swift",
        ):
            with self.subTest(path=path):
                self.assertEqual(self.lane([change(path, "let changed = true")]), "red")

    def test_build_file_and_behaviour_test_are_red(self) -> None:
        self.assertEqual(self.lane([change("app/native/Package.swift", "// swift-tools-version: 6.0")]), "red")
        self.assertEqual(
            self.lane([change("app/native/tests/transcriber-tests/some-tests.swift", "let changed = true")]),
            "red",
        )

    def test_added_task_is_red(self) -> None:
        found = self.findings(change(
            "app/native/sources/native-app/meetings-view.swift", "        Task { await load() }"))
        self.assertEqual(found[0].lane, "red")
        self.assertIn("starts a Task", found[0].sentence)
        self.assertIn("hand the change to an engineer", found[0].sentence)

    def test_privacy_word_is_red_even_in_a_copy_file(self) -> None:
        found = self.findings(change(
            "app/native/sources/native-app/dictionary-copy.swift",
            'static let hint = "Enter your password"'))
        self.assertEqual(found[0].lane, "red")
        self.assertIn("privacy word", found[0].sentence)

    def test_page_file_outside_the_green_list_is_amber(self) -> None:
        self.assertEqual(
            self.lane([change("app/native/sources/native-app/meetings-view.swift", "let changed = true")]),
            "amber",
        )

    def test_five_planted_faults_give_five_sentences(self) -> None:
        changes = [
            change(TOKENS + "step.swift", "    static let cornerLarge: CGFloat = 18"),
            change("app/native/sources/native-app/design-system/atoms/button-style.swift", "let changed = true"),
            change("app/native/sources/native-app/config-store.swift", "let changed = true"),
            change("app/native/sources/native-app/meetings-view.swift", "        Task { await load() }"),
            change("app/native/sources/native-app/dictionary-copy.swift", 'static let hint = "Enter your password"'),
        ]
        lane, sentences = check_design.lane_sentences(changes, self.entries)
        self.assertEqual(lane, "red")
        self.assertTrue(sentences[0].startswith("Lane: red."))
        notes = sentences[1:]
        self.assertEqual(len(notes), 5)
        for note, item in zip(notes, changes):
            self.assertIn(item.path, note)
            self.assertIn("lane", note)
            self.assertTrue("review" in note or "engineer" in note, note)
        self.assertIn("no catalog range stands for cornerLarge", notes[0])
        self.assertIn("review", notes[1])
        self.assertIn("controller, store, schema or recording file", notes[2])
        self.assertIn("starts a Task", notes[3])
        self.assertIn("privacy word", notes[4])


class SentencesTest(unittest.TestCase):
    def test_known_finding_gets_file_line_and_remedy(self) -> None:
        text = (
            '✘ Test "export matches" recorded an issue at /repo/app/native/tests/transcriber-tests/'
            "design-token-export-tests.swift:656:5: Issue recorded: tokens.json differs from the Swift tokens\n"
        )
        known, unknown = check_design.sentences_for_output(
            "DesignTokenExportTests", text, Path("/repo"))
        self.assertEqual(unknown, [])
        self.assertEqual(len(known), 1)
        self.assertTrue(known[0].startswith(
            "app/native/tests/transcriber-tests/design-token-export-tests.swift:656:"))
        self.assertIn("Regenerate tokens.json", known[0])

    def test_build_error_gets_a_build_remedy(self) -> None:
        text = "/repo/app/native/sources/native-app/foo.swift:12:3: error: cannot find x in scope\n"
        known, _unknown = check_design.sentences_for_output("AnythingTests", text, Path("/repo"))
        self.assertEqual(len(known), 1)
        self.assertIn("Fix this build error", known[0])

    def test_unknown_finding_keeps_its_suite_text(self) -> None:
        text = (
            '✘ Test "plate" recorded an issue at /repo/app/native/tests/transcriber-tests/'
            "plate-tests.swift:9:3: The plate is the wrong colour\n"
        )
        known, unknown = check_design.sentences_for_output("PlateTests", text, Path("/repo"))
        self.assertEqual(known, [])
        self.assertEqual(len(unknown), 1)
        self.assertIn("The plate is the wrong colour", unknown[0])


class LaneCommandTest(unittest.TestCase):
    def setUp(self) -> None:
        self._temp = tempfile.TemporaryDirectory()
        self.addCleanup(self._temp.cleanup)
        self.root = Path(self._temp.name)
        run_git(self.root, "init", "-q")
        write_file(self.root / TOKENS / "token-catalog.swift", CATALOG_TEXT)
        write_file(self.root / TOKENS / "step.swift", "static let space16: CGFloat = 16\n")
        write_file(
            self.root / "app/native/tests/transcriber-tests/fake-tests.swift",
            "struct DesignSystemCatalogTests {}\n",
        )
        run_git(self.root, "add", ".")
        run_git(self.root, "commit", "-q", "-m", "base")

    def run_helper(self, *args: str) -> tuple[int, str]:
        result = subprocess.run(
            [sys.executable, "-I", str(HELPER), *args], capture_output=True, text=True)
        return result.returncode, (result.stdout or "") + (result.stderr or "")

    def test_lane_command_on_a_clean_tree(self) -> None:
        code, output = self.run_helper("lane", "--root", str(self.root))
        self.assertEqual((code, output.strip()), (0, "Lane: green. No changed files, so nothing needs a review."))

    def test_lane_command_reads_a_token_change(self) -> None:
        write_file(self.root / TOKENS / "step.swift", "static let space16: CGFloat = 20\n")
        code, output = self.run_helper("lane", "--root", str(self.root))
        self.assertTrue(output.startswith("Lane: green."), output)
        write_file(self.root / TOKENS / "step.swift", "static let space16: CGFloat = 24\n")
        code, output = self.run_helper("lane", "--root", str(self.root))
        self.assertTrue(output.startswith("Lane: amber."), output)
        self.assertIn("outside its range", output)

    def test_lane_command_reads_an_untracked_controller_file(self) -> None:
        write_file(self.root / "app/native/sources/native-app/config-store.swift", "let changed = true\n")
        code, output = self.run_helper("lane", "--root", str(self.root))
        self.assertEqual(code, 0, output)
        self.assertTrue(output.startswith("Lane: red."), output)
        self.assertIn("config-store.swift is in the red lane", output)

    def test_suites_lists_only_suites_that_stand(self) -> None:
        code, output = self.run_helper("suites", "--root", str(self.root))
        self.assertEqual(code, 0, output)
        self.assertIn("DesignSystemCatalogTests", output)
        self.assertNotIn("DesignSkillRouterTests", output)
        code, output = self.run_helper("suites", "--root", str(self.root), "--all")
        self.assertIn("DesignSkillRouterTests", output)
        self.assertIn("PageCopyTests", output)

    def test_label_is_plain(self) -> None:
        code, output = self.run_helper("label", "--suite", "PerformanceBudgetTests")
        self.assertEqual((code, output.strip()), (0, "Speed check"))

    def test_sentences_command_puts_unknown_text_under_not_right_yet(self) -> None:
        log = write_file(
            self.root / "suite.log",
            '✘ Test "plate" recorded an issue at /repo/app/native/tests/transcriber-tests/'
            "plate-tests.swift:9:3: The plate is the wrong colour\n",
        )
        code, output = self.run_helper(
            "sentences", "--suite", "PlateTests", "--input", str(log), "--root", str(self.root))
        self.assertEqual(code, 0, output)
        self.assertIn("Not right yet:", output)
        self.assertIn("The plate is the wrong colour", output)


def main() -> int:
    loader = unittest.defaultTestLoader
    suite = unittest.TestSuite()
    for case in (LaneTest, SentencesTest, LaneCommandTest):
        suite.addTests(loader.loadTestsFromTestCase(case))
    result = unittest.TextTestRunner(verbosity=1).run(suite)
    issues = len(result.failures) + len(result.errors)
    print(f"issues {issues}")
    return 0 if issues == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
