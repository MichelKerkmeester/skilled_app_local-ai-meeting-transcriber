#!/usr/bin/env python3
# ───────────────────────────────────────────────────────────────
# MODULE: Check Catalog Anchors
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
"""Check feature catalog anchors against app source files.

Usage: python3 -I check_catalog_anchors.py --catalog <folder> --root <folder> [--inventory <tsv>] [--features <tsv>]
Output: Findings, followed by entry, anchor and violation counts.

The catalog holds one index file (feature-catalog.md) and one file per category
beside it (features--<category>.md). Each feature is an H2 heading with its sections
below it in a category file. The index links each feature with
"See [file](features--<category>.md#<slug>)" under an H3 heading inside an
H2 category section.
"""
from __future__ import annotations

import argparse
import csv
import re
import sys
from pathlib import Path
from typing import Optional, Sequence


_ANCHOR_RE = re.compile(r"^line ([0-9]+): ([A-Za-z_][A-Za-z0-9_]*)")
_SEGMENT_RE = re.compile(r"^[a-z0-9-]+$")
_UPSTREAM_RE = re.compile(r"^upstream$")
_FEATURE_ORIGIN_RE = re.compile(r"^fork-(?:added|changed) \(([a-z0-9-]+)\)$")
_SEPARATOR_CELL_RE = re.compile(r"^:?-+:?$")
_LINK_RE = re.compile(r"(?<!!)\[[^\]]*\]\((<[^>]*>|[^)\s]+)(?:\s+[^)]*)?\)")
_HEADING_RE = re.compile(r"^(#{1,6})\s+(.+?)\s*$")
_SEE_LINK_RE = re.compile(
    r"See \[([^\]]*)\]\(([a-z0-9][a-z0-9-]*\.md)(?:#([a-z0-9-]+))?\)"
)


def _read_text(path: Path, replace_errors: bool = True) -> str:
    errors = "replace" if replace_errors else "strict"
    return path.read_text(encoding="utf-8", errors=errors)


def _slugify(title: str) -> str:
    value = title.strip().lower()
    value = re.sub(r"[^\w\s-]", "", value, flags=re.UNICODE)
    value = re.sub(r"[\s_]+", "-", value)
    return value


def _table_cells(line: str) -> list[str]:
    cells = line.split("|")
    if line.startswith("|"):
        cells = cells[1:]
    if line.endswith("|"):
        cells = cells[:-1]
    return [cell.strip() for cell in cells]


def _is_separator(line: str) -> bool:
    cells = _table_cells(line)
    return bool(cells) and all(_SEPARATOR_CELL_RE.fullmatch(cell) for cell in cells)


def _table_rows(
    lines: Sequence[str],
    heading: str,
    header: Sequence[str],
) -> list[tuple[str, Optional[tuple[int, str]]]]:
    heading_index = next(
        (
            index
            for index, line in enumerate(lines)
            if line.strip() == heading
        ),
        None,
    )
    if heading_index is None:
        return []
    section_end = next(
        (
            index
            for index in range(heading_index + 1, len(lines))
            if lines[index].startswith("#")
        ),
        len(lines),
    )
    table_index: Optional[int] = None
    for index in range(heading_index + 1, section_end - 1):
        if lines[index].startswith("|") and lines[index + 1].startswith("|"):
            if _is_separator(lines[index + 1]):
                table_index = index
                break
    if table_index is None or _table_cells(lines[table_index]) != list(header):
        return []

    rows: list[tuple[str, Optional[tuple[int, str]]]] = []
    for line in lines[table_index + 2 : section_end]:
        if not line.startswith("|"):
            break
        cells = _table_cells(line)
        path = cells[0] if cells else ""
        if len(path) >= 2 and path.startswith("`") and path.endswith("`"):
            path = path[1:-1]
        role = cells[2].strip() if len(cells) >= 3 else ""
        match = _ANCHOR_RE.match(role)
        anchor = (int(match.group(1)), match.group(2)) if match else None
        rows.append((path, anchor))
    return rows


def _implementation_rows(
    lines: Sequence[str],
) -> list[tuple[str, Optional[tuple[int, str]]]]:
    return _table_rows(lines, "### Implementation", ("File", "Layer", "Role"))


