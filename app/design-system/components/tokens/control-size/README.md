# Control sizes

The one size name and height every control shares.

![Control sizes](./tokens-control-size.png)

| Fact | Value |
|---|---|
| Layer | Tokens |
| Swift type | `TranscriberControlSize` |
| Code | [`control-size.swift`](../../../../native/sources/native-app/design-system/tokens/control-size.swift) |

## When to use it

- Choose a size for buttons, icon buttons, segmented controls, menu labels, pop-ups and fields.
- Controls of one size stand on one line at one height.
- Not for a switch, which keeps the system control size. A key cap is not a control.

## What it holds

### Sizes

| Name | Use it for |
|---|---|
| `compact` | A dense panel or row. |
| `regular` | A header, a search row or a standard control. |
| `large` | A prominent control such as the setup name field. |

### What each size carries

| Name | Use it for |
|---|---|
| `height` | The control height in plain points. |
| `glyph` | The glyph side for the control. |
| `sidePadding` | The room between a text label and the edge of its control. |
| `font` | The label type role: `calloutMedium` at large, `captionMedium` at the other sizes. |

## Rules

- The lengths are plain points and pass through `rem(_:)`. The font follows the zoom by itself.
- One size name covers every control, so controls of one size line up.

## Change it safely

1. Change the height, glyph, side padding or font in `control-size.swift`.
2. Run the token export writer named in [DESIGN.md](../../../DESIGN.md) to rebuild `tokens.json` and the token tables.
3. Run `bash scripts/app.sh look <page>` on a page with the control and read the sheet.
4. Run `bash scripts/app.sh check-design`.
