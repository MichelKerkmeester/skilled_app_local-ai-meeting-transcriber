#!/usr/bin/env python3
# ───────────────────────────────────────────────────────────────
# MODULE: Generate Brand Artwork
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
"""Draw every logo file from one wave, so no two files can show another mark.

The wave stands once, in WAVE. The script writes the SVG files, the app icon,
the bundled export logo, the icon set of the Mac app, the menu bar templates and
the tile on the share pictures. The menu bar mark of the app is cut from the app
icon by menu-bar-icon-renderer.swift. The script prints the frame that file must
name.

Usage:
    python3 generate_brand.py [--root DIR]

Needs Pillow, and iconutil of macOS for the icon set.
"""
from __future__ import annotations

import argparse
import subprocess
import tempfile
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

# ───────────────────────────────────────────────────────────────
# 1. THE WAVE
# ───────────────────────────────────────────────────────────────

BAR, STEP = 16, 24
WAVE = (56, 88, 112, 64)
CORAL_BAR = 2
WIDTH = STEP * (len(WAVE) - 1) + BAR
# The tallest bar stands right of the middle, so a wave centred by measure looks
# pushed to the right. On a square it moves this far to the left.
OPTICAL_SHIFT = 3
CORAL, PAPER, INK, EDGE = (255, 99, 99, 255), (230, 230, 230, 255), (24, 21, 19, 255), (61, 59, 57, 255)
ICON = 1024
SQUARE = (59, 59, 965, 965)
CORNER = 216
# The wave takes 72 percent of the height of the square.
ICON_SCALE = 5.85
OVERSAMPLE = 4


def bars(left: float, middle: float, scale: float) -> list[tuple[float, float, float, float]]:
    """Return x, y, width and height of each bar."""
    return [(left + index * STEP * scale, middle - height * scale / 2, BAR * scale, height * scale)
            for index, height in enumerate(WAVE)]


# ───────────────────────────────────────────────────────────────
# 2. SVG FILES
# ───────────────────────────────────────────────────────────────


def number(value: float) -> str:
    return f"{value:g}"


def svg(kind: str, width: int, height: int, wave: tuple[float, float, float], ink: str, words: str = "", back: str = "") -> str:
    """Return one SVG file with the wave and the parts around it."""
    lines = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}" '
             f'role="img" aria-label="Skilled Transcriber {kind}">', f"  <title>Skilled Transcriber {kind}</title>"]
    if back:
        lines.append(f'  <rect width="{width}" height="{height}" fill="{back}"/>')
    lines.append("  <g>")
    for index, (x, y, w, h) in enumerate(bars(*wave)):
        lines.append(f'    <rect x="{number(x)}" y="{number(y)}" width="{number(w)}" height="{number(h)}" '
                     f'rx="{number(w / 2)}" fill="{"#FF6363" if index == CORAL_BAR else ink}"/>')
    lines.append("  </g>")
    return "\n".join([*lines, *([words] if words else []), "</svg>", ""])


def name(left: int, base: int, ink: str) -> str:
    return (f'  <text x="{left}" y="{base}" font-family="Helvetica, Arial, sans-serif" font-size="44" '
            f'font-weight="700" fill="{ink}">Skilled Transcriber</text>')


def write_svgs(folder: Path) -> None:
    """Write the marks, the wordmarks and the lockups."""
    centred = (90 - WIDTH / 2 - OPTICAL_SHIFT, 90, 1)
    for file, ink in (("black", "#000000"), ("white", "#FFFFFF")):
        (folder / f"icon-{file}.svg").write_text(svg("icon", 180, 180, centred, ink), encoding="utf-8")
    for file, ink in (("black", "#000000"), ("white", "#FFFFFF"), ("primary", "#12365B")):
        text = svg("wordmark", 489, 180, (20, 95, 0.875), ink, name(125, 104, ink))
        (folder / f"wordmark-{file}.svg").write_text(text, encoding="utf-8")
    for file, ink, back in (("black", "#000000", ""), ("white", "#FFFFFF", ""), ("navy", "#12365B", ""),
                            ("blue-on-ink", "#6AA0F4", "#080E16")):
        text = svg("lockup", 640, 161, (20, 84, 0.875), ink, name(125, 94, ink), back)
        (folder / f"waveform-lockup-{file}.svg").write_text(text, encoding="utf-8")


