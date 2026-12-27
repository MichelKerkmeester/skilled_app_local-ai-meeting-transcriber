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
    python3 component-links.py [--root DIR] --older

The default mode is --check, which writes nothing and exits with 1 when a
file stands on the wrong side, a link is missing or stale, or a README reaches a
file through a link. --apply repairs all of these. A picture that a picture run
wrote into the library as a real file is newer, so it takes the place of the one
here. Two different READMEs of one part are never merged: both are named.
component-pages.py runs the same two modes, so one command covers both.

The check also names what nobody added yet: a folder without a README, a page
without a picture, and a screen picture or words file that no page shows.
--older lists the parts whose code changed after their picture was drawn.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
import sys
from datetime import datetime
from pathlib import Path

SWIFT_ROOT = Path("app/native/sources/native-app")
PICTURES = Path("app/assets/screenshots/components/dark")
MANIFEST = Path("app/design-system/components.json")
LINKS = Path("app/design-system/components")
SCREENS = Path("app/assets/screenshots/screens/dark")
PAGES = Path("app/design-system/pages")
TOKENS = Path("app/design-system/tokens")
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
            if layer == "tokens":
                # The export folder shows every token file at once, beside the values written from them.
                links[TOKENS / code.name] = relative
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


def folder_readmes(root: Path) -> dict[Path, str]:
    """Write the README of each code and screenshots folder of a page. Nobody edits these by hand."""
    _originals, links = layout(root)
    texts: dict[Path, str] = {}
    for page in load_pages(root):
        folder = PAGES / page["folder"]
        name = page.get("name", page["folder"].capitalize())
        code = sorted(target for link, target in links.items() if link.parent == folder / "code")
        lines = [f"# {name}: code", "", f"The Swift files of the [{name}](../README.md) page. Each file here is a link to the code of the app.", "",
                 "<!-- component-pages:folder-files:start -->"]
        lines += [f"- [`{path.name}`]({os.path.relpath(path, folder / 'code')})" for path in code]
        texts[folder / "code/README.md"] = "\n".join([*lines, "<!-- component-pages:folder-files:end -->", ""])
        shown = sorted({path.name for pattern in page.get("screenshots", []) for path in (root / SCREENS).glob(pattern)})
        lines = [f"# {name}: pictures", "", f"Every picture of the [{name}](../README.md) page, drawn from invented data.", "",
                 "<!-- component-pages:folder-files:start -->"]
        for file in shown:
            words = re.sub(r"^\d+[a-z]*\d*-", "", Path(file).stem).replace("-", " ")
            lines += [f"## {words[:1].upper()}{words[1:]}", "", f"![{words}]({file})", "", f"`{file}`", ""]
        text = "\n".join([*lines, "<!-- component-pages:folder-files:end -->", ""])
        texts[folder / "screenshots/README.md"] = repointed(root, text, folder / "screenshots", folder / "screenshots")
    return {path: text for path, text in texts.items() if (root / path.parent).is_dir()}


def bare_folders(root: Path) -> list[Path]:
    """List every folder of the design system that has no README."""
    top = root / MANIFEST.parent
    return [Path(folder).relative_to(root) for folder, folders, _files in os.walk(top)
            if not folder.endswith("__pycache__") and not (Path(folder) / "README.md").is_file()]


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


def stale_token_links(root: Path, links: dict[Path, Path]) -> list[Path]:
    """Name the links of the export folder whose token file is gone."""
    here = (path.relative_to(root) for path in (root / TOKENS).glob("*") if path.is_symlink())
    return sorted(path for path in here if path not in links)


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


def followed(path: Path) -> Path:
    """Follow links by name and return the path they land on, without leaving the tree.

    A staged tree stands behind a link of its own, so a resolved path can stand
    outside the root it was asked about. Following each link by name keeps the
    landing path beside the folder the text stands in, on a copy and in the
    repository alike.
    """
    current = Path(os.path.normpath(os.path.abspath(path)))
    for _ in range(40):
        parts = current.parts
        rebuilt = Path(parts[0])
        landed = None
        for index, part in enumerate(parts[1:], 1):
            rebuilt = rebuilt / part
            if rebuilt.is_symlink():
                target = Path(os.readlink(rebuilt))
                if not target.is_absolute():
                    target = rebuilt.parent / target
                rest = Path(*parts[index + 1:])
                landed = Path(os.path.normpath(target / rest)) if rest.parts else Path(os.path.normpath(target))
                break
        if landed is None:
            return current
        current = landed
    return current