def _test_files(lines: Sequence[str]) -> list[str]:
    # A test row needs no anchor, but its file must exist like any other.
    rows = _table_rows(lines, "### Validation And Tests", ("File", "Type", "Role"))
    return [path for path, _ in rows]


def _origin_lines(lines: Sequence[str]) -> list[str]:
    values: list[str] = []
    for line in lines:
        value = line
        if value.startswith("- ") or value.startswith("* "):
            value = value[2:]
        if value.startswith("Origin:"):
            values.append(value[len("Origin:") :].strip())
    return values


def _feature_origin(value: str) -> Optional[str]:
    match = _FEATURE_ORIGIN_RE.fullmatch(value)
    return match.group(1) if match else None


def _source_path(root: Path, root_resolved: Path, value: str) -> Optional[Path]:
    relative = Path(value)
    if relative.is_absolute():
        return None
    candidate = root / relative
    try:
        candidate.resolve().relative_to(root_resolved)
    except (OSError, RuntimeError, ValueError):
        return None
    return candidate if candidate.is_file() else None


def _has_symbol(line: str, symbol: str) -> bool:
    start = 0
    while True:
        index = line.find(symbol, start)
        if index < 0:
            return False
        before = line[index - 1] if index else ""
        end = index + len(symbol)
        after = line[end] if end < len(line) else ""
        if not (before.isalnum() or before == "_") and not (
            after.isalnum() or after == "_"
        ):
            return True
        start = index + 1


def _link_target(match: re.Match[str]) -> str:
    target = match.group(1)
    if target.startswith("<") and target.endswith(">"):
        return target[1:-1]
    return target


def _iter_headings(text: str) -> list[tuple[int, str, int]]:
    """Return (level, title, line_index) for ATX headings outside fences."""
    headings: list[tuple[int, str, int]] = []
    fence_char: Optional[str] = None
    fence_len = 0
    for line_index, raw_line in enumerate(text.splitlines()):
        stripped = raw_line.lstrip()
        fence_match = re.match(r"^(`{3,}|~{3,})", stripped)
        if fence_match is not None:
            marker = fence_match.group(1)
            if fence_char is None:
                fence_char = marker[0]
                fence_len = len(marker)
                continue
            if marker[0] == fence_char and len(marker) >= fence_len and not stripped[len(marker):].strip():
                fence_char = None
                fence_len = 0
                continue
        if fence_char is not None:
            continue
        heading_match = _HEADING_RE.match(raw_line)
        if heading_match is None:
            continue
        level = len(heading_match.group(1))
        title = re.sub(r"\s+#+\s*$", "", heading_match.group(2)).strip()
        headings.append((level, title, line_index))
    return headings


def _root_entries(root_text: str) -> dict[tuple[str, str], tuple[str, str]]:
    """Map each (catalog filename, slug) link in the index to (category slug, H3 title)."""
    lines = root_text.splitlines()
    headings = _iter_headings(root_text)
    result: dict[tuple[str, str], tuple[str, str]] = {}
    section = ""
    for index, (level, title, line_index) in enumerate(headings):
        if level == 2:
            section = _slugify(title)
            continue
        if level != 3:
            continue
        end = len(lines)
        for later_level, _later_title, later_index in headings[index + 1 :]:
            if later_level <= 3:
                end = later_index
                break
        block = "\n".join(lines[line_index:end])
        for match in _SEE_LINK_RE.finditer(block):
            filename = match.group(2)
            slug = match.group(3) or ""
            if slug:
                result[(filename, slug)] = (section, title)
    return result


