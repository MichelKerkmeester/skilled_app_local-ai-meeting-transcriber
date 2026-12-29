# Search highlight

The one search highlight of the app. It marks every query match with one ink, weight and background.

![Search highlight gallery](search-highlight.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberSearchHighlight` |
| Code | [`search-highlight.swift`](../../../../native/sources/native-app/design-system/molecules/search-highlight.swift) |
| Based on | No Untitled UI part, Raycast search result tint |
| Made for this app | Neutral tint that shows in rows, transcripts and notes alike. |

## When to use it

### Use it for

- Every search result: titles, subtitles, excerpts, notes, answers, blocks, transcript find, chat find, settings and shortcuts search and activity matches.
- Match counts through `TranscriberMatchCount`: `1 match`, `N matches` and `No matches`.

### Use something else

- Selection plates, citation highlights and playback line tints. These are separate states and never use this component.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| `text` | Plain text or existing attributed content | No |

- A match draws `textPrimary` at medium weight on the `searchHighlight` background.
- `TranscriberSearchHighlightLogic` extracts terms, merges ranges and builds the attributed string.
- `TranscriberSearchHighlight` draws the styled text.

## States

| State | What changes |
|---|---|
| Query active | Matches take the highlight treatment |
| Query cleared or no match | No highlight shows |

- No interactive state and no motion.

## Behaviour

### Matching

- A query yields its words of one or more letters or digits, lowercased, without duplicates, longest first.
- A term marks every place it stands, also inside a longer word.
- A joined word such as `follow-up` matches whole and across hyphen or apostrophe variants.
- A one-letter part of a joined word, the `s` of `team's`, counts only inside that whole word.
- Overlapping, touching or joiner-separated matches merge into one tinted run.
- `wholeWords` keeps only matches that are whole words, so marks and counts agree.
- Explicit term lists and explicit ranges mark the same ranges.

### Font

- The component inherits the caller's text size and role.
- Passing `font` draws the whole line in that font and its matches at medium weight.

## Keyboard and VoiceOver

### Keyboard

- None. Static text takes no focus and no key.

### VoiceOver

- VoiceOver reads the text as it would without the highlight.
- The match count is announced separately by `TranscriberMatchCount` through the search bar's settled count.
- Meaning never rests on the tint alone because the query stays in the field.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `text` | `String` | - | The words the part shows or edits. |
| `terms` | `[String]` | - | The words to find and highlight. |
| `font` | `Font?` | `nil` | The line's own font. The unmarked words need it too, or they would inherit another size than the matches and one line would mix two. Nil leaves the whole line to the caller. |
| `background` | `Color` | `TranscriberTheme.searchHighlight` | The highlight colour behind the matched words. |
| `explicitRanges` | `[Range<String.Index>]` | - | The ranges to highlight, when the caller names them. |
| `attributed` | `AttributedString` | - | The attributed words with their highlights. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `searchHighlight` | `#E6E6E6 at 0.21` | The tint behind a search match in result text. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Meeting chat screen: `meeting-chat-view.swift`
- Settings screen: `settings-page.swift`
- Shortcuts screen: `shortcuts-view.swift`

### Other files

- Global search panel file: `global-search-panel.swift`
- Models list layout file: `models-list-layout.swift`
- Settings section list file: `settings-section-list.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Never add a private tint helper, a private highlight function or a second background colour.
