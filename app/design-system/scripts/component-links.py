#!/usr/bin/env python3
# ───────────────────────────────────────────────────────────────
# MODULE: Component Links
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
"""Keep the browsable folders that show every part and page beside its code and picture.

app/design-system/components/ holds one folder per layer and one folder per
part, with the part's README, Swift code and gallery picture together.
app/design-system/pages/ holds one folder per app page, with its README, its
Swift files under code/ and its pictures under screenshots/. pages.json names
the files of each page as patterns.

Code and pictures are relative links, so the sources stay in one place and a
change to a source shows here at once. The README of a part is written here from
the page beside its Swift file, with every relative link pointing from this
folder, because an editor reads those links from the folder it opened. The first
line of such a file names its source, and a hand edit in it is a problem.

Any other Markdown file belongs to its folder alone. The scripts never change or
remove it, and an own README.md stands in place of the written one.

Usage:
    python3 component-links.py [--root DIR] [--check]
    python3 component-links.py [--root DIR] --apply

The default mode is --check, which writes nothing and exits with 1 when a
link or a written README is missing, stale or broken. --apply creates, repairs
and removes both. It never replaces or removes a real file: a real file that is no Markdown is
named as a problem.
component-pages.py runs the same two modes, so one command covers both.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import sys
from pathlib import Path

SWIFT_ROOT = Path("app/native/sources/native-app")
PICTURES = Path("app/assets/screenshots/components/dark")
MANIFEST = Path("app/design-system/components.json")
LINKS = Path("app/design-system/components")
SCREENS = Path("app/assets/screenshots/screens/dark")
PAGES = Path("app/design-system/pages")
PAGE_MANIFEST = PAGES / "pages.json"
LAYERS = ("atoms", "molecules", "organisms", "tokens")
WRITTEN = "<!-- Written by component-links.py. Edit the source in its place: "


def wanted_links(root: Path) -> dict[Path, Path]:
    """Map each link to its source, both relative to the repository root."""
    wanted: dict[Path, Path] = {}
    covered: set[Path] = set()
    manifest = json.loads((root / MANIFEST).read_text(encoding="utf-8"))
    for part in manifest["components"]:
        if not part.get("page"):
            continue
        page = SWIFT_ROOT / part["page"]
        code = SWIFT_ROOT / part["file"]
        folder = LINKS / page.parent.name / page.stem
        wanted[folder / "README.md"] = page
        wanted[folder / code.name] = code
        covered.add(code)
        if part.get("gallery"):
            picture = PICTURES / f"{part['gallery']}.png"
            wanted[folder / picture.name] = picture
    for layer in LAYERS:
        source = SWIFT_ROOT / "design-system" / layer
        if (root / source / "README.md").is_file():
            wanted[LINKS / layer / "README.md"] = source / "README.md"
        for code in sorted((root / source).glob("*.swift")):
            relative = source / code.name
            # A token file or a helper has no page, so the layer README explains it.
            if relative not in covered:
                folder = LINKS / layer / code.stem
                wanted.setdefault(folder / code.name, relative)
                if (root / source / "README.md").is_file():
                    wanted.setdefault(folder / "README.md", source / "README.md")
                picture = PICTURES / f"{layer}-{code.stem}.png"
                if (root / picture).is_file():
                    wanted[folder / picture.name] = picture
    for page in load_pages(root):
        for kind, source in (("code", SWIFT_ROOT), ("screenshots", SCREENS)):
            for pattern in page.get(kind, []):
                for path in (root / source).glob(pattern):
                    wanted[PAGES / page["folder"] / kind / path.name] = path.relative_to(root)
    return wanted


def load_pages(root: Path) -> list[dict]:
    """Read the page manifest. A tree without one has no page folders."""
    path = root / PAGE_MANIFEST
    return json.loads(path.read_text(encoding="utf-8"))["pages"] if path.is_file() else []


def page_problems(root: Path) -> list[str]:
    """Name each page without its README and each pattern that finds no file."""
    problems = []
    for page in load_pages(root):
        folder = PAGES / page["folder"]
        if not (root / folder / "README.md").is_file():
            problems.append(f"missing page {folder / 'README.md'}")
        for kind, source in (("code", SWIFT_ROOT), ("screenshots", SCREENS)):
            for pattern in page.get(kind, []):
                if not any((root / source).glob(pattern)):
                    problems.append(f"no file for {kind} pattern {pattern} of {folder}")
    return problems


def standing_files(root: Path) -> set[Path]:
    """List every file and link under both folders, without following links."""
    found: set[Path] = set()
    for top in (LINKS, PAGES):
        for folder, folders, files in os.walk(root / top):
            linked = [name for name in folders if (Path(folder) / name).is_symlink()]
            for name in files + linked:
                if name != ".DS_Store":
                    found.add((Path(folder) / name).relative_to(root))
    return found


def is_own_document(path: Path) -> bool:
    """A real Markdown file without the first line of a written one belongs to the folder itself."""
    return path.suffix == ".md" and path.is_file() and not path.is_symlink() and not is_written(path)


def is_written(path: Path) -> bool:
    """Say whether this script wrote the document from a source elsewhere."""
    return (path.suffix == ".md" and path.is_file() and not path.is_symlink()
            and path.read_text(encoding="utf-8").startswith(WRITTEN))


def written_text(root: Path, link: Path, source: Path, wanted: dict[Path, Path]) -> str:
    """Give the source text with each relative link pointing from the folder of `link`."""
    shown: dict[str, list[Path]] = {}
    for entry, origin in wanted.items():
        shown.setdefault(origin.as_posix(), []).append(entry)

    def point(match: re.Match) -> str:
        target, anchor = match[1], match[2]
        if re.match(r"[a-z]+:", target):
            return match[0]
        origin = os.path.normpath(source.parent / target)
        beside = [entry for entry in shown.get(origin, []) if entry.parent == link.parent]
        # Another part opens in its own folder. Any other file opens where it stands.
        parts = sorted(shown.get(origin, []), key=lambda entry: len(entry.parts)) if origin.endswith(".md") else []
        place = (beside or parts or [Path(origin)])[0]
        return f"]({os.path.relpath(place, link.parent)}{anchor})"

    text = re.sub(r"\]\(([^)#\s]+)(#[^)\s]*|)\)", point, (root / source).read_text(encoding="utf-8"))
    return f"{WRITTEN}{os.path.relpath(source, link.parent)} -->\n{text}"


def link_problems(root: Path) -> list[str]:
    """Name each missing, stale, broken or unexpected entry."""
    wanted = wanted_links(root)
    problems = []
    for link, source in sorted(wanted.items()):
        path = root / link
        if not (root / source).is_file():
            problems.append(f"missing source {source} for {link}")
        elif is_own_document(path):
            continue
        elif link.suffix == ".md":
            if not path.is_file() or path.is_symlink():
                problems.append(f"missing README {link}")
            elif path.read_text(encoding="utf-8") != written_text(root, link, source, wanted):
                problems.append(f"stale README {link}, edit {source} and run --apply")
        elif not path.is_symlink():
            problems.append(f"{'real file' if path.exists() else 'missing link'} {link}")
        elif os.readlink(path) != os.path.relpath(source, link.parent):
            problems.append(f"stale link {link}")
    for path in sorted(standing_files(root) - set(wanted) - {PAGE_MANIFEST}):
        if not is_own_document(root / path):
            problems.append(f"unexpected {path}")
    return problems + page_problems(root)


def apply_links(root: Path) -> int:
    """Bring the links in line with the sources and return how many changed."""
    wanted = wanted_links(root)
    changed = 0
    for path in sorted(standing_files(root) - set(wanted)):
        if (root / path).is_symlink() or is_written(root / path):
            (root / path).unlink()
            changed += 1
    for link, source in wanted.items():
        path = root / link
        target = os.path.relpath(source, link.parent)
        if link.suffix == ".md":
            if is_own_document(path) or not (root / source).is_file():
                continue
            text = written_text(root, link, source, wanted)
            if is_written(path) and path.read_text(encoding="utf-8") == text:
                continue
            if path.is_symlink():
                path.unlink()
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text, encoding="utf-8")
            changed += 1
            continue
        if path.is_symlink():
            if os.readlink(path) == target:
                continue
            path.unlink()
        elif path.exists():
            continue
        path.parent.mkdir(parents=True, exist_ok=True)
        path.symlink_to(target)
        changed += 1
    for top in (LINKS, PAGES):
        for folder, _folders, _files in os.walk(root / top, topdown=False):
            if not os.listdir(folder):
                os.rmdir(folder)
    return changed


def main(argv: list[str] | None = None) -> int:
    """Run the check or the repair."""
    parser = argparse.ArgumentParser(description="Keep the design system link folders.")
    parser.add_argument("--root", default=None, help="Repository root")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--check", action="store_true", help="Report problems only")
    mode.add_argument("--apply", action="store_true", help="Create, repair and remove links")
    args = parser.parse_args(argv)
    root = Path(args.root).resolve() if args.root else Path(__file__).resolve().parents[3]
    if args.apply:
        print(f"changed {apply_links(root)} links")
    problems = link_problems(root)
    for problem in problems:
        print(problem)
    print(f"links {len(wanted_links(root))} issues {len(problems)}")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
