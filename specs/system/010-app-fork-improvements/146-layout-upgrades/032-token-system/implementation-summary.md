---
title: "Implementation Summary"
description: "Planned only. The tokens stand as they are, raw values included, and no countdown strip changes colour."
trigger_phrases:
  - "token system implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/032-token-system"
    last_updated_at: "2026-12-28T07:00:00Z"
    last_updated_by: "claude-session"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Operator answers and reviewer stay open"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-032-token-system"
      parent_session_id: null
    completion_pct: 50
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: impl-summary-core | v2.4 -->
# Implementation Summary

<!-- SPECKIT_LEVEL: 2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

---

<!-- ANCHOR:metadata -->
## Metadata

| Field | Value |
|---|---|
| **Spec Folder** | 032-token-system |
| **Completed** | Built in lanes and joined. The operator answers, the review and the budget box stay open |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

No app code. This packet alone was written: `spec.md`, `plan.md`, `tasks.md` and `acceptance-criteria.md`.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

The packet was written from the token plan and the operator decisions of 2026-12-26, re-measured on this worktree at `1cdc578bc`. No code changed.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Keep the system, close its holes | The tiers, the Swift source, the export and the ratchet are sound; the gaps are scope, families and unfinished files |
| One Swift catalog writes the documents' tables | One new colour role today touches ten files and four hand-kept lists; the hand-written `styles/mapping.md` stays as the independent check |
| Swift stays the source, no JSON generator | One platform does not repay Style Dictionary, and the compiler finds a wrong name at once |
| No global component tier | The third tier is the component's own `Metrics`; a public tier would add hundreds of names nobody shares |
| The call strip amber, the dictionary strip neutral | Time that runs is no state; blue then means agent activity or an update. The operator's words stand in `spec.md` |
| Sand keeps `#E8C9A0`, no ring built here | The value is kept with its limits in the ledger; the ring question was not asked yet |
| Odd sizes show first | The operator chose to see before and after pictures before a snap stays |
| Lanes by file, step 0 writes the final list | The joins add files after this packet; one owner per file keeps six builders side by side without collisions |
| Pictures that move are not proof | A picture that differs from itself cannot prove another identical |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Code paths named in the packet | Read at `1cdc578bc` |
| Commands under Measured Behavior | Run at `1cdc578bc`: 408 pictures (405 stable, 3 moving); `DesignSystemConventionTests` failed with 11 issues, plain 44 against a baseline of 33, duration 6 against 4, 31 baseline findings in all |
| Strict validation of this packet | See the report of the packet commit |
| Build, tests, measurements and pictures | Not run, nothing is built |

Paperwork pass on 2026-12-28 against the current tree and the joined runs joined-36 (10,046 tests at 24a7e1c93) and joined-34 (at d994873de).

- DesignSystemConventionTests passed in joined-36 (tests-3.log rc=0), app/native/tests/transcriber-tests/design-system-convention-tests.swift:14.
- Budget boxes stay open. PerformanceBudgetTests stands in neither joined run.
- Boxes that need a person stay open. They name the operator try, the drawing review, a keyboard try, a VoiceOver pass or a real device, as the row says.
- Strict validation ran in this pass with the strict validate script. Its result stands in the phase commit.

<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. Pictures do not show timing, and may miss hover, layer and window order states; those carry value tables instead.
2. An exception list with reasons may remain at the end; zero means no unexplained raw value.
<!-- /ANCHOR:limitations -->

---

---

## Step 0 Start Line: 27 December 2026

This section is the start line for step 4. Steps 1 and 2 stand from earlier commits on this branch, joined into the head measured here (`3cc2b8232`, the joined version with all 31 pages). Nothing in this step changes app code. The only code-side changes are the ratchet baseline, the plain allowlist and its reasons, one pinned baseline count in the convention suite, and the widened scan now reading its baseline rows.

### Baseline corrections

The convention suite was run on the joined head before any correction (`DesignSystemConventionTests`, 28 tests, 0 issues). Its printed counts are the truth the rows now record. Every old ratchet row that had fallen was lowered to today's count, and no row rose:

| Rule | Baseline before | Today | Row change |
|---|---:|---:|---|
| plain | 41 | 40 | `design-system/organisms/date-field.swift` 4 to 3, the only plain row that moved |
| focusRing | 4 | 3 | Row for `design-system/organisms/sidebar-view.swift` removed, 1 to 0 |
| opacity | 11 | 8 | Row for `meetings-today-overview.swift` removed, 3 to 0 |
| cornerConstant | 18 | 16 | Rows for `global-search-layout.swift` and `person-voice-detail-view.swift` removed, 1 to 0 each |

Every other old row already stood at today's count. The suite test that pins the date-field plain row now expects 3, matching the corrected row. No check was widened, removed or weakened.

The baseline now also takes the widened checker counts once. The twelve widened rules stand in the same file with today's count per file (710 hits in 161 drawing files, plus 14 dead roles in 3 token files), and the widened scan tests its counts against those rows, so a widened count may fall but never rise. Counts that rose since the step 1 and step 2 branch measured them (report of that step, 24 pages) are named in the lane report with their file. In short: `layer` rose in `chat-page-view.swift` (0 to 1), `chat-window-controller.swift` (1 to 2), `folders-page.swift` (0 to 2), `meeting-detail-view.swift` (2 to 3), `meetings-timeline-view.swift` (0 to 1) and `settings-page.swift` (0 to 1), and fell in `meetings-view.swift` (5 to 3). `strokeWidth` rose in `chat-docked-column.swift` and `chat-note-suggestion.swift` (0 to 1 each). `stepValue` rose in `agent-terminal-screen.swift` (2 to 3), `design-system/molecules/pane-divider.swift` (2 to 3), `design-system/organisms/folder-tree-row.swift` (0 to 1), `meeting-speaker-lanes.swift` (0 to 2), `meetings-timeline-view.swift` (0 to 2) and `models-compare-view.swift` (0 to 1), and fell in `meetings-view.swift` (3 to 0). `localOpacity` rose in `meeting-speaker-lanes.swift` and `meetings-timeline-view.swift` (0 to 2 each) and fell in `calendar-page-view.swift` and `design-system/molecules/event-card.swift` (3 to 1 each). `deprecated` rose in `design-system/organisms/folder-tree-row.swift` (0 to 1) and fell in `design-system/organisms/meetings-folder-browser.swift` (3 to 2). `fontCall` fell in `models-view.swift` (1 to 0) and `motion` fell in `meeting-recorder-view.swift` and `shortcuts-view.swift` (1 to 0 each). `hex`, `systemColor`, `alpha`, `layerShadow` and `deadToken` totals did not move.

Plain allowlist. The allowlist held 45 entries. Sixteen entries named files with no `.buttonStyle(.plain)` site today, so they were stale and are removed: `chat-popover-chrome.swift`, `failed-dictations-view.swift`, `feature-tour-view.swift`, `meeting-chat-view.swift`, `meeting-participants-view.swift`, `meeting-screen-source-picker.swift`, `meeting-templates-manager-view.swift`, `meeting-templates-view.swift`, `design-system/molecules/attachment.swift`, `design-system/molecules/attachment-preview.swift`, `design-system/molecules/source-passage.swift`, `design-system/molecules/segmented-control.swift`, `meetings-view.swift`, `onboarding-view.swift`, `people-table.swift` and `settings-page.swift`. Each file was checked for the exact string `.buttonStyle(.plain)` and holds none. The 29 entries that remain are exactly the 29 files with plain sites today (40 sites). Eleven reasons were corrected site by site because the site no longer does what the old reason said: `chat-settings-inspector.swift`, `dictionary-browser-views.swift`, `dictionary-view.swift`, `local-storage-usage-view.swift`, `meeting-notes-view.swift`, `meeting-speaker-assignment-view.swift`, `design-system/organisms/meetings-folder-browser.swift`, `search-results-view.swift`, `design-system/organisms/side-panel.swift`, `transcript-bubble.swift` and `design-system/organisms/date-field.swift`. The other 18 reasons were read against their sites and stand as they were.

### Lane assignment rules and totals

One owner per file. A file with a finding in either checker stands in exactly one lane, with its count per rule and every site it must settle, so a lane builder needs no second search. A line may appear twice in a site list when it carries two counted numbers. The widened scope reads 362 drawing files. Of those, 161 hold a widened finding. Seven more files hold only an old ratchet finding with no widened hit (`chat-settings-inspector.swift`, `design-system/molecules/message.swift`, `design-system/organisms/calendar-heatmap.swift`, `design-system/organisms/person-card.swift`, `design-system/organisms/side-panel.swift`, `dictionary-review-view.swift`, `meeting-chat-draft-view.swift`), so the lane list holds 168 files. Two places with findings stand in no lane, by the plan rules: `overlay-artwork/compositions.swift` holds 2 old `focusRing` hits and the overlay artwork keeps its own rules, and the 14 dead roles are counted in their declaring token files (`theme.swift` 10, `motion.swift` 3, `fluid.swift` 1), which lanes never touch. Every file with a finding is accounted for: 168 lane files, one overlay file, three token files.

Assignment follows plan step 4 precedence, in this order, first match wins:

1. Lane A: `floating-indicator-controller.swift` only.
2. Lane B: a `notch-`, `floating-meeting-`, `recording-island` or `computer-use-` file anywhere, a `dictation-indicator` or `recording-indicator` file outside the design-system tier folders, an accessibility permission guide file, `meeting-notification-controller.swift`, or `dictionary-suggestion-prompt-controller.swift`.
3. Lane C: a file under `design-system/atoms/`, `design-system/molecules/` or `design-system/organisms/`, or `control-styles.swift`.
4. Lane F by subject: a `meeting-templates-` or `templates-` file, or a file with `export` in its name, or `speaker-print-accumulator.swift`. The plan glob `templates-*` matches no file today, so the templates pages are the `meeting-templates-` files. Export and print files stand in F, as the plan names them, ahead of the `meeting-` pattern in lane D.
5. Lane D: a `meetings-`, `meeting-`, `calendar-` or `today-` file.
6. Lane E: a `settings-`, `models-`, `shortcuts-`, `onboarding-`, `about-`, `dashboard-` or `sidebar-` file.
7. Lane F: everything else.

Lane F was the largest by file count (61 files with findings), so it is split by file into F1 and F2. Files went in descending hit order to the half with fewer hits, ties by name, each file whole. The halves stand at 30 and 31 files and 107 hits each. Lane C stands whole as the plan sets it, at 59 files and 272 hits.

| Lane | Files | Widened hits | Old hits | Total hits |
|---|---:|---:|---:|---:|
| A | 1 | 100 | 6 | 106 |
| B | 10 | 48 | 0 | 48 |
| C | 59 | 226 | 46 | 272 |
| D | 24 | 77 | 23 | 100 |
| E | 13 | 85 | 19 | 104 |
| F1 | 30 | 99 | 8 | 107 |
| F2 | 31 | 75 | 32 | 107 |
| **Total** | **168** | **710** | **134** | **844** |

Five repairs run beside this step and join after it (panel edges of Desk, Timeline and Folders, speed of Chat and Terminal, `meeting-templates-blocks-view.swift`, single failures in tests, Timeline, Insights and Templates, and window resize). Their files stand in these lanes today (`meeting-templates-blocks-view.swift` in F1, `meetings-timeline-view.swift` and `meetings-view.swift` in D, `folders-page.swift` and `insights-view.swift` in F1, `zoom.swift` in F2). The count command in the lane report is repeated after they join, and a lane builder re-measures its files before it starts.

### Lanes A to F2

#### Lane A: floating-indicator-controller.swift only

One file, the largest single file. It keeps actual size, so its roles come through the fixed forms.

| File | alpha | fontCall | freeFont | hex | layer | layerShadow | motion | stepValue | strokeWidth | systemColor | Total |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `floating-indicator-controller.swift` | 40 | 6 | 6 | 15 | 4 | 2 | 4 | 21 | 6 | 2 | 106 |
| **Lane total** | **40** | **6** | **6** | **15** | **4** | **2** | **4** | **21** | **6** | **2** | **106** |

Sites this lane must settle (file and line, rule, code as it stands):

