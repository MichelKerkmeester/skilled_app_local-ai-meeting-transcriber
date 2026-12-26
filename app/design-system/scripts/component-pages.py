#!/usr/bin/env python3
# ───────────────────────────────────────────────────────────────
# MODULE: Component Pages
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
"""Write and check the generated fact blocks on component pages.

The script reads components.json, the Swift type of each component in its
file, the token catalog export and every Swift source for callers. It writes
five block kinds between marker comments. Hand written prose stands outside
the markers and survives every rewrite.

Block kinds and their markers:

    properties     <!-- component-pages:properties:start -->
    tokens         <!-- component-pages:tokens:start -->
    where-used     <!-- component-pages:where-used:start -->
    folder-list    <!-- component-pages:folder-list:start -->
    manifest-list  <!-- component-pages:manifest-list:start -->

Each start marker has a matching end marker with the same name. A page file
holds its blocks under the headings Properties, Tokens and Where it is used.

Usage:
    python3 component-pages.py [--root DIR] [--check] [--pages-dir DIR]
    python3 component-pages.py [--root DIR] --apply
    python3 component-pages.py [--root DIR] --dry-run DIR

Options:
    --root       Repository root. The default is three folders above this file.
    --components Path to components.json.
    --tokens     Path to the token catalog export. A missing file is allowed.
                 Roles then stand with their name only and no value.
    --sources    Root of the app Swift sources that callers are searched in.
    --check      Write nothing. Print one line per stale or missing block and
                 a final issues line. Exit status 1 when any block is stale.
    --apply      Rewrite the blocks in page files that already stand. A page
                 file that is missing is named and not created.
    --dry-run    Write fresh skeleton pages and folder lists under DIR.
    --pages-dir  With --check, read pages from DIR in the dry run layout.

The default mode is --check, so a plain run writes nothing.

Properties come from the caller facing initialisers of the type, from its
style factory or view modifier when one stands in the file, and from its
stored properties when neither exists. A private initialiser is skipped
when a caller facing one stands. Rows from several initialisers merge by
property name and the first row wins.

Token roles come from the component file. A role is a TranscriberTheme,
TranscriberPageGrid or TranscriberFluidLength member, a member of a local
Metrics type, or a member of a variable typed TranscriberMetrics. Values
come from the token catalog when the role stands in it.

Where used lists every other source file that names the type. A view
modifier function in the same file also counts when other files call it.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path, PurePosixPath

# ───────────────────────────────────────────────────────────────
# 1. CONSTANTS
# ───────────────────────────────────────────────────────────────

SWIFT_SOURCES = Path("app/native/sources/native-app")
DESIGN_SYSTEM = SWIFT_SOURCES / "design-system"
DOCS_DIR = Path("app/design-system")
BLOCK_KINDS = ("properties", "tokens", "where-used", "folder-list", "manifest-list")
NO_ARG_WRAPPERS = {
    "Environment",
    "State",
    "FocusState",
    "AppStorage",
    "SceneStorage",
    "Query",
    "ObservedObject",
    "StateObject",
    "FetchRequest",
    "TranscriberKeyboardFocus",
}
NOT_ROLES = {
    "zoom",
    "ArtworkTokens",
    "rem",
    "font",
    "textStyle",
    "controlSize",
    "menuLabelSymbol",
    "menuLabelGlyph",
    "symbolFont",
    "unscaledFont",
    "textSize",
    "nsWeight",
    "stepFactor",
    "factor",
    "increasesContrast",
    "fixed",
    "live",
}
SECTION_PRIORITY = {"Roles": 0, "Metrics": 1, "Motion": 1, "Primitives": 2}


def marker(kind: str, side: str) -> str:
    """Return one marker line for a block kind and side."""
    return f"<!-- component-pages:{kind}:{side} -->"


# ───────────────────────────────────────────────────────────────
# 2. SWIFTSOURCE SANITIZING
# ───────────────────────────────────────────────────────────────


def sanitize(text: str) -> str:
    """Blank comments and string literal parts while keeping the length.

    String interpolations keep their code. Newlines stay so offsets and line
    numbers still match the source text.
    """
    out = list(text)
    size = len(text)

    def blank(start: int, stop: int) -> None:
        for index in range(start, min(stop, size)):
            if out[index] != "\n":
                out[index] = " "

    # Frames are (kind, depth). The base frame is plain code. An
    # interpolation frame is code with a parenthesis depth that returns to
    # the string frame when the depth reaches zero.
    stack: list[tuple[str, int]] = [("code", 0)]
    index = 0
    while index < size:
        kind, depth = stack[-1]
        char = text[index]
        nxt = text[index + 1] if index + 1 < size else ""
        if kind == "line":
            if char == "\n":
                stack.pop()
            else:
                out[index] = " "
            index += 1
            continue
        if kind == "block":
            if char == "/" and nxt == "*":
                blank(index, index + 2)
                stack[-1] = ("block", depth + 1)
                index += 2
            elif char == "*" and nxt == "/":
                blank(index, index + 2)
                if depth <= 1:
                    stack.pop()
                else:
                    stack[-1] = ("block", depth - 1)
                index += 2
            else:
                if char != "\n":
                    out[index] = " "
                index += 1
            continue
        if kind in ("string", "multiline"):
            quote_end = '"""' if kind == "multiline" else '"'
            if kind == "string" and char == '"':
                out[index] = " "
                stack.pop()
                index += 1
            elif kind == "multiline" and text.startswith(quote_end, index):
                blank(index, index + 3)
                stack.pop()
                index += 3
            elif char == "\\" and nxt == "(":
                blank(index, index + 2)
                stack.append(("code", 1))
                index += 2
            elif char == "\\" and nxt:
                blank(index, index + 2)
                index += 2
            else:
                if char != "\n":
                    out[index] = " "
                index += 1
            continue
        # Code frame.
        if char == "/" and nxt == "/":
            blank(index, index + 2)
            stack.append(("line", 0))
            index += 2
        elif char == "/" and nxt == "*":
            blank(index, index + 2)
            stack.append(("block", 1))
            index += 2
        elif text.startswith('"""', index):
            blank(index, index + 3)
            stack.append(("multiline", 0))
            index += 3
        elif char == '"':
            out[index] = " "
            stack.append(("string", 0))
            index += 1
        elif depth > 0 and char == "(":
            stack[-1] = ("code", depth + 1)
            index += 1
        elif depth > 0 and char == ")":
            if depth == 1:
                out[index] = " "
                stack.pop()
            else:
                stack[-1] = ("code", depth - 1)
            index += 1
        else:
            index += 1
    return "".join(out)


