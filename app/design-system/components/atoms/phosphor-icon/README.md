<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/atoms/phosphor-icon.md -->
# Phosphor icon

A Phosphor glyph drawn directly as a SwiftUI vector at its final frame size.

![Phosphor icon gallery](phosphor-icon.png)

| Fact | Value |
|---|---|
| Layer | Atom |
| Kind | Single part |
| Swift type | `TranscriberPhosphorIcon` |
| Code | [`phosphor-icon.swift`](phosphor-icon.swift) |
| Follows | Own design, from the Phosphor Icons 2.1.1 subset |

## When to use it

### Use it for

- An arbitrary frame size in SwiftUI.

### Use something else

- The five design-system glyph sizes and weight roles: [Icon](../icon/README.md).
- A symbol name from stored data: [Stored icon](../stored-icon/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Glyph | A filled Phosphor path on a 256 unit grid, scaled into the square frame | No |
| Badge | A second Phosphor glyph at the bottom trailing corner | Yes |

- With a badge the main glyph takes 84 percent of the frame at the top leading corner and the badge 54 percent.
- An 8 percent gap is cut out of the main glyph around the badge's convex outline. It keeps the two strokes from running together.
- `size` is the final frame at the 1.2 times optical scale.

## Variants

### Weight

| Value | Weight |
|---|---|
| `bold` | The Bold Phosphor weight, the default |
| `fill` | The Fill Phosphor weight |
| `regular` | The Regular Phosphor weight |

### Badge

| Value | Mark |
|---|---|
| `plus` | Plus |
| `gear` | Gear |
| `warning` | Warning mark |
| `questionMark` | Question mark |
| `arrowRight` | Right arrow |
| `microphone` | Microphone |
| `magnifyingGlass` | Magnifying glass |
| `check` | Check |
| `record` | Record mark |
| `waveform` | Waveform |
| `text` | Text mark |
| `chat` | Chat mark |

## States

- No interaction states. The glyph takes the surrounding foreground style.
- The enclosing control supplies any hover, pressed, focused or disabled change of ink.

## Keyboard and VoiceOver

### Keyboard

- None. The glyph is never focusable.

### VoiceOver

- Decorative by default. The enclosing control carries the accessible label.
- Pass `isDecorative: false` only inside a control that announces the glyph itself.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `name` | `TranscriberPhosphorName` | - | The glyph to draw. |
| `size` | `CGFloat` | `16` | The glyph side in points. |
| `weight` | `TranscriberPhosphorWeight` | `.bold` | The glyph weight the part draws. |
| `badge` | `TranscriberPhosphorBadge?` | `nil` | The badge the part draws. |
| `isDecorative` | `Bool` | `true` | Whether the glyph stays decorative and hidden from VoiceOver. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
No token roles were found in the component file.
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Parts

- [Attachment preview](../../molecules/attachment-preview/README.md)
- [Attachment](../../molecules/attachment/README.md)
- [Disclosure](../../molecules/disclosure/README.md)
- [Icon](../icon/README.md), [Stored icon](../stored-icon/README.md)
- [Markdown response](../../organisms/markdown-response/README.md)
- [Reasoning](../../organisms/reasoning/README.md)
- [Source passage](../../molecules/source-passage/README.md)
- [Tool](../../molecules/tool/README.md)
<!-- component-pages:where-used:end -->

## Notes for engineers

- The artwork is the pinned Phosphor Icons 2.1.1 subset, generated into `phosphor-icon.swift` by `app/design-system/scripts/generate_icons.py`.
- The file carries the Phosphor MIT notice.
- Shared badge geometry lives in `TranscriberPhosphorBadgeLayout`.
- Never hand-draw a path or use an SF Symbol where a Phosphor name exists.
