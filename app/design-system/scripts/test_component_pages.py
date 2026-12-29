#!/usr/bin/env python3
# ───────────────────────────────────────────────────────────────
# MODULE: Component Pages Tests
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
"""Tests for component-pages.py on invented parts in a temporary tree."""

from __future__ import annotations

import importlib.util
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().with_name("component-pages.py")
SPEC = importlib.util.spec_from_file_location("component_pages", SCRIPT)
component_pages = importlib.util.module_from_spec(SPEC)
sys.modules["component_pages"] = component_pages
SPEC.loader.exec_module(component_pages)

WIDGET_SWIFT = """import SwiftUI

/// A demo widget. The words TranscriberGadget and TranscriberTheme.ghostRole
/// stand in this comment only.
struct DemoWidget: View {
    enum Tone {
        case quiet, loud
    }

    /// The words on the widget.
    let title: String
    var tone: Tone = .quiet
    var showsBadge = false
    var fill: Color = TranscriberTheme.accentDemo
    private var m: TranscriberMetrics { .fixed }

    var body: some View {
        Text(title)
            .font(m.captionDemo())
            .foregroundStyle(TranscriberTheme.missingRole)
            .opacity(TranscriberTheme.upcomingDemo)
            .frame(width: DemoWidgetMetrics.badgeSide)
            .frame(height: DemoOtherMetrics.otherSide)
            .help("\\(m.spacing9)")
    }
}

enum DemoWidgetMetrics {
    /// The badge side.
    static let badgeSide: CGFloat = 12
}
"""

GADGET_SWIFT = """import SwiftUI

struct DemoGadget: View {
    private let heading: String
    let accessory: DemoWidget
    var level: Int = 2

    init(_ heading: String, level: Int = 3, @ViewBuilder accessory: () -> DemoWidget) {
        self.heading = heading
        self.level = level
        self.accessory = accessory()
    }

    var body: some View {
        accessory
    }
}
"""

CHROME_SWIFT = """import SwiftUI

struct DemoChrome: ViewModifier {
    var isOn = false
    var fill: Color = TranscriberTheme.accentDemo

    func body(content: Content) -> some View {
        content.background(fill)
    }
}

extension View {
    func demoChrome(isOn: Bool = false, fill: Color = TranscriberTheme.accentDemo) -> some View {
        modifier(DemoChrome(isOn: isOn, fill: fill))
    }
}
"""

ENUM_SWIFT = """import SwiftUI

enum DemoEnumBox {
    /// The chrome forms.
    enum Chrome {
        case boxed, bare
    }

    /// The setup lengths.
    enum SetupMetrics {
        static let height: CGFloat = 44
    }

    static func width() -> CGFloat { 3 }
}
"""

CALLER_SWIFT = """import SwiftUI

// The caller names DemoGadget in a comment only.
struct DemoCaller: View {
    var body: some View {
        VStack {
            DemoWidget(title: "One")
            DemoWidget(title: "Two").demoChrome()
            Text("DemoGadget")
        }
    }
}
"""

SCREEN_SWIFT = """import SwiftUI

struct DemoScreen: View {
    var body: some View {
        DemoWidget(title: "On a screen")
    }
}
"""

SWIFT_CATALOG = """// ───────────────────────────────────────────────────────────────
// MODULE: Demo Token Catalog
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
//
// Section Index:
// 1. DEMO ROWS
// ───────────────────────────────────────────────────────────────

import SwiftUI

enum DemoTokenCatalog {
    // ═══════════════════════════════════════════════════════════
    // MARK: - 1. DEMO ROWS - Invented catalog rows for the checks
    // ═══════════════════════════════════════════════════════════
    static let entries: [String] = [
        .init(name: "accentDemo", family: .primitive, value: .hex(TranscriberPalette.demoHex), meaning: "Primitive accent."),
        .init(name: "accentDemo", family: .color, value: .color(TranscriberTheme.accentDemo), meaning: "Role accent."),
        .init(name: "spacing9", family: .spacing, value: .number(9), meaning: "Nine points at actual size."),
        .init(name: "upcomingDemo", family: .opacity, value: .number(TranscriberTheme.upcomingDemo), meaning: "The demo upcoming wash."),
    ]
}
"""

