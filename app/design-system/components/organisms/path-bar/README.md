<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/organisms/path-bar.md -->
# Path bar

The one header row of a browsing page: back and forward, the full path, a quiet figure and page controls.

![Path bar gallery](path-bar.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Single part |
| Swift type | `TranscriberPathBar` |
| Code | [`path-bar.swift`](path-bar.swift) |
| Follows | Untitled UI breadcrumbs and React Aria Breadcrumbs, with the folder list in a Menu panel |

## When to use it

### Use it for

- The single header of a browsing page that has a history and a path.

### Use something else

- Flat sections with no hierarchy: [Underline tabs](../../molecules/underline-tabs/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Back and forward | Two 24 point chevron buttons | No |
| Trail | Crumbs with a separator between them | No |
| Separator | A `caretRight` at `glyphSmall` in `textTertiary` in a 24 point square | No |
| Caret | A button in the same square after a crumb with folders inside | Yes |
| Crumb | The place's stored icon at `glyphSmall` and its name in `captionMedium`, 12 points medium | No |
| Meta | A quiet figure such as "10 meetings · 5h 26m" in `metadata` `textSecondary` | Yes |
| Controls | The caller's controls, empty on the meetings page | Yes |

- The last crumb's name is `textPrimary`. The earlier crumbs are `textSecondary`.
- A crumb stands on a 24 point high hit area with a `spacing5` (5 points) inset.
- The row is `pathRowHeight`, 40 points high, with the 1 point `listHairline` along its foot.
- The leading inset is 11 points. The trailing inset is `listTextInset`, 16 points.
- The meta figure stands 12 points from the controls.
- The caret points down after the last crumb and right between crumbs.

## States

| State | What changes |
|---|---|
| Hover on a link crumb | The quiet button hover fill shows, the name turns `textPrimary` and the pointer becomes a pointing hand |
| Hover on a caret | The caret turns `textPrimary` inside its own square |
| Disabled chevron | Back or forward dims to `textTertiary` and turns off at the end of its history |
| Focused | The shared focus ring shows |

- The caret keeps the same room in every state, so pointing at the path never moves another part.

## Behaviour

### Trails

| Trail | Parts |
|---|---|
| Meetings browser | Meetings, then All meetings, Unfiled or each folder down to the place, then the selected item |
| Opened meeting | Meetings, each folder down to the meeting's own, then the title |
| Narrow Meetings page | Ends at the place |
| Activity feed | Meetings and then its scope, with no menus |

### Folding

- A short row drops the meta figure first. The meta figure never shrinks.
- The trail folds its middle into an ellipsis part. It tries the root and the last two parts, then the root and the last part, then the last part alone.
- The last part never folds.
- In a row still too narrow only the last part shortens and ends in an ellipsis.
- It shortens with the fold in front of it while at least `currentWordsMinimum` (44 points) stay for its words, then alone.
- The ellipsis is a button that lists the hidden parts.

### Links and menus

- Every crumb before the last is a link to its place.
- The last crumb is a link only when it names a selected folder that is not open yet. Otherwise it is plain text.
- The caret after a crumb with folders inside opens the Menu panel. A secondary click on the crumb opens the same panel.
- That panel lists the place first, then the places inside it, with the current one checked.
- A click on a crumb never opens a menu. The menu belongs to the caret and the secondary click.
- Do not add a second path or location row at the foot of the page.

## Keyboard and VoiceOver

### Keyboard

- `Command-[` and `Command-]` run back and forward from anywhere on the page.
- A click, Return or Space on a crumb opens its place at the top level, scrolled to the top.
- The open place comes without the old selection, search or person filter. Back returns.
- A click, Space or Down on a caret opens its menu. A row of the ellipsis list opens its place.
- While the path holds the keyboard the page leaves it Return, Space and the arrows through `onFocusChange`.

### VoiceOver

- The trail is a breadcrumb navigation group, with each crumb a link and each caret a menu button.
- Back and Forward read with their key shortcuts as hints.
- A crumb reads as a link named "Open Clients". A caret reads as "Places in Clients".
- The ellipsis reads with the names it hides. The meta figure reads as plain text.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `crumbs` | `[FolderBrowserCrumb]` | - | The path crumbs from the library root to the folder. |
| `meta` | `String` | - | The quiet figure beside the path. |
| `history` | `-` | `FolderBrowserHistory()` | The back and forward history the chevrons read, when no visits stand. |
| `visits` | `DashboardVisits?` | `nil` | The dashboard visits behind the chevrons, when the page passes them. |
| `canGoBack` | `Bool?` | `nil` | Set by a page whose Back goes somewhere without an earlier visit, as an opened meeting's does. |
| `forcedState` | `(id: String, state: TranscriberForcedInteractionState)?` | `nil` | Holds one part or caret in a state for a picture, by the part's id or `caret-` and its id. |
| `onFocusChange` | `((Bool) -> Void)?` | `nil` | True while the keyboard is on the path, so the page leaves that part its keys. |
| `onOpen` | `(MeetingsFolderLocation) -> Void` | - | Opens the place a part stands for. |
| `onBack` | `() -> Void` | - | Called when the reader goes back. |
| `onForward` | `() -> Void` | - | Called when the reader goes forward. |
| `menuSections` | `(FolderBrowserCrumb) -> [TranscriberActionSection]` | - | The sections a crumb opens, by crumb. |
| `controls` | `() -> Controls` | - | The controls the caller supplies. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 19 tokens</b></summary>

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

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Activity feed screen: `activity-feed-view.swift`
- Meeting detail screen: `meeting-detail-view.swift`
- Meetings screen: `meetings-view.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Crumbs come from `FolderBrowserLogic.crumbs` or, for an opened meeting, `FolderBrowserLogic.documentCrumbs`.
- `forcedState` holds one part or caret in a state for a picture, by its id or by `caret-` and its id.
- A page whose Back goes somewhere without an earlier visit, as an opened meeting's does, sets `canGoBack`.
- `history` is the back and forward history when no visits stand.
- `visits` are the dashboard visits behind the chevrons when the page passes them.
- `onFocusChange` is true while the keyboard is on the path, so the page leaves that part its keys.
