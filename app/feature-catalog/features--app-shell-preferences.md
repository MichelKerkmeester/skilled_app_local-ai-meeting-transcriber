---
title: "Skilled Transcriber app: APP SHELL"
description: "Feature catalog for the APP SHELL category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "launch at login"
  - "start app at login"
  - "login item"
  - "open at login"
  - "permissions settings"
  - "grant microphone access"
  - "accessibility permission"
  - "input monitoring permission"
  - "privacy mode"
  - "private mode"
  - "stop saving activity"
  - "local content retention"
  - "local storage usage"
  - "storage usage"
  - "disk usage"
  - "app data size"
  - "clear history"
  - "clear dictation history"
  - "clear meeting history"
  - "delete saved meetings"
  - "delete all dictations"
  - "undo delete"
  - "pending delete"
  - "take back a delete"
  - "deleted by mistake"
---

# Skilled Transcriber app: APP SHELL

## Launch at login

The Launch at login switch registers the app as a login item so macOS starts it when the person logs in.

A person finds the switch in the "General" pane of the "Settings" screen, under "When the app starts".

### How It Works

`launch_at_login` is a toggle definition with the label "Launch at login". `setLaunchAtLogin` passes the value to `LaunchAtLoginCoordinator`, stores the returned registration state in `launchAtLoginRegistrationState` and writes the `launchAtLogin` value back to the config.

`SystemLaunchAtLoginManager` reads `SMAppService.mainApp.status`. It calls `register` when the switch turns on and `unregister` when it turns off. A state of `requiresApproval` counts as requested, so the switch stays on while macOS waits for approval. The "When the app starts" group then shows "Requires approval in System Settings" with an "Open" button that calls `openLaunchAtLoginSettings`.

On startup `reconcileOnStartup` enables the login item when the saved config asks for it and the system reports it off. Otherwise it copies the system state into the config. When the app becomes active while the Settings screen is shown, `refreshLaunchAtLoginState` reads the state again.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/launch-at-login-manager.swift` | Shared | line 36: LaunchAtLoginCoordinator reconciles the saved setting with the system registration state |
| `native/sources/native-app/controller.swift` | Handler | Applies the coordinator result to the config and app state |
| `native/sources/native-app/settings-definitions.swift` | Shared | Defines the `launch_at_login` toggle with the label "Launch at login" |
| `native/sources/native-app/settings-view.swift` | Handler | Shows the "Launch at login" row and the approval prompt |
| `native/sources/native-app/models.swift` | Shared | Stores the `launchAtLogin` value |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/launch-at-login-manager-tests.swift` | Automated test | Checks `LaunchAtLoginCoordinator` startup reconciliation, the enable result and the approval state |

### Related

