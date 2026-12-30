---
title: "Agent terminal"
description: "The Terminal page in the main window stands a recorded-meeting list beside Shell and Agent tabs, starts a shell only when the operator clicks Start, inserts a meeting number or quoted title by drag without running it, shows a permanent notice about where content goes and is off in private mode."
trigger_phrases:
  - "agent terminal"
  - "terminal guardrails"
  - "terminal privacy"
version: 1.0.0.0
---

# Agent terminal

## 1. OVERVIEW

The Terminal page is a page of the main window. At the left stands the list of recorded meetings, newest first under their month headings. At the right stands the shell under **Shell** and **Agent** tabs, so `claude`, `opencode` or `pi` runs beside the library with the Skilled Transcriber skill linked in. Three guardrails surround every tab: the shell starts only when the operator clicks Start, a permanent notice says where the content an agent reads goes, and the terminal is off while private mode is on.

A user meets it in the sidebar as the **Terminal** row under **Chat**, which opens the Terminal page. Dragging a meeting row into the shell inserts its number, and Option-dragging inserts its quoted title. The line that says so stands only under rows. Nothing inserted ends with a newline, so only the person runs a command.

---

## 2. HOW IT WORKS

### The start policy

`AgentTerminalStartPolicy` is a pure type over two inputs, the trigger and the private-mode flag. It allows a start only for the trigger `operatorAction` and only while private mode is off. App launch, opening the tab, preparing the folder, changing the setting and a restored state each refuse, and an unknown trigger value refuses, because refusal is the default. The screen routes its Start and Restart buttons through the policy, so the rule lives in a type a test reaches and not only in button wiring.

### The launch plan and the folder

The allowed start builds an `AgentTerminalLaunchPlan`: a login shell (`-l -i`) in the configured folder, with the app folder on `PATH` and no meeting text in the arguments or the environment. The login shell reads the profile of the person, and macOS and that profile decide the final order of `PATH`, so another `transcriber-cli` on this Mac can come first there. The plan therefore sets `TRANSCRIBER_CLI` to the full path of the app's own copy, and the prepared `AGENTS.md` tells an agent to use it. A missing folder refuses with the folder named. `AgentTerminalFolderPreparer` writes `AGENTS.md` and links the skill into the prepared folder, idempotently and without overwriting operator files. Every runtime path, skill path and guide path it may create or replace is checked before the first write, so a refused prepare leaves the folder as it was. Preparing never starts a shell.

The guide bars reading the current library folder and the folder an earlier version left in place, and `meeting-notes/`, `local-settings.json` and `config.json` in the skill and in the folder that holds it. An `AGENTS.md` that is still word for word one an earlier version wrote is replaced, so an edited file does not learn of `TRANSCRIBER_CLI`. Any other file keeps every line, and a rule for a library folder it does not name is added at the end. The same check runs before an agent starts, but only for a file that already names a library folder. A stored skill folder whose skill moved into `sk-cli--skilled-transcriber/` is followed there.

### The permanent notice

`AgentTerminalContentNotice` is one constant the screen draws at the top of every face, idle, running, exited and disabled alike, with no dismiss control. It leads with the bold sentence **Agents send files and transcriber-cli output to their own model provider.** and follows with a second sentence that the summary model setting does not apply, a shell may inherit the app's microphone, contacts, calendar and automation permissions, and the notice cannot restrict shell commands. The notice claims no enforcement.

### Library link and Start shell

`AgentTerminalSetupView` shows Agent folder and Skill folder with their paths, Change buttons and distinct accessible names. A separate card row reads **Link your entire meeting library** and states that this adds AGENTS.md and links the skill and all saved meetings, and that agents in this folder can read every meeting. Its own **Prepare folder** button repeats that consequence beside the action. Below it the **Start shell** button carries the caption **Opens a shell in the agent folder. You choose which agent to run.** Folder changes and starting a shell stay separate actions, and long paths middle-truncate with the full path available on focus, hover and VoiceOver.