# ───────────────────────────────────────────────────────────────
# 3. PICTURES
# ───────────────────────────────────────────────────────────────


def icon_bars() -> list[tuple[float, float, float, float]]:
    middle = (SQUARE[0] + SQUARE[2] + 1) / 2
    return bars(middle - (WIDTH / 2 + OPTICAL_SHIFT) * ICON_SCALE, middle, ICON_SCALE)


def draw_bars(draw: ImageDraw.ImageDraw, wave: list[tuple[float, float, float, float]], scale: float,
              inks: tuple[tuple[int, ...], tuple[int, ...]]) -> None:
    for index, (x, y, w, h) in enumerate(wave):
        box = [round(value * scale) for value in (x, y, x + w, y + h)]
        draw.rounded_rectangle([box[0], box[1], box[2] - 1, box[3] - 1], radius=w * scale / 2,
                               fill=inks[1] if index == CORAL_BAR else inks[0])


def app_icon() -> Image.Image:
    """Draw the charcoal square with the wave."""
    side = ICON * OVERSAMPLE
    image = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle([value * OVERSAMPLE for value in SQUARE], radius=CORNER * OVERSAMPLE, fill=INK,
                           outline=EDGE, width=7 * OVERSAMPLE)
    draw_bars(draw, icon_bars(), OVERSAMPLE, (PAPER, CORAL))
    return image.resize((ICON, ICON), Image.Resampling.LANCZOS)


def menu_template(size: int) -> Image.Image:
    """Draw the one-colour mark for the menu bar and the input menu."""
    big = size * 16
    image = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    scale = big * 0.78 / max(WAVE)
    draw_bars(ImageDraw.Draw(image), bars((big - WIDTH * scale) / 2, big / 2, scale), 1, ((0, 0, 0, 255),) * 2)
    return image.resize((size, size), Image.Resampling.LANCZOS)


def write_icon_set(icon: Image.Image, target: Path) -> None:
    with tempfile.TemporaryDirectory() as holder:
        folder = Path(holder) / "app.iconset"
        folder.mkdir()
        for size in (16, 32, 128, 256, 512):
            for factor, mark in ((1, ""), (2, "@2x")):
                pixels = size * factor
                icon.resize((pixels, pixels), Image.Resampling.LANCZOS).save(folder / f"icon_{size}x{size}{mark}.png")
        subprocess.run(["iconutil", "-c", "icns", str(folder), "-o", str(target)], check=True)


def redraw_share_picture(path: Path, icon: Image.Image) -> None:
    """Put the icon and the address on their place at the lower left. The ground beside them fills the old ones."""
    image = Image.open(path).convert("RGB")
    for row in range(370, 562):
        image.paste(image.getpixel((70, row)), (84, row, 280, row + 1))
    tile = icon.resize((150, 150), Image.Resampling.LANCZOS)
    image.paste(tile, (87, 378), tile)
    font = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial.ttf", 18)
    ImageDraw.Draw(image).text((96, 545), "skilledtranscriber.com", font=font, fill=(188, 186, 183), anchor="lm")
    image.save(path, quality=95)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Draw every logo file from one wave.")
    parser.add_argument("--root", default=None, help="Repository root")
    args = parser.parse_args(argv)
    root = Path(args.root).resolve() if args.root else Path(__file__).resolve().parents[3]
    brand, assets = root / "app/design-system/assets/brand", root / "app/assets"
    write_svgs(brand)
    icon = app_icon()
    export_logo = root / "app/native/sources/native-app/resources/export-logo.png"
    for path in (brand / "icon.png", assets / "app_icon.png", export_logo):
        icon.save(path)
    write_icon_set(icon, assets / "app.icns")
    menu_template(22).save(assets / "menu_m_template.png")
    menu_template(44).save(assets / "menu_m_template@2x.png")
    for file in ("repository-open-graph.png", "repository-open-graph-template.png", "readme-og.jpg"):
        redraw_share_picture(assets / file, icon)
    wave = icon_bars()
    left, top = min(x for x, *_ in wave), min(y for _, y, *_ in wave)
    right, bottom = max(x + w for x, _, w, _ in wave), max(y + h for _, y, _, h in wave)
    print(f"mark frame x {round(left)} y {round(top)} width {round(right) - round(left)} height {round(bottom) - round(top)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