- `floating-indicator-controller.swift`
  - line 262 [alpha] `NSColor.black.withAlphaComponent(0.97).setFill()`
  - line 262 [systemColor] `NSColor.black.withAlphaComponent(0.97).setFill()`
  - line 265 [strokeWidth] `pillPath.lineWidth = 1`
  - line 1305 [strokeWidth] `contentView.layer?.borderWidth = 1.0`
  - line 1344 [alpha] `iconLabel.animator().alphaValue = 1`
  - line 1345 [fontCall] `iconLabel.font = NSFont.systemFont(ofSize: 14, weight: .bold)`
  - line 1345 [freeFont] `iconLabel.font = NSFont.systemFont(ofSize: 14, weight: .bold)`
  - line 1484 [layer] `panel.level = .statusBar`
  - line 1493 [motion] `context.duration = 0.16`
  - line 1498 [alpha] `panel.animator().alphaValue = 1.0`
  - line 1501 [alpha] `contentView.layer?.backgroundColor = NSColor.colorWith(hex: TranscriberTheme.surfacePrimaryHex, alpha: 0.92).cgColor`
  - line 1502 [strokeWidth] `contentView.layer?.borderWidth = 1.0`
  - line 1504 [alpha] `contentView.layer?.borderColor = NSColor.transcriberHex(TranscriberTheme.infoHex).withAlphaComponent(0.7).cgColor`
  - line 1507 [alpha] `iconLabel.animator().alphaValue = 1`
  - line 1509 [fontCall] `iconLabel.font = NSFont.systemFont(ofSize: 18, weight: .heavy)`
  - line 1509 [freeFont] `iconLabel.font = NSFont.systemFont(ofSize: 18, weight: .heavy)`
  - line 1558 [alpha] `showNotice(message, icon: icon, duration: duration, background: NSColor.colorWith(hex: 0xFFC531, alpha: 0.92), preferNotch: preferNotch)`
  - line 1558 [hex] `showNotice(message, icon: icon, duration: duration, background: NSColor.colorWith(hex: 0xFFC531, alpha: 0.92), preferNotch: preferNotch)`
  - line 1562 [alpha] `showNotice(message, icon: "✓", duration: duration, background: NSColor.colorWith(hex: 0x59D499, alpha: 0.92), preferNotch: preferNotch)`
  - line 1562 [hex] `showNotice(message, icon: "✓", duration: duration, background: NSColor.colorWith(hex: 0x59D499, alpha: 0.92), preferNotch: preferNotch)`
  - line 1625 [motion] `context.duration = 0.18`
  - line 1630 [alpha] `panel.animator().alphaValue = 1.0`
  - line 1634 [strokeWidth] `contentView.layer?.borderWidth = 1.0`
  - line 1635 [alpha] `contentView.layer?.borderColor = NSColor.colorWith(hex: 0xFFFFFF, alpha: 0.24).cgColor`
  - line 1635 [hex] `contentView.layer?.borderColor = NSColor.colorWith(hex: 0xFFFFFF, alpha: 0.24).cgColor`
  - line 1640 [fontCall] `iconLabel.font = NSFont.systemFont(ofSize: 14, weight: .bold)`
  - line 1640 [freeFont] `iconLabel.font = NSFont.systemFont(ofSize: 14, weight: .bold)`
  - line 1642 [alpha] `iconLabel.textColor = NSColor.colorWith(hex: 0x1A140D, alpha: 0.95)`
  - line 1642 [hex] `iconLabel.textColor = NSColor.colorWith(hex: 0x1A140D, alpha: 0.95)`
  - line 1648 [alpha] `textLabel.textColor = NSColor.colorWith(hex: 0x1A140D, alpha: 0.95)`
  - line 1648 [hex] `textLabel.textColor = NSColor.colorWith(hex: 0x1A140D, alpha: 0.95)`
  - line 1650 [alpha] `textLabel.animator().alphaValue = 1`
  - line 1665 [fontCall] `? max(24, ceil((icon as NSString).size(withAttributes: [.font: NSFont.systemFont(ofSize: 14, weight: .bold)]).width) + 2)`
  - line 1665 [freeFont] `? max(24, ceil((icon as NSString).size(withAttributes: [.font: NSFont.systemFont(ofSize: 14, weight: .bold)]).width) + 2)`
  - line 1714 [stepValue] `let spinnerSize: CGFloat = 16`
  - line 1715 [stepValue] `let gap: CGFloat = 8`
  - line 1716 [stepValue] `let horizontalPadding: CGFloat = 16`
  - line 1730 [alpha] `tintLayer?.backgroundColor = NSColor.colorWith(hex: TranscriberTheme.surfacePrimaryHex, alpha: 0.72).cgColor`
  - line 1734 [motion] `context.duration = 0.18`
  - line 1739 [alpha] `panel.animator().alphaValue = 1.0`
  - line 1743 [strokeWidth] `contentView.layer?.borderWidth = 1.0`
  - line 1744 [alpha] `contentView.layer?.borderColor = NSColor.colorWith(hex: 0xFFFFFF, alpha: 0.16).cgColor`
  - line 1744 [hex] `contentView.layer?.borderColor = NSColor.colorWith(hex: 0xFFFFFF, alpha: 0.16).cgColor`
  - line 1760 [alpha] `textLabel.textColor = NSColor.colorWith(hex: 0xFFFFFF, alpha: 0.82)`
  - line 1760 [hex] `textLabel.textColor = NSColor.colorWith(hex: 0xFFFFFF, alpha: 0.82)`
  - line 1768 [alpha] `textLabel.animator().alphaValue = 1`
  - line 1775 [stepValue] `let spinnerSize: CGFloat = 16`
  - line 1776 [stepValue] `let gap: CGFloat = 8`
  - line 1777 [stepValue] `let horizontalPadding: CGFloat = 16`
  - line 2044 [alpha] `panel.alphaValue = 1`
  - line 2069 [layer] `panel.level = .floating`
  - line 2297 [systemColor] `.foregroundColor: insertionStopReason == nil ? NSColor.white : NSColor.transcriberHex(TranscriberTheme.warningTextHex),`
  - line 2484 [layerShadow] `cornerRadius: bar.cornerRadius, shadowOpacity: bar.shadowOpacity,`
  - line 2487 [layerShadow] `shadowComponents: bar.shadowColor?.components))`
  - line 2540 [stepValue] `let gap: CGFloat = 6`
  - line 2603 [alpha] `? NSColor.colorWith(hex: TranscriberTheme.backgroundRaisedHex, alpha: 1).cgColor`
  - line 2604 [alpha] `: NSColor.colorWith(hex: 0x696969, alpha: 0.82).cgColor`
  - line 2604 [hex] `: NSColor.colorWith(hex: 0x696969, alpha: 0.82).cgColor`
  - line 2613 [alpha] `mic.alphaValue = 1`
  - line 2689 [alpha] `mic.alphaValue = 1`
  - line 2699 [stepValue] `let textHeight: CGFloat = 16`
  - line 2723 [fontCall] `textLabel.font = NSFont.monospacedSystemFont(ofSize: 11, weight: .semibold)`
  - line 2723 [freeFont] `textLabel.font = NSFont.monospacedSystemFont(ofSize: 11, weight: .semibold)`
  - line 2727 [alpha] `textLabel.alphaValue = 1`
  - line 2760 [stepValue] `let gap: CGFloat = 6`
  - line 2761 [stepValue] `let horizontalPadding: CGFloat = 14`
  - line 2780 [alpha] `textLabel?.alphaValue = 1`
  - line 2790 [alpha] `textLabel.alphaValue = 1`
  - line 2832 [stepValue] `let gap: CGFloat = 8`
  - line 2833 [stepValue] `let horizontalPadding: CGFloat = 16`
  - line 2834 [stepValue] `let verticalPadding: CGFloat = 12`
  - line 2874 [alpha] `leadingIcon.animator().alphaValue = 1`
  - line 2876 [alpha] `textLabel.animator().alphaValue = 1`
  - line 2879 [alpha] `leadingIcon.alphaValue = 1`
  - line 2881 [alpha] `textLabel.alphaValue = 1`
  - line 2888 [layer] `panel.level = .floating`
  - line 2912 [fontCall] `iconLabel.font = NSFont.systemFont(ofSize: 14, weight: .bold)`
  - line 2912 [freeFont] `iconLabel.font = NSFont.systemFont(ofSize: 14, weight: .bold)`
  - line 2937 [layer] `panel?.level = .floating`
  - line 3022 [alpha] `tint.backgroundColor = NSColor.colorWith(hex: TranscriberTheme.surfacePrimaryHex, alpha: 0.44).cgColor`
  - line 3038 [alpha] `iconBackground.backgroundColor = NSColor.colorWith(hex: TranscriberTheme.backgroundRaisedHex, alpha: 1).cgColor`
  - line 3040 [strokeWidth] `iconBackground.borderWidth = 1`
  - line 3127 [stepValue] `let inset: CGFloat = 8`
  - line 3322 [stepValue] `let inset: CGFloat = 2`
  - line 3335 [motion] `bounce.duration = 0.16`
  - line 3350 [hex] `.colorWith(hex: 0xFFFFFF, alpha: isHovered ? 0.14 : 0.22),`
  - line 3353 [alpha] `.colorWith(hex: 0xFFFFFF, alpha: 0.75),`
  - line 3353 [hex] `.colorWith(hex: 0xFFFFFF, alpha: 0.75),`
  - line 3354 [alpha] `.colorWith(hex: 0xFFFFFF, alpha: 0.75),`
  - line 3354 [hex] `.colorWith(hex: 0xFFFFFF, alpha: 0.75),`
  - line 3358 [alpha] `return (.clear, .colorWith(hex: 0xFFFFFF, alpha: 0.16), "", "", .white, .white, 1.0)`
  - line 3358 [hex] `return (.clear, .colorWith(hex: 0xFFFFFF, alpha: 0.16), "", "", .white, .white, 1.0)`
  - line 3361 [alpha] `.clear, .colorWith(hex: 0xFFFFFF, alpha: 0.16),`
  - line 3361 [hex] `.clear, .colorWith(hex: 0xFFFFFF, alpha: 0.16),`
  - line 3368 [alpha] `.clear, .colorWith(hex: 0xFFFFFF, alpha: 0.16),`
  - line 3368 [hex] `.clear, .colorWith(hex: 0xFFFFFF, alpha: 0.16),`
  - line 3370 [alpha] `.white, .colorWith(hex: 0xFFFFFF, alpha: 0.82), 1.0`
  - line 3370 [hex] `.white, .colorWith(hex: 0xFFFFFF, alpha: 0.82), 1.0`
  - line 3418 [stepValue] `let horizontalPadding: CGFloat = 12`
  - line 3447 [alpha] `textLabel.animator().alphaValue = 1`
  - line 3452 [alpha] `textLabel.alphaValue = 1`
  - line 3528 [stepValue] `let gap: CGFloat = 6`
  - line 3529 [stepValue] `let horizontalPadding: CGFloat = 14`
  - line 3545 [stepValue] `let gap: CGFloat = 8`
  - line 3546 [stepValue] `let horizontalPadding: CGFloat = 16`
  - line 3547 [stepValue] `let verticalPadding: CGFloat = 12`

#### Lane B: floating surfaces, guides and the two strip controllers

The notch, meeting pill, recording island, computer use and dictation surfaces, the accessibility guide, and the notification and dictionary suggestion controllers. A `notch-` file inside a design-system folder stands here by the precedence rule in plan step 4.

| File | alpha | layer | layerShadow | localOpacity | motion | stepValue | strokeWidth | systemColor | Total |
|---|---|---|---|---|---|---|---|---|---|
| `accessibility-permission-guide-controller.swift` | · | 1 | · | · | 1 | 2 | 3 | · | 7 |
| `computer-use-cursor-overlay.swift` | 1 | 1 | · | · | · | · | 1 | · | 3 |
| `design-system/organisms/notch-instruction.swift` | · | · | · | 1 | · | 4 | · | · | 5 |
| `dictionary-suggestion-prompt-controller.swift` | 1 | 1 | · | · | 1 | · | 1 | · | 4 |
| `floating-meeting-transcript-panel.swift` | 1 | · | · | · | · | 1 | · | · | 2 |
| `meeting-notification-controller.swift` | 1 | 1 | · | · | 1 | 1 | · | · | 4 |
| `notch-completion-outline.swift` | · | · | · | · | 1 | · | 1 | · | 2 |
| `notch-indicator-controller.swift` | · | 2 | 12 | · | 1 | 1 | · | 1 | 17 |
| `notch-instruction-preview.swift` | · | · | · | · | 1 | · | · | · | 1 |
| `recording-island.swift` | · | · | · | · | · | 3 | · | · | 3 |
| **Lane total** | **4** | **6** | **12** | **1** | **6** | **12** | **6** | **1** | **48** |

Sites this lane must settle (file and line, rule, code as it stands):

- `accessibility-permission-guide-controller.swift`
  - line 526 [layer] `panel.level = NSWindow.Level(rawValue: NSWindow.Level.floating.rawValue + 1)`
  - line 603 [stepValue] `static let captionSize: CGFloat = 12`
  - line 604 [stepValue] `static let bodySize: CGFloat = 14`
  - line 661 [strokeWidth] `.stroke(TranscriberTheme.surfaceBorder, lineWidth: 1)`
  - line 683 [motion] `withAnimation(.easeInOut(duration: 0.72).repeatForever(autoreverses: true)) {`
  - line 701 [strokeWidth] `style: StrokeStyle(lineWidth: 2, dash: [7, 5])`
  - line 734 [strokeWidth] `.stroke(TranscriberTheme.surfaceBorder, lineWidth: 1)`
- `computer-use-cursor-overlay.swift`
  - line 91 [alpha] `TranscriberTheme.nsHex(TranscriberTheme.infoHex).withAlphaComponent(0.16).setFill()`
  - line 95 [strokeWidth] `ring.lineWidth = 3`
  - line 113 [layer] `panel.level = .statusBar`
- `design-system/organisms/notch-instruction.swift`
  - line 535 [stepValue] `static let verticalPadding: CGFloat = 10`
  - line 538 [localOpacity] `static let accentBorderOpacity: Double = 0.5`
  - line 540 [stepValue] `static let instructionSize: CGFloat = 13`
  - line 541 [stepValue] `static let toolResultSize: CGFloat = 12`
  - line 543 [stepValue] `static let reviewLeadSize: CGFloat = 13`
- `dictionary-suggestion-prompt-controller.swift`
  - line 73 [layer] `panel.level = .floating`
  - line 219 [motion] `context.duration = 0.2`
  - line 230 [alpha] `panel.alphaValue = 1`
  - line 371 [strokeWidth] `.strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1)`
- `floating-meeting-transcript-panel.swift`
  - line 17 [stepValue] `static let screenInset: CGFloat = 8`
  - line 454 [alpha] `.background(TranscriberTheme.backgroundRaised.opacity(0.94))`
- `meeting-notification-controller.swift`
  - line 194 [stepValue] `let margin: CGFloat = 16`
  - line 215 [layer] `panel.level = .screenSaver`
  - line 235 [alpha] `panel.alphaValue = 1`
  - line 561 [motion] `ctx.duration = 0.2`
- `notch-completion-outline.swift`
  - line 41 [motion] `animation.duration = 0.65`
  - line 73 [strokeWidth] `shape.lineWidth = 2`
- `notch-indicator-controller.swift`
  - line 480 [layer] `panel.level = .statusBar`
  - line 709 [layer] `panel.level = .statusBar`
  - line 925 [systemColor] `.foregroundStyle(cursorInsertionStopped ? TranscriberTheme.warningText : Color.primary)`
  - line 1056 [motion] `withAnimation(.easeOut(duration: 1.2)) { edgeIntensity = 0.18 }`
  - line 1126 [layerShadow] `bar.shadowRadius = 3`
  - line 1127 [layerShadow] `bar.shadowOffset = .zero`
  - line 1141 [layerShadow] `bar.shadowColor = accent.cgColor`
  - line 1215 [layerShadow] `shadowOpacity: bar.shadowOpacity, opacity: bar.opacity, isHidden: true,`
  - line 1217 [layerShadow] `shadowComponents: bar.shadowColor?.components))`
  - line 1236 [layerShadow] `shadowOpacity: Float(amplitude * 0.2), opacity: bar.opacity, isHidden: false,`
  - line 1238 [layerShadow] `shadowComponents: bar.shadowColor?.components))`
  - line 1252 [layerShadow] `shadowOpacity: bar.shadowOpacity, opacity: bar.opacity, isHidden: true,`
  - line 1254 [layerShadow] `shadowComponents: bar.shadowColor?.components))`
  - line 1270 [layerShadow] `shadowOpacity: Float(amplitude * 0.25), opacity: bar.opacity, isHidden: false,`
  - line 1272 [layerShadow] `shadowComponents: bar.shadowColor?.components))`
  - line 1290 [layerShadow] `bar.shadowOpacity = candidate.shadowOpacity`
  - line 1303 [stepValue] `static let waveformInset: CGFloat = 8`
- `notch-instruction-preview.swift`
  - line 124 [motion] `.animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: expanded)`
- `recording-island.swift`
  - line 37 [stepValue] `static let lineSize: CGFloat = 12`
  - line 38 [stepValue] `static let titleSize: CGFloat = 11`
  - line 39 [stepValue] `static let statusSize: CGFloat = 11`

#### Lane C: design-system atoms, molecules and organisms, and control-styles.swift

The three tier folders and `control-styles.swift`, except the `notch-` files lane B owns. The sidebar view stands here, not in lane E, because it sits in the organisms folder.

| File | alpha | cornerConstant | deprecated | focusRing | fontCall | freeFont | freeRem | layer | localOpacity | opacity | plain | prefixedRem | radiusArgument | shadow | shorthandColor | stepValue | strokeWidth | Total |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `control-styles.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 1 | 1 |
| `design-system/atoms/avatar.swift` | · | · | 1 | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 1 |
| `design-system/atoms/button-style.swift` | 1 | · | · | · | · | · | · | · | · | 1 | · | · | · | · | · | · | 2 | 4 |
| `design-system/atoms/field-style.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 2 | · | 2 |
| `design-system/atoms/key-cap.swift` | · | 2 | 1 | · | · | · | · | · | · | · | · | · | · | · | · | 8 | 2 | 13 |
| `design-system/atoms/screen-control-styles.swift` | · | · | · | · | · | · | · | · | 1 | · | · | · | · | · | · | · | · | 1 |
| `design-system/atoms/shimmer.swift` | 1 | · | · | · | · | · | · | · | 1 | 1 | · | · | · | · | · | · | · | 3 |
| `design-system/atoms/switch-style.swift` | · | · | 2 | · | · | · | · | · | · | 1 | · | · | 1 | 1 | · | 1 | · | 6 |
| `design-system/molecules/activity-row.swift` | · | · | · | · | 2 | 2 | 4 | · | · | · | · | · | · | · | · | · | · | 8 |
| `design-system/molecules/attachment-preview.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 1 | 1 |
| `design-system/molecules/attachment.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 1 | 1 |
| `design-system/molecules/capture-mode-switch.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 3 | 1 | 4 |
| `design-system/molecules/choice-chip.swift` | · | · | · | · | · | · | · | · | · | · | 1 | · | · | · | · | · | 1 | 2 |
| `design-system/molecules/disclosure.swift` | · | · | · | · | · | · | · | · | · | · | 1 | · | · | · | · | 2 | · | 3 |
| `design-system/molecules/empty-state.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 1 | · | 1 |
| `design-system/molecules/event-card.swift` | · | · | · | · | · | · | · | · | 1 | · | · | · | · | · | · | · | · | 1 |
| `design-system/molecules/form-parts.swift` | · | · | 1 | · | · | · | · | · | · | · | 2 | · | · | · | · | 1 | · | 4 |
| `design-system/molecules/line-numbered-editor.swift` | · | · | · | · | 3 | · | · | · | · | · | · | · | · | · | · | 3 | · | 6 |
| `design-system/molecules/list-row.swift` | · | · | 9 | · | · | · | · | · | · | · | · | · | · | · | · | 14 | 1 | 24 |
| `design-system/molecules/menu-label.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 1 | · | 1 |
| `design-system/molecules/message.swift` | · | · | · | · | · | · | 4 | · | · | · | · | · | · | · | · | · | · | 4 |
| `design-system/molecules/notice.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 1 | 2 | 3 |
| `design-system/molecules/pane-divider.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 3 | · | 3 |
| `design-system/molecules/pane-header.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 8 | · | 8 |
| `design-system/molecules/scope-chip.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 1 | · | 1 |
| `design-system/molecules/search-bar.swift` | · | · | 2 | · | · | · | · | · | · | · | 1 | · | · | · | · | · | · | 3 |
| `design-system/molecules/section-header.swift` | · | · | 2 | · | · | · | · | · | · | · | 1 | · | · | · | · | · | · | 3 |
| `design-system/molecules/segmented-control.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 2 | 2 |
| `design-system/molecules/selectable-card.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 1 | 1 |
| `design-system/molecules/setup-steps.swift` | · | · | 4 | · | · | · | · | · | · | · | 1 | · | · | · | · | 26 | · | 31 |
| `design-system/molecules/source-passage.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 1 | 1 |
| `design-system/molecules/stat-strip.swift` | · | · | · | · | · | · | · | 1 | · | · | · | · | · | · | · | · | · | 1 |
| `design-system/molecules/tool.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 1 | 1 |
| `design-system/molecules/toolbar-tabs.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 5 | · | 5 |
| `design-system/molecules/underline-tabs.swift` | · | · | 1 | · | · | · | · | · | · | · | · | · | · | · | · | 2 | 1 | 4 |
| `design-system/organisms/action-bar.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 9 | · | 9 |
| `design-system/organisms/action-panel.swift` | · | · | · | · | · | · | · | · | · | · | 2 | · | · | · | · | · | 1 | 3 |
| `design-system/organisms/bar-chart.swift` | · | 1 | · | · | · | · | · | 1 | · | · | · | · | · | · | · | 3 | · | 5 |
| `design-system/organisms/calendar-heatmap.swift` | · | · | · | · | · | · | · | · | · | · | · | 1 | · | · | · | · | · | 1 |
| `design-system/organisms/call-notice.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 3 | · | 3 |
| `design-system/organisms/card.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 1 | 1 |
| `design-system/organisms/date-field.swift` | · | 1 | · | 1 | · | · | · | · | · | · | 3 | · | · | · | · | 1 | 2 | 8 |
| `design-system/organisms/detail-pane.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 1 | · | 1 |
| `design-system/organisms/editable-table.swift` | · | · | · | · | · | · | · | · | · | · | 3 | · | · | · | · | · | 1 | 4 |
| `design-system/organisms/folder-tree-row.swift` | · | · | 1 | · | · | · | · | · | · | · | · | · | · | · | · | 1 | · | 2 |
| `design-system/organisms/item-context-menu.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 2 | 1 | 3 |
| `design-system/organisms/markdown-layout.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 1 | 1 | 2 |
| `design-system/organisms/markdown-response.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 3 | · | 3 |
| `design-system/organisms/meeting-model-control.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 1 | · | 1 |
| `design-system/organisms/meeting-now-overlay.swift` | · | 1 | · | · | · | · | · | · | · | · | · | · | · | · | · | 5 | 1 | 7 |
| `design-system/organisms/meetings-folder-browser.swift` | · | 1 | 2 | · | · | · | · | · | · | · | 1 | · | · | · | 1 | 3 | 3 | 11 |
| `design-system/organisms/menu-panel.swift` | · | 1 | · | · | · | · | · | · | · | · | · | · | · | · | · | 7 | · | 8 |
| `design-system/organisms/person-card.swift` | · | · | · | · | · | · | · | · | · | · | 1 | · | · | · | · | · | · | 1 |
| `design-system/organisms/player-controls.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 1 | · | 1 |
| `design-system/organisms/quill-answer-panel.swift` | · | 1 | · | · | · | · | · | · | · | · | · | · | · | · | · | 5 | · | 6 |
| `design-system/organisms/recording-indicator-picker.swift` | · | · | 1 | · | · | · | · | · | · | · | 1 | · | · | · | · | 7 | 2 | 11 |
| `design-system/organisms/setting-row.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 15 | · | 15 |
| `design-system/organisms/side-panel.swift` | · | · | · | · | · | · | · | · | · | · | 1 | · | · | · | · | · | · | 1 |
| `design-system/organisms/sidebar-view.swift` | · | 1 | · | · | · | · | · | · | 1 | · | · | · | · | · | · | 5 | · | 7 |
| **Lane total** | **2** | **9** | **27** | **1** | **5** | **2** | **8** | **2** | **4** | **3** | **19** | **1** | **1** | **1** | **1** | **155** | **31** | **272** |

