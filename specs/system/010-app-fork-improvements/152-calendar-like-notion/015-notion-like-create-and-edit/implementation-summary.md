---
title: "Implementation Summary"
description: "Creating and editing events feels like Notion Calendar: the original five felt gaps are repaired, and order 2 adds one saving rule, explicit guest choices, safe destinations, floating suggestions and unbroken-only undo versions."
trigger_phrases:
  - "notion like create and edit implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/152-calendar-like-notion/015-notion-like-create-and-edit"
    last_updated_at: "2026-12-31T01:37:04Z"
    last_updated_by: "layout-ncalui"
    recent_action: "Round 6: catalog, playbook, user guide and this proof follow the round-4/5 code; only what ran is recorded"
    next_safe_action: "ncalgap marks its external rows from this proof"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-ncalui-015"
      parent_session_id: null
    completion_pct: 100
    open_questions: []
    answered_questions: ["gaps.md question 1 (double click): yes, per the owner's order", "gaps.md question 2 (saving): decided in order-2.md", "gaps.md question 3 (Escape on a filled draft): yes, ask once, per the owner's order", "gaps.md question 4 (typeable length): yes, per the owner's order"]
---
<!-- SPECKIT_TEMPLATE_SOURCE: impl-summary-core | v2.4 -->
# Implementation Summary

<!-- ANCHOR:metadata -->
## Metadata

| Field | Value |
|---|---|
| **Spec Folder** | 015-notion-like-create-and-edit |
| **Status** | Complete |
| **Completed** | 2026-12-30, except the marks in `live/ncalgap/gaps.md`, which are the ncalgap lane's to write |
| **Level** | 1 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

The original five felt gaps remain repaired, each with a test written first and proven to fail on the old code:

- **Row 20, the double click.** A double click on free time makes a draft with the caret in the title; a press on the draft block keeps its form, and a double click on an existing block still opens it.
- **Row 5, the draft's colour.** The draft block uses the hue of the calendar the form chooses, through the shared default rule, and keeps its active mark.
- **Row 29, the question before dropping.** An empty new draft goes away silently; a draft holding work asks once with Keep editing and Discard.
- **Row 7, the typed length.** The length field accepts minutes, hours and clock words, moves the end, and silently reverts unreadable input. Overflow and lengths above fourteen days are refused.
- **Row 30, the N and B keys.** N chooses the next event, B or Shift-N the previous one, and the shortcut list names both.

Order 2 then changed saving itself. `CalendarScreenModel.saveState(for:)` gathers the standing draft, including unread field text and an unadded guest, once. Every trigger calls `CalendarScreenSaveRule.decide`; `CalendarScreenCommit` remains the only write door. Without guests, a finished titled edit saves once on Return, Command-Return, a click away, another event or day, or leaving the page. With guests, the foot shows Cancel beside Send invite or Send update, with Save without mail in the More ways to save menu; leaving asks with those choices plus Keep editing (default) and Discard, with full width buttons when they stack and no Save without mail where the provider refuses a quiet save. Without guests the foot says quietly Saves when you leave. An unchanged event closes silently.

A destination waits until its write lands. Failure keeps the draft, text, reason, destination and Try again. Side navigation, Command-1 to 9, day changes and quit use the same guard. Guest suggestions float in `TranscriberActionPanel` with arrows, Return and hover. The shared dialog button row keeps the form and all four leave choices readable at 240 points. The series card names the form's explicit mail choice instead of Continue.

The three round-2 repairs are included: `passVersion` hands an ETag only along an unbroken undo chain; every trigger, including Escape, waits while a write runs; and one 2304-row invariant table replaces the determinism-only 4608-check. `isRepeating` was removed, and quiet button saving and automatic quiet saving share `.save`.

Rounds 4 and 5 (2026-12-31, the order-4 repairs) then changed this saving further: the leave question's buttons take the full width of the card when they stack, and only Keep editing carries the default look; the foot says Saves when you leave without guests; an unchanged draft after a failed write is tried again under the same id, and a changed draft after an unclear failure first looks for the event under the old id; Return in Guests adds the guest who stands in the field, a chosen row or a full typed address winning over an unchosen suggestion; where the provider refuses a quiet save there is no arrow and no such choice; a date that cannot be read stays in its field, marked, and says so; while a write runs the fields are off; and one key monitor on the staying ZStack answers the standing question, so a second Escape is not swallowed.

