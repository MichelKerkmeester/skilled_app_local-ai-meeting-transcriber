# Avatar stack

The faces of a meeting's people on its row, with a count when more follow.

![Avatar stack gallery](avatar-stack.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Single part |
| Swift type | `TranscriberAvatarStack` |
| Code | [`person-card.swift`](../../../../native/sources/native-app/design-system/organisms/person-card.swift) |
| Based on | [Untitled UI avatars](https://www.untitledui.com/react/components/avatars), with shadcn/ui Avatar |
| Made for this app | One focus stop that opens a list of people. |

## When to use it

### Use it for

- A meeting row with room for faces, in Desk, Cards, Timeline and the Folders page.
- The decorative stack inside a static card that already names its people.

### Use something else

- A compact row: leave the stack off.
- Names that should read in words: the chip style of [Person card](../person-card/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Face | An [Avatar](../../atoms/avatar/README.md) at 24 points with initials | No |
| Overflow count | A 24 point `backgroundRaised` circle with a "+N" count in `textTertiary` | Yes |

- The stack shows up to three faces (`avatarLimit`), drawn 4 points over each other at one 24 point size.
- Each face has a 1 point `backgroundBase` edge.
- The faces draw as one group.
- The button over them stands only while the pointer rests on a face or the keyboard stop stands on the faces.
- It finds the person by pointer position.
- The overflow count appears when more people follow, from `TranscriberAvatarStack.overflow(_:)`.
- On a meeting row the stack sits between the folder chip and the time.

## States

| State | What changes |
|---|---|
| Hover | An avatar's ring turns `borderStrong`. |
| Card open | The open face ring takes `focusRingWidth` in `accentText`. |
| Keyboard focus | The faces together take the shared focus ring. |
| Count | No hover state of its own. It shows the hidden names as a tooltip. |

- The stack never takes a selected or disabled state.

## Behaviour

### Width pressure

- Under width pressure `ViewThatFits` collapses the stack to one 24 point count carrying the meeting's total people. The faces yield before the row title truncates.
- A list passes `faces` to every row from `TranscriberAvatarStack.listFaces(width:)`: the limit from 480 points and two from 400.
- Nil `faces` keeps the collapse under width pressure.

## Keyboard and VoiceOver

### Keyboard

- The faces are one focus stop.
- Return or Space opens the only face, or a "People" list that names each shown person.
- Control-Command-P on a focused row opens the first avatar control.

### VoiceOver

- It reads one button per face, named Open, the person's name and in People, with a Show person card action.
- The count while faces show reads "2 more people" and names the hidden people in its tooltip.
- The count-only chip reads "3 people" and names everyone in its tooltip.
- A person is never told apart by avatar colour. The face colour is one neutral for everyone.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `links` | `[TranscriberPersonLink]` | - | The people links behind the faces. |
| `meetingID` | `Int64` | - | The meeting the faces belong to. |
| `faces` | `Int?` | `nil` | The faces every row of one list shows, so the form does not change from row to row. Nil lets this row decide from its own room. |
| `controlActive` | `Bool` | `false` | Whether this row's faces carry their control without a pointer or the keyboard stop, because the row is the one the person key acts on. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 22 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `TranscriberBrowserMetrics.place` | `36` | The height of a browser place row. |
| `paneTitle` | `fontSize 16 px, fontWeight 600` | The paneTitle type role at 16 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `TranscriberListMetrics.actionPanelHairline` | `1` | The hairline width in an action panel. |
| `TranscriberBrowserMetrics.avatarLimit` | `3` | Three faces read at a glance; more turn into a +N count. |
| `TranscriberBrowserMetrics.overlap` | `4` | How far browser avatars overlap. |
| `TranscriberBrowserMetrics.avatar` | `TranscriberAvatarSize.face.side` | The size of a browser avatar face. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `TranscriberBrowserMetrics.card` | `300` | The width of the browser person card. |
| `TranscriberBrowserMetrics.hoverDelay` | `.milliseconds(500)` | Long enough that a pointer crossing a row does not open a card, short enough to feel direct. Radix HoverCard opens at 700 ms, which is slow for a dense list. |
| `focusRingWidth` | `2 px` | The width of the shared keyboard focus ring. |
| `TranscriberBrowserMetrics.chip` | `20` | The height of a browser chip. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Folders screen: `folders-page.swift`
- Meeting detail screen: `meeting-detail-view.swift`
- Meetings reading screen: `meetings-reading-view.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberDecorativeAvatarStack` in `avatar-stack-reading.swift` takes names alone. It draws the same overlapping initials with a `backgroundRaised` ring, no triggers and no count, and hides itself from accessibility.
- Shared metrics live in `browser-metrics.swift`.
