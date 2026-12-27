#!/usr/bin/env python3
# ───────────────────────────────────────────────────────────────
# MODULE: Component Links
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
"""Keep the browsable folders that show every part and page with its README, code and picture.

app/design-system/components/ holds one folder per layer and one folder per
part. app/design-system/pages/ holds one folder per app page, with its README,
its Swift files under code/ and its pictures under screenshots/. pages.json
names the files of each page as patterns.

The README of a part and every picture live in these folders as real files,
because GitHub shows no picture that is reached through a link. The place beside
the Swift file and the picture library hold relative links back to them, so
each stands once. Only the Swift code is a link here.

A picture that a second page shows is a link in that folder. A README names the
real file in each of its links, so code, picture and page open on GitHub too.

Usage:
    python3 component-links.py [--root DIR] [--check]
    python3 component-links.py [--root DIR] --apply

The default mode is --check, which writes nothing and exits with 1 when a
file stands on the wrong side, a link is missing or stale, or a README reaches a
file through a link. --apply repairs all of these. A picture that a picture run
wrote into the library as a real file is newer, so it takes the place of the one
here. Two different READMEs of one part are never merged: both are named.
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
MARKDOWN_LINK = re.compile(r"\]\(([^)#\s]+)(#[^)\s]*|)\)")
HTML_IMAGE = re.compile(r'(<img\b[^>]*\bsrc=")([^"]+)(")')


# ───────────────────────────────────────────────────────────────
# 1. WHERE EACH FILE STANDS
# ───────────────────────────────────────────────────────────────


def layout(root: Path) -> tuple[dict[Path, Path], dict[Path, Path]]:
    """Name every original and every link, all relative to the repository root.

    The first map leads from the place in the sources to the original in these
    folders. The second leads from each other entry of these folders to the file it shows.
    """
    originals: dict[Path, Path] = {}
    links: dict[Path, Path] = {}

    def show(entry: Path, source: Path) -> None:
        if originals.setdefault(source, entry) != entry:
            links[entry] = originals[source]

    covered: set[Path] = set()
    manifest = json.loads((root / MANIFEST).read_text(encoding="utf-8"))
    for part in manifest["components"]:
        if not part.get("page"):
            continue
        page = SWIFT_ROOT / part["page"]
        code = SWIFT_ROOT / part["file"]
        folder = LINKS / page.parent.name / page.stem
        show(folder / "README.md", page)
        links[folder / code.name] = code
        covered.add(code)
        if part.get("gallery"):
            show(folder / f"{part['gallery']}.png", PICTURES / f"{part['gallery']}.png")
    for layer in LAYERS:
        source = SWIFT_ROOT / "design-system" / layer
        if os.path.lexists(root / source / "README.md") or (root / LINKS / layer / "README.md").is_file():
            show(LINKS / layer / "README.md", source / "README.md")
        for code in sorted((root / source).glob("*.swift")):
            relative = source / code.name
            # A token file or a helper has no page beside its code, so its README stands here alone.
            if relative not in covered:
                folder = LINKS / layer / code.stem
                links[folder / code.name] = relative
                picture = PICTURES / f"{layer}-{code.stem}.png"
                if os.path.lexists(root / picture) or (root / folder / picture.name).is_file():
                    show(folder / picture.name, picture)
    for page in load_pages(root):
        folder = PAGES / page["folder"]
        for pattern in page.get("code", []):
            for path in sorted((root / SWIFT_ROOT).glob(pattern)):
                links[folder / "code" / path.name] = path.relative_to(root)
        for pattern in page.get("screenshots", []):
            for path in sorted((root / SCREENS).glob(pattern)):
                show(folder / "screenshots" / path.name, path.relative_to(root))
    return originals, links


def load_pages(root: Path) -> list[dict]:
    """Read the page manifest. A tree without one has no page folders."""
    path = root / PAGE_MANIFEST
    return json.loads(path.read_text(encoding="utf-8"))["pages"] if path.is_file() else []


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


def is_real(path: Path) -> bool:
    """Say whether a file stands here itself and is no link."""
    return path.is_file() and not path.is_symlink()


def documents(root: Path) -> list[Path]:
    """List the documents whose links and pictures a reader opens on GitHub."""
    found = [root / "README.md", root / "app/README.md"]
    found += sorted((root / MANIFEST).parent.rglob("*.md"))
    found += [root / library.parent / "index.md" for library in (PICTURES, SCREENS)]
    return [path for path in found if is_real(path)]


# ───────────────────────────────────────────────────────────────
# 2. LINKS INSIDE A DOCUMENT
# ───────────────────────────────────────────────────────────────


def repointed(root: Path, text: str, written_for: Path, stands_in: Path) -> str:
    """Point each relative link of a text at the real file, as seen from `stands_in`.

    `written_for` is the folder the links were written for. A text that stays in its
    folder keeps every link that already names a real file.
    """
    base = root.resolve()

    def place(target: str) -> str:
        if re.match(r"[a-z]+:|/", target):
            return target
        origin = root / os.path.normpath(written_for / target)
        real = origin
        if origin.is_file() and origin.resolve() != base / origin.relative_to(root):
            real = root / origin.resolve().relative_to(base)
        elif written_for == stands_in:
            return target
        slash = "/" if target.endswith("/") else ""
        return os.path.relpath(real, root / stands_in) + slash

    text = MARKDOWN_LINK.sub(lambda m: f"]({place(m[1])}{m[2]})", text)
    return HTML_IMAGE.sub(lambda m: m[1] + place(m[2]) + m[3], text)


def block_for_folder(root: Path, text: str, page: Path) -> str:
    """Give a generated block of the page beside a Swift file with the links its folder needs."""
    path = root / page
    if not path.is_symlink():
        return text
    home = path.resolve().relative_to(root.resolve())
    return repointed(root, text, page.parent, home.parent)


# ───────────────────────────────────────────────────────────────
# 3. CHECK
# ───────────────────────────────────────────────────────────────


def link_problems(root: Path) -> list[str]:
    """Name each file on the wrong side, each bad link and each document that needs one."""
    originals, links = layout(root)
    problems = []
    for source, original in sorted(originals.items()):
        if is_real(root / source) and is_real(root / original) and source.suffix == ".md":
            problems.append(f"two READMEs, {source} and {original}. Keep the words of both in the second and remove the first")
        elif not is_real(root / original):
            problems.append(f"missing original {original}")
        elif is_real(root / source):
            problems.append(f"picture not filed yet {source}, run --apply")
        elif not points_at(root, source, original):
            problems.append(f"missing or stale link {source}")
    for link, target in sorted(links.items()):
        if not (root / target).is_file():
            problems.append(f"missing source {target} for {link}")
        elif is_real(root / link):
            problems.append(f"real file {link}")
        elif not points_at(root, link, target):
            problems.append(f"missing or stale link {link}")
    known = set(originals.values()) | set(links) | {PAGE_MANIFEST}
    for path in sorted(standing_files(root) - known):
        if not (path.suffix == ".md" and is_real(root / path)):
            problems.append(f"unexpected {path}")
    for folder in sorted({link.parent for link in links if link.is_relative_to(LINKS)}):
        if not is_real(root / folder / "README.md") and folder / "README.md" not in originals.values():
            problems.append(f"missing README {folder / 'README.md'}")
    for path in documents(root):
        folder = path.parent.relative_to(root)
        text = path.read_text(encoding="utf-8")
        if repointed(root, text, folder, folder) != text:
            problems.append(f"{path.relative_to(root)} reaches a file through a link, run --apply")
    return problems + page_problems(root)


def points_at(root: Path, link: Path, target: Path) -> bool:
    """Say whether the link leads straight to the target by a relative path."""
    path = root / link
    return path.is_symlink() and os.readlink(path) == os.path.relpath(target, link.parent)


def page_problems(root: Path) -> list[str]:
    """Name each page without its README and each pattern that finds no file."""
    problems = []
    for page in load_pages(root):
        folder = PAGES / page["folder"]
        if not is_real(root / folder / "README.md"):
            problems.append(f"missing page {folder / 'README.md'}")
        for kind, source in (("code", SWIFT_ROOT), ("screenshots", SCREENS)):
            for pattern in page.get(kind, []):
                if not any((root / source).glob(pattern)):
                    problems.append(f"no file for {kind} pattern {pattern} of {folder}")
    return problems


# ───────────────────────────────────────────────────────────────
# 4. REPAIR
# ───────────────────────────────────────────────────────────────


def move(root: Path, old: Path, new: Path) -> None:
    """Move a real file, and make the folder it goes to."""
    (root / new).parent.mkdir(parents=True, exist_ok=True)
    os.replace(root / old, root / new)


def set_link(root: Path, link: Path, target: Path) -> bool:
    """Make a relative link and say whether something changed. A real file stays."""
    path = root / link
    if points_at(root, link, target) or is_real(path):
        return False
    path.unlink(missing_ok=True)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.symlink_to(os.path.relpath(target, link.parent))
    return True


def apply_links(root: Path) -> int:
    """Bring originals, links and documents in line and return how many changed."""
    originals, links = layout(root)
    changed = 0
    moved: dict[Path, Path] = {}
    for source, original in originals.items():
        here, there = root / source, root / original
        if is_real(here):
            if source.suffix == ".md" and is_real(there):
                continue
            if there.is_symlink():
                there.unlink()
            move(root, source, original)
            moved[original] = source.parent
        elif here.is_symlink() and not is_real(there) and here.is_file():
            # The part or page has another folder now, so its original follows.
            if there.is_symlink():
                there.unlink()
            old = here.resolve().relative_to(root.resolve())
            move(root, old, original)
            moved[original] = old.parent
        if is_real(there):
            changed += set_link(root, source, original)
    for link, target in links.items():
        changed += set_link(root, link, target)
    known = set(originals.values()) | set(links) | {PAGE_MANIFEST}
    for path in sorted(standing_files(root) - known):
        if (root / path).is_symlink():
            (root / path).unlink()
            changed += 1
        elif path.suffix == ".png":
            # A picture no page asks for any more goes back to the library.
            for library in (PICTURES, SCREENS):
                if points_at(root, library / path.name, path):
                    move(root, path, library / path.name)
                    changed += 1
    for path in documents(root):
        relative = path.relative_to(root)
        text = path.read_text(encoding="utf-8")
        new = repointed(root, text, moved.get(relative, relative.parent), relative.parent)
        if new != text:
            path.write_text(new, encoding="utf-8")
            changed += 1
    for top in (LINKS, PAGES):
        for folder, _folders, _files in os.walk(root / top, topdown=False):
            if not os.listdir(folder):
                os.rmdir(folder)
    return changed + len(moved)


def main(argv: list[str] | None = None) -> int:
    """Run the check or the repair."""
    parser = argparse.ArgumentParser(description="Keep the design system folders.")
    parser.add_argument("--root", default=None, help="Repository root")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--check", action="store_true", help="Report problems only")
    mode.add_argument("--apply", action="store_true", help="File originals and repair links")
    args = parser.parse_args(argv)
    root = Path(args.root).resolve() if args.root else Path(__file__).resolve().parents[3]
    if args.apply:
        print(f"changed {apply_links(root)} links")
    problems = link_problems(root)
    for problem in problems:
        print(problem)
    originals, links = layout(root)
    print(f"links {len(originals) + len(links)} issues {len(problems)}")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
