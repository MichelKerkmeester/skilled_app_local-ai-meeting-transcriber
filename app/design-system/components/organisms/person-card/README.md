<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/organisms/person-card.md -->
# Person card

A hover card for one person: who they are, what they share with the library and three ways on.

![Person card gallery](people-parts.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `TranscriberPersonCard` |
| Code | [`person-card.swift`](person-card.swift) |
| Follows | shadcn/ui HoverCard, Radix HoverCard, Untitled UI avatars and React Aria Popover |

## When to use it

### Use it for

- Wherever a meeting's people show: row avatars and preview chips.
- Meetings with the person filters the browser in place and shows a removable chip beside the search field.
- Rename speaker: the People page's inline rename path for that person.

### Use something else

- A menu that does not describe a person: [Pull-down button](../pull-down-button/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Trigger | The avatar or chip the person hovers | No |
| Avatar | A 36 point face with 12 point initials | No |
| Name | The name in `headline` `textPrimary` | No |
| Meeting count | The count and "together" in `caption` `textSecondary` | No |
| Last meeting | "Last meeting" and the date in `caption` `textSecondary` | Yes |
| Shared folders | Up to three folder paths with their counts under a label in `metadata` `textTertiary` | No |
| Actions | Three Menu panel rows: Open in People with Return key cap, Meetings with the person and Rename speaker | No |

- The header has `spacing12` (12 points) padding, `spacing8` between its parts and a `listHairline` along its foot.
- Past three folders the card ends with a `+N more` line.

## Variants

### Trigger

| Value | Looks like | Use it for |
|---|---|---|
| `avatar` | A bare 24 point face in a row's stack | Row avatars |
| `chip` | A 20 point face with the name in a `backgroundRaised` capsule | Preview chips |

- Chips stand two to a line when both whole names fit, else one to a line.

## Sizes

- Browser panels use `TranscriberBrowserMetrics.card` (300 points).
- Meeting pages use `MeetingPageMetrics.personCardWidth` (306 points).
- Width comes from the presenting panel.

## States

| State | What changes |
|---|---|
| Closed | The card is hidden |
| Open | The trigger takes a 2 point `accentText` focus ring and the card shows |
| Hover | The trigger's ring turns `borderStrong` under the pointer |
| Action row hover | The row takes the Menu panel's highlighted state |

- The card never takes a disabled state.

## Behaviour

### Opening

- A hover resting on a trigger for `hoverDelay` (500 ms) opens the card, unless another panel is open.
- A plain click on a trigger opens the person on the People page without the card.

## Keyboard and VoiceOver

### Keyboard

- The card maps to the WAI-ARIA menu button with a menu, since every action is a menu row.
- `Control-Command-P` opens the card for the selected row's first person.
- The arrows move between the actions. Return runs one.
- Escape or a click outside closes the card and returns focus to the source.

### VoiceOver

- The trigger reads "Open <name> in People" and offers "Show person card".
- The header reads as one element through that action. Then the actions follow.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `name` | `String` | - | The name shown. |
| `count` | `Int` | - | The count shown beside the part, when one stands. |
| `last` | `Date?` | - | The last meeting date, when one stands. |
| `folders` | `[String]` | - | Folder paths with their meeting counts, most shared first. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 23 tokens</b></summary>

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

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Meeting detail screen: `meeting-detail-view.swift`
- Meetings screen: `meetings-view.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberPersonTrigger` presents `TranscriberPersonCard(name:count:last:folders:)` from a `TranscriberPersonLink` built over the shared people model.
- The card rides the shared Menu panel List variant, so it anchors, dismisses and walks the keyboard as any menu.
