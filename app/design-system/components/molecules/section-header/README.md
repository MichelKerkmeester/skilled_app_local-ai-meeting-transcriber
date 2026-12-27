<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/molecules/section-header.md -->
# List section header

Section heading for a keyboard list in a quiet or prominent form.

![List section header gallery](section-header.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberListSectionHeader` |
| Code | [`section-header.swift`](section-header.swift) |
| Follows | Raycast's `List.Section` header, Untitled UI's sidebar section subheadings and shadcn/ui's Sidebar group label |

## When to use it

### Use it for

- A section heading in a keyboard list, in the quiet or prominent form.

### Use something else

- A detail pane: `TranscriberPaneHeader`.
- Settings cards: `SettingsSectionHeading`.
- A guided form block with a help line and trailing control: `TranscriberFormSectionHeader`.
- An editable table: `TranscriberTableGroupHeader`.
- Do not add another header style for one screen.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Disclosure chevron | A `glyphSmall` chevron in the leading margin | Yes |
| Title | The heading text | No |
| Count | A tabular-digit number beside the title | Yes |
| Facts | A trailing summary such as `3 h 20 min` in `metadata` `textLabel` | Yes |

- A prominent header with `showsDivider` draws a `listHairline` above it.
- Every header keeps the chevron slot, so plain and folding titles align.
- Set `horizontalInset` to zero where cards fill the width, so the heading shares their edges.

## Variants

### Style

| Value | Looks like | Use it for |
|---|---|---|
| `quiet` | `metadata` in `textLabel`, 10 points above and 3 below | Day groups, People sections, folder groups and list sections |
| `prominent` | `headline` in `textPrimary`, 16 points above and 8 below | Category sections in Models and area sections in Shortcuts |

## States

| State | What changes |
|---|---|
| Rest | The title, count and facts show in the form's ink |
| Collapsed | The chevron points right and VoiceOver reads Collapsed |
| Expanded | The chevron points down and VoiceOver reads Expanded |

- A plain header has no interaction state.
- The divider is decorative and hidden from VoiceOver.

## Behaviour

### Long titles

- The title stays on one line and gives up its middle, so a nested path still ends on its leaf folder.
- Hovering shows the full title.

### Folding

- `isCollapsed` and `onToggle` turn the header into a disclosure button, a plain button with no hover, pressed or focus-ring chrome.

## Keyboard and VoiceOver

### Keyboard

- No key of its own. A pointer press toggles a foldable header.

### VoiceOver

- A foldable header reads its title, count and facts as one heading button.
- Its value is Collapsed or Expanded, and its hint is Shows the section or Hides the section.
- A plain header reads its title, count and facts as one header element.
- `countLabel` can spell the unit, such as `3 meetings`, instead of the bare number.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `title` | `String` | - | The title shown. |
| `style` | `TranscriberListSectionHeader.Style` | `.quiet` | The style step the part takes. |
| `showsDivider` | `Bool` | `false` | The prominent form draws its hairline above every section but the first. |
| `count` | `Int?` | `nil` | The count shown beside the part, when one stands. |
| `horizontalInset` | `CGFloat` | `TranscriberTheme.spacing10` | How far the title and the facts stand in from the edges of the row. A list keeps the text line of its rows; a page whose cards fill the width sets it to zero, so the heading shares the edges of those cards. |
| `countLabel` | `String?` | `nil` | What VoiceOver reads for the count, such as "3 meetings"; the bare number otherwise. |
| `facts` | `String?` | `nil` | What the group adds up to, such as "3 h 20 min", at the trailing end. A long title gives up its middle before the facts lose a letter. |
| `isCollapsed` | `Bool?` | `nil` | Whether the part stands collapsed. |
| `onToggle` | `(() -> Void)?` | `nil` | Called when the reader toggles the part. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `headline` | `fontSize 14 px, fontWeight 600` | The headline type role at 14 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Activity feed screen: `activity-feed-view.swift`
- Calendar screen: `calendar-page-view.swift`
- Dictations screen: `dictations-view.swift`
- Meetings cards screen: `meetings-cards-view.swift`
- Meetings desk screen: `meetings-desk-view.swift`
- Meetings timeline screen: `meetings-timeline-view.swift`
- Models screen: `models-view.swift`
- Shortcuts screen: `shortcuts-view.swift`

### Other files

- Chat popover chrome file: `chat-popover-chrome.swift`
- Global search panel file: `global-search-panel.swift`
- Terminal meeting list file: `terminal-meeting-list.swift`
<!-- component-pages:where-used:end -->
