# Drag hand cursor

The pointer hand and resize cursors over drag grips, headings, panel edges and block edges.

| Fact | Value |
|---|---|
| Layer | Atom helper |
| Swift type | `DragHandCursorOwner` |
| Code | [`drag-hand-cursor.swift`](../../../../native/sources/native-app/design-system/atoms/drag-hand-cursor.swift) |

## When to use it

- For the pointer of a dedicated drag grip or heading. A click-first row does not take it.
- For a panel edge that claims the resize pointer while hovered or pulled.

## What it holds

### Pointers

| Name | Use it for |
|---|---|
| `arrow` | The default pointer when no handle claims it. |
| `openHand` | A handle under the pointer. |
| `closedHand` | A handle being dragged. |
| `resizeLeftRight` | A panel edge under the pointer or pulled for a resize. |
| `resizeUpDown` | An edge pulled up or down, such as the lower edge of a calendar block. |

### Claims

| Name | Use it for |
|---|---|
| `DragHandCursorOwner` | One owner arbitrates the pointer between handles and coalesces ordinary state changes. |
| `identifier` | Names the handle that claims the pointer. A generated id stands when none is passed. |
| `isDragging` | Says the handle is dragged. A binding version resets itself when the drag ends. |
| `isVisible` | Hides the claim while the handle stands hidden. |
| `showsResizeCursor` | Lets a panel edge claim the resize pointer instead of a hand. |

## Rules

- A held drag keeps its pointer even when another handle moves under it.
- A panel edge claims the resize pointer instead of a hand, so the two never fight.
- A release returns the arrow until a fresh hover event answers.
- A window that loses key releases a held pointer claim.
- Escape keeps its existing action while the pointer claim ends.

## Change it safely

1. Change the pointer state or claim rule in `drag-hand-cursor.swift`.
2. Run `bash scripts/app.sh look <page>` on a page with a drag grip or panel edge and read the sheet.
3. Run `bash scripts/app.sh check-design`.