def repointed(root: Path, text: str, written_for: Path, stands_in: Path) -> str:
    """Point each relative link of a text at the real file, as seen from `stands_in`.

    `written_for` is the folder the links were written for. A text that stays in its
    folder keeps every link that already names a real file.
    """
    dest = followed(root / stands_in)

    def place(target: str) -> str:
        if re.match(r"[a-z]+:|/", target):
            return target
        # The folder the text was written for can stand behind a link of the
        # tree itself, so the target is read from its landing folder. Both
        # paths then stand in the one place, on a staged copy and in the
        # repository alike.
        written = followed(root / written_for)
        plain = Path(os.path.normpath(written / target))
        origin = followed(plain)
        if written_for == stands_in and origin.is_file():
            # A link through no link below the folder both paths share already
            # names the real file, so it stands as written.
            shared = 0
            for have, want in zip(plain.parts, dest.parts):
                if have != want:
                    break
                shared += 1
            here = Path(*plain.parts[:shared]) if shared else Path(plain.anchor)
            names_real = True
            for part in plain.parts[shared:]:
                here = here / part
                if here.is_symlink():
                    names_real = False
                    break
            if names_real:
                return target
        slash = "/" if target.endswith("/") else ""
        return os.path.relpath(origin, dest) + slash

    text = MARKDOWN_LINK.sub(lambda m: f"]({place(m[1])}{m[2]})", text)
    return HTML_IMAGE.sub(lambda m: m[1] + place(m[2]) + m[3], text)


def block_for_folder(root: Path, text: str, page: Path) -> str:
    """Give a generated block of the page beside a Swift file with the links its folder needs."""
    path = root / page
    if not path.is_symlink():
        return text
    home = followed(path)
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
    problems += [f"unexpected {path}" for path in stale_token_links(root, links)]
    problems += [f"missing README {folder / 'README.md'}" for folder in sorted(bare_folders(root))
                 if folder / "README.md" not in originals.values()]
    for path, text in sorted(folder_readmes(root).items()):
        if is_real(root / path) and (root / path).read_text(encoding="utf-8") != text:
            problems.append(f"stale {path}, run --apply")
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
        if not page.get("screenshots"):
            problems.append(f"no picture for {folder}, name one in {PAGE_MANIFEST}")
    return problems + homeless(root)


def homeless(root: Path) -> list[str]:
    """Name each screen picture and each words file that no page shows."""
    pages = load_pages(root)
    if not pages:
        return []
    problems = []
    for kind, source, files in (("screenshots", SCREENS, "*.png"), ("code", SWIFT_ROOT, "*-copy.swift")):
        shown = {path.name for page in pages for pattern in page.get(kind, []) for path in (root / source).glob(pattern)}
        for path in sorted((root / source).glob(files)):
            if path.name not in shown:
                problems.append(f"no page shows {source / path.name}, add it to {PAGE_MANIFEST}")
    return problems


def older_pictures(root: Path) -> list[str]:
    """Name each part whose picture was drawn before the last change of its code.

    A picture counts from the commit that first held its present bytes, so moving
    it does not make it new. A change of code need not change the look, so this
    is a list to look at and no fault.
    """
    def git(*words: str) -> str:
        try:
            return subprocess.run(["git", "-C", str(root), *words], capture_output=True, text=True, check=True).stdout
        except (OSError, subprocess.CalledProcessError) as error:
            raise RuntimeError("older pictures need a git repository") from error

    drawn: dict[str, int] = {}
    changed: dict[str, int] = {}
    when = 0
    for line in git("log", "--raw", "--no-abbrev", "--no-renames", "--format=@%ct", "--",
                    "app/assets/screenshots", LINKS.as_posix(), (SWIFT_ROOT / "design-system").as_posix()).splitlines():
        if line.startswith("@"):
            when = int(line[1:])
        elif line.startswith(":"):
            facts, path = line.split("\t", 1)
            drawn[facts.split()[3]] = when
            changed.setdefault(path, when)
    bytes_now = {}
    for line in git("ls-files", "--stage", "--", LINKS.as_posix()).splitlines():
        facts, path = line.split("\t", 1)
        bytes_now[path] = facts.split()[1]
    found = []
    for part in json.loads((root / MANIFEST).read_text(encoding="utf-8"))["components"]:
        if part.get("page") and part.get("gallery"):
            page = Path(part["page"])
            picture = (LINKS / page.parent.name / page.stem / f"{part['gallery']}.png").as_posix()
            code = (SWIFT_ROOT / part["file"]).as_posix()
            then, now = drawn.get(bytes_now.get(picture, ""), 0), changed.get(code, 0)
            if then and then < now:
                days = [datetime.fromtimestamp(moment).strftime("%Y-%m-%d") for moment in (then, now)]
                found.append(f"{picture} drawn {days[0]}, code changed {days[1]}")
    return sorted(found)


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
            landed, base = followed(here), followed(root)
            try:
                old = landed.relative_to(base)
            except ValueError:
                old = Path(os.path.relpath(landed, base))
            move(root, old, original)
            moved[original] = old.parent
        if is_real(there):
            changed += set_link(root, source, original)
    for link, target in links.items():
        changed += set_link(root, link, target)
    for path in stale_token_links(root, links):
        (root / path).unlink()
        changed += 1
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
    for path, text in folder_readmes(root).items():
        if not is_real(root / path) or (root / path).read_text(encoding="utf-8") != text:
            (root / path).write_text(text, encoding="utf-8")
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
    mode.add_argument("--older", action="store_true", help="List pictures drawn before the last change of their code")
    args = parser.parse_args(argv)
    root = Path(args.root).resolve() if args.root else Path(__file__).resolve().parents[3]
    if args.older:
        try:
            found = older_pictures(root)
        except RuntimeError:
            print("skipped older pictures, this tree is not a git repository")
            return 0
        print(*found, f"older pictures {len(found)}", sep="\n")
        return 0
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