Sites this lane must settle (file and line, rule, code as it stands):

- `control-styles.swift`
  - line 160 [strokeWidth] `.strokeBorder(TranscriberTheme.textSecondary, lineWidth: 1)`
- `design-system/atoms/avatar.swift`
  - line 37 [deprecated] `.background(isUnknown ? Color.clear : TranscriberTheme.listIron, in: Circle())`
- `design-system/atoms/button-style.swift`
  - line 326 [strokeWidth] `face.strokeBorder(rimColor, lineWidth: 1)`
  - line 348 [alpha] `kind == .destructiveTinted ? TranscriberTheme.recording.opacity(0.2) : TranscriberTheme.surfaceBorder,`
  - line 348 [opacity] `kind == .destructiveTinted ? TranscriberTheme.recording.opacity(0.2) : TranscriberTheme.surfaceBorder,`
  - line 349 [strokeWidth] `lineWidth: 1`
- `design-system/atoms/field-style.swift`
  - line 33 [stepValue] `static let leadingSymbolSize: CGFloat = 18`
  - line 35 [stepValue] `static let contentSpacing: CGFloat = 8`
- `design-system/atoms/key-cap.swift`
  - line 26 [stepValue] `static let chipSize: CGFloat = 12`
  - line 27 [cornerConstant] `static let chipCornerRadius: CGFloat = 6`
  - line 27 [stepValue] `static let chipCornerRadius: CGFloat = 6`
  - line 28 [stepValue] `static let chipVerticalPadding: CGFloat = 3`
  - line 29 [stepValue] `static let chipHorizontalPadding: CGFloat = 6`
  - line 31 [cornerConstant] `static let previewCornerRadius: CGFloat = 8`
  - line 31 [stepValue] `static let previewCornerRadius: CGFloat = 8`
  - line 36 [stepValue] `static let previewNameSize: CGFloat = 11`
  - line 38 [stepValue] `static let previewTopPadding: CGFloat = 5`
  - line 39 [stepValue] `static let previewHorizontalPadding: CGFloat = 8`
  - line 104 [strokeWidth] `.strokeBorder(isEnabled ? TranscriberTheme.surfaceBorder : TranscriberTheme.listBorder, lineWidth: 1)`
  - line 130 [strokeWidth] `.strokeBorder(isEnabled ? TranscriberTheme.surfaceBorder : TranscriberTheme.listBorder, lineWidth: 1)`
  - line 160 [deprecated] `.fill(isPressed ? TranscriberTheme.listAsh`
- `design-system/atoms/screen-control-styles.swift`
  - line 306 [localOpacity] `var overlayOpacity: Double = 0`
- `design-system/atoms/shimmer.swift`
  - line 40 [alpha] `colors: [.clear, .primary.opacity(0.38), .clear],`
  - line 40 [opacity] `colors: [.clear, .primary.opacity(0.38), .clear],`
  - line 72 [localOpacity] `private static let bandOpacity: Double = 0.07`
- `design-system/atoms/switch-style.swift`
  - line 36 [deprecated] `static let compactKnobOffHex = TranscriberTheme.listAshHex`
  - line 38 [stepValue] `static let minimumHitExtent: CGFloat = 24`
  - line 121 [deprecated] `.fill(size == .compact && !isOn ? TranscriberTheme.listAsh : TranscriberTheme.textPrimary)`
  - line 125 [opacity] `.shadow(color: TranscriberTheme.shadow.opacity(size == .compact ? 0 : 0.3),`
  - line 125 [shadow] `.shadow(color: TranscriberTheme.shadow.opacity(size == .compact ? 0 : 0.3),`
  - line 126 [radiusArgument] `radius: rem(1), y: rem(0.5))`
- `design-system/molecules/activity-row.swift`
  - line 37 [freeRem] `HStack(alignment: .top, spacing: theme.metric(8)) {`
  - line 38 [freeRem] `stateIndicator.frame(width: theme.metric(16), height: theme.metric(16)).accessibilityHidden(true)`
  - line 38 [freeRem] `stateIndicator.frame(width: theme.metric(16), height: theme.metric(16)).accessibilityHidden(true)`
  - line 39 [freeRem] `VStack(alignment: .leading, spacing: theme.metric(3)) {`
  - line 40 [fontCall] `Text(title).font(theme.font(size: 12, weight: .medium))`
  - line 40 [freeFont] `Text(title).font(theme.font(size: 12, weight: .medium))`
  - line 42 [fontCall] `Text(detail).font(theme.font(size: 12)).foregroundStyle(theme.muted)`
  - line 42 [freeFont] `Text(detail).font(theme.font(size: 12)).foregroundStyle(theme.muted)`
- `design-system/molecules/attachment-preview.swift`
  - line 61 [strokeWidth] `.overlay(RoundedRectangle(cornerRadius: theme.cornerMedium).stroke(theme.border, lineWidth: 1).allowsHitTesting(false))`
- `design-system/molecules/attachment.swift`
  - line 55 [strokeWidth] `.overlay(RoundedRectangle(cornerRadius: theme.cornerSmall).stroke(theme.border, lineWidth: 1).allowsHitTesting(false))`
- `design-system/molecules/capture-mode-switch.swift`
  - line 100 [stepValue] `static let namedLabelSize: CGFloat = 12`
  - line 160 [stepValue] `static let inset: CGFloat = 2`
  - line 165 [stepValue] `static let namedSpacing: CGFloat = 6`
  - line 240 [strokeWidth] `.strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1)`
- `design-system/molecules/choice-chip.swift`
  - line 42 [strokeWidth] `lineWidth: 1)`
  - line 47 [plain] `.buttonStyle(.plain)`
- `design-system/molecules/disclosure.swift`
  - line 74 [stepValue] `private static var gap: CGFloat { 8 }`
  - line 75 [stepValue] `private static var caretGlyph: CGFloat { 14 }`
  - line 101 [plain] `.buttonStyle(.plain)`
- `design-system/molecules/empty-state.swift`
  - line 112 [stepValue] `static let tightMargin: CGFloat = 16`
- `design-system/molecules/event-card.swift`
  - line 80 [localOpacity] `static let liveBorderAlpha: CGFloat = 0.45`
- `design-system/molecules/form-parts.swift`
  - line 362 [deprecated] `.foregroundStyle(TranscriberTheme.listAsh)`
  - line 374 [plain] `.buttonStyle(.plain)`
  - line 464 [plain] `.buttonStyle(.plain)`
  - line 540 [stepValue] `static let insertTagFontSize: CGFloat = 11`
- `design-system/molecules/line-numbered-editor.swift`
  - line 182 [stepValue] `static let editorFontSize: CGFloat = 13`
  - line 184 [stepValue] `static let extraLineSpacing: CGFloat = 5`
  - line 187 [stepValue] `private static let textInsetVertical: CGFloat = 12`
  - line 205 [fontCall] `let font = NSFont.monospacedSystemFont(ofSize: TranscriberTheme.textSize(editorFontSize), weight: .regular)`
  - line 218 [fontCall] `let digit = NSFont.monospacedSystemFont(ofSize: TranscriberTheme.textSize(editorFontSize), weight: .regular)`
  - line 440 [fontCall] `.font: NSFont.monospacedSystemFont(ofSize: fontSize, weight: .regular),`
- `design-system/molecules/list-row.swift`
  - line 25 [stepValue] `static let titleSize: CGFloat = 13`
  - line 30 [stepValue] `static let rowInset: CGFloat = 10`
  - line 32 [stepValue] `static let columnTextSize: CGFloat = 11`
  - line 34 [stepValue] `static let stackedTitleSize: CGFloat = 14`
  - line 62 [stepValue] `static let actionPanelPadding: CGFloat = 6`
  - line 79 [stepValue] `static let caretHitSize: CGFloat = 24`
  - line 84 [stepValue] `static var meterRadius: CGFloat { rem(4) }`
  - line 94 [stepValue] `static let setupHorizontalPadding: CGFloat = 16`
  - line 95 [stepValue] `static let setupSpacing: CGFloat = 12`
  - line 97 [stepValue] `static let setupTitleSize: CGFloat = 13`
  - line 98 [stepValue] `static let setupSubtitleSize: CGFloat = 12`
  - line 99 [stepValue] `static let setupAccessorySpacing: CGFloat = 8`
  - line 100 [stepValue] `static let setupStatusSpacing: CGFloat = 4`
  - line 102 [stepValue] `static let setupStatusSize: CGFloat = 12`
  - line 263 [strokeWidth] `.strokeBorder(TranscriberTheme.textSecondary, lineWidth: 1)`
  - line 592 [deprecated] `.foregroundStyle(ink(TranscriberTheme.listAsh))`
  - line 606 [deprecated] `.foregroundStyle(ink(TranscriberTheme.listAsh))`
  - line 779 [deprecated] `.fill(TranscriberTheme.listIron)`
  - line 859 [deprecated] `case .neutral: return TranscriberTheme.listAsh`
  - line 944 [deprecated] `.fill(TranscriberTheme.listIron)`
  - line 968 [deprecated] `.foregroundStyle(ink(TranscriberTheme.listAsh))`
  - line 975 [deprecated] `.foregroundStyle(ink(TranscriberTheme.listAsh))`
  - line 989 [deprecated] `.foregroundStyle(ink(TranscriberTheme.listAsh))`
  - line 1047 [deprecated] `case .accent, .neutral: return TranscriberTheme.listAsh`
- `design-system/molecules/menu-label.swift`
  - line 29 [stepValue] `private static let chipIndicatorSize: CGFloat = 12`
- `design-system/molecules/message.swift`
  - line 28 [freeRem] `Spacer(minLength: theme.metric(24))`
  - line 30 [freeRem] `.padding(.horizontal, theme.metric(14))`
  - line 31 [freeRem] `.padding(.vertical, theme.metric(10))`
  - line 32 [freeRem] `.background(theme.surface, in: RoundedRectangle(cornerRadius: theme.metric(14)))`
- `design-system/molecules/notice.swift`
  - line 504 [strokeWidth] `.strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1)`
  - line 586 [strokeWidth] `.strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1)`
  - line 769 [stepValue] `static let verticalPadding: CGFloat = 14`
- `design-system/molecules/pane-divider.swift`
  - line 32 [stepValue] `static let gripBottomInset: CGFloat = 2`
  - line 36 [stepValue] `static let heldPlateBottomInset: CGFloat = 8`
  - line 43 [stepValue] `static let verticalPlateInset: CGFloat = 12`
- `design-system/molecules/pane-header.swift`
  - line 15 [stepValue] `static let crumbSize: CGFloat = 12`
  - line 16 [stepValue] `static let currentCrumbSize: CGFloat = 13`
  - line 54 [stepValue] `static let titleSize: CGFloat = 24`
  - line 57 [stepValue] `static let subtitleSize: CGFloat = 14`
  - line 59 [stepValue] `static let subtitleSpacing: CGFloat = 8`
  - line 74 [stepValue] `var spacing: CGFloat = 10`
  - line 76 [stepValue] `var titleBottomPadding: CGFloat = 2`
  - line 92 [stepValue] `var titleSize: CGFloat = 15`
- `design-system/molecules/scope-chip.swift`
  - line 24 [stepValue] `static let caretSize: CGFloat = 12`
- `design-system/molecules/search-bar.swift`
  - line 407 [deprecated] `.foregroundStyle(isHovering ? TranscriberTheme.textSecondary : TranscriberTheme.listAsh)`
  - line 411 [plain] `.buttonStyle(.plain)`
  - line 528 [deprecated] `.foregroundStyle(TranscriberTheme.listAsh)`
- `design-system/molecules/section-header.swift`
  - line 57 [plain] `.buttonStyle(.plain)`
  - line 103 [deprecated] `.foregroundStyle(TranscriberTheme.listAsh)`
  - line 107 [deprecated] `.foregroundStyle(style == .prominent ? TranscriberTheme.textPrimary : TranscriberTheme.listAsh)`
- `design-system/molecules/segmented-control.swift`
  - line 184 [strokeWidth] `.strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1)`
  - line 254 [strokeWidth] `.strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1)`
- `design-system/molecules/selectable-card.swift`
  - line 81 [strokeWidth] `shape.strokeBorder(edge, lineWidth: 1)`
- `design-system/molecules/setup-steps.swift`
  - line 114 [stepValue] `static let brandSidePadding: CGFloat = 16`
  - line 115 [stepValue] `static let brandSpacing: CGFloat = 10`
  - line 117 [stepValue] `static let brandTitleSize: CGFloat = 15`
  - line 120 [stepValue] `static let setupSidePadding: CGFloat = 20`
  - line 121 [stepValue] `static let setupBottomPadding: CGFloat = 12`
  - line 122 [stepValue] `static let headerLabelSize: CGFloat = 12`
  - line 123 [stepValue] `static let headerCountSize: CGFloat = 12`
  - line 126 [stepValue] `static let rowSideMargin: CGFloat = 8`
  - line 127 [stepValue] `static let rowVerticalMargin: CGFloat = 2`
  - line 128 [stepValue] `static let rowIndicatorSize: CGFloat = 20`
  - line 129 [stepValue] `static let rowIndicatorNumberSize: CGFloat = 11`
  - line 130 [stepValue] `static let rowIndicatorCheckSize: CGFloat = 14`
  - line 131 [stepValue] `static let rowSpacing: CGFloat = 12`
  - line 132 [stepValue] `static let rowLabelSize: CGFloat = 13`
  - line 133 [stepValue] `static let privacySpacing: CGFloat = 6`
  - line 134 [stepValue] `static let privacyTopPadding: CGFloat = 16`
  - line 136 [stepValue] `static let privacyLeastGap: CGFloat = 14`
  - line 140 [stepValue] `static let privacyTitleSize: CGFloat = 12`
  - line 141 [stepValue] `static let privacyBodySize: CGFloat = 12`
  - line 143 [stepValue] `static let lockGlyphSize: CGFloat = 16`
  - line 144 [stepValue] `static let lockSpacing: CGFloat = 8`
  - line 220 [deprecated] `.foregroundStyle(TranscriberTheme.listAsh)`
  - line 274 [deprecated] `.foregroundStyle(TranscriberTheme.listAsh)`
  - line 286 [deprecated] `case .upcoming: return TranscriberTheme.listAsh`
  - line 376 [stepValue] `static let markSize: CGFloat = 20`
  - line 377 [stepValue] `static let markNumberSize: CGFloat = 11`
  - line 378 [stepValue] `static let markCheckSize: CGFloat = 14`
  - line 379 [stepValue] `static let rowSpacing: CGFloat = 12`
  - line 380 [stepValue] `static let verticalPadding: CGFloat = 2`
  - line 455 [plain] `.buttonStyle(.plain)`
  - line 488 [deprecated] `.foregroundStyle(isOpen ? TranscriberTheme.textPrimary : TranscriberTheme.listAsh)`
- `design-system/molecules/source-passage.swift`
  - line 32 [strokeWidth] `.overlay(RoundedRectangle(cornerRadius: theme.cornerTiny).stroke(theme.border, lineWidth: 1))`
- `design-system/molecules/stat-strip.swift`
  - line 244 [layer] `.zIndex(1)`
- `design-system/molecules/tool.swift`
  - line 74 [strokeWidth] `.overlay(RoundedRectangle(cornerRadius: theme.cornerMedium).stroke(theme.border, lineWidth: 1))`
- `design-system/molecules/toolbar-tabs.swift`
  - line 45 [stepValue] `static let labelSize: CGFloat = 11`
  - line 47 [stepValue] `static let tabSpacing: CGFloat = 6`
  - line 49 [stepValue] `static let distributedLabelPadding: CGFloat = 4`
  - line 59 [stepValue] `static let countTextSize: CGFloat = 11`
  - line 61 [stepValue] `static let countPadding: CGFloat = 4`
