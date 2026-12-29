# Pointer and cut text

The pointer over a control, and the whole text of a line that is cut.

| Fact | Value |
|---|---|
| Layer | Atom helper |
| Swift type | `TranscriberPlainButtonStyle` |
| Code | [`pointer-and-cut.swift`](../../../../native/sources/native-app/design-system/atoms/pointer-and-cut.swift) |

## When to use it

- A shared style or part takes `transcriberClickable()`. A button that draws itself takes `.transcriberPlain`.
- A tap gesture that opens or picks something takes `transcriberPointer()`, and a field `transcriberPointer(.text)`.
- A text that may be cut takes `transcriberCut(_:lines:)` in place of a line limit.
- A control with its own explanation takes `transcriberHelp(_:)`.

## What it holds

### Pointers

| Name | Use it for |
|---|---|
| `hand` | Everything a click acts on. |
| `text` | The whole of a text field, its padding and icon too. |
| `arrow` | A disabled control and everything else. |

### Cut text

| Name | Use it for |
|---|---|
| `transcriberCut` | Draws the lines and gives the whole text only while it is cut. |
| `transcriberCutArea` | Gives the cut texts inside an element over all of it. |
| `transcriberHelp` | An explanation, read after the whole text of a cut name. |
| `transcriberWholeHelp` | One tooltip over an element that already holds its texts. |

## Rules

- The hand and the tooltip come from the hover. The pointer styles and the tooltip of the system show nothing in the main window.
- A button that is only an icon always takes `transcriberHelp(_:)` with what it does.
- A tooltip of a cut text shows only while the text is really cut at this width and zoom.
- The whole text comes first, then the explanation.
- Drag grips and panel edges keep their own owner, the drag hand cursor.
- Nothing runs a page body again when the pointer moves.

## Change it safely

1. Change the pointer or the cut rule in `pointer-and-cut.swift`.
2. Run the suites with `Cursor` and `Tooltip` in their names.
3. Try the pointer and the tooltip by hand, because a picture shows neither.
