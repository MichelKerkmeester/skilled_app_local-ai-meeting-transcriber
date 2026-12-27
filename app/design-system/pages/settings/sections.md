# Section panes and groups

The question this guide answers: what each Settings section holds and how its pane is laid out.

## In short

- The page has eleven sections in one fixed order.
- A section opens with its name in a page bar over a hairline.
- Each pane draws grouped cards in a 784 point form column.
- A pane shows a loading skeleton until the first model scan lands.

## Sections

| Section | Groups |
|---|---|
| General | When the app starts, Sync and storage |
| Meetings | Recording, Before a meeting, During a meeting, After a meeting, Summaries |
| Dictation | Speech recognition, Mistral, While you speak, When you stop |
| Models | The Models list with its own search and category chip |
| Shortcuts | The Shortcuts table and its Options |
| Notifications | When a meeting starts |
| Calendar | Upcoming meetings, Your calendars |
| Privacy | Permissions, Your history |
| Appearance | Recording indicator, Menu bar and sounds, Themes |
| Experimental | Computer Use, Quill and Cotypist rows under switches |
| About | About and its support and license groups |

## Pane form

### Rows and columns

- Each group shows a pane title heading in primary ink on the card edge.
- One raised card holds its rows with a hairline between them.
- Form rows are 46 points high, or 60 with a description. Labels read 14 points at the left.
- Menus, fields and compound controls take a 275 point trailing column.
- Compact switches keep their intrinsic width. Text fields keep the 275 point column.

### Widths and dependencies

- Below 540 points of form width, bounded controls stack under their labels.
- One card's menus share a width fitted to the longest name, between 160 and 240 points.
- A longer menu name cuts in the middle and stands whole on hover.
- A dependent row stands 24 points in under its switch and stays visible while off.
- Its name says which switch it depends on.
- A status line under a menu ends on the control's right edge, with the word then its button.
- A warning stands in the page's fixed head above the scrolling form.

## Reading and loading

- Avoid repeated headings in subtitles. Keep short explanations of consequences, privacy and prerequisites.
- Optional setup instructions use a disclosure. Never shrink body or helper sizes to hide overflow.
- A search hit opens the same control as its pane, with matched words tinted.
- Until the model scan lands, a pane keeps its title and draws its skeleton instead of groups.
- The skeleton shows the first two groups. Each has a 10 point heading bar at `cornerSmall` over a card of 44 point rows with one mixed bar each.
- The blocks use the form in cards' own insets, so rows land without a jump.
- VoiceOver hears `Loading settings`, never the bars. Navigation and search stay usable.
- Past a 1920 point window the list and page stand centred as one group.

## Progressive settings detail

- In App Formatting, suggestion names use sentence-case callout text and app names body text.
- Usage uses caption text. Each suggestion has a small accessible dismiss action beside Customize.
- Dismissal persists locally and Add App still selects any app.

## Related

- [Settings](../settings/README.md)
- [Section navigation](./navigation.md)
- [Search results](./search.md)