| File | Change |
|---|---|
| `calendar-screen-save-rule.swift`, `calendar-screen-seams.swift` | The pure decision, one state gathering, guarded triggers and held destinations |
| `calendar-commit-gate.swift`, `calendar-write-journal.swift`, `calendar-writer.swift` | The only write door, explicit mail choices, retry/failure state and unbroken-only ETag handoff |
| `calendar-screen-event-form.swift`, `calendar-screen-guest-field.swift` | The new foot, leave choices, typed-field takeover, floating suggestions and narrow layout |
| `calendar-screen-grid-view.swift`, `calendar-screen-grid-model.swift` | The draft press and calendar hue |
| `calendar-screen-form-model.swift`, `calendar-event-editing.swift` | Typed length parsing and the shared time-field width |
| `calendar-screen-keys.swift`, `calendar-screen-actions.swift`, `calendar-screen.swift` | N and B, guarded selection and shortcut words |
| `calendar-screen-head.swift`, `calendar-screen-month-view.swift`, `calendar-screen-panel-view.swift` | Narrow-head fallback and the shared form/panel integration |
| `app-state.swift`, `controller.swift`, `list-keyboard.swift` | Page/quit guards and keyboard routing, without changing the controller's page read |
| `calendar-screen-notion-tests.swift`, `calendar-screen-save-rule-tests.swift`, `calendar-write-tests.swift` | Eight hosted saving tests, the invariant table and both ETag chains |
| `calendar-screen-notion-shots.swift` | The accepted picture states |
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Every fault was proven by a test that failed on the old code before anything was repaired:

| Row | Failing proof on the old code | Run |
|---|---|---|
| 20 | `the second click closed the form: .block(TodayCardID.event("draft"))`, hosted double click through the real page | `joined-ncalui-1` |
| 29 | `a filled draft was dropped without a question`, `Escape dropped the filled draft without a word` | `joined-ncalui-1` |
| 7 | `no editable field shows the length 30m` | `joined-ncalui-1` |
| 30 | hosted `N chose nil`; the key logic all false | `joined-ncalui-1` |
| 5 | `the draft block keeps the rest gray instead of its calendar's hue` | `joined-ncalui-2` |

Controls passed on the old code in the same runs: an empty draft drops quietly, an unchanged edit draft returns to its event, a double click on a block still chooses and opens it, and every pre-existing suite in the runs passed.

The original five repairs were proven green in `joined-ncalui-9` (35 named suites, `RESULT PASSED`) and again in the final 43-suite run:

| Row | Test | Suite |
|---|---|---|
| 20 | `a double click on free time makes a draft and keeps its form, with the caret in the title`, `a double click on an existing block still chooses and opens it` | `CalendarNotionCreateEditTests` |
| 29 | `Escape on a filled new draft asks before dropping it, and an empty one goes quietly` (hosted), `a filled new draft is not dropped without a word, and an empty one goes quietly`, `an unchanged edit draft returns to its event, and a changed one asks`, `the question stands once, Keep editing keeps the draft and Discard runs the drop`, `what counts as work in a draft` | `CalendarNotionCreateEditTests`, `CalendarFormDropTests` |
| 5 | `the draft block's hue follows the calendar the form chooses`, `the draft block stands in the hue of the calendar it lands in, with its active mark` | `CalendarNotionCreateEditTests`, `CalendarScreenGridTests` |
| 7 | `the length beside the times is a field that takes typed words` (hosted), `the typed length reads minutes, hours and clock words, and refuses the rest` | `CalendarNotionCreateEditTests`, `CalendarFormFieldTests` |
| 30 | `N chooses the next event and B or shift-N the one before, through the real page`, `the list of shortcuts names N and B`, `N chooses the next block, and B or shift-N the one before` | `CalendarNotionCreateEditTests`, `CalendarReachKeyTests` |

The pre-existing walkthrough test `Escape closes the form and writes nothing` broke when a default target set at creation counted as chosen work; a `choosesTarget` flag, set only where the person picks a calendar, repaired it, and the walkthrough passes again.

Order 2 also has a fail-first proof. At old production `d21d77598`, `joined-ncalui-12` recorded 18 issues in the eight hosted saving tests, two in `outsideChangeBreaksTheVersionChain`, and unsafe save-table rows; the unbroken-undo control passed. After the repairs, `joined-ncalui-20` passed all 43 named suites and 471 tests, including the 2304-row table, both ETag chains, the extended series test and all eight hosted saving tests. The old Save walkthroughs were converted to the new choices rather than duplicated.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| The hue is resolved per grid redraw from the standing draft, not stored on the draft at creation | The panel reads `draft.target` for consent; setting it early would change edge cases the order did not ask about |
| A `choosesTarget` flag marks a calendar choice as work, beside the existing `setsFolder` | The C key and the New event button pre-set the default target; counting any target as work made a fresh draft ask before it dropped |
| The length commits when the field is left or Return is pressed, like the shared time fields | One commit rule for every field of the row; a wrong text reverts silently |
| The screen form passes its own time-field width (64) so the length stands beside the times at the standard 296-point panel | At 84 points the two time fields left no room for the length beside them; the shared field keeps its old width for every other caller |
| `change` reads the standing draft from the model | A field write that lands before the next drawing must not put an older value back over a newer one |
| One pure rule and one state gathering decide every trigger; the commit gate remains the only write door | A second copy of the rule would let Return, click-away, Escape and navigation disagree |
| Destinations are held by the gate until a write lands | A click away must open the chosen thing only after success; failure keeps the form and Try again |
| ETag handoff requires an unbroken version chain | A row of our undos works without hiding a change made by someone else |
| Guest suggestions and the foot use shared panel and dialog parts | Arrows, Return, hover and narrow widths keep one interaction and one layout rule |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:keep-apart -->
## The Keep-Apart Review (T007)

The diff was reviewed against the keep-apart list of `live/ncalgap/gaps.md`:

