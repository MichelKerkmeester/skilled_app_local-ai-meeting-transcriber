---
title: "The bot commands: session, tree, actions, diffs, wait, pictures, errors"
description: "The transcriber-cli bot command design with the compact tree, stable ids, what-changed diffs, exit codes, JSON and three complete examples run by the mock."
trigger_phrases:
  - "research and the way commands"
  - "bot commands session tree diffs examples"
  - "commands design three examples"
importance_tier: "normal"
contextType: "implementation"
---

# The bot commands (phase 001 design, 2026-12-30, lane drive)

Proven as a runnable mock: `L/live/drive/proof-protocol.py` runs the three examples below end to
end on this design (output in `proof-protocol.out`, exit 0). The mock is not the app; phases
002-008 build the real commands to this shape.

One new top-level group, `transcriber-cli bot`, beside the existing `ui` group. `ui` keeps driving
the operator's running app under its own rules; `bot` drives a headless session on a throwaway
library. Few commands that combine well; a session that stays open between calls.

## Session lifecycle

```text
transcriber-cli bot start [--home <dir>] [--keep] [--json]
transcriber-cli bot status [--json]
transcriber-cli bot stop [--keep]
```

- `start` creates a fresh throwaway home under the temporary folder (or reopens `--home <dir>`),
  launches the Debug dev build of the app as a child process with `TRANSCRIBER_BOT_MODE=1`,
  `TRANSCRIBER_BOT_HOME`, `TRANSCRIBER_BOT_SESSION=<token>` and a per-session notice name, and
  prints the session id, the home, the invented library summary and the hiddenness proof (own
  windows on screen: 0, pointer moved: false, frontmost app unchanged). It refuses a home inside
  the real `Library/Application Support` with exit 13 `safety_refused`.
- The app verifies the home is its own before opening anything (the `SpeedWalk` guard pattern),
  sets activation policy `.prohibited`, builds the invented library, hosts the real views off
  screen and answers only requests that carry the session token on the per-session notice name.
  No port is opened; replies go to `reply.json` in a folder only the user can read (the `ui`
  channel pattern).
- `stop` ends the session and removes the throwaway home unless `--keep`. A `session.json` in the
  home lets later CLI calls find the running session, so the session stays open between calls.

## Reading a page

```text
transcriber-cli bot tree [--window <name>] [--depth <n>] [--json]
transcriber-cli bot find <text>
transcriber-cli bot windows [--json]
```

`tree` prints one line per control, indented by depth:

```text
<role> "<name>" value "<value>" <states> [x,y wxh] #<stable-id>
row "Invented sync" value "2026-12-29 14:00" selected [220,132 720x28] #meeting-42
button "Rename" focused enabled [120,48 80x28] #meeting-42-rename
```

- Role, name, value, states (`focused selected disabled checked expanded hover`), place in points
  from the window's top-left corner (the same corner a snapshot uses), and a stable id.
- `--json` prints the full node objects (role, subrole, name, value, states, frame, id, children).
- `find` lists the ids whose name or value contains the text, so a bot discovers ids without
  reading the whole tree. `windows` lists windows, sheets and panels with names and frames.

## Acting on an id

```text
transcriber-cli bot click <id> [--double] [--right] [--at <x,y>]
transcriber-cli bot hover <id>
transcriber-cli bot drag <id> --to <id | --point x,y>
transcriber-cli bot scroll <id> <dy>
transcriber-cli bot type <id> <text>
transcriber-cli bot key <combo>          # cmd+k, return, esc, tab, arrows, ...
transcriber-cli bot press <id>           # the element's accessibility press action
transcriber-cli bot menu <trigger-id>    # open a menu panel by its trigger id
transcriber-cli bot choose <row-id>      # choose a row of the open menu
transcriber-cli bot navigate <screen>    # a sidebar destination, as ui navigate names them
transcriber-cli bot resize <width>x<height>
transcriber-cli bot zoom <percent>
```

Every action replies with what changed, as a diff of the tree unless `--quiet`:

```text
ok: double click #meeting-42 (title field opened)
+ field "Meeting title" value "Invented sync" focused [220,132 720x28] #meeting-42-title
~ row "Invented sync" [220,132 720x28] #meeting-42  ->  row "Invented quarterly review" [220,132 720x28] #meeting-42
- field "Meeting title" ... #meeting-42-title
```

`+` appeared, `-` disappeared, `~` changed (old -> new). `--json` gives a structured
`changes: [{id, kind, before, after}]`. Input is posted inside the session process
(`window.sendEvent` / `NSApp.postEvent`), never through the WindowServer, so the operator's
pointer and keyboard are never touched; gesture-driven views get a transparent order-in
(alpha 0, ignores mouse events) only while a gesture command runs, and hiddenness is re-proved
after the batch.

## Waiting

```text
transcriber-cli bot wait [--settle <ms>] [--until 'tree contains "<text>"' | --until-gone '<text>'] [--timeout <s>]
```

Waits until the app is idle (no pending layout or animation) or until the tree contains (or no
longer contains) the text. Exit 14 `timeout` with a fix that names `bot tree`.

## Pictures

```text
transcriber-cli bot snapshot --out <path.png> [--window <name>] [--element <id>] [--force]
```

Draws the window (or one element) into a PNG readable by the user alone, only to the path given,
refusing an existing file or link without `--force` (the `ui snapshot` rules). Phase 006 adds
before/after pairs.

## Errors, exit codes, JSON

Every failure prints the envelope `{"ok": false, "error": {"code", "message", "fix"}}` where the
fix says what to do next. `--json` on any command prints the success envelope instead of text.