def find_matching(text: str, open_index: int) -> int:
    """Return the index of the close for the open at open_index, or -1."""
    pairs = {"(": ")", "{": "}", "[": "]"}
    opening = text[open_index]
    closing = pairs[opening]
    depth = 0
    for index in range(open_index, len(text)):
        if text[index] == opening:
            depth += 1
        elif text[index] == closing:
            depth -= 1
            if depth == 0:
                return index
    return -1


def split_top_level(text: str) -> list[tuple[int, int]]:
    """Split offsets at commas that sit outside every bracket pair."""
    parts: list[tuple[int, int]] = []
    start = 0
    paren = bracket = brace = angle = 0
    index = 0
    while index < len(text):
        char = text[index]
        if char == "-" and index + 1 < len(text) and text[index + 1] == ">":
            index += 2
            continue
        if char == "(":
            paren += 1
        elif char == ")":
            paren -= 1
        elif char == "[":
            bracket += 1
        elif char == "]":
            bracket -= 1
        elif char == "{":
            brace += 1
        elif char == "}":
            brace -= 1
        elif char == "<" and angle == 0 and paren == bracket == brace == 0:
            before = text[:index].rstrip()
            after = text[index + 1] if index + 1 < len(text) else ""
            if before and (before[-1].isalnum() or before[-1] in "_>)]"):
                if after.isalpha() or after in "_[":
                    angle += 1
        elif char == ">" and angle > 0 and (index == 0 or text[index - 1] != "-"):
            angle -= 1
        elif char == "," and paren == bracket == brace == angle == 0:
            parts.append((start, index))
            start = index + 1
        index += 1
    parts.append((start, len(text)))
    return [(a, b) for a, b in parts if text[a:b].strip()]


def top_level_offset(text: str, needle: str) -> int:
    """Return the offset of the first top level needle, or -1."""
    paren = bracket = brace = angle = 0
    index = 0
    while index < len(text):
        char = text[index]
        if char == "-" and index + 1 < len(text) and text[index + 1] == ">":
            index += 2
            continue
        if char == "(":
            paren += 1
        elif char == ")":
            paren -= 1
        elif char == "[":
            bracket += 1
        elif char == "]":
            bracket -= 1
        elif char == "{":
            brace += 1
        elif char == "}":
            brace -= 1
        elif char == "<" and angle == 0 and paren == bracket == brace == 0:
            before = text[:index].rstrip()
            after = text[index + 1] if index + 1 < len(text) else ""
            if before and (before[-1].isalnum() or before[-1] in "_>)]"):
                if after.isalpha() or after in "_[":
                    angle += 1
        elif char == ">" and angle > 0 and (index == 0 or text[index - 1] != "-"):
            angle -= 1
        elif char == needle and paren == bracket == brace == angle == 0:
            if needle == "=" and (
                (index + 1 < len(text) and text[index + 1] == "=")
                or (index > 0 and text[index - 1] in "=<>!")
            ):
                index += 1
                continue
            return index
        index += 1
    return -1


def brace_depth_at(text: str, offset: int) -> int:
    """Count unclosed braces before an offset in sanitized text."""
    depth = 0
    for char in text[:offset]:
        if char == "{":
            depth += 1
        elif char == "}":
            depth -= 1
    return depth


def collapse(text: str) -> str:
    """Collapse every whitespace run to one space."""
    return re.sub(r"\s+", " ", text).strip()


def doc_meaning_before(original: str, offset: int) -> str:
    """Return the doc comment block that stands directly over an offset."""
    start = original.rfind("\n", 0, offset)
    lines = original[: start if start >= 0 else offset].splitlines()
    collected: list[str] = []
    for line in reversed(lines):
        stripped = line.strip()
        if stripped.startswith("///"):
            collected.append(stripped[3:].strip())
        elif stripped == "":
            break
        elif collected:
            break
        else:
            # Skip attribute lines that stand between the doc and the decl.
            if stripped.startswith("@"):
                continue
            break
    collected.reverse()
    return collapse(" ".join(collected))


# ───────────────────────────────────────────────────────────────
# 3. TOKEN CATALOG
# ───────────────────────────────────────────────────────────────


@dataclass
class CatalogEntry:
    """One catalog value and meaning for a role leaf name."""

    dotted: str
    value: str
    meaning: str
    priority: int


def format_scalar(value: object) -> str:
    """Format one catalog scalar for a table cell."""
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, float) and value.is_integer():
        return str(int(value))
    return str(value)


def format_catalog_value(node: object, by_dotted: dict[str, object], depth: int = 0) -> str:
    """Format a catalog node value, following one value reference."""
    if not isinstance(node, dict):
        return format_scalar(node)
    raw = node.get("$value")
    if raw is None and "value" in node:
        raw = node.get("value")
    if raw is not None:
        if isinstance(raw, str) and raw.startswith("{") and raw.endswith("}") and depth < 3:
            target = by_dotted.get(raw[1:-1])
            if target is not None:
                return format_catalog_value(target, by_dotted, depth + 1)
            return raw[1:-1]
        if isinstance(raw, dict):
            if "hex" in raw:
                text = str(raw["hex"])
                alpha = raw.get("alpha", 1)
                if isinstance(alpha, (int, float)) and alpha != 1:
                    text += f" at {format_scalar(alpha)}"
                return text
            if "value" in raw and "unit" in raw:
                return f"{format_scalar(raw['value'])} {raw['unit']}"
            return ", ".join(f"{key} {format_scalar(val)}" for key, val in raw.items())
        if isinstance(raw, list):
            kind = str(node.get("$type", "value"))
            return f"{kind}({', '.join(format_scalar(item) for item in raw)})"
        return format_scalar(raw)
    parts: list[str] = []
    for key, child in node.items():
        if key.startswith("$") or key in ("value", "meaning", "description", "name"):
            continue
        parts.append(f"{key} {format_catalog_value(child, by_dotted, depth + 1)}")
    return ", ".join(parts)


def catalog_meaning(node: object) -> str:
    """Return the meaning text of a catalog node, or an empty string."""
    if not isinstance(node, dict):
        return ""
    for key in ("$description", "meaning", "description"):
        value = node.get(key)
        if isinstance(value, str) and value.strip():
            return collapse(value)
    return ""