- `design-system/molecules/underline-tabs.swift`
  - line 307 [stepValue] `static let labelSize: CGFloat = 14`
  - line 310 [stepValue] `static let spacing: CGFloat = 20`
  - line 330 [deprecated] `return isSelected \|\| isHovering ? TranscriberTheme.textPrimary : TranscriberTheme.listAsh`
  - line 357 [strokeWidth] `.stroke(TranscriberTheme.surfaceBorder, lineWidth: 1).allowsHitTesting(false))`
- `design-system/organisms/action-bar.swift`
  - line 176 [stepValue] `static let horizontalPadding: CGFloat = 32`
  - line 177 [stepValue] `static let spacing: CGFloat = 12`
  - line 178 [stepValue] `static let quietSpacing: CGFloat = 8`
  - line 180 [stepValue] `static let buttonTextSize: CGFloat = 13`
  - line 181 [stepValue] `static let quietTextSize: CGFloat = 13`
  - line 182 [stepValue] `static let backArrowSize: CGFloat = 15`
  - line 183 [stepValue] `static let forwardArrowSize: CGFloat = 16`
  - line 184 [stepValue] `static let arrowSpacing: CGFloat = 8`
  - line 302 [stepValue] `static let contextRuleHeight: CGFloat = 12`
- `design-system/organisms/action-panel.swift`
  - line 1162 [strokeWidth] `.strokeBorder(TranscriberTheme.listBorder, lineWidth: 1)`
  - line 1256 [plain] `.buttonStyle(.plain)`
  - line 1709 [plain] `.buttonStyle(.plain)`
- `design-system/organisms/bar-chart.swift`
  - line 47 [layer] `self.level = level`
  - line 299 [stepValue] `static var axisLabelOffset: CGFloat { rem(5) }`
  - line 311 [stepValue] `static var tooltipOffset: CGFloat { rem(10) }`
  - line 313 [cornerConstant] `static var tooltipCornerOffset: CGFloat { rem(8) }`
  - line 313 [stepValue] `static var tooltipCornerOffset: CGFloat { rem(8) }`
- `design-system/organisms/calendar-heatmap.swift`
  - line 243 [prefixedRem] `static var todayOutlineInset: CGFloat { rem(-2) }`
- `design-system/organisms/call-notice.swift`
  - line 275 [stepValue] `static let titleSize: CGFloat = 14`
  - line 276 [stepValue] `static let messageSize: CGFloat = 13`
  - line 284 [stepValue] `static let closeSize: CGFloat = 18`
- `design-system/organisms/card.swift`
  - line 61 [strokeWidth] `.strokeBorder(border ?? TranscriberTheme.surfaceBorder, lineWidth: 1)`
- `design-system/organisms/date-field.swift`
  - line 393 [plain] `.buttonStyle(.plain)`
  - line 406 [plain] `.buttonStyle(.plain)`
  - line 459 [focusRing] `Circle().strokeBorder(TranscriberTheme.accentText, lineWidth: 1)`
  - line 459 [strokeWidth] `Circle().strokeBorder(TranscriberTheme.accentText, lineWidth: 1)`
  - line 464 [plain] `.buttonStyle(.plain)`
  - line 486 [strokeWidth] `.strokeBorder(TranscriberTheme.listBorder, lineWidth: 1)`
  - line 1172 [cornerConstant] `static var panelCorner: CGFloat { rem(12) }`
  - line 1172 [stepValue] `static var panelCorner: CGFloat { rem(12) }`
- `design-system/organisms/detail-pane.swift`
  - line 46 [stepValue] `var titleSize: CGFloat = 15`
- `design-system/organisms/editable-table.swift`
  - line 69 [strokeWidth] `shape.strokeBorder(edge, lineWidth: 1)`
  - line 221 [plain] `.buttonStyle(.plain)`
  - line 431 [plain] `.buttonStyle(.plain)`
  - line 518 [plain] `.buttonStyle(.plain)`
- `design-system/organisms/folder-tree-row.swift`
  - line 14 [stepValue] `static var glyphSlot: CGFloat { rem(16) }`
  - line 210 [deprecated] `.foregroundStyle(tone == .neutral ? TranscriberTheme.listAsh : tone.ink)`
- `design-system/organisms/item-context-menu.swift`
  - line 52 [stepValue] `static let gap: CGFloat = 2`
  - line 53 [stepValue] `static let margin: CGFloat = 12`
  - line 800 [strokeWidth] `.strokeBorder(TranscriberTheme.defaultAccent, lineWidth: 1)`
- `design-system/organisms/markdown-layout.swift`
  - line 12 [stepValue] `public static let maxIndentDepth = 4`
  - line 227 [strokeWidth] `Circle().strokeBorder(style, lineWidth: 1).frame(width: ringSize, height: ringSize)`
- `design-system/organisms/markdown-response.swift`
  - line 78 [stepValue] `private static let lineSpacing: CGFloat = 4`
  - line 83 [stepValue] `private static let blockInset: CGFloat = 4`
  - line 259 [stepValue] `private static let markGap: CGFloat = 8`
- `design-system/organisms/meeting-model-control.swift`
  - line 15 [stepValue] `static let horizontalInset: CGFloat = 8`
- `design-system/organisms/meeting-now-overlay.swift`
  - line 480 [cornerConstant] `static let cornerRadius: CGFloat = 20`
  - line 480 [stepValue] `static let cornerRadius: CGFloat = 20`
  - line 485 [stepValue] `static let dividerBlockSpacing: CGFloat = 20`
  - line 486 [stepValue] `static let gap8: CGFloat = 8`
  - line 487 [stepValue] `static let gap12: CGFloat = 12`
  - line 488 [stepValue] `static let gap20: CGFloat = 20`
  - line 1390 [strokeWidth] `Circle().strokeBorder(TranscriberTheme.backgroundRaised, lineWidth: 1)`
- `design-system/organisms/meetings-folder-browser.swift`
  - line 110 [strokeWidth] `lineWidth: 1, dash: [FolderBrowserViewMetrics.tileDash, FolderBrowserViewMetrics.tileDashGap]))`
  - line 112 [strokeWidth] `shape.strokeBorder(plateEdge, lineWidth: 1)`
  - line 130 [shorthandColor] `context.stroke(axis, with: .color(.white.opacity(TranscriberTheme.opacitySubtle)), lineWidth: 1)`
  - line 130 [strokeWidth] `context.stroke(axis, with: .color(.white.opacity(TranscriberTheme.opacitySubtle)), lineWidth: 1)`
  - line 336 [deprecated] `.foregroundStyle(TranscriberTheme.listAsh)`
  - line 342 [plain] `.buttonStyle(.plain)`
  - line 363 [deprecated] `.foregroundStyle(tone == .neutral ? TranscriberTheme.listAsh : tone.ink)`
  - line 377 [cornerConstant] `static var tileLabelCorner: CGFloat { rem(5) }`
  - line 393 [stepValue] `static var tileDashGap: CGFloat { rem(3) }`
  - line 399 [stepValue] `static var glyphSlot: CGFloat { rem(14) }`
  - line 400 [stepValue] `static var listGlyphSlot: CGFloat { rem(16) }`
- `design-system/organisms/menu-panel.swift`
  - line 113 [stepValue] `static let gap: CGFloat = 4`
  - line 114 [stepValue] `static let margin: CGFloat = 8`
  - line 115 [stepValue] `static let statusGap: CGFloat = 4`
  - line 358 [stepValue] `static let popUpTriggerTitleInset: CGFloat = 10`
  - line 1393 [cornerConstant] `static let popUpCorner: CGFloat = 7`
  - line 1394 [stepValue] `static let popUpTitlePadding: CGFloat = 10`
  - line 1395 [stepValue] `static let popUpIndicatorPadding: CGFloat = 8`
  - line 1396 [stepValue] `static let popUpIndicatorSize: CGFloat = 12`
- `design-system/organisms/person-card.swift`
  - line 375 [plain] `button.buttonStyle(.plain).focusEffectDisabled()`
- `design-system/organisms/player-controls.swift`
  - line 11 [stepValue] `static let skipGlyph: CGFloat = 20`
- `design-system/organisms/quill-answer-panel.swift`
  - line 90 [stepValue] `static let padding: CGFloat = 16`
  - line 92 [stepValue] `static let footerActionGap: CGFloat = 12`
  - line 93 [stepValue] `static let spacing: CGFloat = 12`
  - line 94 [stepValue] `static let questionGap: CGFloat = 10`
  - line 98 [cornerConstant] `static let cornerRadius: CGFloat = 16`
  - line 98 [stepValue] `static let cornerRadius: CGFloat = 16`
- `design-system/organisms/recording-indicator-picker.swift`
  - line 65 [stepValue] `static let rowRadius: CGFloat = 12`
  - line 67 [stepValue] `static let previewSpacing: CGFloat = 12`
  - line 70 [stepValue] `static let rowTitleFontSize: CGFloat = 14`
  - line 71 [stepValue] `static let rowDetailFontSize: CGFloat = 12`
  - line 79 [stepValue] `static let barSpacing: CGFloat = 3`
  - line 86 [stepValue] `static let notchRadius: CGFloat = 6`
  - line 87 [stepValue] `static let listeningFontSize: CGFloat = 11`
  - line 191 [plain] `.buttonStyle(.plain)`
  - line 262 [deprecated] `.fill(LinearGradient(colors: [TranscriberTheme.listIron, TranscriberTheme.surfaceSelected],`
  - line 265 [strokeWidth] `.strokeBorder(TranscriberTheme.listBorder, lineWidth: 1)`
  - line 360 [strokeWidth] `.overlay { shape.strokeBorder(TranscriberTheme.borderStrong, lineWidth: 1) }`
- `design-system/organisms/setting-row.swift`
  - line 106 [stepValue] `static let formTopInset: CGFloat = 6`
  - line 111 [stepValue] `static let descriptionSpacing: CGFloat = 3`
  - line 121 [stepValue] `static let headingBottomSpacing: CGFloat = 4`
  - line 124 [stepValue] `static let resultRowInset: CGFloat = 10`
  - line 125 [stepValue] `static let resultRowVerticalInset: CGFloat = 8`
  - line 126 [stepValue] `static let resultColumnSpacing: CGFloat = 12`
  - line 129 [stepValue] `static let cardHeadingTopSpacing: CGFloat = 24`
  - line 130 [stepValue] `static let cardHeadingBottomSpacing: CGFloat = 8`
  - line 132 [stepValue] `static let cardRowInset: CGFloat = 16`
  - line 136 [stepValue] `static let cardRowsVerticalInset: CGFloat = 8`
  - line 143 [stepValue] `static let resultCardInset: CGFloat = 6`
  - line 144 [stepValue] `static let resultCardBottomSpacing: CGFloat = 8`
  - line 147 [stepValue] `static let cardBlockInset: CGFloat = 16`
  - line 148 [stepValue] `static let cardBlockCompactInset: CGFloat = 12`
  - line 150 [stepValue] `static let headinglessTopSpacing: CGFloat = 16`
- `design-system/organisms/side-panel.swift`
  - line 74 [plain] `.buttonStyle(.plain)`
- `design-system/organisms/sidebar-view.swift`
  - line 71 [stepValue] `private var sidebarIconColumnWidth: CGFloat { rem(20) }`
  - line 74 [stepValue] `private var sidebarRowHorizontalPadding: CGFloat { rem(8) }`
  - line 75 [stepValue] `private var sidebarRowOuterPadding: CGFloat { rem(8) }`
  - line 2137 [cornerConstant] `static var brandMarkCorner: CGFloat { rem(2) }`
  - line 2139 [stepValue] `static var folderDepthIndent: CGFloat { rem(12) }`
  - line 2151 [stepValue] `static var railDotInset: CGFloat { rem(6) }`
  - line 2154 [localOpacity] `static let cutRowOpacity = 0.001`

#### Lane D: meetings, meeting, calendar and today pages

`meetings-view.swift` stands whole in this lane and is never split. Files with `export` in the name and the templates pages stand in lane F by the resolutions below, not here.

| File | controlHeight | cornerConstant | deprecated | freeFont | freeRem | layer | localOpacity | plain | shorthandColor | stepValue | strokeWidth | Total |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `calendar-event-editing.swift` | · | · | · | · | · | · | · | · | · | 1 | · | 1 |
| `calendar-integration-views.swift` | · | · | · | · | · | · | · | · | · | 3 | · | 3 |
| `calendar-page-view.swift` | · | · | · | · | · | 1 | 1 | · | · | · | 3 | 5 |
| `calendar-week-view.swift` | · | · | · | · | · | · | · | · | · | 2 | 1 | 3 |
| `meeting-chat-citation-view.swift` | · | · | · | · | · | · | · | · | · | 1 | · | 1 |
| `meeting-chat-draft-view.swift` | · | 1 | · | · | 2 | · | · | · | · | · | · | 3 |
| `meeting-chat-response-view.swift` | · | · | · | · | · | · | · | · | · | · | 1 | 1 |
| `meeting-chat-view.swift` | · | · | 1 | 3 | · | 1 | · | · | · | 1 | 1 | 7 |
| `meeting-detail-view.swift` | · | · | · | · | · | 3 | · | · | · | 1 | · | 4 |
| `meeting-list-item-view.swift` | 3 | · | · | · | 7 | · | · | · | · | 1 | · | 11 |
| `meeting-notes-view.swift` | · | · | · | · | · | · | · | 1 | · | 12 | · | 13 |
| `meeting-participants-view.swift` | · | · | · | · | · | · | · | · | · | 2 | · | 2 |
| `meeting-recorder-view.swift` | · | · | · | · | · | · | · | · | · | 4 | · | 4 |
| `meeting-recording-player-view.swift` | · | 1 | · | · | · | · | 3 | · | · | 2 | 2 | 8 |
| `meeting-recording-readings.swift` | · | · | · | · | · | 1 | · | · | · | · | · | 1 |
| `meeting-screen-source-picker.swift` | · | · | · | · | · | · | · | · | 1 | 2 | · | 3 |
| `meeting-speaker-assignment-view.swift` | · | · | · | · | · | · | · | 1 | · | · | 1 | 2 |
| `meeting-speaker-lanes.swift` | · | · | · | · | · | · | 2 | 1 | · | 2 | · | 5 |
| `meetings-cards-view.swift` | · | · | · | · | · | · | · | · | · | 1 | · | 1 |
| `meetings-list-layout.swift` | · | · | · | · | · | · | · | · | · | 1 | · | 1 |
| `meetings-timeline-view.swift` | · | · | · | · | · | 1 | 2 | · | · | 2 | · | 5 |
| `meetings-today-overview.swift` | · | 1 | · | · | · | · | · | · | · | 6 | · | 7 |
| `meetings-today-timeline-layout.swift` | · | · | · | · | · | · | · | · | · | 4 | · | 4 |
| `meetings-view.swift` | · | 1 | · | · | · | 3 | · | · | · | · | 1 | 5 |
| **Lane total** | **3** | **4** | **1** | **3** | **9** | **10** | **8** | **3** | **1** | **48** | **10** | **100** |

Sites this lane must settle (file and line, rule, code as it stands):

- `calendar-event-editing.swift`
  - line 300 [stepValue] `static var glyphColumn: CGFloat { rem(16) }`
- `calendar-integration-views.swift`
  - line 597 [stepValue] `static var innerPadding: CGFloat { rem(16) }`
  - line 599 [stepValue] `static var rowPadding: CGFloat { rem(14) }`
  - line 600 [stepValue] `static var eventPadding: CGFloat { rem(8) }`
- `calendar-page-view.swift`
  - line 274 [layer] `.zIndex(1)`
  - line 944 [strokeWidth] `: TranscriberTheme.listBorder, lineWidth: 1)`
  - line 1073 [strokeWidth] `.strokeBorder(chosen ? TranscriberTheme.borderStrong : TranscriberTheme.listBorder, lineWidth: 1)`
  - line 1087 [strokeWidth] `Circle().strokeBorder(face, lineWidth: 1)`
  - line 1570 [localOpacity] `static let liveBorderAlpha: CGFloat = 0.45`
- `calendar-week-view.swift`
  - line 299 [strokeWidth] `: TranscriberTheme.listBorder, lineWidth: 1)`
  - line 328 [stepValue] `static let blockLeadingInset: CGFloat = 3`
  - line 329 [stepValue] `static let blockTrailingInset: CGFloat = 2`
- `meeting-chat-citation-view.swift`
  - line 37 [stepValue] `private static let excerptLineSpacing: CGFloat = 5`
- `meeting-chat-draft-view.swift`
  - line 22 [freeRem] `.padding(TranscriberTheme.spacing12).frame(minHeight: rem(320)).background(TranscriberTheme.backgroundDeep, in: RoundedRectangle(cornerRadius: MeetingChatDraftM`
  - line 32 [freeRem] `}.padding(TranscriberTheme.spacing24).frame(width: rem(650))`
  - line 40 [cornerConstant] `static var editorCorner: CGFloat { rem(10) }`
- `meeting-chat-response-view.swift`
  - line 39 [strokeWidth] `.stroke(TranscriberTheme.surfaceBorder, lineWidth: 1).allowsHitTesting(false))`
