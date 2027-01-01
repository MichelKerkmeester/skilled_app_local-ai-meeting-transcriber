#!/usr/bin/env python3
# ───────────────────────────────────────────────────────────────
# MODULE: Design Skill Router Tests
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
"""Tests for the design skill router, run on the router file in the repository tree."""
from __future__ import annotations

import sys
import unittest
from pathlib import Path

sys.dont_write_bytecode = True

ROOT = Path(__file__).resolve().parents[2]
SKILL_ROOT = ROOT / "sk-code--skilled-transcriber" / "sk-code-app"
ROUTER = SKILL_ROOT / "ROUTER.md"

DESIGN_REQUESTS = [
    ("Change the spacing between cards to 20 points.", "assets/recipes/change-a-token.md"),
    ("Change a color token.", "assets/recipes/change-a-token.md"),
    ("Make the raised background a little lighter.", "assets/recipes/change-a-token.md"),
    ("Change the words on the Add word button.", "assets/recipes/change-words.md"),
    ("Change the words of a button and an empty state on Dictionary.", "assets/recipes/change-words.md"),
    ("Show me the Dictionary page before and after a word change.", "assets/recipes/change-words.md"),
    ("Change the layout of the Today card on the Meetings page.", "assets/recipes/change-a-card.md"),
    ("Add a loading state to the button.", "assets/recipes/add-a-state.md"),
    ("Add a state to a shared part.", "assets/recipes/add-a-state.md"),
    ("Build a small badge part and use it on a page.", "assets/recipes/add-a-part.md"),
    ("Make a new small part and use it on a page.", "assets/recipes/add-a-part.md"),
    ("Change an icon on a part.", "assets/recipes/change-a-picture.md"),
    ("Preview one part in all its states.", "assets/recipes/change-a-card.md"),
]

ENGINEERING_REQUESTS = [
    ("Debug the broken card layout on the Dictionary page.", "DEBUGGING"),
    ("Fix the failing test badge on the preview part.", "DEBUGGING"),
    ("Run the unit test for the search part layout.", "TESTING"),
    ("Run the test suite for the card state words.", "TESTING"),
    ("Verify the proof for the new card layout and button state.", "VERIFICATION"),
    ("Show the proof and verify the checker for the picture card and its words.", "VERIFICATION"),
    ("Build the app with app.sh and check the card layout preview.", "BUILD_AND_LAND"),
    ("Land the change with xcodebuild for the button copy and state layout.", "BUILD_AND_LAND"),
    ("Update the settings definition for voice restriction on the recording card layout.", "SETTINGS"),
    ("Change the Finite Settings voice restriction for the state copy on the card.", "SETTINGS"),
    ("Apply the privacy rule for meeting-notes and the public repo to the card layout and its words.", "PRIVACY"),
    ("Keep telemetry and config.json out of the picture copy on the state card.", "PRIVACY"),
]

RECIPE_FILES = [
    "assets/recipes/change-a-token.md",
    "assets/recipes/change-words.md",
    "assets/recipes/change-a-picture.md",
    "assets/recipes/change-a-card.md",
    "assets/recipes/add-a-state.md",
    "assets/recipes/add-a-part.md",
]

RECIPE_HEADS = ["## Find", "## Change", "## Look", "## Check", "## Hand over"]


def load_router() -> dict:
    text = ROUTER.read_text(encoding="utf-8")
    block = text.split("```python\n", 1)[1].split("\n```", 1)[0]
    namespace = {"__file__": str(ROUTER), "__name__": "design_skill_router"}
    exec(compile(block, str(ROUTER), "exec"), namespace)
    return namespace


def section_after(head: str, text: str) -> str:
    start = text.index(head) + len(head)
    rest = text[start:]
    end = len(rest)
    for other in RECIPE_HEADS:
        if other != head and other in rest:
            end = min(end, rest.index(other))
    return rest[:end]


class DesignSkillRouterTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.router = load_router()
        cls.inventory = cls.router["discover_markdown_resources"]()

    def selected(self, request: str) -> list:
        return self.router["select_resources_for_request"](request, self.inventory)

    def intent_for(self, request: str):
        selected = self.selected(request)
        if not selected:
            return None
        for intent, paths in self.router["RESOURCE_MAP"].items():
            if intent == "DESIGN_CHANGE":
                if len(selected) == 1 and selected[0] in paths:
                    return intent
            elif selected == [path for path in paths if path in self.inventory]:
                return intent
        return "?"

    def test_thirteen_design_requests_return_their_recipe(self) -> None:
        self.assertEqual(len(DESIGN_REQUESTS), 13)
        for request, recipe in DESIGN_REQUESTS:
            with self.subTest(request=request):
                self.assertEqual(self.intent_for(request), "DESIGN_CHANGE")
                self.assertEqual(self.selected(request), [recipe])

    def test_twelve_engineering_requests_keep_their_intent(self) -> None:
        self.assertEqual(len(ENGINEERING_REQUESTS), 12)
        for request, intent in ENGINEERING_REQUESTS:
            with self.subTest(request=request):
                self.assertEqual(self.intent_for(request), intent)

    def test_whole_words_only(self) -> None:
        self.assertIsNone(self.intent_for("Rename the department board."))
        self.assertEqual(self.intent_for("Enter the password on the card."), "DESIGN_CHANGE")
        self.assertEqual(self.selected("Rename the department card."), ["assets/recipes/change-a-card.md"])
        self.assertEqual(self.intent_for("Debug the layout loop."), "DEBUGGING")
        self.assertEqual(self.intent_for("Fix the crash in the meeting state."), "DEBUGGING")
        self.assertEqual(self.intent_for("Run the tests of the search part."), "TESTING")

    def test_page_words_leave_a_design_request_alone(self) -> None:
        for request, recipe in [
            ("Change the colour of the recording badge.", "assets/recipes/change-a-token.md"),
            ("Change the words on the Done button.", "assets/recipes/change-words.md"),
            ("Change the words on the permission card.", "assets/recipes/change-words.md"),
            ("Add a loading state to the store card.", "assets/recipes/add-a-state.md"),
            ("Make the padding of the heading bigger.", "assets/recipes/change-a-token.md"),
        ]:
            with self.subTest(request=request):
                self.assertEqual(self.selected(request), [recipe])
        self.assertEqual(self.intent_for("Where is the recording kept?"), "PRIVACY")
        self.assertEqual(self.intent_for("Is this done?"), "VERIFICATION")
        self.assertEqual(self.intent_for("Read the store schema."), "BUILD_AND_LAND")
        self.assertEqual(self.intent_for("Fix the crash of the recording card."), "DEBUGGING")

    def test_engineering_first_stands_before_design(self) -> None:
        self.assertEqual(
            self.router["ENGINEERING_FIRST"],
            ["DEBUGGING", "TESTING", "VERIFICATION", "BUILD_AND_LAND", "SETTINGS", "PRIVACY"],
        )
        order = self.router["INTENT_ORDER"]
        self.assertEqual(order[0], "DESIGN_CHANGE")
        self.assertLess(order.index("DESIGN_CHANGE"), order.index("IMPLEMENTATION"))
        plain = self.router["INTENT_SIGNALS"]["DESIGN_CHANGE"]["keywords"]
        for word in ["colour", "color", "spacing", "copy", "words", "word", "button", "card",
                     "icon", "picture", "preview", "badge", "token", "corner", "state",
                     "loading", "background", "lighter", "part", "layout"]:
            self.assertIn(word, plain)
        self.assertTrue(any(base.name == "assets" for base in self.router["RESOURCE_BASES"]))

    def test_each_recipe_stands_with_five_heads_and_both_commands(self) -> None:
        for name in RECIPE_FILES:
            with self.subTest(recipe=name):
                body = (SKILL_ROOT / name).read_text(encoding="utf-8")
                positions = [body.index(head) for head in RECIPE_HEADS]
                self.assertEqual(positions, sorted(positions))
                self.assertIn("bash scripts/app.sh look", section_after("## Look", body))
                self.assertIn("bash scripts/app.sh check-design", section_after("## Check", body))
                hand_over = section_after("## Hand over", body).lower()
                for word in ["privacy", "deleting", "recording", "cost", "permission"]:
                    self.assertIn(word, hand_over)

    def test_skill_links_the_start_page_and_the_recipes(self) -> None:
        skill = (SKILL_ROOT / "SKILL.md").read_text(encoding="utf-8")
        self.assertIn("app/design-system/START.md", skill)
        for name in RECIPE_FILES:
            self.assertIn(Path(name).name, skill)


def main() -> int:
    loader = unittest.defaultTestLoader
    suite = loader.loadTestsFromTestCase(DesignSkillRouterTest)
    result = unittest.TextTestRunner(verbosity=1).run(suite)
    issues = len(result.failures) + len(result.errors)
    print(f"issues {issues}")
    return 0 if issues == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
