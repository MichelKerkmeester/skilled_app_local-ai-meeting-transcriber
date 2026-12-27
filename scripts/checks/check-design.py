#!/usr/bin/env python3
# ───────────────────────────────────────────────────────────────
# MODULE: Check Design
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
"""Print the lane of a change and turn design check findings into plain sentences.

Usage:
  python3 -I check-design.py lane --root <folder>
  python3 -I check-design.py suites --root <folder> [--all]
  python3 -I check-design.py label --suite <SuiteName>
  python3 -I check-design.py sentences --suite <SuiteName> --input <log file> --root <folder>

The lane reads the working tree against its commit. A token value is green
only when the token catalog carries a range for it and the new value stands
inside that range. Without a range the lane stays amber.
"""
from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
from dataclasses import dataclass, field
from pathlib import Path
from typing import Optional, Sequence

NAMED_SUITES: list[tuple[str, str]] = [
    ("DesignSystemConventionTests", "Convention check"),
    ("DesignSystemCatalogTests", "Catalog check"),
    ("DesignSystemManifestTests", "Manifest check"),
    ("ComponentPagesTests", "Component page check"),
    ("DesignTokenExportTests", "Token export check"),
    ("DesignTokenRoleTests", "Token role check"),
    ("TranscriberTokenCatalogTests", "Token catalog check"),
    ("TranscriberColorRolesTests", "Colour role check"),
    ("TranscriberTokenTierTests", "Token tier check"),
    ("DesignSkillRouterTests", "Recipe and router check"),
    ("PageCopyTests", "Words check"),
    ("PerformanceBudgetTests", "Speed check"),
]

GREEN = "green"
AMBER = "amber"
RED = "red"
_SEVERITY = {GREEN: 0, AMBER: 1, RED: 2}

_PRIVACY_RE = re.compile(
    r"\b(password|passwd|secret|credential|credentials|api[\s_-]?key|apikey|privacy|recording|"
    r"microphone|permission|transcript|deleted|delete|deletion|camera|location)\b",
    re.IGNORECASE,
)
_TASK_RE = re.compile(r"\bTask\b\s*(\{|\(|\.)")
_ASSIGNMENT_RE = re.compile(
    r"\b(?:let|var)\s+(?P<symbol>[A-Za-z_][A-Za-z0-9_]*)[^=\n{]*=\s*"
    r"(?P<value>0[xX][0-9A-Fa-f]+|-?\d+(?:\.\d+)?)\b"
)
_DECLARATION_RE = re.compile(r"\b(?:let|var)\s+(?P<symbol>[A-Za-z_][A-Za-z0-9_]*)")


@dataclass
class Change:
    path: str
    added_lines: list[str] = field(default_factory=list)
    deleted: bool = False


@dataclass
class Finding:
    lane: str
    path: str
    sentence: str


@dataclass
class TokenEntry:
    name: str
    refs: list[str] = field(default_factory=list)
    range: Optional[tuple[float, float, bool]] = None


def _number(text: str) -> float:
    if text.lower().startswith("0x"):
        return float(int(text, 16))
    return float(text)


def _range_from_chunk(text: str) -> Optional[tuple[float, float, bool]]:
    tuple_match = re.search(r"range\s*:\s*\(\s*(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)\s*\)", text)
    if tuple_match:
        return (_number(tuple_match.group(1)), _number(tuple_match.group(2)), True)
    match = re.search(
        r"range\s*:\s*(?:\(\s*)?(-?\d+(?:\.\d+)?)\s*(?:\.\.\.=|\.\.<|\.\.\.|<)\s*(=)?\s*(-?\d+(?:\.\d+)?)",
        text,
    )
    if match:
        inclusive = match.group(2) == "=" or "..." in match.group(0)
        return (_number(match.group(1)), _number(match.group(3)), inclusive)
    low = re.search(r"rangeMin\s*:\s*(-?\d+(?:\.\d+)?)", text)
    high = re.search(r"rangeMax\s*:\s*(-?\d+(?:\.\d+)?)", text)
    if low and high:
        return (_number(low.group(1)), _number(high.group(1)), True)
    return None


