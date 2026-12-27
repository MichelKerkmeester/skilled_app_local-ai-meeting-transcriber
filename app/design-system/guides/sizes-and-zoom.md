# Sizes and zoom

How the main window zooms, how lengths scale and which sizes have a name.

## In short

- The main window zoom steps from 67 to 200 percent and is stored in `dashboard.zoom.v1`.
- Every theme length is a rem token: its actual-size value times the zoom factor.
- Use named roles for every length, never a free number.
- One kind of element has one step on the size ladder.
- Fluid lengths follow the width of the page container only.

## Window zoom

- View has Zoom In (Command = or Command Shift =), Zoom Out (Command -) and Actual Size (Command 0).
- The steps are 67, 75, 80, 90, 100, 110, 125, 150, 175 and 200 percent.
- The level is local presentation, kept in UserDefaults under `dashboard.zoom.v1`.
- The menu shows and stores this step alone.
- The factor every length takes is the step times the [fluid scale](sizes-and-zoom/fluid-lengths.md#fluid-scale) of the main window.

## Rem tokens

- Every size in the tables is a rem token: its base value in points at 100 percent, times the zoom factor.
- `TranscriberMetrics` holds the type, spacing, corner and reading-width tokens once.
- `TranscriberTheme` reads them through `TranscriberMetrics.live`.
- At 100 percent the factor is exactly 1, so every token keeps its listed value bit for bit.

### Using rem

- Use theme tokens and `TranscriberTheme.font(size:)`, which already scale.
- Wrap any other point literal of a main window view in `rem(_:)`.
- Never wrap a token or a theme font size a second time.
- Do not scale hairlines (0.5 and 1 point), opacities, durations, counts or weights.
- Use `TranscriberTheme.textStyle(_:)` for a system text style.
- Use `TranscriberTheme.controlSize(_:)` for a native control, which steps through the control sizes instead of scaling.
- Compare a layout breakpoint in unzoomed points: scale the threshold with `rem`.

### Fixed surfaces

- The menu bar menu, the notch, the floating indicators, the floating transcript panel and the permission guides stay at 100 percent.
- Their hosts set `transcriberZoomExempt`, and shared controls inside them read `TranscriberMetrics.fixed`.
- The Insights share card always renders with `TranscriberTheme.fixed`, so its exported image does not change with the zoom.
- A zoom change must not rebuild a view: drafts, scroll offsets, open sheets, focus, input method composition and undo survive it.

### Window minimum

- The main window minimum is 520 by 600 points at 100 percent.
- It grows with the zoom step up to 90 percent of the visible screen, never with the fluid scale.
- Check new layouts at 200 percent with the window at its minimum.

## The length rule

- No length is a free number.
- Every width, height, inset, gap, offset and font size takes a named role.
- It is a theme token, a size ladder step, a fluid page length or a constant of its component.
- A surface that keeps actual size takes the same roles through `TranscriberTheme.fixed`.
- A length macOS dictates stays in points in a named constant with its reason beside it.
- Examples are the measured notch and a window's smallest size.
- Border widths, hairlines of 1 point or less and corner radii may stay plain numbers.

### Ratchet

- The convention ratchet counts the free numbers of each file in three rules.
- `freeRem` counts a number inside `rem()` or a theme's `metric()`.
- `freeFont` counts a font size at a font call.
- `barePoints` counts a number in `frame`, `padding`, `offset` and spacing.
- A count may fall and never rises.

## Size ladder

One kind of element has one size. The steps are in points at actual size.

| Kind | Steps | Where they live |
|---|---|---|
| Control height | compact 22 in a dense panel or row, regular 28 in a header or search row, large 36 | `TranscriberControlSize` |
| Row height | sidebar 28, menu 32, list and table 36, two lines 44 | `TranscriberRowHeight` |
| Face | chip 18, beside a name 22, ringed header, rail and transcript 24, person card 36 | `TranscriberAvatarSize` |
| Glyph | micro 10 in a chip or metadata mark, small 14, medium 16, large 20, display 32 | `glyphMicro` to `glyphDisplay` |
| Type | 11, 12, 13, 14, 15, 16, 18, 20, 24 | the text roles above |
| Gap | stacked lines 2, glyph to label 6, between controls 8, within a group 12, between cards 16, between sections 24, between page parts 32 | `spacing2` to `spacing32` |
| Card padding | dense card 12, card 16, roomy card 20 | `spacing12`, `spacing16`, `spacing20` |
| Corner | key cap 4, button and chip 6, field and row 8, panel 12, card 16 | `cornerTiny`, `cornerSmall`, `cornerMedium` and `cornerSelection`, `cornerPanel`, `cornerLarge` |

- The steps 3, 5, 9, 10 and 14 are inner insets of shared parts, not page gaps.
- Some surfaces keep their own row heights.
- Settings uses 46 and 60, onboarding 56 and 64, notes 40 and Folders tree 32.

## Fluid lengths

Page gutters, column gaps and side columns follow the width of their page container. [Fluid page lengths and fluid scale](sizes-and-zoom/fluid-lengths.md) gives the roles, their limits and the fluid scale of the main window.

## Related

- [Visual language](visual-language.md)
- [Tokens](tokens.md)
- [Design token tables](../DESIGN.md)
- [Raycast style mapping](../styles/mapping.md)