def _category_features(
    catalog: Path,
    root_map: dict[tuple[str, str], tuple[str, str]],
) -> list[tuple[str, list[str], Path, int]]:
    """Extract every H2 feature from every category file.

    Returns (label, section_lines, file_path, line_number) for each feature.
    The label is <category-slug>/<feature-slug> when the index names the feature,
    else <filename-stem>/<feature-slug>.
    """
    entries: list[tuple[str, list[str], Path, int]] = []
    try:
        files = sorted(catalog.glob("*.md"), key=lambda p: p.name)
    except OSError:
        return entries
    for path in files:
        if path.name == "feature-catalog.md":
            continue
        try:
            text = _read_text(path)
        except OSError:
            continue
        lines = text.splitlines()
        headings = _iter_headings(text)
        h2_headings = [(title, idx) for level, title, idx in headings if level == 2]
        for h2_index, (title, line_index) in enumerate(h2_headings):
            slug = _slugify(title)
            end = (
                h2_headings[h2_index + 1][1]
                if h2_index + 1 < len(h2_headings)
                else len(lines)
            )
            section_lines = lines[line_index:end]
            key = (path.name, slug)
            if key in root_map:
                category_slug, _h3_title = root_map[key]
                label = f"{category_slug}/{slug}"
            else:
                label = f"{path.stem}/{slug}"
            entries.append((label, section_lines, path, line_index + 1))
    return sorted(entries, key=lambda entry: entry[0])


def _entry_findings(
    label: str,
    lines: Sequence[str],
    root: Path,
    root_resolved: Path,
    root_linked: set[tuple[str, str]],
    entry_key: tuple[str, str],
    inventory_keys: Optional[set[str]],
    feature_names: Optional[set[str]],
) -> tuple[list[str], int, list[str]]:
    rows = _implementation_rows(lines)
    anchors = sum(anchor is not None for _, anchor in rows)
    findings: list[str] = []
    if anchors == 0:
        findings.append(f"{label}: no anchored row")

    bad_files: list[str] = []
    checked: list[tuple[str, tuple[int, str], Optional[list[str]]]] = []
    source_cache: dict[str, Optional[list[str]]] = {}
    for file_value, anchor in rows:
        source_path = _source_path(root, root_resolved, file_value)
        if source_path is None:
            bad_files.append(f"{label}: not a file: {file_value}")
            if anchor is not None:
                checked.append((file_value, anchor, None))
            continue
        if file_value not in source_cache:
            source_cache[file_value] = _read_text(source_path).splitlines()
        if anchor is not None:
            checked.append((file_value, anchor, source_cache[file_value]))
    for file_value in _test_files(lines):
        if _source_path(root, root_resolved, file_value) is None:
            bad_files.append(f"{label}: not a file: {file_value}")
    findings.extend(bad_files)

    out_of_range: list[str] = []
    off_line: list[str] = []
    for file_value, (number, symbol), source_lines in checked:
        if source_lines is None:
            continue
        if number == 0 or number > len(source_lines):
            out_of_range.append(f"{label}: line out of range: {file_value}:{number}")
        elif not _has_symbol(source_lines[number - 1], symbol):
            off_line.append(
                f"{label}: symbol not on line: {file_value}:{number} {symbol}"
            )
    findings.extend(out_of_range)
    findings.extend(off_line)

    origins = _origin_lines(lines)
    origin_features = [
        feature
        for value in origins
        if (feature := _feature_origin(value)) is not None
    ]
    if not origins:
        findings.append(f"{label}: no origin line")
    elif len(origins) > 1 or (
        not _UPSTREAM_RE.fullmatch(origins[0]) and not _feature_origin(origins[0])
    ):
        findings.append(f"{label}: malformed origin line")

    for segment in label.split("/"):
        if not _SEGMENT_RE.fullmatch(segment):
            findings.append(f"{label}: bad path segment: {segment}")
    if entry_key not in root_linked:
        findings.append(f"{label}: no H3 in root file")
    if inventory_keys is not None and label not in inventory_keys:
        findings.append(f"{label}: no inventory row")
    if feature_names is not None:
        for feature in origin_features:
            if feature not in feature_names:
                findings.append(f"{label}: unknown fork feature: {feature}")
    return findings, anchors, origin_features


def _inventory(path: Path) -> tuple[list[str], set[str]]:
    text = _read_text(path, replace_errors=False)
    rows = list(csv.reader(text.splitlines(), delimiter="\t"))
    if not rows:
        raise ValueError("missing header")
    header = rows[0]
    if "category" not in header or "name" not in header:
        raise ValueError("missing columns")
    category_index = header.index("category")
    name_index = header.index("name")
    keys: list[str] = []
    for row in rows[1:]:
        if not row:
            continue
        category = row[category_index] if category_index < len(row) else ""
        name = row[name_index] if name_index < len(row) else ""
        keys.append(f"{category}/{name}")
    return keys, set(keys)