- Origin: upstream
- [Settings page and panes](features--app-shell-settings.md#settings-page-and-panes) - The Settings screen that holds the switch
- [Dashboard window](features--app-shell-menu-bar.md#dashboard-window) - The window that opens on launch when the setting is on

## Permissions settings

The Permissions section of Settings lists each system permission with its grant state, a grant button and an always-visible arrow button that opens the matching System Settings pane.

A user meets it in the "Privacy" pane of the "Settings" screen. A shortcut toggle that needs access calls `requestSettingsPermissions`, which opens the "Privacy" pane and scrolls it to the section.

### How It Works

The section shows a row for "Microphone", "Accessibility", "Input Monitoring", "Screen Recording" and "Calendars", plus "System Audio" when the Core Audio tap is on. A row reads "Granted" beside a small green dot once access exists. Otherwise it offers a "Grant" button that asks macOS for access and a second button with the help text "Open in System Settings". The "System Audio" row reads "Granted" only when macOS stored that answer, and its "Grant" button opens System Settings after a refusal, because macOS asks only once. The "Calendars" row labels the first button "Open System Settings" when access cannot be requested.

The rows read their state from `interactionPermissionSnapshot`, except "Calendars" and "System Audio", which keep their own state. The screen starts `InteractionPermissionMonitor` while it is open. The monitor reports a new snapshot when a permission changes. `SettingsPermissionRefreshReason` names the moments that reload the section: `.initialDisplay`, `.permissionRequested`, `.settingsSelected` and `.appActivated`. Only `.appActivated` also refreshes the launch at login state. Every reason except `.permissionRequested` rechecks system audio while the Core Audio tap is on.

The last row states "Changed access in System Settings? Restart to apply changes." and offers "Restart app…", which calls `confirmPermissionRestart`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/settings-view.swift` | Handler | line 18: SettingsPermissionRefreshReason names why the section reloads and which reads each reason performs |
| `native/sources/native-app/interaction-permission-monitor.swift` | Shared | `FeaturePermission` holds the request and the privacy pane of each permission. `InteractionPermissionMonitor` polls the grant state |
| `native/sources/native-app/controller.swift` | Handler | `showPermissionsSettings` opens the section and `confirmPermissionRestart` runs the restart alert |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/settings-permission-refresh-reason-tests.swift` | Automated test | Checks which reasons refresh system audio and the launch at login state |
| `native/tests/transcriber-tests/interaction-permission-monitor-tests.swift` | Automated test | Checks that the monitor captures off the main actor, delivers changes there and drops an older capture |

### Related

- Origin: upstream
- [Onboarding permission gate](features--app-shell-onboarding.md#onboarding-permission-gate) - The same permissions during setup
- [Permission drag guide](features--app-shell-onboarding.md#permission-drag-guide) - The drag guide that helps add the app to the list

## Privacy mode

Privacy mode keeps new activity temporary and saves only meetings and their recordings.

The user meets the control at the end of the search row of the meetings list and in the gray line of its activity feed, under the "Privacy" label. The control offers "On" and "Off" for `private_mode`.

### How It Works

Turning the control on calls `setPrivateMode`. That updates `ContentPrivacy`, stores `transcriber.privateMode` in UserDefaults, and clears temporary chat state.

While `ContentPrivacy` is enabled, `beginWrite` rejects new writes from captured sessions with `Failure.ephemeralContent`. `mayLogContent` turns false, so log descriptions drop content. The notice under the activity feed's switch says only meetings and their recordings are saved; the Meetings list keeps the switch alone, without the note. No audio goes to Mistral while Privacy mode is on, from the app or from the command line tool. A meeting that was using it continues with a model on this Mac.

The text on hover and keyboard focus says the same and adds what the control does not stop. Switching clears temporary chats, history from other devices still syncs, and cloud providers still receive the audio and text they are used for. Dictation through OpenAI is one of those, so it keeps sending audio in Privacy mode. Skilled Transcriber sends no usage analytics, so there is no separate analytics preference.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-core/content-privacy.swift` | Shared | line 8: ContentPrivacy enforces local content retention |
| `native/sources/native-app/settings-definitions.swift` | Shared | line 23: privateModeDefinition defines the Privacy mode control |
| `native/sources/native-app/design-system/molecules/stats-line.swift` | Handler | line 85: TranscriberPrivacyControl renders the Privacy control of the Meetings search row and the gray line of the activity feed |
| `native/sources/native-app/design-system/molecules/stats-line.swift` | Handler | line 193: TranscriberPrivacyNote renders the notice under the switch |
| `native/sources/transcriber-core/content-privacy.swift` | Shared | line 69: ServiceAnswerError keeps what a service wrote back out of the log, also with the mode off |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/content-privacy-tests.swift` | Automated test | Covers session revocation, refused writes, private chat storage and the privacy mode retention rules |

### Related

- Origin: upstream
- [Clear history](#clear-history) - Deletes saved history

## App data and downloaded models

The Sync and storage section of Settings shows how much disk space the app data and downloaded models use.

The "Sync and storage" section of Settings shows how much disk space the app data and downloaded models use.

The user meets the section in the "Sync and storage" section of the "General" pane, under the "Sync with iPhone or iPad" row.

### How It Works

`LocalStorageUsageView` scans the support directory and known model roots on a detached utility task and shows the total.

The total row starts collapsed. Clicking App data and downloaded models reveals the bar and the six category rows. Downloaded models then has its own nested expansion for individual models.

The bar takes the three rationed status hues for the first three categories and three grays for the rest, as the color ledger in `design-system/styles/mapping.md` sets. The rows are "Downloaded models", "Meeting audio", "Meeting video", "Notes, transcripts & app database", "Audio waveform cache" and "Other app data".

The user can rescan with the "Refresh storage usage" button. When models are present, the "Downloaded models" row expands to list each model and its size.

`LocalStorageUsage.scan` counts allocated file sizes, skips symlinks and counts overlapping roots and hard links once. It reports available space and keeps a count of locations it could not read. If some files cannot be measured, the view says the totals may be incomplete.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/local-storage-usage-view.swift` | Handler | line 8: LocalStorageUsageView renders the totals, bar and category rows |
| `native/sources/transcriber-core/local-storage-usage.swift` | Shared | line 22: scan walks the support directory and model roots and classifies sizes |
| `native/sources/native-app/settings-view.swift` | Handler | line 771: generalSettingsPane hosts the "Sync and storage" section |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/local-storage-usage-tests.swift` | Automated test | Covers category mapping, link deduplication and missing folders |

### Related

- Origin: fork-changed (raycast-full-look)
- [Clear history](#clear-history) - Deletes dictation and meeting history
- [Settings page and panes](features--app-shell-settings.md#settings-page-and-panes) - Hosts the General pane

## Clear history

Clear history deletes every saved dictation or every saved meeting after a destructive confirmation in the Privacy settings pane.

A user reaches it from the "Your history" group in the "Privacy" section of Settings.

### How It Works

#### The confirmation

The "Your history" group in the "Privacy" settings pane holds the rows "Dictation history" and "Meeting history", each with a "Clear…" button. A row found by the Settings search carries the same button. Both places use `SettingsClearHistoryButton`, which asks its question in an alert built from `SettingsHistory`. The alert title is "Clear dictation history?" or "Clear meeting history?", the message names what the button removes and the destructive button reads "Clear Dictations" or "Clear Meetings". "Cancel" closes the alert and touches nothing.

#### Clearing dictations

Confirming calls `clearDictationHistory`. The call refuses with the alert "Dictation is in progress" while a dictation, a recovery or an audio import runs. Otherwise it marks an audio import as active and clears the traces and dictations in one transaction in a detached task. When the library refuses, the same title shows with the reason, and the dictations, traces, saved failure recordings and kept sound stay. Only after the rows commit does it discard the saved failure recordings and delete the kept dictation sound. A recovery recording or kept sound that cannot be removed shows "Some dictation files are left" with the reason, and clearing once more tries again. Then it refreshes the failed dictation list and the history window.

#### Clearing meetings

Confirming calls `clearMeetingHistory`. It refuses with "Couldn't Clear Meeting History" while a meeting records, starts or still processes. It clears the meeting rows first. When the library refuses, the same title shows with the reason, and every meeting keeps its recording. After the rows it deletes the waveform cache, the saved recordings, the undo records of splits and the transcript copies kept before a repair. It also drains recording files left pending by earlier deletes and discards. When a file cannot be removed, the alert "Some meeting files are left" says so, and clearing once more tries again. It then resets the selected meeting and reloads the history window. The clear also deletes the saved speaker rows. That removes the voice samples behind the People page and the speaker names assigned from them. The "Clear…" button of the "Meeting history" row stays disabled while a meeting records.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/settings-section-list.swift` | Handler | line 984: SettingsClearHistoryButton asks the question and starts the clear |
| `native/sources/native-app/settings-view.swift` | Handler | line 811: SettingsClearHistoryButton stands in the rows of the "Your history" group |
| `native/sources/native-app/controller.swift` | Handler | `clearDictationHistory` and `clearMeetingHistory` delete the history and refuse while work runs |
| `native/sources/transcriber-core/dictation-store.swift` | Shared | `clearDictations` and `clearMeetings` blank the saved rows and mark them deleted |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 1645: clearSpeakerRows deletes every speaker table, so the voice samples and the assigned names go with the history |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/dictation-test-lifecycle-tests.swift` | Automated test | Calls `clearDictationHistory` and expects the dictations and the recovery folder to be gone |
| `native/tests/transcriber-tests/meetings-navigation-tests.swift` | Automated test | Calls `clearMeetingHistory` and expects the saved recordings and waveform cache to be removed |

### Related

- Origin: fork-changed (speaker-identification)
- [App data and downloaded models](#app-data-and-downloaded-models)
- [Settings page and panes](features--app-shell-settings.md#settings-page-and-panes)
- [Voice samples of a person](features--meetings-library-people.md#voice-samples-of-a-person) - The voice samples that clearing meeting history deletes

## Undo after a delete

A delete waits about eight seconds before it runs, the item leaves the pages at once, and a notice with Undo or Command Z takes it back while it waits.

A delete in the app is not final at once. The item leaves the pages immediately, and the real delete runs when about eight seconds are over. While it waits, a notice at the foot of the window says what was deleted and offers Undo. Command Z answers through the window's undo history, so typing in a field keeps its own undo.

The kinds that wait are the meeting, the folder, the dictation, the dictionary word, the meeting template, the cleanup prompt, the style template, the app formatting rule, the theme, the chat, the voice sample and the failed recording. A second delete within the seconds joins the first: one notice, one undo, a fresh count. Clearing a whole history, discarding a recording, calendar events, models and keys are not part of this. They say that they are final.

The wait is held in memory only. The library, the settings and the files stay as they are until the seconds are over. A crash brings the item back, because nothing was written. Undo has nothing to rebuild. No list of deleted things is kept, and iCloud hears of nothing early.

The pages leave the item out while it waits. The lists, the counts, the search results and the settings rows hide it. The reads that decide something still see it: the calendar and a person's timeline leave a waiting meeting out of what they show, but a meeting made again during the wait gives no second meeting. A meeting that records or is processing is never deleted, and the delete asks again at the end of the wait.

Undo takes back everything that has not run yet and puts the selection and the place back where the person stood. The seconds do not run while the pointer or VoiceOver rests on the notice, and the clock stands still while the Mac sleeps, so no delete runs out unseen. When the app quits, the waiting deletes run first. Another writer, such as the command line or iCloud, may remove a waiting item, and then no Undo is offered for it. A delete that failed is in the library still and shows again.

### How It Works

`PendingDeletes` holds the batch of waiting deletes. `add` joins a second delete of the same kind into the running batch and restarts the seconds. `undo()` takes back every delete that has not run, and `undo(kind:id:)` takes back the one delete that holds an item. `commit()` runs the waiting deletes one at a time, when the seconds are over and before the app quits. The timer uses a suspending clock, and `hold` stops the seconds while the pointer or VoiceOver is on the notice.

`PendingDelete` carries the kind, the stored ids that leave, the count the notice says, the real delete as `commit` and the way back as `restore`.

`PendingDeleteBar` draws the notice: the message from `PendingDeleteCopy.message`, an Undo button, and a hold on the seconds while it is hovered or focused. `pendingDeleteNotice(_:)` floats it over the foot of a window's content, so nothing under it moves.

`TranscriberController` in `controller+pending-delete.swift` asks for each kind: `requestDeleteMeeting`, `requestDeleteFolder`, `requestDeleteDictation`, `requestRemoveCustomWords`, `requestDeleteMeetingTemplate`, `requestDeleteCleanupPrompt`, `requestRemoveDictationFormattingTemplate`, `requestRemoveDictationFormattingApp`, `requestDeleteChat`, `requestDeleteVoiceSample` and `requestDiscardFailedDictation`. Each keeps the real delete where it was and hands over a restore that puts the place back. `hidePendingDeletes` takes what waits out of the rows a read just published, and `forgetVanishedPendingDeletes` lets go of what another writer already removed.

`registerUndo` answers Command Z through the window's undo manager under the action name Delete.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/pending-delete.swift` | Shared | line 35: PendingDeletes holds the waiting deletes, the seconds and the undo |
| `native/sources/native-app/pending-delete.swift` | Shared | line 14: PendingDeleteKind names every kind that waits |
| `native/sources/native-app/pending-delete.swift` | Handler | line 185: PendingDeleteBar draws the notice with its Undo button |
| `native/sources/native-app/pending-delete-copy.swift` | Shared | PendingDeleteCopy message names what was deleted and how many |
| `native/sources/native-app/controller+pending-delete.swift` | Handler | line 36: requestDeleteMeeting asks for a meeting and keeps its place for the undo |
| `native/sources/native-app/controller+pending-delete.swift` | Handler | line 180: makePendingDeletes wires the batch to the window's undo manager |
| `native/sources/native-app/appearance-view.swift` | Handler | line 192: pendingDeletes.add lets a theme delete wait the same seconds |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/pending-delete-tests.swift` | Automated test | Checks every kind, the join of two deletes, the undo, the quit, the crash and the end of the wait |

### Related

- Origin: fork-added (undo-after-delete)
- [Do not share](features--meetings-library-meeting-detail.md#do-not-share) - The mark stays after a delete and its undo
- [Shared dialog](features--app-shell-menus-and-dialogs.md#shared-dialog) - The questions that ask before a final delete
