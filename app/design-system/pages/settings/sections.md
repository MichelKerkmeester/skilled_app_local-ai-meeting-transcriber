# Section panes and groups

The question this guide answers: what each Settings section holds and how its pane is laid out.

## In short

- The page has eleven sections in one fixed order.
- A section opens with its name in a page bar over a hairline.
- Each pane draws flat groups in a 784 point form column.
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
| Experimental | Computer Use rows under its switch |
| About | About and its support and license groups |

## Pane form

### Rows and columns

- Each group shows a heading in gray capitals in the row name style, 20 points in from the column edge.
- The view draws the capitals. Copy, search and VoiceOver keep the normal words.
- Rows stand flat with a hairline between them and a hairline under the group. Hairlines stand 10 points in.
- More space stands over a heading than under it, 32 points over and 8 under.
- Form rows are 46 points high, or 60 with a description. Labels read 14 points semibold at the left.
- Text under a group that is not a row stands on the same left edge as the row names.
- Menus, fields and compound controls take a 275 point trailing column.
- Compact switches keep their intrinsic width. Text fields keep the 275 point column.

### Widths and dependencies

- Below 540 points of form width, bounded controls stack under their labels, and a path input under its words.
- A path input fills the room right of its words instead, at the column spacing.
- One group's menus share a width fitted to the longest name, between 160 and 240 points.
- A longer menu name cuts in the middle and stands whole on hover. A long path does the same in its field.
- A dependent row stands 24 points in under its switch and stays visible while off.
- Its name says which switch it depends on.
- A status line under a menu ends on the control's right edge, with the word then its button.
- A warning stands in the page's fixed head above the scrolling form.

## Reading and loading

- Avoid repeated headings in subtitles. Keep short explanations of consequences, privacy and prerequisites.
- Optional setup instructions use a disclosure. Never shrink body or helper sizes to hide overflow.
- A search hit opens the same control as its pane, with matched words tinted.
- Until the model scan lands, a pane keeps its title and draws its skeleton instead of groups.
- Each of the first two groups has a 10 point heading bar at `cornerSmall` over 44 point rows. A hairline stands between rows and under the group, with one mixed bar each row.
- The blocks keep a row's space above and below, so rows land without a jump.
- VoiceOver hears `Loading settings`, never the bars. Navigation and search stay usable.
- Past a 1920 point window the list and page stand centred as one group.

## Progressive settings detail

- In App Formatting, suggestion and app names use the row name style.
- Usage uses caption text. Each suggestion has a small accessible dismiss action beside Customize.
- Dismissal persists locally and Add App still selects any app.

## Related

- [Settings](../settings/README.md)
- [Section navigation](./navigation.md)
- [Search results](./search.md)
