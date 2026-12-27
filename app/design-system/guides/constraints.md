# Constraints

The source of truth, the rules that bound the design and the activity pages.

## In short

- The native implementation owns behaviour and token values.
- Browser specimens illustrate the design but cannot certify it.
- Read every length, colour and text role from the theme.
- The manifest is the one list of shared components.
- Activity is a scope of Meetings, and Dictations is its own page.

## Source of truth

- The native implementation owns behaviour and token values.
- Browser specimens illustrate the design and cannot substitute for AppKit or SwiftUI rendering checks.
- One CSS pixel represents one layout point in the examples, not one physical Retina pixel.

| Pattern | Native source under native/sources/native-app/ |
|---|---|
| Adaptive colours, typography, spacing and reading width | `design-system/tokens/theme.swift`, `design-system/tokens/palette.swift` |
| Main window zoom steps, rem scale, exempt surfaces and zoomed window minimum | `zoom.swift`, `design-system/tokens/theme.swift` |
| Accent-derived foreground roles and contrast math | `accent-palette.swift` |
| Shared button feedback, resting depth, motion policy and gesture-row activation | `control-styles.swift` |
| Sidebar width, compact layout and global tint | `dashboard-root-view.swift`, `design-system/organisms/sidebar-view.swift` |
| Header statistics as one line of gray accessories that open Insights | `activity-list-layout.swift` |
| Prominent labelled Insights Share action and adaptive range controls | `insights-view.swift` |
| History rows of one line, with details under a row on Command-Y | `activity-list-components.swift`, `dictation-row-view.swift`, `dictations-view.swift` |
| Keyboard list rows, action bar, action panel and key caps | `list-components.swift`, `list-keyboard.swift`, `meetings-view.swift`, `meeting-detail-chrome.swift`, `activity-list-layout.swift` |
| Notes and transcript reading columns | `meeting-notes-view.swift`, `meeting-detail-view.swift` |
| Accent swatches, account and maintenance actions | `settings-options.swift`, `settings-view.swift` |
| Centred indicator choice captions | `design-system/organisms/recording-indicator-picker.swift` |
| Single-line notch, aligned expansion and compact computer-use tool responses | `notch-indicator-controller.swift` |
| Image-only notification close button | `notification-dismiss-button.swift` |
| Provider marks, sharing and sync invitation | `models-view.swift`, `about-view.swift`, `iphone-bridge-card.swift` |

- When you change one of these patterns, update its specimen and token descriptions in the same change.
- Reuse existing provider assets rather than exporting replacement logos.
- An old config may hold `recording_color_hex`. It loads with no effect on the theme and is dropped on the next save.
- Accent labels and tinted actions use the shared 6:1 `accentText` role, never a raw colour on a neutral surface.

## Current constraints

- The activity feed header keeps its figures, filters, Privacy control and date menu on one row.
- In a very narrow pane, Privacy drops to its glyph and the header takes two rows. It never pushes the page wider.
- The notch's 78 point right wing leaves 32 points more space than the earlier 110 point wing.
- It does not discover the macOS microphone indicator's bounds.
- Validate other display scales and crowded menu bars before claiming universal clearance.
- The close mark is an image-only Phosphor `x` glyph at 14 points centered in a 22 point circular button.
- Its native rendering is verified at 1× and 2×. Browser text glyphs are not an equivalent implementation.
- Real UI verification must include narrow windows, Dark, keyboard focus and selected and hover states.

## Component manifest and entries

- [components.json](../components.json) is the one list of shared components.
- Each entry names the component as a designer would, its tier, its Swift type and file and its variant axes.
- It also names the slots and parts, the behaviour model and the component page and HTML entry.
- Read the manifest before building a view.
- Reuse a listed component, and add a new shared one to the manifest with its entry.

### Tiers

- A component is one of two tiers.
- Tier 1 is a single configurable component whose enums are its variants, such as Button and Badge.
- Tier 2 is a collection or an overlay. It has a tested behaviour model and a data-driven Root with named slots, such as Action panel and Editable table.
- An axis's values are the Figma variant property values.
- Its property name is the Swift parameter name, and a slot name is the Figma layer name.

### Checks

