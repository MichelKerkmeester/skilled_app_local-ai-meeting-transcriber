---
title: "Skilled Transcriber app: App shell, menu bar"
description: "Feature catalog for the app shell category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "menu bar menu"
  - "status bar menu"
  - "menu bar recording controls"
  - "switch dictation model from menu bar"
  - "menu bar icon"
  - "change menu bar icon"
  - "menu bar symbol"
  - "menu_icon setting"
  - "dashboard window"
  - "open Skilled Transcriber window"
  - "main Skilled Transcriber window"
  - "open dashboard"
  - "application menus"
  - "macos menu bar menus"
  - "edit menu"
  - "meeting menu"
  - "window menu"
  - "marauder's map countdown"
  - "mischief managed"
  - "meeting countdown audio"
  - "i solemnly swear"
  - "countdown clip before a meeting"
  - "main window zoom"
  - "zoom in"
  - "zoom out"
  - "actual size"
  - "zoom level"
---

# Skilled Transcriber app: App shell, menu bar

[All features](feature-catalog.md) · [Menu bar menu](#menu-bar-menu) · [Menu bar icon](#menu-bar-icon) · [Dashboard window](#dashboard-window) · [Application menus](#application-menus) · [Marauder's Map countdown](#marauders-map-countdown) · [Main window zoom](#main-window-zoom)

---

## Menu bar menu

Click the menu bar icon to open the menu. The menu opens the dashboard, controls meeting recording, switches models and reaches settings and updates. The status item button opens the custom status panel with the same actions. The menu is rebuilt each time it opens.

### How it works

- `StatusBarController` owns an `NSStatusItem` and opens the Menu panel List variant in the floating host on mouse down.
- `StatusPanelMenu` builds the root page and its pages from the live state each time it opens.
- The panel refreshes while open when the recording state changes.
- `CalendarMenuMeetingPayload` carries a calendar event into its event page.
- When `visibleUpcomingCalendarEvents` holds events, the root page starts with them.
- Events that start soon get a heading with the time until them.
- Later events are grouped by day under "Today", "Tomorrow" or a dated heading.
- Each event row opens a page with "Record meeting", a separator and "Hide from Today".
- Below the calendar section, the first row opens the dashboard.
- While a meeting records, the recording block shows "Keep recording" during the call-end countdown and "Stop meeting recording" first.
- Next come "Pause meeting recording" or "Resume meeting recording" and the screen recording controls, then "Stop and discard recording…" alone after a separator.
- `StatusBarRecordingRow` holds that order.
- Otherwise it shows "Start meeting recording". It shows "Discard and stop processing…" while a stopped meeting has not saved its notes.
- Below those rows sit the "Recent dictations", "Dictation model", "Cleanup model" and "Meeting summary provider" pages, each in sentence case with the chosen row marked in the mark column.
- "Recent dictations" copies a stored dictation through `copyRecentDictation`.
- The model pages change the active dictation, cleanup and meeting models through the controller.
- The bottom holds "Settings…", "What's new in Skilled Transcriber", "Check for updates…" and "Quit Skilled Transcriber".
- The panel carries shortcuts only on "Settings…" (⌘,) and "Quit Skilled Transcriber" (⌘Q), drawn as key caps on unselected rows.
- The highlighted row shows the Return cap and the other rows carry no key cap.
- The original titles stay title case on the native menu bar menus.

#### Settings

- `showHotkeyInMenuBar` adds the dictation hotkey cue beside the icon.
- `showNextMeetingInMenuBar` adds the next meeting title later today.
- When the start is close, it also adds the time until it.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/status-bar-controller.swift` | Code | line 44: StatusBarController owns the status item and rebuilds the menu each time it opens |
| `native/sources/native-app/controller.swift` | Code | Implements the dashboard, recording, model and settings actions that the menu items call |
| `native/sources/native-app/menu-bar-icon-renderer.swift` | Code | Draws the status item image and builds the status title |
| `native/sources/native-app/models.swift` | Code | Stores the `showHotkeyInMenuBar` and `showNextMeetingInMenuBar` preferences |
| `native/tests/transcriber-tests/qol-tests.swift` | Test | Checks the `showHotkeyInMenuBar` default and its JSON round trip |

Origin: upstream

### Related

- [Menu bar icon](#menu-bar-icon) - Chooses the symbol that opens this menu
- [Dashboard window](#dashboard-window) - The window that the top item opens

---

## Menu bar icon

Pick the symbol the app draws in the menu bar and in the idle floating indicator. Change it on the "Settings" screen in the "Appearance" pane, under "Menu bar icon".

### How it works

#### The choices

- `MenuBarIconRenderer.options` holds the available ids and labels.
- The **Transcriber Logo** choice (`transcriber`) draws the mark from the canonical app icon.
- `loadCanonicalMarkMask` crops the `canonicalMarkSourceRect` region, turns the blue waveform into a template mask and the renderer draws it at a fixed size.
- When the mask is unavailable, the renderer falls back to the bundled `menu_m_template` image or the `waveform` symbol.
- Every other choice first resolves through `TranscriberGlyphImage.image(forSFSymbol:)`, drawing the translated Phosphor glyph when a translation exists and falling back to the system symbol otherwise.
- The returned image is a template image in both paths.
- `statusTitle` builds the text beside the image from the dictation hotkey cue and an optional detail string.

#### The setting

- `menu_icon` is a text menu built from `MenuBarIconRenderer.options` and it writes `menuBarIcon` in the app config.
- `StatusBarController` calls `MenuBarIconRenderer.make` when it builds the status item and when `refreshIcon` runs after a config change.
- The floating indicator uses the same image for its idle state.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/menu-bar-icon-renderer.swift` | Code | line 9: MenuBarIconRenderer lists the icon choices and draws the menu bar image |
| `native/sources/native-app/status-bar-controller.swift` | Code | Applies the rendered image to the status item and refreshes it |
| `native/sources/native-app/floating-indicator-controller.swift` | Code | Uses the rendered image for the idle floating indicator |
| `native/sources/native-app/settings-definitions.swift` | Code | Defines `menu_icon` as a menu over `MenuBarIconRenderer.options` |
| `native/sources/native-app/models.swift` | Code | Stores the choice in `menuBarIcon` |
| `native/tests/transcriber-tests/appearance-effects-tests.swift` | Test | Checks `MenuBarIconRenderer.make`, the canonical mark and the status title |

Origin: upstream

### Related

- [Menu bar menu](#menu-bar-menu) - The menu that the icon opens
- [Settings page and panes](features--app-shell-settings.md#settings-page-and-panes) - Where the icon is chosen

---

## Dashboard window

This is the main app window. It brings the app forward when it opens. The sidebar, the selected screen and every Skilled Transcriber screen live inside this one resizable window.

### How it works

#### The window and its frame

- `RecentHistoryWindowController` builds the window once. Later calls order the same window to the front.
- `buildWindow` creates a titled, closable, miniaturizable and resizable window with `fullSizeContentView`, sets the minimum content size from `DashboardWindowLayout` and hosts `DashboardRootView`.
- `DashboardFrameStore` saves the frame under `dashboard.window.frame.v1`.
- On reopen, `buildWindow` opens with `DashboardFrameStore.opening(saved:firstStart:screens:active:)`.
- It returns the saved frame on its screen clamped inside the visible frame.
- When that screen is gone or too small, it centres the first-start size on the active screen instead.

#### The dark appearance

- Opening the window applies the one dark appearance through `applyAppearance`.
- It sets `TranscriberTheme.appKitAppearanceName` and the deep window background whatever macOS draws.
- It calls `syncAppState` and activates the app.
- The controller counts open windows.
- `noteWindowOpened` switches the activation policy to `.regular` and `noteWindowClosed` returns it to `.accessory` when the last window closes.

#### Command-F

- A local key monitor hands Command-F to `find(from:everywhere:)`, which the "Find" menu item calls too.
- In this window `TranscriptFind.commandFTarget` picks the find bar of an open meeting that has a transcript to search, the settings search on the Settings page or otherwise the global search panel.
- On the Chat page the key opens Find in chat.
- A popover or menu panel counts as the window it hangs from. A sheet leaves the key alone.
- In the chat window the key opens Find in chat. In any other titled window of the app it does nothing.
- The monitor stands aside while a shortcut is recorded. It comes back each time a closed window reopens.
- A global search that is already open keeps the key.
- Shift-Command-F in this window always opens the global search panel.

#### Compact presentation

- A meeting can open the window in the compact meeting presentation, where `DashboardWindowPlacement.compactTrailingFrame` places it at the top trailing corner of the screen.
- `applyThemeAppearance` reapplies that appearance without rebuilding the window.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/recent-history-window-controller.swift` | Code | line 117: RecentHistoryWindowController builds the window, sets its placement and tracks open and close |
| `native/sources/native-app/recent-history-window-controller.swift` | Code | `DashboardFrameStore` saves the window frame under `dashboard.window.frame.v1` and resolves the reopen frame |
| `native/sources/native-app/dashboard-root-view.swift` | Code | Provides `DashboardRootView` and the `DashboardWindowLayout` size limits |
| `native/sources/native-app/controller.swift` | Code | Opens the window and updates the activation policy for open and closed windows |
| `native/tests/transcriber-tests/window-appearance-tests.swift` | Test | Opens a live `RecentHistoryWindowController`, checks `DashboardWindowPlacement.compactTrailingFrame` against display frames and checks that the window stays dark while the app is set to the light appearance |

Origin: fork-changed (dark-only-raycast)

### Related

- [Sidebar navigation](features--app-shell-sidebar.md#sidebar-navigation) - The navigation column inside the window
- [Settings page and panes](features--app-shell-settings.md#settings-page-and-panes) - The settings screen that fills the window

---

## Application menus

Every user meets these menus in the menu bar. The app builds them with the application menu and the Edit, View, Meeting and Window menus. Their commands open Settings, move between dashboard tabs, present the search field and act on the meeting in progress.

### How it works

#### The application menu

- `applicationDidFinishLaunching` calls `installStandardEditMenu`.
- That method asks `standardMenus` for a main menu and a window menu, then assigns them to `NSApp.mainMenu` and `NSApp.windowsMenu`.
- The application menu opens with "About Skilled Transcriber", "What's New in Skilled Transcriber" and "Check for Updates…".
- Then "Settings…" with the comma key equivalent in its own group, the system Services submenu, the hide commands and the quit command.
- About opens the About page in the Settings page.

#### The Edit menu

- The Edit menu holds "Undo", "Redo", "Cut", "Copy", "Paste", "Delete", "Select All" and "Find".
- "Find" calls `find(from:everywhere:)` with the window that has the keyboard, the same route the Command-F key takes.
- In the dashboard it opens the find bar of a meeting with a transcript, the settings search on the Settings page or the global search.
- On the Chat page plain Find opens Find in chat.
- In the chat window it opens Find in chat.
- With no app window in front it opens the dashboard and its global search.

#### The View menu

- The View menu lists the sidebar rows in sidebar order with Command-1 to Command-7.
- The first row takes Command-1 and a row moved in the sidebar takes the number of its new place.
- Calendar follows the numbered items with Command-8.
- In the default order "Dictations", "Insights" and "Chat" are Command-5, Command-6 and Command-7.
- These come from `SidebarShortcuts`, the list the sidebar rows show as hints.
- The menu renumbers as soon as a drag saves a new order.
- "Dictations" and "Meetings" keep their own commands and every other row calls `openSidebarDestination`, which lands where the sidebar row would.
- Below a separator, "Hide Sidebar" or "Show Sidebar" toggles the dashboard sidebar with Control-Command-S, the macOS sidebar key, from `DashboardSidebarCommand`, which [Responsive sidebar overlay](features--app-shell-sidebar.md#responsive-sidebar-overlay) describes.
- Below another separator it holds "Zoom In", "Zoom Out", "Actual Size" and a disabled "Zoom Level: N%" line, which [Main window zoom](#main-window-zoom) describes.

#### The Meeting and Window menus

- The Meeting menu stops the current recording with Command-period.
- Below a separator, "Stop and Discard Recording…" discards it after confirmation with Option-Command-period.
- After a plain Stop it reads "Discard and Stop Processing…" until the meeting's notes are saved.
- The Window menu holds "Minimize", "Zoom", "Close Window" and "Bring All to Front".

### Limits

- `validateMenuItem` disables "Find" while a sheet, the terminal or another window with no search has the keyboard (`findOwner`), so it never pulls the dashboard forward.
- `validateMenuItem` names "Hide Sidebar" or "Show Sidebar" for the sidebar's current state and enables it only while the dashboard is the key window with no sheet attached and the sidebar is not hidden by compact quick notes.
- "Stop and Discard Recording…" is never an Option alternate of Stop.
- `validateMenuItem` disables "Stop Recording" unless a meeting records. It disables the discard item unless a meeting records or a stop can still be discarded. It disables both while a modal window or attached sheet is open.
- It also disables "Check for Updates…" while `updaterController` is nil.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/app-delegate.swift` | Code | line 334: standardMenus declares the menu tree with its titles and key equivalents |
| `native/sources/native-app/controller.swift` | Code | Runs what the menu commands ask for: opens Settings, the dashboard tabs and the search field, starts the latest feature tour, checks for updates and stops or discards a meeting |
| `native/tests/transcriber-tests/standard-menu-shortcut-tests.swift` | Test | Checks the View, Window and Meeting items with their key equivalents. Checks that meeting commands stay disabled behind a sheet |
| `native/tests/transcriber-tests/sidebar-layout-tests.swift` | Test | Checks that Command-1 to Command-7 each name one destination and that the View menu binds every one |

Origin: fork-changed (raycast-layout-search-sidebar)

### Related

- [What's New in Skilled Transcriber](features--app-shell-about.md#whats-new-in-skilled-transcriber) - The item that starts the latest feature tour
- [App updates](features--app-shell-about.md#app-updates) - The item that runs an update check

---

## Marauder's Map countdown

A user unlocks it by dictating the activation phrase, then hears the clip before each joinable meeting. The clip and the reset live in the Appearance settings pane.

### How it works

#### Unlocking

- When a finished dictation is delivered, `checkMaraudersMapActivation` passes the cleaned text to `MaraudersMapDetector.containsActivationPhrase`.
- The detector lowercases the text, removes punctuation and looks for one of its `canonicalPhrases`.
- This lets the spoken phrase match with the word "that" or without it.
- A match sets `maraudersMapUnlocked` in the config, plays the unlock sound, shows the warning "Mischief Managed" and starts the monitoring.

#### The countdown

- `startMaraudersMapMonitoring` creates a `MaraudersMapCountdownController` and hands it the next joinable meeting from `appState.upcomingCalendarEvents`, with hidden events left out.
- While no countdown runs the controller polls the event with a 5 second `Timer`.
- When `pollCheck` sees a meeting that starts in 35 seconds or less it plays the chosen clip with `playMaraudersMapClip` and ticks every second.
- Each tick writes the meeting title and the remaining time into the menu bar through `setCountdownOverride`.
- At zero the controller stops the clip and clears the menu bar text.
- The callback posts the starting-now notification for the meeting.

#### Settings

- The Appearance settings pane shows a "Meeting countdown audio" row once `maraudersMapUnlocked` is true.
- `maraudersMapPresets` supplies the preset clips in the row.
- `Custom…` opens the file chooser "Choose an audio clip" for an mp3, MPEG-4 audio, wav or aiff file, which `importCustomClip` copies into the support folder.
- The adjacent play/stop button previews the chosen clip and reads Preview sound or Stop preview.
- The config keys `maraudersMapAudioClip` and `maraudersMapCustomAudioPath` keep the choice.
- The shared settings catalog exposes the row as `marauders_audio`.
- The "Mischief Managed" button runs `resetMaraudersMap`, which stops the monitoring and restores the default clip.
- It also sets `maraudersMapUnlocked` back to false, so the Meeting countdown audio row leaves the Appearance pane and the feature must be unlocked again by speaking the phrase.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/marauders-map-detector.swift` | Code | line 9: MaraudersMapDetector matches the activation phrase in dictation text |
| `native/sources/native-app/marauders-map-countdown-controller.swift` | Code | Runs the poll, the clip playback and the one second countdown |
| `native/sources/native-app/controller.swift` | Code | Unlocks the feature, feeds the next meeting and resets it |
| `native/sources/native-app/sound-controller.swift` | Code | Holds the preset clips and plays or imports the audio |
| `native/sources/native-app/settings-view.swift` | Code | Renders the audio row, the preview button and the reset button |
| `native/sources/native-app/settings-definitions.swift` | Code | Defines the `marauders_audio` setting for the shared catalog |
| `native/sources/native-app/models.swift` | Code | Stores the unlock flag, the clip ID and the custom path in the config |
| `native/tests/transcriber-tests/dictation-app-formatting-tests.swift` | Test | Expects `maraudersMapUnlocked` to be set after the spoken phrase |

Origin: upstream

### Related

- [Sound effects](features--app-shell-appearance.md#sound-effects)
- [Settings page and panes](features--app-shell-settings.md#settings-page-and-panes)

---

## Main window zoom

A user meets it in the **View** menu, or through Command-= and Command-Shift-= to zoom in, Command-minus to zoom out and Command-0 for actual size.

### How it works

#### The View menu

- The View menu zooms the main window like a browser, from 67 to 200 percent. The app remembers the level.
- `addZoomItems` adds a separator and four items to the **View** menu, below **Dictations** and **Meetings**.
- "Zoom In" is shown with Command-+, which a US layout types as Command-Shift-=.
- A hidden alternate item with the same action takes Command-= without Shift, as browsers do.
- "Zoom Out" takes Command-minus and "Actual Size" takes Command-0.
- A disabled item below them reads "Zoom Level: N%". `menuNeedsUpdate` sets its title to the current level each time the menu opens.
- None of the items is titled "Zoom", which stays the resize command of the **Window** menu.
- `validateMenuItem` disables "Zoom In" at 200 percent, "Zoom Out" at 67 percent and "Actual Size" at 100 percent.
- AppKit validates key equivalents too, so the shortcuts stop at the same ends.

#### The steps and the stored level

- `TranscriberZoomStep` holds the ladder 67, 75, 80, 90, 100, 110, 125, 150, 175 and 200 percent. A step moves one rung at a time.
- `TranscriberZoom` writes the new step to UserDefaults under `dashboard.zoom.v1`, never to the settings file. It posts `TranscriberZoomDidChange`.
- At launch a missing value, a value that is not a number or a value that is not on the ladder opens at 100 percent.

#### What scales

- `TranscriberTheme` reads every type, spacing and corner token through `TranscriberMetrics.live`, which multiplies its base size by the zoom factor. `rem` scales the point literals of the views.
- Text, icons, spacing, corners and the sheets and popovers the main window opens all follow the level.
- At 100 percent with the width scale at 1, the factor is exactly 1, so every size is what it was before the zoom existed.
- System text styles are resized from their own AppKit font.
- Native controls cannot scale continuously, so `controlSize` steps them up or down through the control sizes: one size up from 125 percent, two from 175 percent and one size down at 75 percent and below.
- The Agent terminal resizes its font to the level.
- Its view and its shell stay. The terminal grid reflows and the shell is told its new size. A text selection in the terminal is cleared.
- The notes editor restyles its text for the new level without touching the text, the selection or the undo stack.
- During an input method composition it waits until the composition ends.
- A zoom change rebuilds no view, so drafts, scroll offsets, open sheets, focus and a running recording stay as they were.
- The chat message bubble from the design system takes its padding and corner radius through the theme's `metric`, which the main window maps to `rem`.
- When the sidebar column is shorter than its header, its footer and a few rows, the whole column scrolls as one, so every row stays reachable at 200 percent on a laptop.
- A taller column keeps the fixed footer it has at 100 percent.

#### The width scale

- The main window's content width adds a scale beside the operator's step through `TranscriberFluidScale`.
- At 1000 points and below the scale is 90 percent.
- It rises along a straight line to 100 percent at 1440 points, holds at 100 percent through 1920 points, rises along a straight line to 112 percent at 5120 points and holds at 112 percent above that.
- The curve moves in 2 percent steps with 8 points of hysteresis, so a window resting on a border does not flicker.
- The text floor is 11 points: `TranscriberTheme.textSize` keeps text at the floor or at the operator's step size when that is lower.
- `TranscriberZoom.factor` is `step.factor * scale`, so every rem length follows both the step and the width.
- The main window reports its content width when it resizes and before it first shows. `followsWindowWidth` is enabled at launch in `app-delegate.swift`.
- A live resize publishes the scale once when the drag ends.
- The View menu, the stored preference and the zoom commands speak of the operator's step alone.

#### What stays at 100 percent

- The menu bar menu, the notch pill, the floating indicators, the floating transcript panel and the permission guides stay at 100 percent.
- Their hosts set `transcriberZoomExempt`. The shared controls inside them read `TranscriberMetrics.fixed`.
- The Insights share card always renders at 100 percent, so its exported image is the same at every level.

#### The window minimum

- The main window's minimum content size is 520 by 600 points at 100 percent.
- At a larger level `TranscriberZoomWindowSizing.contentSize` multiplies it by the factor and caps each side at 90 percent of the visible screen. The minimum never drops below the base.
- When the window is smaller than the new minimum it grows to it, keeps its top edge and stays on the visible screen.
- The window applies the rule again when it moves to another screen.
- The onboarding window and the recent history window follow the same level and the same rule.
- A sheet or popover the main window opens is capped by `sheetContentSize` at 90 percent of the screen and at the window's own content size.
- The dashboard hands that content size down as `presentingContentSize`, so a zoomed sheet never hangs over the edge of its window.
- The sheet or popover never drops below its size at 100 percent.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/app-delegate.swift` | Code | line 538: addZoomItems adds Zoom In with its unshifted alternate, Zoom Out, Actual Size and the level item to the View menu |
| `native/sources/native-app/app-delegate.swift` | Code | line 215: validateMenuItem disables the zoom commands at the ends of the ladder and Actual Size at 100 percent |
| `native/sources/native-app/zoom.swift` | Code | line 23: TranscriberZoomStep holds the ladder of steps and the factor of each |
| `native/sources/native-app/zoom.swift` | Code | line 110: TranscriberZoom keeps the current step, stores it under dashboard.zoom.v1 and posts the change |
| `native/sources/native-app/zoom.swift` | Code | line 44: TranscriberFluidScale sets the width curve, its 2 percent steps, its 8 point hysteresis and its 11 point text floor |
| `native/sources/native-app/zoom.swift` | Code | line 31: factor multiplies the step factor by the width scale, and line 173: windowWidthChanged applies the width curve |
| `native/sources/native-app/app-delegate.swift` | Code | line 38: followsWindowWidth is enabled before the main window opens |
| `native/sources/native-app/zoom.swift` | Code | line 224: TranscriberZoomWindowSizing scales a window minimum and caps it at 90 percent of the screen |
| `native/sources/native-app/zoom.swift` | Code | line 241: sheetContentSize caps a zoomed sheet at the screen share and at the presenting window |
| `native/sources/native-app/dashboard-root-view.swift` | Code | line 144: presentingContentSize carries the main window's content size to its sheets |
| `native/sources/native-app/design-system/organisms/sidebar-view.swift` | Code | line 778: pinnedFooterMinimumHeight is the column height below which the sidebar scrolls as one |
| `native/sources/native-app/design-system/tokens/chat-theme.swift` | Code | line 34: metric maps a design size of the message bubble to the host's zoomed size |
| `native/sources/native-app/design-system/tokens/theme.swift` | Code | TranscriberMetrics scales the type, spacing, corner, control-height and icon tokens by the zoom factor |
| `native/sources/native-app/design-system/tokens/theme.swift` | Code | controlSize steps a native control through the control sizes |
| `native/sources/native-app/design-system/tokens/theme.swift` | Code | rem scales a point literal of a view by the zoom factor |
| `native/sources/native-app/recent-history-window-controller.swift` | Code | line 286: applyZoom raises the main window minimum after a zoom and on a screen change |
| `native/sources/native-app/recent-history-window-controller.swift` | Code | line 293: reportContentWidth passes the main window's content width to the zoom model |
| `native/sources/native-app/agent-terminal-view.swift` | Code | line 153: applyZoom resizes the terminal font and keeps the view and its shell |
| `native/sources/native-app/insights-share-view.swift` | Code | line 161: InsightsShareCard draws the exported card at fixed sizes |
| `native/sources/native-app/notes-block-editor.swift` | Code | line 850: scale restyles the notes editor at the live zoom factor while keeping its text, selection and undo stack |
| `native/sources/native-app/floating-meeting-transcript-panel.swift` | Code | line 463: transcriberZoomExempt keeps the floating transcript panel at 100 percent |
| `native/tests/transcriber-tests/zoom-tests.swift` | Test | Checks the ladder, its ends, the stored level, that a missing or unknown value opens at 100 percent, and the width curve with its steps, hysteresis, factor and text floor |
| `native/tests/transcriber-tests/zoom-menu-tests.swift` | Test | Checks the View menu items with their key equivalents, their enabled state at the ends, the level item and that Command-= and Command-Shift-= reach Zoom In |
| `native/tests/transcriber-tests/metrics-tests.swift` | Test | Checks rem and the tokens at 100 percent and when zoomed, the control size steps, the window minimum with its 90 percent cap and the exempt surfaces |
| `native/tests/transcriber-tests/zoom-global-tests.swift` | Test | Checks that a live zoom sizes a hosted view as a fresh view at that level and that a fixed view keeps its size |
| `native/tests/transcriber-tests/zoom-state-global-tests.swift` | Test | Checks that a zoom keeps drafts, scroll positions, an open sheet, the recording state and the Agent terminal shell, and that exempt surfaces draw the same at 100 and 200 percent |
| `native/tests/transcriber-tests/zoom-sheet-fit-tests.swift` | Test | Checks that every zoomed sheet fits its presenting window at 175 and 200 percent and keeps its size at 100 percent |
| `native/tests/transcriber-tests/bubble-zoom-tests.swift` | Test | Checks that the bubble padding follows the theme metric and that the default metric is the identity |

Origin: fork-added (main-window-zoom)

### Related

- [Application menus](#application-menus) - The View menu that holds the zoom commands
- [Theme and appearance](features--app-shell-appearance.md#theme-and-appearance) - The theme tokens that the zoom scales
- [Dashboard window](#dashboard-window) - The main window whose minimum grows with the zoom
