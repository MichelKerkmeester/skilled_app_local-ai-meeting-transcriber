# Shortcut hint

A key cap naming one shortcut, used in tooltips, bar hints, menu rows and the onboarding quick reference. Tier 1, a single static component. Follows Untitled UI's Dropdowns for the trailing shortcut addon and React Aria's Menu for reading the shortcut with its action.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `shortcut` | `TranscriberShortcut` | - | The keyboard shortcut for the part. | stored property |
| `style` | `TranscriberKeyCap.Style` | `.inline` | The style step the part takes. | stored property |
| `spaced` | `Bool` | `false` | Whether the shortcut glyphs stand spaced apart. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** One slot, the `key caps` surface, a single `TranscriberKeyCap` of the chosen style set from a `TranscriberShortcut`. The inline style draws the compact Raycast cap, the chip style draws the 6 point radius onboarding chip and the preview style is available where a teaching cap is needed. With `spaced` true the glyphs are separated by a space, as the onboarding quick reference shows `⌘ T`.

**Variants and sizes.** Axis `style` has `inline`, `preview` and `chip`. One size per style and one tone. The caller passes a `TranscriberShortcut` and the hint decides the glyph text from the shortcut model, so the shown key and the handled key stay one value.

**States.** Rest only, static decoration. It follows the enabled state of the control or menu item it describes and never takes hover, press or focus.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `controlHeight` | `28 px` | The height of a regular control. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing5` | `5 px` | A gap or inset of 5 points on the shared spacing scale. |
| `cornerTiny` | `4 px` | A tiny corner for a small mark. |
| `onAccent` | `#454647` | Text and glyphs drawn on an `accent` fill: Iron, or white when white contrasts more. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `accent` | `#E6E6E6` | Fills for primary actions and selection. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** None, static content hidden to VoiceOver as children and read once through the shortcut label. The owning button's accessibility label and help text carry the shortcut in words. The caps never intercept the key presses they name.

**Usage.**

- Use it inside a button label or a help line when a shortcut is worth showing.
- Use `TranscriberShortcutHint(shortcut:style:spaced:)` for onboarding quick-reference caps.
- Use a single `TranscriberKeyCap` where only a raw key label is shown.
- Never make the caps the only way to discover an action.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/about-acknowledgements.swift`: About acknowledgements file, 1 mention.
- `app/native/sources/native-app/calendar-page-view.swift`: Calendar screen, 1 mention.
- `app/native/sources/native-app/design-system/molecules/list-row.swift`: Selection plate, List row (design-system/molecules/selection-plate.md, design-system/molecules/list-row.md), 2 mentions.
- `app/native/sources/native-app/design-system/molecules/segmented-control.swift`: Segmented control (design-system/molecules/segmented-control.md), 1 mention.
- `app/native/sources/native-app/design-system/molecules/underline-tabs.swift`: Underline tabs (design-system/molecules/underline-tabs.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/action-bar.swift`: Action bar (design-system/organisms/action-bar.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/action-panel.swift`: Action panel (design-system/organisms/action-panel.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/date-field.swift`: Date field, Calendar (design-system/organisms/date-field.md, design-system/organisms/calendar.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/meeting-now-overlay.swift`: Meeting now overlay (design-system/organisms/meeting-now-overlay.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/sidebar-view.swift`: Sidebar (design-system/organisms/sidebar.md), 5 mentions.
- `app/native/sources/native-app/dictionary-view.swift`: Dictionary screen, 1 mention.
- `app/native/sources/native-app/meeting-detail-view.swift`: Meeting detail screen, 1 mention.
- `app/native/sources/native-app/meeting-speaker-assignment-view.swift`: Meeting speaker assignment screen, 1 mention.
- `app/native/sources/native-app/meetings-today-line.swift`: Meetings today line file, 1 mention.
- `app/native/sources/native-app/meetings-today-overview.swift`: Meetings today overview file, 1 mention.
- `app/native/sources/native-app/onboarding-view.swift`: Onboarding screen, 1 mention.
- `app/native/sources/native-app/overlay-artwork/compositions.swift`: Compositions file, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Shortcut hint gallery](../../../../../assets/screenshots/components/dark/shortcut-hint.png)

Swift: `TranscriberShortcutHint(shortcut:style:spaced:)` in `design-system/atoms/key-cap.swift`.

## Source

- [`key-cap.swift`](key-cap.swift)
