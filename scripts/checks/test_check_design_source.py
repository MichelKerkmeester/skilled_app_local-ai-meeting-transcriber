#!/usr/bin/env python3
# ───────────────────────────────────────────────────────────────
# MODULE: Check Design Source Tests
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
"""Planted faults that check_design_source.py must find, and correct code it must pass."""
from __future__ import annotations

import importlib.util
import io
import tempfile
import unittest
from contextlib import redirect_stdout
from pathlib import Path

_spec = importlib.util.spec_from_file_location("check_design_source", Path(__file__).resolve().parent / "check_design_source.py")
assert _spec is not None and _spec.loader is not None
check = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(check)


def planted(source: str) -> dict[str, int]:
    return check.scaled_twice({"planted.swift": "struct Planted {\n" + source + "\n}"})


class TierTests(unittest.TestCase):
    def test_atom_naming_a_molecule_fails(self):
        found = check.tier_findings({
            "design-system/atoms/a.swift": "struct TranscriberA: View { var body: some View { TranscriberM() } }",
            "design-system/molecules/m.swift": "struct TranscriberM: View { var body: some View { Text(\"x\") } }",
        })
        self.assertEqual(found, ["tier design-system/atoms/a.swift: a atom uses TranscriberM"])

    def test_molecule_naming_an_organism_fails_and_downward_passes(self):
        found = check.tier_findings({
            "design-system/molecules/m.swift": "struct TranscriberM { let o = TranscriberO() }",
            "design-system/organisms/o.swift": "struct TranscriberO { let m = TranscriberM() }",
        })
        self.assertEqual(found, ["tier design-system/molecules/m.swift: a molecule uses TranscriberO"])

    def test_a_comment_line_is_no_dependency(self):
        found = check.tier_findings({
            "design-system/atoms/a.swift": "// Used by TranscriberM.\nstruct TranscriberA {}",
            "design-system/molecules/m.swift": "struct TranscriberM {}",
        })
        self.assertEqual(found, [])


class HandRuleTests(unittest.TestCase):
    def test_every_hand_drawn_form_fails(self):
        found = check.hand_rule_findings({"page.swift": """
            Rectangle().fill(TranscriberTheme.listHairline).frame(height: 1)
            Rectangle()
                .fill(TranscriberTheme.surfaceBorder)
                .frame(width: TranscriberTheme.hairline, height: 20)
            TranscriberTheme.listHairline.frame(width: 1)
        """})
        self.assertEqual(found, ["hand-drawn rule page.swift: 3, use TranscriberDivider"])

    def test_the_part_a_comment_and_a_thicker_bar_pass(self):
        self.assertEqual(check.hand_rule_findings({"page.swift": """
            TranscriberDivider(tone: .list)
            // Rectangle().fill(TranscriberTheme.listHairline).frame(height: 1)
            Rectangle().fill(TranscriberTheme.listHairline).frame(height: 12)
            Rectangle().fill(theme.border).frame(height: 1)
        """}), [])


class UnusedTokenTests(unittest.TestCase):
    def test_a_value_nobody_names_fails_and_a_named_one_passes(self):
        sources = {
            "design-system/tokens/metrics.swift": """
            struct PlantedMetrics {
                static let used: CGFloat = 1
                static var pinned: CGFloat { 2 }
                static let idle: CGFloat = 3
            }
            """,
            "view.swift": "Text(\"a\").padding(PlantedMetrics.used) // idle\n",
        }
        found = check.unused_token_findings(sources, {"t.swift": "#expect(PlantedMetrics.pinned == 2)"})
        self.assertEqual(found, ["unused token design-system/tokens/metrics.swift: idle"])


class MissingInkTests(unittest.TestCase):
    def test_a_removed_ink_fails_and_a_present_one_passes(self):
        sources = {"theme.swift": "static let textRow = Color(hex: 1)\n// textSecondary is gone\n"}
        found = check.missing_ink_findings(sources, {"a/README.md": "Takes `textRow`, not `textSecondary`."})
        self.assertEqual(found, ["removed ink a/README.md: 1, textSecondary"])


class RawValueTests(unittest.TestCase):
    def test_a_value_written_where_it_is_used_fails(self):
        found = check.raw_findings({"page.swift": """
            Text("a").padding(.horizontal, 8).frame(width: rem(24))
            VStack(spacing: 4) { Text("b").font(TranscriberTheme.font(size: 11)) }
        """})
        self.assertEqual(found, ["raw value page.swift: 4, name it in the part or use the token of its meaning"])

    def test_a_named_size_a_token_and_a_comment_pass(self):
        self.assertEqual(check.raw_findings({"page.swift": """
            static var sheetWidth: CGFloat { rem(430) }
            Text("a").padding(TranscriberTheme.spacing8).frame(width: Metrics.sheetWidth)
            // .padding(8)
            Rectangle().frame(height: 1)
        """, "overlay-artwork/a.swift": ".padding(8)"}), [])

    def test_a_token_that_skips_its_step_fails(self):
        found = check.fixed_token_findings({
            "design-system/tokens/step.swift": "static let space8: CGFloat = 8\n",
            "design-system/tokens/theme.swift": "func body() -> Font { font(size: 13) }\n",
        })
        self.assertEqual(len(found), 2)