def load_catalog(path: Path | None) -> dict[str, list[CatalogEntry]]:
    """Index a token catalog by role leaf name.

    The nested export shape, a flat dotted shape and a token list shape all
    load. A missing file or an unreadable file gives an empty index.
    """
    index: dict[str, list[CatalogEntry]] = {}
    if path is None or not path.is_file():
        return index
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        return index

    def add(dotted: str, node: object, priority: int, by_dotted: dict[str, object]) -> None:
        leaf = dotted.rsplit(".", 1)[-1]
        if not leaf or leaf.startswith("$"):
            return
        value = format_catalog_value(node, by_dotted)
        if value:
            index.setdefault(leaf, []).append(
                CatalogEntry(dotted, value, catalog_meaning(node), priority)
            )

    if isinstance(data, dict) and any(
        isinstance(value, dict) and "value" in value for value in data.values()
    ) and not any(key in data for key in SECTION_PRIORITY):
        by_dotted: dict[str, object] = dict(data)
        for dotted, node in data.items():
            if isinstance(node, dict):
                add(dotted, node, 1, by_dotted)
        return index

    entries: list = []
    if isinstance(data, list):
        entries = data
    elif isinstance(data, dict):
        for key in ("tokens", "entries", "catalog"):
            if isinstance(data.get(key), list):
                entries = data[key]
                break
    if entries:
        by_dotted = {}
        for entry in entries:
            if isinstance(entry, dict) and isinstance(entry.get("name"), str):
                by_dotted[entry["name"]] = entry
        for dotted, node in by_dotted.items():
            add(dotted, node, 1, by_dotted)
        return index

    if not isinstance(data, dict):
        return index
    by_dotted_nested: dict[str, object] = {}

    def collect(node: object, dotted: str) -> None:
        if isinstance(node, dict):
            if dotted:
                by_dotted_nested[dotted] = node
            for key, child in node.items():
                if key.startswith("$"):
                    continue
                collect(child, f"{dotted}.{key}" if dotted else key)

    collect(data, "")

    def walk(node: object, dotted: str, priority: int) -> None:
        if not isinstance(node, dict):
            return
        if dotted and ("$value" in node or "value" in node):
            add(dotted, node, priority, by_dotted_nested)
            return
        if dotted:
            # Group nodes such as a type style carry sub values. Index the
            # group under its leaf name as well as each sub value.
            children = [key for key in node if not key.startswith("$")]
            if children and all(
                isinstance(node[key], dict) for key in children
            ):
                add(dotted, node, priority, by_dotted_nested)
        for key, child in node.items():
            if key.startswith("$"):
                continue
            child_priority = SECTION_PRIORITY.get(key, priority) if "." not in dotted else priority
            walk(child, f"{dotted}.{key}" if dotted else key, child_priority)

    for top, node in data.items():
        if top.startswith("$"):
            continue
        walk(node, top, SECTION_PRIORITY.get(top, 1))
    return index


def catalog_lookup(index: dict[str, list[CatalogEntry]], leaf: str) -> CatalogEntry | None:
    """Return the best catalog entry for a leaf, or None when unclear."""
    entries = index.get(leaf)
    if not entries:
        return None
    best_priority = min(entry.priority for entry in entries)
    best = [entry for entry in entries if entry.priority == best_priority]
    values = {(entry.value, entry.meaning) for entry in best}
    if len(values) > 1:
        return None
    return best[0]


# ───────────────────────────────────────────────────────────────
# 4. COMPONENT MODEL
# ───────────────────────────────────────────────────────────────


@dataclass
class Component:
    """One manifest component with its page slug."""

    name: str
    tier: int
    swift_type: str
    file: str
    slug: str
    gallery: str = ""
    note: str = ""

    @property
    def file_dir(self) -> str:
        """Return the manifest relative folder of the Swift file."""
        return str(PurePosixPath(self.file).parent)

    @property
    def file_name(self) -> str:
        """Return the Swift file base name."""
        return PurePosixPath(self.file).name

    def page_rel(self) -> str:
        """Return the new page path beside the Swift file, sources relative."""
        return f"{self.file_dir}/{self.slug}.md"


def component_slug(entry: dict) -> str:
    """Return the slug from the manifest page field, or from the name."""
    page = entry.get("page", "")
    if page:
        parent = PurePosixPath(page).parent.name
        if parent and parent != ".":
            return parent
    name = str(entry.get("name", "component")).lower()
    return re.sub(r"[^a-z0-9]+", "-", name).strip("-")


def load_components(path: Path) -> list[Component]:
    """Load the component list from components.json."""
    data = json.loads(path.read_text(encoding="utf-8"))
    components: list[Component] = []
    for entry in data.get("components", []):
        components.append(
            Component(
                name=str(entry.get("name", "")),
                tier=int(entry.get("tier", 1)),
                swift_type=str(entry.get("swiftType", "")),
                file=str(entry.get("file", "")),
                slug=component_slug(entry),
                gallery=str(entry.get("gallery", "")),
                note=str(entry.get("note", "")),
            )
        )
    return components


# ───────────────────────────────────────────────────────────────
# 5. SWIFT TYPE READING
# ───────────────────────────────────────────────────────────────


@dataclass
class PropertyRow:
    """One property row for the generated table."""

    name: str
    prop_type: str
    default: str
    meaning: str
    set_by: str


@dataclass
class Facade:
    """One factory or modifier function that sets a type."""

    func_name: str
    kind: str
    rows: list[PropertyRow] = field(default_factory=list)


@dataclass
class TypeInfo:
    """What the script reads from one Swift type in one file."""

    kind: str = ""
    rows: list[PropertyRow] = field(default_factory=list)
    modifier_facades: list[Facade] = field(default_factory=list)
    style_facades: list[Facade] = field(default_factory=list)

    def accessor_names(self) -> list[tuple[str, bool]]:
        """List names that reach this type without naming it.

        Each item is a name and a flag for a following parenthesis.
        """
        names: list[tuple[str, bool]] = []
        for facade in self.modifier_facades:
            names.append((facade.func_name, True))
        for facade in self.style_facades:
            names.append((facade.func_name, facade.kind != "accessor"))
        return names


def strip_param_attributes(left: str) -> str:
    """Remove leading parameter attributes from a sanitized label part."""
    text = left.strip()
    while text.startswith("@"):
        match = re.match(r"@\w+(?:\([^()]*\))?\s+", text)
        if not match:
            break
        text = text[match.end():]
    return text.strip()


