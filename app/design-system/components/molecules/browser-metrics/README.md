# Browser metrics

The merged browser's sizes in unzoomed points.

| Fact | Value |
|---|---|
| Layer | Molecule helper |
| Swift type | `TranscriberBrowserMetrics` |
| Code | [`browser-metrics.swift`](../../../../native/sources/native-app/design-system/molecules/browser-metrics.swift) |

## When to use it

- For the browser rows, the avatar stack and the static avatar reading variant.
- For the places, list, rail and preview pane steps these parts share.

## What it holds

### Columns and panes

| Name | Use it for |
|---|---|
| `column` | A browser column width. |
| `places` | The places column when it is the only place column at the browser root. |
| `ancestor` | The width cap every ancestor column takes beside the active level. |
| `tightPlaces` | The places column of the tightest wide page that keeps all three panes. |
| `tightList` | The least list width of that tightest wide page. |
| `rail` | The compact sidebar rail beside the narrow library. |
| `preview` | The preview pane, full width. `TranscriberPageGrid` reads it. |
| `compactPreview` | The preview pane beside a small page. |
| `pairedList` | The least width the active level keeps beside the places column before the two columns scroll. |

### Rows and faces

| Name | Use it for |
|---|---|
| `header` | The path row height. |
| `place` | A browser place row height. |
| `meeting` | A browser meeting row height. |
| `avatar` | The face side, from `TranscriberAvatarSize.face`. |
| `chip` | The browser chip height. |
| `overlap` | How far browser avatars overlap. |
| `card` | The browser person card width. |
| `avatarLimit` | How many faces read at a glance before a +N count. |

### Timing

| Name | Use it for |
|---|---|
| `control` | The height of the Today line's controls beside the list. |
| `hoverDelay` | How long a pointer rests before a hover card opens. Long enough that crossing a row does not open one. |

## Rules

- The sizes are unzoomed points. Callers pass them through `rem(_:)`.
- The page's pane widths come from `MeetingsPaneWidths`.
- The page grid and the fluid lengths read these steps.

## Change it safely

1. Change the size in `browser-metrics.swift`.
2. Run `bash scripts/app.sh look <page>` on the Meetings page and read the sheet.
3. Run `bash scripts/app.sh check-design`.
