# List section header

A section heading for a keyboard list in a quiet or prominent form, with an optional count and fold control. Tier 1, a single component with two forms. Follows Raycast's `List.Section` header, Untitled UI's Sidebar navigations for section subheadings and shadcn/ui's Sidebar group label.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `title` | `String` | - | The title shown. | stored property |
| `style` | `TranscriberListSectionHeader.Style` | `.quiet` | The style step the part takes. | stored property |
| `showsDivider` | `Bool` | `false` | The prominent form draws its hairline above every section but the first. | stored property |
| `count` | `Int?` | `nil` | The count shown beside the part, when one stands. | stored property |
| `horizontalInset` | `CGFloat` | `TranscriberTheme.spacing10` | How far the title and the facts stand in from the edges of the row. A list keeps the text line of its rows; a page whose cards fill the width sets it to zero, so the heading shares the edges of those cards. | stored property |
| `countLabel` | `String?` | `nil` | What VoiceOver reads for the count, such as "3 meetings"; the bare number otherwise. | stored property |
| `facts` | `String?` | `nil` | What the group adds up to, such as "3 h 20 min", at the trailing end. A long title gives up its middle before the facts lose a letter. | stored property |
| `isCollapsed` | `Bool?` | `nil` | Whether the part stands collapsed. | stored property |
| `onToggle` | `(() -> Void)?` | `nil` | Called when the reader toggles the part. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** One row with an optional disclosure chevron, the section title in one line truncated in the middle, and an optional count in tabular digits. The quiet form keeps the 11 point metadata ink and 10 point top inset. The prominent form uses 14 point semibold `headline` in `textPrimary`, 16 points above and 8 below. Its optional `listHairline` divider stands above the heading and travels with it.

**Variants and sizes.** The `style` axis has `quiet` and `prominent`. `showsDivider` adds the prominent form's hairline above every section but the first. `horizontalInset` sets how far the title and facts stand in from the row edges, 10 points by default for the text line of list rows and zero where cards fill the width, so the heading shares their edges. `count` and `countLabel` add the figure beside the title, `facts` adds what the group adds up to at the trailing end, where a long title gives way to it, and `isCollapsed` and `onToggle` turn the header into a disclosure button.

**States.** Rest and collapsed or expanded. A foldable header is a plain button that draws no hover, pressed or focus-ring chrome of its own. A plain header has no interaction state. The divider is decorative and hidden from VoiceOver.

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

**Keyboard and accessibility.** A foldable header reads its title and count as one heading button with the value Collapsed or Expanded and a hint that names what toggling does. A plain header reads its title and count as one header element. The count label can spell the unit for VoiceOver.

**Usage.**

- Use the quiet form for day groups, People sections, folder groups and other list sections.
- Use the prominent form for the category sections in Models and the area sections in Shortcuts, with a divider above every section but the first.
- Use `TranscriberPaneHeader` for a detail pane and `SettingsSectionHeading` inside Settings cards.
- Do not add another header style for one screen.
- Use `TranscriberFormSectionHeader` inside a guided form block, where a help line and trailing control belong.
- Use `TranscriberTableGroupHeader` inside an editable table.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/activity-feed-view.swift`: Activity feed screen, 1 mention.
- `app/native/sources/native-app/calendar-page-view.swift`: Calendar screen, 1 mention.
- `app/native/sources/native-app/chat-popover-chrome.swift`: Chat popover chrome file, 1 mention.
- `app/native/sources/native-app/dictations-view.swift`: Dictations screen, 2 mentions.
- `app/native/sources/native-app/global-search-panel.swift`: Global search panel file, 4 mentions.
- `app/native/sources/native-app/meetings-cards-view.swift`: Meetings cards screen, 1 mention.
- `app/native/sources/native-app/meetings-desk-view.swift`: Meetings desk screen, 1 mention.
- `app/native/sources/native-app/meetings-timeline-view.swift`: Meetings timeline screen, 1 mention.
- `app/native/sources/native-app/models-view.swift`: Models screen, 1 mention.
- `app/native/sources/native-app/shortcuts-view.swift`: Shortcuts screen, 2 mentions.
- `app/native/sources/native-app/terminal-meeting-list.swift`: Terminal meeting list file, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![List section header gallery](../../../../../assets/screenshots/components/dark/section-header.png)

Swift: `TranscriberListSectionHeader(title:style:showsDivider:count:horizontalInset:countLabel:facts:isCollapsed:onToggle:)` in `design-system/molecules/section-header.swift`.

## Source

- [`section-header.swift`](section-header.swift)