def parse_params(
    clean: str,
    original: str,
    base_offset: int,
    set_by: str,
) -> list[PropertyRow]:
    """Parse one parameter list span into property rows.

    Offsets in clean and original match because sanitizing keeps length.
    """
    rows: list[PropertyRow] = []
    for start, stop in split_top_level(clean):
        chunk_clean = clean[start:stop]
        chunk_original = original[start:stop]
        colon = top_level_offset(chunk_clean, ":")
        if colon < 0:
            continue
        left = strip_param_attributes(chunk_clean[:colon])
        words = left.split()
        if not words:
            continue
        if len(words) >= 2:
            external, internal = words[-2], words[-1]
        else:
            external = internal = words[-1]
        name = external if external != "_" else internal
        rest_clean = chunk_clean[colon + 1:]
        rest_original = chunk_original[colon + 1:]
        equals = top_level_offset(rest_clean, "=")
        if equals >= 0:
            type_text = collapse(rest_original[:equals])
            default = collapse(rest_original[equals + 1:]) or "-"
        else:
            type_text = collapse(rest_original)
            default = "-"
        type_text = re.sub(r"^(@\w+(?:\([^()]*\))?\s+)+", "", type_text)
        meaning = doc_meaning_before(original, base_offset + start)
        rows.append(PropertyRow(name, type_text or "-", default, meaning, set_by))
    return rows


def find_type_bodies(clean: str, type_name: str) -> list[tuple[int, int, int, str]]:
    """Find declaration bodies of a type. Returns open, close, start, kind."""
    bodies: list[tuple[int, int, int, str]] = []
    decl_re = re.compile(
        r"\b(struct|class|enum|actor)\s+" + re.escape(type_name) + r"\b"
    )
    for match in decl_re.finditer(clean):
        brace = clean.find("{", match.end())
        if brace < 0:
            continue
        close = find_matching(clean, brace)
        if close > brace:
            bodies.append((brace, close, match.start(), match.group(1)))
    return bodies


def find_extension_bodies(
    clean: str, type_name: str
) -> list[tuple[int, int, int, str]]:
    """Find extension bodies for a type, direct and facade forms."""
    bodies: list[tuple[int, int, int, str]] = []
    direct_re = re.compile(r"\bextension\s+" + re.escape(type_name) + r"\b[^{]*\{")
    for match in direct_re.finditer(clean):
        brace = match.end() - 1
        close = find_matching(clean, brace)
        if close > brace:
            bodies.append((brace, close, match.start(), "type"))
    facade_re = re.compile(
        r"\bextension\s+(\w+)\s+where\s+Self\s*==\s*"
        + re.escape(type_name)
        + r"\b[^{]*\{"
    )
    for match in facade_re.finditer(clean):
        brace = match.end() - 1
        close = find_matching(clean, brace)
        if close > brace:
            bodies.append((brace, close, match.start(), f"facade:{match.group(1)}"))
    return bodies


def find_view_modifier_facades(
    clean: str, original: str, type_name: str
) -> list[Facade]:
    """Find view extension functions that apply this type as a modifier."""
    facades: list[Facade] = []
    for match in re.finditer(r"\bextension\s+View\b[^{]*\{", clean):
        brace = match.end() - 1
        close = find_matching(clean, brace)
        if close < 0:
            continue
        body_clean = clean[brace + 1:close]
        body_original = original[brace + 1:close]
        for func in re.finditer(r"\bfunc\s+(\w+)\s*\(", body_clean):
            open_paren = brace + 1 + func.end() - 1
            close_paren = find_matching(clean, open_paren)
            if close_paren < 0:
                continue
            func_brace = clean.find("{", close_paren)
            if func_brace < 0 or func_brace > close:
                continue
            func_close = find_matching(clean, func_brace)
            if func_close < 0:
                continue
            func_body = clean[func_brace:func_close]
            if re.search(r"\bmodifier\s*\(\s*" + re.escape(type_name) + r"\b", func_body):
                rows = parse_params(
                    clean[open_paren + 1:close_paren],
                    original[open_paren + 1:close_paren],
                    open_paren + 1,
                    f"modifier .{func.group(1)}(...)",
                )
                facades.append(Facade(func.group(1), "modifier", rows))
    return facades


def find_style_facades(
    clean: str,
    original: str,
    type_name: str,
    extension_bodies: list[tuple[int, int, int, str]],
) -> list[Facade]:
    """Find static factory functions and vars that return this type."""
    facades: list[Facade] = []
    for open_brace, close_brace, _start, kind in extension_bodies:
        if not kind.startswith("facade:"):
            continue
        body_clean = clean[open_brace + 1:close_brace]
        var_re = (
            r"\bstatic\s+var\s+(\w+)\s*:\s*"
            + re.escape(type_name)
            + r"\b"
        )
        for var_match in re.finditer(var_re, body_clean):
            facades.append(Facade(var_match.group(1), "accessor", []))
        for func in re.finditer(r"\b(?:static\s+)?func\s+(\w+)\s*\(", body_clean):
            open_paren = open_brace + 1 + func.end() - 1
            close_paren = find_matching(clean, open_paren)
            if close_paren < 0 or close_paren > close_brace:
                continue
            tail = clean[close_paren + 1:close_brace]
            arrow = tail.find("->")
            brace = tail.find("{")
            segment = tail[: brace if brace >= 0 else len(tail)]
            if arrow < 0 or type_name not in segment:
                continue
            rows = parse_params(
                clean[open_paren + 1:close_paren],
                original[open_paren + 1:close_paren],
                open_paren + 1,
                f"factory .{func.group(1)}(...)",
            )
            facades.append(Facade(func.group(1), "factory", rows))
    return facades


def find_inits(
    clean: str,
    original: str,
    open_brace: int,
    close_brace: int,
    set_by: str,
) -> list[tuple[list[PropertyRow], bool]]:
    """Find direct initialisers in one body. Each returns rows and privacy."""
    found: list[tuple[list[PropertyRow], bool]] = []
    body_clean = clean[open_brace + 1:close_brace]
    for match in re.finditer(r"\binit\s*(?:<[^>]*>)?\s*(?:\?\s*)?\(", body_clean):
        absolute = open_brace + 1 + match.start()
        if brace_depth_at(body_clean, match.start()) != 0:
            continue
        open_paren = open_brace + 1 + match.end() - 1
        close_paren = find_matching(clean, open_paren)
        if close_paren < 0 or close_paren > close_brace:
            continue
        line_start = clean.rfind("\n", 0, absolute)
        prefix = clean[line_start + 1:absolute]
        is_private = bool(re.search(r"\b(private|fileprivate)\b", prefix))
        rows = parse_params(
            clean[open_paren + 1:close_paren],
            original[open_paren + 1:close_paren],
            open_paren + 1,
            set_by + " (private)" if is_private else set_by,
        )
        found.append((rows, is_private))
    return found


