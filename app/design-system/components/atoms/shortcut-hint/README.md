# Shortcut hint

A key cap naming one shortcut in tooltips, bar hints, menu rows and onboarding.

![Shortcut hint gallery](shortcut-hint.png)

| Fact | Value |
|---|---|
| Layer | Atom |
| Kind | Single part |
| Swift type | `TranscriberShortcutHint` |
| Code | [`key-cap.swift`](../../../../native/sources/native-app/design-system/atoms/key-cap.swift) |
| Based on | [Untitled UI dropdowns](https://www.untitledui.com/react/components/dropdowns), with React Aria Menu |
| Made for this app | Keys stand beside the action that they run, as a Mac menu does. |

## When to use it

### Use it for

- Inside a button label or a help line when a shortcut is worth showing.
- Onboarding quick-reference caps, with `TranscriberShortcutHint(shortcut:style:spaced:)`.

### Use something else

- A raw key label without a `TranscriberShortcut`: [Key cap](../key-cap/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Key caps | A single `TranscriberKeyCap` of the chosen style, set from a `TranscriberShortcut` | No |

- With `spaced` true the glyphs are separated by a space, as `⌘ T`.
- The hint decides the glyph text from the shortcut model, so the shown key and the handled key stay one value.

## Variants

### Style

| Value | Looks like | Use it for |
|---|---|---|
| `inline` | The compact Raycast cap, the default | Tooltips, bar hints and menu rows |
| `preview` | A preview teaching cap | A teaching cap |
| `chip` | A 6 point radius onboarding chip | An onboarding shortcut chip |

- There is one size per style and one tone.

## States

- Rest only. The hint is static decoration and never takes hover, press or focus.
- It follows the enabled state of the control or menu item it describes.

## Keyboard and VoiceOver

### Keyboard

- None. The caps never intercept the key presses they name.

### VoiceOver

- The hint is static content, hidden to VoiceOver as children and read once through the shortcut label.
- The owning button's accessibility label and help text carry the shortcut in words.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `shortcut` | `TranscriberShortcut` | - | The keyboard shortcut for the part. |
| `style` | `TranscriberKeyCap.Style` | `.inline` | The style step the part takes. |
| `spaced` | `Bool` | `false` | Whether the shortcut glyphs stand spaced apart. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 18 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `controlHeight` | `28 px` | The height of a regular control. |
| `cornerKeyCap` | `4 px` | The corner of a key cap. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `disabledGraphic` | `0.45` | The strength of a disabled shape that has no gray of its own, such as a switch track or a drawn mark. Disabled text takes `textTertiary` once and never this dimming as well. |
| `spacing5` | `5 px` | A gap or inset of 5 points on the shared spacing scale. |
| `statusBorder` | `0.3` | The edge strength of every status surface. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `onAccent` | `#454647` | Text and glyphs drawn on an `accent` mark: Iron, or white when white contrasts more. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `accent` | `#E6E6E6` | Fills for selection marks, check boxes, progress and played bars. Never the resting face of a button. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Calendar screen: `calendar-page-view.swift`
- Dictionary screen: `dictionary-view.swift`
- Meeting detail screen: `meeting-detail-view.swift`
- Meeting speaker assignment screen: `meeting-speaker-assignment-view.swift`
- Onboarding screen: `onboarding-view.swift`

### Parts

- [Action bar](../../organisms/action-bar/README.md)
- [Action panel](../../organisms/action-panel/README.md)
- [Date field](../../organisms/date-field/README.md), [Calendar](../../organisms/calendar/README.md)
- [Meeting now overlay](../../organisms/meeting-now-overlay/README.md)
- [Segmented control](../../molecules/segmented-control/README.md)
- [Selection plate](../../molecules/selection-plate/README.md), [List row](../../molecules/list-row/README.md)
- [Sidebar](../../organisms/sidebar/README.md)
- [Underline tabs](../../molecules/underline-tabs/README.md)

### Other files

- About acknowledgements file: `about-acknowledgements.swift`
- Calendar screen head file: `calendar-screen-head.swift`
- Compositions file: `overlay-artwork/compositions.swift`
- Meetings today line file: `meetings-today-line.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberShortcutHint` draws `TranscriberKeyCap` with `shortcut.label`, or the space-joined glyphs when `spaced` is true.
- It sets one accessibility label equal to the shortcut label.
- Never make caps the only way to discover an action.