def parse_catalog(text: str) -> list[TokenEntry]:
    entries: list[TokenEntry] = []
    chunks = re.split(r"(?=\.init\()", text)
    for chunk in chunks:
        name_match = re.search(r'name\s*:\s*"([^"]+)"', chunk)
        if not name_match:
            continue
        refs = re.findall(r"Transcriber[A-Za-z0-9_]*(?:\.[A-Za-z0-9_]+)+", chunk)
        entries.append(TokenEntry(name=name_match.group(1), refs=refs, range=_range_from_chunk(chunk)))
    return entries


def _json_range(node: object) -> Optional[tuple[float, float, bool]]:
    if isinstance(node, list) and len(node) == 2 and all(isinstance(v, (int, float)) for v in node):
        return (float(node[0]), float(node[1]), True)
    if isinstance(node, dict):
        keys = {str(k).lower(): v for k, v in node.items()}
        low = keys.get("min", keys.get("low", keys.get("lower")))
        high = keys.get("max", keys.get("high", keys.get("upper")))
        if isinstance(low, (int, float)) and isinstance(high, (int, float)):
            return (float(low), float(high), True)
        for key, value in node.items():
            if "range" in str(key).lower():
                found = _json_range(value)
                if found:
                    return found
            found = _json_range(value)
            if found:
                return found
    return None


def parse_token_ranges_json(text: str) -> dict[str, tuple[float, float, bool]]:
    ranges: dict[str, tuple[float, float, bool]] = {}
    try:
        data = json.loads(text)
    except ValueError:
        return ranges

    def visit(node: object, token_name: Optional[str] = None) -> None:
        if isinstance(node, dict):
            low = node.get("rangeMin")
            high = node.get("rangeMax")
            if token_name and isinstance(low, (int, float)) and isinstance(high, (int, float)):
                ranges[token_name] = (float(low), float(high), True)
            for key, value in node.items():
                if str(key).startswith("$"):
                    if token_name:
                        found = _json_range(value)
                        if found:
                            ranges[token_name] = found
                    continue
                visit(value, str(key) if isinstance(value, dict) and "$value" in value else token_name)

    visit(data)
    return ranges


def token_for_symbol(symbol: str, entries: Sequence[TokenEntry]) -> Optional[TokenEntry]:
    wanted = {symbol, symbol + "Hex"}
    if symbol.endswith("Hex"):
        wanted.add(symbol[:-3])
    spacing = re.fullmatch(r"(?:spacing|space)(\d+(?:\.\d+)?)", symbol)
    if spacing:
        wanted.add("spacing" + spacing.group(1))
        wanted.add("space" + spacing.group(1))
    for entry in entries:
        names = {entry.name, entry.name + "Hex"}
        entry_spacing = re.fullmatch(r"(?:spacing|space)(\d+(?:\.\d+)?)", entry.name)
        if entry_spacing:
            names.add("spacing" + entry_spacing.group(1))
            names.add("space" + entry_spacing.group(1))
        for ref in entry.refs:
            last = ref.rsplit(".", 1)[-1]
            names.add(ref)
            names.add(last)
            if last.endswith("Hex"):
                names.add(last[:-3])
            names.add(last + "Hex")
        if wanted & names:
            return entry
    return None


def _inside(value: float, token_range: tuple[float, float, bool]) -> bool:
    low, high, inclusive = token_range
    if value < low:
        return False
    return value <= high if inclusive else value < high


def _code_part(line: str) -> str:
    stripped = line.strip()
    if stripped.startswith("//") or stripped.startswith("#"):
        return ""
    return line


def _token_finding(path: str, entry: Optional[TokenEntry], value: Optional[float],
                   new_name: Optional[str] = None) -> Finding:
    if entry is None:
        name = new_name or "the new token"
        return Finding(
            AMBER, path,
            f"{path} is in the amber lane because {name} is a new token or type role. "
            "A design engineer or the operator reviews it with the sheet before it stays.",
        )
    if entry.range is None:
        return Finding(
            AMBER, path,
            f"{path} is in the amber lane because no catalog range stands for {entry.name}. "
            "Ask for a review with the sheet before the new value stays.",
        )
    if value is None:
        return Finding(
            AMBER, path,
            f"{path} is in the amber lane because the new value for {entry.name} could not be checked against its range. "
            "Ask for a review with the sheet before it stays.",
        )
    if _inside(value, entry.range):
        return Finding(GREEN, path, f"{path} stays in the green lane. The new value for {entry.name} stands inside its range.")
    low, high, _inclusive = entry.range
    shown_value = int(value) if float(value).is_integer() else value
    return Finding(
        AMBER, path,
        f"{path} is in the amber lane because the new value {shown_value} for {entry.name} is outside its range "
        f"({_format_number(low)} to {_format_number(high)}). Bring the value back inside the range, "
        "or ask for a review with the sheet.",
    )


