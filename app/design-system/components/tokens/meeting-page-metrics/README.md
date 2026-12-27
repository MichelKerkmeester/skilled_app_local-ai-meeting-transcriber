# Meeting page metrics

The shared sizes of the meeting page and the parts it places.

| Fact | Value |
|---|---|
| Layer | Tokens |
| Swift type | `MeetingPageMetrics` |
| Code | [`meeting-page-metrics.swift`](../../../../native/sources/native-app/design-system/tokens/meeting-page-metrics.swift) |

## When to use it

- For the meeting page frame, header, player card and tabs.
- For the notes reading surface, context rail, transcript and recording bar.
- For the live pane, processing banner and layout chooser.
- A part's own inner sizes stay in its local metrics. These are the sizes the meeting page shares.

## What it holds

### Page frame

| Name | Use it for |
|---|---|
| `headerHeight` | The meeting page header height. |
| `readingMaxWidth` | The widest reading text column. |
| `contentColumnWidth` | The content column width. |
| `contextRailWidth` | The widest right column. |
| `recordingBarHeight` | The height of the recording bar. |
| `recordingBarShortHeight` | The height of the recording bar on a short page. |
| `shortPageHeight` | The height under which the page counts as short. |
| `processingBannerMaxWidth` | The widest processing banner. |
| `transcriptSpeakerColumnWidth` | The speaker column width of the transcript. |
| `playerCardHeight` | The player card height. |
| `playerCardShortHeight` | The player card height on a short page. |
| `pathBarHeight` | The path bar height. |
| `actionBarHeight` | The action bar height. |

### Header

| Name | Use it for |
|---|---|
| `headerTopPadding` | The padding above the header content. |
| `headerBottomPadding` | The padding under the header. |
| `headerTightBottomPadding` | The tight padding under the header. |
| `titleSize` | The page title type size. |
| `finishedTitleSize` | The title size of a finished page's bar. |
| `finishedTitleBarHeight` | The height of a finished page's title bar. |
| `finishedTabsBarHeight` | The height of a finished page's tab bar. |
| `metadataSize`, `metadataIconSize` | The type size and icon size of the metadata line. |
| `metadataGap`, `metadataItemGap` | The gaps inside the metadata line. |
| `headerAvatarSize`, `headerAvatarFontSize` | The header avatar face and its initials. |
| `folderChipHeight`, `folderChipPaddingX`, `folderChipFontSize` | The folder chip in the header. |
| `personCardWidth`, `personCardCorner`, `personCardPadding` | The person card on the meeting page. |
| `personCardAvatarSize`, `personCardNameSize` | The person card face and name sizes. |

### Player card

| Name | Use it for |
|---|---|
| `playerCardCorner`, `playerCardPadding` | The corner and padding of the player card. |
| `playerCardTopMargin`, `playerCardBottomMargin` | The margins around the player card. |
| `playerCardShortTopMargin`, `playerCardShortBottomMargin` | The margins around the player card on a short page. |
| `playerWaveHeight` | The waveform height in the player card. |
| `playerTimeSize` | The time type size in the player card. |
| `recordingPartWidth`, `videoPartWidth` | The recording and video part widths. |
| `videoRowHeight`, `videoHeight` | The video row and video heights. |
| `marqueeThreshold` | How little a title overflows before it stays still under the pointer. |
| `marqueeRunOut` | How far past the end of the title the marquee runs before it starts again. |

### Document floor

| Name | Use it for |
|---|---|
| `documentFloorHeight` | The least a finished page's document gets before the page scrolls as a whole. |

### Tabs

| Name | Use it for |
|---|---|
| `tabRowHeight`, `tabRowGap` | The tab row height and the gap in it. |
| `tabActionSize` | The tab action type size. |

### Notes reading surface

| Name | Use it for |
|---|---|
| `notesContentPadding`, `notesNarrowPadding` | The padding of the reading surface and its narrow form. |
| `notesColumnInset` | The room the note column keeps on both sides. |
| `notesTopInset` | The top inset of the notes reading surface. |
| `notesShortTopGap`, `notesTightTopGap` | The gap from the tabs or recording bar to the first notes line on a short page. |
| `importedNotesHeight` | The height of the folded manual notes of a Granola import. |
| `editorFontSize` | The notes editor type size. |
| `readingHeading1Size`, `sectionHeadingSize`, `readingHeading3Size` to `readingHeading6Size` | The reading heading sizes. |
| `bodySize`, `bodyLineHeight`, `bodyLineSpacing` | The reading body type size and line rhythm. |
| `readingHeadingTopGap`, `readingHeadingBottomGap`, `readingHeadingListGap` | The reading heading gaps. |
| `decisionRowMinHeight`, `decisionTextSize`, `decisionIndexSize`, `decisionIndexWidth` | The decision row. |
| `actionItemRowMinHeight`, `actionTextSize`, `actionOwnerColumnWidth`, `actionDueColumnWidth` | The action item row. |
| `ownerChipHeight`, `ownerChipPaddingX`, `ownerChipCorner` | The owner chip. |
| `completionMeterWidth`, `completionMeterHeight`, `completionCountSize` | The completion meter and its count. |
| `checkboxSize`, `checkboxTapSize` | The task check box and its tap target. |
| `timeLinkFontSize`, `timeLinkGlyphSize`, `timeLinkPaddingX`, `timeLinkPaddingY` | The time link. |

