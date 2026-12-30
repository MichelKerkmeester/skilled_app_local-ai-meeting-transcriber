# Segmented control

One joined bar of mutually exclusive choices, such as view modes or a meeting start choice.

![Segmented control gallery](segmented-switch.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberSegmentedControl` |
| Code | [`segmented-control.swift`](../../../../native/sources/native-app/design-system/molecules/segmented-control.swift) |
| Based on | [Untitled UI button groups](https://www.untitledui.com/react/components/button-groups), with React Aria ToggleButtonGroup and Ark UI Segment Group |
| Made for this app | One joined bar of 22 or 28 points that arrows walk and choose, as a Mac segmented control does. |

## When to use it

### Use it for

- Two or three views or modes that switch in place.
- The onboarding Ask me and Manual start choice at `regular` size.
- The Calendar page header Day, Week and Month choice.
- A page-header choice with a key cap per segment, through `shortcut`.
- A narrow panel that stacks switches: pass `fillsWidth: true`.

### Use something else

- Four or more choices: the Menu panel through `TranscriberMenuButton`.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Bar | One `backgroundRaised` face with a `surfaceBorder` edge and a `cornerGroup` corner | No |
| Buttons | The choices, joined, with a one point line between neighbours | No |
| Icon | A `glyphSmall` glyph before the name | Yes |
| Name | 13 points semibold | Yes, with an icon |
| Key cap | A `TranscriberShortcutHint` after the name | Yes |

- A button pads `spacing12` at its sides, or `spacing10` when compact.
- One label weight serves every state, so choosing never shifts a width.
- The names set the width. A tight row shortens something else and never a name here.

## Variants

### Size

| Value | Looks like | Use it for |
|---|---|---|
| `regular` | A 28 point bar | A group alone in its row |
| `compact` | A 22 point bar | A dense panel |
| `control` | A bar as high as a control of that size | A group sharing a row with buttons and fields |

### Fills width

| Value | Looks like | Use it for |
|---|---|---|
| `false` | The bar fits its names | A group alone in its row |
| `true` | Every button takes an equal share of the column | A stack of groups that share one width in a narrow panel |

## States

| State | What changes |
|---|---|
| Rest | The chosen button fills `surfaceSelected` and reads `textPrimary`, the others read `textLabel` |
| Hover | The shared button hover feedback shows on the pointer's button |
| Pressed | The shared button pressed feedback shows |
| Focused | The shared focus ring on the focused button. Keyboard navigation only, never after a click |
| Disabled | Each segment fades once to `disabledGraphic`. The bar never fades them a second time |

- Choosing cross-fades the fills briefly. Reduce Motion applies the change at once.

## Behaviour

### Unset options

- An option the caller marks `unset` reads Default to VoiceOver while chosen.

### Arrow keys

- `arrowsChoose: false` keeps the arrows from acting, for a switch that changes a running recording.

## Keyboard and VoiceOver

### Keyboard

- Maps to a WAI-ARIA radio group in single selection.
- The arrows move to the adjacent segment, choose it and wrap at the ends. Home and End jump to the first and last.
- Each segment is a Button. With Keyboard navigation on, Tab reaches it and Space or Return chooses it.
- A click moves the keyboard only with Keyboard navigation on. Otherwise nothing moves.

### VoiceOver

- Reads the group label, then each segment name with the selected trait on the chosen one.
- `accessibilityTitle` names a segment whose drawn title is empty, such as an icon-only switch.
- A chosen unset segment reads Default as its value.

## Properties

<!-- component-pages:properties:start -->
<details>
<summary><b>All 13 properties</b></summary>

| Property | Type | Default | Meaning |
|---|---|---|---|
| `options` | `[Option]` | - | The options to choose between. |
| `selection` | `Binding<Option>` | - | The chosen value, held by the caller. |
| `accessibilityLabel` | `String` | - | The spoken name for the part. |
| `size` | `TranscriberSegmentedControl.Size` | `.regular` | The size step the part takes. |
| `fillsWidth` | `Bool` | `false` | Stretches the group to its column with equal shares, for a stack of groups that share one width in a narrow panel. |
| `title` | `(Option) -> String` | - | The title for a segment, by option. |
| `symbol` | `(Option) -> String?` | `{ _ in nil }` | The glyph for a segment, by option. |
| `shortcut` | `(Option) -> TranscriberShortcut?` | `{ _ in nil }` | The keyboard shortcut for the part. |
| `accessibilityTitle` | `(Option) -> String?` | `{ _ in nil }` | The VoiceOver name of a button whose visible title is empty, such as an icon-only view switch, so its name never comes from a glyph. |
| `unset` | `(Option) -> Bool` | `{ _ in false }` | Options that stand for an unset default, such as Provider default, which VoiceOver says. |
| `help` | `(Option) -> String?` | `{ _ in nil }` | A tooltip of its own for a button. Nil keeps the name of an icon-only one. |
| `glyphWidth` | `CGFloat?` | `nil` | The width of the glyph of an icon-only button, in plain points, where a narrow card needs it narrower than the padding would make it. |
| `arrowsChoose` | `Bool` | `true` | False where arrows must not act, such as a switch that changes a running recording. |

</details>
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 14 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `cornerGroup` | `8 px` | The corner of the outer corners of a button group. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `disabledGraphic` | `0.45` | The strength of a disabled shape that has no gray of its own, such as a switch track or a drawn mark. Disabled text takes `textTertiary` once and never this dimming as well. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `calloutSemibold` | `fontSize 13 px, fontWeight 600` | The calloutSemibold type role at 13 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Appearance screen: `appearance-view.swift`
- Calendar screen: `calendar-page-view.swift`
- Components screen: `design-system/components-screen.swift`
- Dictionary screen: `dictionary-view.swift`
- Insights ranking screen: `insights-ranking-view.swift`
- Insights screen: `insights-view.swift`
- Meeting detail screen: `meeting-detail-view.swift`
- Meeting templates screen: `meeting-templates-view.swift`
- Meetings screen: `meetings-view.swift`
- Onboarding screen: `onboarding-view.swift`

### Parts

- [Capture mode switch](../capture-mode-switch/README.md)
- [Sample notes preview](../sample-notes-preview/README.md)

### Other files

- Chat settings inspector file: `chat-settings-inspector.swift`
- Meeting chat scope picker file: `meeting-chat-scope-picker.swift`
- Meeting page shells file: `meeting-page-shells.swift`
- Meeting screen source picker file: `meeting-screen-source-picker.swift`
- Sync origin display file: `sync-origin-display.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberSegmentedControlLogic` holds the radio group rules.
- Its hit outset is `max(0, 24 - plainSegmentHeight) / 2`, 1 point for the 22 point compact button.
