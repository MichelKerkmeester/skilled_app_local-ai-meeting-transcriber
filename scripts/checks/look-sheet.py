#!/usr/bin/env python3
# ───────────────────────────────────────────────────────────────
# MODULE: Look Sheet
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
"""Compare drawn pictures with the committed pictures and write the sheet.

Usage:
  python3 look-sheet.py match --manifest <manifest.tsv> --key <key>
  python3 look-sheet.py compare --manifest <manifest.tsv> --key <key>
      --drawn-root <folder> --assets-root <folder> --sheet <folder>
      [--keep --repo-root <folder> --head <commit>]

Without --keep nothing in the repository changes. With --keep the drawn
pictures replace the committed ones and the screenshot lists are rebuilt.
"""
from __future__ import annotations

import argparse
import csv
import html
import re
import shutil
import struct
import sys
import zlib
from array import array
from pathlib import Path
from typing import Optional, Sequence

try:
    from PIL import Image
except ImportError:
    Image = None

_PNG_SIGNATURE = b"\x89PNG\r\n\x1a\n"
_CHANNELS = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}
_MAGENTA = (255, 0, 255, 255)


class Picture:
    """One picture as RGBA bytes, row by row."""

    def __init__(self, width: int, height: int, pixels: bytes) -> None:
        self.width = width
        self.height = height
        self.pixels = pixels

    @property
    def size(self) -> str:
        return f"{self.width}x{self.height}"


def read_picture(path: Path) -> Picture:
    # The image library decodes the pictures the render suite writes, which
    # run under plain python3 as the screenshot set check does.
    if Image is not None:
        with Image.open(path) as image:
            rgba = image.convert("RGBA")
            return Picture(rgba.width, rgba.height, rgba.tobytes())
    return _read_png(path)


def write_picture(path: Path, picture: Picture) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    if Image is not None:
        image = Image.frombytes("RGBA", (picture.width, picture.height), picture.pixels)
        image.save(path, format="PNG")
        return
    _write_png(path, picture)


def _chunk(kind: bytes, data: bytes) -> bytes:
    crc = zlib.crc32(kind + data) & 0xFFFFFFFF
    return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", crc)


def _write_png(path: Path, picture: Picture) -> None:
    header = struct.pack(">IIBBBBB", picture.width, picture.height, 8, 6, 0, 0, 0)
    stride = picture.width * 4
    raw = bytearray()
    for row in range(picture.height):
        raw.append(0)
        raw += picture.pixels[row * stride:(row + 1) * stride]
    data = _PNG_SIGNATURE + _chunk(b"IHDR", header) + _chunk(b"IDAT", zlib.compress(bytes(raw))) + _chunk(b"IEND", b"")
    path.write_bytes(data)


def _paeth(left: int, above: int, above_left: int) -> int:
    guess = left + above - above_left
    pa = abs(guess - left)
    pb = abs(guess - above)
    pc = abs(guess - above_left)
    if pa <= pb and pa <= pc:
        return left
    if pb <= pc:
        return above
    return above_left


