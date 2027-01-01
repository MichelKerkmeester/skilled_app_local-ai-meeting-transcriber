---
title: "Skilled Transcriber app: App shell, integrations"
description: "Feature catalog for the app shell category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "local theme connector"
  - "mcp connector"
  - "transcriber-cli connector"
  - "veil connector"
  - "shortcuts app actions"
  - "start dictation shortcut"
  - "stop meeting recording shortcut"
  - "get last dictation"
  - "app intents"
  - "agent terminal"
  - "terminal guardrails"
  - "terminal privacy"
---

# Skilled Transcriber app: App shell, integrations

[All features](feature-catalog.md) · [Local theme connector](#local-theme-connector) · [Shortcuts app actions](#shortcuts-app-actions) · [Agent terminal](#agent-terminal)

---

## Local theme connector

Use this when an MCP client on this Mac should list, read, create, update, apply, delete and preview your meeting overlay themes. The client starts `transcriber-cli connector` as its own process and speaks JSON-RPC to it over stdin and stdout, one message per line. Only JSON-RPC goes to stdout.

**Example:** `transcriber-cli connector`

### How it works

#### The server

- `ConnectorServer` is the stdio JSON-RPC server.
- It answers `initialize` with the protocol versions `2025-11-25`, `2025-06-18`, `2025-03-26` and `2024-11-05`, falling back to `2025-06-18`.
- It reports the `tools` capability with `listChanged` false, the server name `skilled-transcriber`, the title `Skilled Transcriber` and short instructions.
- It answers `ping` with an empty result, `tools/list` with the eight theme tools and `tools/call` through `ConnectorTools`.
- Notifications get no reply.
- An unknown method returns the JSON-RPC error `-32601`.
- A malformed line returns the parse error `-32700` and keeps the stream open.
- `ConnectorCommand` registers the `connector` subcommand of `transcriber-cli` with an optional `--defaults-suite` option. The `spec` payload lists it.

#### The tools

- `ConnectorTools` defines the eight theme tools on Veil's theme tool shape: `get_theme_format`, `list_themes`, `get_theme`, `create_theme`, `update_theme`, `apply_theme`, `delete_theme` and `preview_theme`.
- Each tool has an object input schema with its required properties.
- `get_theme_format` names every style setting with its meaning, allowed values or range.
- `list_themes` reports the built-in and user themes, the selected theme and the sync state.

#### The theme store

- `ConnectorThemeStore` reads and writes the overlay theme engine from phase 099 through the app's preferences suite `com.skilled.transcriber`.
- `create_theme` sanitises the style and refuses a light theme with the dark-only reason.
- `update_theme` changes only a user theme. It copies a built-in theme into the `mine` tier before changing the copy and names the copy in the reply.
- `delete_theme` removes only a user theme and returns selection to Midnight.
- `apply_theme` sets the default selected theme.
- `ThemeLibrarySync` reads the `connectorThemeLibrarySync` flag, which defaults off.
- With the flag off the sync step returns `off`. The default store has no transport, so no network call is made.
- The state is `notConfigured` if the flag is turned on.
- You meet the connector indirectly through the themes it changes. It edits the same theme library and selection the Appearance page reads.
- No app screen or visible control changes.

#### The preview

- `OverlayThemePreview` renders the preview PNG for `preview_theme`, `create_theme` and `update_theme`.
- It draws the real overlay artwork and composition for the theme with an invented sample meeting titled `Sample meeting`, invented attendee names and a fixed moment.
- The preview repeats the same picture and never reads the calendar, the clock or any meeting.
- The preview returns text that names the sample data plus a 640 by 400 PNG image in the MCP content list.

### Limits

- The connector is local only and themes only. It has no calendar, meeting, contact, scene, asset or board tool.
- It reads no meeting library and makes no network call.
- Theme library sync stays off by default and this connector ships no sync service or transport.
- Missing required arguments, a bad style value, an unknown theme id, an unknown tool and a scope other than `default` are refused with a plain reason.
- Calendar and time-of-day rules are refused because the connector has no calendar access.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/connector/server.swift` | Code | line 13: ConnectorServer answers JSON-RPC over stdio, line 107: ConnectorCommand registers `transcriber-cli connector` |
| `native/sources/transcriber-cli/connector/tools.swift` | Code | line 13: ConnectorTools defines the eight theme tools, line 38: toolDefinitions holds their schemas, line 106: call dispatches a tools call, line 195: themeFormat names every setting and allowed value |
| `native/sources/transcriber-cli/connector/theme-store.swift` | Code | line 65: ConnectorThemeStore reads and writes the overlay theme library, line 28: ThemeLibrarySync keeps sync off by default |
| `native/sources/native-app/overlay-theme-preview.swift` | Code | line 12: OverlayThemePreview renders a sample-data preview, line 13: sampleTitle names the invented sample meeting, line 39: png renders the PNG |
| `native/sources/native-app/overlay-theme.swift` | Code | line 653: OverlayThemeCatalog exposes the theme library and selection to the CLI target |
| `native/sources/transcriber-cli/cli.swift` | Code | line 416: TranscriberCLI registers ConnectorCommand in its subcommand list and spec payload |
| `native/tests/transcriber-tests/connector-protocol-tests.swift` | Test | Checks initialize, ping, notifications, tools list schemas, tools call dispatch, errors, line framing, command registration and the built binary over stdio |
| `native/tests/transcriber-tests/connector-tool-tests.swift` | Test | Checks create, update, built-in copy, delete, apply, refusals, sample-data previews, the source guard, the sync-off no-network proof and the format guide |
| `manual-testing-playbook/app-shell/connector.md` | Playbook | Checks the JSON-RPC replies over stdio, the eight theme tools, create, copy, update, apply and delete, the sample-data preview, the refusal of calendar scopes, sync off and no network call |

Origin: fork-added (veil-connector)

### Related

- [Theme and appearance](features--app-shell-appearance.md#theme-and-appearance) - The overlay theme engine and Appearance page the connector edits
- [Show the command spec](features--command-line-history.md#show-the-command-spec) - Lists `transcriber-cli connector` in the command spec

---

## Shortcuts app actions

Use these app intents to drive dictation and meeting recording from the Shortcuts app or with Siri and to read back the last dictation or the last meeting notes. You add an action to a shortcut or run it with Siri. The read actions also work while Skilled Transcriber is closed.

### How it works

#### The actions

- `TranscriberAppShortcuts` declares the actions the Shortcuts app lists for Skilled Transcriber: "Start Dictation", "Stop Dictation", "Start Meeting Recording", "Stop Meeting Recording", "Get Last Dictation" and "Get Last Meeting Notes".
- Each action carries a spoken phrase built on `applicationName`, such as "Start dictation in Skilled Transcriber". It also carries a system image for the Shortcuts app.
- In this fork `scripts/app.sh build` builds the app through xcodebuild, so the app carries the App Intents metadata file.
- The build script names that file as what lets the Shortcuts app, Siri and Spotlight find the actions.

#### Capture actions

- The dictation and meeting actions set `openAppWhenRun` to true so the system opens Skilled Transcriber before the action runs.
- They call `waitForController` from `TranscriberShortcutsRuntime`, which polls `TranscriberController.current` until the controller exists.
- "Start Dictation" then calls `startDictationForShortcuts`. "Stop Dictation" calls `stopDictationForShortcuts`.
- "Start Meeting Recording" takes a "Title" parameter, which defaults to "Meeting". It calls `startMeetingRecordingForShortcuts`.
- "Stop Meeting Recording" calls `stopMeetingRecordingForShortcuts`, which also cancels a preparation that has not started recording yet.
- Every capture action returns a Boolean to the shortcut.

#### Read actions

- "Get Last Dictation" and "Get Last Meeting Notes" open the app database through `TranscriberShortcutsStore.open`, which resolves the support folder of the running app and opens `transcriber.db` for reading.
- The dictation action returns the text of the newest dictation.
- The meeting action walks the recent meetings, skips the ones that still record or process and returns the formatted notes, or the transcript when no notes exist.

### Limits

- `waitForController` throws `TranscriberShortcutsError.notRunning` when the controller does not exist.
- `startDictationForShortcuts` returns false while another dictation or a meeting transition is in progress, or before onboarding is complete.
- A missing record raises `noDictations` or `noMeetings` from `TranscriberShortcutsError`. Each case carries the message the Shortcuts app shows.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app-shell/app-intents/app-shortcuts.swift` | Code | line 8: TranscriberAppShortcuts lists the actions with their titles and spoken phrases |
| `native/sources/native-app-shell/app-intents/start-dictation-intent.swift` | Code | Starts hands-free dictation through the running app |
| `native/sources/native-app-shell/app-intents/stop-dictation-intent.swift` | Code | Stops an active dictation and pastes the transcript |
| `native/sources/native-app-shell/app-intents/start-meeting-intent.swift` | Code | Starts a meeting recording and takes the title parameter |
| `native/sources/native-app-shell/app-intents/stop-meeting-intent.swift` | Code | Stops the meeting recording |
| `native/sources/native-app-shell/app-intents/get-last-dictation-intent.swift` | Code | Returns the text of the newest dictation |
| `native/sources/native-app-shell/app-intents/get-last-meeting-intent.swift` | Code | Returns the notes or the transcript of the newest finished meeting |
| `native/sources/native-app-shell/app-intents/shortcuts-runtime.swift` | Code | Waits for the app controller after a cold launch |
| `native/sources/native-app-shell/app-intents/shortcuts-store.swift` | Code | Opens the app database without the app controller |
| `native/sources/native-app-shell/app-intents/shortcuts-error.swift` | Code | Carries the messages for an empty history and a missing app |
| `native/sources/native-app/controller.swift` | Code | Provides the capture entry points and their admission checks |
| `manual-testing-playbook/app-shell/app-intents.md` | Playbook | Checks that the Shortcuts app lists the six actions and that Get Last Dictation returns the newest dictation, also with Skilled Transcriber closed |

No test file names the symbols of this feature.

Origin: upstream

### Related

- [Shortcuts screen](features--app-shell-settings.md#shortcuts-screen) - The Shortcuts screen
- [Menu bar menu](features--app-shell-menu-bar.md#menu-bar-menu) - The menu bar menu

---

## Agent terminal

Use the Terminal page to run a shell or a coding agent beside your meeting library. The page stands the list of recorded meetings next to **Shell** and **Agent** tabs, so `claude`, `opencode` or `pi` runs with the Skilled Transcriber skill linked in. You meet the page in the sidebar as the **Terminal** row under **Chat**, which opens the Terminal page.

### How it works

#### The page

- The Terminal page is a page of the main window.
- At the left stands the list of recorded meetings, newest first under their month headings.
- At the right stands the shell under **Shell** and **Agent** tabs.
- Three guardrails surround every tab.
- The shell starts only when the operator clicks Start.
- A permanent notice says where the content an agent reads goes.
- The terminal is off while private mode is on.

#### The start policy

- `AgentTerminalStartPolicy` is a pure type over two inputs, the trigger and the private-mode flag.
- The screen routes its Start and Restart buttons through the policy, so the rule lives in a type a test reaches and not only in button wiring.

#### The launch plan and the folder

- The allowed start builds an `AgentTerminalLaunchPlan`: a login shell (`-l -i`) in the configured folder, with the app folder on `PATH` and no meeting text in the arguments or the environment.
- The login shell reads the profile of the person. macOS and that profile decide the final order of `PATH`, so another `transcriber-cli` on this Mac can come first there.
- The plan therefore sets `TRANSCRIBER_CLI` to the full path of the app's own copy. The prepared `AGENTS.md` tells an agent to use it.
- `AgentTerminalFolderPreparer` writes `AGENTS.md` and links the skill into the prepared folder, idempotently and without overwriting operator files.
- Every runtime path, skill path and guide path it may create or replace is checked before the first write, so a refused prepare leaves the folder as it was.
- The guide bars reading the current library folder and the folder an earlier version left in place.
- It also bars `meeting-notes/`, `local-settings.json` and `config.json` in the skill and in the folder that holds it.
- An `AGENTS.md` that is still word for word one an earlier version wrote is replaced, so an edited file does not learn of `TRANSCRIBER_CLI`.
- Any other file keeps every line. A rule for a library folder it does not name is added at the end.
- The same check runs before an agent starts, but only for a file that already names a library folder.
- A stored skill folder whose skill moved into `sk-cli--skilled-transcriber/` is followed there.

#### The permanent notice

- `AgentTerminalContentNotice` is one constant the screen draws at the top of every face, idle, running, exited and disabled alike, with no dismiss control.
- It leads with the bold sentence **Agents send files and transcriber-cli output to their own model provider.**
- A second sentence says that the summary model setting does not apply and that a shell may inherit the app's microphone, contacts, calendar and automation permissions.
- It also says that the notice cannot restrict shell commands.
- The notice claims no enforcement.

#### Library link and Start shell

- `AgentTerminalSetupView` shows Agent folder and Skill folder with their paths, Change buttons and distinct accessible names.
- A separate card row reads **Link your entire meeting library** and states that this adds AGENTS.md and links the skill and all saved meetings.
- It also states that agents in this folder can read every meeting.
- Its own **Prepare folder** button repeats that consequence beside the action.
- Below it the **Start shell** button carries the caption **Opens a shell in the agent folder. You choose which agent to run.**
- Folder changes and starting a shell stay separate actions.
- Long paths middle-truncate with the full path available on focus, hover and VoiceOver.

#### Private mode

- `AgentTerminalScreenPolicy` decides what the screen and the sidebar draw.
- While private mode is on, the face is `disabledPrivateMode` whatever the session holds.
- The face leads with **Privacy mode is on** and a second line that says Terminal is unavailable and where to review the setting, without turning private mode off.
- The Terminal row always stands in the full sidebar and in the collapsed rail.
- On the Terminal page the whole page then shows **Terminal is off while Privacy is on**.
- A line says that a shell can read files and send them outside the app.
- The buttons are Turn Privacy off and Open Mistral settings.
- Turn Privacy off takes the same path as the Privacy switch.
- Open Mistral settings opens the Dictation settings pane at the Privacy mode row in the Mistral group.
- `ContentPrivacy` posts `didChangeNotification` on every real change of the mode.
- `AgentTerminalSession` observes it, so a running shell ends in the same turn private mode turns on, wherever its window is.
- The end hangs up the shell, then force-ends both the shell group and the terminal foreground job group after the grace wait, so an interactive shell's foreground job cannot survive.
- The still-running note appears only after a kill succeeds and clears when private mode turns off or the shell ends normally.
- The end does not depend on the terminal screen being visible. The change is announced to VoiceOver.

#### The session

- `AgentTerminalSession` owns one SwiftTerm view and its process.
- It holds no terminal and no process until `start` runs.
- Quitting the app hangs the shell up.
- The terminal font follows the main window zoom while the view and its shell stay.
- `insertMeetingText` sends a meeting number or quoted title to a running process.

#### The meeting list and the drag

- `TerminalMeetingListLogic` reads the folder browser rows the app already loaded and keeps the recorded meetings only, newest first under their month headings with the count of shown recordings.
- The find field narrows by title from those loaded titles, so a letter typed there opens no connection.
- Dragging a meeting row into the shell inserts its number. Option-dragging inserts its quoted title.
- The line that says so stands only under rows.
- A row carries a custom drag type with only the choice and the meeting number.
- The drop target on the terminal reads the title back from the list as it stands at the drop.
- It inserts nothing for a meeting deleted while the list was open.
- Return inserts the number and Option-Return the quoted title. The row menu names both.
- A long title ends in an ellipsis with the full title on hover.
- `TerminalDropText` is the one rule that makes the inserted text.
- The number is digits only, without the hash the list draws.
- A title loses every control character to a space and then stands between single quotes.
- Each single quote inside is closed, escaped and reopened, so zsh, bash and sh read exactly the title.
- When the program in the terminal has bracketed paste on, the bytes go inside it.
- No inserted text ends with a newline, so only the person runs a command.

#### The tabs

- `TerminalTabStore` on the app state holds one session per tab.
- It starts with a plain **Shell** tab and an **Agent** tab.
- The Shell tab holds a plain login shell in the home folder and asks for no folder setup.
- The Agent tab holds the setup of today and starts its shell in the agent folder.
- **New tab**, Command-T and the plus add a tab of the shown kind and start no process.
- A tab can be closed. Closing a running one asks first.
- Each tab keeps its own process while another tab shows.

#### The width and the surfaces

- The page follows the window width.
- Below 704 unzoomed points of content the list folds into a **Meetings** button that opens it over the shell.
- The shell keeps at least 420 points visible while the list has the 240 points its titles need.
- In a narrower window, or at a large zoom, the list keeps its 240 points and covers more of the shell until it is closed.
- The list width is the `sidePanel` fluid length.
- One terminal view can stand in one place at a time.
- `AgentTerminalView` names its surface and the session keeps the host.
- The surface that shows the view keeps it. The other surface says where the shell is.
- The chat window shows the Agent session through `terminalTabs.windowAgentSession`.
- The window keeps its Terminal after the Agent tab was closed by falling back to the shared session.

### Limits

- The start policy allows a start only for the trigger `operatorAction` and only while private mode is off.
- App launch, opening the tab, preparing the folder, changing the setting and a restored state each refuse.
- An unknown trigger value refuses, because refusal is the default.
- A missing folder refuses the launch with the folder named.
- Preparing the folder never starts a shell.
- The drop target on the terminal refuses every drag kind but the meeting row drag.
- `insertMeetingText` refuses while nothing runs.
- While private mode is on the start policy refuses a start and setup controls leave the keyboard order.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/agent-terminal-start-policy.swift` | Code | line 43: decide allows a start only for the operator's action and only while private mode is off |
| `native/sources/native-app/agent-terminal-start-policy.swift` | Code | line 72: text holds the one permanent notice about where content goes |
| `native/sources/native-app/agent-terminal-start-policy.swift` | Code | line 121: face turns the screen off in private mode whatever the session holds |
| `native/sources/native-app/agent-terminal-start-policy.swift` | Code | line 144: sidebarItemVisible keeps the Terminal row while private mode is on |
| `native/sources/native-app/agent-terminal-screen.swift` | Code | line 49: face chooses what the screen draws from private mode and the session state |
| `native/sources/native-app/agent-terminal-screen.swift` | Code | line 142: decide routes the Start button through the policy before any shell starts |
| `native/sources/native-app/agent-terminal-screen.swift` | Code | line 586: AgentTerminalContentNoticeView draws the permanent notice at the top of every face |
| `native/sources/native-app/agent-terminal-screen.swift` | Code | line 620: AgentTerminalDisabledView shows the disabled message while private mode is on |
| `native/sources/native-app/agent-terminal-view.swift` | Code | line 175: endForPrivateMode ends a running shell when private mode turns on |
| `native/sources/native-app/agent-terminal-launch-plan.swift` | Code | line 56: make builds the login shell plan and refuses a missing folder |
| `native/sources/native-app/terminal-drop-text.swift` | Code | line 17: TerminalDropText holds the one rule that sanitizes and quotes a title and wraps bracketed paste |
| `native/sources/native-app/terminal-meeting-list.swift` | Code | line 114: TerminalMeetingListLogic groups the recorded meetings by month and searches their loaded titles |
| `native/sources/native-app/terminal-meeting-list.swift` | Code | line 20: TerminalDragSession carries the choice and number of the drag a row starts |
| `native/sources/native-app/terminal-page-view.swift` | Code | line 48: TerminalTabStore holds one session per tab and starts no process |
| `native/sources/native-app/terminal-page-view.swift` | Code | line 493: TerminalDropDelegate refuses foreign drags and inserts only while a process runs |
| `native/sources/native-app/agent-terminal-launch-plan.swift` | Code | line 89: makePlainShell builds the plain login shell plan in the home folder |
| `native/sources/native-app/agent-terminal-view.swift` | Code | line 134: insertMeetingText sends the drop text to the running process inside bracketed paste when the program asked for it |
| `native/sources/transcriber-core/content-privacy.swift` | Code | line 12: didChangeNotification posts every real change of the private mode |
| `native/sources/native-app/agent-terminal-start-policy.swift` | Code | line 144: sidebarItemVisible keeps the Terminal row in the full sidebar while private mode is on |
| `native/tests/transcriber-tests/agent-terminal-guardrail-tests.swift` | Test | Checks the start policy per trigger, the unknown trigger, the notice in every face, the private-mode face, the sidebar rule, the end of a running shell and the wiring of every guardrail |
| `native/tests/transcriber-tests/agent-terminal-launch-plan-tests.swift` | Test | Checks the launch plan an allowed start builds and that it carries no meeting text |
| `native/tests/transcriber-tests/agent-terminal-folder-preparer-tests.swift` | Test | Checks that preparing the folder is idempotent and never starts a shell |
| `native/tests/transcriber-tests/chat-page-mode-tests.swift` | Test | Checks the window modes the Terminal face lives in |
| `native/tests/transcriber-tests/terminal-meeting-files-tests.swift` | Test | Checks the quoting table in zsh and sh, the control character table, the list grouping and search, the tab sessions, the width fold and the page wiring |
| `native/tests/transcriber-tests/screenshot-reference-render-tests.swift` | Test | Draws the Terminal faces from fixture data, idle with the notice and disabled in private mode |
| `manual-testing-playbook/app-shell/agent-terminal.md` | Playbook | Checks the meeting list beside the shell, a drag that inserts a number without running it, the permanent notice, a shell that starts only on a click, and private mode ending a running shell |

Origin: fork-added (agent-terminal)

### Related

- [Privacy mode](features--app-shell-preferences.md#privacy-mode) - The private mode the terminal is off in
- [Sidebar navigation](features--app-shell-sidebar.md#sidebar-navigation) - The sidebar that keeps the Terminal row in private mode
- [Main window zoom](features--app-shell-menu-bar.md#main-window-zoom) - The zoom that scales the terminal font and keeps its shell
