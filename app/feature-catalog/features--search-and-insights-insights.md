---
title: "Skilled Transcriber app: Search and insights, insights"
description: "Feature catalog for the search and insights category of the app skill."
version: 1.1.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "insights"
  - "daily activity chart"
  - "dictation streaks"
  - "word chips"
  - "activity heatmap"
  - "share insights"
  - "save insights image"
  - "save image"
  - "save png"
  - "insights share card"
  - "insights aggregate image"
  - "achievements"
  - "achievement unlocked"
  - "contribution milestone prompt"
  - "milestone prompt"
  - "star on github prompt"
---

# Skilled Transcriber app: Search and insights, insights

[All features](feature-catalog.md) · [Insights](#insights) · [Share insights](#share-insights) · [Achievements](#achievements)

---

## Insights

Use Insights to see how your dictation and meeting time added up over a chosen period. The page shows totals, charts, streaks and rankings of the people, folders and templates you spent meeting time with.

### How it works

#### Opening the screen

- A person opens it from the Insights row in the Capture group of the sidebar, from a figure in the gray line under the search field of the activity feed or the Dictations screen, and from "Open insights" in their action panels.
- The Insights row carries the chart glyph, the label Insights and its numbered Command shortcut.
- A saved sidebar order from before Insights gains the row once at the end of Capture without losing its arrangement.
- The stat strip routes stay.
- Escape returns to the originating list (Meetings or Dictations).

#### Header and totals

- The header is one `TranscriberActionBar` titled "All stats stay on this Mac." with Ask and Actions.
- Under it, a `TranscriberPageBar` titled Overview carries the date range in day, month and year numbers under it.
- The page bar carries the period as a `TranscriberMenuTrigger` button with "7 days", "30 days", "90 days", "12 months" and "All time" in the shared menu panel, then Copy summary, Cards and Save image as the one primary button.
- Cards shows its glyph alone when the header is tight and opens the Cards panel.
- Refresh and Copy image stand in Actions with Command K. Copy image keeps Shift Command C.
- The period defaults to 30 days and is kept for the next visit.
- Changing the period updates the date range, the story, the totals, the charts, the heatmap, the breakdowns and the word chips together.
- The previous snapshot stays mounted while the new range loads, so the charts and heatmap keep their state and morph in place without replaying the reveal.
- One `TranscriberStatStrip` card without cell icons shows four period totals in one card split by hairlines: Words dictated with "N dictations", Meeting words with "Transcribed" or "No meetings yet", Meetings with the recorded duration and Dictation pace with words per minute.
- Each total draws a weekly sparkline straight from zero with no fill, one point per week starting Monday, green for the two dictation figures and blue for the two meeting figures.
- A sparkline draws only when TranscriberStatStripItem.showsTrend is true, meaning its trend contains at least two points.
- A metric with no active week has no trend points. Pace requires at least two timed weeks and averages the timed days of each week.
- FirstDictation supplies an empty day list, so none of its four cells draws a sparkline.
- Hovering a sparkline shows the days and value of the nearest week in a tooltip that stays inside the card.
- The pace line skips weeks without a timed dictation instead of dropping to zero.
- When the chosen period is empty but the library holds earlier history, a notice names the lifetime totals and offers Show all time in place of the empty figures.
- The first load keeps the page bar over a skeleton of the story, the totals, the two charts with the streak calendar grid and the breakdowns. It announces "Loading your activity" once.
- The figures of the last visit show at once, with "Updating figures" in the header bar until newer ones arrive.
- A refresh keeps the figures and says "Refreshing local insights" there.
- The separate All time strip is drawn only when canExport is true, FirstDictation is nil and the selected range is not All time. canExport is true when the loaded snapshot matches the selected range and that range has dictation sessions or meetings. Otherwise no second lifetime strip is drawn.

#### Story

- Above the cards, fixed and not a card, the story says how recorded meeting time changed against the period of the same length before it, such as "You spent 2 hours less in meetings."
- It reads "about the same time" under a difference of 15 minutes. It counts minutes under an hour.
- Under it, one line reads "You recorded 12h 40m in the last 30 days, down from 14h 40m between 12.10 and 10.11."
- With no meeting in the earlier period, or in All time, it states the recorded time only.
- The chart is a `TranscriberLineChart` with one dot per week starting Monday and clipped to the range, one per day over 7 days and one per month over 12 months and All time, captioned "Meeting hours per week" or with the other unit.
- A value stands over each dot that has room and otherwise shows on hover.
- Fold hides the chart and keeps the two lines. The button then reads Unfold. The choice is kept for the next visit.
- The story is hidden in a quiet period and on a first dictation, as the cards are.

#### Daily activity

- Daily activity is a `TranscriberBarChart` in one solid colour with no axis, with a compact "Dictated" and "Meetings" switch.
- It draws one bar per day for 7, 30 and 90 days, weekly bars for 12 months and monthly bars for All time.
- Dictation bars are green and meeting bars are blue, the peak bar washed lighter and a day without activity a grey stub.
- Date labels stand a week apart over a month of days, in day and month numbers.
- Hover or keyboard focus, whichever came last, draws the crosshair, dot, date pill and tooltip, dims other bars to 0.3 and fades the tooltip in over the `tooltipFadeIn` role and out after the delay over `tooltipFadeOut`.
- A click, Return or Space pins the day. A second press, Escape, Clear selection in the footer or a new period clears it. A second Escape leaves the page.
- The chart uses the `TranscriberChartMotion` reveal, stagger, morph and Reduce Motion roles.

#### Dictation streaks

- Dictation streaks keeps the current streak and all-time best as one line of figures above a `TranscriberCalendarHeatmap` coloured by streak.
- The calendar has Monday to Sunday columns, week rows and numbered cells: the days of the current run in full green, earlier dictated days faint, today washed lighter, days without dictation on the empty step and the days still to come as dashed upcoming cells.
- Its legend names the span shown, then No dictation and Upcoming.
- A hover or focus tooltip and month paging for long ranges stay.
- A streak counts days in the time zone of the Mac, the same days the calendar shows.
- The Words per day card is hidden in the standard layout and in a saved layout from before. It keeps the same calendar on the five-step word scale with its Fewer words to More legend.
- Words per day is added from Cards. Reset layout hides it again.

#### Who you meet with

- The Who you meet with card stands in the standard order after Daily activity.
- It shows up to five people by the recorded length of the meetings of the period that list them as a participant who is not removed or carry their voice, most time first and by name on a tie.
- Each row carries rank, face, name, a meter against the first row and the time together.
- A long name ends in an ellipsis with the full name as help.
- Its figures are read off the main thread only while the card or its page shows.
- A click on a row, or Open, opens the ranking page as a second page over the cards.
- The page bar steps back to Insights, then Who you meet with, the date range, a People, Folders and Templates switch and the range button.
- The list at the left is lazy and scrolls, with rank, face or icon, name, meter and time. The chosen row is filled.
- For a person the details at the right show face, name, how many meetings in the period and Open in People.
- The details show the figures Together, Talk time and Tasks closed. They show Hours per week with Week starting Monday and Last meetings with three rows of title, folder or Unfiled and date. A row opens the meeting.
- Together is that recorded length.
- Talk time is the person's speech seconds over all speech seconds of those meetings that have voice data and reads Not measured without any.
- Tasks closed counts done against all action items of those notes whose owner is exactly the person's name and reads No tasks without any.
- The owner of the Mac is left out only when a voice print of the speaker You carries their person id.
- Folders and Templates rank the same way with Unfiled and Unclassified as rows. They show Together and Tasks closed and no Talk time. Their button reads Open folder or Open template and is absent for Unfiled and Unclassified.
- Up and down move in the list. Back and Escape return to the page with focus on the ranking card.
- Under 760 points the page shows the list alone and a pick opens the details with Back.

#### Breakdowns

- Dictations by app is a card of `TranscriberListRow` meter rows with an icon, name, meter, count and percentage sorted descending, each meter in its own categorical chart colour.
- Meetings by type is a `TranscriberDonutChart` in the categorical colours with the total in the centre and a legend of counts and shares.
- Hovering a slice or its legend row grows that slice, names it in the centre and dims the other slices and legend rows.
- The top four named rows plus Other apps fill the app card, each with its words on a second line.
- Other apps is a button that opens every row in place. Show fewer folds them again.
- Under the meeting type donut Show all types does the same. Meetings without a template type group under Unclassified.
- One saved non-deleted dictation counts as one session, excluding computer use. The same count feeds the overview sessions, the app breakdown and the lifetime totals.
- In two columns Dictations by app stands beside Meetings by type and Dictations by model beside Typing suggestions.
- In three columns Dictations by app stands between Dictation streaks and Meetings by type and the model and typing cards share their row width.
- In one column each card stacks full width.
- Dictations by model ranks the speech models by sessions, with the words and, led by the company that made the model, the route on the second line, such as OpenAI · On-device · whisper or OpenAI · api.example.com.
- Other models opens like Other apps.
- The share counts only sessions whose model is known.
- When at least one suggestion was accepted in the period, the Typing suggestions card shows Words written for you and Suggestions accepted.
- It adds the acceptance share only when totals.acceptanceRate is non-nil. The store calculates it only when shownForRate is greater than zero.
- Its caption is Of suggestions shown, or Taken, last N days when the range's day count exceeds totals.rateDays.

#### Achievements, words and curiosities

- The Achievements card follows the breakdowns with one tile per track, as described in [Achievements](#achievements).
- Most-used words draws separate Dictations and Meetings chip rows and no mixed word cloud.
- Curiosities stays collapsed below All time and loads on expansion.
- With exactly one saved dictation in the lifetime, the FirstDictation state shows the day and destination notice with Open Dictations, the single bar, one-day streaks and the one-line app row.
- The FirstDictation state leaves out the meeting types, the word chips, All time and Curiosities.

#### Card arrangement

- Every existing card can be arranged, hidden and restored on this page, with no editing mode.
- The order and hidden names persist under `insightsCardLayout.v1`.
- The standard order is period totals, Daily activity, Who you meet with, Dictation streaks, Dictations by app, Meetings by type and then the rest as before.
- A quiet grip stands over each card at rest and clears under the pointer or keyboard focus. Hide appears over each card then too.
- The grip and the heading start a drag, while the content keeps every chart, button, field and disclosure action.
- They show an open hand on hover through `TranscriberDragHandCursorModifier`.
- `InsightsDragSession` records the region that started the drag. That region owns the closed hand with the pointer until release or cancellation.
- A hidden grip, a vanished card and a window without the keyboard restore the arrow.
- The Curiosities disclosure keeps the arrow because a click expands it.
- The other cards close the gap when the dragged middle crosses a place. A drop mark shows the insertion.
- Escape restores the drag's origin.
- `InsightsCardFlowLayout` keeps every card as a direct child of one layout, so a reorder moves its identity instead of building the card again.
- Drag offset and pointer hover stay outside `InsightsCardsInputs`, while layout, focus and the drag target join it.

#### The Cards panel

- Cards stands in the page bar and opens a panel from the right over the page.
- A soft shade stands behind the panel and the page keeps its width.
- The cross and Escape and a click beside the panel close it. Escape from a row closes it while the search field keeps its first Escape for its text.
- The header holds Cards with the count of shown cards and Undo and Redo and Reset and a transparent close button.
- A search under the header narrows the list by card name and line without regard to case.
- The groups are Activity and People and Breakdowns and More and their headings are the settings section heading in capitals, while VoiceOver reads the normal words.
- Each of the thirteen real cards is one wide row with a small picture of its chart and its name and one line and a switch.
- The whole row is the button and a press toggles the card in place behind the panel.
- A card without figures in this period shows that line instead.
- The Actions panel keeps the same cards as marked rows with History and Reset layout.
- Hide also offers Undo in the message after the card leaves. That Undo shows only the hidden card while keeping any later layout move.

#### Keyboard and undo

- The grip holds each card's keyboard place. The rows, charts and tiles inside the card keep their own.
- Arrow keys on a focused grip move the card earlier or later. Return or Space opens its actions.
- Move earlier, Move later and Hide are VoiceOver actions and right-click actions too.
- Command Z and Shift Command Z undo and redo each move, hide, show and reset, while fields, charts and open panels keep their own keys.
- All hidden cards leave one message with another Cards action.
- A hidden section link returns to Overview instead of an anchor that no card carries.

#### Saved layout

- `InsightsCardLayout` stores only stable names.
- Reading drops unknown and double names and inserts missing cards at their standard place.
- A saved order from before keeps every card in its place, gains Who you meet with just before Dictation streaks and keeps Words per day hidden until it is added.
- A read never rewrites a damaged or older value. Only a choice by the person saves over it, so a damaged or older stored value never empties the page by accident.
- The saved order packs into one, two or three columns from the content width.
- Daily activity takes two of three columns and the wide cards take the whole row.
- A row that cannot be filled shares its width among its cards.

#### Save image and actions

- Save image renders a local aggregate PNG at 1200 by 630 with the range label, period totals, streaks and aggregate breakdowns, ranking meeting types anonymously with no template names and no transcript, person name, meeting title or email address.
- It opens a save panel and writes the file locally.
- Copy image puts the same picture on the clipboard.
- Save image stands as the primary button of the page bar.
- Copy summary stands on the page bar and on Command-C. Copy image is on Shift-Command-C in Actions.
- Actions opens `TranscriberActionPanel`.
- No line at the foot of the page repeats the header bar's "All stats stay on this Mac."

#### Layout

- The page keeps a fluid side gutter from 16 to 24 points, 16 up to a page of 400 points and 24 from 600, with 12 point card insets and one centred column no wider than the wide page width.
- Cards side by side share the height of the taller one.
- Under a page of 900 points the cards stand in one column. From 900 points two columns stand. Three columns stand from a content width of 1112 points, at most three at every width to 5120.
- The page bar stands on the same edges as the cards.
- Breakpoints compare in points at actual size, so the same window holds fewer columns at 150 and 200 percent. Every text, glyph and gap follows the window zoom once.
- Below 900 points of page width, which a 1225 point window reaches at 150 percent zoom, the page adapts to the narrow layout: the four compact totals with weekly sparklines sit in two rows of two, Daily activity, Who you meet with and Dictation streaks stack full width and the app and model cards stack below them.
- The model card keeps its meters from 480 points of page width.
- A visible scroll bar sits inside the right gutter. The loading shapes take the loaded cards' heights, so nothing moves when the figures arrive.
- Below 420 points of page width, which the 520 point window reaches at 150 percent zoom, the header bar drops Ask and then the Actions key caps, the page bar controls take their own line, the app rows drop their meters and the meeting type legend moves under its donut.

#### Chart footer and stacked figures

- The chart footer names its peak by what a bar holds: Busiest day, Busiest week with its range, or Busiest month. It gives the date or range in numbers and counts the days with the shown measure.
- Stacked, the Typing suggestions figures stand on the columns of the All time strip.

### Limits

- The header bar has no breadcrumb and no page glyph. The old hero and side list are gone.
- With no meeting in the period the story reads "No meetings in this period." and draws no chart.
- With no participant the Who you meet with card says "No people in these meetings yet." with Open People.
- A period with no meetings shows No completed meetings.
- With no history at all the page keeps the page bar with its actions disabled and shows "No activity yet" with Open Dictations, while Start meeting stays in the sidebar and the Achievements card waits for the first capture.
- Save image and Copy summary stay disabled until the period has data.
- A failed first load keeps the page bar and Refresh in Actions, says "Couldn't load your activity" and offers Try again for the same period. A failed refresh keeps the last figures.
- Sessions without a recorded model are not ranked. One sentence under the rows counts them.
- A period without dictations draws no model card.
- The named rows are display-only and carry no button action for VoiceOver.
- The grip takes no press at rest. No saved or copied image draws it.
- No name of a person or folder reaches Save image, Copy image, Copy summary, a log or the saved card order, because the ranking figures stay outside the snapshot every export reads.
- The sheet and the system share picker are gone.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/insights-view.swift` | Code | line 797: InsightsView declares the screen, its page logic, header, page bar, story, totals, charts, streaks, breakdowns, words and first-dictation state |
| `native/sources/native-app/insights-layout.swift` | Code | line 78: InsightsCardLayout owns the order, hidden names and pure packing, line 228: InsightsLayoutStore persists names only, and line 261: InsightsLayoutSession records Undo and Redo |
| `native/sources/native-app/insights-ranking.swift` | Code | line 97: InsightsStory builds the headline, line and week buckets, and line 228: InsightsRanking builds the ranking rows, talk time, tasks and details |
| `native/sources/native-app/insights-ranking-view.swift` | Code | line 175: InsightsRankingView draws the ranking card page with its list and details |
| `native/sources/native-app/insights-card-editing.swift` | Code | line 480: InsightsCardFlowLayout keeps card identity through a reorder, and line 596: InsightsEditableCard draws the grip, Hide, drag and drop controls |
| `native/sources/native-app/design-system/atoms/drag-hand-cursor.swift` | Code | line 31: DragHandCursorOwner coalesces pointer states and clears them, and line 210: TranscriberDragHandCursorModifier tracks hover without redrawing the cards |
| `native/sources/native-app/insights-share-view.swift` | Code | line 89: InsightsShareRenderer draws the local aggregate PNG and the file writer saves it |
| `native/sources/native-app/controller.swift` | Code | `insightsSnapshot` loads the data off the main actor and `closeInsights` returns to the origin tab |
| `native/sources/transcriber-core/dictation-store.swift` | Code | line 3428: insightsSnapshot builds the totals, meeting type usage, first dictation and word rankings, and insightsRankingSource reads the ranking meetings off the record cache |
| `native/sources/transcriber-core/storage-models.swift` | Code | line 1058: InsightsSnapshot, `InsightsTotals`, `InsightsFirstDictation`, `InsightsRange` and the ranking source types define the snapshot |
| `native/sources/native-app/dashboard-root-view.swift` | Code | line 1066: InsightsView renders the screen for the Insights tab and wires the Ask and Open Dictations routes |
| `native/sources/native-app/insights-snapshot-loader.swift` | Code | `InsightsSnapshotLoader.figures(range:now:calendar:)` answers with the saved figures of the last visit at once and streams newer ones behind them, driving the "Updating figures" header detail, wired in the loadFigures closure of dashboard-root-view.swift |
| `native/sources/native-app/design-system/molecules/stat-strip.swift` | Code | line 67: TranscriberStatStrip draws the period cells and the inline All time row |
| `native/sources/native-app/design-system/organisms/bar-chart.swift` | Code | line 325: TranscriberBarChart and `TranscriberBarChartLogic` draw Daily activity |
| `native/sources/native-app/design-system/organisms/line-chart.swift` | Code | line 137: TranscriberLineChart and `TranscriberLineChartLogic` draw the story chart and the ranking hours |
| `native/sources/native-app/design-system/organisms/calendar-heatmap.swift` | Code | line 259: TranscriberCalendarHeatmap and `TranscriberCalendarHeatmapLogic` draw Dictation streaks and Words per day |
| `native/sources/native-app/sidebar-order.swift` | Code | The sidebar tab is labeled "Insights" |
| `native/sources/native-app/design-system/molecules/stats-line.swift` | Code | `TranscriberStatsLine` figures call `onSelect` to open a section |
| `native/tests/transcriber-tests/insights-tests.swift` | Test | Checks snapshot ranges, saved dictation sessions, meeting types, first dictation, heatmap paging and share rendering |
| `native/tests/transcriber-tests/insights-bklit-chart-tests.swift` | Test | Checks the header, period controls, totals, chart stagger and ticks, heatmap levels, reduced motion, range morph, session agreement, meeting types, first dictation, narrow totals and save image privacy |
| `native/tests/transcriber-tests/insights-layout-tests.swift` | Test | Checks that the header bar and cards keep their places from loading to loaded beside a scroll bar, down to the 520 point window, that the story and Daily activity take their lowest allowed heights and that the drawing names stand whole in the ranking list |
| `native/tests/transcriber-tests/insights-card-layout-tests.swift` | Test | Checks order, packing, damaged and older stores, a saved order from before, isolated preferences, history, page controls, keyboard and VoiceOver actions, and the card run counter |
| `native/tests/transcriber-tests/insights-ranking-tests.swift` | Test | Checks the story sentences and week buckets, the ranking rows, talk time, tasks and streak colours, the store readings and that no name reaches an export or the card order |
| `native/tests/transcriber-tests/insights-state-shots.swift` | Code | Draws the card controls under the pointer, the Cards menu, a drag, two hidden cards, all hidden and one narrow column at 100 and 150 percent |
| `native/tests/transcriber-tests/drag-hand-cursor-tests.swift` | Test | Checks open, closed and arrow states, cleanup and the separate grip and heading sources |

Origin: fork-changed (insights-editable-cards)

### Related

- [Share insights](#share-insights) - Saves the aggregate snapshot as a local PNG
- [Insights word analysis](features--search-and-insights-search.md#insights-word-analysis) - Builds the words in the word chip rows

---

## Share insights

Use Save image to render your current Insights snapshot as a fixed-size local aggregate PNG file on this Mac, or to copy that picture to the clipboard.

### How it works

- A person opens it with the Save image primary button in the Insights page bar.
- `InsightsShareRenderer` draws the card with `ImageRenderer` at 1200 by 630 points, the value of its `size` constant, in fixed points independent of the window zoom.
- `InsightsShareContent.make` builds the card text from the snapshot's range label, period totals, streaks and aggregate app names.
- Meeting types rank as numbered anonymous rows because template names are user-edited free text that may hold a person's name.
- The card shows the range label, the four period totals, the current and all-time streaks and the aggregate breakdowns: the top aggregate apps and anonymous meeting type ranks.
- The app name sits in a pill at the top right of the card header.
- The footer reads "Private by design. Made on this Mac." with the repository link.
- Save image renders the PNG, opens `NSSavePanel` for a PNG file and writes it with `InsightsShareFileWriter`.
- The saved image is written through a local save panel. No sheet opens.
- A saved file shows a Saved image toast in the action bar.
- Copy image in the action panel and on Shift-Command-C renders the same PNG card and writes it to the pasteboard.
- The toast reads Copied image.

### Limits

- The PNG holds no transcript, person name, template name, meeting title or email address.
- A failed write shows "The image couldn’t be saved".
- A failed copy shows "The image couldn’t be copied".
- Both stay disabled until the period has something to draw.
- Insights has no share sheet, cloud, account, sharing or sync flow.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/insights-share-view.swift` | Code | line 89: InsightsShareRenderer draws the aggregate PNG, with InsightsShareContent and the PNG file writer |
| `native/sources/native-app/insights-view.swift` | Code | line 2549: InsightsShareRenderer renders and saves the aggregate PNG through the Save image button |
| `native/sources/transcriber-core/storage-models.swift` | Code | line 1058: InsightsSnapshot supplies the aggregate numbers |
| `native/tests/transcriber-tests/insights-bklit-chart-tests.swift` | Test | `saveImageExcludesPrivateContent` proves the PNG excludes transcript, person name, meeting title and email address and that the share picker is gone |
| `native/tests/transcriber-tests/insights-tests.swift` | Test | Checks the card renders at a fixed size and a write failure returns a message |

Origin: upstream

### Related

- [Insights](#insights) - Shows the figures on the save image card
- [Achievements](#achievements) - Offers social sharing for a word milestone

---

## Achievements

Use Achievements to see the badges your library milestones earned and what the next tier asks.

### How it works

#### Tracks and tiers

- Achievements turn library milestones into tiered badges on eight tracks: meetings captured, hours transcribed, words dictated, notes written, people met, dictionary terms, templates used and day streak.
- Each track has six tiers with a count, a title and the date it was unlocked.
- `AchievementTrack` holds the tier goals.
- The first meeting tier stays at 25 and the first word tier at 1,000, the old contribution milestones.
- `achievementTotals` in the store reads whole hours recorded, meetings with written notes, distinct templates and distinct people met from completed meetings.
- `refreshHistoryStats` adds the word total, the meeting total, the longest streak and the dictionary term count.

#### The celebration card

- When a refresh of the history totals crosses a new tier, the dashboard shows one celebration card for the highest new tier.
- The card carries the badge, the tier title, what the next tier asks, a progress bar, the tier steps, the GitHub star and coffee asks the user has not given yet, Later and View in Insights.
- Insights lists every track in its Achievements section. A tile opens the same card as a detail with Share image.

#### The ledger

- `AchievementLedger` keeps the unlock dates in `AppConfig` under `achievement_ledger`.
- Its first complete scan seeds every tier the library already reached without a celebration, so a long-time user never sees a burst of old milestones.
- A later scan that crosses several tiers celebrates only the highest one. The earlier track in order breaks a tie.
- A date stays after a deletion lowers a count.
- The ledger also stores which track still waits for its celebration, so a tier reached while no window is open, or just before the app quits, is celebrated on a later launch until the user answers the card.
- `refreshAchievements` shows at most one celebration per launch. Further unlocks in that launch wait in Insights.
- A gallery tile of an earned tier shows its date and how close the next tier is, or Every tier when none is left.
- A measure Insights also totals has the colour of its total.

#### Support asks

- The star and coffee asks open the fork repository and the maintainer's coffee page.
- A click is stored in `contributionGitHubStarClicked` or `contributionBuyMeCoffeeClicked`. The cards stop showing that ask.
- The Spread the word group of the About page, shown once the library has at least 1,000 dictated words, keeps its Post on X and LinkedIn text from `ContributionSocialShare`.

### Limits

- Share image on the detail card waits, with its reason, until the period has something to draw.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-core/achievements.swift` | Code | line 11: AchievementTrack declares the tracks, tiers, ledger and backfill |
| `native/sources/native-app/design-system/organisms/achievement-card.swift` | Code | The badge, the celebration and detail card and the Insights gallery |
| `native/sources/native-app/controller.swift` | Code | `refreshAchievements` records unlocks and offers one celebration per launch |
| `native/sources/native-app/dashboard-root-view.swift` | Code | Shows the celebration card |
| `native/sources/native-app/insights-view.swift` | Code | Places the Achievements section and the detail card |
| `native/sources/transcriber-core/dictation-store.swift` | Code | `achievementTotals` reads the meeting based tracks |
| `native/sources/native-app/contribution-milestone-prompt.swift` | Code | line 9: ContributionMilestoneAction keeps the support links. Line 30: ContributionSocialShare keeps the word-milestone share text and URLs |
| `native/sources/native-app/models.swift` | Code | `AppConfig` stores the ledger and the clicked flags |
| `native/tests/transcriber-tests/achievement-tests.swift` | Test | Checks tier math, silent backfill, one celebration per unlock, a celebration no one saw, kept dates, the config round trip and the gallery render |
| `native/tests/transcriber-tests/contribution-milestone-tests.swift` | Test | Checks the share text and the completed word milestone |

Origin: fork-changed (insights-achievements)

### Related

- [Insights](#insights) - Shows the Achievements section
- [Share insights](#share-insights) - Saves the image the detail card shares
