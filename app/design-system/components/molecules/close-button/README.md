# Close button

The cross that closes a panel, drawn as the glyph alone at rest.

![Close button gallery](close-button.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberCloseButton` |
| Code | [`close-button.swift`](../../../../native/sources/native-app/design-system/molecules/close-button.swift) |
| Based on | [Untitled UI buttons](https://www.untitledui.com/react/components/buttons), with React Aria Button |
| Made for this app | A bare cross with a plate under the pointer and a tooltip. |

## When to use it

### Use it for

- Closing a side panel or a detail pane.
- Any cross at the head of a pane.

### Use something else

- A dismiss of a notice: the notice carries its own close control.
- Clearing a search field: the field carries its own cross.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Glyph | The small cross in the primary ink | No |

## Sizes

- The regular icon button size, with the hit floor of the shared chrome.

## States

| State | What changes |
|---|---|
| Rest | The glyph alone. No plate and no edge |
| Hover | A quiet neutral plate under the pointer |
| Pressed | A stronger neutral plate |
| Focus | The keyboard ring of the shared chrome |

## Keyboard and VoiceOver

- The button takes Return and Space as every button does.
- VoiceOver reads the help text, by default Close.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `action` | `() -> Void` | - | Called when the action runs. |
| `help` | `String` | `"Close"` | The help words the part carries, when it stands. |
| `forceHover` | `Bool` | `false` | Draws the hover plate without a pointer, for a gallery or a picture. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `cornerClose` | `8 px` | The corner of a close button. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Calendar screen panel screen: `calendar-screen-panel-view.swift`
- Components screen: `design-system/components-screen.swift`
- Folders screen: `folders-page.swift`
- Meetings reading screen: `meetings-reading-view.swift`

### Parts

- [Detail pane](../../organisms/detail-pane/README.md)
- [Drop area](../drop-area/README.md)

### Other files

- Chat popover chrome file: `chat-popover-chrome.swift`
- Folders panel file: `folders-panel.swift`
- Iphone bridge card file: `iphone-bridge-card.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- The plate comes from the quiet tone of the shared icon button chrome.
- The host closes its pane on Escape as well as on this button.
