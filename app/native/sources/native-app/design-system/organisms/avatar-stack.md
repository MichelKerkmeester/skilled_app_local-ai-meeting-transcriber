# Avatar stack

The faces of a meeting's people on its row: up to three overlapping initials avatars and a +N count that collapses to the count alone under width pressure. Tier 1, a single component. Follows Untitled UI avatar groups for the overlap, ring and trailing count, shadcn/ui Avatar for the initials fallback, and React Aria's label rules so the group reads as names rather than letters.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `links` | `[TranscriberPersonLink]` | - | The people links behind the faces. | stored property |
| `meetingID` | `Int64` | - | The meeting the faces belong to. | stored property |
| `faces` | `Int?` | `nil` | The faces every row of one list shows, so the form does not change from row to row. Nil lets this row decide from its own room. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Two slots: up to three `avatar`s (a 24 point `listIron` circle with the initials in 9 point `textPrimary`, ringed by a 1 point `backgroundBase` edge), drawn 4 points over the one before as one control that finds the person by pointer position, and the optional `overflow` count, a 24 point `backgroundRaised` circle with "+2" in `metadata` `textSecondary`. The stack sits between a row's folder chip and its time.

**Variants and sizes.** One size, 24 points, through `TranscriberBrowserMetrics.avatar`. The limit is three faces (`TranscriberBrowserMetrics.avatarLimit`). The overflow shows only when a meeting has more than three people, from `TranscriberAvatarStack.overflow(_:)`. Under width pressure `ViewThatFits` collapses the stack to one 24 point count carrying the meeting's total people, so the faces yield before the row title truncates. The decorative reading variant is the shared part `TranscriberDecorativeAvatarStack` in `avatar-stack-reading.swift`: it takes names alone, draws the same overlapping initials on the shared metrics with a `backgroundRaised` ring and no triggers or count, and hides itself from accessibility, for a static card that names the people beside it.

**One form per list.** A list passes `faces` to every row, from `TranscriberAvatarStack.listFaces(width:)`: three faces from 480 points, two and the count from 400. Nil keeps the collapse under width pressure.

**States.** An avatar's ring turns `borderStrong` under the pointer and takes the 2 point `accentText` mark (`TranscriberTheme.focusRingWidth`) while its card is open. Under keyboard navigation the faces together take the shared focus ring. The count has no hover state of its own and shows the hidden names as a tooltip. The stack never takes a selected or disabled state.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `TranscriberBrowserMetrics.place` | `36` | The height of a browser place row. |
| `headline` | `fontSize 14 px, fontWeight 600` | The headline type role at 14 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `TranscriberListMetrics.actionPanelHairline` | `1` | The hairline width in an action panel. |
| `TranscriberBrowserMetrics.avatarLimit` | `3` | Three faces read at a glance; more turn into a +N count. |
| `TranscriberBrowserMetrics.overlap` | `4` | How far browser avatars overlap. |
| `TranscriberBrowserMetrics.avatar` | `TranscriberAvatarSize.face.side` | The size of a browser avatar face. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `TranscriberBrowserMetrics.hoverDelay` | `.milliseconds(500)` | Long enough that a pointer crossing a row does not open a card, short enough to feel direct. Radix HoverCard opens at 700 ms, which is slow for a dense list. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `TranscriberBrowserMetrics.card` | `300` | The width of the browser person card. |
| `focusRingWidth` | `2 px` | The width of the shared keyboard focus ring. |
| `TranscriberBrowserMetrics.chip` | `20` | The height of a browser chip. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The faces are one focus stop. Return opens the only face, or a "People" list that names each shown person. VoiceOver reads one button per face, named "Open Avatar Quinn in People", with a "Show person card" action. The count reads "2 more people" while faces show and the count-only chip reads "3 people", each naming the hidden people in its tooltip. Control-Command-P on a focused row opens the first avatar's card. A person is never told apart by the avatar colour, which is the same neutral for everyone.

**Usage.**

- Use it on a meeting row with room for faces, in Desk, Cards, Timeline and the Folders page.
- Leave it off a compact row.
- Use the Person card chip style where the names should read, such as the preview pane.
- Use the decorative reading variant inside a static card that already names its people, such as the Sample notes preview.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/folders-page.swift`: Folders screen, 2 mentions.
- `app/native/sources/native-app/meeting-detail-view.swift`: Meeting detail screen, 3 mentions.
- `app/native/sources/native-app/meetings-cards-view.swift`: Meetings cards screen, 1 mention.
- `app/native/sources/native-app/meetings-reading-view.swift`: Meetings reading screen, 1 mention.
- `app/native/sources/native-app/meetings-timeline-view.swift`: Meetings timeline screen, 1 mention.
- `app/native/sources/native-app/meetings-view.swift`: Meetings screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Avatar stack gallery](../../../../../assets/screenshots/components/dark/avatar-stack.png)

Swift: `TranscriberAvatarStack(links:meetingID:faces:)` in `person-card.swift` and `TranscriberDecorativeAvatarStack(names:)` in `avatar-stack-reading.swift`. Shared metrics live in `browser-metrics.swift`.

## Source

- [`person-card.swift`](person-card.swift)
- [`avatar-stack-reading.swift`](../molecules/avatar-stack-reading.swift)
- [`browser-metrics.swift`](../molecules/browser-metrics.swift)