OTHER_METRICS_SWIFT = """import SwiftUI

enum DemoOtherMetrics {
    /// The other side.
    static let otherSide: CGFloat = 20
}
"""

TOKENS = {
    "Roles": {
        "color": {
            "accentDemo": {
                "$type": "color",
                "$value": "{Primitives.color.demoRed}",
                "$description": "The demo accent role.",
            }
        }
    },
    "Primitives": {
        "color": {
            "demoRed": {
                "$type": "color",
                "$value": {"hex": "#112233", "alpha": 1},
            }
        }
    },
    "Metrics": {
        "spacing": {"spacing9": {"$type": "number", "$value": 9}},
        "type": {
            "captionDemo": {
                "fontSize": {"$type": "number", "$value": 12},
                "fontWeight": {"$type": "number", "$value": 500},
            }
        },
    },
}

COMPONENTS = {
    "components": [
        {
            "name": "Widget",
            "tier": 1,
            "swiftType": "DemoWidget",
            "file": "design-system/atoms/widget.swift",
            "page": "design-system/atoms/widget.md",
            "gallery": "widget",
        },
        {
            "name": "Gadget",
            "tier": 1,
            "swiftType": "DemoGadget",
            "file": "design-system/atoms/gadget.swift",
            "page": "design-system/atoms/gadget.md",
            "gallery": "gadget",
        },
        {
            "name": "Enum box",
            "tier": 1,
            "swiftType": "DemoEnumBox",
            "file": "design-system/atoms/enum-box.swift",
            "page": "design-system/atoms/enum-box.md",
            "gallery": "enum-box",
        },
        {
            "name": "Chrome",
            "tier": 1,
            "swiftType": "DemoChrome",
            "file": "design-system/molecules/chrome.swift",
            "page": "design-system/molecules/chrome.md",
            "gallery": "chrome",
            "note": "Applied through the demoChrome view modifier.",
        },
    ]
}


def page_with_wrong_blocks(title: str) -> str:
    """Build a page whose blocks are wrong, with prose around them."""
    parts = [f"# {title}", "", "Hand written line that must stay.", ""]
    for kind in ("properties", "tokens", "where-used"):
        parts.append(f"## {kind}")
        parts.append(component_pages.marker(kind, "start"))
        parts.append("WRONG")
        parts.append(component_pages.marker(kind, "end"))
        parts.append("")
    parts.append("Tail line.")
    return "\n".join(parts) + "\n"


def list_with_wrong_block(kind: str) -> str:
    """Build a list file whose one block is wrong."""
    return (
        "Intro line.\n\n"
        + component_pages.marker(kind, "start")
        + "\nWRONG\n"
        + component_pages.marker(kind, "end")
        + "\n"
    )


def build_tree(root: Path, with_tokens: bool = True) -> None:
    """Write an invented repository tree under root."""
    sources = root / "app/native/sources/native-app/design-system"
    (sources / "atoms").mkdir(parents=True)
    (sources / "molecules").mkdir(parents=True)
    (sources / "atoms/widget.swift").write_text(WIDGET_SWIFT)
    (sources / "atoms/gadget.swift").write_text(GADGET_SWIFT)
    (sources / "atoms/enum-box.swift").write_text(ENUM_SWIFT)
    (sources / "atoms/caller.swift").write_text(CALLER_SWIFT)
    (sources / "atoms/other-metrics.swift").write_text(OTHER_METRICS_SWIFT)
    (sources / "molecules/chrome.swift").write_text(CHROME_SWIFT)
    (sources.parent / "screens").mkdir(parents=True, exist_ok=True)
    (sources.parent / "screens/demo-screen.swift").write_text(SCREEN_SWIFT)
    (sources / "tokens").mkdir(parents=True, exist_ok=True)
    (sources / "tokens/token-catalog.swift").write_text(SWIFT_CATALOG)

    docs = root / "app/design-system"
    (docs / "tokens").mkdir(parents=True)
    (docs / "components.json").write_text(json.dumps(COMPONENTS, indent=1))
    if with_tokens:
        (docs / "tokens/tokens.json").write_text(json.dumps(TOKENS, indent=1))
    (docs / "README.md").write_text(list_with_wrong_block("manifest-list"))
    for helper in ("tokens/token-catalog", "atoms/other-metrics", "atoms/caller"):
        (docs / "components" / helper).mkdir(parents=True)
        (docs / "components" / helper / "README.md").write_text("helper")
    pictures = root / "app/assets/screenshots/components/dark"
    pictures.mkdir(parents=True)
    for part in COMPONENTS["components"]:
        (pictures / f"{part['gallery']}.png").write_text("picture")

    (sources / "atoms/widget.md").write_text(page_with_wrong_blocks("Widget"))
    (sources / "atoms/gadget.md").write_text(page_with_wrong_blocks("Gadget"))
    (sources / "atoms/enum-box.md").write_text(page_with_wrong_blocks("Enum box"))
    (sources / "molecules/chrome.md").write_text(page_with_wrong_blocks("Chrome"))
    (sources / "atoms/README.md").write_text(list_with_wrong_block("folder-list"))
    (sources / "molecules/README.md").write_text(list_with_wrong_block("folder-list"))
    for folder in ("components", "components/tokens", "tokens"):
        if (docs / folder).is_dir():
            (docs / folder / "README.md").write_text("words")