def _read_png(path: Path) -> Picture:
    data = path.read_bytes()
    if not data.startswith(_PNG_SIGNATURE):
        raise ValueError("the file does not start with a PNG signature")
    width = height = bit_depth = color_type = interlace = 0
    palette: list[tuple[int, int, int]] = []
    idat = bytearray()
    pos = len(_PNG_SIGNATURE)
    while pos + 8 <= len(data):
        length = struct.unpack(">I", data[pos:pos + 4])[0]
        kind = data[pos + 4:pos + 8]
        body = data[pos + 8:pos + 8 + length]
        if kind == b"IHDR":
            width, height, bit_depth, color_type, _comp, _filt, interlace = struct.unpack(">IIBBBBB", body)
        elif kind == b"PLTE":
            palette = [(body[i], body[i + 1], body[i + 2]) for i in range(0, len(body) - 2, 3)]
        elif kind == b"IDAT":
            idat += body
        elif kind == b"IEND":
            break
        pos += 12 + length
    if interlace != 0:
        raise ValueError("an interlaced PNG needs the image library to read")
    if bit_depth not in (8, 16):
        raise ValueError(f"a {bit_depth}-bit PNG is not supported by the plain reader")
    channels = _CHANNELS.get(color_type)
    if channels is None:
        raise ValueError(f"PNG colour type {color_type} is not supported by the plain reader")
    bytes_per_channel = bit_depth // 8
    bpp = channels * bytes_per_channel
    stride = width * bpp
    raw = zlib.decompress(bytes(idat))
    rows: list[bytearray] = []
    previous = bytearray(stride)
    offset = 0
    for _row in range(height):
        filter_type = raw[offset]
        offset += 1
        line = bytearray(raw[offset:offset + stride])
        offset += stride
        if filter_type == 0:
            pass
        elif filter_type == 1:
            for i in range(bpp, stride):
                line[i] = (line[i] + line[i - bpp]) & 0xFF
        elif filter_type == 2:
            for i in range(stride):
                line[i] = (line[i] + previous[i]) & 0xFF
        elif filter_type == 3:
            for i in range(stride):
                left = line[i - bpp] if i >= bpp else 0
                line[i] = (line[i] + (left + previous[i]) // 2) & 0xFF
        elif filter_type == 4:
            for i in range(stride):
                left = line[i - bpp] if i >= bpp else 0
                above_left = previous[i - bpp] if i >= bpp else 0
                line[i] = (line[i] + _paeth(left, previous[i], above_left)) & 0xFF
        else:
            raise ValueError(f"PNG filter type {filter_type} is not supported")
        rows.append(line)
        previous = line
    return Picture(width, height, _to_rgba(rows, width, height, color_type, bytes_per_channel, palette))


def _to_rgba(rows: list[bytearray], width: int, height: int, color_type: int,
             bytes_per_channel: int, palette: list[tuple[int, int, int]]) -> bytes:
    out = bytearray(width * height * 4)
    step = bytes_per_channel
    for y, row in enumerate(rows):
        base = y * width * 4
        for x in range(width):
            src = x * step * (1 if color_type in (0, 3) else _CHANNELS[color_type])
            dst = base + x * 4
            if color_type == 0:
                value = row[src]
                out[dst:dst + 4] = bytes((value, value, value, 255))
            elif color_type == 3:
                red, green, blue = palette[row[src]]
                out[dst:dst + 4] = bytes((red, green, blue, 255))
            elif color_type == 2:
                out[dst:dst + 4] = bytes((row[src], row[src + step], row[src + 2 * step], 255))
            elif color_type == 4:
                value = row[src]
                out[dst:dst + 4] = bytes((value, value, value, row[src + step]))
            else:
                out[dst:dst + 4] = bytes((row[src], row[src + step], row[src + 2 * step], row[src + 3 * step]))
    return bytes(out)


def count_differing(before: Picture, after: Picture) -> tuple[int, Picture]:
    """Count the pixels that differ and build the difference picture."""
    width = max(before.width, after.width)
    height = max(before.height, after.height)
    diff = bytearray(width * height * 4)
    differing = 0
    if before.width == after.width and before.height == after.height:
        differing, diff = _diff_same_size(before, after)
        return differing, Picture(width, height, bytes(diff))
    for y in range(height):
        for x in range(width):
            before_pixel = _pixel_at(before, x, y)
            after_pixel = _pixel_at(after, x, y)
            dst = (y * width + x) * 4
            if before_pixel is None or after_pixel is None or before_pixel != after_pixel:
                differing += 1
                diff[dst:dst + 4] = bytes(_MAGENTA)
            else:
                diff[dst:dst + 4] = bytes((after_pixel[0] // 3, after_pixel[1] // 3, after_pixel[2] // 3, 255))
    return differing, Picture(width, height, bytes(diff))


def _pixel_at(picture: Picture, x: int, y: int) -> Optional[tuple[int, int, int, int]]:
    if x >= picture.width or y >= picture.height:
        return None
    start = (y * picture.width + x) * 4
    pixel = picture.pixels[start:start + 4]
    return (pixel[0], pixel[1], pixel[2], pixel[3])


def _diff_same_size(before: Picture, after: Picture) -> tuple[int, bytearray]:
    if before.pixels == after.pixels:
        diff = bytearray(len(after.pixels))
        for i in range(0, len(after.pixels), 4):
            diff[i] = after.pixels[i] // 3
            diff[i + 1] = after.pixels[i + 1] // 3
            diff[i + 2] = after.pixels[i + 2] // 3
            diff[i + 3] = 255
        return 0, diff
    before_words = array("I")
    before_words.frombytes(before.pixels)
    after_words = array("I")
    after_words.frombytes(after.pixels)
    diff = bytearray(len(after.pixels))
    differing = 0
    for index, (old, new) in enumerate(zip(before_words, after_words)):
        dst = index * 4
        if old != new:
            differing += 1
            diff[dst:dst + 4] = bytes(_MAGENTA)
        else:
            diff[dst] = after.pixels[dst] // 3
            diff[dst + 1] = after.pixels[dst + 1] // 3
            diff[dst + 2] = after.pixels[dst + 2] // 3
            diff[dst + 3] = 255
    return differing, diff


def read_manifest(path: Path) -> list[dict[str, str]]:
    with path.open(newline="", encoding="utf-8") as handle:
        rows = list(csv.DictReader(handle, delimiter="\t"))
    required = ("kind", "name", "theme", "file", "width", "height", "stable", "state")
    for row in rows:
        for column in required:
            if column not in row or row[column] is None:
                raise ValueError(f"the manifest has no {column} column")
    return rows


def matched_rows(rows: Sequence[dict[str, str]], key: str) -> list[dict[str, str]]:
    return [row for row in rows if key in row["name"]]


def known_keys(rows: Sequence[dict[str, str]]) -> list[str]:
    keys: set[str] = set()
    for row in rows:
        base = re.sub(r"^\d+[a-z]*-", "", row["name"])
        head = base.split("-", 1)[0]
        if head:
            keys.add(head)
    return sorted(keys)


def _plural(count: int, one: str, many: str) -> str:
    return one if count == 1 else many


def _write_sheet(sheet: Path, key: str, results: list[dict], failures: list[str]) -> Path:
    sheet.mkdir(parents=True, exist_ok=True)
    changed = [r for r in results if r["differing"] > 0]
    moving = [r for r in changed if r["moving"]]
    stable_changed = [r for r in changed if not r["moving"]]
    same = [r for r in results if r["differing"] == 0]
    lines = [
        "<!DOCTYPE html>",
        '<html lang="en">',
        "<head>",
        '<meta charset="utf-8">',
        f"<title>Look sheet for {html.escape(key)}</title>",
        "<style>body{font-family:Inter,-apple-system,sans-serif;background:#0F0D0B;color:#FFFFFF;padding:24px}"
        ".tile{background:#181513;border:1px solid rgba(255,255,255,.19);border-radius:8px;padding:12px;margin:0 0 16px}"
        "img{max-width:100%;height:auto;display:block}.name{font-size:13px;font-weight:600}</style>",
        "</head>",
        "<body>",
        f"<h1>Look sheet for {html.escape(key)}</h1>",
        f"<p>{len(results)} pictures drawn. {len(same)} {_plural(len(same), 'picture is', 'pictures are')} the same as the committed ones. "
        f"{len(stable_changed)} {_plural(len(stable_changed), 'picture differs', 'pictures differ')} and may be your change. "
        f"{len(moving)} moving {_plural(len(moving), 'picture differs', 'pictures differ')} and does not count as your change.</p>",
    ]
    if failures:
        lines.append("<h2>Look could not finish</h2><ul>")
        lines.extend(f"<li>{html.escape(failure)}</li>" for failure in failures)
        lines.append("</ul>")
    for result in changed:
        name = html.escape(result["name"])
        note = " Moving picture, so this difference is not your change." if result["moving"] else ""
        size_note = ""
        if result["before_size"] != result["after_size"]:
            size_note = f" Its size changed from {result['before_size']} to {result['after_size']}."
        lines.append(
            f'<div class="tile"><div class="name">{name}: {result["differing"]} pixels differ.{note}{size_note}</div>'
            f'<p>Before</p><img src="before/{html.escape(result["file"])}" alt="Before {name}">'
            f'<p>After</p><img src="after/{html.escape(result["file"])}" alt="After {name}">'
            f'<p>Difference in pink</p><img src="diff/{html.escape(result["file"])}" alt="Difference {name}"></div>'
        )
    if same:
        lines.append("<h2>The same as the committed pictures</h2><ul>")
        lines.extend(f"<li>{html.escape(r['name'])}</li>" for r in same)
        lines.append("</ul>")
    lines.append("</body></html>")
    index = sheet / "index.html"
    index.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return index


def _cells(line: str) -> list[str]:
    return [cell.strip() for cell in line.strip().strip("|").split("|")]


def _join_cells(cells: Sequence[str]) -> str:
    return "| " + " | ".join(cells) + " |"


def _index_rows(text: str, kind: str) -> dict[str, int]:
    """Map a shot name to its row line number in the index of its kind."""
    rows: dict[str, int] = {}
    for number, line in enumerate(text.splitlines(), 1):
        if not line.startswith("|"):
            continue
        cells = _cells(line)
        if len(cells) < 2 or cells[0] == "Shot" or set(cells[0]) <= set("-: "):
            continue
        if kind == "screens":
            rows[cells[0]] = number
        elif len(cells) >= 6:
            rows[cells[1]] = number
        elif len(cells) == 2:
            rows[cells[0]] = number
    return rows


def _update_index(path: Path, kind: str, kept: list[dict], head: str) -> None:
    lines = path.read_text(encoding="utf-8").splitlines()
    rows = _index_rows("\n".join(lines) + "\n", kind)
    for result in kept:
        number = rows[result["name"]]
        if kind != "screens":
            continue
        cells = _cells(lines[number - 1])
        if len(cells) >= 4:
            cells[2] = result["after_size"]
            cells[3] = "moving" if result["stable"] == "moving" else "-"
            lines[number - 1] = _join_cells(cells)
    if head:
        for index, line in enumerate(lines):
            if line.startswith("Head:"):
                lines[index] = f"Head: {head}"
                break
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")


def _regen_screens_sheet(repo_root: Path, manifest_rows: list[dict[str, str]]) -> Path:
    folder = repo_root / "app" / "assets" / "screenshots" / "screens"
    dark = folder / "dark"
    seen: list[str] = []
    for row in manifest_rows:
        if row["kind"] != "screens":
            continue
        if (dark / f"{row['name']}.png").is_file() and row["name"] not in seen:
            seen.append(row["name"])
    for path in sorted(dark.glob("*.png")):
        if path.stem not in seen:
            seen.append(path.stem)
    tiles = "".join(
        f'<div class="tile"><div class="name">{html.escape(name)}</div>'
        f'<img src="dark/{html.escape(name)}.png" alt="{html.escape(name)}"></div>\n'
        for name in seen
    )
    text = (
        "<!DOCTYPE html>\n<html lang=\"en\">\n<head>\n<meta charset=\"utf-8\">\n"
        "<title>Skilled Transcriber screenshots</title>\n<style>\n"
        "body{font-family:Inter,-apple-system,sans-serif;background:#0F0D0B;color:#FFFFFF;padding:24px}\n"
        "h1{font-size:24px;margin-bottom:8px}.grid{display:flex;flex-wrap:wrap;gap:16px}\n"
        ".tile{width:300px;background:#181513;border:1px solid rgba(255,255,255,.19);border-radius:8px;padding:8px}\n"
        "img{max-width:100%;height:auto;display:block;border-radius:4px}.name{font-size:11px;margin-bottom:4px}\n"
        "</style>\n</head>\n<body>\n<h1>Screen captures</h1>\n"
        f"<p>{len(seen)} screen states. Component galleries are on the "
        "<a href=\"../components/contact-sheet.html\">component contact sheet</a>.</p>\n"
        f"<div class=\"grid\">\n{tiles}</div>\n</body>\n</html>\n"
    )
    sheet = folder / "contact-sheet.html"
    sheet.write_text(text, encoding="utf-8")
    return sheet


def _regen_components_sheet(repo_root: Path) -> Path:
    folder = repo_root / "app" / "assets" / "screenshots" / "components"
    dark = folder / "dark"
    index_text = (folder / "index.md").read_text(encoding="utf-8")
    sections: list[tuple[str, list[tuple[str, str]]]] = []
    current: list[tuple[str, str]] = []
    heading = ""
    shown: set[str] = set()
    tier_count = 0
    extra_count = 0
    for line in index_text.splitlines():
        if line.startswith("## "):
            if heading:
                sections.append((heading, current))
            heading = line[3:].strip()
            current = []
            continue
        if not line.startswith("|"):
            continue
        cells = _cells(line)
        if len(cells) < 2 or set(cells[0]) <= set("-: ") or cells[0] in ("#", "Gallery"):
            continue
        if heading == "Extra galleries":
            gallery = cells[0]
            label = gallery
        elif len(cells) >= 6:
            gallery = cells[1]
            label = f"{cells[2]} · {gallery}"
        else:
            continue
        if not (dark / f"{gallery}.png").is_file() or gallery in shown:
            continue
        shown.add(gallery)
        current.append((label, gallery))
        if heading == "Extra galleries":
            extra_count += 1
        else:
            tier_count += 1
    if heading:
        sections.append((heading, current))
    leftovers = sorted(p.stem for p in dark.glob("*.png") if p.stem not in shown)
    if leftovers:
        extra = [(name, name) for name in leftovers]
        if sections and sections[-1][0] == "Extra galleries":
            sections[-1][1].extend(extra)
        else:
            sections.append(("Extra galleries", extra))
        extra_count += len(extra)
    total = tier_count + extra_count
    body = [f"<h1>Component galleries</h1>\n<p>{total} galleries, {tier_count} components and {extra_count} extra shared sheets. "
            "<a href=\"index.md\">Index</a></p>"]
    for heading, tiles_list in sections:
        if not tiles_list:
            continue
        body.append(f"<h2>{html.escape(heading)}</h2>")
        body.append('<div class="grid">')
        for label, gallery in tiles_list:
            body.append(
                f'<div class="tile"><div class="name">{html.escape(label)}</div>'
                f'<img src="dark/{html.escape(gallery)}.png" alt="{html.escape(gallery)}"></div>'
            )
        body.append("</div>")
    text = (
        "<!DOCTYPE html>\n<html lang=\"en\">\n<head>\n<meta charset=\"utf-8\">\n"
        "<title>Skilled Transcriber component galleries</title>\n<style>\n"
        "body{font-family:Inter,-apple-system,sans-serif;background:#0F0D0B;color:#FFFFFF;padding:24px}\n"
        "h1{font-size:24px;margin-bottom:8px}h2{font-size:16px;margin:28px 0 12px;color:#B4B4B5}\n"
        ".grid{display:flex;flex-wrap:wrap;gap:16px}.tile{width:320px;background:#181513;border:1px solid rgba(255,255,255,.19);border-radius:8px;padding:10px}\n"
        "img{max-width:100%;height:auto;display:block;border-radius:4px}.name{font-size:12px;font-weight:600;margin-bottom:6px}\n"
        "</style>\n</head>\n<body>\n" + "\n".join(body) + "\n</body>\n</html>\n"
    )
    sheet = folder / "contact-sheet.html"
    sheet.write_text(text, encoding="utf-8")
    return sheet


def _keep(repo_root: Path, assets_root: Path, results: list[dict],
          head: str, manifest_rows: list[dict[str, str]]) -> tuple[list[str], list[str]]:
    failures: list[str] = []
    indexes: dict[str, Path] = {}
    for kind in ("screens", "components"):
        index = assets_root / kind / "index.md"
        indexes[kind] = index
        if not index.is_file():
            failures.append(f"The {kind} list is missing at {index}. Restore it, then run look with --keep again.")
            continue
        rows = _index_rows(index.read_text(encoding="utf-8"), kind)
        for result in results:
            if result["kind"] == kind and result["name"] not in rows:
                failures.append(
                    f"{result['name']} has no row in {index}. Add its row there first, then run look with --keep again."
                )
    if failures:
        return [], failures
    updated: list[str] = []
    for result in results:
        target = assets_root / result["file"]
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(result["drawn_path"], target)
        try:
            updated.append(str(target.relative_to(repo_root)))
        except ValueError:
            updated.append(str(target))
    for kind in ("screens", "components"):
        kind_results = [r for r in results if r["kind"] == kind]
        _update_index(indexes[kind], kind, kind_results, head)
        updated.append(str(indexes[kind].relative_to(repo_root)))
    screens_sheet = _regen_screens_sheet(repo_root, manifest_rows)
    components_sheet = _regen_components_sheet(repo_root)
    updated.append(str(screens_sheet.relative_to(repo_root)))
    updated.append(str(components_sheet.relative_to(repo_root)))
    return updated, []


def _refuse_key(rows: Sequence[dict[str, str]], key: str) -> int:
    print(f'No picture name holds "{key}".', file=sys.stderr)
    print(f"Known keys: {', '.join(known_keys(rows))}.", file=sys.stderr)
    print("Try a shorter key from that list, such as dictionary, then run look again.", file=sys.stderr)
    return 2


def command_match(manifest: Path, key: str) -> int:
    rows = read_manifest(manifest)
    matched = matched_rows(rows, key)
    if not matched:
        return _refuse_key(rows, key)
    for row in matched:
        print(row["name"])
    return 0


def command_compare(args: argparse.Namespace) -> int:
    rows = read_manifest(args.manifest)
    matched = matched_rows(rows, args.key)
    if not matched:
        return _refuse_key(rows, args.key)
    # A shot pinned at 200 percent is drawn under its name plus a --200 suffix, so the drawn
    # manifest is the map from a committed name to the file this run wrote.
    drawn_rows: dict[str, dict[str, str]] = {}
    drawn_manifest = args.drawn_root / "manifest.tsv"
    if drawn_manifest.is_file():
        for drawn_row in read_manifest(drawn_manifest):
            drawn_rows[drawn_row["name"]] = drawn_row
    results: list[dict] = []
    failures: list[str] = []
    for row in matched:
        drawn_row = drawn_rows.get(row["name"]) or drawn_rows.get(row["name"] + "--200")
        if drawn_row is None and row["name"].endswith("--200"):
            drawn_row = drawn_rows.get(row["name"][:-5])
        drawn_path = args.drawn_root / drawn_row["file"] if drawn_row else args.drawn_root / row["file"]
        committed_path = args.assets_root / row["file"]
        if not drawn_path.is_file():
            failures.append(f"{row['name']} did not draw. Run look again, and check that its name stands in the manifest.")
            continue
        if not committed_path.is_file():
            failures.append(
                f"{row['name']} has no committed picture at {row['file']}. "
                "Restore the committed picture, or add its index row and run look with --keep."
            )
            continue
        try:
            before = read_picture(committed_path)
            after = read_picture(drawn_path)
        except Exception as error:
            failures.append(f"{row['name']} could not be read as a picture ({error}). Run look again.")
            continue
        differing, diff = count_differing(before, after)
        # The committed manifest names the moving pictures, so one drawn run cannot hide a change by moving.
        results.append({
            "name": row["name"],
            "kind": row["kind"],
            "file": row["file"],
            "stable": row["stable"],
            "moving": row["stable"] == "moving",
            "differing": differing,
            "before_size": before.size,
            "after_size": after.size,
            "drawn_path": drawn_path,
            "committed_path": committed_path,
            "diff": diff,
        })
    for result in results:
        if result["differing"] > 0:
            for label, source in (("before", result["committed_path"]), ("after", result["drawn_path"])):
                target = args.sheet / label / result["file"]
                target.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(source, target)
            write_picture(args.sheet / "diff" / result["file"], result["diff"])
    _write_sheet(args.sheet, args.key, results, failures)

    changed = [r for r in results if r["differing"] > 0]
    stable_changed = [r for r in changed if not r["moving"]]
    moving_changed = [r for r in changed if r["moving"]]
    same = [r for r in results if r["differing"] == 0]
    if failures:
        print("Look could not finish.")
        for failure in failures:
            print(failure)
        print("Fix the line above, then run look again.")
        return 1
    print(f"Look drew {len(results)} {_plural(len(results), 'picture', 'pictures')} for {args.key}.")
    if same:
        print(f"{len(same)} {_plural(len(same), 'picture is', 'pictures are')} the same as the committed ones.")
    if stable_changed:
        print(
            f"{len(stable_changed)} {_plural(len(stable_changed), 'picture differs', 'pictures differ')} "
            "from the committed ones and may be your change."
        )
        for result in stable_changed:
            size_note = ""
            if result["before_size"] != result["after_size"]:
                size_note = f" Its size changed from {result['before_size']} to {result['after_size']}."
            print(
                f"{result['name']} differs in {result['differing']} pixels.{size_note} "
                "Open the sheet, check the change, and keep it with --keep only if the new picture is the one you want."
            )
    for result in moving_changed:
        print(f"{result['name']} is a moving picture, so its difference does not count as your change.")
    if not changed:
        print("Nothing differs, so there is nothing to keep.")
    if args.keep:
        updated, keep_failures = _keep(args.repo_root, args.assets_root, results, args.head, rows)
        if keep_failures:
            print("Look did not keep any picture.")
            for failure in keep_failures:
                print(failure)
            return 1
        print(f"Kept {len(results)} {_plural(len(results), 'picture', 'pictures')} at the committed paths.")
        for path in updated:
            print(f"Updated {path}.")
    return 0


def main(argv: Optional[Sequence[str]] = None) -> int:
    parser = argparse.ArgumentParser(description="Compare drawn pictures with the committed pictures.")
    subparsers = parser.add_subparsers(dest="command", required=True)
    match_parser = subparsers.add_parser("match")
    match_parser.add_argument("--manifest", type=Path, required=True)
    match_parser.add_argument("--key", required=True)
    compare_parser = subparsers.add_parser("compare")
    compare_parser.add_argument("--manifest", type=Path, required=True)
    compare_parser.add_argument("--key", required=True)
    compare_parser.add_argument("--drawn-root", type=Path, required=True)
    compare_parser.add_argument("--assets-root", type=Path, required=True)
    compare_parser.add_argument("--sheet", type=Path, required=True)
    compare_parser.add_argument("--keep", action="store_true")
    compare_parser.add_argument("--repo-root", type=Path, default=Path("."))
    compare_parser.add_argument("--head", default="")
    args = parser.parse_args(argv)
    if args.command == "match":
        return command_match(args.manifest, args.key)
    return command_compare(args)


if __name__ == "__main__":
    sys.exit(main())