STORED_RE = re.compile(
    r"(?m)^[ \t]*"
    r"(?P<attrs>(?:@\w+(?:\([^()]*\))?[ \t]*)+)?"
    r"(?P<mods>(?:(?:private|fileprivate|internal|public|open|final|static|class|lazy|weak|unowned)\s+)*)"
    r"(?P<kind>let|var)\s+(?P<name>[A-Za-z_]\w*)\s*"
    r"(?::\s*(?P<type>[^=\n\{]+?))?\s*(?P<tail>=|\{|$)"
)


def infer_type(name: str, default: str) -> str:
    """Infer a plain type from a literal default when the decl omits it."""
    if default in ("true", "false"):
        return "Bool"
    if default.startswith('"'):
        return "String"
    if default.startswith("{") and name.startswith("on"):
        return "() -> Void"
    return "-"


def find_stored(
    clean: str, original: str, open_brace: int, close_brace: int
) -> list[tuple[PropertyRow, bool]]:
    """Find stored properties at the top level of a type body."""
    body_clean = clean[open_brace + 1:close_brace]
    body_original = original[open_brace + 1:close_brace]
    found: list[tuple[PropertyRow, bool]] = []
    for match in STORED_RE.finditer(body_clean):
        if brace_depth_at(body_clean, match.start()) != 0:
            continue
        mods = match.group("mods") or ""
        if "static" in mods.split() or "class" in mods.split():
            continue
        if match.group("tail") == "{":
            continue
        tail_index = match.end("tail")
        if match.group("tail") != "=":
            following = body_clean[tail_index:tail_index + 40]
            if following.lstrip().startswith("{"):
                continue
        attrs = match.group("attrs") or ""
        wrapper_names = re.findall(r"@(\w+)", attrs)
        if any(name in NO_ARG_WRAPPERS for name in wrapper_names):
            continue
        name = match.group("name")
        type_text = collapse(match.group("type") or "")
        default = "-"
        if match.group("tail") == "=":
            line_end = body_clean.find("\n", match.end("tail"))
            stop = line_end if line_end >= 0 else len(body_clean)
            default = collapse(body_original[match.end("tail"):stop]) or "-"
        if "Binding" in wrapper_names and type_text and not type_text.startswith("Binding"):
            type_text = f"Binding<{type_text}>"
        if not type_text:
            type_text = infer_type(name, default)
        meaning = doc_meaning_before(original, open_brace + 1 + match.start())
        is_private = "private" in mods.split() or "fileprivate" in mods.split()
        found.append(
            (PropertyRow(name, type_text, default, meaning, "stored property"), is_private)
        )
    return found


def enum_fallback_rows(
    clean: str, original: str, open_brace: int, close_brace: int, type_name: str, kind: str
) -> list[PropertyRow]:
    """Build rows for an enum type from its nested enums or its name."""
    body_clean = clean[open_brace + 1:close_brace]
    rows: list[PropertyRow] = []
    for match in re.finditer(r"\benum\s+(\w+)\b[^{]*\{", body_clean):
        if brace_depth_at(body_clean, match.start()) != 0:
            continue
        brace = open_brace + 1 + match.end() - 1
        close = find_matching(clean, brace)
        if close < 0:
            continue
        inner = clean[brace + 1:close]
        cases: list[str] = []
        for case_match in re.finditer(r"(?m)^[ \t]*case\s+([^\n{(]+)", inner):
            if brace_depth_at(inner, case_match.start()) != 0:
                continue
            for piece in case_match.group(1).split(","):
                case_name = piece.strip().strip("`")
                if re.fullmatch(r"[A-Za-z_]\w*", case_name):
                    cases.append(case_name)
        if not cases:
            # A namespace enum carries constants in place of cases.
            cases = [
                name
                for name in re.findall(r"\bstatic\s+(?:let|var)\s+(\w+)", inner)
            ]
        meaning = doc_meaning_before(original, open_brace + 1 + match.start())
        rows.append(
            PropertyRow(
                match.group(1),
                "enum",
                ", ".join(cases) if cases else "-",
                meaning,
                "nested enum",
            )
        )
    if rows:
        return rows
    base = re.sub(r"<.*>", "", type_name)
    return [PropertyRow(base, kind or "enum", "-", "", "type name")]


def dedupe_rows(groups: list[list[PropertyRow]]) -> list[PropertyRow]:
    """Merge row groups by property name. The first row for a name wins."""
    merged: dict[str, PropertyRow] = {}
    order: list[str] = []
    for group in groups:
        for row in group:
            if row.name not in merged:
                merged[row.name] = row
                order.append(row.name)
    return [merged[name] for name in order]


def read_type(clean: str, original: str, type_name: str) -> TypeInfo:
    """Read the properties of one type from its file text."""
    info = TypeInfo()
    bodies = find_type_bodies(clean, type_name)
    if not bodies:
        return info
    open_brace, close_brace, _start, kind = bodies[0]
    info.kind = kind
    extensions = find_extension_bodies(clean, type_name)

    type_inits = find_inits(clean, original, open_brace, close_brace, "init")
    ext_inits: list[tuple[list[PropertyRow], bool]] = []
    for ext_open, ext_close, _s, ext_kind in extensions:
        if ext_kind == "type":
            ext_inits.extend(
                find_inits(clean, original, ext_open, ext_close, "extension init")
            )

    all_inits = type_inits + ext_inits
    usable = [rows for rows, is_private in all_inits if not is_private]
    private_groups = [rows for rows, is_private in all_inits if is_private]

    stored_all = find_stored(clean, original, open_brace, close_brace)
    stored = [row for row, is_private in stored_all if not is_private]

    modifier_facades = find_view_modifier_facades(clean, original, type_name)
    style_facades = find_style_facades(clean, original, type_name, extensions)
    info.modifier_facades = modifier_facades
    info.style_facades = style_facades
    all_facades = modifier_facades + style_facades

    if usable:
        info.rows = dedupe_rows(usable)
        # Stored slots that no initialiser names still belong to the page.
        # An initialiser row wins when both name the same property.
        present = {row.name for row in info.rows}
        info.rows.extend(row for row in stored if row.name not in present)
    elif stored:
        info.rows = stored
    elif all_facades:
        info.rows = dedupe_rows([facade.rows for facade in all_facades])
    elif private_groups:
        info.rows = dedupe_rows(private_groups)
    elif stored_all:
        info.rows = [row for row, _p in stored_all]
    else:
        # An enum type and a struct with only nested enums both read from
        # their nested enums. A type with neither names itself.
        info.rows = enum_fallback_rows(clean, original, open_brace, close_brace, type_name, kind)

    # Name a facade beside each row it also sets, so a style or modifier
    # property carries the way callers name it.
    by_name: dict[str, list[str]] = {}
    for facade in all_facades:
        for row in facade.rows:
            by_name.setdefault(row.name, []).append(facade.func_name)
    for row in info.rows:
        names = by_name.get(row.name)
        if names and not any(name in row.set_by for name in names):
            row.set_by += ", also ." + names[0] + "(...)"

    # A bare nested type name reads clearer with its owner in front of it.
    body_clean = clean[open_brace + 1:close_brace]
    nested = set(
        re.findall(
            r"\b(?:enum|struct|class|typealias)\s+([A-Za-z_]\w*)", body_clean
        )
    )
    base_name = re.sub(r"<.*>", "", type_name)
    for row in info.rows:
        match = re.fullmatch(r"([A-Za-z_]\w*)(\??)", row.prop_type)
        if match and match.group(1) in nested and match.group(1) != base_name:
            row.prop_type = f"{base_name}.{match.group(1)}{match.group(2)}"

    return info


