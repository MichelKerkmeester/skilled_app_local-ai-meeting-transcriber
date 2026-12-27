# Phosphor icon

A Phosphor glyph drawn directly as a SwiftUI vector at a final frame size, with an optional composed badge. Tier 1, a single atom. The artwork comes from the pinned Phosphor Icons 2.1.1 subset, generated into `phosphor-icon.swift` by `app/design-system/scripts/generate_icons.py`, and the file carries the Phosphor MIT notice.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `name` | `TranscriberPhosphorName` | - | The glyph to draw. | init |
| `size` | `CGFloat` | `16` | The glyph side in points. | init |
| `weight` | `TranscriberPhosphorWeight` | `.bold` | The glyph weight the part draws. | init |
| `badge` | `TranscriberPhosphorBadge?` | `nil` | The badge the part draws. | init |
| `isDecorative` | `Bool` | `true` | Whether the glyph stays decorative and hidden from VoiceOver. | init |
<!-- component-pages:properties:end -->

**Anatomy.** Two slots in drawing order: the `glyph`, a filled Phosphor path on a 256 unit grid scaled into the square `size` frame, and the optional `badge`, a small second glyph at the lower trailing corner. With a badge the main glyph takes 84 percent of the frame at the top leading corner and the badge 54 percent at the bottom trailing corner, and a gap of 8 percent of the frame is cut out of the main glyph around the badge's convex outline, so the two strokes never run together. `size` is the final frame in points, already at the design system's 1.2 times optical scale.

**Variants and sizes.** Two axes. `weight` has `bold`, `fill` and `regular`, the three Phosphor weights, with `bold` the default. `badge` has the twelve composed badges: `plus`, `gear`, `warning`, `questionMark`, `arrowRight`, `microphone`, `magnifyingGlass`, `check`, `record`, `waveform`, `text` and `chat`, or none. One frame size per call, 16 points by default.

**States.** No interaction states. The glyph takes the surrounding foreground style, and the enclosing control supplies any hover, pressed, focused or disabled change of ink.

## Tokens

<!-- component-pages:tokens:start -->
No token roles were found in the component file.
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Decorative by default: `isDecorative` true hides the glyph from VoiceOver, and the enclosing control carries the accessible label. Pass `isDecorative` false only inside a control that announces the glyph itself.

**Usage.**

- Use `TranscriberPhosphorIcon` for a Phosphor glyph drawn in SwiftUI at an arbitrary frame size.
- Use `TranscriberIcon` for the five design-system glyph sizes and weight roles: `glyphMicro` 10, `glyphSmall` 14, `glyphMedium` 16, `glyphLarge` 20 and `glyphDisplay` 32. Use `TranscriberStoredIcon` for a symbol name from stored data.
- Do not hand-draw a path or substitute an SF Symbol where a Phosphor name exists.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/design-system/atoms/icon.swift`: Icon, Stored icon (design-system/atoms/icon.md, design-system/atoms/stored-icon.md), 2 mentions.
- `app/native/sources/native-app/design-system/molecules/attachment-preview.swift`: Attachment preview (design-system/molecules/attachment-preview.md), 2 mentions.
- `app/native/sources/native-app/design-system/molecules/attachment.swift`: Attachment (design-system/molecules/attachment.md), 2 mentions.
- `app/native/sources/native-app/design-system/molecules/disclosure.swift`: Disclosure (design-system/molecules/disclosure.md), 2 mentions.
- `app/native/sources/native-app/design-system/molecules/source-passage.swift`: Source passage (design-system/molecules/source-passage.md), 1 mention.
- `app/native/sources/native-app/design-system/molecules/tool.swift`: Tool (design-system/molecules/tool.md), 6 mentions.
- `app/native/sources/native-app/design-system/organisms/markdown-response.swift`: Markdown response (design-system/organisms/markdown-response.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/reasoning.swift`: Reasoning (design-system/organisms/reasoning.md), 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Phosphor icon gallery](../../../../../assets/screenshots/components/dark/phosphor-icon.png)

Swift: `TranscriberPhosphorIcon(_:size:weight:badge:isDecorative:)` in `design-system/atoms/phosphor-icon.swift`.

## Source

- [`phosphor-icon.swift`](phosphor-icon.swift)