class DoubleScaleTests(unittest.TestCase):
    def test_both_forms_direct_and_named(self):
        sources = {
            "metrics.swift": """
            enum PlantedMetrics {
                static var gap: CGFloat { TranscriberTheme.spacing8 }
                static var titleSize: CGFloat { rem(15) }
                static var aliasSize: CGFloat { titleSize }
                static let plainSize: CGFloat = 13
            }
            enum TranscriberTheme {
                static var spacing8: CGFloat { metrics.spacing8 }
            }
            struct TranscriberMetrics {
                var spacing8: CGFloat { rem(8) }
            }
            """,
            "planted.swift": """
            .padding(rem(TranscriberTheme.spacing8))
            .frame(width: rem(PlantedMetrics.gap))
            .font(TranscriberTheme.font(size: PlantedMetrics.titleSize, weight: .medium))
            .font(TranscriberTheme.font(size: narrow ? PlantedMetrics.plainSize : PlantedMetrics.aliasSize))
            .font(TranscriberTheme.font(size: rem(12)))
            .font(TranscriberTheme.font(size: PlantedMetrics.plainSize))
            .padding(rem(PlantedMetrics.plainSize))
            .frame(height: TranscriberTheme.spacing8)
            // .padding(rem(TranscriberTheme.spacing8))
            """,
        }
        self.assertEqual(check.scaled_twice(sources), {"planted.swift": 5})

    def test_every_declared_form_is_read(self):
        forms = {
            "Self.name": "static var a: CGFloat { rem(12) }\n.font(TranscriberTheme.font(size: Self.a))",
            "self.name": "var a: CGFloat { rem(12) }\n.font(TranscriberTheme.font(size: self.a))",
            "a let over several lines": "let size = stacked\n    ? rem(12)\n    : rem(13)\n.font(TranscriberTheme.font(size: size))",
            "a ternary let": "let size = stacked ? rem(12) : rem(13)\n.font(TranscriberTheme.font(size: size))",
            "a nested type": "enum Outer {\n    enum Inner {\n        static var a: CGFloat { rem(12) }\n    }\n}\n"
                             ".font(TranscriberTheme.font(size: Outer.Inner.a))",
            "a stored var": "var a: CGFloat = rem(12)\n.font(TranscriberTheme.font(size: a))",
            "a bounded length": "let a = max(rem(12), 4)\n.padding(rem(a))",
        }
        for form, source in forms.items():
            with self.subTest(form=form):
                self.assertEqual(planted(source), {"planted.swift": 1})

    def test_own_unscaled_member_hides_a_scaled_namesake(self):
        source = """
        enum Base {
            static let width: CGFloat = 268
            static let total: CGFloat = width + 4
        }
        struct Metrics {
            var width: CGFloat { rem(Base.width) }
            var all: CGFloat { rem(Base.total) }
        }
        """
        self.assertEqual(check.scaled_twice({"planted.swift": source}), {})

    def test_a_length_another_call_took_is_not_scaled(self):
        source = "let a = measure(rem(12))\nlet same = a == rem(2)\n.font(TranscriberTheme.font(size: a))"
        self.assertEqual(check.scaled_twice({"planted.swift": source}), {})

    def test_theme_length_and_avatar_forms(self):
        self.assertEqual(check.theme_twice({"a.swift": ".padding(rem(TranscriberTheme.spacing8))"}), {"a.swift": 1})
        self.assertEqual(check.theme_twice({"a.swift": "TranscriberAvatar(name: name, size: rem(18))"}), {"a.swift": 1})
        fine = """
        .padding(TranscriberTheme.spacing8)
        .frame(minHeight: TranscriberTheme.controlHeight)
        .frame(height: rem(NotesEditorMetrics.taskRowHeight) + TranscriberTheme.spacing4)
        .font(TranscriberTheme.font(size: MeetingPageMetrics.titleSize))
        """
        self.assertEqual(check.theme_twice({"fine.swift": fine}), {})

    def test_a_switch_with_a_zoomed_control_size(self):
        bad = 'Toggle("", isOn: on)\n    .toggleStyle(.transcriberSwitch)\n    .labelsHidden()\n' \
              '    .controlSize(TranscriberTheme.controlSize(.mini))'
        self.assertEqual(check.zoom_findings({"s.swift": bad}), ["switch sized twice s.swift"])
        self.assertEqual(check.zoom_findings({"s.swift": ".toggleStyle(.transcriberSwitch)\n.labelsHidden()"}), [])


class WholeRunTests(unittest.TestCase):
    def run_on(self, files: dict[str, str]) -> tuple[int, str]:
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder) / "native/sources/native-app"
            for name, text in files.items():
                (root / name).parent.mkdir(parents=True, exist_ok=True)
                (root / name).write_text(text, encoding="utf-8")
            out = io.StringIO()
            with redirect_stdout(out):
                status = check.main(["check", folder])
            return status, out.getvalue()

    def test_a_planted_fault_fails_the_run(self):
        status, out = self.run_on({
            "metrics.swift": "enum PlantedMetrics {\n    static var gap: CGFloat { rem(8) }\n}\n",
            "view.swift": "Text(\"a\").padding(rem(PlantedMetrics.gap))\n",
            "design-system/atoms/a.swift": "struct TranscriberA { let m = TranscriberM() }\n",
            "design-system/molecules/m.swift": "struct TranscriberM {}\n",
        })
        self.assertEqual(status, 1)
        self.assertIn("scaled twice view.swift: 1", out)
        self.assertIn("tier design-system/atoms/a.swift", out)
        self.assertIn("issues 2", out)

    def test_clean_sources_pass(self):
        status, out = self.run_on({"view.swift": "Text(\"a\").padding(TranscriberTheme.spacing8)\n"})
        self.assertEqual(status, 0)
        self.assertIn("issues 0", out)


if __name__ == "__main__":
    unittest.main()
