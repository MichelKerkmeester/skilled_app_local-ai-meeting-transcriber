---
title: "Skilled Transcriber app: App shell, menus and dialogs"
description: "Feature catalog for the app shell category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "item context menu"
  - "anchored action panel"
  - "right click item actions"
  - "shift f10 actions"
  - "custom menu panel"
  - "custom dropdown"
  - "menu panel v2"
  - "custom date field"
  - "custom calendar"
  - "shared dialog"
  - "confirmation dialog"
  - "one dialog"
  - "alert card"
---

# Skilled Transcriber app: App shell, menus and dialogs

[All features](feature-catalog.md) · [Item context menu](#item-context-menu) · [Custom Menu panel](#custom-menu-panel) · [Shared dialog](#shared-dialog)

---

## Item context menu

Use this to act on one item without leaving its row. A right click, a Control-click or Shift-F10 opens the shared action panel as a floating panel anchored to that item with only its own actions, on every list row, Today card, chip, sidebar row, search result and template row that has item actions.

### How it works

#### The modifier and the registry

- `.transcriberItemContextMenu` attaches a background `TranscriberSecondaryClickRegion` that takes no hit test, so primary clicks, double clicks and drags still reach the row.
- The region registers its window frame and press closure with `TranscriberSecondaryClickRegistry`, which keeps one local event monitor per window for right clicks and Control-clicks.
- Later registrations are topmost. A press in no region is ignored. A press during a drag is ignored.
- The monitor is removed when the last region of a window is dismantled.

#### Placement, presenter and keys

- `TranscriberContextMenuHostBridge.present` builds a `TranscriberMenuPanelRequest` and presents it through `TranscriberMenuPanelHost`. The request stores the secondary click's `pointX` and the item anchor.
- The floating panel's top-left starts at the derived screen point whose x is that `pointX` and whose y comes from the item anchor's `minY`, not from the pointer's y.
- `TranscriberMenuPanelLayout.place` flips and clamps the panel inside the screen's visible frame with the 12-point context margin.
- `TranscriberContextMenuCoordinator` keeps one optional request and one `TranscriberActionPanelState`, so a second request replaces the first.
- The live host closes on an outside click, Escape, window resize, window resign or sheet presentation.
- The surface's `onClose` restores focus to its search field.
- Shift-F10 and the context-menu key map to the item menu command. The panel owns arrows, Return and Escape through its key monitor.
- The region exposes a Show actions accessibility action so VoiceOver reaches the same menu.
- The panel keeps the search field identifier `actionPanel.query` and searches, pages and runs every action the item already defines.
- The item title draws as the first group header in the anchored menu. Command-K draws the item title above its item group and the page name above the global group.

#### Surfaces

- Meetings rows, Today cards, the Activity and Dictations rows, People rows, Dictionary, Models, Shortcuts, the Chat index, history and composer skill rows, browser folder rows, sidebar tabs, the meeting page, transcript bubbles, the speaker chip, search results and template rows adopt the modifier with their existing item-action builders.

### Limits

- A disabled item or one with no actions registers no region.
- A right click on selectable text keeps the native text range menu.
- The live host installs no scroll-wheel monitor for this item-menu path.
- Insights and voice samples have no item actions. Insights uses page buttons. A voice sample plays from its person's row, whose menu deletes it.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/design-system/organisms/item-context-menu.swift` | Code | TranscriberContextMenuHostBridge.present derives the screen point and presents through the live floating host |
| `native/sources/native-app/design-system/organisms/menu-panel.swift` | Code | TranscriberMenuPanelLayout.place flips and clamps the floating panel inside the screen visible frame with the context margin |
| `native/sources/native-app/design-system/organisms/item-context-menu.swift` | Code | line 151: register keeps one visible region and its press closure for the window registry |
| `native/sources/native-app/design-system/organisms/item-context-menu.swift` | Code | line 209: trigger opens the item menu from its Show actions accessibility action |
| `native/sources/native-app/design-system/organisms/item-context-menu.swift` | Code | line 268: TranscriberSecondaryClickRegion reports a secondary click without taking hit tests |
| `native/sources/native-app/design-system/organisms/item-context-menu.swift` | Code | line 362: TranscriberContextMenuCoordinator holds one request and one TranscriberActionPanelState |
| `native/sources/native-app/design-system/organisms/item-context-menu.swift` | Code | line 621: TranscriberItemContextMenuPresenter draws the catcher and the anchored action panel |
| `native/sources/native-app/design-system/organisms/item-context-menu.swift` | Code | line 725: transcriberItemContextMenu attaches the anchored menu to an item view |
| `native/sources/native-app/design-system/molecules/list-row.swift` | Code | line 45: actionPanelWidth holds the panel width in TranscriberListMetrics |
| `native/sources/native-app/design-system/organisms/action-panel.swift` | Code | line 887: TranscriberActionPanel draws the shared panel and its section headers |
| `native/sources/native-app/list-keyboard.swift` | Code | line 39: TranscriberListCommand carries the context menu command |
| `native/sources/native-app/dashboard-root-view.swift` | Code | line 647: TranscriberItemContextMenuPresenter mounts once over the window |
| `native/sources/native-app/design-system/organisms/item-context-menu.swift` | Code | line 725: transcriberItemContextMenu attaches the meeting item actions to a row |
| `native/tests/transcriber-tests/item-context-menu-tests.swift` | Test | Checks the request, region registry, command mapping and coordinator state cases |
| `native/tests/transcriber-tests/item-context-menu-convention-tests.swift` | Test | Checks the native menu scan and the 22 surveyed surfaces with probe cases |
| `native/tests/transcriber-tests/screenshot-reference-render-tests.swift` | Test | Draws the seven anchored context menu fixture pictures |

Origin: fork-added (item-context-menu)

### Related

- [Meetings list keyboard and actions](features--meetings-library-meetings-list.md#meetings-list-keyboard-and-actions) - The Meetings list and its action panel
- [Dashboard window](features--app-shell-menu-bar.md#dashboard-window) - The window that hosts the item menu presenter
- [Group and reorder sidebar rows](features--app-shell-sidebar.md#group-and-reorder-sidebar-rows) - The sidebar rows that adopt the anchored menu

---

## Custom Menu panel

You meet the Menu panel on every list and meeting surface. It opens through Command-K, on a right click or Control-click, on the status item button and behind every pop-up button, chip, pull-down, settings row, picker and date field.

### How it works

#### The Menu panel family

- Every dropdown, context menu, picker list, pop-up button, pull-down, scope chip, status panel and date field is a custom design-system control from the Menu panel v2 family.
- The app's menus, pickers, pop-up buttons, pull-downs, scope chips, context menus, the status item panel and date fields are custom design-system controls, not native SwiftUI or AppKit menus.
- The one component family is the Menu panel (`TranscriberActionPanel` and its model) drawn by the floating host `TranscriberMenuPanelWindow`.
- The custom date field and calendar (`TranscriberDateField`, `TranscriberCalendarPanelView`) join the same family on the same floating surface.
- The family brings a mark column, drill-in pages, type-to-select, the full keyboard table, an AppKit menu accessibility bridge and a custom date field and calendar.
- A list longer than its panel ends on a whole row above a More below line that fades at the end of the list.

#### Variants, rows and keys

- `menu-panel.swift` holds the v2 model and host.
- `TranscriberMenuPanelVariant` names the four variants: `commandK` stays in its window with a filter field, `context` hides its field until the first typed character reveals it, `list` has no field and `listWithField` has one.
- A group caption and the back row read at the size of the rows. The filter field has a magnifying glass on the edge of the row icons. The hairlines run from edge to edge.
- A chosen destructive row has a red plate and a description is in the row ink.
- The group caption and the back row are as wide as the longest row of the page they show, with 16 points at each side, a name up to 440 and a description wrapped at 330.
- `TranscriberActionMark` is the tick at the right of a row (`none`, `on`, `off`, `mixed`). `TranscriberActionGroupKind` is `plain`, `radio` or `checkbox`, with a `staysOpen` checkbox section for filter sets.
- `TranscriberTypeToSelect` builds the one second typed prefix.
- `TranscriberMenuPanelKeyboard` maps the full keyboard table: wrapping arrows, Option arrows, Home, End, Page Up, Page Down, Return, Space, Right and Left for pages, Escape and Command-period, ignored Tab, shown key equivalents and typed characters.

#### The floating host

- `TranscriberMenuPanelWindow` is a borderless non-activating `NSPanel` at the pop-up menu level with `canJoinAllSpaces`, `fullScreenAuxiliary`, `transient` and `ignoresCycle`.
- `TranscriberMenuPanelHost` places the window through `TranscriberMenuPanelLayout`: 8 points under a filled or edged trigger and 0 under a clear one, above with the same distance when there is no room below.
- The top-left sits at the pointer for a context menu and 4 points under the menu bar for the status item.
- The host clamps to the screen visible frame with an 8 point margin and routes keys through a local monitor.
- It closes on a leaf row, Escape, an outside click, a parent move, resize, sheet or resign, a space or screen change, sleep and app hide.
- `TranscriberMenuAnchorModel.screenFrame` measures the trigger live from its anchor view at click time, so scrolling inside a scroll view, resizing, moving the window or changing zoom never opens the panel at a stale frame.
- `TranscriberMenuPanelLayout.place` takes the zoom factor and scales the gap, margin, status gap and status padding.
- `TranscriberMenuPanelLayout.visibleFrame(for:screens:parentVisibleFrame:)` picks the screen whose frame holds the anchor rectangle, falling back to the parent window's screen.
- The menu host, the custom panel host and the date panel host all share that choice and the same zoomed placement.
- `TranscriberMenuPanelAccessibilityView` exposes the panel as a real AppKit menu with one menu item per row, mark and shortcut values, submenu children for pages and static section headers.

#### Triggers and pickers

- `TranscriberPopUpButton` is the closed control that shows its current value and opens the List variant under it, scrolled to the chosen row, reporting selection by index.
- Its caret, like every dropdown's, turns up while the panel is open.
- `TranscriberMenuButton`, `TranscriberMenuTrigger` and the `transcriberMenuButton` modifier are the pull-down triggers, with `transcriberScopeChip()` as the chip label.
- `TranscriberFolderSections` builds one folder list for the Command-K folder pages and the meeting pill and row pickers.
- `TranscriberCustomPanelHost` presents the speaker picker, the tag picker with its create row and the template icon grid on the same floating surface.

#### The date field and calendar

- `date-field.swift` holds the custom date field and calendar.
- `TranscriberCalendarLogic` reads the person's locale calendar (`Locale.calendar`) for month names, weekday symbols and first weekday.
- It builds the padded month grid with selected, today, enabled and range states. It clamps and moves days and months within a range.
- It parses and formats `yyyy-MM-dd` plus the locale medium, short and long forms.
- `TranscriberDatePickerModel` holds the highlighted day, displayed month, range, typed text and invalid state.
- `TranscriberDateField` is the closed typed field with its calendar button. `TranscriberCalendarPanelView` draws the shared month grid of `month-grid.swift` and the date entry inside `TranscriberDatePanelHost` on a `TranscriberMenuPanelWindow`.
- Arrows move a day or week, Page Up and Page Down change month, Return commits, Escape closes and each day reads its full localized date to VoiceOver.

#### Status item, notification and export

- The status item no longer owns an `NSMenu`.
- `StatusBarController` opens the Menu panel List variant from the status item button on mouse down.
- `StatusPanelMenu` builds the root page and pages for upcoming events, recent dictations, dictation model, cleanup model and meeting summary backend in sentence case.
- The context menu presenter moves item menus to the floating host at the pointer and outlines the open item with a one point Mist border.
- The notification card chevron opens a List pull-down with a Record as section header and a capture mode radio group.
- The meeting exporter chooses PDF or Markdown on the Export page before the system save panel opens, so no app pop-up sits inside the save panel.

#### Pointers and tooltips

- Every control shows its pointer from the shared styles: a hand where a click acts, a text cursor over a whole field and the arrow elsewhere.
- A text that is cut gives its whole words in a tooltip, before any explanation the control has.

### Limits

- The only native dropdowns left are the macOS menu bar menus, the system text editing menu, the save and open panels, the system alerts of a first start or an install, plus the share and contact pickers.
- `NativeDropdownGuardTests` scans the app target for `NSMenu(`, `NSPopUpButton`, SwiftUI `Menu`, `Picker`, `.pickerStyle(.menu)`, `.popover(`, `DatePicker(` and `statusItem.menu` and fails on any match outside the shrinking allowlist.
- The allowlist now holds only the menu bar menus in `app-delegate.swift` and the content popovers that are cards, editors or sliders rather than choice lists.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/design-system/organisms/menu-panel.swift` | Code | line 15: TranscriberMenuPanelVariant names the four Menu panel variants |
| `native/sources/native-app/design-system/organisms/menu-panel.swift` | Code | line 130: TranscriberMenuPanelLayout places a panel and fits a list width |
| `native/sources/native-app/design-system/organisms/menu-panel.swift` | Code | line 389: TranscriberMenuPanelKeyboard maps the full keyboard table |
| `native/sources/native-app/design-system/organisms/menu-panel.swift` | Code | line 439: TranscriberMenuAccessibilityBuilder builds the menu role tree |
| `native/sources/native-app/design-system/organisms/menu-panel.swift` | Code | line 600: TranscriberMenuPanelModel holds the live state of one hosted panel |
| `native/sources/native-app/design-system/organisms/menu-panel.swift` | Code | line 882: TranscriberMenuPanelWindow is the borderless non-activating floating host window |
| `native/sources/native-app/design-system/organisms/menu-panel.swift` | Code | line 906: TranscriberMenuPanelHost presents and closes the one floating Menu panel |
| `native/sources/native-app/design-system/organisms/menu-panel.swift` | Code | line 1660: TranscriberPopUpButton is the closed pop-up control showing its current value |
| `native/sources/native-app/design-system/organisms/action-panel.swift` | Code | line 9: TranscriberActionMark and TranscriberActionGroupKind extend the row and section model |
| `native/sources/native-app/design-system/organisms/action-panel.swift` | Code | line 887: TranscriberActionPanel draws the panel with back row, mark column and value text |
| `native/sources/native-app/design-system/organisms/date-field.swift` | Code | line 27: TranscriberCalendarLogic holds the locale calendar, grid and typed date rules |
| `native/sources/native-app/design-system/organisms/date-field.swift` | Code | line 292: TranscriberDatePickerModel holds the open calendar state |
| `native/sources/native-app/design-system/organisms/date-field.swift` | Code | line 621: TranscriberCalendarPanelView draws the month grid and date entry |
| `native/sources/native-app/design-system/organisms/date-field.swift` | Code | line 1024: TranscriberDateField is the closed date field with calendar button |
| `native/sources/native-app/custom-panel.swift` | Code | line 16: TranscriberFloatingPanelSurface draws the Menu panel surface around custom content |
| `native/sources/native-app/folder-sections.swift` | Code | line 12: TranscriberFolderSections builds one folder list for every folder picker |
| `native/sources/native-app/status-panel-menu.swift` | Code | line 31: StatusPanelMenu orders the status panel root and pages |
| `native/sources/native-app/status-bar-controller.swift` | Code | line 132: openStatusPanel opens the status item as the custom floating panel |
| `native/sources/native-app/meeting-notification-controller.swift` | Code | line 624: chevronMenuSections builds the notification pull-down sections |
| `native/sources/native-app/design-system/organisms/item-context-menu.swift` | Code | line 621: TranscriberItemContextMenuPresenter bridges context requests to the floating host |
| `native/sources/native-app/meeting-exporter.swift` | Code | line 56: MeetingExportFormat names PDF and Markdown for the Export page |
| `native/tests/transcriber-tests/native-dropdown-guard-tests.swift` | Test | Scans the app target for native dropdowns and fails outside the shrinking allowlist |
| `native/tests/transcriber-tests/menu-panel-v2-tests.swift` | Test | Checks marks, type-to-select, wrapping movement, the keyboard table, zoom-scaled placement, anchor screen selection, live anchor frames and accessibility |
| `native/tests/transcriber-tests/menu-panel-trigger-tests.swift` | Test | Checks pop-up index selection, width, divider sections and anchor placement |
| `native/tests/transcriber-tests/menu-context-v2-tests.swift` | Test | Checks request replacement, pointer conversion and the context field reveal |
| `native/tests/transcriber-tests/status-panel-menu-tests.swift` | Test | Checks the status panel root order, the recording rows and the empty states |
| `native/tests/transcriber-tests/date-field-calendar-tests.swift` | Test | Checks locale first weekday, grid states, navigation, typed parsing and the picker model |
| `native/tests/transcriber-tests/folder-sections-tests.swift` | Test | Checks the shared folder sections and that a click on the current folder does nothing |
| `native/tests/transcriber-tests/settings-definition-order-tests.swift` | Test | Checks neutral choices lead and scales ascend across the settings definitions |
| `native/tests/transcriber-tests/export-format-tests.swift` | Test | Checks the Export page choices and format mapping |

Origin: fork-added (custom-menu-panel)

### Related

- [Item context menu](#item-context-menu) - The context menu moved onto the floating host
- [Menu bar menu](features--app-shell-menu-bar.md#menu-bar-menu) - The status item panel
- [Application menus](features--app-shell-menu-bar.md#application-menus) - The native menu bar menus kept as the one exception
- [Theme and appearance](features--app-shell-appearance.md#theme-and-appearance) - Tokens the Menu panel draws with

---

## Shared dialog

Answer every question of the app in one place. A delete question, a stop question, a failure, a sharing question and a message with no answer draw the same card, centred in its window, and each says what happens in plain words.

### How it works

#### Where the card stands

- The card stands centred in its window, a little above the middle, over a dim that fades in unless Reduce Motion is on.
- A card drawn inside a page stands where a window sheet would stand.
- A message with no window to stand on opens in a window of its own.

#### The anatomy

- A header holds the title, a glyph tile where the dialog has a glyph and a subtitle where it names the thing it is about.
- The message says what follows from the answer. A long text stands in a box that scrolls. A field where the dialog asks for words.
- The buttons stand together in one row at the right, or stack at full width where one row does not hold them.
- The order from left to right is the other ways, then Cancel, then the main action.
- The width follows what the dialog holds: a narrow card for a short question, the standard width and a reading width for a long text.

#### The keys

- Escape answers Cancel, or what the dialog names as its escape.
- Return takes the main action, never a delete. A destructive choice takes Command Delete and its key cap says so. A delete question keeps Return on Cancel.
- A choice may give the delete key away or take it, so no habit deletes a recording.

#### The implementation

- `TranscriberConfirmationContent` holds what a dialog says and offers as plain values, so a test can pin each dialog.
- It pins the glyph, the title, the message, the choices with their roles and keys, the field, the document and the escape answer.
- Its `rowChoices` orders the buttons. Its `width` follows the content.
- `TranscriberConfirmationAlert` is an `NSAlert` subclass that draws the card in the alert's own window. Without set content the card reads the alert's own title, text, buttons and keys.
- `TranscriberDialogModifier` presents a dialog from a view through `TranscriberDialogHost`, which keeps one alert and presents it in the view's window.
- `TranscriberDialogPlacement` centres every dialog, with 0.4 of the free height above it. It answers the window delegate's sheet positioning for the dialog's own identifier.
- `TranscriberDialogDim` draws the scrim over the window.
- `TranscriberDialogSurface` draws the raised surface with its corner and hairline border. `TranscriberDialogHeader` draws the title with its glyph tile.
- `TranscriberDialogMessage` draws balanced text. `TranscriberDialogButtonLabel` draws a button's words with its key cap. `TranscriberDialogButtonRow` draws the row or the stack.
- `TranscriberConfirmationCard` composes them with the keep-notes checkbox, the field and the scrolling text. `TranscriberDialogCentered` stands a card inside a page. `TranscriberDialogMetrics` holds the widths.
- The Calendar page's question card is built on the same anatomy, so the question before a calendar write looks like every other question.
- An `NSAlert` still carries the buttons, keys and answers under the card, so a caller reads the answer as it always did and a caller that watches the alert's window keeps working.

### Limits

- The system panels for opening and saving a file and for permissions stay out of this.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/design-system/organisms/dialog.swift` | Code | line 13: TranscriberConfirmationContent holds a dialog as plain values |
| `native/sources/native-app/design-system/organisms/dialog.swift` | Code | line 155: TranscriberConfirmationAlert draws the card in the alert's own window |
| `native/sources/native-app/design-system/organisms/dialog.swift` | Code | line 300: TranscriberDialogPlacement centres every dialog |
| `native/sources/native-app/design-system/organisms/dialog.swift` | Code | line 322: TranscriberDialogCentered stands a card inside a page |
| `native/sources/native-app/design-system/organisms/dialog.swift` | Code | line 339: TranscriberDialogSurface draws the raised surface |
| `native/sources/native-app/design-system/organisms/dialog.swift` | Code | line 447: TranscriberDialogButtonRow draws the buttons in one row or stacked |
| `native/sources/native-app/design-system/organisms/dialog.swift` | Code | line 479: TranscriberConfirmationCard composes the anatomy with the field and the checkbox |
| `native/sources/native-app/design-system/organisms/dialog.swift` | Code | line 753: TranscriberDialogHost presents one alert in the view's window |
| `native/sources/native-app/calendar-screen-question-card.swift` | Code | line 9: CalendarScreenQuestionCard builds the calendar question on the same anatomy |
| `native/tests/transcriber-tests/dialog-shots.swift` | Test | Draws the dialog cards of the fixture questions and messages |
| `native/tests/transcriber-tests/calendar-screen-commit-tests.swift` | Test | Pins the calendar question cards built on the same anatomy |

Origin: fork-added (one-dialog)

### Related

- [Undo after a delete](features--app-shell-preferences.md#undo-after-a-delete) - The notice that takes a delete back
- [Calendar commit gate](features--meetings-library-calendar-writing.md#calendar-commit-gate) - The calendar question built on this anatomy
- [Custom Menu panel](#custom-menu-panel) - The other shared surface of the app
