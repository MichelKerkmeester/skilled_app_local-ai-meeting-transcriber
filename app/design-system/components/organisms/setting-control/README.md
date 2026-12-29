# Setting control

The rendered control for one persistent setting definition in Settings and related rows.

![Setting control gallery](setting-control.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Single part |
| Swift type | `TranscriberSettingControl` |
| Code | [`setting-control.swift`](../../../../native/sources/native-app/design-system/organisms/setting-control.swift) |
| Based on | No Untitled UI part, the settings row of macOS |
| Made for this app | One row that picks the switch, menu or slider a setting needs and says why it is off. |

## When to use it

### Use it for

- Every persistent setting in Settings, settings search, Models and Shortcuts rows.

### Use something else

- The label and layout around it: `SettingsRow`.
- A finite choice outside Settings: [Pop-up button](../pop-up-button/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Control | A switch, a stepped slider or a standard or language pop-up menu | No |
| Label reason | The line in the label column when the setting cannot apply | Yes |
| Inline recovery action | A regular 28 point button such as Review access | Yes |
| Unavailable reason | The reason under a blocked switch | Yes |

- It reads one `TranscriberSetting` definition by id. The definition decides the control kind, options and availability.
- It draws a switch when the choices are exactly `on` and `off`.
- It draws a discrete stepped slider for a nonempty `discreteSlider` definition.
- Every other definition uses a standard or language pop-up menu. Text-menu and preset definitions use the pop-up branch.
- There is no separate add-action branch.
- `SettingsRow` places the label reason and recovery action in its label column from `TranscriberSettingAvailability`.
- `AvailabilitySlots` and `InlineRecoveryAction` draw the same slots for settings rows, search hits and shortcut rows.

## Sizes

- Every switch is 36 by 20 in every form.
- Inside a settings card a pop-up takes the card's one menu width. The width fits the longest name in the card and is clamped between `SettingsLayout.menuMinimumWidth` (160 points) and `SettingsLayout.menuMaximumWidth` (240 points).
- Text fields beside such a menu keep the 275 point column.
- In a settings row the control column is 275 points wide at regular width. It stacks below the label under 540 points of content width.
- Review access, Download, Connect and the other actions beside a setting are the regular 28 point button. It is as high as the selects in their card.
- In the form a row is 46 points high, or 60 with one line of description, hairline included.
- In cards a row keeps 8 points above and below its content. It is at least the two line step at 44 points high.
- A card row grows when its words take a second line.

## States

| State | What changes |
|---|---|
| Rest | The control shows. Hover belongs to the control |
| Unavailable | The definition shows its label reason |
| Disabled | An unavailable toggle is disabled when its target `on`/`off` choice is blocked |
| Error | A save error opens the alert "Setting could not be changed" |

- Pop-ups stay enabled when filtered choices exist. Sliders are disabled when fewer than two choices exist.
- Unavailable menu rows are disabled individually unless they offer a fix or shortcut capture with `onShortcutCapture`.
- A blocked permission offers its inline Review access recovery action in the same row.

## Behaviour

### Row placement

- In a settings row the control stands in the middle of label and description.
- In the form, from three text lines on the first control stands on the first line with anything under it following down.
- In a card the control stands in the middle of its row at every line count.
- The card of a settings group keeps 8 points above its first row and under its last one. A control there never stands against its edge.

### Menu width and rows

- A name longer than the card menu width cuts in the middle and stands whole on hover and to VoiceOver.
- A menu row reserves the card menu width, so its label uses the room up to the menu.
- One row width comes from the settings layout.
- `allowedChoiceIDs` filters the snapshot's choices before the control branch is chosen.

### Choosing a value

- On pop-up selection an unavailable choice with a fix runs that fix first.
- Otherwise, when `shortcutCapturePreparation` returns a `ShortcutAssignment` and `onShortcutCapture` is nonnil, the callback receives that assignment and the choice ID. The setting is not applied directly.
- Other selections apply directly.
- A language definition opens its shared language menu on the checked value. It fits whole rows, reports scrolling and traps focus until a choice or Escape.
- A choice may carry a `ChoiceHint`: a second line that says what the choice does, where audio goes or what is missing.
- The hint keeps the name short beside the fixing step, such as Connect or Download, in the value column.
- The list draws that step as the outlined regular button, since a bare grey word reads as disabled.
- Without a hint a blocked choice is drawn disabled. Its second line gives the definition's reason in place of what the choice does.

### Slider

- The slider presentation draws the app's stepped track without a heading, so its marks and thumb follow the zoom.

## Keyboard and VoiceOver

### Keyboard

- The contained control keeps its keyboard and VoiceOver contract.
- A switch toggles with Space.
- A standard pop-up and a language menu open with Space, Return, Up or Down. Up and Down open the closed control without changing its value.
- A language menu keeps arrows, Return and Escape inside its open panel.

### VoiceOver

- The row label names the setting. The value is read with the control.
- The label reason and recovery action stay beside the label in reading order.
- Voice-eligible definitions are announced through the settings catalog.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `controller` | `TranscriberController` | - | The app controller the part reads. |
| `id` | `String` | - | The setting id the control edits. |
| `allowedChoiceIDs` | `Set<String>?` | `nil` | The choice ids the setting control may offer, when limited. |
| `onShortcutCapture` | `((ShortcutAssignment, String) -> Void)?` | `nil` | Called with the captured shortcut assignment. |
| `showsUnavailableReason` | `Bool` | `true` | Whether the control draws the definition's reason and recovery action itself. A row that places those slots in its label column turns this off so the slots are never drawn twice. |
| `permissions` | `OnboardingPermissionSnapshot?` | `nil` | The grants to read availability from, when the host has one reading for many controls. Without it each gated definition asks macOS itself. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `successText` | `#59D499` | Success status labels, legible on cards and success tints. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Dictation formatting settings screen: `dictation-formatting-settings-view.swift`
- Dictation sound settings screen: `dictation-sound-settings-view.swift`
- Models screen: `models-view.swift`
- Settings screen: `settings-view.swift`
- Shortcuts screen: `shortcuts-view.swift`

### Parts

- [Settings form skeleton](../settings-form-skeleton/README.md)

### Other files

- Settings section list file: `settings-section-list.swift`
- Shortcuts table layout file: `shortcuts-table-layout.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Pass `TranscriberSettingControl.availability(forSettingID:definitions:config:)` as a row's `availability` when the reason belongs in the label column.
- Pass `showsUnavailableReason: false` when the row draws the same availability slots itself, so they are never read twice.
- `permissions` is the one grant reading a host shares across many controls. Without it each gated definition asks macOS itself.
- Declare the setting once in `settings-definitions.swift` and mark a language definition with `presentation: .languageMenu`.
- A new finite setting needs only its definition and a control with that ID.
