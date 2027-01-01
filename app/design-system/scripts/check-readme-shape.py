#!/usr/bin/env python3
# ───────────────────────────────────────────────────────────────
# MODULE: README Shape Check
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
"""Check that design system documents stay short enough to scan.

The form and its limits stand in
sk-code--skilled-transcriber/sk-code-app/assets/templates/design-system-readme-template.md.
The check reads the hand-written text only. Generated blocks and code are left
out, because their length follows from the code.

Usage:
    python3 check-readme-shape.py [--root DIR] [PATH ...]

Without a path it reads every part page, layer README, token and helper
README, app page, guide and folder README, and only the links of the front page. It prints one line per fault and exits with 1
when it finds any.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import sys
from pathlib import Path

SWIFT = Path("app/native/sources/native-app")
DOCS = Path("app/design-system")
SENTENCE_WORDS = 22
PARAGRAPH = (2, 40)
BULLET = (2, 35)
CELL_WORDS = 25
LIST_ITEMS = 8

PART = ["When to use it", "Anatomy", "Variants", "Sizes", "States", "Behaviour", "Keyboard and VoiceOver",
        "Properties", "Tokens", "Where it is used", "Notes for engineers"]
PART_OPTIONAL = {"Variants", "Sizes", "Behaviour", "Notes for engineers"}
PAGE = ["What you can do", "Layout", "Window width", "States", "Rules", "Keyboard and VoiceOver",
        "Change this page", "More about this page"]
PAGE_OPTIONAL = {"Window width", "Rules", "Keyboard and VoiceOver", "More about this page"}
TOKEN = ["When to use it", "What it holds", "Rules", "Change it safely"]
TOKEN_OPTIONAL = {"Rules", "Change it safely"}


def home(path: Path) -> Path:
    """Return the path a document stands at, following its link by name.

    A staged tree stands behind a link of its own, so a resolved path can stand
    outside the root it was asked about. Following the link by name keeps the
    document inside the tree that holds it.
    """
    current = Path(os.path.normpath(os.path.abspath(path)))
    for _ in range(40):
        if not current.is_symlink():
            return current
        target = Path(os.readlink(current))
        if not target.is_absolute():
            target = current.parent / target
        current = Path(os.path.normpath(target))
    return current


def documents(root: Path) -> dict[Path, str]:
    """Map every document to its form. A README that is reached by a link too is read once, where it stands."""
    found: dict[Path, str] = {}
    manifest = json.loads((root / DOCS / "components.json").read_text(encoding="utf-8"))
    for part in manifest["components"]:
        if part.get("page"):
            found[home(root / SWIFT / part["page"])] = "part"
    for path in (root / SWIFT / "design-system").rglob("README.md"):
        found.setdefault(home(path), "text")
    for path in (root / DOCS / "components").rglob("*.md"):
        if not path.is_symlink() and home(path) not in found:
            found[home(path)] = "token" if path.name == "README.md" and len(path.relative_to(root / DOCS / "components").parts) == 3 else "text"
    for path in (root / DOCS / "pages").rglob("*.md"):
        is_page = path.name == "README.md" and path.parent.parent == root / DOCS / "pages"
        found[home(path)] = "page" if is_page else "text"
    for path in (root / DOCS / "guides").rglob("*.md"):
        found[home(path)] = "text"
    for folder in ("assets", "scripts", "styles", "tokens"):
        for path in (root / DOCS / folder).rglob("README.md"):
            found[home(path)] = "text"
    return found


def plain(text: str) -> str:
    """Drop what a reader does not read as words: link targets, code marks and emphasis."""
    text = re.sub(r"!?\[((?:[^\[\]]|\[[^\]]*\])*)\]\([^)]*\)", r"\1", text)
    text = re.sub(r"`[^`]*`", "code", text)
    return text.replace("**", "").strip()


def sentences(text: str) -> list[str]:
    """Split plain text after its full stops, question marks and colons that end a line."""
    return [part for part in re.split(r"(?<=[.!?])\s+(?=[A-Z0-9\"“(])", plain(text)) if part]


def shape_faults(text: str, form: str) -> list[tuple[int, str]]:
    """Return each fault with its line number."""
    faults: list[tuple[int, str]] = []
    headings: list[str] = []
    paragraph: list[str] = []
    paragraph_line = items = 0
    title = picture = False
    code = generated = front = False

    def measure(line: int, body: str, kind: str, limit: tuple[int, int]) -> None:
        parts = sentences(body)
        words = sum(len(part.split()) for part in parts)
        if len(parts) > limit[0] or words > limit[1]:
            faults.append((line, f"{kind} has {len(parts)} sentences and {words} words, the most is {limit[0]} and {limit[1]}"))
        for part in parts:
            if len(part.split()) > SENTENCE_WORDS:
                faults.append((line, f"sentence has {len(part.split())} words, the most is {SENTENCE_WORDS}"))

    def close_paragraph() -> None:
        if paragraph:
            body = " ".join(paragraph)
            if body.startswith("**"):
                faults.append((paragraph_line, "paragraph starts with a bold label, write a heading"))
            measure(paragraph_line, body, "paragraph", PARAGRAPH)
            paragraph.clear()

    for number, line in enumerate(text.split("\n") + [""], 1):
        stripped = line.strip()
        if number == 1 and stripped == "---":
            front = True
            continue
        if front:
            front = stripped != "---"
            continue
        if stripped.startswith("```"):
            close_paragraph()
            code = not code
            continue
        if re.match(r"<!-- component-pages:[\w-]+:(start|end) -->", stripped):
            close_paragraph()
            generated = stripped.endswith(":start -->")
            continue
        if code or generated or stripped.startswith("<!--"):
            continue
        if not stripped or stripped == "---":
            close_paragraph()
            continue
        heading = re.match(r"(#+) (.+)", stripped)
        bullet = re.match(r"(?:[-*]|\d+\.) (.+)", stripped)
        if heading or bullet or stripped.startswith("|") or stripped.startswith("!["):
            close_paragraph()
        if ";" in plain(stripped) or "—" in plain(stripped):
            faults.append((number, "semicolon or em dash, write two sentences"))
        if heading:
            items = 0
            level = len(heading[1])
            title = title or level == 1
            if level == 2:
                headings.append(re.sub(r"^\d+\. ", "", heading[2]))
            if level > 3:
                faults.append((number, "heading below level three"))
        elif bullet:
            items += 1
            if items == LIST_ITEMS + 1:
                faults.append((number, f"more than {LIST_ITEMS} bullets under one heading, split them by subheadings"))
            measure(number, bullet[1], "bullet", BULLET)
        elif stripped.startswith("|"):
            for cell in re.split(r"(?<!\\)\|", stripped.strip("|")):
                if len(plain(cell).split()) > CELL_WORDS:
                    faults.append((number, f"table cell has {len(plain(cell).split())} words, the most is {CELL_WORDS}"))
        elif stripped.startswith("!["):
            picture = picture or not headings
        else:
            if not paragraph:
                paragraph_line = number
            paragraph.append(stripped)
    if not title:
        faults.append((1, "no title"))
    order, optional = {"part": (PART, PART_OPTIONAL), "page": (PAGE, PAGE_OPTIONAL),
                       "token": (TOKEN, TOKEN_OPTIONAL)}.get(form, ([], set()))
    if order:
        faults += [(1, f"section {name} is missing") for name in order if name not in headings and name not in optional]
        faults += [(1, f"section {name} is not in the template") for name in headings if name not in order]
        known = [name for name in headings if name in order]
        if known != sorted(known, key=order.index):
            faults.append((1, "sections stand in another order than the template"))
    if form in ("part", "page") and not picture:
        faults.append((1, "no picture before the first section"))
    return sorted(faults)


def dead_links(path: Path) -> list[tuple[int, str]]:
    """Name each relative link of a document, generated ones too, whose target does not stand."""
    faults, code = [], False
    for number, line in enumerate(path.read_text(encoding="utf-8").split("\n"), 1):
        code ^= line.strip().startswith("```")
        for target in [] if code else re.findall(r"\]\(([^)#\s]+)", re.sub(r"`[^`]*`", "", line)):
            if not re.match(r"[a-z]+:", target) and not (path.parent / target).exists():
                faults.append((number, f"link to {target} leads nowhere"))
    return faults


def main(argv: list[str] | None = None) -> int:
    """Check the given documents, or all of them."""
    parser = argparse.ArgumentParser(description="Check the shape of design system documents.")
    parser.add_argument("--root", default=None, help="Repository root")
    parser.add_argument("paths", nargs="*", help="Documents to check")
    args = parser.parse_args(argv)
    root = Path(args.root).resolve() if args.root else Path(__file__).resolve().parents[3]
    known = {home(path): form for path, form in documents(root).items()}
    chosen = [home(Path(path)) for path in args.paths] or sorted([*known, root / DOCS / "README.md"])
    faults = failed = 0
    for path in chosen:
        found = dead_links(path)
        if path != root / DOCS / "README.md":
            found = sorted(found + shape_faults(path.read_text(encoding="utf-8"), known.get(path, "text")))
        failed += bool(found)
        faults += len(found)
        shown = path.relative_to(root) if path.is_relative_to(root) else path
        for line, fault in found:
            print(f"{shown}:{line}: {fault}")
    print(f"documents {len(chosen)} with faults {failed} issues {faults}")
    return 1 if faults else 0


if __name__ == "__main__":
    sys.exit(main())