def _format_number(value: float) -> str:
    return str(int(value)) if float(value).is_integer() else str(value)


def _is_copy_file(path: str) -> bool:
    base = path.rsplit("/", 1)[-1]
    return base == "common-copy.swift" or base.endswith("-copy.swift")


def _is_component_page(path: str) -> bool:
    if path == "app/design-system/START.md":
        return True
    if path.startswith("app/native/sources/native-app/design-system/") and path.endswith(".md"):
        return True
    return False


def _is_build_file(path: str) -> bool:
    base = path.rsplit("/", 1)[-1]
    if base == "Package.swift" or base.endswith(".pbxproj") or base.endswith(".xcconfig"):
        return True
    if ".xcodeproj/" in path or path.endswith(".xcodeproj"):
        return True
    if path.startswith("scripts/") and (path.endswith(".sh") or path.endswith(".py")):
        return True
    if path.startswith("app/scripts/") and (path.endswith(".sh") or path.endswith(".py")):
        return True
    return False


def _is_behaviour_file(path: str) -> bool:
    base = path.rsplit("/", 1)[-1]
    if "/stores/" in path or "/controllers/" in path or "/recording/" in path:
        return True
    if path.endswith((".sqlite", ".db")):
        return True
    lowered = base.lower()
    stem = lowered.split("+", 1)[0]
    stem = re.sub(r"\.swift$", "", stem)
    if re.search(r"(?:^|[-_+])(controller|store|schema|recorder)(?:[-_+]|$)", stem):
        return True
    if re.search(r"(Controller|Store|Schema|Recorder)\.swift$", base):
        return True
    if "schema" in lowered:
        return True
    if "recording" in lowered and not lowered.endswith("-view.swift") and "view" not in lowered:
        return True
    return False


def _is_icon_file(path: str) -> bool:
    base = path.rsplit("/", 1)[-1]
    if base == "phosphor-icon.swift":
        return True
    if "/icons/" in path:
        return True
    return "/design-system/" in path and "icon" in base.lower()


def _classify_token_change(change: Change, entries: list[TokenEntry]) -> list[Finding]:
    path = change.path
    findings: list[Finding] = []
    seen: set[tuple[str, str]] = set()

    def add(finding: Finding) -> None:
        key = (finding.lane, finding.sentence)
        if key not in seen:
            seen.add(key)
            findings.append(finding)

    if path.endswith("token-catalog.swift"):
        for line in change.added_lines:
            name_match = re.search(r'name\s*:\s*"([^"]+)"', line)
            known = None
            if name_match:
                known = next((e for e in entries if e.name == name_match.group(1)), None)
            if ".init(" in line and name_match and known is None:
                add(_token_finding(path, None, None, new_name=name_match.group(1)))
                continue
            if name_match and known is not None and "value" in line:
                number = re.search(r"value\s*:\s*\.\w+\(\s*(-?\d+(?:\.\d+)?)\s*\)", line)
                add(_token_finding(path, known, _number(number.group(1)) if number else None))
        if not findings:
            add(Finding(
                AMBER, path,
                f"{path} is in the amber lane because the token catalog changed in a way the lane cannot read as one value. "
                "A design engineer or the operator reviews it with the sheet before it stays.",
            ))
        return findings

    if path.endswith("tokens.json"):
        for index, line in enumerate(change.added_lines):
            name_match = re.search(r'"([A-Za-z0-9_]+)"\s*:\s*\{', line)
            if not name_match:
                continue
            entry = next((e for e in entries if e.name == name_match.group(1)), None)
            if entry is None:
                continue
            value: Optional[float] = None
            for lookahead in change.added_lines[index:index + 4]:
                number = re.search(r'"\$value"\s*:\s*(-?\d+(?:\.\d+)?)', lookahead)
                if number:
                    value = _number(number.group(1))
                    break
            add(_token_finding(path, entry, value))
        if not findings:
            add(Finding(
                AMBER, path,
                f"{path} is in the amber lane because the token file changed in a way the lane cannot read as one value. "
                "A design engineer or the operator reviews it with the sheet before it stays.",
            ))
        return findings

    for line in change.added_lines:
        assignment = _ASSIGNMENT_RE.search(line)
        declaration = _DECLARATION_RE.search(line)
        if assignment:
            entry = token_for_symbol(assignment.group("symbol"), entries)
            add(_token_finding(path, entry, _number(assignment.group("value")),
                               new_name=assignment.group("symbol") if entry is None else None))
            continue
        if declaration:
            entry = token_for_symbol(declaration.group("symbol"), entries)
            if entry is not None:
                add(_token_finding(path, entry, None))
            elif re.search(r"\b(static|let|var)\b", line) and ("static" in line or "let " in line):
                add(_token_finding(path, None, None, new_name=declaration.group("symbol")))
    if not findings:
        add(Finding(
            AMBER, path,
            f"{path} is in the amber lane because a token file changed in a way the lane cannot read as one value. "
            "A design engineer or the operator reviews it with the sheet before it stays.",
        ))
    return findings


