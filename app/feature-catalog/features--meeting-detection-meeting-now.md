---
title: "Skilled Transcriber app: Meeting detection, meeting now"
description: "Feature catalog for the meeting detection category of the app skill."
version: 1.3.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "meeting now overlay"
  - "meeting overlay"
  - "meeting starting prompt"
  - "meeting now lead time"
  - "overlay artwork"
---

# Skilled Transcriber app: Meeting detection, meeting now

[All features](feature-catalog.md) · [Meeting now overlay](#meeting-now-overlay)

---

## Meeting now overlay

Use the Meeting now overlay to act on an upcoming calendar meeting without leaving the app you are in. A card on every display shows the countdown and the join or transcribe actions.

### How it works

#### What the card shows

- The overlay is a veil over every display, above every app and the menu bar, when a calendar meeting is about to start or is already running.
- A person sets it in Settings, on the **Meetings** pane under **Before a meeting**, with the **Show a full-screen notice** switch and the **Reminder time** menu.
- The overlay appears one minute before the start by default.
- The card shows the meeting title, the start and end time and the attendee names.
- A countdown becomes **Starting now** and then **Started N min ago**.
- The card shows the platform a known link opens.
- The card shows the **Capture** label with the Live meeting and In person switch on the line below it.
- The card shows the split join or transcribe action, **Snooze 1 min** and **Dismiss** with Escape.

#### Which events qualify

- `MeetingNowLeadTime` holds the choices `at_start`, `one_minute`, `three_minutes` and `five_minutes`. `seconds` turns each choice into a `TimeInterval`.
- `MeetingNowLogic.candidate` filters the visible calendar events with the same rules as the rest of the app.
- A candidate is due from the lead boundary until the event end.
- An overlay that is already open stays while its event is listed.

#### One overlay at a time

- One overlay shows at a time.
- Overlapping events pick the earliest start. For equal starts they pick the earlier ending event.
- The card carries an informational count of the other due meetings.
- Back-to-back events swap the card at the event boundary without closing the overlay.
- A rescheduled event receives a new `id|epoch` occurrence key, so an earlier dismissal does not carry over to the new time.
- A deleted event clears the overlay on the next evaluation.

#### The join action and the capture switch

- An event with no meeting link resolves through `MeetingJoinDefaultAction.resolved` to **Transcribe only** and leaves the dropdown empty.
- An event with a link keeps the configured default action as the primary button and the other two actions in the dropdown.
- The capture switch reads `MeetingCaptureModeControl.eventMode` from `appState.eventCaptureModes` and calls `controller.setCaptureMode(_:forEventID:)`.
- The chosen mode is the one its recording starts in.

#### The panels on every display

- `checkMeetingNowOverlay` runs from the calendar refresh, on app activation and from one timer rescheduled to the next lead, start, end or snooze boundary.
- `presentMeetingNowOverlay` asks `VeilDisplays` in `veil-displays.swift` to show one `MeetingDisplayPanel` per display in `NSScreen.screens`.
- A mirrored display counts once. All panels show in the same turn, even while the app is hidden or its window is closed.
- The set stays up for the occurrence.
- `VeilDisplays` is the one owner of the panels, the key panel, the shared countdown clock and the sound session. It also owns the observers for screen changes, activation and clicks.
- The controller asks it to show, hide and return its frames.
- It closes global search when any veil frame covers the dashboard.
- Each panel sits one level above the menu bar and below the pop-up menu level, so the Join options panel still opens above it.
- Each panel joins every space and full-screen app.
- Every display gets its own borderless panel in the same turn, with the same background and the same full card with working buttons.
- The decision cannot hide behind another app and can be answered on the display the person looks at.
- Each card sizes itself to its display, including portrait, small, wide and scaled displays.
- A card grows with the zoom where that display holds it, shrinks on a narrow display and stays whole on portrait, short and small displays.
- The panels share one state in `AppState`, so a capture mode picked on one card shows on all.
- Any action on any card or Escape closes every panel at once.

#### The keyboard

- Exactly one panel holds the keyboard: the panel under the pointer at the start, then the panel that was clicked.
- No panel takes the key back from another panel of the set.
- The key panel floats, so it becomes key while another app is active.
- The key panel runs the moving artwork and speaks for the set.
- The other panels draw the same artwork still and start moving when they become key.
- The countdown runs on every panel from one shared clock, with one sound and one VoiceOver announcement for the set.
- The veil takes the keyboard and every click without activating Skilled Transcriber, so nothing lands in a covered app and that app stays frontmost behind it.
- When another app comes forward, `reclaimKeyboard` takes the keyboard back after that app settled and the key gate waits for Tab again.
- The veil's own menu, an app alert and a macOS password prompt keep the keyboard.
- A window, the desktop or a search panel on a display without a veil also keeps the keyboard.
- A covered window is judged against every veil frame. The veil looks again each second while an uncovered window has the keyboard.
- `VeilKeyboardRule` decides which window holds the keyboard from the surest sign it has. It judges the frame against every veil and treats one that holds every veil as no sign of a display.
- An unknown place counts as covered.

The signs come in this order:

1. With Accessibility access, the focused element, which also names a search panel of an app that is not in front.
2. The last click beside the veil on the desktop or a floating window. It counts until another app comes forward, that window closes, the app shows another document or a click lands on a document or the Dock.
3. The focused window of the app in front.
4. Its frontmost document.
5. Only then one of its floating windows, so a floating video never stands in for the document.

#### Displays, other apps and the dashboard

- A display that comes, goes, moves or changes size while the veil is up gets a panel, loses its panel or gets its new frame.
- When the key display goes, another panel takes the keyboard.
- With no screens the set waits without crashing. The panels return with the first screen while the meeting is still due.
- A display without a veil keeps the dashboard's shortcuts, its VoiceOver content, an open search and an open sheet.
- A dashboard on any display a veil covers gives way. Its sheet blocks presentation while the veil would cover it.
- Dictation and Computer Use send their text and keys to the window that holds the keyboard.
- The veil stays away while one of them works, steps aside when one starts and comes back half a second after the last keys left (`isDeliveringToFrontApp`).
- Every key but Escape stops at the veil until Tab enters the card on the key panel, so typing left over from a covered app never joins or records.
- Escape is handled once by the key panel and closes every panel of the set.
- While the overlay owns an occurrence, `handleUpcomingMeeting` and the starting-now timer suppress the scheduled-meeting panel for that event.
- A sheet on a dashboard behind any veil, an app alert, running dictation work or an incomplete onboarding leaves the panel as the fallback at the start time.
- A due veil that waits for an alert or a sheet looks again every half second, so it appears right after the dialog closes.
- An alert that opens over the veil moves it aside.
- Hiding the veil frees every panel's view, monitors, observers and clock.
- The dashboard content beneath the veil is hidden from VoiceOver while a veil covers its window. Its key monitors are suspended while the veil is up.
- The overlay settings decode to their defaults when an older config omits them.

#### The card layout

- The card follows the approved Meeting board: a 472 point raised card with a 28 point inset, a 20 point corner radius and 24 points of outer clearance.
- The status carries the clock glyph, the countdown or elapsed label, the No meeting link badge when the event has no link and the time range at the right.
- `widestTimeLabels` reserves the longest line the clock can show, so the layout holds from the countdown to the end and no tick moves the buttons.
- When the badge does not fit beside the time, as at 125 percent zoom, it takes its own line below.
- At still larger sizes the time range takes its own line too.
- Below the status sit the 24 point medium title, the platform row, the attendee stack with names and a divider.
- The Capture block follows, with its label on its own line above the named Live meeting and In person segments, so the switch can never squeeze the label.
- The source explanation reads "Records call audio and your microphone." or "Microphone only."
- Join & transcribe sits at the left, with Snooze 1 min and Dismiss with its Escape cap at the right.
- The Capture block always sits above the action group. The action slots stay fixed across the start boundary.
- With microphone access granted, a no-link event shows the No meeting link badge, names In person on the Capture line with the explanation "Microphone only.", keeps Transcribe only as the sole action and omits the platform row and the chevron menu.
- When macOS denies the microphone on an event with a link, the warning reads "Microphone access is off." with "Review access", which opens the microphone pane of System Settings.
- Join only is then the sole primary action. The explanation reads "Nothing is recorded until access is on."
- In the last three seconds before the start the clock glyph and line turn amber and keep their words.
- When the zoomed labels no longer fit one row, as at 125 percent zoom, the primary spans its row and Snooze and Dismiss group below it.
- The card shrinks on a display narrower than itself.
- Escape closes an open action panel first. The VoiceOver entry lands on the title only.
- The status line announces only when it moves between upcoming, the final seconds and started.
- `MeetingNowOverlay` in `design-system/organisms/meeting-now-overlay.swift` draws the approved card.
- A split button is one face with one hairline between its halves, which are square where they meet.

#### The artwork behind the card

- Behind the card, the selected theme draws its animated or Metal shader background, while the card and every control stay opaque and on the design tokens.
- The artwork host reads the selected theme from the theme engine.
- Its background layer draws the theme's solid, gradient or fallback picture fill.
- For a blur theme such as Midnight with **Reduce transparency** off, it draws the desktop blurred until no text can be read and darkened by at least 55 percent.
- With **Reduce transparency** on, it draws the sharp desktop through a plain dark layer at 75 percent opacity without a blur view.
- A preview with no desktop behind it keeps the opaque ground.
- The background then draws the animated Canvas effect or the Metal shader effects (`liquid`, `silk`, `nebula`, `ink`, `rain`, `starfield`, `aurora`, `fog`, `synthwave`).
- It then draws tint, grain, vignette and the urgency glow.
- The shaders compile from source at first use against a GPU frame budget.
- A Mac without Metal, a compile failure or the static quality tier falls back to the Canvas effect.
- `OverlayArtworkQuality` stores the `full`, `reduced` or `static` tier in `overlayArtworkQuality` UserDefaults.
- The Overlay artwork quality segmented control in Settings, Appearance, Themes calls `OverlayArtworkQuality.store`.
- `OverlayShaderScaleController` classifies measured GPU frame time through `OverlayArtworkQuality.tier(forFrameTimeMilliseconds:)` and steps the render scale between the shader tier tokens as frames slow down or speed up.
- The resolved tier reaches `OverlayBackgroundView` and its urgency layer as a value.
- The urgency glow reads the host-set quality environment, so the static tier holds the artwork, the urgency layer and the glow still together.
- The Meeting now veil draws the same opaque card on every theme, so time and actions never sit over changing light.
- `OverlayCompositionView` is exercised by `overlay-artwork-tests.swift`.
- `AppearanceThemeThumbnail` draws the Settings thumbnails.
- `OverlayThemePreview` renders `MeetingNowOverlay` directly for connector previews.
- `OverlayUrgency` computes the level and pulse from the time to the start.
- `OverlayMotion` turns every entrance and urgency animation off under Reduce Motion.
- A frozen render moment draws the same still frames for snapshots.

### Limits

- An all-day event and a hidden event never show. An event without a link never shows while **Only show events with a meeting link** is on.
- A running or starting recording yields no overlay.
- When Auto-record calendar meetings is on, `isEligible` rejects every event with a link, whether or not it was already handled, so that event yields no overlay.
- An event on a connected account opens the overlay only once that account has confirmed it.
- A dismissed occurrence stays quiet. A snooze hides it for 60 seconds.
- The people line shows at most four attendee names plus a count and never draws an email address.
- Escape and Dismiss only clear the overlay and never stop an established recording.
- A no-link event offers no primary action while the microphone is blocked.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/design-system/organisms/meeting-now-overlay.swift` | Code | line 19: MeetingNowLeadTime defines the lead choices, line 56: MeetingNowCandidate holds the due event and its lines, line 102: MeetingNowLogic selects the candidate and next boundary, line 183: peopleLine caps names and hides emails |
| `native/sources/native-app/design-system/organisms/meeting-now-overlay.swift` | Code | line 946: MeetingNowOverlay draws the approved card, status line, platform, attendee stack, named Capture block, microphone notice and action group over the selected theme's artwork layer |
| `native/sources/native-app/design-system/organisms/meeting-now-overlay.swift` | Code | line 1592: MeetingDisplayPanel covers one display of the set above every app |
| `native/sources/native-app/design-system/organisms/meeting-now-overlay.swift` | Code | line 1850: MeetingDisplayContent feeds the card from the app state and the microphone access |
| `native/sources/native-app/veil-displays.swift` | Code | VeilDisplays owns one panel per display, the key panel, the shared clock, one sound and the display observers. VeilDisplay holds a display frame as a value |
| `native/sources/native-app/veil-keyboard.swift` | Code | VeilKeyboardRule picks the window that has the keyboard against every veil frame. VeilKeyboardReader reads the windows, the clicked window and the Accessibility focus |
| `native/sources/native-app/overlay-artwork/animated-backgrounds.swift` | Code | OverlayBackgroundView, OverlayAnimatedLayer and OverlayArtworkQuality draw the theme backgrounds, Canvas effects and quality tiers |
| `native/sources/native-app/overlay-artwork/shader-background.swift` | Code | OverlayShaderPipelines, OverlayShaderLayer and OverlayShaderScaleController compile and draw the Metal effects, fall back to Canvas and hold the frame budget |
| `native/sources/native-app/overlay-artwork/compositions.swift` | Code | OverlayComposition, OverlayCompositionView and the shared card parts lay out the classic and twelve designed compositions on the design system tokens |
| `native/sources/native-app/appearance-view.swift` | Code | AppearanceThemeThumbnail draws the Settings theme thumbnails |
| `native/sources/native-app/overlay-theme-preview.swift` | Code | OverlayThemePreview renders MeetingNowOverlay directly for connector previews |
| `native/sources/native-app/overlay-artwork/urgency-motion.swift` | Code | OverlayUrgency, OverlayMoment and OverlayMotion run the urgency clock, entrance effects and Reduce Motion rules |
| `native/sources/native-app/dashboard-root-view.swift` | Code | line 1237: transcriberKeyMonitorsSuspended and accessibilityHidden quiet the dashboard while the veil is up |
| `native/sources/native-app/controller.swift` | Code | line 5343: checkMeetingNowOverlay evaluates the policy and schedules one timer. presentMeetingNowOverlay, dismissMeetingNowOverlay, snoozeMeetingNowOverlay and meetingNowOverlayDidAct own the lifecycle and panel suppression |
| `native/sources/native-app/app-state.swift` | Code | line 420: meetingNowOverlay publishes the candidate to the window |
| `native/sources/native-app/models.swift` | Code | line 2247: showMeetingNowOverlay and line 2426: meetingNowLeadTime store the settings with their coding keys and defaults |
| `native/sources/native-app/settings-definitions.swift` | Code | line 172: toggle declares `meeting_now_overlay`, line 675: menu declares `meeting_now_lead_time` |
| `native/sources/native-app/settings-view.swift` | Code | line 3520: settingsControl shows the "Show a full-screen notice" switch and the "Reminder time" menu in "Before a meeting" |
| `native/tests/transcriber-tests/meeting-now-overlay-tests.swift` | Test | Checks the lead boundary, start and end labels, eligibility, no-link action, overlap, back-to-back swap, reschedule and delete, people line, config defaults, dismiss, snooze, Escape, the final-seconds urgency, the blocked Join only action, the veil panel's configuration, six invented display frames giving six panels with mirrored frames counted once, one key panel and its click change, an action on the third panel closing all six, displays added and removed while shown and no screens coming back, an alert keeping the keyboard, a dashboard on any covered display counting as covered, a six-panel set opening and closing twenty-five times leaving nothing behind, the cost of one and six panels with one key panel and one clock and one sound, its key routing across displays and alerts, the rule that finds the keyboard against every veil frame, its buttons holding their place while the clock runs and its compact actions, ownership and next boundary |
| `native/tests/transcriber-tests/meeting-notification-controller-tests.swift` | Test | Checks that the overlay owns a due, dismissed or snoozed occurrence so the scheduled panel stays quiet |
| `native/tests/transcriber-tests/computer-use-settings-tests.swift` | Test | Checks that both overlay settings read back through the shared definitions and persist |
| `native/tests/transcriber-tests/floating-surfaces-tests.swift` | Test | Checks the status line, source explanations, no-link variant, capture block order, stable action slots, Escape layering and announcement suppression |
| `native/tests/transcriber-tests/overlay-artwork-tests.swift` | Test | Checks every animated background and every built-in theme at the fixed snapshot sizes, the Metal shader compile and Canvas fallback, the quality tiers and scale controller, every overlay composition at the fixed sizes, the urgency clock and Reduce Motion |
| `native/tests/transcriber-tests/screenshot-reference-render-tests.swift` | Test | Draws the veil before the start, started, without a link at 100 and 125 percent zoom, with compact actions at 125 percent zoom, with the Options panel open over Terminal, in person over Aurora, soon over Lo-fi Rain, in the final seconds over Nebula and with the microphone blocked, from invented fixtures |

Origin: fork-added (meeting-now-overlay)

### Related

- [Scheduled meeting reminders](features--meeting-detection-scheduled-meetings.md#scheduled-meeting-reminders) - Keeps the small panel as the fallback for events the overlay does not own
- [Default join action](features--meeting-detection-scheduled-meetings.md#default-join-action) - Decides the primary action and the dropdown labels
- [Live meeting or In person](features--meeting-recording-live-recording.md#live-meeting-or-in-person) - Supplies the Live meeting and In person switch and its hook
