# Elevation

The depth steps that float a surface above the page.

![Elevation steps](./tokens-elevation.png)

| Fact | Value |
|---|---|
| Layer | Tokens |
| Swift type | `TranscriberElevation` |
| Code | [`elevation.swift`](../../../../native/sources/native-app/design-system/tokens/elevation.swift) |

## When to use it

- For a surface that floats above the page, choose the step that names its kind.
- For a surface that floats only part of the time, pass `nil` to draw no shadow and keep the view's identity.
- Never for glows of overlay artwork, the switch knob or guides that imitate System Settings. Those have their own drawings.

## What it holds

| Name | Use it for |
|---|---|
| `drag` | A card or row held by the pointer. |
| `floating` | A bubble, a sheet inside the window or a side panel over its page. |
| `overlay` | A menu, a panel or a tour card in front of everything in the window. |
| `spotlight` | The global search panel alone. |

- Each step carries `opacity`, `radius` and `y`, its vertical offset. The colour is the theme's `shadow`.

## Rules

- Black is the only shadow colour, so two panels of one kind sit at the same height.
- The values are plain points. The modifier scales them once with the zoom.
- One shadow call for every case keeps the view's identity, focus and scroll offset when a surface starts or stops floating.
- The shadow groups the surface's outline, so its children do not cast their own shadows.
- A `CALayer` takes the same shadow through `transcriberElevation(_:metrics:)`. A layer that keeps actual size passes fixed metrics.

## Change it safely

1. Change the opacity, radius or offset of the step in `elevation.swift`.
2. Run the token export writer named in [DESIGN.md](../../../DESIGN.md) to rebuild `tokens.json` and the token tables.
3. Run `bash scripts/app.sh look <page>` on a page that shows the surface and read the sheet.
4. Run `bash scripts/app.sh check-design`.
