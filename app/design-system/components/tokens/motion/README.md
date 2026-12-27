# Motion

The durations and curves of the app's chrome motion.

| Fact | Value |
|---|---|
| Layer | Tokens |
| Swift type | `TranscriberMotion` |
| Code | [`motion.swift`](../../../../native/sources/native-app/design-system/tokens/motion.swift) |

## When to use it

- For short feedback such as hover, press, selection and reveal in app chrome.
- Charts read `TranscriberChartMotion` in the [theme](../theme/README.md) and overlay artwork reads its motion tokens there.

## What it holds

### Durations

| Name | Use it for |
|---|---|
| `feedbackDuration` | A colour that answers the pointer or a switch knob that moves. |
| `navigationDuration` | A selection or a page that changes place. |
| `revealDuration` | A part of a page or panel that appears or leaves. |
| `pressInDuration` | Press compression settling. |
| `pressReleaseDuration` | Press release settling. The action never waits for it. |
| `hoverDuration` | A row or result that answers the pointer moving over it. |
| `completionSweepDuration` | The sweep that draws the completion outline around the notch. |
| `edgeGlowDuration` | The settle of the notch edge glow after an edge event. |

### Animations

| Name | Use it for |
|---|---|
| `feedback` | Ease out over `feedbackDuration`. |
| `navigation` | Ease in and out over `navigationDuration`. |
| `reveal` | Ease out over `revealDuration`. |
| `pressIn` | Ease out over `pressInDuration`. |
| `pressRelease` | Ease out over `pressReleaseDuration`. |
| `pressedScale` | Visual scale of a pressed control. Layout and hit regions keep their full size. |
| `pulse` | A loop that goes and returns, for a mark that draws attention in its place. |
| `spin` | A loop that turns without returning, for a mark that shows work still running. |

## Rules

- Durations are seconds and never follow the zoom.
- Reduce Motion removes every animation and keeps the instant state change. `animation(_:reduceMotion:)` returns nil.
- Pressed colours appear immediately. Leaving the pressed state fades back.
- The action never waits for a press animation. Layout and hit regions keep their full size.
- A render host can force the shared setting or set `transcriberReducedMotion` for one part alone.

## Change it safely

1. Change the duration or curve in `motion.swift`.
2. Run the token export writer named in [DESIGN.md](../../../DESIGN.md) to rebuild `tokens.json` and the token tables.
3. Run `bash scripts/app.sh look <page>` on a part that moves and read the sheet.
4. Run `bash scripts/app.sh check-design`.
