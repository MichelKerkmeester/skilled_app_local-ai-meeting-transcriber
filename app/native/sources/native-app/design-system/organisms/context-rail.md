# Context rail

The right rail of a finished meeting page, holding People with talk time, Chapters in playback order, the meetings with the same people and the other meetings in the same folder. Tier 2, a Root view `TranscriberContextRail` with named slots and the pure `ContextRailModel`. Follows React Aria list and grid semantics and Untitled UI list rows.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `model` | `ContextRailModel` | - | The model that holds the part's state and rules. | stored property |
| `activeChapterID` | `ContextRailModel.Chapter.ID?` | `nil` | The chapter that stands active in the rail. | stored property |
| `playsChapters` | `Bool` | `true` | False when there is no recording to play: the chapters keep their titles and times, without the play triangle. | stored property |
| `onSeekChapter` | `(ContextRailModel.Chapter) -> Void` | `{ _ in }` | Called with the chapter the reader opens. | stored property |
| `onOpenRelated` | `(ContextRailModel.Related) -> Void` | `{ _ in }` | Called with the related item the reader opens. | stored property |
| `onOpenFolder` | `(() -> Void)?` | `nil` | Called when the reader opens a folder. | stored property |
| `personLink` | `(ContextRailModel.Person) -> TranscriberPersonLink?` | `{ _ in nil }` | The person card and commands of a named row, or nil when the page knows nobody by that name. | stored property |
| `speakerSections` | `(ContextRailModel.Person) -> [TranscriberActionSection]` | `{ _ in [] }` | The speaker picker of an unnamed row, empty when the page cannot name it. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Named slots for the section heading, the talk-time label, the person row with avatar, name, 68 by 4 point talk meter and right-aligned time, the chapter row with glyph, name and time, and the related meeting row as a 44 point `TranscriberListRow`. Every heading stands on one 24 point line, with its label, count or caret centred at the end. A list hairline separates the rail from the page, and one with 16 points above and below it separates People, Chapters and the other meetings. Headings, faces and glyphs share one left line and all times end on one right line, because the plate of a row hangs 8 points outside the column.

**Variants and sizes.** One rail on the meeting page, the width of a fluid side panel between 284 and 344 points. `ContextRailModel` derives every value read-only: `people(from:)` sorts by talk time descending, `talkFraction(for:)` scales the meter to the longest speaker and returns nil with no durations so the meter hides, `people(fromSpeakers:names:)` lists the speakers of a transcript without measured voices, `chapters(fromNotes:)` reads `mm:ss Title` source-time marker lines sorted by time, and `relatedGroups(limit:)` gives the meetings with the same people first and then the folder, without doubles. The rail shows five and Show more adds ten. A rail longer than the window scrolls through `SidebarFadingScroll`: it rests on whole rows over a 24 point fade with the line More below on the headings' left line, and a heading leaves with its first row. A rail that fits has neither. `activeChapterID(in:at:)` selects the chapter at the playback time.

