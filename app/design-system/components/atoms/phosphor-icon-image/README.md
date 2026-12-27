# Phosphor icon image

Template AppKit images of Phosphor glyphs for code-drawn surfaces.

| Fact | Value |
|---|---|
| Layer | Atom helper |
| Swift type | `TranscriberPhosphorImage` |
| Code | [`phosphor-icon-image.swift`](../../../../native/sources/native-app/design-system/atoms/phosphor-icon-image.swift) |

## When to use it

- For AppKit-drawn surfaces such as menu items, `NSButton` images and the notch, where SwiftUI vector glyphs cannot draw.
- It is the drawing backend of [Icon](../icon/README.md), which is its only caller in the app.
- Not for SwiftUI vector glyphs. Use [Phosphor icon](../phosphor-icon/README.md).

## What it holds

| Name | Use it for |
|---|---|
| `image(_:weight:size:badge:)` | A template image of one glyph at a size, with an optional badge at the lower trailing corner. |
| `paths(_:weight:size:badge:)` | The paths of one glyph in a square or the main glyph with its gap cut out and its badge. |
| `clearCache()` | Drops every cached image for tests that change the environment. |

## Rules

- One cached image per glyph, weight, badge and size. The image is redrawn as a vector at every backing scale.
- The image is a template. It fills the mask with the palette's `voidBlack`, so only its alpha reaches the screen.
- A badge cuts a gap out of the main glyph around the badge outline, so the two strokes never run together.

## Change it safely

1. Change the cache, sizing or badge paths in `phosphor-icon-image.swift`.
2. Run `bash scripts/app.sh look <page>` on a page whose menu items or notch draw a glyph and read the sheet.
3. Run `bash scripts/app.sh check-design`.
