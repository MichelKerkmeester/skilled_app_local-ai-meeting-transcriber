# Terminal

The Terminal page runs shells and agents beside a searchable list of recorded meetings.

![Terminal](./screenshots/58-terminal.png)

| Fact | Value |
|---|---|
| Opens from | Sidebar, Terminal row |
| Main code | [`terminal-page-view.swift`](../../../native/sources/native-app/terminal-page-view.swift) |
| Layout | [`terminal-meeting-list.swift`](../../../native/sources/native-app/terminal-meeting-list.swift) |
| Words | [`terminal-copy.swift`](../../../native/sources/native-app/terminal-copy.swift) |

## What you can do

### Browse the list

- Browse recorded meetings newest first under month headings.
- Search the recorded meetings by title.
- Drag a meeting row into the shell to insert its number.
- Option-drag a row to insert its quoted title.

### Work in the shell

- Start a shell or an agent in its folder.
- Switch between Shell and Agent tabs and add a tab.
- Close a tab after confirming a running process.
- Choose agent and skill folders or link the library.
- Turn Privacy off or open Mistral settings in private mode.

## Layout

| Area | Holds |
|---|---|
| Page bar | Terminal, New tab `Command-T`, Actions `Command-K` |
| Meeting list | Find field, month headings and recorded rows |
| Terminal side | Shell and Agent tabs, plus, notice and shell |

- Below 704 points the list folds into a `Meetings` button over the shell.
- The shell keeps at least 420 points. The drop hint sits at the foot of the list.
- The permanent notice stands at the top of every shell face.

## States

| State | What shows |
|---|---|
| Shell | Login shell start card in the home folder |
| Agent setup | Folders, library link and Start shell |
| Running | The shell or agent view and its drop target |
| Exited | Restart bar over the last output |
| Private mode | `Terminal is off while Privacy is on`, `Turn Privacy off` and `Open Mistral settings` |
| Empty list | `No recorded meetings yet` |

## Rules

- The shell starts only when you click Start. Launch and opening the tab start nothing.
- Private mode turns the terminal off and ends a running shell.
- No inserted meeting number or title ends with a newline.
- Other drags are refused. A deleted meeting inserts nothing.
- The agent prompt link and library link stay separate actions.
- Every tab keeps its own process while another tab shows.

## Keyboard and VoiceOver

- `Command-T`: adds a tab. `Command-K`: opens Actions.
- Return inserts the meeting number. `Option-Return` inserts its quoted title.
- VoiceOver reads each row's title, date, number and drop hint.
- VoiceOver reads the permanent notice as one element.

## Change this page

- Words: [`change-words.md`](../../../../sk-code--skilled-transcriber/recipes/change-words.md)
- Picture: [`change-a-picture.md`](../../../../sk-code--skilled-transcriber/recipes/change-a-picture.md)
