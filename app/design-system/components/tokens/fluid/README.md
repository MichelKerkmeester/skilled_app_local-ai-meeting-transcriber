# Fluid page lengths

The page lengths that take a share of the width between two limits.

| Fact | Value |
|---|---|
| Layer | Tokens |
| Swift type | `TranscriberFluidLength` |
| Code | [`fluid.swift`](../../../../native/sources/native-app/design-system/tokens/fluid.swift) |

## When to use it

- For a page gutter, card gap, column gap, side column, side panel, block column, example column or day hour column.
- Never for text, controls, rows or glyphs. Those keep their ladder steps.

## What it holds

### Fluid page roles

| Name | Use it for |
|---|---|
| `pageGutter` | The side margin of a page of cards or a form. |
| `fluidCardGap` | The gap between two cards. |
| `columnGap` | The gap between two columns of a page. |
| `sideColumn` | A side column of places or names beside the main list. |
| `sidePanel` | A preview, rail or inspector beside the page. |
| `blockColumn` | The block list of the Templates page beside its editor. |
| `exampleColumn` | The live example beside the Templates editor. |
| `dayHours` | The hour column of a day page beside its cards. |

### The clamp

| Name | Use it for |
|---|---|
| `minimum`, `share`, `maximum` | The least length, the share of the container width and the most length of a role. |
| `points(width:factor:)` | The on-screen length for a container width, rounded to a whole point. |
| `columns(width:column:gap:limit:factor:)` | How many columns fit between one and a limit. |

## Rules

- The width is the page container, never the screen. An unmeasured width takes the maximum.
- A length is scaled once and stepped to a whole point. A fluid result is already scaled, so never wrap it in `rem(_:)`.
- A page length never sizes text, controls, rows or glyphs. The whole ladder follows the main window through the fluid scale in `zoom.swift`.
- `columns` counts columns of at least the column width, a gap apart. An unmeasured width takes the limit.
- `transcriberPageContainer()` publishes the container width to its content. `transcriberPageGutter()` keeps a row on the page's side margins. Outside a page a row takes the margin of a wide page.

## Change it safely

1. Change the limits or share of the role in `fluid.swift`.
2. Run the token export writer named in [DESIGN.md](../../../DESIGN.md) to rebuild `tokens.json` and the token tables.
3. Run `bash scripts/app.sh look <page>` at 1000 and 1440 points wide and read both sheets.
4. Run `bash scripts/app.sh check-design`.
