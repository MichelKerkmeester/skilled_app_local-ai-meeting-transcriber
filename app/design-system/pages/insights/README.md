# Insights

Insights tells the story of your meeting and dictation activity for a period.

![Insights](./screenshots/21b-insights-board-wide.png)

| Fact | Value |
|---|---|
| Opens from | Sidebar, Command-6 |
| Main code | [`insights-view.swift`](../../../native/sources/native-app/insights-view.swift) |
| Words | [`insights-copy.swift`](../../../native/sources/native-app/insights-copy.swift) |

## What you can do

- Choose 7 days, 30 days, 90 days, 12 months or All time.
- Read the story line and its chart, and fold the story.
- Switch Daily activity between Dictated and Meetings.
- Pin a day on the bar chart and clear the pin.
- Open Who you meet with by People, Folders or Templates.
- Expand Other apps, models or types.
- Open an achievement, copy the summary or save an image.
- Rearrange, hide, show or reset cards.

## Layout

| Area | Holds | Built from |
|---|---|---|
| Action bar | All stats stay on this Mac, undo and redo, Ask and Actions | [Action bar](../../components/organisms/action-bar/README.md) |
| Page bar | Overview, date range, period menu, Copy summary, Cards and Save image | [Page bar](../../components/molecules/page-bar/README.md) |
| Story card | Headline, detail and a week line chart with Fold | [Line chart](../../components/organisms/line-chart/README.md) |
| Period totals | Words dictated, Meeting words, Meetings and Dictation pace | [Stats line](../../components/molecules/stats-line/README.md) |
| Daily activity | Bar chart with Dictated and Meetings switch and day footer | [Bar chart](../../components/organisms/bar-chart/README.md) |
| Who you meet with | Top people with talk time and the ranking page | [Card](../../components/organisms/card/README.md) |
| Streaks card | Current and all-time best with a calendar heatmap | [Calendar heatmap](../../components/organisms/calendar-heatmap/README.md) |
| Breakdowns | Dictations by app and model, Meetings by type and typing suggestions | [Donut chart](../../components/organisms/donut-chart/README.md) |
| Achievements | Eight track tiles and an unlock count | [Achievement gallery](../../components/organisms/achievement-gallery/README.md) |
| More sections | Most-used words, All time and Curiosities | [Card](../../components/organisms/card/README.md) |

## Window width

| Width | What changes |
|---|---|
| Under 900 points | One column, totals in two by two and cards stack. |
| From 900 points | Two columns, and three from 1112 points of content. |
| Under 480 points of page width | Ranked rows keep their meters and the name truncates, and the donut stacks above its legend. |
| A type name too long for its card | The ring narrows, or the legend goes under it, before the name is cut. |
| Under 420 points of detail width | The Cards button loses its title and the page bar wraps. |
| Under 760 points | A ranking list and detail show one at a time with Back. |
| When achievement tiles do not fit | Four columns wrap to two and then one. |

## States

| State | What shows | Picture |
|---|---|---|
| First use | No activity yet with Open Dictations and disabled export. | [View](./screenshots/21i-insights-first-use.png) |
| Loading | A skeleton under the usable page bar. | [View](./screenshots/21m-insights-loading.png) |
| First read error | Couldn't load your activity with Try again. | [View](./screenshots/21n-insights-error.png) |
| Quiet range | No activity in these days with Show all time. | [View](./screenshots/21j-insights-quiet.png) |
| First dictation | Your first dictation is in Notes with one bar. | [View](./screenshots/21d-insights-board-first-dictation.png) |
| Pinned day | Pinned tooltip, other bars dim and Clear selection. | [View](./screenshots/21o-insights-selected.png) |
| Period menu | Radio list of five periods with the current one checked. | [View](./screenshots/21l-insights-range.png) |
| Cards panel | The panel over the page with the count, the history actions, the close cross, the search and the card groups with their switches. | [View](./screenshots/insights-cards-panel.png) |
| No cards | All cards are hidden with a Cards button, centred in the free height under the overview. | - |
| Narrow | Compact totals and stacked cards in one column. | [View](./screenshots/21e-insights-board-narrow.png) |

## Rules

### Period and sessions

- A saved non-deleted dictation counts as one session in the chosen range.
- Computer-use records are excluded from session rankings.
- The overview, app breakdown and model rankings use the same session count.
- Meetings count separately and record their own minutes.
- App rankings group by bundle ID and fall back to app name.
- Model rankings group by backend, model and endpoint.
- Rankings sort by session count, then word count.
- A synced session with no model attribution counts as not recorded.

### Charts and cards

- Daily activity draws days for short ranges, weeks for a year and months for All time.
- The story unit is day for 7 days, week for 30 and 90 days and month beyond.
- The share card is fixed at 1200 by 630 and never follows zoom.
- The share card leaves out people, folders, templates and meeting titles.
- Cards move by drag or keyboard and the layout is remembered.
- The Cards button opens a panel from the right with a search, groups and a switch per card.
  The panel stands over the page, so a switch shows its card at once.
- Command-Z and Shift-Command-Z undo and redo layout moves.
- Only the grip holds the keyboard place of a card.

### Achievements

- Eight tracks are meetings, hours, words, notes, people, terms, templates and streak.
- Each track holds six tiers and dates persist after deletion.
- One celebration opens per launch and later unlocks wait in Insights.
- Share image is disabled until the period has activity.

## Keyboard and VoiceOver

### Keyboard

- `Command-6`: opens Insights.
- `Command-C`: copies the summary.
- `Shift-Command-C`: copies the image.
- `Command-J`: opens the Ask chat.
- `Command-K`: opens the action panel.
- `Left` and `Right`: move the focused bar in Daily activity.
- `Return` or `Space`: pins a day, or moves a card with arrows.
- `Command-Z` and `Shift-Command-Z`: undo and redo card layout.

### VoiceOver

- The loading area reads Loading your activity once.
- Each card is named with its title and offers Move earlier, Move later and Hide.
- A ranking row reads its place, name and time.
- A word chip reads its word and used count.

## Change this page

- Words: [`change-words.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-words.md)
- A picture: [`change-a-picture.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-a-picture.md)

## More about this page

- [Sessions and rankings](sessions.md)