def classify_change(change: Change, entries: list[TokenEntry]) -> list[Finding]:
    path = change.path
    findings: list[Finding] = []

    for line in change.added_lines:
        code = _code_part(line)
        if not code:
            continue
        if _TASK_RE.search(code):
            findings.append(Finding(
                RED, path,
                f"{path} is in the red lane because an added line starts a Task. "
                "Remove the Task, or hand the change to an engineer. The designer's agent stops here.",
            ))
            break

    for line in change.added_lines:
        code = _code_part(line)
        if not code:
            continue
        privacy = _PRIVACY_RE.search(code)
        if privacy:
            findings.append(Finding(
                RED, path,
                f"{path} is in the red lane because an added line holds the privacy word \"{privacy.group(0).lower()}\". "
                "Remove the word, or hand the change to an engineer for review. The designer's agent stops here.",
            ))
            break

    if path.startswith("app/native/tests/") and path.endswith(".swift"):
        findings.append(Finding(
            RED, path,
            f"{path} is in the red lane because a test that proves behaviour changed. "
            "The designer's agent stops here and an engineer takes it.",
        ))
        return findings

    if _is_component_page(path) and not findings:
        return [Finding(GREEN, path, f"{path} stays in the green lane.")]

    if _is_copy_file(path):
        if findings:
            return findings
        return [Finding(GREEN, path, f"{path} stays in the green lane.")]

    if _is_build_file(path):
        findings.append(Finding(
            RED, path,
            f"{path} is in the red lane because a build script or package file changed. "
            "The designer's agent stops here and an engineer takes it.",
        ))
        return findings

    if _is_behaviour_file(path):
        findings.append(Finding(
            RED, path,
            f"{path} is in the red lane because a controller, store, schema or recording file changed. "
            "The designer's agent stops here and an engineer takes it.",
        ))
        return findings

    if path.startswith("app/native/sources/native-app/design-system/tokens/") or path == "app/design-system/tokens/tokens.json":
        findings.extend(_classify_token_change(change, entries))
        return findings

    if _is_icon_file(path):
        findings.append(Finding(
            AMBER, path,
            f"{path} is in the amber lane because an icon file changed. "
            "A design engineer or the operator reviews the mark with the sheet before it stays.",
        ))
        return findings

    if path == "app/design-system/DESIGN.md":
        findings.append(Finding(
            AMBER, path,
            f"{path} is in the amber lane because a design rule changed. "
            "A design engineer or the operator reviews the wording with the sheet before it stays.",
        ))
        return findings

    if path.startswith("app/native/sources/native-app/design-system/") and path.endswith(".swift"):
        findings.append(Finding(
            AMBER, path,
            f"{path} is in the amber lane because a shared part changed. "
            "A design engineer or the operator reviews it with the sheet before it stays.",
        ))
        return findings

    if not findings:
        findings.append(Finding(
            AMBER, path,
            f"{path} is in the amber lane because this change is outside the green lane. "
            "A design engineer or the operator reviews it with the sheet before it stays.",
        ))
    return findings


