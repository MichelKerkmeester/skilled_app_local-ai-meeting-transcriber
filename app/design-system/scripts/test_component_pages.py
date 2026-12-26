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
            .help("\\(m.spacing9)")
    }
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
            "page": "components/widget/README.md",
            "gallery": "widget",
        },
        {
            "name": "Gadget",
            "tier": 1,
            "swiftType": "DemoGadget",
            "file": "design-system/atoms/gadget.swift",
            "page": "components/gadget/README.md",
            "gallery": "gadget",
        },
        {
            "name": "Enum box",
            "tier": 1,
            "swiftType": "DemoEnumBox",
            "file": "design-system/atoms/enum-box.swift",
            "page": "components/enum-box/README.md",
            "gallery": "enum-box",
        },
        {
            "name": "Chrome",
            "tier": 1,
            "swiftType": "DemoChrome",
            "file": "design-system/molecules/chrome.swift",
            "page": "components/chrome/README.md",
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
    (sources / "molecules/chrome.swift").write_text(CHROME_SWIFT)

    docs = root / "app/design-system"
    (docs / "tokens").mkdir(parents=True)
    (docs / "components.json").write_text(json.dumps(COMPONENTS, indent=1))
    if with_tokens:
        (docs / "tokens/tokens.json").write_text(json.dumps(TOKENS, indent=1))
    (docs / "README.md").write_text(list_with_wrong_block("manifest-list"))

    (sources / "atoms/widget.md").write_text(page_with_wrong_blocks("Widget"))
    (sources / "atoms/gadget.md").write_text(page_with_wrong_blocks("Gadget"))
    (sources / "atoms/enum-box.md").write_text(page_with_wrong_blocks("Enum box"))
    (sources / "molecules/chrome.md").write_text(page_with_wrong_blocks("Chrome"))
    (sources / "atoms/README.md").write_text(list_with_wrong_block("folder-list"))
    (sources / "molecules/README.md").write_text(list_with_wrong_block("folder-list"))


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
        self.assertIn(".'switch'", rendered)
        self.assertNotIn("``", rendered)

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
        self.assertIn("`spacing9` | `9`", widget)
        self.assertIn("caller.swift", widget)
        self.assertNotIn("ghostRole", widget)

        gadget = self.page(
            "app/native/sources/native-app/design-system/atoms/gadget.md"
        )
        self.assertIn("`heading` | `String` | - | - | init", gadget)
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


if __name__ == "__main__":
    unittest.main()
