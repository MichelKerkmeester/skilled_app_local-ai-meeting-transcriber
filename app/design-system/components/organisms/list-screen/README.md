<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/organisms/list-screen.md -->
# List screen

The shell of a keyboard list screen: a search bar slot, the list content and an optional footer.

![List screen gallery](list-screen.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Single part |
| Swift type | `TranscriberListScreen` |
| Code | [`list-screen.swift`](list-screen.swift) |
| Follows | Raycast's List screen composition |

## When to use it

### Use it for

- Any keyboard list screen.
- A screen that puts `TranscriberListRow`, `TranscriberSearchBar`, `TranscriberEmptyState` and `TranscriberActionBar` in its slots.

### Use something else

- A scrolling form or a page of cards: `TranscriberPageScroll` in `page-layout.swift`.
- A header pinned above a scrolling page: `transcriberPinnedPageColumn` with the same two numbers.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| `search` | The search bar or a header the caller supplies | No |
| `content` | The stats line, list, table or empty state | No |
| `footer` | The caller's footer, when one stands | Yes |

- An empty view may fill any slot, including `EmptyView`.
- The shell stacks the slots in a zero-spacing vertical stack.
- It fills the parent area and paints the page background.
- Screen bands such as Today, the stats line and the player stay inside `content` or above the shell.
- Meetings supplies its own header inside the search slot.

## States

- Rest only. Focus, selection and hover belong to the search bar, rows and actions inside the slots.

## Keyboard and VoiceOver

### Keyboard

- No widget pattern. The shell takes no keys itself.

### VoiceOver

- It reads the child order: search first, then content, then footer.
- The search field keeps the first focus through its own focus binding.
- The shell adds no traits and no focus ring.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `search` | `() -> Search` | - | The search field the caller supplies. |
| `content` | `() -> Content` | - | The content the caller supplies. |
| `footer` | `() -> Footer` | - | The footer the caller supplies, when one stands. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Dictations screen: `dictations-view.swift`
- Folders screen: `folders-page.swift`
- Meetings screen: `meetings-view.swift`
- People screen: `people-view.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Do not rebuild the search row, background and fill in a screen body.
- `TranscriberPageScroll` and `transcriberPinnedPageColumn` keep the room of an always visible scroll bar, so a short and a long page share their edges.