**States.** Rest, hover, pressed, focused and active chapter. The active chapter uses the raised surface fill, primary ink and the wave glyph in place of the play glyph, so playing and playable look different. The related rows use the shared list row states. With `playsChapters` off, for a recording that is not there, a chapter row keeps its title and its way into the transcript and drops the play glyph and keeps its time. Empty People, Chapters or related data hides its section. A rail that is known to be empty gives its room back to the text. Without speaker durations a person row has neither time nor meter.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `MeetingPageMetrics.railPaddingHorizontal` | `16` | The horizontal padding of the context rail. |
| `MeetingPageMetrics.railSectionSpacing` | `16` | The spacing between context rail sections. |
| `MeetingPageMetrics.railPaddingVertical` | `12` | The vertical padding of the context rail. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `MeetingPageMetrics.railPlateOutset` | `8` | How far the plate of a row hangs outside the column, so its glyph stands under the headings. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `MeetingPageMetrics.railHeadingSize` | `15` | The font size of a context rail heading. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `MeetingPageMetrics.railHeadingHeight` | `24` | The height of a context rail heading line. |
| `MeetingPageMetrics.railLabelSize` | `12` | The font size of a context rail section label. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `MeetingPageMetrics.railHeadingGap` | `8` | The gap after a context rail heading. |
| `MeetingPageMetrics.railPersonRowHeight` | `44` | The height of a rail person row. |
| `MeetingPageMetrics.personCardWidth` | `306` | The width of the person card on the meeting page. |
| `MeetingPageMetrics.railPersonAvatarSize` | `24` | The size of a rail person avatar. |
| `MeetingPageMetrics.railPersonAvatarFontSize` | `9` | The font size of the initials in a rail person avatar. |
| `MeetingPageMetrics.railPersonNameSize` | `14` | The font size of a rail person name. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `MeetingPageMetrics.railTalkTimeSize` | `12` | The font size of the talk time in a rail person row. |
| `MeetingPageMetrics.railTalkMeterWidth` | `68` | The width of the talk meter in a rail person row. |
| `MeetingPageMetrics.railTalkMeterHeight` | `4` | The height of the talk meter in a rail person row. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `MeetingPageMetrics.railChapterRowHeight` | `36` | The height of a chapter row in the context rail. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `MeetingPageMetrics.railChapterGlyphSize` | `12` | The size of a chapter glyph in the context rail. |
| `MeetingPageMetrics.railGlyphBox` | `15` | The box of a chapter glyph, as wide as the one of a list row, so both titles start on one x. |
| `MeetingPageMetrics.railChapterNameSize` | `14` | The font size of a chapter name in the context rail. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `spacing24` | `24 px` | A gap or inset of 24 points on the shared spacing scale. |
| `MeetingPageMetrics.railRelatedRowHeight` | `44` | The height of a rail related meeting row. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `MeetingPageMetrics.detailsPersonRowHeight` | `44` | The height of one person row of the details pane with its talk bar under the name. |
| `MeetingPageMetrics.detailsTalkBarMinimumFraction` | `0.02` | The least share of the whole meeting a talk bar draws, so a short turn still reads as a bar. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `calloutMedium` | `fontSize 13 px, fontWeight 500` | The calloutMedium type role at 13 points with medium weight. |
| `MeetingPageMetrics.detailsFactRowHeight` | `28` | The height of one fact row of the details pane. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** A named person opens the person card and an unnamed speaker opens the speaker picker, both from a quiet button. Chapter rows and related rows are native buttons in tab order, with Return and Space activation and the shared focus ring. VoiceOver reads each section heading, every person row with talk time, each chapter with its time and its selected state, and each related meeting as a button. Decorative glyphs and meters are hidden from VoiceOver.

**Details rows.** The notes of a finished meeting gather its facts in a detail pane instead of this rail. `TranscriberDetailsPeopleRows` draws the same people with the name and talk time on one line and the bar under both, the bar standing for a share of the whole meeting and the time without a padded minute, with no bar and no time for a person without measured speech. `TranscriberDetailsFactsRows` draws label and value rows. Faces, names and talk bars share the left line of the pane headings and the talk times end on the right line of the facts, because the plate of a people row hangs 8 points outside the column. `TranscriberDetailsRelatedRows` draws the related groups under the recording. All three read the same `ContextRailModel` and keep the person card and speaker picker of the rail.

**Usage.**

- No screen draws `TranscriberContextRail` now. The finished meeting page draws the same `ContextRailModel` through its details pane rows, in Notes beside the document and on a narrow page below it.
- Nothing may stand only here, because a narrow page has no rail. The links line under the title carries the related meetings then.
- Feed it a `ContextRailModel` built from speaker durations, notes markers, shared people and folder siblings. Never store derived talk time or chapters.
- Route a chapter activation to the transcript source turn and a related row to that meeting.

## Where it is used

<!-- component-pages:where-used:start -->
- No caller outside its own file.
<!-- component-pages:where-used:end -->

## Gallery

![Context rail gallery](../../../../../assets/screenshots/components/dark/context-rail.png)

Swift: `TranscriberContextRail` and `ContextRailModel` in `design-system/organisms/context-rail.swift`.

## Source

- [`context-rail.swift`](context-rail.swift)
