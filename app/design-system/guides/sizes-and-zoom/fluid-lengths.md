# Fluid page lengths and fluid scale

How page lengths follow their container and how the whole app follows the main window width.

## In short

- `TranscriberFluidLength` is the Swift form of CSS `clamp()` for page lengths.
- It takes a share of the page container width between two limits.
- The result is already scaled, so never wrap it in `rem(_:)`.
- The main window width also adds a fluid scale to every rem length.

## Fluid page lengths

- `TranscriberFluidLength` takes a share of the width of the page container, never of the screen.
- The share stays between two limits and is read in unzoomed points.
- The result is scaled once and stepped to a whole point.
- Use it only for page lengths.

### Roles

| Role | Limits | Share |
|---|---|---|
| `pageGutter` | 16 to 24 | 4 percent |
| `fluidCardGap` | 12 to 16 | 2.7 percent |
| `columnGap` | 16 to 24 | 3 percent |
| `sideColumn` | 200 to 268 | 25 percent |
| `sidePanel` | 284 to 344 | 30 percent |
| `blockColumn` | 160 to 180 | 20 percent |
| `exampleColumn` | 284 to 344 | 37.5 percent |
| `dayHours` | 320 to 440 | 43 percent |

- The older `cardGap` name is a deprecated alias of `fluidCardGap`.

### Columns

- `TranscriberFluidLength.columns(width:column:gap:limit:)` gives the number of cards in a line.
- The Insights cards use the column count of their content width.
- Under a page of 900 points the cards stand in one column.
- From there the count follows the fluid column rule. It uses a 360 point column, the page grid card gap and a limit of three.
- Three columns start at 1112 points of content.
- The content is the page less two gutters and never wider than the wide column of 1240 points, centred.
- Daily activity takes two of three columns.
- A row that cannot be filled shares its width among its cards.

### Page width

- A page marks its outer container with `transcriberPageContainer()`.
- Its content reads `transcriberPageWidth`.
- Without a container the width is zero and every role takes its maximum, the size of the wide page.
- A page length never sizes text, controls, rows or glyphs, which keep their ladder steps.

## Fluid scale

- The whole app follows the width of the main window, as a stylesheet with a fluid root font size does.
- `TranscriberFluidScale` in `zoom.swift` reads the window's content width in points on screen.

### Scale curve

| Window width | Scale |
|---|---|
| 1000 and narrower | 0.90 |
| 1000 to 1440 | A straight line from 0.90 to 1.00 |
| 1440 to 1920 | 1.00 |
| 1920 to 5120 | A straight line from 1.00 to 1.12 |
| 5120 and wider | 1.12 |

### How it moves

- `TranscriberZoom.factor` is the operator's step times the scale.
- The scale multiplies the step and never replaces it.
- The View menu, its percent label, the zoom commands and `dashboard.zoom.v1` hold the step alone.
- The scale moves in steps of 0.02.
- A width passes a border by 8 points before the scale follows. That way a resize neither lays out at every point nor flickers.
- Only the main window drives it, with its whole content width.
- Hiding the sidebar changes nothing and full screen counts as its own width.
- Closing the window keeps the last scale, and it is set before the first frame is drawn.

### What follows the scale

- Surfaces at actual size do not follow: the notch, the floating notices, the menu bar and the share card.
- Sheets, panels, menus and the other zoomed windows do.
- A window minimum takes the step alone. A minimum that held the scale could resize the window the scale is read from.
- Breakpoints and pane widths still divide by `factor`, which changes nothing about the window.
- The scale alone never takes text under 11 points.
- It then stays at 11, or at the size the step gives when that is smaller. So zoom under 100 percent works as before.
- Theme type roles, `nativeFont` and `textStyle` do this already.
- A font built by hand takes `TranscriberTheme.textSize(_:)`.

### Other rules

- Native controls have fixed sizes, so they step with the operator's zoom alone.
- A page length from `TranscriberFluidLength` divides by `factor` and scales once, so nothing is scaled twice.
- Tests and picture runs stay at scale 1.
- A picture names a scale with a term such as `@scale90`.

## Related

- [Sizes and zoom](../sizes-and-zoom.md)
- [Tokens](../tokens.md)
- [Design token tables](../../DESIGN.md)
