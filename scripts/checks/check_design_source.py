#!/usr/bin/env python3
# ───────────────────────────────────────────────────────────────
# MODULE: Check Design Source
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
"""Five source rules of the design system, read from the Swift text in seconds.

Tiers: an atom names no molecule or organism type, a molecule names no organism type.
Zoom: no length is scaled twice. A theme length and every `rem()` already follow the zoom,
so `rem()` or `font(size:)` around one draws it at the square of the zoom: at 150 percent
2.25 times its size. No switch takes a control size that follows the zoom either.
Documents: no design system page names an ink the theme no longer has.
Tokens: every value a token file declares is named by the app or by a test.
Rules: a one point rule in a border colour is a TranscriberDivider, never its own Rectangle.

Usage: python3 -I scripts/checks/check_design_source.py [app folder, default app]
Prints each finding and `design-source issues N`. Exit 0 when N is 0, 1 otherwise.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

TIERS = ("atoms", "molecules", "organisms")

# ── Tiers ───────────────────────────────────────────────────────

TIER_TYPE = re.compile(
    r"^\s*(?:public |internal |fileprivate |private )?(?:final |indirect )?"
    r"(?:struct|enum|class|actor)\s+(Transcriber\w+)", re.M)


def tier_of(path: str) -> int | None:
    for index, tier in enumerate(TIERS):
        if path.startswith(f"design-system/{tier}/"):
            return index
    return None


def tier_findings(sources: dict[str, str]) -> list[str]:
    """Every name of a higher tier type in a design-system source, comment-only lines left out."""
    owner: dict[str, int] = {}
    for path, text in sources.items():
        tier = tier_of(path)
        if tier is not None:
            for name in TIER_TYPE.findall(text):
                owner.setdefault(name, tier)
    findings = []
    for path, text in sorted(sources.items()):
        tier = tier_of(path)
        if tier is None:
            continue
        code = "\n".join(line for line in text.split("\n") if not line.strip().startswith("//"))
        higher = sorted({word for word in re.findall(r"\w+", code) if owner.get(word, -1) > tier})
        if higher:
            findings.append(f"tier {path}: a {TIERS[tier][:-1]} uses {', '.join(higher)}")
    return findings


# ── Double scaling ──────────────────────────────────────────────


def uncommented(text: str) -> list[str]:
    return [line.split("//", 1)[0] for line in text.split("\n")]


def declares_type(line: str) -> bool:
    return any(word in line for word in ("enum", "struct", "class", "extension", "actor"))


OWNER = re.compile(r"^\s*(?:(?:private|fileprivate|public|internal|final|indirect|@MainActor)\s+)*"
                   r"(?:enum|struct|class|extension|actor)\s+([A-Z][\w.]*)")
COMPUTED = re.compile(r"\bvar\s+(\w+)\s*:\s*CGFloat\s*\{(.*)$")
STORED = re.compile(r"\b(?:let|var)\s+(\w+)(?:\s*:\s*CGFloat)?\s*=(?!=)\s*(.*)$")


def whole_value(start: str, index: int, lines: list[str]) -> str:
    """A stored value with the lines after it while it is empty, open or ends in an operator."""
    def balance(text: str) -> int:
        return text.count("(") + text.count("[") - text.count(")") - text.count("]")

    value = start.strip(" \t")
    depth = balance(value)
    for line in lines[index + 1:]:
        line = line.strip(" \t")
        dangling = value == "" or value[-1] in "?:+-*/=,"
        continued = line.startswith(("?", ":", "+ ", "- ", "* ", "/ ", "&&", "||"))
        if not (depth > 0 or dangling or continued):
            break
        value = line if value == "" else value + " " + line
        depth += balance(line)
    return value


def direct_rem(value: str) -> bool:
    """Whether `rem()` is the value or one of its terms, not an argument of another call."""
    calls: list[bool] = []
    word = ""
    for c in value:
        if c == "(":
            if word == "rem" and True not in calls:
                return True
            calls.append(word not in ("", "max", "min", "CGFloat"))
        elif c == ")" and calls:
            calls.pop()
        word = word + c if (c.isalnum() or c == "_") else ""
    return False


def length_declarations(sources: dict[str, str]) -> list[tuple[str, str, str, str]]:
    """(owner, name, expression, file) of every length a source declares."""
    found = []
    for file, text in sources.items():
        lines = uncommented(text)
        owners: list[tuple[str, int]] = []
        depth = 0
        for index, line in enumerate(lines):
            if declares_type(line) and (m := OWNER.search(line)):
                owners.append((m[1], depth))
            owner = owners[-1][0] if owners else ""
            if "CGFloat" in line and (m := COMPUTED.search(line)):
                body = m[2]
                still_open = 1 + body.count("{") - body.count("}")
                after = index + 1
                while still_open > 0 and after < len(lines):
                    body += " " + lines[after]
                    still_open += lines[after].count("{") - lines[after].count("}")
                    after += 1
                found.append((owner, m[1], body, file))
            elif ("let" in line or "var" in line) and "=" in line and (m := STORED.search(line)):
                value = whole_value(m[2], index, lines)
                if direct_rem(value) or "(" not in value:
                    found.append((owner, m[1], value, file))
            depth += line.count("{") - line.count("}")
            while owners and depth <= owners[-1][1] and "}" in line:
                owners.pop()
    return found


REM_CALL = re.compile(r"(?<![\w])rem\(")
QUALIFIED = re.compile(r"(?<![\w.])(?:[A-Z]\w*|metrics)(?:\.\w+)+")
OWN = re.compile(r"(?<![\w.])[Ss]elf\.")
BARE = re.compile(r"(?<![\w.])([a-z]\w*)\b(?![\w.(:])")


class ScaledLengths:
    """The names that hold a scaled length: `Type.name` anywhere, a bare name in its own file."""

    def __init__(self, sources: dict[str, str]):
        declarations = length_declarations(sources)
        self.qualified: set[str] = set()
        self.local: dict[str, set[str]] = {}
        self.declared = {f"{file}/{owner}.{name}" for owner, name, _, file in declarations}
        grew = True
        while grew:
            grew = False
            for owner, name, expression, file in declarations:
                if self.scaled(expression, file, owner):
                    here = self.local.setdefault(file, set())
                    if f"{owner}.{name}" not in self.qualified or name not in here:
                        self.qualified.add(f"{owner}.{name}")
                        here.add(name)
                        grew = True

    def scaled(self, expression: str, file: str, owner: str | None = None) -> bool:
        if REM_CALL.search(expression):
            return True
        for m in QUALIFIED.finditer(expression):
            parts = ["TranscriberMetrics" if p == "metrics" else p for p in m[0].split(".")]
            if any(f"{a}.{b}" in self.qualified for a, b in zip(parts, parts[1:])):
                return True
        for m in BARE.finditer(OWN.sub("", expression)):
            name = m[1]
            if owner is not None and f"{file}/{owner}.{name}" in self.declared:
                if f"{owner}.{name}" in self.qualified:
                    return True
            elif name in self.local.get(file, ()):
                return True
        return False


SCALING_CALL = re.compile(r"(?<![\w])(?<!func )(rem\(|(?:font|nativeFont|TranscriberTextFont)\(\s*size:)")


def argument(code: str, start: int, first_only: bool) -> str:
    depth, index = 1, start
    while index < len(code):
        c = code[index]
        if c in "([":
            depth += 1
        if c in ")]":
            depth -= 1
        if depth == 0 or (first_only and depth == 1 and c == ","):
            break
        index += 1
    return code[start:index]


def scaled_twice(sources: dict[str, str]) -> dict[str, int]:
    """Calls per file whose argument is already scaled, read through named lengths."""
    names = ScaledLengths(sources)
    counts: dict[str, int] = {}
    for file, text in sources.items():
        code = "\n".join(uncommented(text))
        for m in SCALING_CALL.finditer(code):
            if names.scaled(argument(code, m.end(), m[0] != "rem("), file):
                counts[file] = counts.get(file, 0) + 1
    return counts


# The written forms over a theme length, and an avatar that scales its own size.
THEME_TWICE = re.compile(r"(\brem\([^)]*|\bfont\(size: *[^),]*)TranscriberTheme\.(spacing|corner|glyph|control|focusRing|page)"
                         r"|\bTranscriberAvatar\([^)]*size: *rem\(")
SWITCH_TWICE = re.compile(r"\.toggleStyle\(\.transcriber(Compact)?Switch\)(\s*\.[a-zA-Z]+\([^\n]*\))*?\s*"
                          r"\.controlSize\(TranscriberTheme\.controlSize")


def theme_twice(sources: dict[str, str]) -> dict[str, int]:
    counts: dict[str, int] = {}
    for file, text in sources.items():
        hits = sum(1 for line in text.split("\n") if THEME_TWICE.search(line))
        if hits:
            counts[file] = hits
    return counts


def zoom_findings(sources: dict[str, str]) -> list[str]:
    findings = [f"scaled twice {file}: {count}" for file, count in sorted(scaled_twice(sources).items())]
    findings += [f"theme length scaled twice {file}: {count}" for file, count in sorted(theme_twice(sources).items())]
    findings += [f"switch sized twice {file}" for file, text in sorted(sources.items()) if SWITCH_TWICE.search(text)]
    return findings


# ── Hand-drawn rules ────────────────────────────────────────────

HAND_RULE = re.compile(
    r"(?:Rectangle\(\)\s*\.fill\(TranscriberTheme\.(?:listHairline|surfaceBorder)\)"
    r"|(?<![\w.(])TranscriberTheme\.(?:listHairline|surfaceBorder))"
    r"\s*\.frame\((?:width|height):\s*(?:1|TranscriberTheme\.hairline)\b")
# Files that still draw their own, with how many. A count may fall and never rise.
HAND_RULES_LEFT = {
    "calendar-integration-views.swift": 2,
    "calendar-month-view.swift": 3,
    "calendar-page-view.swift": 1,
    "calendar-screen-grid-view.swift": 2,
    "calendar-screen-head.swift": 1,
    "calendar-screen-month-view.swift": 2,
    "calendar-screen-strip-view.swift": 1,
    "calendar-screen.swift": 2,
    "calendar-week-view.swift": 3,
    "chat-page-view.swift": 1,
    "chat-popover-chrome.swift": 6,
    "design-system/molecules/notice.swift": 1,
    "design-system/organisms/editable-table.swift": 1,
    "design-system/organisms/sidebar-view.swift": 3,
    "meeting-chat-view.swift": 2,
    "meeting-detail-view.swift": 4,
    "meeting-templates-blocks-view.swift": 2,
    "meeting-templates-view.swift": 3,
    "meetings-week-view.swift": 2,
    "models-compare-view.swift": 1,
    "notes-block-editor.swift": 2,
    "person-card-view.swift": 1,
}


def hand_rule_findings(sources: dict[str, str]) -> list[str]:
    findings = []
    for file, text in sorted(sources.items()):
        count = len(HAND_RULE.findall("\n".join(uncommented(text))))
        if count > HAND_RULES_LEFT.get(file, 0):
            findings.append(f"hand-drawn rule {file}: {count}, use TranscriberDivider")
    return findings


# ── Unused tokens ───────────────────────────────────────────────

TOKEN = re.compile(r"^\s*static\s+(?:let|var)\s+(\w+)", re.M)


def unused_token_findings(sources: dict[str, str], tests: dict[str, str]) -> list[str]:
    """A token the catalog lists counts as named, because the catalog reads its value."""
    words: dict[str, int] = {}
    for text in [*sources.values(), *tests.values()]:
        for word in re.findall(r"\w+", "\n".join(uncommented(text))):
            words[word] = words.get(word, 0) + 1
    findings = []
    for file, text in sorted(sources.items()):
        if file.startswith("design-system/tokens/") and not file.endswith("token-catalog.swift"):
            for name in TOKEN.findall("\n".join(uncommented(text))):
                if words.get(name, 0) <= 1:
                    findings.append(f"unused token {file}: {name}")
    return findings


# ── Inks the documents name ─────────────────────────────────────

INK = re.compile(r"`(text[A-Z]\w*)`")
# Pages that still name a removed ink, with how often. A count may fall and never rise.
INKS_LEFT = {
    "components/atoms/key-cap/README.md": 2,
    "components/molecules/notice/README.md": 2,
    "components/organisms/date-field/README.md": 1,
    "components/organisms/notch-instruction/README.md": 2,
    "components/organisms/pop-up-button/README.md": 1,
}


def missing_ink_findings(sources: dict[str, str], documents: dict[str, str]) -> list[str]:
    """A page that names an ink tells a reader to use it, so the name must be in the code."""
    names = {w for text in sources.values() for w in re.findall(r"\btext[A-Z]\w*", "\n".join(uncommented(text)))}
    findings = []
    for file, text in sorted(documents.items()):
        missing = [name for name in INK.findall(text) if name not in names]
        if len(missing) > INKS_LEFT.get(file, 0):
            findings.append(f"removed ink {file}: {len(missing)}, {', '.join(sorted(set(missing)))}")
    return findings


def read_documents(app: Path) -> dict[str, str]:
    root = app / "design-system"
    return {str(p.relative_to(root)): p.read_text(encoding="utf-8") for p in sorted(root.rglob("*.md"))}


def read_tests(app: Path) -> dict[str, str]:
    root = app / "native/tests"
    return {str(p.relative_to(root)): p.read_text(encoding="utf-8") for p in sorted(root.rglob("*.swift"))}


def read_sources(app: Path) -> dict[str, str]:
    root = app / "native/sources/native-app"
    return {str(p.relative_to(root)): p.read_text(encoding="utf-8") for p in sorted(root.rglob("*.swift"))}


def main(argv: list[str]) -> int:
    app = Path(argv[1] if len(argv) > 1 else "app")
    sources = read_sources(app)
    if not sources:
        print(f"design-source: no Swift sources under {app}/native/sources/native-app")
        return 1
    findings = tier_findings(sources) + zoom_findings(sources) + hand_rule_findings(sources)
    findings += unused_token_findings(sources, read_tests(app))
    findings += missing_ink_findings(sources, read_documents(app))
    for finding in findings:
        print(finding)
    print(f"design-source files {len(sources)} issues {len(findings)}")
    return 1 if findings else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
