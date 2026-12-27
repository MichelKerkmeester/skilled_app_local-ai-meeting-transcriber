# Badge

A small label that names a status, a source or a tag beside the content it describes. Tier 1, a single component. Follows Untitled UI's Badge (`base/badges`) for its anatomy and its rule that status reads in words, and keeps the app's one size and rationed hues rather than Untitled UI's sizes and twelve colours.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `text` | `String` | - | The words the part shows or edits. | stored property |
| `tone` | `TranscriberBadgeTone` | `.neutral` | The tone the part takes. | stored property |
| `monospaced` | `Bool` | `false` | Fixed pitch for a short identifier that is read as a token, such as a device name. | stored property |
| `symbol` | `String?` | `nil` | A leading glyph, for a badge whose source is read at a glance rather than word by word. | stored property |
| `dot` | `Color?` | `nil` | A leading status dot for a badge that reports a live state. The label still says the state in words, so a reader never has to tell the hues apart. | stored property |
| `drawsFill` | `Bool` | `true` | Whether the badge draws its tinted pill behind the label. A badge that sits inline beside another label can leave the pill off while keeping the same text slot. | stored property |
| `tabularDigits` | `Bool` | `false` | Fixed tabular digits for a status badge that reports a count or a percentage. | stored property |
| `minimumHeight` | `CGFloat?` | `nil` | A minimum pill height that the fill covers, for a fixed-column status badge. Nil keeps the compact badge padding. | stored property |
| `neutralInk` | `Color` | `TranscriberTheme.textPrimary` | The ink of a neutral badge. A list row's tags take the secondary ink, as Raycast's do. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Three slots in drawing order. The container is a tag with the `cornerSmall` radius, 6pt of padding at the sides and 2pt above and below. The optional leading status dot is a 6 point circle that carries the live state. The optional leading icon is a Phosphor glyph at `glyphSmall` (14 points) through `TranscriberStoredIcon`. The label is one line of Inter 11 medium, with tabular digits only when `tabularDigits: true` is passed, or the monospaced face for a short identifier read as a token, such as a device name. A neutral label truncates at its tail once its column runs out. A status tone keeps its whole label so a row never collapses it to an ellipsis. Every badge in the app, including `TranscriberUpdateBadge` and `NewFeatureBadge`, uses this 6 point rounded tag and never a capsule.

**Variants and sizes.** One axis, `tone`, with the six values of `TranscriberStatusTone`, which a notice reads too. Each tone draws its text role on `statusFill`, a 12 percent tint of the same hue, so a badge keeps its contrast on its own fill:

- `accent`: `accentText` on `accent`.
- `success`: `successText` on `success`.
- `info`: `info` on its own blue.
- `warning`: `warningText` on `transcribing`, the amber.
- `destructive`: `destructiveText` on `recording`, the coral.
- `neutral`: `textPrimary` on `surfacePrimary`. A list row's tags take `textSecondary` instead, as Raycast's do.

`drawsFill` turns the pill off for an inline label that keeps the same padding and text slot. There is one size on purpose, so two badges side by side always weigh the same.

**States.** Rest only. A badge is not a control: it has no hover, pressed, focused, selected or disabled state. A clickable chip is a button instead (see Usage).

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `metadataMonospaced` | `fontSize 11 px, fontWeight 500, fontDesign monospaced` | The metadataMonospaced type role at 11 points with medium weight in a monospaced design. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** No WAI-ARIA widget pattern: a badge is static content. It takes no focus and no key. VoiceOver reads the label as text in the element around it, and never reads the dot or the leading icon, which are hidden. So the label must say the state in words, and a tone is never the only carrier of meaning. A row that collects badges, such as a Menu panel row's capability tags, reads them as its hint.

**Usage.**

- Use it for a status (take the state's tone), a source or a tag (take `neutral`, because a hue there would read as a state).
- Use a filter chip, `.transcriber(.tinted, shape: .capsule)` when on and `.quiet` when off, for anything the reader clicks.
- Use the list row's dot accessory where a row has no room for a word, with its label for VoiceOver.
- Use the toolbar tab's badge for a count on a tab.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/appearance-view.swift`: Appearance screen, 1 mention.
- `app/native/sources/native-app/chat-skills-manager-view.swift`: Chat skills manager screen, 2 mentions.
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, 4 mentions.
- `app/native/sources/native-app/design-system/molecules/form-parts.swift`: Form section header, Callout, Tag group, Popover title, Text area (design-system/molecules/form-section-header.md, design-system/molecules/callout.md, design-system/molecules/tag-group.md, design-system/molecules/popover-title.md, design-system/molecules/text-area.md), 1 mention.
- `app/native/sources/native-app/design-system/molecules/list-row.swift`: Selection plate, List row (design-system/molecules/selection-plate.md, design-system/molecules/list-row.md), 3 mentions.
- `app/native/sources/native-app/design-system/organisms/action-panel.swift`: Action panel (design-system/organisms/action-panel.md), 2 mentions.
- `app/native/sources/native-app/design-system/organisms/detail-pane.swift`: Detail pane (design-system/organisms/detail-pane.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/folder-tree-row.swift`: Folder tree row (design-system/organisms/folder-tree-row.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/side-panel.swift`: Side panel (design-system/organisms/side-panel.md), 1 mention.
- `app/native/sources/native-app/dictation-feed-row.swift`: Dictation feed row file, 1 mention.
- `app/native/sources/native-app/dictionary-view.swift`: Dictionary screen, 1 mention.
- `app/native/sources/native-app/meeting-list-item-view.swift`: Meeting list item screen, 2 mentions.
- `app/native/sources/native-app/meetings-cards-view.swift`: Meetings cards screen, 1 mention.
- `app/native/sources/native-app/meetings-desk-view.swift`: Meetings desk screen, 1 mention.
- `app/native/sources/native-app/meetings-list-layout.swift`: Meetings list layout file, 1 mention.
- `app/native/sources/native-app/meetings-reading-view.swift`: Meetings reading screen, 1 mention.
- `app/native/sources/native-app/meetings-row-shell.swift`: Meetings row shell file, 1 mention.
- `app/native/sources/native-app/models-list-layout.swift`: Models list layout file, 1 mention.
- `app/native/sources/native-app/models-view.swift`: Models screen, 1 mention.
- `app/native/sources/native-app/new-feature-badge.swift`: New feature badge file, 1 mention.
- `app/native/sources/native-app/onboarding-view.swift`: Onboarding screen, 1 mention.
- `app/native/sources/native-app/sync-origin-display.swift`: Sync origin display file, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Badge gallery](../../../../../assets/screenshots/components/dark/badge.png)

Swift: `TranscriberBadge(text:tone:monospaced:symbol:dot:drawsFill:tabularDigits:minimumHeight:neutralInk:)` in `design-system/atoms/badge.swift`.

## Source

- [`badge.swift`](badge.swift)