# ───────────────────────────────────────────────────────────────
# 6. ROLES AND CALLERS
# ───────────────────────────────────────────────────────────────


def find_roles(clean: str) -> list[tuple[str, str]]:
    """Find token roles in sanitized file text, in first use order."""
    metric_vars = set(
        re.findall(r"([A-Za-z_]\w*)\s*:\s*TranscriberMetrics\b", clean)
    )
    patterns: list[tuple[re.Pattern, int, int]] = [
        (re.compile(r"\bTranscriberTheme\.([A-Za-z_]\w*)"), 1, 1),
        (re.compile(r"\bTranscriberPageGrid\.([A-Za-z_]\w*)"), 2, 1),
        (re.compile(r"\bTranscriberFluidLength\.([A-Za-z_]\w*)"), 3, 1),
        (re.compile(r"\b([A-Za-z_]\w*Metrics)\.([A-Za-z_]\w*)"), 4, 2),
    ]
    if metric_vars:
        var_pattern = r"\b(" + "|".join(re.escape(v) for v in sorted(metric_vars)) + r")\.([A-Za-z_]\w*)"
        patterns.append((re.compile(var_pattern), 1, 2))
    found: list[tuple[int, str, str]] = []
    seen: set[str] = set()
    for pattern, _order, leaf_group in patterns:
        for match in pattern.finditer(clean):
            leaf = match.group(leaf_group)
            if leaf in NOT_ROLES:
                continue
            if leaf_group == 2 and pattern is patterns[3]:
                owner = match.group(1)
                if owner == "TranscriberMetrics":
                    continue
                display = f"{owner}.{leaf}"
            else:
                display = leaf
            if display in seen:
                continue
            seen.add(display)
            found.append((match.start(), display, leaf))
    found.sort(key=lambda item: item[0])
    return [(display, leaf) for _pos, display, leaf in found]


@dataclass
class SourceFile:
    """One Swift source file with its sanitized text."""

    rel: str
    clean: str


def is_type_use(clean: str, type_name: str) -> int:
    """Count word uses of a type name in sanitized text."""
    return len(re.findall(r"\b" + re.escape(type_name) + r"\b", clean))


def accessor_label(name: str, needs_paren: bool) -> str:
    """Return the display form of one accessor name."""
    return f".{name}(...)" if needs_paren else f".{name}"


def caller_entries(
    component: Component,
    sources: list[SourceFile],
    file_components: dict[str, list[Component]],
    source_prefix: str,
    accessors: list[tuple[str, bool]],
) -> list[str]:
    """Build where used lines for one component."""
    lines: list[str] = []
    own_rel = component.file
    for source in sources:
        if source.rel == own_rel:
            continue
        direct = is_type_use(source.clean, component.swift_type)
        via = 0
        via_label = ""
        for func_name, needs_paren in accessors:
            suffix = r"\s*\(" if needs_paren else r"\b"
            count = len(
                re.findall(r"\b" + re.escape(func_name) + suffix, source.clean)
            )
            if count:
                via += count
                via_label = accessor_label(func_name, needs_paren)
        if not direct and not via:
            continue
        where = f"{source_prefix}{source.rel}" if source_prefix else source.rel
        hosts = file_components.get(source.rel, [])
        mentions = direct + via
        noun = "mention" if mentions == 1 else "mentions"
        if hosts:
            names = ", ".join(host.name for host in hosts)
            pages = ", ".join(host.page_rel() for host in hosts)
            detail = f"{names} ({pages})"
        else:
            detail = "no component page"
        if via and not direct:
            detail += f", through {via_label}"
        lines.append(f"- `{where}`: {detail}, {mentions} {noun}.")
    if not lines:
        lines.append("- No caller outside its own file.")
        if accessors:
            labels = ", ".join(
                f"`{accessor_label(name, needs_paren)}`"
                for name, needs_paren in accessors
            )
            lines.append(f"- Set through {labels} in its own file.")
    if component.note:
        lines.append(f"- Manifest note: {component.note}")
    return lines


# ───────────────────────────────────────────────────────────────
# 7. BLOCK RENDERING
# ───────────────────────────────────────────────────────────────


def escape_cell(text: str) -> str:
    """Escape table cell text and collapse whitespace."""
    return collapse(text).replace("|", "\\|")


def code_cell(text: str) -> str:
    """Wrap cell text in backticks, with inner backticks as quotes."""
    return "`" + escape_cell(text).replace("`", "'") + "`"


def render_properties(rows: list[PropertyRow]) -> str:
    """Render the properties table."""
    lines = [
        "| Property | Type | Default | Meaning | Set by |",
        "|---|---|---|---|---|",
    ]
    for row in rows:
        meaning = escape_cell(row.meaning) if row.meaning else "-"
        default_cell = code_cell(row.default) if row.default and row.default != "-" else "-"
        lines.append(
            f"| {code_cell(row.name)} | {code_cell(row.prop_type)} | "
            f"{default_cell} | {meaning} | {escape_cell(row.set_by)} |"
        )
    return "\n".join(lines)


def render_tokens(roles: list[tuple[str, str]], catalog: dict) -> str:
    """Render the token role table through the catalog."""
    if not roles:
        return "No token roles were found in the component file."
    lines = [
        "| Role | Value | Meaning |",
        "|---|---|---|",
    ]
    for display, leaf in roles:
        entry = catalog_lookup(catalog, leaf)
        if entry is None:
            lines.append(f"| {code_cell(display)} | - | - |")
        else:
            meaning = escape_cell(entry.meaning) if entry.meaning else "-"
            lines.append(
                f"| {code_cell(display)} | {code_cell(entry.value)} | {meaning} |"
            )
    return "\n".join(lines)