def run_cli(root: Path, *extra: str) -> subprocess.CompletedProcess:
    """Run the generator script against a tree root."""
    command = [sys.executable, str(SCRIPT), "--root", str(root), *extra]
    return subprocess.run(command, capture_output=True, text=True, check=False)


# ───────────────────────────────────────────────────────────────
# PARSER UNITS
# ───────────────────────────────────────────────────────────────


class ParserUnitTests(unittest.TestCase):
    """Unit checks for sanitizing, catalogs and type reading."""

    def test_sanitize_keeps_interpolation_drops_comment_and_string(self):
        clean = component_pages.sanitize(WIDGET_SWIFT)
        roles = [leaf for _display, leaf in component_pages.find_roles(clean)]
        self.assertIn("spacing9", roles)
        self.assertIn("accentDemo", roles)
        self.assertIn("missingRole", roles)
        self.assertNotIn("ghostRole", roles)

    def test_private_init_skipped_and_stored_appended(self):
        text = (
            "struct DemoThing: View {\n"
            "    let title: String\n"
            "    var extra = 1\n"
            "    private init(title: String) { self.title = title }\n"
            "    init(_ title: String) { self.title = title }\n"
            "    var body: some View { Text(title) }\n"
            "}\n"
        )
        clean = component_pages.sanitize(text)
        info = component_pages.read_type(clean, text, "DemoThing")
        by_name = {row.name: row for row in info.rows}
        self.assertEqual(by_name["title"].set_by, "init")
        self.assertIn("extra", by_name)

    def test_backtick_default_renders_as_quote(self):
        text = (
            "struct DemoStyle: View {\n"
            "    var style: Style = .`switch`\n"
            "    enum Style { case `switch`, other }\n"
            "    var body: some View { EmptyView() }\n"
            "}\n"
        )
        clean = component_pages.sanitize(text)
        info = component_pages.read_type(clean, text, "DemoStyle")
        rendered = component_pages.render_properties(info.rows)
        self.assertIn("`.switch`", rendered)
        self.assertNotIn(".'switch'", rendered)
        self.assertNotIn("``", rendered)

    def test_stored_meaning_fills_init_row_and_hand_words_fill_the_rest(self):
        text = (
            "struct DemoThing: View {\n"
            "    /// The heading words.\n"
            "    let heading: String\n"
            "    var extra = 1\n"
            "    init(heading: String) { self.heading = heading }\n"
            "    var body: some View { Text(heading) }\n"
            "}\n"
        )
        component_pages.HAND_MEANINGS["DemoThing.extra"] = "Hand words for extra."
        self.addCleanup(component_pages.HAND_MEANINGS.pop, "DemoThing.extra", None)
        clean = component_pages.sanitize(text)
        info = component_pages.read_type(clean, text, "DemoThing")
        by_name = {row.name: row for row in info.rows}
        self.assertEqual(by_name["heading"].meaning, "The heading words.")
        self.assertEqual(by_name["extra"].meaning, "Hand words for extra.")

    def test_screen_is_named_in_plain_words(self):
        self.assertEqual(
            component_pages.plain_caller_detail("meetings-view.swift"),
            "Meetings screen",
        )
        self.assertEqual(
            component_pages.plain_caller_detail("screens/demo.swift"),
            "Demo screen",
        )
        self.assertEqual(
            component_pages.plain_caller_detail("models-logic.swift"),
            "Models logic file",
        )
        self.assertNotIn(
            "no component page",
            component_pages.plain_caller_detail("chat-page-view.swift"),
        )

    def test_slug_comes_from_a_page_beside_its_swift_file(self):
        self.assertEqual(
            component_pages.component_slug(
                {"name": "Widget", "page": "design-system/atoms/widget.md"}
            ),
            "widget",
        )
        self.assertEqual(
            component_pages.component_slug(
                {"name": "Widget", "page": "components/widget/README.md"}
            ),
            "widget",
        )

    def test_swift_catalog_meaning_prefers_the_role_family(self):
        index = {
            "accentDemo": [
                component_pages.CatalogEntry(
                    "Roles.color.accentDemo", "#112233", "", 0
                )
            ]
        }
        component_pages.merge_swift_meanings(
            index,
            {
                "accentDemo": [
                    {"family": "primitive", "value": "x", "meaning": "Primitive accent."},
                    {"family": "color", "value": "y", "meaning": "Role accent."},
                ]
            },
        )
        self.assertEqual(index["accentDemo"][0].meaning, "Role accent.")

    def test_local_metrics_value_and_meaning_read_from_the_file(self):
        text = (
            "enum DemoThingMetrics {\n"
            "    /// The thing side.\n"
            "    static let side: CGFloat = 14\n"
            "    /// The thing height, from the side and the spacing.\n"
            "    static var height: CGFloat {\n"
            "        side + TranscriberTheme.spacing2\n"
            "    }\n"
            "}\n"
            "struct DemoThing: View {\n"
            "    var body: some View { Color.clear.frame(width: DemoThingMetrics.side) }\n"
            "}\n"
        )
        clean = component_pages.sanitize(text)
        local = component_pages.find_local_metrics(clean, text)
        self.assertEqual(local[("DemoThingMetrics", "side")], ("14", "The thing side."))
        self.assertEqual(
            local[("DemoThingMetrics", "height")],
            ("side + TranscriberTheme.spacing2", "The thing height, from the side and the spacing."),
        )

    def test_extension_metrics_value_and_meaning_read_from_the_file(self):
        text = (
            "enum DemoThingMetrics {\n"
            "    static let side: CGFloat = 14\n"
            "}\n"
            "extension DemoThingMetrics {\n"
            "    /// The most the thing grows to.\n"
            "    static let roomCap: CGFloat = 560\n"
            "    static let fadeHeight: CGFloat = 24\n"
            "}\n"
        )
        clean = component_pages.sanitize(text)
        local = component_pages.find_local_metrics(clean, text)
        self.assertEqual(
            local[("DemoThingMetrics", "roomCap")], ("560", "The most the thing grows to.")
        )
        self.assertEqual(local[("DemoThingMetrics", "fadeHeight")], ("24", ""))

    def test_theme_extension_metrics_value_and_meaning_read_from_the_file(self):
        text = (
            "extension TranscriberTheme {\n"
            "    /// The label ink hex step.\n"
            "    static let labelHex = TranscriberPalette.ashHex\n"
            "}\n"
        )
        clean = component_pages.sanitize(text)
        local = component_pages.find_local_metrics(clean, text)
        self.assertEqual(
            local[("TranscriberTheme", "labelHex")],
            ("TranscriberPalette.ashHex", "The label ink hex step."),
        )
        self.assertEqual(
            local[("", "labelHex")],
            ("TranscriberPalette.ashHex", "The label ink hex step."),
        )

    def test_hand_token_words_fill_a_missing_meaning(self):
        local = {("TranscriberSortChipMetrics", "labelHorizontalInset"): ("10", "")}
        rendered = component_pages.render_tokens(
            [("TranscriberSortChipMetrics.labelHorizontalInset", "labelHorizontalInset")],
            {},
            local,
        )
        self.assertIn("The horizontal inset of the sort chip label.", rendered)
        plain = component_pages.render_tokens([("glyphWeightLine", "glyphWeightLine")], {}, {})
        self.assertIn("The Bold Phosphor weight, for glyphs at rest.", plain)

    def test_catalog_list_shape(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "tokens.json"
            path.write_text(
                json.dumps(
                    [
                        {
                            "name": "color.accentDemo",
                            "value": {"hex": "#445566"},
                            "meaning": "List accent.",
                        }
                    ]
                )
            )
            index = component_pages.load_catalog(path)
            entry = component_pages.catalog_lookup(index, "accentDemo")
            self.assertIsNotNone(entry)
            self.assertEqual(entry.value, "#445566")
            self.assertEqual(entry.meaning, "List accent.")

    def test_catalog_flat_shape_and_ambiguity(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "tokens.json"
            path.write_text(
                json.dumps(
                    {
                        "spacing9": {"value": 9, "meaning": "Nine points."},
                        "one.color": {"value": 1},
                        "two.color": {"value": 2},
                    }
                )
            )
            index = component_pages.load_catalog(path)
            entry = component_pages.catalog_lookup(index, "spacing9")
            self.assertIsNotNone(entry)
            self.assertEqual(entry.value, "9")
            self.assertIsNone(component_pages.catalog_lookup(index, "color"))
            self.assertIsNone(component_pages.catalog_lookup(index, "missing"))


# ───────────────────────────────────────────────────────────────
# TREE RUNS
# ───────────────────────────────────────────────────────────────

    def test_a_named_type_wins_over_the_export_of_a_namesake(self):
        self.assertTrue(component_pages.contradicts(("3", ""), "38 px"))
        self.assertTrue(component_pages.contradicts(("28", ""), "Double(Other.height)"))
        self.assertFalse(component_pages.contradicts(("56", ""), "56 px"))
        self.assertFalse(component_pages.contradicts(("Other.height", ""), "38 px"))
        self.assertFalse(component_pages.contradicts(None, "38 px"))

    def test_token_style_names_a_file_without_the_head_box(self):
        with tempfile.TemporaryDirectory() as holder:
            sources = Path(holder)
            folder = sources / "design-system" / "tokens"
            folder.mkdir(parents=True)
            rule = "// " + "─" * 63
            heavy = "// " + "═" * 63
            good = "\n".join([rule, "// MODULE: Demo", rule,
                              "// SPDX-License-Identifier: Apache-2.0", "//", "// Section Index:",
                              "// 1. DEMO", rule, "", heavy,
                              "// MARK: - 1. DEMO - The demo values", heavy,
                              "enum Demo { static let side: CGFloat = 12 }", ""])
            (folder / "good.swift").write_text(good)
            (folder / "bad.swift").write_text("enum Bad { static let side: CGFloat = 12 }\n")
            problems = component_pages.token_style_problems(sources)
            self.assertEqual(problems, ["token style bad.swift: head box with MODULE and SPDX lines is missing"])


class TreeRunTests(unittest.TestCase):
    """End to end checks on an invented tree."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        build_tree(self.root)

    def tearDown(self):
        self.tmp.cleanup()

    def page(self, rel: str) -> str:
        return (self.root / rel).read_text()

    def test_apply_then_check_clean_and_prose_stays(self):
        applied = run_cli(self.root, "--apply")
        self.assertEqual(applied.returncode, 0, applied.stdout + applied.stderr)
        checked = run_cli(self.root, "--check")
        self.assertEqual(checked.returncode, 0, checked.stdout)
        self.assertIn("issues 0", checked.stdout)

        widget = self.page(
            "app/native/sources/native-app/design-system/atoms/widget.md"
        )
        self.assertIn("Hand written line that must stay.", widget)
        self.assertIn("`tone` | `DemoWidget.Tone` | `.quiet`", widget)
        self.assertIn("The words on the widget.", widget)
        self.assertIn("`accentDemo` | `#112233` | The demo accent role.", widget)
        self.assertIn("`missingRole` | - | -", widget)
        self.assertIn("`captionDemo` | `fontSize 12, fontWeight 500`", widget)
        self.assertIn("`spacing9` | `9` | Nine points at actual size.", widget)
        self.assertIn("`DemoWidgetMetrics.badgeSide` | `12` | The badge side.", widget)
        self.assertIn("`DemoOtherMetrics.otherSide` | `20` | The other side.", widget)
        self.assertIn(
            "`upcomingDemo` | `TranscriberTheme.upcomingDemo` | The demo upcoming wash.",
            widget,
        )
        self.assertIn("caller.swift", widget)
        self.assertIn("Caller file", widget)
        self.assertIn("demo-screen.swift", widget)
        self.assertIn("Demo screen", widget)
        self.assertNotIn("no component page", widget)
        self.assertNotIn("ghostRole", widget)

        gadget = self.page(
            "app/native/sources/native-app/design-system/atoms/gadget.md"
        )
        self.assertIn("`heading` | `String` | - | - |", gadget)
        self.assertIn("`level` | `Int` | `3`", gadget)
        self.assertIn("No caller outside its own file.", gadget)

        chrome = self.page(
            "app/native/sources/native-app/design-system/molecules/chrome.md"
        )
        self.assertIn("also .demoChrome(...)", chrome)
        self.assertIn("through .demoChrome(...)", chrome)
        self.assertIn("Manifest note:", chrome)

        enum_box = self.page(
            "app/native/sources/native-app/design-system/atoms/enum-box.md"
        )
        self.assertIn("`Chrome` | `enum` | `boxed, bare`", enum_box)
        self.assertIn("`SetupMetrics` | `enum` | `height`", enum_box)

    def test_default_mode_is_check_and_writes_nothing(self):
        widget_path = self.root / (
            "app/native/sources/native-app/design-system/atoms/widget.md"
        )
        before = widget_path.read_text()
        result = run_cli(self.root)
        self.assertEqual(result.returncode, 1)
        self.assertEqual(widget_path.read_text(), before)
        self.assertIn("stale", result.stdout)

    def test_properties_drift_is_named(self):
        self.assertEqual(run_cli(self.root, "--apply").returncode, 0)
        swift = self.root / (
            "app/native/sources/native-app/design-system/atoms/widget.swift"
        )
        swift.write_text(swift.read_text().replace(".quiet", ".loud"))
        checked = run_cli(self.root, "--check")
        self.assertEqual(checked.returncode, 1)
        self.assertIn("widget.md properties", checked.stdout)

    def test_tokens_drift_is_named(self):
        self.assertEqual(run_cli(self.root, "--apply").returncode, 0)
        tokens_path = (
            self.root / "app/design-system/tokens/tokens.json"
        )
        data = json.loads(tokens_path.read_text())
        data["Metrics"]["spacing"]["spacing9"]["$value"] = 10
        tokens_path.write_text(json.dumps(data, indent=1))
        checked = run_cli(self.root, "--check")
        self.assertEqual(checked.returncode, 1)
        self.assertIn("widget.md tokens", checked.stdout)

    def test_where_used_drift_is_named(self):
        self.assertEqual(run_cli(self.root, "--apply").returncode, 0)
        extra = self.root / (
            "app/native/sources/native-app/design-system/atoms/second-caller.swift"
        )
        extra.write_text(
            "import SwiftUI\nstruct SecondCaller: View {\n"
            "    var body: some View { DemoWidget(title: \"New\") }\n"
            "}\n"
        )
        checked = run_cli(self.root, "--check")
        self.assertEqual(checked.returncode, 1)
        self.assertIn("widget.md where-used", checked.stdout)

    def test_folder_and_manifest_drift_are_named(self):
        self.assertEqual(run_cli(self.root, "--apply").returncode, 0)
        folder = self.root / (
            "app/native/sources/native-app/design-system/atoms/README.md"
        )
        folder.write_text(folder.read_text().replace("`widget.md`", "`gone.md`"))
        manifest = self.root / "app/design-system/README.md"
        manifest.write_text(manifest.read_text().replace("Widget", "Gone"))
        checked = run_cli(self.root, "--check")
        self.assertEqual(checked.returncode, 1)
        self.assertIn("atoms/README.md folder-list", checked.stdout)
        self.assertIn("app/design-system/README.md manifest-list", checked.stdout)

    def test_without_manifest_list_leaves_the_readme_alone(self):
        readme_path = self.root / "app/design-system/README.md"
        before = readme_path.read_text()
        applied = run_cli(self.root, "--apply", "--without-manifest-list")
        self.assertEqual(applied.returncode, 0, applied.stdout + applied.stderr)
        self.assertEqual(readme_path.read_text(), before)
        checked = run_cli(self.root, "--check", "--without-manifest-list")
        self.assertEqual(checked.returncode, 0, checked.stdout)
        self.assertIn("issues 0", checked.stdout)
        full = run_cli(self.root, "--check")
        self.assertEqual(full.returncode, 1)
        self.assertIn("manifest-list", full.stdout)

    def test_missing_catalog_leaves_role_names_only(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            build_tree(root, with_tokens=False)
            applied = run_cli(root, "--apply")
            self.assertEqual(applied.returncode, 0, applied.stdout + applied.stderr)
            widget = (
                root
                / "app/native/sources/native-app/design-system/atoms/widget.md"
            ).read_text()
            self.assertIn("`accentDemo` | - | -", widget)

    def test_dry_run_then_check_reads_code(self):
        out = self.root / "scratch-out"
        written = run_cli(self.root, "--dry-run", str(out))
        self.assertEqual(written.returncode, 0, written.stdout + written.stderr)
        self.assertTrue((out / "design-system/atoms/widget.md").is_file())
        self.assertTrue((out / "design-system/molecules/README.md").is_file())
        self.assertTrue((out / "manifest-list.md").is_file())

        checked = run_cli(self.root, "--check", "--pages-dir", str(out))
        self.assertEqual(checked.returncode, 0, checked.stdout)

        swift = self.root / (
            "app/native/sources/native-app/design-system/atoms/widget.swift"
        )
        swift.write_text(swift.read_text().replace(".quiet", ".loud"))
        drifted = run_cli(self.root, "--check", "--pages-dir", str(out))
        self.assertEqual(drifted.returncode, 1)
        self.assertIn("widget.md properties", drifted.stdout)


class OverviewGapsTests(unittest.TestCase):
    """A component picture stands in the index and on the contact sheet."""

    def test_missing_entries_are_named_and_then_filed_once(self) -> None:
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            shots = root / component_pages.COMPONENT_SHOTS
            (shots / "dark").mkdir(parents=True)
            (shots / "dark" / "demo-widget.png").write_bytes(b"png")
            index, sheet = shots / "index.md", shots / "contact-sheet.html"
            index.write_text("## Tier 1\n\n| 1 | a | A |\n\n## Tier 2\n\n| 2 | b | B |\n")
            sheet.write_text('<div class="sheet">\n</div>\n</body>\n')
            component = component_pages.Component(
                name="Demo widget", tier=1, swift_type="DemoWidget",
                file="design-system/atoms/demo-widget.swift", slug="demo-widget", gallery="demo-widget",
            )
            self.assertEqual(len(component_pages.overview_gaps(root, [component], False)), 2)
            self.assertNotIn("demo-widget", index.read_text())
            self.assertEqual(component_pages.overview_gaps(root, [component], True), [])
            first, second = index.read_text().split("## Tier 2")
            self.assertIn("| 3 | demo-widget | Demo widget |", first)
            self.assertNotIn("demo-widget", second)
            self.assertIn('src="dark/demo-widget.png"', sheet.read_text())
            self.assertEqual(component_pages.overview_gaps(root, [component], False), [])


class ReferenceGapsTests(unittest.TestCase):
    """Each part says what it is based on and what was made for this app."""

    def test_a_part_without_reference_rows_is_named_and_then_written(self) -> None:
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            component = component_pages.Component(
                name="Demo widget", tier=1, swift_type="DemoWidget",
                file="design-system/atoms/demo-widget.swift", slug="demo-widget", gallery="",
            )
            page = root / component_pages.SWIFT_SOURCES / "design-system/atoms/demo-widget.md"
            page.parent.mkdir(parents=True)
            page.write_text("| Code | x |\n| Follows | An old line |\n\nProse.\n")
            references = root / component_pages.DOCS_DIR / "references.json"
            references.parent.mkdir(parents=True)
            references.write_text("{}")
            self.assertIn("missing reference Demo widget", component_pages.reference_gaps(root, [component], False)[0])
            references.write_text(json.dumps({"Demo widget": {"basedOn": "A part", "madeForApp": "A reason."}}))
            self.assertIn("stale reference", component_pages.reference_gaps(root, [component], False)[0])
            self.assertEqual(component_pages.reference_gaps(root, [component], True), [])
            self.assertEqual(
                page.read_text(), "| Code | x |\n| Based on | A part |\n| Made for this app | A reason. |\n\nProse.\n")


if __name__ == "__main__":
    unittest.main()