def classify(changes: Sequence[Change], entries: list[TokenEntry]) -> list[Finding]:
    findings: list[Finding] = []
    seen: set[tuple[str, str, str]] = set()
    for change in changes:
        for finding in classify_change(change, entries):
            key = (finding.lane, finding.path, finding.sentence)
            if key not in seen:
                seen.add(key)
                findings.append(finding)
    return findings


def lane_of(findings: Sequence[Finding]) -> str:
    lane = GREEN
    for finding in findings:
        if _SEVERITY[finding.lane] > _SEVERITY[lane]:
            lane = finding.lane
    return lane


def lane_sentences(changes: Sequence[Change], entries: list[TokenEntry]) -> tuple[str, list[str]]:
    findings = classify(changes, entries)
    lane = lane_of(findings)
    notes = [finding.sentence for finding in findings if finding.lane != GREEN]
    if not changes:
        return GREEN, ["Lane: green. No changed files, so nothing needs a review."]
    if lane == GREEN:
        return GREEN, ["Lane: green. The changed files stay inside the green lane, so the designer may finish "
                       "after look and check pass and the pictures are kept."]
    if lane == RED:
        count = len(notes)
        noun = "change needs" if count == 1 else "changes need"
        return RED, [f"Lane: red. {count} {noun} an engineer, so the designer's agent stops here."] + notes
    count = len(notes)
    noun = "change needs" if count == 1 else "changes need"
    return AMBER, [f"Lane: amber. {count} {noun} a review with the sheet before it stays."] + notes


def _run_git(root: Path, *args: str) -> str:
    result = subprocess.run(["git", "-C", str(root), *args], capture_output=True, text=True)
    if result.returncode != 0:
        raise ValueError(f"git {' '.join(args)} failed: {(result.stderr or '').strip()}")
    return result.stdout


def gather_changes(root: Path) -> list[Change]:
    raw = _run_git(root, "status", "--porcelain=v1", "-z")
    paths: list[tuple[str, str, bool]] = []
    tokens = raw.split("\0")
    index = 0
    while index < len(tokens):
        entry = tokens[index]
        index += 1
        if len(entry) < 4:
            continue
        status = entry[:2]
        path = entry[3:]
        if "R" in status or "C" in status:
            index += 1
        paths.append((path, status, "D" in status))
    added: dict[str, list[str]] = {}
    diff = _run_git(root, "diff", "HEAD", "--unified=0", "--no-color")
    current: Optional[str] = None
    for line in diff.splitlines():
        if line.startswith("+++ b/"):
            current = line[6:]
            added.setdefault(current, [])
        elif line.startswith("+++ "):
            current = line[4:]
            added.setdefault(current, [])
        elif current is not None and line.startswith("+") and not line.startswith("+++"):
            added[current].append(line[1:])
    expanded: list[tuple[str, str, bool]] = []
    for path, status, deleted in paths:
        if status == "??" and path.endswith("/"):
            folder = root / path
            if folder.is_dir():
                for child in sorted(folder.rglob("*")):
                    if child.is_file():
                        expanded.append((child.relative_to(root).as_posix(), status, deleted))
                continue
        expanded.append((path, status, deleted))
    changes: list[Change] = []
    for path, status, deleted in expanded:
        lines = list(added.get(path, []))
        if not deleted and status == "??":
            target = root / path
            if target.is_file() and target.stat().st_size <= 512 * 1024:
                data = target.read_bytes()
                if b"\0" not in data[:4096]:
                    lines = data.decode("utf-8", errors="replace").splitlines()
        changes.append(Change(path=path, added_lines=lines, deleted=deleted))
    return changes


def load_entries(root: Path) -> list[TokenEntry]:
    catalog = root / "app/native/sources/native-app/design-system/tokens/token-catalog.swift"
    entries: list[TokenEntry] = []
    if catalog.is_file():
        entries = parse_catalog(catalog.read_text(encoding="utf-8", errors="replace"))
    tokens = root / "app/design-system/tokens/tokens.json"
    if tokens.is_file():
        ranges = parse_token_ranges_json(tokens.read_text(encoding="utf-8", errors="replace"))
        by_name = {entry.name: entry for entry in entries}
        for name, token_range in ranges.items():
            if name in by_name and by_name[name].range is None:
                by_name[name].range = token_range
    return entries


