# Path bar

The browser's one header row: back and forward, the full path from Meetings to the selection, a quiet figure and the page's controls. Tier 1, a single component with a controls slot. Follows [Untitled UI breadcrumbs](https://www.untitledui.com/react/components/breadcrumbs) for the trail of icon and text parts with chevron separators and the current part in a stronger weight, and React Aria's [Breadcrumbs](https://react-spectrum.adobe.com/react-aria/Breadcrumbs.html) for the current part marked as the page. The folder list of a part is the Menu panel behind the caret beside it, as Untitled UI's breadcrumb dropdown does it.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `crumbs` | `[FolderBrowserCrumb]` | - | The path crumbs from the library root to the folder. | stored property |
| `meta` | `String` | - | The quiet figure beside the path. | stored property |
| `history` | `-` | `FolderBrowserHistory()` | The back and forward history the chevrons read, when no visits stand. | stored property |
| `visits` | `DashboardVisits?` | `nil` | The dashboard visits behind the chevrons, when the page passes them. | stored property |
| `canGoBack` | `Bool?` | `nil` | Set by a page whose Back goes somewhere without an earlier visit, as an opened meeting's does. | stored property |
| `forcedState` | `(id: String, state: TranscriberForcedInteractionState)?` | `nil` | Holds one part or caret in a state for a picture, by the part's id or `caret-` and its id. | stored property |
| `onFocusChange` | `((Bool) -> Void)?` | `nil` | True while the keyboard is on the path, so the page leaves that part its keys. | stored property |
| `onOpen` | `(MeetingsFolderLocation) -> Void` | - | Opens the place a part stands for. | stored property |
| `onBack` | `() -> Void` | - | Called when the reader goes back. | stored property |
| `onForward` | `() -> Void` | - | Called when the reader goes forward. | stored property |
| `menuSections` | `(FolderBrowserCrumb) -> [TranscriberActionSection]` | - | The sections a crumb opens, by crumb. | stored property |
| `controls` | `() -> Controls` | - | The controls the caller supplies. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots in drawing order: `back` and `forward`, two 24 point chevron buttons, then the `trail` of `crumb`s with a `caretRight` `separator` at `glyphSmall` in `textTertiary` between them. Every separator stands in a 24 point square. After a crumb with folders inside it the separator is the `caret`, a button in the same square. A crumb is the place's stored icon at `glyphSmall` and its name in 12 point medium `textSecondary`, the last one in `textPrimary`, on a 24 point high hit area with a 5 point inset. Then the `meta` figure in `metadata` `textSecondary` ("10 meetings · 5h 26m") and the `controls` slot, which the meetings page leaves empty. A page under 760 points has no action row, so the choice of transcription model stands there too, and the meta figure moves to the bottom bar. The row is 40 points high with an 11 point leading inset, a 16 point trailing inset and a 1 point `listHairline` along its foot.

**Variants and sizes.** One size, 40 points high. There is no variant axis: what changes is the trail. The meetings browser's trail is Meetings, then All meetings or Unfiled or each folder from the top down to the place, then the selected item. An opened meeting's trail is Meetings, each folder down to its own, then the title. The narrow Meetings page ends its trail at the place. The activity feed's trail is Meetings and then its scope, with no menus.

**States.** Back and forward dim to `textTertiary` and turn off at the ends of the history. Every crumb before the last one is a link: under the pointer it takes the quiet button's hover fill, its name turns `textPrimary` and the pointer becomes the pointing hand. The last crumb is a link only when it names a selected folder that is not open yet, else it is plain text. A caret points down and turns `textPrimary` under the pointer, inside its own square, so pointing at the path never moves another part. After the last crumb a caret points down from the start. Keyboard focus draws the shared focus ring. When the row is short the `meta` figure leaves first. When the trail is still longer than the row it folds its middle into an ellipsis part, as Untitled UI's collapsed breadcrumbs do: first the root and the last two parts, then the root and the last part, then the last part alone behind the ellipsis. The last part never folds. In a row still too narrow only that part shortens and ends in an ellipsis, with the fold in front of it while at least 44 points stay for its words, and alone after that. The ellipsis is a button that lists the hidden parts, and the meta figure never shrinks.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing5` | `5 px` | A gap or inset of 5 points on the shared spacing scale. |
| `listTextInset` | `16 px` | The inset of the text of a list page. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `TranscriberPathBarMetrics.crumbSpacing` | `TranscriberTheme.spacing5` | The spacing between path bar crumbs. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `TranscriberPathBarMetrics.crumbHorizontalInset` | `TranscriberTheme.spacing5` | The horizontal inset inside a path bar crumb. |
| `TranscriberPathBarMetrics.pathTarget` | `rem(24)` | The height of every control in the path and the width of its carets and its ellipsis. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `TranscriberPathBarMetrics.currentWordsMinimum` | `rem(44)` | The least room for the words of the current part before the fold in front of it gives way. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `TranscriberPathBarMetrics.leadingInset` | `rem(TranscriberPageGrid.listTextInset) - (pathTarget - TranscriberTheme.glyphSmall) / 2` | Puts the Back chevron, which stands centered in its target, on the text line of the page. |
| `pathRowHeight` | `40 px` | The path row, always the second row of a page that has a path. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Maps to the WAI-ARIA breadcrumb pattern inside a navigation group, with each crumb a link and each caret a menu button. Command-[ and Command-] run back and forward from anywhere on the page. A click, Return or Space on a crumb opens its place at the top level, scrolled to the top, without the old selection, search or person filter, and Back returns. A click, Space or Down on a caret, or a secondary click on its crumb, opens the Menu panel with that place first and then the places inside it, the current one checked. A row of the ellipsis list opens its place. While the path holds the keyboard the page leaves it Return, Space and the arrows (`onFocusChange`). VoiceOver reads Back and Forward with their keys as hints, a crumb as a link named "Open Clients", a caret as "Places in Clients", the ellipsis with the names it hides, and the meta figure as plain text.

**Usage.**

- Use it as the single header of a browsing page that has a history and a path.
- Do not add a second path or location row at the foot of the page.
- Never open a menu from a click on a crumb. The menu belongs to the caret and the secondary click.
- Use `TranscriberUnderlineTabs` for flat sections that have no hierarchy.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/activity-feed-view.swift`: Activity feed screen, 1 mention.
- `app/native/sources/native-app/meeting-detail-view.swift`: Meeting detail screen, 1 mention.
- `app/native/sources/native-app/meetings-view.swift`: Meetings screen, 2 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Path bar gallery](../../../../../assets/screenshots/components/dark/path-bar.png)

Swift: `TranscriberPathBar(crumbs:meta:history:visits:canGoBack:forcedState:onFocusChange:onOpen:onBack:onForward:menuSections:controls:)` in `path-bar.swift`, with the crumbs from `FolderBrowserLogic.crumbs(location:selection:folders:summaries:meetings:)` or, for an opened meeting, `FolderBrowserLogic.documentCrumbs(meetingID:title:folderID:folders:)`. `forcedState` holds one part in a state for a picture. A page whose Back goes somewhere without an earlier visit, as an opened meeting's does, sets `canGoBack`.

## Source

- [`path-bar.swift`](path-bar.swift)