| Exit | Code | When | Fix names |
|---|---|---|---|
| 0 | ok | — | — |
| 3 | not_found | unknown id, window or screen | `bot tree`, `bot find` |
| 4 | invalid_input | bad combo, point, id shape or flag | `bot --help` / `transcriber-cli spec` |
| 9 | app_unavailable | no session running | `bot start` |
| 10 | ui_inspection_disabled | the session app answered disabled | relaunch the session |
| 11 | ui_failed | the action failed in the app | the reason and the next command |
| 12 | do_not_share | a marked meeting would be shown or changed | only the operator removes the mark, in the app |
| 13 | safety_refused | real library without the explicit word; recording, mic, calendar write, mail, ClickUp/Notion, network or keys attempted | the stand-in that answered instead |
| 14 | timeout | a `wait` condition did not come true | `bot tree` to see the current state |

## Three complete examples (as run by the mock)

### 1. Rename a meeting and take it back

```text
$ transcriber-cli bot start --json
{"ok": true, "session": "s-7f3a", "home": "/tmp/transcriber-bot-s-7f3a",
 "library": {"meetings": 2, "folders": 2, "invented": true},
 "hidden": {"windowsOnScreen": 0, "pointerMoved": false, "frontmostUnchanged": true}}
$ transcriber-cli bot navigate meetings
ok: navigate meetings (sidebar destination)
$ transcriber-cli bot find "Invented sync"
row "Invented sync" [220,132 720x28] #meeting-42
$ transcriber-cli bot click '#meeting-42' --double
ok: double click #meeting-42 (title field opened)
+ field "Meeting title" value "Invented sync" focused [220,132 720x28] #meeting-42-title
$ transcriber-cli bot type '#meeting-42-title' 'Invented quarterly review'
ok: type #meeting-42-title
~ field "Meeting title" value "Invented sync" ... -> value "Invented quarterly review" ... #meeting-42-title
$ transcriber-cli bot key return
ok: key return (field committed)
~ row "Invented sync" ... -> row "Invented quarterly review" ... #meeting-42
- field "Meeting title" ... #meeting-42-title
$ transcriber-cli bot find "Invented quarterly"
row "Invented quarterly review" [220,132 720x28] #meeting-42
# take it back
$ transcriber-cli bot click '#meeting-42' --double
$ transcriber-cli bot type '#meeting-42-title' 'Invented sync'
$ transcriber-cli bot key return
~ row "Invented quarterly review" ... -> row "Invented sync" ... #meeting-42
$ transcriber-cli bot stop
ok: session s-7f3a ended; throwaway home removed
```

### 2. Drag a meeting into a folder

```text
$ transcriber-cli bot start
$ transcriber-cli bot navigate meetings
$ transcriber-cli bot find "Invented sync"
row "Invented sync" [220,132 720x28] #meeting-42
$ transcriber-cli bot find "Clients"
row "Clients" [0,64 220x28] #folder-7
$ transcriber-cli bot drag '#meeting-42' --to '#folder-7'
ok: drag #meeting-42 -> #folder-7 (press, 12 moves, release)
~ row "Invented sync" value "2026-12-29 14:00" [220,132 720x28] #meeting-42
  -> row "Invented sync" value "2026-12-29 14:00" in "Clients" [220,132 720x28] #meeting-42
$ transcriber-cli bot wait --until 'tree contains "Clients"'
ok: waited 0ms (condition already true)
$ transcriber-cli bot stop
```

### 3. Walk every page and list each control without a name, without a hand pointer, or cut off

```text
$ transcriber-cli bot start
$ transcriber-cli bot audit --all
page meetings: 2 findings
  #meeting-42-open  button  [940,132 28x28]  no-name (no word and no tooltip)
  #meeting-42-date  text    [760,136 100x16]  cut (text cut beside free room)
page settings: 1 findings
  #settings-drag    row     [240,112 400x28]  no-hand (clickable, pointer stays arrow)
checked 12 controls
[exit 1]
$ transcriber-cli bot navigate settings
$ transcriber-cli bot audit --page settings
page settings: 1 findings
  #settings-drag    row     [240,112 400x28]  no-hand (clickable, pointer stays arrow)
checked 4 controls
[exit 1]
$ transcriber-cli bot snapshot --out /tmp/transcriber-bot-s-7f3a/settings.png
wrote /tmp/transcriber-bot-s-7f3a/settings.png
$ transcriber-cli bot stop
```

`audit` exits 1 when any finding stands and 0 when the walk is clean; `--json` prints the findings
as objects. The checks are the interface finder's (packet 149): a control with no word and no
tooltip, a clickable or draggable control whose pointer fact is not the hand, and a text the cut
modifier reports as cut beside free room. Repairing findings stays with packet 149's loop.

### Error shapes (as run by the mock)

```text
$ transcriber-cli bot tree                      # no session
{"ok": false, "error": {"code": "app_unavailable", "message": "No bot session is running.",
  "fix": "Run `transcriber-cli bot start` first."}}                                     [exit 9]
$ transcriber-cli bot click '#nope'
{"ok": false, "error": {"code": "not_found", "message": "No element #nope on this page.",
  "fix": "Run `transcriber-cli bot tree` to list the ids, or `bot find <text>`."}}       [exit 3]
$ transcriber-cli bot wait --until 'tree contains "Nope"'
{"ok": false, "error": {"code": "timeout", "message": "Waited 5s; the tree still does not
  contain 'Nope'.", "fix": "Run `transcriber-cli bot tree` to see the current state."}}   [exit 14]
```