### Private mode

`AgentTerminalScreenPolicy` decides what the screen and the sidebar draw. While private mode is on, the face is `disabledPrivateMode` whatever the session holds. The face leads with **Privacy mode is on** and a second line that says Terminal is unavailable and where to review the setting, without turning private mode off. The Terminal row always stands in the full sidebar and in the collapsed rail. On the Terminal page the whole page then shows **Terminal is off while Privacy is on** with the line that a shell can read files and send them outside the app and the buttons Turn Privacy off and Open Mistral settings. Turn Privacy off takes the same path as the Privacy switch. Open Mistral settings opens the Dictation settings pane at the Privacy mode row in the Mistral group. The start policy refuses a start and setup controls leave the keyboard order. `ContentPrivacy` posts `didChangeNotification` on every real change of the mode, and `AgentTerminalSession` observes it, so a running shell ends in the same turn private mode turns on, wherever its window is. The end hangs up the shell, then force-ends both the shell group and the terminal foreground job group after the grace wait, so an interactive shell's foreground job cannot survive. The still-running note appears only after a kill succeeds and clears when private mode turns off or the shell ends normally. The end does not depend on the terminal screen being visible, and the change is announced to VoiceOver.

### The session

`AgentTerminalSession` owns one SwiftTerm view and its process. It holds no terminal and no process until `start` runs, quitting the app hangs the shell up, and the terminal font follows the main window zoom while the view and its shell stay. `insertMeetingText` sends a meeting number or quoted title to a running process and refuses while nothing runs.

### The meeting list and the drag

`TerminalMeetingListLogic` reads the folder browser rows the app already loaded and keeps the recorded meetings only, newest first under their month headings with the count of shown recordings. The find field narrows by title from those loaded titles, so a letter typed there opens no connection. A row carries a custom drag type with only the choice and the meeting number. The drop target on the terminal refuses every other drag kind, reads the title back from the list as it stands at the drop, and inserts nothing for a meeting deleted while the list was open. Return inserts the number and Option-Return the quoted title, and the row menu names both. A long title ends in an ellipsis with the full title on hover.

`TerminalDropText` is the one rule that makes the inserted text. The number is digits only, without the hash the list draws. A title loses every control character to a space and then stands between single quotes, with each single quote inside closed, escaped and reopened, so zsh, bash and sh read exactly the title. When the program in the terminal has bracketed paste on, the bytes go inside it. No inserted text ends with a newline.

### The tabs

`TerminalTabStore` on the app state holds one session per tab. It starts with a plain **Shell** tab and an **Agent** tab. The Shell tab holds a plain login shell in the home folder and asks for no folder setup. The Agent tab holds the setup of today and starts its shell in the agent folder. **New tab**, Command-T and the plus add a tab of the shown kind and start no process. A tab can be closed, and closing a running one asks first. Each tab keeps its own process while another tab shows.

The page follows the window width. Below 704 unzoomed points of content the list folds into a **Meetings** button that opens it over the shell, and the shell keeps at least 420 points visible while the list has the 240 points its titles need. In a narrower window, or at a large zoom, the list keeps its 240 points and covers more of the shell until it is closed. The list width is the `sidePanel` fluid length.

