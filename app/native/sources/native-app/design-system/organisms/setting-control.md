# Setting control

The rendered control for one persistent setting definition. Tier 1, a single component. Follows the app's canonical setting definition contract, with Untitled UI's Inputs for a labelled setting control and Untitled UI's Toggles for a switch row that keeps its label and hint.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `controller` | `TranscriberController` | - | The app controller the part reads. | stored property |
| `id` | `String` | - | The setting id the control edits. | stored property |
| `allowedChoiceIDs` | `Set<String>?` | `nil` | The choice ids the setting control may offer, when limited. | stored property |
| `onShortcutCapture` | `((ShortcutAssignment, String) -> Void)?` | `nil` | Called with the captured shortcut assignment. | stored property |
| `showsUnavailableReason` | `Bool` | `true` | Whether the control draws the definition's reason and recovery action itself. A row that places those slots in its label column turns this off so the slots are never drawn twice. | stored property |
| `permissions` | `OnboardingPermissionSnapshot?` | `nil` | The grants to read availability from, when the host has one reading for many controls. Without it each gated definition asks macOS itself. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Reads one `TranscriberSetting` definition by id. It draws a switch when the choices are exactly `on`/`off`. It draws a discrete stepped slider for a nonempty `discreteSlider` definition. Every other definition uses a standard or language pop-up menu. Text-menu and preset definitions use the pop-up branch. There is no separate add-action branch. Slots in drawing order: the `control`, the `label reason` line shown in the label column when the setting cannot apply, the `inline recovery action` such as Review access that opens the missing permission beside the reason, the unavailable reason under a blocked switch. A failed save opens the alert `Setting could not be changed`. `SettingsRow` places the label reason and recovery action in its label column from `TranscriberSettingAvailability`. `AvailabilitySlots` and `InlineRecoveryAction` draw the same slots for settings rows, search hits and shortcut rows. A definition whose presentation is `.languageMenu` uses the shared pop-up language contract. In a settings row the control stands in the middle of label and description. In the form, from three text lines on the first control stands on the first line with anything under it following down. In a card the control stands in the middle of its row at every line count. The card of a settings group keeps 8 points above its first row and under its last one, so a control there never stands against its edge.

**Variants and sizes.** No visual variant axis. The definition decides the control kind, options and availability. Inside a settings card the pop-up takes the card's one menu width, fitted to the longest name in the card and clamped between 160 and 240 points (`SettingsLayout.menuWidth`); a name longer than the width cuts in the middle and stands whole on hover and to VoiceOver. Text fields beside such a menu keep the 275 point column. In a settings row the control column is 275 points wide at regular width and stacks below the label under 540 points of content width. A menu row reserves the card menu width, so its label uses the room up to the menu. `allowedChoiceIDs` filters the snapshot's choices before the control branch is chosen. On pop-up selection, an unavailable choice with a fix runs that fix first. Otherwise, when `shortcutCapturePreparation` returns a `ShortcutAssignment` and `onShortcutCapture` is nonnil, the callback receives that assignment and the choice ID instead of the setting being applied directly. Other selections apply directly. A language definition opens its shared language menu on the checked value, fits whole rows, reports scrolling and traps focus until a choice or Escape. One row width from the settings layout. A choice may carry a `ChoiceHint`: a second line that says what the choice does, where audio goes or what is missing, so the name itself stays short beside the fixing step, and the one step that fixes it, such as Connect or Download, in the value column. The list draws that step as the outlined regular button, since a bare grey word reads as disabled. Every switch is the automatic size, 36 by 20, in every form. The slider presentation draws the app's stepped track without a heading, so its marks and thumb follow the zoom. Review access, Download, Connect and the other actions beside a setting are the regular 28 point button, as high as the selects in their card. In the form a row is 46 points high, or 60 with one line of description, hairline included. In cards a row keeps 8 points above and below its content and is at least the two line step at 44 points high. It grows when its words take a second line.

**States.** Rest, focused, disabled, unavailable and error. Hover belongs to the control. An unavailable definition shows its label reason. An unavailable toggle is disabled when its target `on`/`off` choice is blocked. Pop-ups stay enabled when filtered choices exist. Sliders are disabled when fewer than two choices exist. Unavailable menu rows are disabled individually unless they offer a fix or shortcut capture with `onShortcutCapture`. A blocked permission offers its inline Review access recovery action in the same row. A save error opens the alert `Setting could not be changed`.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `successText` | `#59D499` | Success status labels, legible on cards and success tints. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The contained control keeps its keyboard and VoiceOver contract. A switch toggles with Space. A standard pop-up and a language menu open with Space, Return, Up or Down. Up and Down open the closed control without changing its value. A language menu keeps arrows, Return and Escape inside its open panel. The row label names the setting, the value is read with the control, and the label reason and recovery action stay beside the label in reading order. Voice-eligible definitions are announced through the settings catalog.

**Usage.**

- Use it in Settings, settings search, Models and Shortcuts rows for every persistent setting.
- Use `SettingsRow` for the label and layout around it, passing `TranscriberSettingControl.availability(forSettingID:definitions:config:)` as its `availability` when the reason belongs in the label column.
- Pass `showsUnavailableReason: false` when the row draws the same availability slots itself so they are never read twice.
- Give a choice that cannot run yet a `choiceHint` with its fixing step, so it stays usable. Without one it is drawn disabled, and its second line gives the definition's reason in place of what the choice does.
- Declare the setting once in `settings-definitions.swift` and mark a language definition with `presentation: .languageMenu`.
- Use `TranscriberPopUpButton` directly when a finite choice appears outside Settings.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/design-system/organisms/setting-row.swift`: Settings form skeleton (design-system/organisms/settings-form-skeleton.md), 1 mention.
- `app/native/sources/native-app/dictation-formatting-settings-view.swift`: Dictation formatting settings screen, 1 mention.
- `app/native/sources/native-app/dictation-sound-settings-view.swift`: Dictation sound settings screen, 1 mention.
- `app/native/sources/native-app/models-view.swift`: Models screen, 9 mentions.
- `app/native/sources/native-app/settings-section-list.swift`: Settings section list file, 5 mentions.
- `app/native/sources/native-app/settings-view.swift`: Settings screen, 7 mentions.
- `app/native/sources/native-app/shortcuts-table-layout.swift`: Shortcuts table layout file, 1 mention.
- `app/native/sources/native-app/shortcuts-view.swift`: Shortcuts screen, 8 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Setting control gallery](../../../../../assets/screenshots/components/dark/setting-control.png)

Swift: `TranscriberSettingControl(controller:id:allowedChoiceIDs:onShortcutCapture:showsUnavailableReason:permissions:)` in `setting-control.swift`. `permissions` is the one grant reading a host shares across many controls. Without it each gated definition asks macOS itself.

## Source

- [`setting-control.swift`](setting-control.swift)