def declared_suites(root: Path) -> set[str]:
    tests = root / "app/native/tests"
    declared: set[str] = set()
    if not tests.is_dir():
        return declared
    pattern = re.compile(r"\b(?:struct|class|actor)\s+([A-Za-z_][A-Za-z0-9_]*)")
    for path in tests.rglob("*.swift"):
        try:
            text = path.read_text(encoding="utf-8", errors="replace")
        except OSError:
            continue
        declared.update(pattern.findall(text))
    return declared


def suite_exists(root: Path, suite: str) -> bool:
    return suite in declared_suites(root)


def suite_label(suite: str) -> str:
    for name, label in NAMED_SUITES:
        if name == suite:
            return label
    return suite


_REMEDIES: list[tuple[tuple[str, ...], str]] = [
    (("tokens.json", "missing from the export", "not in the export", "regenerate"),
     "The committed token file does not match the Swift tokens. Regenerate tokens.json and commit it beside the Swift change."),
    (("contrast",),
     "Raise the contrast until the words and marks read clearly, then run look again."),
    (("range",),
     "Bring the value back inside its catalog range, or ask for a review with the sheet."),
    (("ellipsis", "three dots"),
     "Use the single ellipsis character in the copy file, then run look again."),
    (("copy", "literal"),
     "Move the words into the page copy file and read them from there, then run look again."),
    (("manifest", "not linked in the index", "orphan", "index"),
     "Add or fix the row in the component index and manifest so the lists count this picture once."),
    (("source target", "gallery target", "catalog", "tier"),
     "Point the component entry at the Swift file and picture that draw it, then run the check again."),
    (("budget", "performance", "took longer"),
     "Make the step cheaper again, then run the check again. If the number stands, ask for a review of the budget."),
    (("header", "comment", "convention"),
     "Fix the header or comment the line names, keeping the reason and no packet or task name."),
    (("recipe", "router"),
     "Open the recipe the finding names and fix the file it points to, then run the check again."),
]

_SUITE_REMEDIES = {
    "DesignTokenExportTests": "The committed token file does not match the Swift tokens. Regenerate tokens.json and commit it beside the Swift change.",
    "DesignSystemConventionTests": "Fix the header or comment the line names, keeping the reason and no packet or task name.",
    "DesignSystemCatalogTests": "Point the component entry at the Swift file and picture that draw it, then run the check again.",
    "DesignSystemManifestTests": "Add or fix the row in the component index and manifest so the lists count this picture once.",
    "ComponentPagesTests": "Run python3 app/design-system/scripts/component-pages.py --apply, then commit the changed page beside the Swift change.",
    "DesignTokenRoleTests": "Make the role read its palette value again, then run the check again.",
    "TranscriberTokenCatalogTests": "Add the token to the catalog with its meaning, then run the check again.",
    "TranscriberColorRolesTests": "Make the colour role read its palette value again, then run the check again.",
    "TranscriberTokenTierTests": "Put the token value in the tier its role map names, then run the check again.",
    "DesignSkillRouterTests": "Open the recipe the finding names and fix the file it points to, then run the check again.",
    "PageCopyTests": "Move the words into the page copy file and read them from there, then run look again.",
    "PerformanceBudgetTests": "Make the step cheaper again, then run the check again. If the number stands, ask for a review of the budget.",
}

_FINDING_RE = re.compile(r"^(?P<file>\S+\.swift):(?P<line>\d+)(?::\d+)?:\s*(?P<message>.*)$")
_SKIP_PREFIXES = ("Test run", "Suite ", "Test ", "◇", "✔", "✘ Test", "started", "passed", "failed after")


def _relative_file(path: str, root: Path) -> str:
    try:
        return str(Path(path).relative_to(root))
    except ValueError:
        marker = "/app/"
        index = path.find(marker)
        if index >= 0:
            return path[index + 1:]
        return path


