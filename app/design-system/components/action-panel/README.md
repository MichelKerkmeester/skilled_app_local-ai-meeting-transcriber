#### Action panel

The Command-K panel of every list screen: a searchable, grouped command list that draws on the Menu panel surface. Tier 2, a behaviour model plus a Root view with named slots. Follows Raycast's ActionPanel and React Aria's Menu collection model.

**Anatomy.** Parts in drawing order: optional back row, optional filter field, optional notice, sections with optional title and note, rows with mark, icon, title, badges, subtitle, value and trailing glyph, an empty message, an optional preview and an optional footer key hint. `TranscriberActionPanelOverlay` places the panel over the bottom trailing corner with a click-away layer.

**Variants and sizes.** `TranscriberActionPanelState` holds the open state, page stack, query and selection. `TranscriberActionSection` groups actions with a `plain`, `radio` or `checkbox` kind. `TranscriberAction` carries title, symbol, shortcut, role, enabled, children page, chosen mark, badges, search terms, alternate command, detail page and identifier. Width is `TranscriberListMetrics.actionPanelWidth` or the wider picker width. One row height and one panel radius from the design-system metrics.

**States.** Rest, hover, selected, pressed, focused, disabled and page. The selected row draws the selection plate, hover fills the row, disabled dims ink, a chosen radio or checkbox row shows its mark and a destructive row uses the destructive text role. Open and close follow the overlay and the trigger.

**Keyboard and accessibility.** The panel maps to the WAI-ARIA menu pattern through an AppKit menu accessibility tree. Arrows move and wrap, Option arrows jump by section, Home and End go to the ends, typing selects by prefix, Return runs, Command-Return runs the alternate, Right opens a page or detail, Left and Escape go back or close, Command-K closes. `TranscriberActionPanelLogic.checkedID(in:)` returns the row marked on (including the chosen flag), so an anchored choice menu seeds its initial keyboard focus from the checked row before the first enabled row and Return keeps the current choice. Search filters by title, terms and badges. VoiceOver reads the panel title, section labels, row title, value, shortcut and enabled state.

**Usage.**

- Use `TranscriberActionPanel` with `TranscriberActionSection` for the Command-K commands of a list screen.
- Use `TranscriberMenuButton` or `TranscriberMenuTrigger` for a pull-down that opens the same panel family.
- Use `TranscriberActionPanelOverlay` for the floating placement over a screen instead of a local wrapper.

Swift: `TranscriberActionPanel(pageTitle:sections:selectedID:query:onRun:)`, `TranscriberActionPanelOverlay(...)`, `TranscriberActionPanelState`, `TranscriberActionSection` and `TranscriberAction` in `design-system/organisms/transcriber-action-panel.swift`.

---

## Gallery

![Action panel gallery](../../../assets/screenshots/components/dark/action-panel.png)

## Source

- [`transcriber-action-panel.swift`](../../../transcriber-native/sources/transcriber-native-app/design-system/organisms/transcriber-action-panel.swift)
