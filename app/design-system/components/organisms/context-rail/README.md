# Context rail

The right rail of a finished meeting page for people, chapters and related meetings.

![Context rail gallery](context-rail.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `TranscriberContextRail` |
| Code | [`context-rail.swift`](../../../../native/sources/native-app/design-system/organisms/context-rail.swift) |
| Based on | No Untitled UI part, React Aria list and grid |
| Made for this app | People, chapters and related meetings beside a meeting. No page uses it (lane ds list). |

## When to use it

### Use it for

- `TranscriberDetailsPeopleRows`, `TranscriberDetailsFactsRows` and `TranscriberDetailsRelatedRows` in the details pane of a finished meeting.
- The finished meeting page, which draws `ContextRailModel` in Notes beside the document and below it on a narrow page.

### Use something else

- A narrow page with no room for the rail: the links line under the title carries the related meetings.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Section heading | A heading with a label and a count. The folder heading is a disclosure row with its caret at the end | No |
| Talk-time label | The words Talk time at the end of the People heading | Yes |
| Person row | Avatar, name, a 68 by 4 point talk meter and a right-aligned time | No |
| Chapter row | A glyph, name and time | No |
| Related meeting row | A `TranscriberListRow` of at least 44 points: title in up to two lines, then day, time and length | No |

- Every heading stands on one 24 point line.
- A list hairline separates the rail from the page. One with 16 points above and below separates People, Chapters and the other meetings.
- Headings, faces and glyphs share one left line, and all times end on one right line. The plate of a row hangs 8 points outside the column.

## Sizes

- The rail takes the width of a fluid side panel, between 284 and 344 points.

## States

| State | What changes |
|---|---|
| Active chapter | `backgroundRaised` fill, primary ink and a wave glyph in place of play. |
| Hover, pressed, focused | The shared button states and focus ring. |
| Recording absent (`playsChapters` false) | The chapter keeps its title, transcript link and time, and drops the play glyph. |

- The related rows use the shared list row states.
- Empty People, Chapters or related data hides its section. A rail that is known to be empty gives its room back to the text.
- Without speaker durations a person row has neither time nor meter.

## Behaviour

### Model

- `ContextRailModel` derives every value read-only.
- `people(from:)` sorts by talk time descending.
- `talkFraction(for:)` scales the meter to the longest speaker. It returns nil with no durations, so the meter hides.
- `people(fromSpeakers:names:)` lists transcript speakers without measured voices.
- `chapters(fromNotes:)` reads `mm:ss Title` marker lines sorted by time. A code fence hides its lines.
- `relatedGroups(limit:)` gives same-people meetings first, then the folder, without doubles.
- `activeChapterID(in:at:)` selects the chapter at the playback time.
- The rail shows five related rows and Show more adds ten.

### Rail scrolling

- A rail longer than the window scrolls through `SidebarFadingScroll`.
- It rests on whole rows over a 24 point fade with More below on the headings' left line.
- A heading leaves with its first row. A rail that fits has neither.

### Details rows

- `TranscriberDetailsPeopleRows` draws each person with name and talk time on one line and the bar under both.
- The bar stands for a share of the whole meeting. Without a meeting length the longest speaker fills it.
- The time has no padded minute. A person without measured speech has neither bar nor time.
- `TranscriberDetailsFactsRows` draws label and value rows from label and value pairs.
- `TranscriberDetailsRelatedRows` draws the related groups under the recording.
- Faces, names and talk bars share the pane headings' left line, and talk times end on the facts' right line. The plate of a people row hangs 8 points outside the column.
- The people and related rows read `ContextRailModel` and keep the rail's person card and speaker picker.

### Folder group

- The head of the folder group is one disclosure row over the whole width, at least 28 points high. It folds and unfolds the folder's meetings, and its caret turns.
- `Open <folder>` is the last row under the folder's meetings and opens the folder. A group whose meetings are all taken by the shared people holds this row alone.

## Keyboard and VoiceOver

### Keyboard

- A named person opens the person card, and an unnamed speaker opens the speaker picker. Both come from a quiet button when the page provides it.
- Chapter rows and related rows are native buttons in tab order, with Return and Space activation and the shared focus ring.
- The folder heading is one button. Return and Space fold it.

### VoiceOver

- Reads each section heading.
- Reads the folder heading as one button with Expanded or Collapsed.
- Reads every person row with its talk time.
- Reads each chapter with its time and its selected state.
- Reads each related meeting as a button.
- Talk meters and decorative glyphs are hidden from VoiceOver.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `model` | `ContextRailModel` | - | The model that holds the part's state and rules. |
| `activeChapterID` | `ContextRailModel.Chapter.ID?` | `nil` | The chapter that stands active in the rail. |
| `playsChapters` | `Bool` | `true` | False when there is no recording to play: the chapters keep their titles and times, without the play triangle. |
| `onSeekChapter` | `(ContextRailModel.Chapter) -> Void` | `{ _ in }` | Called with the chapter the reader opens. |
| `onOpenRelated` | `(ContextRailModel.Related) -> Void` | `{ _ in }` | Called with the related item the reader opens. |
| `onOpenFolder` | `(() -> Void)?` | `nil` | Called when the reader opens a folder. |
| `personLink` | `(ContextRailModel.Person) -> TranscriberPersonLink?` | `{ _ in nil }` | The person card and commands of a named row, or nil when the page knows nobody by that name. |
| `speakerSections` | `(ContextRailModel.Person) -> [TranscriberActionSection]` | `{ _ in [] }` | The speaker picker of an unnamed row, empty when the page cannot name it. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 39 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `MeetingPageMetrics.railPaddingHorizontal` | `TranscriberStep.space16` | The horizontal padding of the context rail. |
| `MeetingPageMetrics.railSectionSpacing` | `TranscriberStep.space16` | The spacing between context rail sections. |
| `MeetingPageMetrics.railPaddingVertical` | `TranscriberStep.space12` | The vertical padding of the context rail. |
| `MeetingPageMetrics.railPlateOutset` | `8` | How far the plate of a row hangs outside the column, so its glyph stands under the headings. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `MeetingPageMetrics.railHeadingSize` | `TranscriberStep.text16` | The font size of a context rail heading. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `MeetingPageMetrics.railHeadingHeight` | `24` | The height of a context rail heading line. |
| `MeetingPageMetrics.railLabelSize` | `TranscriberStep.text13` | The font size of a context rail section label. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `MeetingPageMetrics.railHeadingGap` | `TranscriberStep.space8` | The gap after a context rail heading. |
| `MeetingPageMetrics.railPersonRowHeight` | `44` | The height of a rail person row. |
| `MeetingPageMetrics.personCardWidth` | `306` | The width of the person card on the meeting page. |
| `MeetingPageMetrics.railPersonAvatarSize` | `24` | The size of a rail person avatar. |
| `MeetingPageMetrics.railPersonAvatarFontSize` | `9` | The font size of the initials in a rail person avatar. |
| `MeetingPageMetrics.railPersonNameSize` | `TranscriberStep.text13` | The font size of a rail person name. |
| `MeetingPageMetrics.railTalkTimeSize` | `TranscriberStep.text13` | The font size of the talk time in a rail person row. |
| `MeetingPageMetrics.railTalkMeterWidth` | `68` | The width of the talk meter in a rail person row. |
| `MeetingPageMetrics.railTalkMeterHeight` | `4` | The height of the talk meter in a rail person row. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `MeetingPageMetrics.railChapterRowHeight` | `36` | The height of a chapter row in the context rail. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `MeetingPageMetrics.railChapterGlyphSize` | `TranscriberStep.text13` | The size of a chapter glyph in the context rail. |
| `MeetingPageMetrics.railGlyphBox` | `15` | The box of a chapter glyph, as wide as the one of a list row, so both titles start on one x. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `MeetingPageMetrics.railChapterNameSize` | `TranscriberStep.text13` | The font size of a chapter name in the context rail. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `MeetingPageMetrics.railRelatedRowHeight` | `44` | The height of a rail related meeting row. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `MeetingPageMetrics.detailsPersonRowHeight` | `44` | The height of one person row of the details pane with its talk bar under the name. |
| `MeetingPageMetrics.detailsTalkBarMinimumFraction` | `0.02` | The least share of the whole meeting a talk bar draws, so a short turn still reads as a bar. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `calloutMedium` | `fontSize 13 px, fontWeight 500` | The calloutMedium type role at 13 points with medium weight. |
| `MeetingPageMetrics.detailsFactRowHeight` | `28` | The height of one fact row of the details pane. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
- No caller outside its own file.
<!-- component-pages:where-used:end -->

## Notes for engineers

- No screen draws `TranscriberContextRail` today.
- Nothing may stand only in the rail, because a narrow page has no rail. The links line under the title carries the related meetings then.
- Feed it a `ContextRailModel` built from speaker durations, notes markers, shared people and folder siblings. Never store derived talk time or chapters.
- Route a chapter activation to the transcript source turn and a related row to that meeting.
