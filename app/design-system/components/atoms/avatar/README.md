# Avatar

A person's initials in a neutral Iron circle at one of four size steps.

![Avatar gallery](avatar.png)

| Fact | Value |
|---|---|
| Layer | Atom |
| Kind | Single part |
| Swift type | `TranscriberAvatar` |
| Code | [`avatar.swift`](../../../../native/sources/native-app/design-system/atoms/avatar.swift) |
| Based on | [Untitled UI avatars](https://www.untitledui.com/react/components/avatars) |
| Made for this app | One neutral fill, so a face colour never means anything. Hidden beside the name. |

## When to use it

### Use it for

- A person's initials in a list row or a detail header.

### Use something else

- A larger People page monogram with its own size tokens: `PeopleMonogram`.
- Several people's faces in one row: [Avatar stack](../../organisms/avatar-stack/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Initials | One or two uppercase initials at the chosen type size | No |

- The circle uses `surfaceMark` with `textPrimary` ink.
- There is no photo slot.
- The initials are the first letters of up to two words, uppercased.
- A name with no letters draws a question mark.
- Wide letters shrink to 0.7 of their size before the text truncates.

## Sizes

| Step | Side | Initials | Use it for |
|---|---|---|---|
| `chip` | 18 points | 8 points | Inside a chip |
| `row` | 22 points | 11 points | Beside a name in a row, the default |
| `face` | 24 points | 11 points | A ringed stack, header, rail or transcript |
| `card` | 36 points | 12 points | A person card |

- The view scales `size` and `fontSize`, passed in unzoomed points, through `rem`.
- A detail header can pass a larger size and type size.

## States

- Rest only. An avatar is not a control and has no hover, pressed, focused or disabled state.

## Keyboard and VoiceOver

### Keyboard

- None. An avatar takes no focus.

### VoiceOver

- The view is hidden from VoiceOver because the row or header reads the name beside it.
- Never use the avatar as the only label for a person.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `name` | `String` | - | The name the initials come from. |
| `size` | `-` | `TranscriberAvatarSize.row.side` | The avatar size step. |
| `fontSize` | `-` | `TranscriberAvatarSize.row.initialsSize` | The size of the initials type. |
| `isUnknown` | `Bool` | `false` | A voice nobody has named: an empty circle with a dashed edge in place of the filled face. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `surfaceMark` | `#454647` | Initials, an icon square and a label on a Mist fill. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `hairline` | `1 px` | A one point rule at every zoom. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Components screen: `design-system/components-screen.swift`
- Insights ranking screen: `insights-ranking-view.swift`
- Meeting dropped speaker names screen: `meeting-dropped-speaker-names-view.swift`
- Meeting speaker assignment screen: `meeting-speaker-assignment-view.swift`
- Meeting templates blocks screen: `meeting-templates-blocks-view.swift`
- Person card screen: `person-card-view.swift`

### Parts

- [Action item row](../../molecules/action-item-row/README.md)
- [Action panel](../../organisms/action-panel/README.md)
- [Avatar stack](../../organisms/avatar-stack/README.md), [Person card](../../organisms/person-card/README.md)
- [Context rail](../../organisms/context-rail/README.md)
- [Folder tile](../../organisms/folder-tile/README.md)
- [Meeting now overlay](../../organisms/meeting-now-overlay/README.md)
- [Selection plate](../../molecules/selection-plate/README.md), [List row](../../molecules/list-row/README.md)
- [Transcript turn](../../molecules/transcript-turn/README.md)

### Other files

- Avatar stack reading file: `design-system/molecules/avatar-stack-reading.swift`
- Calendar screen guest field file: `calendar-screen-guest-field.swift`
- Chat docked column file: `chat-docked-column.swift`
- Chat source pane file: `chat-source-pane.swift`
- Folders panel file: `folders-panel.swift`
- Meeting notes outline file: `meeting-notes-outline.swift`
- Meeting speaker lanes file: `meeting-speaker-lanes.swift`
- Notes block editor file: `notes-block-editor.swift`
- People table file: `people-table.swift`
<!-- component-pages:where-used:end -->
