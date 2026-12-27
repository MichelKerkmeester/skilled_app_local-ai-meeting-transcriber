# Layers and window levels

The stacking order of views and windows in the app.

| Fact | Value |
|---|---|
| Layer | Tokens |
| Swift type | `TranscriberLayer`, `TranscriberWindowLevel` |
| Code | [`layer.swift`](../../../../native/sources/native-app/design-system/tokens/layer.swift) |

## When to use it

- A surface that stands over the page takes `panel`. A message that stands over every panel takes `toast`.
- A floating window sets its level by its kind: floating panel, guide, status surface, menu, veil or notice.

## What it holds

### View layers

| Name | Use it for |
|---|---|
| `raised` | A part raised over the row or card beside it. |
| `cover` | A sheet or overlay covering the page under it. |
| `panel` | A panel in front of the page and its scaffolding. |
| `toast` | A tour invitation or notice in front of every panel. |

### Window levels

| Name | Use it for |
|---|---|
| `floating` | A floating panel or popover over the main window. |
| `guide` | A guide one step above a floating panel. |
| `status` | A surface that stands with the menu bar surfaces. |
| `menu` | A menu panel over every other window. |
| `veil` | The veil over the main window for a full screen notice. |
| `notice` | A notice that stands over system windows. |

## Rules

- `TranscriberLayer` is the stacking order of one view over its neighbours in the same parent. Each case carries the offset a SwiftUI stack reads.
- `TranscriberWindowLevel` carries the AppKit level a surface of that kind sets itself, so floating windows stack in one named order.

## Change it safely

1. Change the order in `layer.swift`.
2. Run the token export writer named in [DESIGN.md](../../../DESIGN.md) to rebuild `tokens.json` and the token tables.
3. Run `bash scripts/app.sh look <page>` on a floating panel or menu and read the sheet.
4. Run `bash scripts/app.sh check-design`.