def render_folder_list(folder: str, components: list[Component]) -> str:
    """Render one folder list for a tier folder."""
    members = [c for c in components if c.file_dir == folder]
    if not members:
        return "No manifest components stand in this folder."
    lines = []
    for comp in members:
        lines.append(
            f"- [`{comp.slug}.md`]({comp.slug}.md): {comp.name} "
            f"(`{comp.swift_type}`) in `{comp.file_name}`."
        )
    return "\n".join(lines)


def render_manifest_list(components: list[Component], docs_prefix: str) -> str:
    """Render the manifest list for the design system README."""
    groups: list[str] = []
    folders: list[str] = []
    for comp in components:
        if comp.file_dir not in folders:
            folders.append(comp.file_dir)
    for folder in folders:
        members = [c for c in components if c.file_dir == folder]
        tier = PurePosixPath(folder).name
        lines = [f"### {tier}", ""]
        for comp in members:
            target = PurePosixPath(docs_prefix) / comp.page_rel()
            lines.append(
                f"- [{comp.name}]({target}) (`{comp.swift_type}`)"
            )
        groups.append("\n".join(lines))
    return "\n\n".join(groups)


def component_blocks(
    component: Component,
    swift_texts: dict[str, tuple[str, str]],
    sources: list[SourceFile],
    file_components: dict[str, list[Component]],
    catalog: dict,
    source_prefix: str,
) -> dict[str, str]:
    """Build the three page blocks for one component."""
    clean, original = swift_texts.get(component.file, ("", ""))
    info = read_type(clean, original, component.swift_type) if clean else TypeInfo()
    roles = find_roles(clean) if clean else []
    accessors = info.accessor_names()
    return {
        "properties": render_properties(info.rows),
        "tokens": render_tokens(roles, catalog),
        "where-used": "\n".join(
            caller_entries(
                component, sources, file_components, source_prefix, accessors
            )
        ),
    }


# ───────────────────────────────────────────────────────────────
# 8. MARKER SPLICING
# ───────────────────────────────────────────────────────────────


def extract_block(text: str, kind: str) -> str | None:
    """Return the block body between markers, or None when absent."""
    lines = text.splitlines()
    start = end = None
    for index, line in enumerate(lines):
        if line.strip() == marker(kind, "start"):
            start = index
        elif line.strip() == marker(kind, "end") and start is not None:
            end = index
            break
    if start is None or end is None:
        return None
    return "\n".join(lines[start + 1:end]).strip("\n")


def splice_blocks(text: str, blocks: dict[str, str]) -> tuple[str, list[str]]:
    """Replace block bodies in text. Missing blocks append at the end.

    Returns the new text and the kinds that were appended.
    """
    appended: list[str] = []
    result = text
    for kind in BLOCK_KINDS:
        if kind not in blocks:
            continue
        body = blocks[kind].strip("\n")
        lines = result.splitlines()
        start = end = None
        for index, line in enumerate(lines):
            if line.strip() == marker(kind, "start"):
                start = index
            elif line.strip() == marker(kind, "end") and start is not None:
                end = index
                break
        if start is not None and end is not None:
            new_lines = lines[:start + 1] + body.splitlines() + lines[end:]
            result = "\n".join(new_lines) + ("\n" if result.endswith("\n") else "")
        elif start is not None or end is not None:
            raise ValueError(f"Unclosed marker for block {kind}")
        else:
            appended.append(kind)
            addition = f"\n{marker(kind, 'start')}\n{body}\n{marker(kind, 'end')}\n"
            result = result.rstrip("\n") + "\n" + addition
    return result, appended


def block_section(kind: str, body: str) -> str:
    """Wrap one block body in its markers."""
    return f"{marker(kind, 'start')}\n{body}\n{marker(kind, 'end')}"


# ───────────────────────────────────────────────────────────────
# 9. TARGETS AND MODES
# ───────────────────────────────────────────────────────────────


@dataclass
class Target:
    """One file that holds generated blocks."""

    display: str
    path: Path
    blocks: dict[str, str]


def swift_texts(sources_root: Path) -> dict[str, tuple[str, str]]:
    """Read every Swift source once. Keys are sources relative paths."""
    texts: dict[str, tuple[str, str]] = {}
    for path in sorted(sources_root.rglob("*.swift")):
        rel = path.relative_to(sources_root).as_posix()
        try:
            original = path.read_text(encoding="utf-8", errors="replace")
        except OSError:
            continue
        texts[rel] = (sanitize(original), original)
    return texts


def build_targets(
    root: Path,
    components: list[Component],
    catalog: dict,
    pages_dir: Path | None,
    sources_root: Path,
) -> list[Target]:
    """Build every target file and its blocks for one layout."""
    texts = swift_texts(sources_root)
    sources = [
        SourceFile(rel, clean) for rel, (clean, _orig) in sorted(texts.items())
    ]
    file_components: dict[str, list[Component]] = {}
    for comp in components:
        file_components.setdefault(comp.file, []).append(comp)
    try:
        source_prefix = sources_root.relative_to(root).as_posix() + "/"
    except ValueError:
        source_prefix = ""

    targets: list[Target] = []
    for comp in components:
        blocks = component_blocks(
            comp, texts, sources, file_components, catalog, source_prefix
        )
        if pages_dir is not None:
            path = pages_dir / comp.page_rel()
            display = path.relative_to(pages_dir).as_posix() if path.is_relative_to(pages_dir) else str(path)
        else:
            path = root / SWIFT_SOURCES / comp.page_rel()
            display = f"{SWIFT_SOURCES.as_posix()}/{comp.page_rel()}"
        targets.append(Target(display, path, blocks))

    folders: list[str] = []
    for comp in components:
        if comp.file_dir not in folders:
            folders.append(comp.file_dir)
    for folder in folders:
        blocks = {"folder-list": render_folder_list(folder, components)}
        if pages_dir is not None:
            path = pages_dir / folder / "README.md"
            display = path.relative_to(pages_dir).as_posix()
        else:
            path = root / SWIFT_SOURCES / folder / "README.md"
            display = f"{SWIFT_SOURCES.as_posix()}/{folder}/README.md"
        targets.append(Target(display, path, blocks))

    if pages_dir is not None:
        manifest_path = pages_dir / "manifest-list.md"
        manifest_display = "manifest-list.md"
        docs_prefix = SWIFT_SOURCES.as_posix()
    else:
        manifest_path = root / DOCS_DIR / "README.md"
        manifest_display = f"{DOCS_DIR.as_posix()}/README.md"
        docs_prefix = "../" + SWIFT_SOURCES.as_posix()
    targets.append(
        Target(
            manifest_display,
            manifest_path,
            {"manifest-list": render_manifest_list(components, docs_prefix)},
        )
    )
    return targets