- `meeting-chat-view.swift`
  - line 25 [stepValue] `private static let questionLineSpacing: CGFloat = 4`
  - line 473 [layer] `.zIndex(1)`
  - line 729 [strokeWidth] `.overlay(RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium).stroke(TranscriberTheme.surfaceBorder, lineWidth: 1).allowsHitTesting(false))`
  - line 983 [deprecated] `.foregroundStyle(TranscriberTheme.listAsh)`
  - line 2260 [freeFont] `editor.font = AppFonts.font(size: TranscriberTheme.textSize(14, factor: zoom))`
  - line 2371 [freeFont] `let font = AppFonts.font(size: TranscriberTheme.textSize(14, factor: zoom))`
  - line 2772 [freeFont] `attributes[.font] = AppFonts.font(size: TranscriberTheme.textSize(14, factor: zoom))`
- `meeting-detail-view.swift`
  - line 3525 [layer] `.zIndex(1)`
  - line 3535 [layer] `.zIndex(2)`
  - line 4821 [layer] `.zIndex(1)`
  - line 5753 [stepValue] `var verticalPadding: CGFloat = 4`
- `meeting-list-item-view.swift`
  - line 82 [freeRem] `Spacer(minLength: rem(4))`
  - line 175 [controlHeight] `.frame(width: rem(28), height: rem(28))`
  - line 175 [freeRem] `.frame(width: rem(28), height: rem(28))`
  - line 175 [freeRem] `.frame(width: rem(28), height: rem(28))`
  - line 203 [controlHeight] `.frame(width: rem(28), height: rem(28))`
  - line 203 [freeRem] `.frame(width: rem(28), height: rem(28))`
  - line 203 [freeRem] `.frame(width: rem(28), height: rem(28))`
  - line 238 [controlHeight] `.frame(width: rem(28), height: rem(28))`
  - line 238 [freeRem] `.frame(width: rem(28), height: rem(28))`
  - line 238 [freeRem] `.frame(width: rem(28), height: rem(28))`
  - line 344 [stepValue] `static var folderBadgeSpacing: CGFloat { rem(2) }`
- `meeting-notes-view.swift`
  - line 375 [plain] `.buttonStyle(.plain)`
  - line 720 [stepValue] `static let stackSpacing: CGFloat = 2`
  - line 722 [stepValue] `static let lineBoxPadding: CGFloat = 2`
  - line 723 [stepValue] `static let wrappedLineSpacing: CGFloat = 4`
  - line 731 [stepValue] `static let boxMargin: CGFloat = 10`
  - line 733 [stepValue] `static let readingSize: CGFloat = 16`
  - line 734 [stepValue] `static let codeSize: CGFloat = 14`
  - line 735 [stepValue] `static let compactCodeSize: CGFloat = 12`
  - line 736 [stepValue] `static let readingLineSpacing: CGFloat = 5`
  - line 739 [stepValue] `static let quoteTextInset: CGFloat = 12`
  - line 743 [stepValue] `static let tableCellHorizontalPadding: CGFloat = 10`
  - line 745 [stepValue] `static let compactTableCellHorizontalPadding: CGFloat = 6`
  - line 904 [stepValue] `static var codeBlockVerticalInset: CGFloat { rem(10) }`
- `meeting-participants-view.swift`
  - line 407 [stepValue] `static let windowMargin: CGFloat = 24`
  - line 412 [stepValue] `let margin = 2 * windowMargin`
- `meeting-recorder-view.swift`
  - line 59 [stepValue] `static let screenMargin: CGFloat = 8`
  - line 61 [stepValue] `static let lineInset: CGFloat = 10`
  - line 69 [stepValue] `static let headingGap: CGFloat = 5`
  - line 127 [stepValue] `static let edgeInset: CGFloat = 8`
- `meeting-recording-player-view.swift`
  - line 689 [strokeWidth] `.strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1)`
  - line 714 [localOpacity] `static let unplayedOpacity: Double = 0.36`
  - line 716 [localOpacity] `static let previewOpacity: Double = 0.5`
  - line 820 [strokeWidth] `.overlay(RoundedRectangle(cornerRadius: MeetingRecordingPlayerMetrics.timeLabelCorner).strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1))`
  - line 858 [localOpacity] `static let hoverLineOpacity: Double = 0.5`
  - line 866 [stepValue] `static var timeLabelHorizontalInset: CGFloat { rem(5) }`
  - line 868 [cornerConstant] `static var timeLabelCorner: CGFloat { rem(4) }`
  - line 868 [stepValue] `static var timeLabelCorner: CGFloat { rem(4) }`
- `meeting-recording-readings.swift`
  - line 139 [layer] `self.level = level`
- `meeting-screen-source-picker.swift`
  - line 131 [shorthandColor] `.background(.black.opacity(TranscriberTheme.opacityLight))`
  - line 217 [stepValue] `static var gridInset: CGFloat { rem(2) }`
  - line 219 [stepValue] `static var checkLabelInset: CGFloat { rem(16) + TranscriberTheme.spacing8 }`
- `meeting-speaker-assignment-view.swift`
  - line 820 [plain] `.buttonStyle(.plain)`
  - line 930 [strokeWidth] `.strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1)`
- `meeting-speaker-lanes.swift`
  - line 182 [stepValue] `static let faceSize: CGFloat = 20`
  - line 190 [stepValue] `static let barInset: CGFloat = 2`
  - line 211 [localOpacity] `static let inactiveBarOpacity: Double = 0.5`
  - line 212 [localOpacity] `static let inactiveTrackOpacity: Double = 0.45`
  - line 339 [plain] `.buttonStyle(.plain)`
- `meetings-cards-view.swift`
  - line 17 [stepValue] `static let summaryTextSize: CGFloat = 13`
- `meetings-list-layout.swift`
  - line 2926 [stepValue] `static var factRowSpacing: CGFloat { rem(10) }`
- `meetings-timeline-view.swift`
  - line 24 [stepValue] `static let rowTopInset: CGFloat = 4`
  - line 26 [stepValue] `static let rowBottomInset: CGFloat = 4`
  - line 30 [localOpacity] `static let todayTintAlpha: Double = 0.03`
  - line 32 [localOpacity] `static let chosenColumnAlpha: Double = 0.05`
  - line 546 [layer] `.zIndex(1)`
- `meetings-today-overview.swift`
  - line 298 [stepValue] `static let spacing: CGFloat = 10`
  - line 301 [stepValue] `static let wordsGap: CGFloat = 6`
  - line 1972 [stepValue] `private static var finishedTitleInset: CGFloat { rem(10 + 15 + 10) }`
  - line 2029 [stepValue] `static var finishedSectionSpacing: CGFloat { rem(2) }`
  - line 2035 [stepValue] `static var overflowTrailingInset: CGFloat { rem(10) }`
  - line 2036 [stepValue] `static var overflowTopInset: CGFloat { rem(2) }`
  - line 2039 [cornerConstant] `static var disclosureCorner: CGFloat { rem(7) }`
- `meetings-today-timeline-layout.swift`
  - line 253 [stepValue] `static let laneGap: CGFloat = 4`
  - line 261 [stepValue] `static let stopAxisGap: CGFloat = 8`
  - line 263 [stepValue] `static let headerStripSpacing: CGFloat = 6`
  - line 270 [stepValue] `static let nowLabelGap: CGFloat = 4`
- `meetings-view.swift`
  - line 1608 [layer] `.zIndex(1)`
  - line 1719 [layer] `.zIndex(1)`
  - line 2343 [strokeWidth] `.strokeBorder(TranscriberTheme.warningText.opacity(TranscriberTheme.opacityMedium), lineWidth: 1)`
  - line 2692 [layer] `.zIndex(1)`
  - line 3491 [cornerConstant] `static var duplicateCardCorner: CGFloat { rem(10) }`

#### Lane E: settings, models, shortcuts, onboarding, about, dashboard and sidebar pages

Root `sidebar-` files stand here. `design-system/organisms/sidebar-view.swift` stands in lane C.

| File | alpha | cornerConstant | deprecated | duration | freeFont | freeRem | layer | motion | opacity | plain | prefixedRem | radiusArgument | stepValue | strokeWidth | Total |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `about-acknowledgements.swift` | · | · | · | · | · | · | 1 | · | · | · | · | · | 3 | · | 4 |
| `dashboard-icloud-sync-button.swift` | · | · | · | 1 | · | · | · | 1 | · | · | · | · | · | · | 2 |
| `dashboard-root-view.swift` | · | · | · | · | · | · | 4 | · | · | · | · | · | 1 | 1 | 6 |
| `models-compare-view.swift` | · | · | · | · | · | · | · | · | · | · | · | · | 1 | · | 1 |
| `models-list-layout.swift` | · | · | 1 | · | · | · | · | · | · | · | · | 1 | 7 | · | 9 |
| `models-view.swift` | · | · | 1 | · | · | · | · | 8 | · | 2 | · | · | · | · | 11 |
| `onboarding-view.swift` | · | · | 2 | · | · | · | · | · | · | · | · | · | · | · | 2 |
| `onboarding-window-controller.swift` | 5 | · | · | · | · | · | 7 | · | · | · | · | · | · | · | 12 |
| `settings-page.swift` | · | · | · | · | · | · | 1 | · | · | · | · | · | 1 | · | 2 |
| `settings-section-list.swift` | · | · | · | · | · | · | · | · | · | · | · | · | 1 | · | 1 |
| `settings-view.swift` | 5 | 2 | · | · | 4 | 1 | 1 | · | 5 | · | 1 | · | 15 | 9 | 43 |
| `shortcuts-view.swift` | · | · | 1 | · | · | · | · | · | · | 1 | · | 1 | 3 | 3 | 9 |
| `sidebar-order.swift` | · | · | · | · | · | · | · | · | · | · | · | · | 2 | · | 2 |
| **Lane total** | **10** | **2** | **5** | **1** | **4** | **1** | **14** | **9** | **5** | **3** | **1** | **2** | **34** | **13** | **104** |

Sites this lane must settle (file and line, rule, code as it stands):

- `about-acknowledgements.swift`
  - line 1060 [layer] `.zIndex(1)`
  - line 1411 [stepValue] `static let documentBodyFontSize: CGFloat = 12`
  - line 1412 [stepValue] `static let noticePathFontSize: CGFloat = 11`
  - line 1416 [stepValue] `static var sectionHeadingLeadingInset: CGFloat { rem(2) }`
- `dashboard-icloud-sync-button.swift`
  - line 78 [duration] `withAnimation(.linear(duration: 0.9).repeatForever(autoreverses: false)) {`
  - line 78 [motion] `withAnimation(.linear(duration: 0.9).repeatForever(autoreverses: false)) {`
- `dashboard-root-view.swift`
  - line 317 [layer] `.zIndex(2)`
  - line 790 [strokeWidth] `.strokeBorder(TranscriberTheme.borderStrong.opacity(floats ? 1 : 0), lineWidth: 1)`
  - line 812 [layer] `.zIndex(1)`
  - line 1080 [layer] `.zIndex(101)`
  - line 1104 [layer] `.zIndex(100)`
  - line 1242 [stepValue] `static var barInset: CGFloat { rem(16) }`
- `models-compare-view.swift`
  - line 1321 [stepValue] `static let paragraphSpacing: CGFloat = 16`
- `models-list-layout.swift`
  - line 774 [stepValue] `static let statusDotGap: CGFloat = 4`
  - line 1185 [stepValue] `static let listSize: CGFloat = 16`
  - line 1359 [radiusArgument] `TranscriberSelectionPlate(isSelected: isSelected, isHovering: isHovering, radius: rem(7))`
  - line 1472 [deprecated] `.foregroundStyle(TranscriberTheme.listAsh)`
  - line 1946 [stepValue] `static let fieldGap: CGFloat = 10`
  - line 2038 [stepValue] `static let minimumInitialsSize: CGFloat = 11`
  - line 2040 [stepValue] `static let initialsInset: CGFloat = 2`
  - line 2046 [stepValue] `static var rowSpacing: CGFloat { rem(10) }`
  - line 2047 [stepValue] `static var rowHorizontalInset: CGFloat { rem(10) }`
- `models-view.swift`
  - line 1704 [plain] `.buttonStyle(.plain)`
  - line 1860 [plain] `.buttonStyle(.plain)`
  - line 4046 [motion] `withAnimation { _ = downloadingPostProcModels.insert(option.id) }`
  - line 4073 [motion] `withAnimation {`
  - line 4097 [motion] `withAnimation {`
  - line 4251 [motion] `withAnimation { _ = downloadingModels.insert(option.model) }`
  - line 4288 [motion] `withAnimation {`
  - line 4314 [motion] `withAnimation {`
  - line 4337 [motion] `withAnimation {`
  - line 4350 [motion] `withAnimation {`
  - line 4848 [deprecated] `.foregroundStyle(TranscriberTheme.listAsh)`
- `onboarding-view.swift`
  - line 997 [deprecated] `.foregroundStyle(TranscriberTheme.listAsh)`
  - line 3108 [deprecated] `.foregroundStyle(TranscriberTheme.listAsh)`
- `onboarding-window-controller.swift`
  - line 97 [alpha] `window?.alphaValue = 1`
  - line 99 [layer] `window?.level = .floating`
  - line 113 [alpha] `window.alphaValue = 1`
  - line 115 [layer] `window.level = .normal`
  - line 121 [layer] `window.level = .normal`
  - line 122 [alpha] `window.alphaValue = 1`
  - line 137 [layer] `window.level = .normal`
  - line 143 [layer] `window.level = .normal`
  - line 144 [alpha] `window.alphaValue = 1`
  - line 154 [alpha] `window.alphaValue = 1`
  - line 156 [layer] `window.level = .normal`
  - line 178 [layer] `window.level = .floating`
- `settings-page.swift`
  - line 761 [layer] `.zIndex(1)`
  - line 1620 [stepValue] `static var resultsBottomInset: CGFloat { rem(10) }`
- `settings-section-list.swift`
  - line 1016 [stepValue] `static var resultsVerticalInset: CGFloat { rem(10) }`
- `settings-view.swift`
  - line 109 [strokeWidth] `.strokeBorder(TranscriberStatusTone.success.border, lineWidth: 1)`
  - line 485 [layer] `.zIndex(1)`
  - line 1769 [alpha] `.background(TranscriberTheme.surfacePrimary.opacity(0.7))`
  - line 1769 [opacity] `.background(TranscriberTheme.surfacePrimary.opacity(0.7))`
  - line 1773 [strokeWidth] `.strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1)`
  - line 2331 [alpha] `.background(TranscriberTheme.surfacePrimary.opacity(0.4))`
  - line 2331 [opacity] `.background(TranscriberTheme.surfacePrimary.opacity(0.4))`
  - line 2370 [strokeWidth] `.overlay(RoundedRectangle(cornerRadius: SettingsViewMetrics.keycapCorner).strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1))`
  - line 2434 [alpha] `.background(TranscriberTheme.surfacePrimary.opacity(0.4))`
  - line 2434 [opacity] `.background(TranscriberTheme.surfacePrimary.opacity(0.4))`
  - line 2439 [strokeWidth] `.strokeBorder(TranscriberTheme.surfaceBorder, style: StrokeStyle(lineWidth: 1, dash: [4, 3]))`
  - line 2467 [strokeWidth] `.overlay(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall).strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1))`
  - line 3260 [alpha] `isSelected ? TranscriberTheme.accentText.opacity(0.6) : TranscriberTheme.surfaceBorder,`
  - line 3260 [opacity] `isSelected ? TranscriberTheme.accentText.opacity(0.6) : TranscriberTheme.surfaceBorder,`
  - line 3261 [strokeWidth] `lineWidth: 1`
  - line 3357 [freeRem] `.padding(.trailing, rem(-8))`
  - line 3357 [prefixedRem] `.padding(.trailing, rem(-8))`
  - line 3968 [alpha] `.strokeBorder(TranscriberTheme.accent.opacity(0.35), lineWidth: 1)`
  - line 3968 [opacity] `.strokeBorder(TranscriberTheme.accent.opacity(0.35), lineWidth: 1)`
  - line 3968 [strokeWidth] `.strokeBorder(TranscriberTheme.accent.opacity(0.35), lineWidth: 1)`
  - line 4159 [strokeWidth] `.strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1)`
  - line 4215 [strokeWidth] `.strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1)`
  - line 4445 [freeFont] `field.font = AppFonts.font(size: TranscriberTheme.textSize(13, factor: zoom))`
  - line 4462 [freeFont] `nsView.font = AppFonts.font(size: TranscriberTheme.textSize(13, factor: zoom))`
  - line 4545 [freeFont] `field.font = AppFonts.font(size: TranscriberTheme.textSize(13, factor: zoom))`
  - line 4564 [freeFont] `nsView.font = AppFonts.font(size: TranscriberTheme.textSize(13, factor: zoom))`
  - line 4716 [stepValue] `static let codeSampleSize: CGFloat = 12`
  - line 4719 [stepValue] `static var promptPreviewInset: CGFloat { rem(10) }`
  - line 4720 [stepValue] `static var headerListVerticalInset: CGFloat { rem(2) }`
  - line 4721 [stepValue] `static var keycapGroupSpacing: CGFloat { rem(3) }`
  - line 4722 [cornerConstant] `static var keycapCorner: CGFloat { rem(5) }`
  - line 4724 [stepValue] `static var quietAppChipLeadingInset: CGFloat { rem(10) }`
  - line 4725 [stepValue] `static var recommendedAppButtonSpacing: CGFloat { rem(5) }`
  - line 4726 [stepValue] `static var addAppTriggerHorizontalInset: CGFloat { rem(10) }`
  - line 4727 [cornerConstant] `static var menuBarIconCorner: CGFloat { rem(5) }`
  - line 4728 [stepValue] `static var accountControlSpacing: CGFloat { rem(5) }`
  - line 4729 [stepValue] `static var signInButtonSpacing: CGFloat { rem(5) }`
  - line 4730 [stepValue] `static var signedInRowSpacing: CGFloat { rem(10) }`
  - line 4731 [stepValue] `static var buttonHorizontalInset: CGFloat { rem(10) }`
  - line 4732 [stepValue] `static var mutedAppsSectionSpacing: CGFloat { rem(10) }`
  - line 4733 [stepValue] `static var calendarSourceTitleSpacing: CGFloat { rem(2) }`
  - line 4734 [stepValue] `static var pathFieldHorizontalInset: CGFloat { rem(10) }`
  - line 4741 [stepValue] `static var mutedIconColumn: CGFloat { rem(14) }`