- **Our colours, fonts, icons and parts.** The draft hue goes through the app's own `CalendarScreenHue.nearest` over the calendar's own `colorHex`; the length field is the shared `transcriberField` part in the theme's fonts; no icon was added; the question is the shared `CalendarScreenQuestionCard`. No colour, font, icon or part was taken from anywhere else.
- **The quiet mark of today.** Untouched; the pictures show the line of now and the today mark as before.
- **The Folder field.** Untouched; the pictures show it as before.
- **The idle panel.** Untouched.
- **Meet with left out.** Untouched; no meeting provider word or permission was added.
- **No wider permission.** No consent, account or sign-in code changed.
- **No Notion artwork, icon, name or text copied.** Every word is ours, in our copy files; the changelog and catalog lines name no Notion artwork, icon or text. The owner's order named the question's words, and they stand in `calendar-screen-question-copy.swift`.
<!-- /ANCHOR:keep-apart -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Clean final build | `r26`: build 1 exit 0, commit `00a36e89e2a15b23f72f1149dde68120b0105968`, `RESULT PASSED` |
| Final named suites | `joined-ncalui-20`: 43 explicitly named suites, 471 tests, seven batches all `rc=0 issues=0`, `RESULT PASSED` |
| Original fails-first runs | `joined-ncalui-1`, `joined-ncalui-2`; order-2 old-production failures in `joined-ncalui-12` |
| Speed suites, once each | `CalendarDragSpeedTests` in `joined-ncalui-21`: `RESULT PASSED`, 8.475 s; medians 2.227-2.767 ms across make/move/resize at 100% and 150%, and no load printed. `CalendarScreenSwitchSpeedTests` in `joined-ncalui-22`: `RESULT PASSED`, 22.458 s; all four measurements print load 30 |
| New-test time on the final run | Pure table 0.004 s; ETag chains 0.003 and 0.004 s (pure sum 0.011 s); eight hosted tests 2.258, 1.289, 1.433, 1.326, 1.173, 1.363, 1.375 and 1.564 s (sum 11.781 s, slowest 2.258 s). New-test total 11.792 s. Every pure test is under 1 s and every page test under 3 s |
| Pictures, each opened and judged | Ten final-`r26` `calendar-screen-notion-*.png` renders in `live/ncalui/shots/` and the Calendar design-system folder: new without guests, guest arrow menu, leave, leave at 240, suggestions, form at 240, saved notice, draft hue, discard and typed length. Sources: `r26shots-main`, `r26shots-length`, `r26shots-suggestions` |
| Full lane checker | `bash L/check.sh <worktree> 1`: convention `violations=0`; catalog `entries=274 anchors=1291 violations=0`; playbook `scenarios=274 entries=274 violations=0`; changelog `SUMMARY files=1 pass=1 fail=0`; `links 1108 issues 0`; `documents 268 with faults 0 issues 0`; `design-source files 756 issues 0` |
| Round 4 named suites | `joined-ncalui-28`: 46 named suites in seven batches; six batches passed 513 tests, `tests-0` failed one issue, the Escape question test (no Discard button on the card); `RESULT FAILED` |
| Round 5 repair proof | Parse and reasoning only; build `r32` was queued and returned no result; no test run by this lane |
| Rounds 5 and 6 tests | Run by the main session on this head; not run and not claimed by this lane |
| Round 6 lane checker | `bash L/check.sh <worktree> 1`: convention `violations=0`; catalog `entries=274 anchors=1291 violations=0`; playbook `scenarios=274 entries=274 violations=0`; changelog `pass=1 fail=0`; links, README shape and design-source `issues 0` |
| Real calendar, account, library or network | Never used; every account, calendar, event and address is invented |

The final switch suite printed these measurements; the breakdowns are copied as printed, without adjusting them for load:

| Measurement | Median work | Elapsed | Main thread | Printed load |
|---|---|---|---|---|
| Open present | 654 million instructions | 106 ms | 94 ms (change 98, layout 1, drawing 0, commit 5) | 30 |
| Open new | 1152 million instructions | 203 ms | 177 ms (change 185, layout 1, drawing 0, commit 12) | 30 |
| Move present | 1557 million instructions | 145 ms | 106 ms (change 0, layout 138, drawing 0, commit 4) | 30 |
| Move new | 938 million instructions | 163 ms | 134 ms (change 0, layout 157, drawing 0, commit 5) | 30 |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. The marks in `live/ncalgap/gaps.md` (rows 5, 7, 20, 29, 30 read SAME by the proof above) are the ncalgap lane's to write; this lane writes only in its own folder, so the completion criterion that names that file stays unticked in `tasks.md`.
2. The speed numbers were taken on a shared Mac. The switch suite prints load 30 beside its measurements; the drag suite does not print load, so no load-adjusted drag comparison is claimed.
3. The full test and unrelated speed groups were never run in this lane (the rules forbid them); the main session runs every test on each joined version.
4. No real Google, Microsoft or Mac account was edited. Real-provider behavior remains the operator's real-account check; all proof here uses invented fixtures and fake transports.
<!-- /ANCHOR:limitations -->