- `DesignSystemManifestTests` checks the manifest against the code and these docs.
- Parity checks that each Swift type, part and model exists and that each axis lists exactly its enum's cases.
- It also checks that each component page and HTML anchor resolves.
- The unlisted check finds a shared `Transcriber` view that the manifest does not name.
- Both checks are enforced, so a new shared view, a missing entry or a drifted axis fails the gate.
- Each component page stands beside its Swift file and is listed on the [front page](../README.md).
- A changed component changes its page in the same commit, with a changelog entry.

## Timeline presentation

- The Timeline is not a separate page. A stored Timeline destination opens Meetings, where activity is a scope of the Meetings page.
- The activity feed is `ActivityFeedView` in [activity-feed-view.swift](../../native/sources/native-app/activity-feed-view.swift).
- Its scopes are All activity, Dictations, Cotypist and Quill, beside Meetings.
- The Dictations page is its own destination and draws `DictationsView` in [dictations-view.swift](../../native/sources/native-app/dictations-view.swift).

### Activity feed header

- The search bar reads "Search activity…" and carries the Meetings scope chip and the match count.
- The scope chip keeps the accessible name "Meetings scope".
- The header line shows day streak, words dictated, average words per minute and meetings.
- A press on a figure opens its Insights section.
- The right side holds the origin picker when shown and the target app filter when apps exist. The Privacy control and the date menu follow.
- When the pane is too narrow for one row, Privacy drops to its glyph only and the header takes two rows.
- The open Privacy explanation lies on top.
- When privacy is on, `TranscriberPrivacyNote` stands under the header.

### Activity feed list

- Day headings group entries as Today, Yesterday or a weekday and date.
- A row is a keyboard list row with its kind glyph and trailing match count, time and length columns.
- Return copies a dictation's text or opens a meeting.
- The action bar above the search carries the selected row's primary action on Return, Paste on Command-Return, Ask and Actions.
- Paste names the app that was in front, or reads "Paste to front app" when none is known.
- The selected row's actions open in the Action panel on Command-K.
- Insights stands as a Capture sidebar row, Command-6 in the default sidebar order.
- Sidebar shortcuts count rows from top to bottom, and Calendar keeps Command-8.

### Dictations page

- Dictations has its own sidebar destination.
- The search bar reads "Search dictations…".
- Its chips hold the app filter "All apps", the date range and the origin picker when shown. Record voice note shows when voice notes apply.
- Failed dictations stand in a block above the list.
- Day headings are prominent and show day figures such as "5 dictations · 86 words".
- A press on the day figures opens word activity in Insights.
- Neither page shows an inline iCloud card. The bar shows one notice at most: failed sync, then formatting, then the iPhone sync card.
- Closing either invitation is saved, and sync setup, status and recovery stay in Settings under General.

### Dictation entries

- A dictation entry is one grid of time, app, text, words, Play and Copy columns.
- The time column is 46 points, the app column 80 points and the text column wraps up to 512 points.
- The Play and Copy columns are 72 points each, so both stand at one x on every entry.
- Under the app name, tags name a computer-use status, a sync origin and a non-plain kind.
- A hairline separates entries.
- The chosen entry wears the selection plate and carries Improve and Into a note under its text.
- A suggestion card under the chosen entry takes at most 560 points.

### Floating surface references

- Alerts and floating notices follow [Untitled UI Alerts](https://www.untitledui.com/react/components/alerts) and [Radix Alert Dialog](https://www.radix-ui.com/primitives/docs/components/alert-dialog).
- Capture and indicator toggles follow [Untitled UI Toggles](https://www.untitledui.com/react/components/toggles), [React Aria ToggleButtonGroup](https://react-spectrum.adobe.com/react-aria/ToggleButtonGroup.html) and [Ark UI Segment Group](https://ark-ui.com/react/docs/components/segment-group).
- The meeting overlay follows [Untitled UI Modals](https://www.untitledui.com/react/components/modals) and [React Aria Dialog](https://react-spectrum.adobe.com/react-aria/Dialog.html).
- Actions follow [Untitled UI Buttons](https://www.untitledui.com/react/components/buttons), [shadcn/ui Button](https://ui.shadcn.com/docs/components/button) and [Untitled UI Tabs](https://www.untitledui.com/react/components/tabs).

## Related

- [Visual language](visual-language.md)
- [Controls](controls.md)
- [Front page](../README.md)
- [Design token tables](../DESIGN.md)