- `shortcuts-view.swift`
  - line 253 [strokeWidth] `.strokeBorder(offersJump ? TranscriberTheme.warningBorder : TranscriberTheme.listBorder, lineWidth: 1)`
  - line 256 [plain] `.buttonStyle(.plain)`
  - line 786 [strokeWidth] `.overlay(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall).strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1))`
  - line 789 [deprecated] `.foregroundStyle(TranscriberTheme.listAsh)`
  - line 1358 [radiusArgument] `.background(TranscriberSelectionPlate(isSelected: isSelected, isHovering: isHovering \|\| forceHover, radius: rem(7)))`
  - line 1547 [strokeWidth] `RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall).strokeBorder(TranscriberTheme.textSecondary, lineWidth: 1)`
  - line 1718 [stepValue] `static let delayFieldSize: CGFloat = 12`
  - line 1721 [stepValue] `static var optionRowSpacing: CGFloat { rem(10) }`
  - line 1722 [stepValue] `static var rowHorizontalInset: CGFloat { rem(10) }`
- `sidebar-order.swift`
  - line 276 [stepValue] `static let iconColumnWidth: CGFloat = 20`
  - line 277 [stepValue] `static let rowGap: CGFloat = 8`

#### Lane F1: the rest, first half by file

Lane F split by file: files in descending hit order went to the half with fewer hits, ties by name, so each half stands near 108 hits. No file is split.

| File | alpha | deprecated | divider | duration | fontCall | hex | layer | localOpacity | motion | plain | shorthandColor | stepValue | strokeWidth | Total |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `accent-palette.swift` | · | · | · | · | · | 5 | · | · | · | · | · | · | · | 5 |
| `activity-list-components.swift` | · | 1 | 1 | · | · | · | · | · | · | · | · | 2 | · | 4 |
| `app-fonts.swift` | · | · | · | · | 1 | · | · | · | · | · | · | · | · | 1 |
| `chat-answer-parts.swift` | · | · | · | · | · | · | · | · | · | · | · | · | 1 | 1 |
| `chat-note-suggestion.swift` | · | · | · | · | · | · | · | · | · | · | · | · | 1 | 1 |
| `chat-popover-chrome.swift` | · | · | · | · | · | · | · | · | · | · | · | · | 4 | 4 |
| `chat-popover-metrics.swift` | · | · | · | · | · | · | · | · | · | · | · | 26 | · | 26 |
| `chat-settings-inspector.swift` | · | · | · | · | · | · | · | · | · | 1 | · | · | · | 1 |
| `chat-window-controller.swift` | · | · | · | · | · | · | 2 | · | · | · | · | · | · | 2 |
| `diagnostic-incident-report-view.swift` | · | · | · | · | · | · | · | · | · | · | · | 1 | 2 | 3 |
| `dictation-feed-row.swift` | · | · | · | · | · | · | · | · | · | · | · | 1 | · | 1 |
| `dictionary-browser-views.swift` | · | · | · | · | · | · | · | · | · | 2 | · | 2 | · | 4 |
| `folders-page.swift` | · | · | · | · | · | · | 2 | · | · | · | · | · | · | 2 |
| `global-search-panel.swift` | · | · | · | · | · | · | · | · | · | · | · | · | 1 | 1 |
| `inline-table-layout.swift` | · | · | · | · | · | · | · | · | · | · | · | 6 | · | 6 |
| `insights-view.swift` | · | · | · | · | · | · | · | 1 | · | · | · | 1 | · | 2 |
| `iphone-bridge-card.swift` | · | · | · | · | · | · | · | 1 | · | 1 | 1 | · | · | 3 |
| `list-components.swift` | · | · | · | · | · | · | · | · | · | · | · | 1 | · | 1 |
| `meeting-exporter.swift` | · | · | · | · | 5 | · | · | · | · | · | · | · | · | 5 |
| `meeting-templates-blocks-view.swift` | · | · | · | · | · | · | 2 | 2 | · | · | · | 7 | 1 | 12 |
| `menu-bar-icon-renderer.swift` | · | · | · | · | 1 | · | · | 1 | · | · | · | 1 | · | 3 |
| `notes-template-layout.swift` | · | · | · | · | 1 | · | · | · | · | · | · | · | · | 1 |
| `notification-dismiss-button.swift` | 3 | · | · | · | · | · | · | · | · | · | · | · | 1 | 4 |
| `people-view.swift` | · | · | 1 | · | · | · | · | · | · | · | · | 1 | 1 | 3 |
| `person-voice-detail-view.swift` | · | 1 | · | · | · | · | · | · | · | · | · | 1 | · | 2 |
| `recording-confirmation.swift` | · | · | · | · | · | · | · | · | · | · | · | · | 1 | 1 |
| `sample-library.swift` | · | · | · | · | · | 3 | · | · | · | · | · | · | · | 3 |
| `stats-header-view.swift` | · | · | · | 1 | · | · | · | · | 1 | · | · | · | · | 2 |
| `target-application-icon-view.swift` | · | · | · | · | · | · | · | · | · | · | · | 1 | · | 1 |
| `transcript-cleanup-prompts-manager-view.swift` | · | · | · | · | · | · | · | · | · | · | · | 1 | 1 | 2 |
| **Lane total** | **3** | **2** | **2** | **1** | **8** | **8** | **6** | **5** | **1** | **4** | **1** | **52** | **14** | **107** |

Sites this lane must settle (file and line, rule, code as it stands):

- `accent-palette.swift`
  - line 83 [hex] `let candidate = TranscriberContrast.mix(fill, toward: 0x000000, amount: Double(step) / Double(shadeSteps))`
  - line 84 [hex] `if TranscriberContrast.ratio(0xFFFFFF, candidate) >= 4.6 { return candidate }`
  - line 86 [hex] `return 0x000000`
  - line 90 [hex] `let white = 0xFFFFFF`
  - line 110 [hex] `let target = 0xFFFFFF`
- `activity-list-components.swift`
  - line 280 [deprecated] `.foregroundStyle(TranscriberTheme.listAsh)`
  - line 394 [divider] `if turn.id != fullConversation?.turns.last?.id { Divider() }`
  - line 617 [stepValue] `static var detailsTrailingInset: CGFloat { rem(10) }`
  - line 624 [stepValue] `static let readingLineSpacing: CGFloat = 3`
- `app-fonts.swift`
  - line 65 [fontCall] `font = NSFont.systemFont(ofSize: size, weight: weight)`
- `chat-answer-parts.swift`
  - line 134 [strokeWidth] `.stroke(framed ? TranscriberTheme.surfaceBorder : Color.clear, lineWidth: 1)`
- `chat-note-suggestion.swift`
  - line 312 [strokeWidth] `.strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1)`
- `chat-popover-chrome.swift`
  - line 290 [strokeWidth] `.overlay(Circle().stroke(TranscriberTheme.surfaceBorder, lineWidth: 1).allowsHitTesting(false))`
  - line 396 [strokeWidth] `.stroke(drawsCard ? TranscriberTheme.surfaceBorder : Color.clear, lineWidth: 1)`
  - line 494 [strokeWidth] `.stroke(drawsField ? TranscriberTheme.surfaceBorder : Color.clear, lineWidth: 1)`
  - line 916 [strokeWidth] `.stroke(TranscriberTheme.surfaceBorder, lineWidth: 1).allowsHitTesting(false))`
- `chat-popover-metrics.swift`
  - line 68 [stepValue] `var headerHorizontalPadding: CGFloat { rem(12) }`
  - line 69 [stepValue] `var headerVerticalPadding: CGFloat { rem(6) }`
  - line 70 [stepValue] `var headerSpacing: CGFloat { rem(8) }`
  - line 71 [stepValue] `var controlSize: CGFloat { rem(32) }`
  - line 72 [stepValue] `var titleLineSize: CGFloat { 13 }`
  - line 73 [stepValue] `var subtitleLineSize: CGFloat { 11 }`
  - line 74 [stepValue] `var titleSpacing: CGFloat { rem(2) }`
  - line 81 [stepValue] `var pageMessageSpacing: CGFloat { rem(12) }`
  - line 84 [stepValue] `var pageComposerTopPadding: CGFloat { rem(4) }`
  - line 86 [stepValue] `var messagePadding: CGFloat { rem(24) }`
  - line 87 [stepValue] `var userPillHorizontalPadding: CGFloat { rem(12) }`
  - line 88 [stepValue] `var userPillVerticalPadding: CGFloat { rem(10) }`
  - line 89 [stepValue] `var answerLineSize: CGFloat { 16 }`
  - line 97 [stepValue] `var composerVerticalPadding: CGFloat { rem(5) }`
  - line 98 [stepValue] `var composerHorizontalPadding: CGFloat { rem(12) }`
  - line 99 [stepValue] `var composerSpacing: CGFloat { rem(8) }`
  - line 100 [stepValue] `var composerTopPadding: CGFloat { rem(8) }`
  - line 101 [stepValue] `var composerBottomPadding: CGFloat { rem(12) }`
  - line 109 [stepValue] `var sendButtonSize: CGFloat { rem(24) }`
  - line 116 [stepValue] `static let editorLineFragmentPadding: CGFloat = 5`
  - line 124 [stepValue] `var composerFieldHorizontalInset: CGFloat { rem(14) }`
  - line 125 [stepValue] `var composerFieldVerticalInset: CGFloat { rem(4) }`
  - line 219 [stepValue] `static let suggestionTopGap: CGFloat = 8`
  - line 221 [stepValue] `private static let suggestionListGap: CGFloat = 6`
  - line 297 [stepValue] `static let panelMargin: CGFloat = 16`
  - line 299 [stepValue] `static let panelCardInset: CGFloat = 6`
- `chat-settings-inspector.swift`
  - line 93 [plain] `.buttonStyle(.plain)`
- `chat-window-controller.swift`
  - line 193 [layer] `.zIndex(1)`
  - line 350 [layer] `window.level = .floating`
- `diagnostic-incident-report-view.swift`
  - line 104 [strokeWidth] `.stroke(TranscriberTheme.destructiveText.opacity(TranscriberTheme.statusBorder), lineWidth: 1)`
  - line 122 [strokeWidth] `.stroke(TranscriberTheme.surfaceBorder, lineWidth: 1)`
  - line 165 [stepValue] `static let bodyFontSize: CGFloat = 12`
- `dictation-feed-row.swift`
  - line 18 [stepValue] `static let entryInset: CGFloat = 4`
- `dictionary-browser-views.swift`
  - line 174 [plain] `.buttonStyle(.plain)`
  - line 209 [plain] `.buttonStyle(.plain)`
  - line 352 [stepValue] `static var tagListSpacing: CGFloat { rem(2) }`
  - line 353 [stepValue] `static var pickerFieldInset: CGFloat { rem(10) }`
- `folders-page.swift`
  - line 86 [layer] `.zIndex(1)`
  - line 291 [layer] `.zIndex(1)`
- `global-search-panel.swift`
  - line 1526 [strokeWidth] `.strokeBorder(TranscriberTheme.listBorder, lineWidth: 1)`
- `inline-table-layout.swift`
  - line 25 [stepValue] `static let horizontalInset: CGFloat = 8`
  - line 26 [stepValue] `static let columnGap: CGFloat = 8`
  - line 27 [stepValue] `static let cellInset: CGFloat = 8`
  - line 28 [stepValue] `static let headerLabelSize: CGFloat = 11`
  - line 29 [stepValue] `static let rowRadius: CGFloat = 8`
  - line 118 [stepValue] `let inset = 2 * TranscriberInlineTableMetrics.cellInset * zoom`
- `insights-view.swift`
  - line 93 [stepValue] `static let modelLineSize: CGFloat = 11`
  - line 127 [localOpacity] `static var shimmerOpacity: Double = 0.12`
- `iphone-bridge-card.swift`
  - line 213 [localOpacity] `static let expiredCoverOpacity: Double = 0.9`
  - line 347 [plain] `.buttonStyle(.plain)`
  - line 645 [shorthandColor] `.background(.white)`
- `list-components.swift`
  - line 299 [stepValue] `static var rowTitleLeadingInset: CGFloat { rem(2) }`
- `meeting-exporter.swift`
  - line 344 [fontCall] `private static let bodyFont = NSFont.systemFont(ofSize: 13)`
  - line 345 [fontCall] `private static let h1Font = NSFont.systemFont(ofSize: 22, weight: .bold)`
  - line 346 [fontCall] `private static let h2Font = NSFont.systemFont(ofSize: 17, weight: .bold)`
  - line 347 [fontCall] `private static let h3Font = NSFont.systemFont(ofSize: 14, weight: .semibold)`
  - line 360 [fontCall] `let rule = NSMutableAttributedString(string: "\n", attributes: [.font: NSFont.systemFont(ofSize: MeetingExportPageMetrics.ruleGapSize)])`
- `meeting-templates-blocks-view.swift`
  - line 21 [stepValue] `static let paletteRowGap: CGFloat = 8`
  - line 25 [stepValue] `static let hintCenterOffset: CGFloat = 24`
  - line 31 [stepValue] `static let wholeNoteVerticalInset: CGFloat = 10`
  - line 32 [stepValue] `static let cardInset: CGFloat = 10`
  - line 34 [stepValue] `static let cardHeadingBodySpacing: CGFloat = 10`
  - line 49 [stepValue] `static let exampleTitleGap: CGFloat = 8`
  - line 53 [stepValue] `static let exampleSectionGap: CGFloat = 20`
  - line 55 [localOpacity] `static let dimmedOpacity = 0.55`
  - line 56 [localOpacity] `static let dragSourceOpacity = 0.5`
  - line 719 [layer] `.zIndex(3)`
  - line 725 [layer] `.zIndex(4)`
  - line 1348 [strokeWidth] `shape.strokeBorder(TranscriberTheme.listBorder, lineWidth: 1)`
- `menu-bar-icon-renderer.swift`
  - line 16 [localOpacity] `static let canonicalMarkOpacityBoost: CGFloat = 1.08`
  - line 78 [fontCall] `.font: NSFont.systemFont(ofSize: MenuBarCueMetrics.hotkeySize, weight: .medium),`
  - line 247 [stepValue] `static let hotkeySize: CGFloat = 11`
- `notes-template-layout.swift`
  - line 242 [fontCall] `text.addAttribute(.font, value: NSFont.systemFont(ofSize: 0.1),`
- `notification-dismiss-button.swift`
  - line 23 [alpha] `button.contentTintColor = TranscriberTheme.appKitWhite.withAlphaComponent(0.86)`
  - line 25 [alpha] `button.layer?.backgroundColor = TranscriberTheme.appKitBlack.withAlphaComponent(0.70).cgColor`
  - line 26 [strokeWidth] `button.layer?.borderWidth = 1`
  - line 27 [alpha] `button.layer?.borderColor = TranscriberTheme.appKitWhite.withAlphaComponent(0.55).cgColor`
- `people-view.swift`
  - line 1595 [divider] `Divider().background(TranscriberTheme.surfaceBorder)`
  - line 1901 [stepValue] `static var size: CGFloat { rem(32) }`
  - line 1916 [strokeWidth] `.overlay { Circle().strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1) }`
- `person-voice-detail-view.swift`
  - line 38 [deprecated] `.foregroundStyle(TranscriberTheme.listAsh)`
  - line 96 [stepValue] `static var factLabelSpacing: CGFloat { rem(10) }`
- `recording-confirmation.swift`
  - line 274 [strokeWidth] `.strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1)`
- `sample-library.swift`
  - line 215 [hex] `colorHex: "#2B7DE9", typeLabel: "CalDAV"),`
  - line 217 [hex] `colorHex: "#59D499", typeLabel: "CalDAV"),`
  - line 219 [hex] `colorHex: "#FF9500", typeLabel: "Subscription"),`
- `stats-header-view.swift`
  - line 97 [duration] `withAnimation(reduceMotion ? nil : .easeOut(duration: 0.12)) { isHovered = hovering }`
  - line 97 [motion] `withAnimation(reduceMotion ? nil : .easeOut(duration: 0.12)) { isHovered = hovering }`
- `target-application-icon-view.swift`
  - line 146 [stepValue] `static var filterSymbolSize: CGFloat { rem(11) }`
- `transcript-cleanup-prompts-manager-view.swift`
  - line 393 [strokeWidth] `.strokeBorder(isActive ? TranscriberTheme.accent : TranscriberTheme.surfaceBorder, lineWidth: 1)`
  - line 641 [stepValue] `static var activeBadgeVerticalInset: CGFloat { rem(2) }`

#### Lane F2: the rest, second half by file

See lane F1 for the split rule. Template pages, export and print files, chat, notes, insights, people, dictionary, search and terminal files stand in F1 or F2 by that rule, each file whole.

