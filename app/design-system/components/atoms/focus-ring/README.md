# Focus ring

The shared keyboard focus ring of the app.

| Fact | Value |
|---|---|
| Layer | Atom helper |
| Swift type | `TranscriberFocusRingPlacement` |
| Code | [`focus-ring.swift`](../../../../native/sources/native-app/design-system/atoms/focus-ring.swift) |

## When to use it

- Put the shared ring on a focusable control after its fill and border. No other file strokes `accentText` around a control.
- Use the outside ring by default.
- Use the inside ring for a full-width row, a table cell or a field. The outside ring would be cut by a neighbour or the scroll edge.
- A [Search field](../../molecules/search-field/README.md) does not use it. Its caret is enough.

## What it holds

### Placements

| Name | Use it for |
|---|---|
| `outside` | Clears the control by a dark `backgroundBase` gap and strokes `accentText` outside it. |
| `inside` | Strokes `accentText` inside the shape, for a row, table cell or field. |

### The rule

| Name | Use it for |
|---|---|
| `TranscriberKeyboardFocus` | The focus value a style reads for its fill or border change. |
| `showsForPointer` | Shows the ring for the pointer on a boxed text field because a click places the caret. |
| `TranscriberFocusRingLogic` | Decides whether the ring draws. |

## Rules

- A gallery's forced focus draws the ring. Real focus draws it only after keyboard navigation.
- A disabled control never draws the ring.
- A ring a group suppresses never draws, not even for a gallery's forced focus, because the group owns the one ring.
- The ring follows the last input, the forced state, the enabled state and the zoom.
- The ring uses `focusRingWidth` for its stroke and `focusRingGap` for its gap.

## Change it safely

1. Change the placement or rule in `focus-ring.swift`.
2. Run `bash scripts/app.sh look <part>` on a focusable part and read the sheet.
3. Run `bash scripts/app.sh check-design`.