One terminal view can stand in one place at a time. `AgentTerminalView` names its surface and the session keeps the host: the surface that shows the view keeps it, and the other surface says where the shell is. The chat window shows the Agent session through `terminalTabs.windowAgentSession`, and the window keeps its Terminal after the Agent tab was closed by falling back to the shared session.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/agent-terminal-start-policy.swift` | Shared | line 43: decide allows a start only for the operator's action and only while private mode is off |
| `native/sources/native-app/agent-terminal-start-policy.swift` | Shared | line 72: text holds the one permanent notice about where content goes |
| `native/sources/native-app/agent-terminal-start-policy.swift` | Shared | line 121: face turns the screen off in private mode whatever the session holds |
| `native/sources/native-app/agent-terminal-start-policy.swift` | Shared | line 144: sidebarItemVisible keeps the Terminal row while private mode is on |
| `native/sources/native-app/agent-terminal-screen.swift` | Handler | line 49: face chooses what the screen draws from private mode and the session state |
| `native/sources/native-app/agent-terminal-screen.swift` | Handler | line 142: decide routes the Start button through the policy before any shell starts |
| `native/sources/native-app/agent-terminal-screen.swift` | Handler | line 586: AgentTerminalContentNoticeView draws the permanent notice at the top of every face |
| `native/sources/native-app/agent-terminal-screen.swift` | Handler | line 620: AgentTerminalDisabledView shows the disabled message while private mode is on |
| `native/sources/native-app/agent-terminal-view.swift` | Handler | line 165: endForPrivateMode ends a running shell when private mode turns on |
| `native/sources/native-app/agent-terminal-launch-plan.swift` | Shared | line 56: make builds the login shell plan and refuses a missing folder |
| `native/sources/native-app/terminal-drop-text.swift` | Shared | line 17: TerminalDropText holds the one rule that sanitizes and quotes a title and wraps bracketed paste |
| `native/sources/native-app/terminal-meeting-list.swift` | Handler | line 114: TerminalMeetingListLogic groups the recorded meetings by month and searches their loaded titles |
| `native/sources/native-app/terminal-meeting-list.swift` | Handler | line 20: TerminalDragSession carries the choice and number of the drag a row starts |
| `native/sources/native-app/terminal-page-view.swift` | Handler | line 48: TerminalTabStore holds one session per tab and starts no process |
| `native/sources/native-app/terminal-page-view.swift` | Handler | line 494: TerminalDropDelegate refuses foreign drags and inserts only while a process runs |
| `native/sources/native-app/agent-terminal-launch-plan.swift` | Shared | line 89: makePlainShell builds the plain login shell plan in the home folder |
| `native/sources/native-app/agent-terminal-view.swift` | Handler | line 124: insertMeetingText sends the drop text to the running process inside bracketed paste when the program asked for it |
| `native/sources/transcriber-core/content-privacy.swift` | Shared | line 12: didChangeNotification posts every real change of the private mode |
| `native/sources/native-app/agent-terminal-start-policy.swift` | Shared | line 144: sidebarItemVisible keeps the Terminal row in the full sidebar while private mode is on |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/agent-terminal-guardrail-tests.swift` | Automated test | Checks the start policy per trigger, the unknown trigger, the notice in every face, the private-mode face, the sidebar rule, the end of a running shell and the wiring of every guardrail |
| `native/tests/transcriber-tests/agent-terminal-launch-plan-tests.swift` | Automated test | Checks the launch plan an allowed start builds and that it carries no meeting text |
| `native/tests/transcriber-tests/agent-terminal-folder-preparer-tests.swift` | Automated test | Checks that preparing the folder is idempotent and never starts a shell |
| `native/tests/transcriber-tests/chat-page-mode-tests.swift` | Automated test | Checks the window modes the Terminal face lives in |
| `native/tests/transcriber-tests/terminal-meeting-files-tests.swift` | Automated test | Checks the quoting table in zsh and sh, the control character table, the list grouping and search, the tab sessions, the width fold and the page wiring |
| `native/tests/transcriber-tests/screenshot-reference-render-tests.swift` | Automated test | Draws the Terminal faces from fixture data, idle with the notice and disabled in private mode |

---

## 4. SOURCE METADATA

- Group: App shell
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `app-shell/agent-terminal.md`
- Origin: fork-added (agent-terminal)

Related references:
- [privacy-mode.md](privacy-mode.md) - The private mode the terminal is off in
- [sidebar.md](sidebar.md) - The sidebar that keeps the Terminal row in private mode
- [zoom.md](zoom.md) - The zoom that scales the terminal font and keeps its shell