def _features(path: Path) -> tuple[list[tuple[str, str]], set[str]]:
    text = _read_text(path, replace_errors=False)
    rows = list(csv.reader(text.splitlines(), delimiter="\t"))
    feature_rows: list[tuple[str, str]] = []
    names: set[str] = set()
    for row in rows[1:]:
        if len(row) < 3:
            continue
        name, kind = row[0], row[2]
        # An origin line may name a row of kind feature only.
        if kind == "feature":
            names.add(name)
        feature_rows.append((name, kind))
    return feature_rows, names


def main(argv: Optional[Sequence[str]] = None) -> int:
    """Run the checker and return its process exit code."""
    parser = argparse.ArgumentParser(description="Check feature catalog anchors.")
    parser.add_argument("--catalog", required=True, help="feature catalog folder")
    parser.add_argument("--root", required=True, help="app source folder")
    parser.add_argument("--inventory", help="optional inventory TSV file")
    parser.add_argument("--features", help="optional features TSV file")
    try:
        args = parser.parse_args(argv)
    except SystemExit as exc:
        return int(exc.code) if isinstance(exc.code, int) else 1

    catalog = Path(args.catalog)
    root = Path(args.root)
    if not catalog.is_dir():
        print(f"error: not a folder: {catalog}", file=sys.stderr)
        return 2
    if not root.is_dir():
        print(f"error: not a folder: {root}", file=sys.stderr)
        return 2

    inventory_keys: Optional[set[str]] = None
    inventory_rows: list[str] = []
    if args.inventory is not None:
        inventory_path = Path(args.inventory)
        try:
            inventory_rows, inventory_keys = _inventory(inventory_path)
        except (OSError, UnicodeError):
            print(f"error: cannot read inventory: {inventory_path}", file=sys.stderr)
            return 2
        except ValueError:
            print(
                f"error: inventory must have columns category and name: {inventory_path}",
                file=sys.stderr,
            )
            return 2

    feature_rows: Optional[list[tuple[str, str]]] = None
    feature_names: Optional[set[str]] = None
    if args.features is not None:
        features_path = Path(args.features)
        try:
            feature_rows, feature_names = _features(features_path)
        except (OSError, UnicodeError):
            print(f"error: cannot read features: {features_path}", file=sys.stderr)
            return 2

    root_file = catalog / "feature-catalog.md"
    try:
        root_text = _read_text(root_file)
    except OSError:
        root_text = ""
    root_map = _root_entries(root_text)
    root_linked = set(root_map.keys())
    root_resolved = root.resolve()

    entries = _category_features(catalog, root_map)

    findings: list[str] = []
    anchors = 0
    named_features: set[str] = set()
    entry_keys: set[tuple[str, str]] = set()
    for label, section_lines, path, line_number in entries:
        slug = label.split("/", 1)[1] if "/" in label else label
        entry_key = (path.name, slug)
        entry_keys.add(entry_key)
        entry_findings, entry_anchors, origin_features = _entry_findings(
            label,
            section_lines,
            root,
            root_resolved,
            root_linked,
            entry_key,
            inventory_keys,
            feature_names,
        )
        findings.extend(entry_findings)
        anchors += entry_anchors
        named_features.update(origin_features)

    # Every index link must name a feature that stands in a category file.
    for filename, slug in sorted(root_linked):
        if (filename, slug) not in entry_keys:
            findings.append(
                f"feature-catalog.md: link to no entry: {filename}#{slug}"
            )
    if inventory_keys is not None:
        entry_labels = {label for label, _, _, _ in entries}
        findings.extend(
            f"{key}: no entry"
            for key in sorted(inventory_rows)
            if key not in entry_labels
        )
    if feature_rows is not None:
        features_basename = Path(args.features).name
        findings.extend(
            f"{features_basename}: fork feature not named: {name}"
            for name, kind in feature_rows
            if kind == "feature" and name not in named_features
        )

    for finding in findings:
        print(finding)
    print(f"entries={len(entries)} anchors={anchors} violations={len(findings)}")
    return 1 if findings else 0


if __name__ == "__main__":
    sys.exit(main())
