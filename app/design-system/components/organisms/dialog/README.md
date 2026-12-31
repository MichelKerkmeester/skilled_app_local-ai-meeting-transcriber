# Dialog

The one question or message of the app: a title, what follows from the answer and the buttons that answer it.

![Dialog gallery](dialog.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Data-driven card with a sheet host |
| Swift type | `TranscriberConfirmationCard` |
| Code | [`dialog.swift`](../../../../native/sources/native-app/design-system/organisms/dialog.swift) |
| Based on | [Untitled UI modals](https://www.untitledui.com/react/components/modals), with the Mac alert's button order |
| Made for this app | Cancel left of the main action, and Return on the safe answer where something is lost. |

## When to use it

### Use it for

- Every question before something is deleted, replaced, sent or changed: `transcriberDeleteDialog` or `transcriberDialog`.
- A short message that needs an answer, such as an error.
- A name typed in one field, such as a rename or a new folder.
- An alert a controller raises: build a `TranscriberConfirmationAlert` and add its buttons.

### Use something else

- A working surface with a list or a form of its own: a sheet with [Sheet footer](../../molecules/sheet-footer/README.md).
- A result that needs no answer: a toast or a [Notice](../../molecules/notice/README.md).
- A file to open or save and a permission of macOS: the system panel.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Glyph tile | The sign of a recording dialog or of a failure | Yes |
| Title | What happens, or one plain question | No |
| Subtitle | The name of the meeting a recording dialog is about | Yes |
| Text | The consequence in one or two short sentences | Yes |
| Document | A long text in a box that scrolls, such as terms or a transcript to copy | Yes |
| Field | One line of text | Yes |
| Checkbox | The choice to keep written notes | Yes |
| Buttons | A row at the right, or a stack for the recording dialogs | No |

- The card stands on `backgroundRaised` with the `cornerDialog` corner and a `surfaceBorder` hairline.
- Its padding is 24 points, and 24 stand between the text and the buttons.
- The row holds the other ways, then Cancel, then the main action. Where one row does not hold them, they stack with the main action on top.
- The Stop warning stacks Save & Process, Cancel and, under a line, Discard recording.
- The dialog stands centred, with 40 percent of the free height above it. `TranscriberDialogPlacement` answers for each window.
- A window sheet dims its window with `scrim`. A panel such as the recording pill is not dimmed.
- A card taller than the screen scrolls its text and keeps its buttons in view.

## Sizes

- 420 points: a short question or message with up to two buttons.
- 520 points: three choices and the recording dialogs.
- 600 points: a dialog with a document, whose box is 280 high.
- A normal window narrower than the card holds it 16 points in.

## States

| State | What changes |
|---|---|
| Rest | The field has the keyboard, else the button Return takes. |
| Field empty | A button that needs the text rests. |
| Delete not possible | The delete button rests with its reason on the page behind. |
| Keyboard in use | The shared focus ring stands round the focused button. |

## Keyboard and VoiceOver

### Keyboard

- Return takes the main action. Where something is lost it takes Cancel, and Command-Delete deletes.
- Escape cancels. A dialog with no safe answer takes no Escape.
- Each key a button takes is named in its key cap.

### VoiceOver

- The sheet is labelled with its title and the title is a header.
- Key caps and the glyph are hidden, the field is named by its placeholder.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `content` | `TranscriberConfirmationContent` | - | The content the caller supplies. |
| `width` | `CGFloat` | - | The width in points, when the caller names one. |
| `keepsNotes` | `Bool` | `false` | - |
| `drawnFocus` | `TranscriberConfirmationContent.Role?` | `nil` | Only renders set this: the choice drawn with the focus ring, which an offscreen card never receives. The focus the card takes as it appears stays as it is. |
| `scrolls` | `Bool` | `false` | The text above the buttons scrolls, on a screen too low for the whole card. |
| `onKeepNotesChange` | `(Bool) -> Void` | `{ _ in }` | - |
| `onFieldChange` | `(String) -> Void` | `{ _ in }` | - |
| `onChoose` | `(NSApplication.ModalResponse) -> Void` | - | - |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 33 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `recording` | `#FF6363` | Live state, recording dots, waveforms and badges. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `TranscriberDialogMetrics.readingWidth` | `600` | - |
| `TranscriberDialogMetrics.width` | `520` | - |
| `TranscriberDialogMetrics.narrowWidth` | `420` | - |
| `spacing32` | `32 px` | A gap or inset of 32 points on the shared spacing scale. |
| `backgroundRaisedNSColor` | `NSColor.transcriberHex(backgroundRaisedHex)` | AppKit counterpart of `backgroundRaised`, for windows and panels drawn without SwiftUI. |
| `scrim` | `#000000 at 0.3` | The dimming behind a sheet or panel that covers part of a page. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `cornerDialog` | `16 px` | The corner of an own dialog and the search window. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `glyphLarge` | `20 px` | A glyph in headers and sheet titles. |
| `TranscriberDialogMetrics.glyphTile` | `36` | - |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `title3Semibold` | `fontSize 16 px, fontWeight 600` | The title3Semibold type role at 16 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `captionMedium` | `fontSize 13 px, fontWeight 500` | The captionMedium type role at 13 points with medium weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `spacing24` | `24 px` | A gap or inset of 24 points on the shared spacing scale. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `TranscriberDialogMetrics.documentHeight` | `280` | - |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `calloutSemibold` | `fontSize 13 px, fontWeight 600` | The calloutSemibold type role at 13 points with semibold weight. |
| `successText` | `#59D499` | Success status labels, legible on cards and success tints. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
- No caller outside its own file.
<!-- component-pages:where-used:end -->

## Notes for engineers

- The alert still carries the buttons, keys and answers, so a caller reads `NSApplication.ModalResponse` as with any alert.
- `cancelIndex` names the button Escape takes where no button is called Cancel.
- Set `hasDestructiveAction` on a button that loses something. It takes the destructive style.
- `TranscriberDialogSurface`, `TranscriberDialogHeader`, `TranscriberDialogMessage` and `TranscriberDialogButtonRow` are the anatomy a card inside a page shares, such as the Calendar question.
- The Calendar form foot uses the same button row for Cancel, Try again and Send. Where one row does not fit, the actions stack instead of clipping at a narrow width.
- The words follow the Human Voice Rules: the title says what happens, the button names the action.