def sentences_for_output(suite: str, text: str, root: Path) -> tuple[list[str], list[str]]:
    known: list[str] = []
    unknown: list[str] = []
    seen: set[str] = set()
    current: Optional[dict[str, str]] = None

    def flush() -> None:
        nonlocal current
        if current is None:
            return
        message = current["message"].strip()
        lowered = message.lower()
        remedy: Optional[str] = None
        if "error:" in lowered:
            remedy = "Fix this build error, then run check-design again."
        else:
            for keywords, candidate in _REMEDIES:
                if any(word in lowered for word in keywords):
                    remedy = candidate
                    break
            if remedy is None:
                remedy = _SUITE_REMEDIES.get(suite)
        location = f"{current['file']}:{current['line']}"
        if remedy is not None:
            sentence = f"{location}: {remedy}"
            if sentence not in seen:
                seen.add(sentence)
                known.append(sentence)
        else:
            verbatim = f"{location}: {message}"
            if verbatim not in seen:
                seen.add(verbatim)
                unknown.append(verbatim)
        current = None

    for raw_line in text.splitlines():
        line = raw_line.strip().lstrip("✘✔◇􀟈􁁛􀄵 ").strip()
        match = _FINDING_RE.search(line)
        issue_at = re.search(r"recorded an issue at (?P<file>\S+\.swift):(?P<line>\d+)(?::\d+)?:\s*(?P<message>.*)$", line)
        if issue_at:
            flush()
            current = {
                "file": _relative_file(issue_at.group("file"), root),
                "line": issue_at.group("line"),
                "message": issue_at.group("message"),
            }
            continue
        if match:
            flush()
            current = {
                "file": _relative_file(match.group("file"), root),
                "line": match.group("line"),
                "message": match.group("message"),
            }
            continue
        if current is not None and line and not line.startswith(_SKIP_PREFIXES) and "Test run with" not in line:
            current["message"] = (current["message"] + " " + line).strip()
    flush()
    return known, unknown


def command_lane(root: Path) -> int:
    try:
        changes = gather_changes(root)
    except ValueError as error:
        print(f"Lane: amber. The changed files could not be read ({error}). Ask for a review with the sheet.")
        return 0
    entries = load_entries(root)
    _lane, sentences = lane_sentences(changes, entries)
    for sentence in sentences:
        print(sentence)
    return 0


def command_suites(root: Path, show_all: bool) -> int:
    declared = set() if show_all else declared_suites(root)
    for name, _label in NAMED_SUITES:
        if show_all or name in declared:
            print(name)
    return 0


def command_sentences(suite: str, input_path: Path, root: Path) -> int:
    text = input_path.read_text(encoding="utf-8", errors="replace")
    known, unknown = sentences_for_output(suite, text, root)
    for sentence in known:
        print(sentence)
    if unknown:
        print("Not right yet:")
        for line in unknown:
            print(line)
    if not known and not unknown:
        print("Not right yet:")
        tail = [line for line in text.splitlines() if line.strip()][-15:]
        for line in tail:
            print(line.strip())
    return 0


def main(argv: Optional[Sequence[str]] = None) -> int:
    parser = argparse.ArgumentParser(description="Print the design lane and plain sentences for findings.")
    subparsers = parser.add_subparsers(dest="command", required=True)
    lane_parser = subparsers.add_parser("lane")
    lane_parser.add_argument("--root", type=Path, default=Path("."))
    suites_parser = subparsers.add_parser("suites")
    suites_parser.add_argument("--root", type=Path, default=Path("."))
    suites_parser.add_argument("--all", action="store_true")
    label_parser = subparsers.add_parser("label")
    label_parser.add_argument("--suite", required=True)
    sentences_parser = subparsers.add_parser("sentences")
    sentences_parser.add_argument("--suite", required=True)
    sentences_parser.add_argument("--input", type=Path, required=True)
    sentences_parser.add_argument("--root", type=Path, default=Path("."))
    args = parser.parse_args(argv)
    if args.command == "lane":
        return command_lane(args.root.resolve())
    if args.command == "suites":
        return command_suites(args.root.resolve(), args.all)
    if args.command == "label":
        print(suite_label(args.suite))
        return 0
    return command_sentences(args.suite, args.input, args.root.resolve())


if __name__ == "__main__":
    sys.exit(main())