| File | alpha | controlHeight | cornerConstant | deprecated | divider | duration | floatingLiveToken | fontCall | freeRem | layer | localOpacity | motion | plain | shadow | stepValue | strokeWidth | Total |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `activity-feed-view.swift` | · | · | · | · | · | · | · | · | · | 2 | · | · | · | · | · | · | 2 |
| `agent-terminal-screen.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 3 | 1 | 4 |
| `chat-docked-column.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 1 | 1 |
| `chat-page-view.swift` | · | · | · | · | · | · | · | · | · | 1 | · | · | · | · | · | · | 1 |
| `chat-skills-manager-view.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 1 | · | 1 |
| `chat-source-pane.swift` | · | · | · | · | · | · | · | 1 | · | · | · | · | · | · | 1 | 2 | 4 |
| `claude-logo-shape.swift` | · | · | · | · | · | · | · | · | · | · | · | · | 1 | · | · | 1 | 2 |
| `cotypist-setup-guide-controller.swift` | · | · | · | · | · | · | · | · | · | 1 | · | · | · | 1 | 2 | 2 | 6 |
| `custom-panel.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 2 | 1 | 3 |
| `dictation-row-view.swift` | · | · | · | · | 1 | · | · | · | · | · | · | · | · | · | 2 | · | 3 |
| `dictionary-review-view.swift` | · | · | · | · | · | · | · | · | · | · | · | · | 1 | · | · | · | 1 |
| `dictionary-view.swift` | · | · | · | · | · | · | · | · | · | · | · | · | 1 | · | 3 | 1 | 5 |
| `feature-tour-view.swift` | · | · | 1 | · | · | · | · | · | · | · | · | · | · | · | 3 | · | 4 |
| `global-search-layout.swift` | · | · | · | · | · | · | · | · | · | · | 1 | · | · | · | 5 | · | 6 |
| `granola-import-view.swift` | · | · | · | 1 | · | · | · | · | · | · | · | · | · | · | · | 1 | 2 |
| `insights-ranking-view.swift` | · | · | · | 1 | · | · | · | · | · | · | · | · | · | · | · | · | 1 |
| `insights-share-view.swift` | · | · | · | · | · | · | 8 | · | · | · | · | · | · | · | 7 | · | 15 |
| `live-transcript-view.swift` | · | · | · | · | · | · | · | · | · | · | · | · | 1 | · | · | 1 | 2 |
| `local-storage-usage-view.swift` | · | · | · | · | · | · | · | · | · | · | · | · | 2 | · | 1 | · | 3 |
| `meeting-export-branding.swift` | 1 | · | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 1 |
| `meeting-templates-view.swift` | · | · | · | · | · | · | · | · | · | 3 | · | · | · | · | 3 | · | 6 |
| `notes-block-editor.swift` | 1 | · | · | · | · | · | · | 3 | · | · | · | · | · | · | · | 1 | 5 |
| `people-table-layout.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 3 | · | 3 |
| `person-card-view.swift` | · | · | · | · | · | · | · | · | · | · | · | · | 2 | · | 1 | · | 3 |
| `post-install-checker.swift` | · | · | · | · | · | · | · | · | · | 1 | · | · | · | · | · | · | 1 |
| `screen-context-capture.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 1 | · | 1 |
| `search-results-view.swift` | · | 2 | · | · | 1 | 2 | · | · | 5 | · | · | 2 | 2 | · | · | · | 14 |
| `speaker-backfill-review-view.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 1 | 1 | 2 |
| `transcript-bubble.swift` | · | · | · | · | · | · | · | · | · | · | · | · | 1 | · | · | 1 | 2 |
| `veil-keyboard.swift` | · | · | · | · | · | · | · | · | · | 2 | · | · | · | · | · | · | 2 |
| `zoom.swift` | · | · | · | · | · | · | · | · | · | · | · | · | · | · | 1 | · | 1 |
| **Lane total** | **2** | **2** | **1** | **2** | **2** | **2** | **8** | **4** | **5** | **10** | **1** | **2** | **11** | **1** | **40** | **14** | **107** |

Sites this lane must settle (file and line, rule, code as it stands):

- `activity-feed-view.swift`
  - line 126 [layer] `headerLine.zIndex(1)`
  - line 311 [layer] `.frame(minHeight: TranscriberTheme.compactControlHeight).zIndex(1)`
- `agent-terminal-screen.swift`
  - line 248 [stepValue] `private static var iconSize: CGFloat { rem(32) }`
  - line 360 [strokeWidth] `.strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1)`
  - line 659 [stepValue] `static let pathFontSize: CGFloat = 12`
  - line 769 [stepValue] `private static var iconTileSize: CGFloat { rem(32) }`
- `chat-docked-column.swift`
  - line 365 [strokeWidth] `.stroke(TranscriberTheme.surfaceBorder, lineWidth: 1)`
- `chat-page-view.swift`
  - line 355 [layer] `.zIndex(1)`
- `chat-skills-manager-view.swift`
  - line 445 [stepValue] `static let codeSize: CGFloat = 12`
- `chat-source-pane.swift`
  - line 105 [stepValue] `static let cardTitleSize: CGFloat = 12`
  - line 115 [fontCall] `let font = NSFont.systemFont(ofSize: step(cardTitleSize), weight: .medium)`
  - line 378 [strokeWidth] `.stroke(TranscriberTheme.surfaceBorder, lineWidth: 1).allowsHitTesting(false))`
  - line 459 [strokeWidth] `.stroke(TranscriberTheme.surfaceBorder, lineWidth: 1).allowsHitTesting(false))`
- `claude-logo-shape.swift`
  - line 202 [strokeWidth] `.strokeBorder(TranscriberStatusTone.neutral.border, lineWidth: 1)`
  - line 205 [plain] `.buttonStyle(.plain)`
- `cotypist-setup-guide-controller.swift`
  - line 14 [stepValue] `static let gap: CGFloat = 14`
  - line 84 [layer] `panel.level = NSWindow.Level(rawValue: NSWindow.Level.floating.rawValue + 1)`
  - line 140 [strokeWidth] `.stroke(TranscriberTheme.accent, style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))`
  - line 162 [strokeWidth] `.overlay(RoundedRectangle(cornerRadius: TranscriberTheme.fixed.cornerPanel).stroke(TranscriberTheme.surfaceBorder, lineWidth: 1))`
  - line 163 [shadow] `.shadow(color: TranscriberTheme.shadow.opacity(TranscriberTheme.accentShadePressed),`
  - line 191 [stepValue] `static let panelOuterInset: CGFloat = 2`
- `custom-panel.swift`
  - line 29 [strokeWidth] `.strokeBorder(TranscriberTheme.listBorder, lineWidth: 1)`
  - line 289 [stepValue] `static let gap: CGFloat = 4`
  - line 291 [stepValue] `static let margin: CGFloat = 12`
- `dictation-row-view.swift`
  - line 77 [divider] `Divider().opacity(TranscriberTheme.opacityMedium)`
  - line 120 [stepValue] `static let readingLineSpacing: CGFloat = 3`
  - line 122 [stepValue] `static let monoSize: CGFloat = 12`
- `dictionary-review-view.swift`
  - line 785 [plain] `.buttonStyle(.plain)`
- `dictionary-view.swift`
  - line 19 [stepValue] `static let percentTextSize: CGFloat = 12`
  - line 603 [plain] `.buttonStyle(.plain)`
  - line 2201 [strokeWidth] `.strokeBorder(TranscriberTheme.borderStrong, lineWidth: 1)`
  - line 2278 [stepValue] `static var rowSpacing: CGFloat { rem(10) }`
  - line 2279 [stepValue] `static var rowHorizontalInset: CGFloat { rem(10) }`
- `feature-tour-view.swift`
  - line 307 [stepValue] `static let edgeInset: CGFloat = 4`
  - line 605 [cornerConstant] `static var spotlightCorner: CGFloat { rem(10) }`
  - line 608 [stepValue] `static var calloutMargin: CGFloat { rem(20) }`
  - line 609 [stepValue] `static var calloutGap: CGFloat { rem(24) }`
- `global-search-layout.swift`
  - line 546 [localOpacity] `static let scrimOpacity: Double = 0.6`
  - line 586 [stepValue] `static let listTopPadding: CGFloat = 4`
  - line 596 [stepValue] `static let footLeadingInset: CGFloat = 16`
  - line 598 [stepValue] `static let listBottomPadding: CGFloat = 8`
  - line 601 [stepValue] `static let peopleListTopPadding: CGFloat = 6`
  - line 622 [stepValue] `static let actionPanelBottomGap: CGFloat = 6`
- `granola-import-view.swift`
  - line 181 [deprecated] `Circle().strokeBorder(TranscriberTheme.listIron, lineWidth: 1)`
  - line 181 [strokeWidth] `Circle().strokeBorder(TranscriberTheme.listIron, lineWidth: 1)`
- `insights-ranking-view.swift`
  - line 342 [deprecated] `VStack(alignment: .leading, spacing: TranscriberFluidLength.cardGap.points(width: 0)) {`
- `insights-share-view.swift`
  - line 147 [stepValue] `static let cellGap: CGFloat = 16`
  - line 148 [stepValue] `static let cellPadding: CGFloat = 20`
  - line 150 [stepValue] `static let eyebrowSize: CGFloat = 13`
  - line 151 [stepValue] `static let labelSize: CGFloat = 13`
  - line 153 [stepValue] `static let captionSize: CGFloat = 12`
  - line 154 [stepValue] `static let footerSize: CGFloat = 13`
  - line 155 [stepValue] `static let markSize: CGFloat = 15`
  - line 185 [floatingLiveToken] `VStack(alignment: .leading, spacing: TranscriberTheme.spacing6) {`
  - line 198 [floatingLiveToken] `.padding(.horizontal, TranscriberTheme.spacing12)`
  - line 199 [floatingLiveToken] `.padding(.vertical, TranscriberTheme.spacing6)`
  - line 200 [floatingLiveToken] `.background(TranscriberTheme.backgroundRaised, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))`
  - line 202 [floatingLiveToken] `RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)`
  - line 211 [floatingLiveToken] `VStack(alignment: .leading, spacing: TranscriberTheme.spacing6) {`
  - line 241 [floatingLiveToken] `VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {`
  - line 268 [floatingLiveToken] `VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {`
- `live-transcript-view.swift`
  - line 575 [strokeWidth] `.strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1)`
  - line 578 [plain] `.buttonStyle(.plain)`
- `local-storage-usage-view.swift`
  - line 46 [plain] `.buttonStyle(.plain)`
  - line 88 [plain] `}.buttonStyle(.plain)`
  - line 157 [stepValue] `static var iconColumn: CGFloat { rem(20) }`
- `meeting-export-branding.swift`
  - line 58 [alpha] `NSAttributedString.Key(kCTForegroundColorAttributeName as String): CGColor(gray: 0.45, alpha: 1)`
- `meeting-templates-view.swift`
  - line 1987 [layer] `.zIndex(1)`
  - line 2004 [layer] `.zIndex(1)`
  - line 2529 [layer] `.zIndex(1)`
  - line 4209 [stepValue] `static let templateCodeSize: CGFloat = 12`
  - line 4211 [stepValue] `static let barCaptionSize: CGFloat = 12`
  - line 4240 [stepValue] `static var instructionsLineSpacing: CGFloat { rem(4) }`
- `notes-block-editor.swift`
  - line 733 [fontCall] `font = NSFont.monospacedSystemFont(ofSize: size, weight: .regular)`
  - line 883 [fontCall] `attributed.addAttributes([.font: NSFont.systemFont(ofSize: 0.1), .foregroundColor: NSColor(Color.clear)], range: blockRange)`
  - line 1154 [fontCall] `font = NSFont.monospacedSystemFont(ofSize: max(smallest, baseSize - rem(1)), weight: .regular)`
  - line 4070 [alpha] `.fill(TranscriberTheme.backgroundBase.opacity(1 - NotesEditorMetrics.dragSourceOpacity))`
  - line 5072 [strokeWidth] `.strokeBorder(theme.border, lineWidth: 0.5)`
- `people-table-layout.swift`
  - line 87 [stepValue] `static let columnGap: CGFloat = 16`
  - line 90 [stepValue] `static let cellTextSize: CGFloat = 12`
  - line 177 [stepValue] `private static let meetingLineTextSize: CGFloat = 11`
- `person-card-view.swift`
  - line 102 [stepValue] `static let pageSize = 20`
  - line 544 [plain] `.buttonStyle(.plain)`
  - line 600 [plain] `.buttonStyle(.plain)`
- `post-install-checker.swift`
  - line 306 [layer] `window.level = .floating`
- `screen-context-capture.swift`
  - line 623 [stepValue] `let sizeTolerance: CGFloat = 18`
- `search-results-view.swift`
  - line 26 [divider] `Divider().foregroundStyle(TranscriberTheme.surfaceBorder)`
  - line 52 [plain] `.buttonStyle(.plain)`
  - line 84 [plain] `.buttonStyle(.plain)`
  - line 186 [freeRem] `size: rem(18)`
  - line 195 [controlHeight] `.frame(width: rem(28), height: rem(28))`
  - line 195 [freeRem] `.frame(width: rem(28), height: rem(28))`
  - line 195 [freeRem] `.frame(width: rem(28), height: rem(28))`
  - line 204 [controlHeight] `.frame(width: rem(28), height: rem(28))`
  - line 204 [freeRem] `.frame(width: rem(28), height: rem(28))`
  - line 204 [freeRem] `.frame(width: rem(28), height: rem(28))`
  - line 217 [duration] `withAnimation(.easeInOut(duration: 0.15)) { isHovered = hovering }`
  - line 217 [motion] `withAnimation(.easeInOut(duration: 0.15)) { isHovered = hovering }`
  - line 267 [duration] `withAnimation(.easeInOut(duration: 0.15)) { isHovered = hovering }`
  - line 267 [motion] `withAnimation(.easeInOut(duration: 0.15)) { isHovered = hovering }`
- `speaker-backfill-review-view.swift`
  - line 706 [strokeWidth] `.strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1)`
  - line 783 [stepValue] `static var suggestionTitleSpacing: CGFloat { rem(2) }`
- `transcript-bubble.swift`
  - line 55 [strokeWidth] `style: StrokeStyle(lineWidth: 1, dash: isPartial ? [4, 3] : [])`
  - line 84 [plain] `.buttonStyle(.plain)`
- `veil-keyboard.swift`
  - line 78 [layer] `if window.level == 0 { found[window.owner] = window.number }`
  - line 90 [layer] `windows.first { $0.owner == app && $0.level == 0 }`
- `zoom.swift`
  - line 52 [stepValue] `static let textFloor: CGFloat = 11`

### Inventories for step 4 and step 6

### Deprecated alias uses, with the successor for each

The widened `deprecated` rule counts 37 uses in 21 files, outside the tokens folder. `listAsh` goes to `textLabel`, `listAshHex` to `textLabelHex`, `listIron` to `surfaceMark`, and the fluid `cardGap` to `fluidCardGap`. No use of `listIronHex` stands outside the tokens folder. The page grid `cardGap` and the insights `cardGap` are not this alias and keep their names.

| File | Line | Alias use | Successor |
|---|---:|---|---|
| `activity-list-components.swift` | 280 | `listAsh` | `textLabel` |
| `design-system/atoms/avatar.swift` | 37 | `listIron` | `surfaceMark` |
| `design-system/atoms/key-cap.swift` | 160 | `listAsh` | `textLabel` |
| `design-system/atoms/switch-style.swift` | 36 | `listAshHex` | `textLabelHex` |
| `design-system/atoms/switch-style.swift` | 121 | `listAsh` | `textLabel` |
| `design-system/molecules/form-parts.swift` | 362 | `listAsh` | `textLabel` |
| `design-system/molecules/list-row.swift` | 592 | `listAsh` | `textLabel` |
| `design-system/molecules/list-row.swift` | 606 | `listAsh` | `textLabel` |
| `design-system/molecules/list-row.swift` | 779 | `listIron` | `surfaceMark` |
| `design-system/molecules/list-row.swift` | 859 | `listAsh` | `textLabel` |
| `design-system/molecules/list-row.swift` | 944 | `listIron` | `surfaceMark` |
| `design-system/molecules/list-row.swift` | 968 | `listAsh` | `textLabel` |
| `design-system/molecules/list-row.swift` | 975 | `listAsh` | `textLabel` |
| `design-system/molecules/list-row.swift` | 989 | `listAsh` | `textLabel` |
| `design-system/molecules/list-row.swift` | 1047 | `listAsh` | `textLabel` |
| `design-system/molecules/search-bar.swift` | 407 | `listAsh` | `textLabel` |
| `design-system/molecules/search-bar.swift` | 528 | `listAsh` | `textLabel` |
| `design-system/molecules/section-header.swift` | 103 | `listAsh` | `textLabel` |
| `design-system/molecules/section-header.swift` | 107 | `listAsh` | `textLabel` |
| `design-system/molecules/setup-steps.swift` | 220 | `listAsh` | `textLabel` |
| `design-system/molecules/setup-steps.swift` | 274 | `listAsh` | `textLabel` |
| `design-system/molecules/setup-steps.swift` | 286 | `listAsh` | `textLabel` |
| `design-system/molecules/setup-steps.swift` | 488 | `listAsh` | `textLabel` |
| `design-system/molecules/underline-tabs.swift` | 330 | `listAsh` | `textLabel` |
| `design-system/organisms/folder-tree-row.swift` | 210 | `listAsh` | `textLabel` |
| `design-system/organisms/meetings-folder-browser.swift` | 336 | `listAsh` | `textLabel` |
| `design-system/organisms/meetings-folder-browser.swift` | 363 | `listAsh` | `textLabel` |
| `design-system/organisms/recording-indicator-picker.swift` | 262 | `listIron` | `surfaceMark` |
| `granola-import-view.swift` | 181 | `listIron` | `surfaceMark` |
| `insights-ranking-view.swift` | 342 | `TranscriberFluidLength.cardGap` | `TranscriberFluidLength.fluidCardGap` |
| `meeting-chat-view.swift` | 983 | `listAsh` | `textLabel` |
| `models-list-layout.swift` | 1472 | `listAsh` | `textLabel` |
| `models-view.swift` | 4848 | `listAsh` | `textLabel` |
| `onboarding-view.swift` | 997 | `listAsh` | `textLabel` |
| `onboarding-view.swift` | 3108 | `listAsh` | `textLabel` |
| `person-voice-detail-view.swift` | 38 | `listAsh` | `textLabel` |
| `shortcuts-view.swift` | 789 | `listAsh` | `textLabel` |

Inside the tokens folder the aliases stand as declarations, not uses: `listIronHex`, `listIron`, `listAshHex` and `listAsh` in `design-system/tokens/theme.swift` lines 364 to 373, `cardGap` in `design-system/tokens/fluid.swift` lines 50 to 51, and four catalog rows that read the old values in `token-catalog.swift`. Step 7 removes the declarations and rewrites the catalog rows.

### Blue `info` uses

Direct uses of `TranscriberTheme.info`, `TranscriberTheme.infoHex` and the chart role `chartCategory1` (the same blue hex `0x56C2FF`) outside the tokens folder. The token definitions stand in `palette.swift` line 57 and `theme.swift` lines 476 and 477, and `chartCategory1` in `theme.swift` line 554.

| File | Line | Use | Meaning | Verdict |
|---|---:|---|---|---|
| `notch-indicator-controller.swift` | 572 | `infoHex` | Computer use status in the notch | Agent activity. Stays blue. |
| `computer-use-cursor-overlay.swift` | 91 | `infoHex with alpha 0.16` | Fill of the computer use cursor ring | Agent activity. Stays blue. The 0.16 is an alpha, not a time (see odd sizes). |
| `computer-use-cursor-overlay.swift` | 96 | `infoHex` | Stroke of the computer use cursor ring | Agent activity. Stays blue. |
| `floating-indicator-controller.swift` | 1504 | `infoHex with alpha 0.7` | Edge of the pill while the agent acts on screen. The comment at line 1503 says the agent is acting. | Agent activity. Stays blue. |
| `models-list-layout.swift` | 76 | `info` | Ink of the update and active update model states | An available update. Stays blue. |
| `about-view.swift` | 190 | `info` | Icon ink when an update is available | An available update. Stays blue. |
| `design-system/organisms/call-notice.swift` | 340 | `info` | Fill of the call countdown strip outside the final second | Outside the allowed meanings. Decided: amber `warningText` at every point in step 6. |
| `local-storage-usage-view.swift` | 18 | `info` | Colour of the downloaded models group in the storage list and bar | Outside the allowed meanings. The storage group is judged in this phase (step 6 ledger). No lane changes it. |
| `notes-block-editor.swift` | 1260 | `info` | Text colour named `blue` for a note passage | Outside the allowed meanings. The note text colour is judged in this phase (step 6 ledger). No lane changes it. |
| `meeting-notification-controller.swift` | 811 | `infoHex` | Initial value of `MeetingNotificationCardPreview.progressColorHex` | Outside the allowed meanings, and nothing reads the field. Step 6 removes it with grep proof. |
| `design-system/molecules/list-row.swift` | 857 | `info` | Ink of a setup status whose tone is `.info` | The tone branch stays. The hue means agent activity, an available update or a chart series, and a row that takes the `.info` tone reports one of those. No caller passes a `.info` badge tone today (proof below). |
| `design-system/molecules/list-row.swift` | 1046 | `info` | Dot colour of a row whose tone is `.info` | Same verdict as line 857. |

Chart uses of `chartCategory1`, all inside charts and badges and allowed: `insights-ranking-view.swift` line 64, `design-system/organisms/line-chart.swift` line 140, `design-system/organisms/achievement-card.swift` line 30, `design-system/organisms/bar-chart.swift` line 107, `insights-view.swift` lines 311, 315 and 1664.

Indirect blue through `TranscriberNotice` style `.info`. The panel and compact presentations draw the `.info` status tone (blue ink, fill and border, `notice.swift` lines 265 to 269, 309 to 311, 380 to 386 and 421 to 425). The bar, toast, banner, blocker and outcome presentations draw neutral inks for `.info`, so those sites are not blue uses:

| File | Line | Presentation | Verdict |
|---|---:|---|---|
| `models-view.swift` | 3335 | panel (default) | Update notice. Allowed, an available update. |
| `models-view.swift` | 3990 | panel (default) | Model update notice. Allowed, an available update. |
| `meeting-templates-view.swift` | 1394 | panel | Kept draft notice. Outside the allowed meanings, drawn blue today. Judged in the step 6 ledger. |
| `meeting-templates-view.swift` | 1401 | panel | Draft keeper notice. Outside, as line 1394. |
| `meeting-templates-view.swift` | 1431 | panel | Block removed notice. Outside, as line 1394. |
| `meeting-templates-view.swift` | 1438 | panel | Blocks unavailable reason. Outside, as line 1394. |
| `meeting-templates-view.swift` | 2213 | panel | Import or export banner message when it is not an error. Outside, as line 1394. |
| `activity-list-layout.swift` | 664 | bar | Not a blue use. The bar draws neutral inks for `.info`. |
| `onboarding-view.swift` | 1781 | bar | Not a blue use, as line 664. The lock symbol draws in the secondary ink. |
| `design-system/organisms/action-bar.swift` | 539 | toast | Not a blue use. The toast draws the secondary ink, and its action takes the accent text role. |
| `insights-ranking-view.swift` | 267 | outcome | Not a blue use. The outcome tone for `.info` is nil, so the inks stay neutral. |
| `design-system/organisms/sidebar-view.swift` | 1873 | outcome | Not a blue use, as line 267. |
| `insights-view.swift` | 1241 | outcome | Not a blue use, as line 267. |
| `insights-view.swift` | 2312 | outcome | Not a blue use, as line 267. |

The `.info` badge tone has no live caller today. `grep -rn 'tone: .info' app/native/sources/native-app --include='*.swift'` prints no badge tone use, and `MeetingStatus.badgeTone` in `meeting-list-item-view.swift` lines 330 to 337 never returns `.info`. The form callout tone `.info` in `design-system/molecules/form-parts.swift` line 108 only picks the info glyph and draws it in the secondary ink, so it is not a blue use either.

### Dead roles, with grep proof

A role is dead when the widened `deadToken` rule finds no caller outside `design-system/tokens/` in the app sources. The proof for each role is the same command with its name: `grep -rnw --include='*.swift' '<name>' app/native/sources/native-app` prints only lines under `design-system/tokens/` (the declaration, a tokens-folder use, and the catalog row). Test references stand in the table because spec edge cases say a role whose only caller is a test is dead for this rule.

| Role | Declared | Use inside the tokens folder | Outside tokens in app sources | In tests | Verdict |
|---|---|---|---|---|---|
| `chatScrim` | theme.swift:450 | None beyond its own opacity constant | 0 lines | Export, tier and chat settings tests read its value | Dead. Step 7 removes it, its constant and its catalog row. |
| `chatScrimOpacity` | theme.swift:449 | Reads in `chatScrim` at line 450 | 0 lines | Export test reads its value | Dead outside the folder, as `chatScrim`. Step 7. |
| `suggestionProgress` | theme.swift:496 | None | 0 lines | Export test reads its value | Dead, and one of the four `#3D8FFF` roles step 6 removes. |
| `onSuccess` | theme.swift:508 | None | 0 lines | Export test reads its value | Dead. Step 7. |
| `joinAction` | theme.swift:513 | None | 0 lines | Export and mode style tests read its value | Dead. Step 7. |
| `joinActionSecondary` | theme.swift:514 | None | 0 lines | Export and mode style tests read its value | Dead. Step 7. |
| `onJoinAction` | theme.swift:515 | None | 0 lines | Export test reads its value | Dead. Step 7. |
| `surfaceBorderAlpha` | theme.swift:347 | Reads in `surfaceBorder` at line 349 | 0 lines | Export test reads its value | No outside caller. The inside use stays until a caller outside the folder reads the alpha, or step 7 folds it into its role. |
| `borderStrongAlpha` | theme.swift:351 | Reads in `borderStrong` at line 352 | 0 lines | Export test reads its value | No outside caller, as `surfaceBorderAlpha`. |
| `accentShadeHover` | theme.swift:432 | None | 0 lines | Colour roles and neutral accent tests read its value | Dead outside the folder. Step 7. |
| `feedbackDuration` | motion.swift:13 | Reads in `feedback` at line 20 | 0 lines | Atom and export tests read its value | No outside caller. Motion roles read it inside the folder, so the lane that moves a duration caller settles it or step 7 removes it with the test reads. |
| `pressInDuration` | motion.swift:16 | Reads in `pressIn` at line 26 | 0 lines | Atom and export tests read its value | As `feedbackDuration`. |
| `pressReleaseDuration` | motion.swift:17 | Reads in `pressRelease` at line 27 | 0 lines | Atom and export tests read its value | As `feedbackDuration`. |
| `fluidCardGap` | fluid.swift:48 | Reads in the `cardGap` alias at line 51 | 0 lines | Catalog tests compare it with `cardGap` | Not dead by intent. The one caller, `insights-ranking-view.swift` line 342, still reads the alias. Lane F moves that caller to `fluidCardGap` in its deprecated commit, then this count falls. |

`suggestionProgressBar` is not in this count because the checker patterns read colour roles, and it is an `NSColor` role with a caller at `dictionary-suggestion-prompt-controller.swift` line 318. Step 6 removes it with the other three blue roles.

### Odd size sites

Every site outside `design-system/tokens/` and `overlay-artwork/` of corners 5, 7 and 10, icon 15, and times 0.16 and 0.18 seconds. Nothing here changes in steps 0 to 5. The odd-size task draws before and after pictures and waits for the operator answer.

Corners. No site of corner 5 or corner 10 stands outside the tokens folder and overlay artwork. The proof commands print nothing: `grep -rn 'cornerRadius:' app/native/sources/native-app --include='*.swift'` filtered to a literal 5 or 10, `radius: rem(5)`, `radius: rem(10)`, `radius: 5` and `radius: 10`, and a named `[Cc]orner` constant set to 5 or 10. Corner 7 stands at three sites:

| File | Line | Site |
|---|---:|---|
| `design-system/organisms/menu-panel.swift` | 1393 | `static let popUpCorner: CGFloat = 7` |
| `models-list-layout.swift` | 1359 | `TranscriberSelectionPlate(..., radius: rem(7))` |
| `shortcuts-view.swift` | 1358 | `TranscriberSelectionPlate(..., radius: rem(7))` |

Icon 15 stands at eleven sites. The last two are layout allowances built from a 15 icon slot, so a snap of the slot moves them with it:

| File | Line | Site |
|---|---:|---|
| `design-system/molecules/list-row.swift` | 36 | `static let iconBoxSide: CGFloat = 15` |
| `design-system/molecules/list-row.swift` | 101 | `static let setupStatusGlyphSize: CGFloat = 15` |
| `design-system/molecules/toolbar-tabs.swift` | 44 | `static let iconSize: CGFloat = 15` |
| `design-system/organisms/action-panel.swift` | 813 | `static let iconColumnWidth: CGFloat = 15` |
| `meetings-today-overview.swift` | 302 | `static let disclosureIconBox: CGFloat = 15` |
| `activity-list-components.swift` | 621 | `static let iconSide: CGFloat = 15` |
| `dictionary-view.swift` | 17 | `static var iconBoxSize: CGFloat { rem(15) }` |
| `floating-indicator-controller.swift` | 2541 | `let iconW: CGFloat = 15` |
| `floating-indicator-controller.swift` | 2610 | `let iconSize = NSSize(width: 15, height: 15)` |
| `design-system/organisms/menu-panel.swift` | 148 | `let icon: CGFloat = action.symbol.isEmpty ? 0 : 15 + 10` (the icon slot plus its gap) |
| `design-system/organisms/menu-panel.swift` | 374 | `showsIcons ? 15 + 10 : 0` in a width sum (the same slot and gap) |

Times 0.16 and 0.18 seconds stand at eight animation sites:

| File | Line | Site |
|---|---:|---|
| `floating-indicator-controller.swift` | 1493 | `context.duration = 0.16` |
| `floating-indicator-controller.swift` | 1625 | `context.duration = 0.18` |
| `floating-indicator-controller.swift` | 1734 | `context.duration = 0.18` |
| `floating-indicator-controller.swift` | 3335 | `bounce.duration = 0.16` |
| `floating-indicator-controller.swift` | 3386 | `return 0.18` in `transitionDuration(from:to:wasHovered:isHovered:)` |
| `floating-indicator-controller.swift` | 3388 | `return 0.16` in the same function |
| `meeting-recorder-view.swift` | 81 | `static let expandDuration = 0.16`, read at line 377 |
| `meeting-templates-blocks-view.swift` | 54 | `static let moveDuration = 0.18`, read at lines 821, 876, 902, 1537 and 1550 |

The recorder and templates values are named constants with several readers, listed at their declarations. Every other 0.16 and 0.18 outside the tokens folder and overlay artwork is not an animation time:

| File | Line | Why it is not in the odd-size task |
|---|---:|---|
| `notch-indicator-controller.swift` | 320 | Delay before work runs (`asyncAfter`), not an animation duration. |
| `notch-indicator-controller.swift` | 876 and 1056 | Edge intensity state value, not a time. |
| `hotkey-monitor.swift` | 33 | Double tap guard delay. A service time, not motion. |
| `accessibility-permission-guide-controller.swift` | 48 | Share of a window height, not a time. |
| `meeting-neural-aec.swift` | 701 | Share of a peak level, not a time. |
| `computer-use-cursor-overlay.swift` | 91 | Alpha of the cursor fill, not a time. |
| `floating-indicator-controller.swift` | 1744, 3358, 3361 and 3368 | Alpha of a white colour, not a time. |
| `floating-indicator-controller.swift` | 2016 | Delay before work runs, not an animation duration. |
| `floating-indicator-controller.swift` | 2479 | Share of a sine wave in an opacity, not a time. |
| `control-styles.swift` | 104 | Alpha of an edge state, not a time. |
| `chime-synth.swift` | 45, 62 and 97 | Note start times and decays in a sound, not motion. |
| `design-system/molecules/setup-steps.swift` | 146 | Ratio of a corner to a mark size, not a time. |

### Start pictures, drawn twice

The start pictures were drawn twice from the same compiled copy
(`/Users/michelkerkmeester/Library/Caches/transcriber/layout-032`) with
`python3 LAY/batch.py <cache> <out> - ""` for every shot. One process
for all shots timed out at 900 seconds with 227 pictures, so each set
ran in four parts with `TRANSCRIBER_SCREENSHOT_PART=1/4` to `4/4`, the
split the render test itself defines. The first set stands in
`/Users/michelkerkmeester/transcriber-recovery/lanes/d129/layout/runs/032/start`
(parts 1 to 4, 975 pictures) and is the set the lanes compare against.
The second set stands in
`/Users/michelkerkmeester/transcriber-recovery/lanes/d129/layout/runs/032/start2`
(973 pictures). The partial first attempt stands in
`/Users/michelkerkmeester/transcriber-recovery/lanes/d129/layout/runs/032/start-partial-timeout`
and is not a start set.

961 pictures are byte identical between the sets. Each part run printed
RESULT FAILED with the same rendering test issue counts in both sets
(part 1: 8 issues, part 2: 4, part 3: 9, part 4: 7; no registered item
region to right-click, folder and date menus that did not open, and
same-bytes pairs). The pictures were still written. Those issues stand
on the joined head and no app code changed in this step.

Five pictures differ in bytes. Each pair was looked at side by side.
The layout, words and colours are the same in both. The shimmer
sweep on the loading bars stands at a different point, because the
sweep animates while the picture is taken:

| Picture | Differing pixels |
|---|---:|
| `screens/dark/23o-settings-page-wide-loading.png` | 17885 of 1296000 |
| `screens/dark/23p-settings-page-narrow-loading.png` | 18670 of 666000 |
| `screens/dark/28g-calendar-loading.png` | 5331 of 883600 |
| `screens/dark/46j-search-loading.png` | 239 of 361760 |
| `screens/dark/insights-story-loading.png` | 21446 of 610500 |

Sixteen pictures stand in one set only. Each was looked at. Each is a
correct drawing of its named state, so neither set alone holds every
drawn state:

Only in the first set (components): `components/dark/avatar.png`,
`components/dark/divider.png`, `components/dark/model-picker-header.png`,
`components/dark/pane-header.png`, `components/dark/search-field.png`,
`components/dark/shortcut-hint.png`, `components/dark/sidebar-overlay.png`,
`components/dark/stats-line.png`, `components/dark/stepped-slider.png`.

Only in the second set: `screens/dark/23ad-sidebar-capture-first-rail.png`,
`screens/dark/23p-sidebar-live-rail-long.png`,
`screens/dark/23x-sidebar-live-many-folders.png`,
`screens/dark/23y-sidebar-paused-and-processing.png`,
`screens/dark/calendar-empty-day.png`, `screens/dark/calendar-narrow.png`,
`screens/dark/calendar-week-next.png`.

The five loading pictures and the sixteen single-set pictures are not
proof of identity for any lane, in the same way as the moving pictures
of the manifest. Every other picture (961) is byte identical between
the two runs.
