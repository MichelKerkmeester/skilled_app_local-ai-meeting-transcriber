# Size ladder

The row heights and avatar sizes that have a role.

![Size ladder](./tokens-size-ladder.png)

| Fact | Value |
|---|---|
| Layer | Tokens |
| Swift type | `TranscriberRowHeight`, `TranscriberAvatarSize` |
| Code | [`size-ladder.swift`](../../../../native/sources/native-app/design-system/tokens/size-ladder.swift) |

## When to use it

- Choose the row height for a sidebar, menu, list or two-line row.
- Choose the face size for a chip, a row, a stack, a page header or a person card.
- Other kinds keep their own ladders: control heights in [Control sizes](../control-size/README.md), glyph and type roles in the [theme](../theme/README.md).

## What it holds

### Row heights

| Name | Use it for |
|---|---|
| `sidebar` | A row of the sidebar. |
| `menu` | A one line row of a menu or a picker. |
| `list` | A one line row of a list or a table. |
| `twoLine` | A row with a second line or a stack of faces. |

### Avatar sizes

| Name | Use it for |
|---|---|
| `chip` | Inside a chip. |
| `row` | Beside a name in a row. |
| `face` | In a stack with its ring, a page header, a rail or a transcript. |
| `card` | On the card of one person. |

- Each avatar size carries the face side and its initials size.

## Rules

- Values are unzoomed points. A caller scales them once through `rem(_:)` or its `TranscriberMetrics`.
- The rows of settings, notes, the Places column and onboarding keep heights their surfaces name.
- One kind of element has one size on every page.

## Change it safely

1. Change the height or face side in `size-ladder.swift`.
2. Run the token export writer named in [DESIGN.md](../../../DESIGN.md) to rebuild `tokens.json` and the token tables.
3. Run `bash scripts/app.sh look <page>` on a page that shows it and read the sheet.
4. Run `bash scripts/app.sh check-design`.
