<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/atoms/badge.md -->
# Badge

A small label that names a status, a source or a tag beside the content it describes.

![Badge gallery](badge.png)

| Fact | Value |
|---|---|
| Layer | Atom |
| Kind | Single part |
| Swift type | `TranscriberBadge` |
| Code | [`badge.swift`](badge.swift) |
| Follows | Untitled UI Badge, with one size and the app's own hues |

## When to use it

### Use it for

- A status, with the tone of that state.
- A source or a tag, always in `neutral`. A hue there would read as a state.

### Use something else

- A label the reader can click: a chip, which is a [Button](../button/README.md) with a capsule shape.
- A row without room for a word: the dot of a [List row](../../molecules/list-row/README.md).
- A count on a tab: the badge of [Toolbar tabs](../../molecules/toolbar-tabs/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Container | A rounded tag, never a capsule | `drawsFill` turns the fill off |
| Dot | A 6 point circle that reports a live state | Yes |
| Icon | A glyph at `glyphSmall`, 14 points | Yes |
| Label | One line at `metadata`, 11 points medium | No |

### Spacing

- The corner is `cornerSmall`, 6 points.
- The padding is 6 points at the sides and 2 points above and below.
- `minimumHeight` replaces the padding above and below in a column of fixed height.

### Text

- A short identifier, such as a device name, takes the monospaced face.
- A count or a percentage takes `tabularDigits`, so it does not jump.

## Variants

### Tone

| Value | Text | Fill |
|---|---|---|
| `accent` | `accentText` | `accent` |
| `success` | `successText` | `success` |
| `info` | `info` | `info` |
| `warning` | `warningText` | `transcribing` |
| `destructive` | `destructiveText` | `recording` |
| `neutral` | `textPrimary` | `surfacePrimary`, at full strength |

- Every hue fills at the strength of `statusFill`, so the text keeps its contrast.
- A notice reads the same tones, so a badge and a notice about one state match.
- The tags of a list row take `textSecondary` through `neutralInk`.
- There is one size, so two badges side by side weigh the same.

## States

- Rest only. A badge is not a control.

## Behaviour

### Little room

- A neutral badge cuts its label at the end. The title of the row keeps its room first.
- A badge with a status tone always keeps its whole label.

## Keyboard and VoiceOver

### Keyboard

- None. A badge takes no focus.

### VoiceOver

- The label is read as text of the element around it.
- The dot and the icon are never read, so the label must say the state in words.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `text` | `String` | - | The words the part shows or edits. |
| `tone` | `TranscriberBadgeTone` | `.neutral` | The tone the part takes. |
| `monospaced` | `Bool` | `false` | Fixed pitch for a short identifier that is read as a token, such as a device name. |
| `symbol` | `String?` | `nil` | A leading glyph, for a badge whose source is read at a glance rather than word by word. |
| `dot` | `Color?` | `nil` | A leading status dot for a badge that reports a live state. The label still says the state in words, so a reader never has to tell the hues apart. |
| `drawsFill` | `Bool` | `true` | Whether the badge draws its tinted pill behind the label. A badge that sits inline beside another label can leave the pill off while keeping the same text slot. |
| `tabularDigits` | `Bool` | `false` | Fixed tabular digits for a status badge that reports a count or a percentage. |
| `minimumHeight` | `CGFloat?` | `nil` | A minimum pill height that the fill covers, for a fixed-column status badge. Nil keeps the compact badge padding. |
| `neutralInk` | `Color` | `TranscriberTheme.textPrimary` | The ink of a neutral badge. A list row's tags take the secondary ink, as Raycast's do. |
<!-- component-pages:properties:end -->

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

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Appearance screen: `appearance-view.swift`
- Chat skills manager screen: `chat-skills-manager-view.swift`
- Components screen: `design-system/components-screen.swift`
- Dictionary screen: `dictionary-view.swift`
- Meeting list item screen: `meeting-list-item-view.swift`
- Meetings cards screen: `meetings-cards-view.swift`
- Meetings desk screen: `meetings-desk-view.swift`
- Meetings reading screen: `meetings-reading-view.swift`
- Models screen: `models-view.swift`
- Onboarding screen: `onboarding-view.swift`

### Parts

- [Action panel](../../organisms/action-panel/README.md)
- [Detail pane](../../organisms/detail-pane/README.md)
- [Folder tree row](../../organisms/folder-tree-row/README.md)
- [Form section header](../../molecules/form-section-header/README.md), [Callout](../../molecules/callout/README.md), [Tag group](../../molecules/tag-group/README.md), [Popover title](../../molecules/popover-title/README.md), [Text area](../../molecules/text-area/README.md)
- [Selection plate](../../molecules/selection-plate/README.md), [List row](../../molecules/list-row/README.md)
- [Side panel](../../organisms/side-panel/README.md)

### Other files

- Dictation feed row file: `dictation-feed-row.swift`
- Meetings list layout file: `meetings-list-layout.swift`
- Meetings row shell file: `meetings-row-shell.swift`
- Models list layout file: `models-list-layout.swift`
- New feature badge file: `new-feature-badge.swift`
- Sync origin display file: `sync-origin-display.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberUpdateBadge` and `NewFeatureBadge` use the same tag shape.