### Context rail

| Name | Use it for |
|---|---|
| `railPaddingHorizontal`, `railPaddingVertical`, `railSectionSpacing` | The context rail padding and section spacing. |
| `railHeadingSize`, `railHeadingGap`, `railHeadingHeight` | The context rail heading. |
| `railPlateOutset`, `railGlyphBox` | The plate outset and glyph box that align rail titles with list rows. |
| `railPersonRowHeight`, `railPersonAvatarSize`, `railPersonNameSize` | The rail person row. |
| `railTalkMeterWidth`, `railTalkMeterHeight`, `railTalkTimeSize` | The rail talk meter and time. |
| `railChapterRowHeight`, `railChapterPaddingY`, `railChapterGlyphSize`, `railChapterNameSize` | The rail chapter row. |
| `railRelatedRowHeight`, `railRelatedMetaSize` | The rail related meeting row. |
| `relatedReadLimit` | How many meetings with a shared person the page reads at once. |
| `notesOutlineMinimumNoteWidth`, `notesOutlineGap` | The least note width beside the outline and their gap. |
| `detailsPersonRowHeight`, `detailsFactRowHeight`, `detailsWaveHeight` | The details pane rows and waveform. |
| `detailsTalkBarMinimumFraction` | The least share of the meeting a talk bar draws. |

### Transcript

| Name | Use it for |
|---|---|
| `transcriptFindBarHeight` | The height of the transcript find bar. |
| `namesMinimumHeight` | Room for one row of names above the transcript on the shortest page. |
| `transcriptSearchFieldWidth`, `transcriptSearchFieldHeight` | The find bar search field. |
| `transcriptFindButtonSize`, `transcriptFindGap`, `transcriptFindCounterSize` | The find button, its gap and the counter. |
| `transcriptRowHeight`, `transcriptRowVerticalPadding`, `transcriptRowTrailingPadding` | One saved transcript row. |
| `transcriptPlayColumnWidth`, `transcriptTimeGutterWidth` | The play column and time gutter of a saved row. |
| `transcriptSpeakerAvatarSize`, `transcriptSpeakerNameSize` | The transcript speaker face and name. |
| `transcriptSpeakerColumnMaximumWidth` | The widest the speaker column grows for the longest shown name. |
| `transcriptCompactTimeGutterWidth`, `transcriptCompactSpeakerColumnWidth` | The time and speaker columns of the compact saved row. |
| `transcriptMessageSize`, `transcriptMessageLineSpacing`, `transcriptMessageLineHeight` | The transcript message type. |
| `transcriptTimeSize`, `transcriptFirstLineHeight` | The transcript time and the first line box of a saved row. |

### Recording and live pane

| Name | Use it for |
|---|---|
| `recordingBarGap`, `recordingLineGap` | The gap between recording bar parts and between its two lines. |
| `recordingDotSize`, `recordingLabelSize`, `recordingTimerSize`, `recordingModeSize` | The recording bar dot, label, timer and mode line. |
| `recordingDividerHeight` | The recording bar divider height. |
| `recordingControlSize` | The control size every recording bar control takes. |
| `recordingBarRoomyWidth` | From this width a refused mode is written in the bar and below it on its own line. |
| `recordingButtonCorner` | The recording bar button corner. |
| `recordingWaveformHeight`, `recordingWaveformWidth`, `recordingWaveformBarWidth`, `recordingWaveformBarGap` | The recording waveform. |
| `paneHeaderHeight`, `paneHeaderNarrowHeight` | The pane header height and its narrow form. |
| `liveAvatarSize`, `liveAvatarFontSize`, `liveNameSize`, `liveTimeSize` | The live transcript head. |
| `liveMessageSize`, `liveMessageLineSpacing`, `liveMessageIndent`, `liveRowGap` | The live transcript message. |
| `liveDotSize`, `liveCopyWordsWidth` | The live dot and the narrowest live pane that has room for Copy. |

### Processing

| Name | Use it for |
|---|---|
| `processingBannerCorner`, `processingBannerPaddingX`, `processingBannerPaddingY` | The processing banner frame. |
| `processingBannerTopMargin`, `processingNotesTopMargin` | The space above the processing banner and its notes. |
| `processingTitleSize`, `processingDetailSize` | The processing banner title and detail type sizes. |
| `processingStatusRowHeight`, `processingStatusSize`, `processingStatusLabelSize`, `processingLabelColumnWidth` | The processing status rows. |
| `processingSpinnerSize`, `processingActionHeight` | The processing banner spinner and action height. |

### Layout chooser and pane headers

| Name | Use it for |
|---|---|
| `layoutSegmentWidth`, `layoutSegmentHeight`, `layoutSegmentCorner` | One layout chooser segment. |
| `layoutContainerCorner`, `layoutContainerPadding` | The layout chooser container. |
| `paneHeaderHorizontalPadding`, `paneHeaderGap` | The pane header padding and gap. |
| `liveIndicatorSize`, `liveDotIndicatorSize` | The live indicator and its dot. |

## Rules

- Values are unzoomed points. Callers pass them through `rem(_:)` so every length follows the window zoom.

## Change it safely

1. Change the size in `meeting-page-metrics.swift`.
2. Run `bash scripts/app.sh look <page>` on the meeting page and read the sheet.
3. Run `bash scripts/app.sh check-design`.
