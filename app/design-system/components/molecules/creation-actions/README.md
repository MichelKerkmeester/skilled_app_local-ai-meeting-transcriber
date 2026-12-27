<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/molecules/creation-actions.md -->
# Creation actions

The two starting points an empty library offers to produce a transcript.

![Creation actions gallery](creation-actions.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberCreationActions` |
| Code | [`creation-actions.swift`](creation-actions.swift) |
| Follows | Untitled UI's Button leading-icon slot and Badge shortcut convention for a paired creation action in the app's own Inter hierarchy |

## When to use it

### Use it for

- The action slot of an [Empty state](../empty-state/README.md) on the pristine Meetings library.
- A place where both the Start meeting and Import audio routes are available.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Start meeting | A `microphone` glyph at `glyphSmall`, the title Start meeting and a `TranscriberKeyCap` reading `newMeetingShortcut` | No |
| Import audio | A `trayArrowDown` glyph at `glyphSmall` and the title Import audio | No |

- The pair sits in a horizontal row at `spacing8`, with its glyph, title and key cap at `spacing6`.
- Both buttons use the secondary kind, because the sidebar keeps the one primary Start meeting button in view on every page.
- Both labels use `captionMedium` at the `controlHeight` minimum with `spacing10` horizontal padding.
- The titles and shortcut are static members of the component.
- The sidebar, the action panels and the Shortcuts page read the same title, so the action keeps one name.

## States

- Each button keeps the shared button style's rest, hover, pressed, focused, disabled and selected drawing.
- Start meeting takes the disabled state with `textTertiary` once while a meeting records or starts.
- Import audio stays enabled.
- The pair itself has no state.

## Keyboard and VoiceOver

### Keyboard

- Both controls are native buttons. Tab reaches each and Space or Return activates it.
- The key cap names Command-N without taking the key.

### VoiceOver

- VoiceOver reads each button's title and hint.
- The leading glyphs are hidden as decorative.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `isNewMeetingDisabled` | `Bool` | `false` | Whether the new meeting action stands disabled. |
| `newMeetingHint` | `String` | `"Starts recording a new meeting"` | The hint words for starting a new meeting. |
| `importAudioHint` | `String` | `"Imports an audio file as a meeting transcript"` | The hint words for importing audio. |
| `onNewMeeting` | `() -> Void` | - | Called when the reader starts a new meeting. |
| `onImportAudio` | `() -> Void` | - | Called when the reader imports audio. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `controlHeight` | `28 px` | The height of a regular control. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Meetings screen: `meetings-view.swift`
- People screen: `people-view.swift`

### Parts

- [Sidebar](../../organisms/sidebar/README.md)

### Other files

- Meetings list layout file: `meetings-list-layout.swift`
- Shortcuts table layout file: `shortcuts-table-layout.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberCreationActions.newMeetingTitle`, `importAudioTitle` and `newMeetingShortcut` are the shared static members.
- The empty People page bar reads `newMeetingTitle` from the same members.