def skeleton_page(component: Component, blocks: dict[str, str]) -> str:
    """Build a fresh page with hand prose slots around the blocks."""
    parts = [
        f"# {component.name}",
        "",
        f"`{component.swift_type}` in `{component.file}`. Tier {component.tier}.",
        "",
        "## Properties",
        "",
        block_section("properties", blocks["properties"]),
        "",
        "## Tokens",
        "",
        block_section("tokens", blocks["tokens"]),
        "",
        "## Where it is used",
        "",
        block_section("where-used", blocks["where-used"]),
        "",
        f"Swift: `{component.swift_type}` in `{component.file}`.",
        "",
    ]
    return "\n".join(parts)


def run_check(targets: list[Target]) -> int:
    """Report stale or missing blocks. Returns the exit status."""
    issues = 0
    for target in targets:
        if not target.path.is_file():
            print(f"missing {target.display}")
            issues += 1
            continue
        text = target.path.read_text(encoding="utf-8", errors="replace")
        for kind, body in target.blocks.items():
            existing = extract_block(text, kind)
            if existing is None:
                print(f"missing markers {target.display} {kind}")
                issues += 1
            elif existing.strip() != body.strip():
                print(f"stale {target.display} {kind}")
                issues += 1
    print(f"issues {issues}")
    return 1 if issues else 0


def run_apply(targets: list[Target]) -> int:
    """Rewrite blocks in existing files. Names missing files."""
    issues = 0
    updated = 0
    for target in targets:
        if not target.path.is_file():
            print(f"missing {target.display}")
            issues += 1
            continue
        text = target.path.read_text(encoding="utf-8", errors="replace")
        try:
            new_text, _appended = splice_blocks(text, target.blocks)
        except ValueError as error:
            print(f"stale {target.display} {error}")
            issues += 1
            continue
        if new_text != text:
            target.path.write_text(new_text, encoding="utf-8")
            updated += 1
    print(f"updated {updated} files")
    if issues:
        print(f"issues {issues}")
    return 1 if issues else 0


def run_dry_run(
    targets: list[Target], components: list[Component], out_dir: Path
) -> int:
    """Write skeleton pages, folder lists and the manifest fragment."""
    count = 0
    target_by_path = {str(t.path): t for t in targets}
    for comp in components:
        page_path = out_dir / comp.page_rel()
        target = target_by_path.get(str(page_path))
        if target is None:
            continue
        page_path.parent.mkdir(parents=True, exist_ok=True)
        page_path.write_text(skeleton_page(comp, target.blocks), encoding="utf-8")
        count += 1
    folders: list[str] = []
    for comp in components:
        if comp.file_dir not in folders:
            folders.append(comp.file_dir)
    for folder in folders:
        path = out_dir / folder / "README.md"
        target = target_by_path.get(str(path))
        if target is None:
            continue
        path.parent.mkdir(parents=True, exist_ok=True)
        tier = PurePosixPath(folder).name
        text = (
            f"# {tier} components\n\n"
            + block_section("folder-list", target.blocks["folder-list"])
            + "\n"
        )
        path.write_text(text, encoding="utf-8")
        count += 1
    manifest = target_by_path.get(str(out_dir / "manifest-list.md"))
    if manifest is not None:
        text = block_section("manifest-list", manifest.blocks["manifest-list"]) + "\n"
        (out_dir / "manifest-list.md").write_text(text, encoding="utf-8")
        count += 1
    print(f"wrote {count} files to {out_dir}")
    return 0


# ───────────────────────────────────────────────────────────────
# 10. ENTRY POINT
# ───────────────────────────────────────────────────────────────


def resolve(value: str | None, default: Path) -> Path:
    """Resolve an option path against the current directory."""
    return Path(value).resolve() if value else default


def main(argv: list[str] | None = None) -> int:
    """Run the generator in check, apply or dry run mode."""
    parser = argparse.ArgumentParser(
        description="Write and check component page fact blocks."
    )
    parser.add_argument("--root", default=None, help="Repository root")
    parser.add_argument("--components", default=None, help="Path to components.json")
    parser.add_argument("--tokens", default=None, help="Path to the token catalog export")
    parser.add_argument("--sources", default=None, help="Root of the app Swift sources")
    parser.add_argument("--check", action="store_true", help="Report stale blocks only")
    parser.add_argument("--apply", action="store_true", help="Rewrite blocks in place")
    parser.add_argument("--dry-run", default=None, metavar="DIR", help="Write skeleton pages under DIR")
    parser.add_argument("--pages-dir", default=None, metavar="DIR", help="Read pages from DIR with --check")
    args = parser.parse_args(argv)

    modes = sum(1 for flag in (args.check, args.apply, args.dry_run) if flag)
    if modes > 1:
        parser.error("Choose one mode: --check, --apply or --dry-run")
    if args.pages_dir and not args.check:
        parser.error("--pages-dir needs --check")

    # The script stands in app/design-system/scripts, three folders below
    # the repository root.
    default_root = Path(__file__).resolve().parents[3]
    root = Path(args.root).resolve() if args.root else default_root
    components_path = resolve(args.components, root / DOCS_DIR / "components.json")
    tokens_path = resolve(args.tokens, root / DOCS_DIR / "tokens" / "tokens.json")
    sources_root = resolve(args.sources, root / SWIFT_SOURCES)

    if not components_path.is_file():
        print(f"missing {components_path}")
        return 1
    if not sources_root.is_dir():
        print(f"missing {sources_root}")
        return 1

    components = load_components(components_path)
    catalog = load_catalog(tokens_path)
    pages_dir = Path(args.pages_dir).resolve() if args.pages_dir else None

    if args.dry_run:
        out_dir = Path(args.dry_run).resolve()
        targets = build_targets(root, components, catalog, out_dir, sources_root)
        return run_dry_run(targets, components, out_dir)

    targets = build_targets(root, components, catalog, pages_dir, sources_root)
    if args.apply:
        return run_apply(targets)
    return run_check(targets)


if __name__ == "__main__":
    sys.exit(main())
