# Person card

A hover card for one person: who they are, what they share with the library and three ways on. Tier 2, a behaviour model and a Root with named slots. Follows shadcn/ui HoverCard and Radix Primitives HoverCard for the trigger and content split, the open delay and a click on the trigger still following its link, Untitled UI avatars for the avatar with a name and supporting line, and React Aria's Popover for dismissal and focus.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `name` | `String` | - | The name shown. | stored property |
| `count` | `Int` | - | The count shown beside the part, when one stands. | stored property |
| `last` | `Date?` | - | The last meeting date, when one stands. | stored property |
| `folders` | `[String]` | - | Folder paths with their meeting counts, most shared first. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots in drawing order. The `trigger` is the avatar or chip the person hovers. The panel's `header` holds the `avatar` (36 points, initials in 12 point), the `name` in `headline` `textPrimary`, the `meeting count` ("28 meetings together") and `last meeting` lines in `caption` `textSecondary`, and `shared folders` under its label in `metadata` `textTertiary`, up to three folder paths with their counts and a "+2 more" line. A `listHairline` closes the header. The `actions` are three Menu panel rows: Open in People with the Return key cap, Meetings with the person and Rename speaker. The browser panel uses the List variant.

**Variants and sizes.** One axis, `trigger`, from `TranscriberPersonTriggerStyle`: `avatar` is the bare 24 point face in a row's stack, `chip` is a 20 point face with the name in a `backgroundRaised` capsule, two to a line in the preview pane when both whole names fit and one to a line when they do not. Browser person panels use `TranscriberBrowserMetrics.card`, 300 points. The open meeting page uses `MeetingPageMetrics.personCardWidth`, 306 points. `TranscriberPersonCard` takes its width from the presenting panel.

**States.** Closed and open. A hover that rests on a trigger for 500 ms (`TranscriberBrowserMetrics.hoverDelay`) opens the card, unless another panel is already open. The trigger's ring turns `borderStrong` under the pointer and takes the 2 point `accentText` focus ring (`TranscriberTheme.focusRingWidth`) while its card is open. The action rows take the Menu panel's highlighted state. The card never takes a disabled state.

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

**Keyboard and accessibility.** Maps to the WAI-ARIA menu button with a menu, since every action is a menu row. Control-Command-P opens the card for the selected row's first person, the arrows move between the actions, Return runs one and Escape or a click outside closes the card and returns focus to the source face. VoiceOver reaches the card through the trigger's "Show person card" action, reads the header as one element and then the actions. A plain click on a trigger opens the person on the People page without the card.

**Usage.**

- Use it wherever a meeting's people show: row avatars and preview chips.
- Meetings with the person filters the browser in place and shows a removable chip beside the search field.
- Rename speaker opens the People page's inline rename for that person, the same speaker rename path. Never fork a second rename.
- Use `TranscriberMenuButton` for a menu that does not describe a person.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/meeting-detail-view.swift`: Meeting detail screen, 3 mentions.
- `app/native/sources/native-app/meetings-view.swift`: Meetings screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Person card gallery](../../../../../assets/screenshots/components/dark/people-parts.png)

Swift: `TranscriberPersonTrigger(link:triggerID:style:)` presents `TranscriberPersonCard(name:count:last:folders:)` in `person-card.swift`, from a `TranscriberPersonLink` built over the shared people model.

## Source

- [`person-card.swift`](person-card.swift)
