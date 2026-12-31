---
title: "Skilled Transcriber Settings and Finite Settings"
description: "The Finite Settings rules: definitions in settings-definitions.swift, TranscriberSettingControl, SettingsPresentationCatalog, voice restrictions, public discovery and mutation ownership."
trigger_phrases:
  - "skilled transcriber settings rules"
  - "Skilled Transcriber settings definition"
  - "TranscriberSettingControl"
  - "SettingsPresentationCatalog and voice restriction"
importance_tier: important
contextType: implementation
version: 1.0.0.0
---

# Skilled Transcriber Settings and Finite Settings

Open this when adding or changing a setting, a settings row, a model choice or a voice-accessible control.

---

## 1. OVERVIEW

### Purpose

Hold the Finite Settings contract: one canonical definition per persistent setting, one control renderer, one mutation path, explicit voice restrictions and bounded planner discovery.

### When to Use

- Adding a persistent toggle, menu, text menu, preset or choice row.
- Changing Settings rendering, availability, voice or CUA discovery.
- Touching `settings-definitions.swift`, `TranscriberSettingControl` or `SettingsPresentationCatalog`.

### Source

Distilled from `app/AGENTS.md` lines 229-283 before the app contract became a pointer.

---

## 2. DEFINITIONS AND RENDERING

- Settings rendering must use `AppState.settingsModelAvailability` and the surface-owned `SettingsPresentationCatalog`. Do not probe model files or executable paths from view bodies or presentation availability closures.
- Refresh disk-backed facts off the main actor at launch, model-file mutation completion and executable-path changes. On a return to the app, recheck only when the Settings page shows its Models section or a model folder moved since the last scan. `recheckSettingsModelAvailabilityOnReturn` in `app/native/sources/native-app/controller.swift` holds that gate. The Models and Settings panes ask for a fresh scan when they open.
- Keep live validation in the shared mutation executor. Publish controller config through `publishConfig()` so equal values do not invalidate the observation graph.
- Tour scrolling must be cancellable and scoped to the active target and destination pane. Do not enqueue animated scrolling from repeated appearance callbacks.
- Define persistent toggles and selection menus once in `settings-definitions.swift`. Use `toggle`, `menu`, `textMenu`, `presets` or `add` with stable option IDs, readback, availability checks and the existing controller setter.
- Every definition has one row in `SettingsCatalog` in TranscriberCore with its id, label, section, config key, choices, default and access. `transcriber-cli settings` reads that table. A key, a path or a choice that deletes is never `settable` there. `SettingsCatalogTests` fails when a row and its definition differ.
- Render them with `TranscriberSettingControl(controller:id:)` or the `settingsControl` helper in SettingsView. Settings surfaces share definitions through `transcriberSettingDefinitions`. Individual controls must not construct the full catalog on each render.
- Derive model choices from the model catalog or enum so new models are discovered automatically.
- Custom visual controls must use `setSettingFromUI` or `applySetting` for mutations. These share validation and save verification with voice commands.
- The sections stand in `SettingsSectionsList`. From a 1024 point window it is the side list with the search field at its top. Below that width it is one pop-up menu over the page. Never add a second section navigation.
- A group is `SettingsGroup`, named after the moment its settings apply. Its menus share one width from `SettingsLayout.menuWidth(names:)` or `menuWidth(definitions:ids:)`, 160 to 240 points. Text fields keep the 275 point column. A group draws as a flat form on the settings pages: `SettingsSectionHeading` in capitals and gray in the row name style over hairline rows, with a hairline under the group. The capitals come from the view. Copy, search and VoiceOver keep the normal words.
- A row that counts only while a switch or choice is on uses `SettingsRow` with `isIndented` and `dependsOn`. It stays in place while its switch is off and its caller disables it.
- In the flat form a plain row is 46 points with its hairline and a described row is 60 points. From three text lines on, the first control stands on the first line of its label. A disclosure row that opens something is one button over its full width with the shared hover plate.
- The form, its title row, the search results, the credential notice and About stand centred in the 784 point form column, hairlines 10 points in from its edges and text and controls 20 points in, on every pane and on Shortcuts. A heading keeps 32 points over it and 8 under it. Find is a quiet action like Ask and Actions, and the page header names its section.
- Permissions and the history clears stand in Privacy, calendars in Calendar and meeting notices in Notifications. A link to a settings heading names the heading as it stands in `SettingsSearchIndex`.
- Shortcut rows are two-line rows of `shortcuts-view.swift`, not `SettingsRow`. Only the four global shortcuts in `ShortcutAssignment.tableOrder` record, clear and add in their row. Every other row shows its keys and Fixed.
- The keys of a shortcut stand in right-aligned columns from `ShortcutsTableLogic.keyColumns(_:)`. `SettingsDivider` stands between the rows of a group and not after its last row.
- `ShortcutsFilter` holds All, Changed and Free. Changed compares with `defaultHotkey` and `defaultEnabled`, and a filter narrows together with the search.
- Reset all asks first from every place that offers it. `ShortcutsTableLogic.isResetAllDisabled(config:isPending:)` says when it rests.
- Freeform text, credentials, file pickers and transient view filters are separate interactions and must not be exposed as arbitrary config writes.

### Settings that delete

- Every delete waits eight seconds under one notice with one undo. `PendingDeletes` in `app/native/sources/native-app/pending-delete.swift` holds the wait (`PendingDeletes.seconds` is 8), a second delete within the seconds joins the first, and the files move only when the wait ends. The notice of `pending-delete-copy.swift` names what was deleted and offers Undo, and Command Z answers through the window undo history under the action name Delete. A new delete path joins this wait instead of removing files at once.
- A setting that deletes content gets no settings definition. Its row writes through a controller method that only its dialog calls, so no voice command, command line path or synced value can store the choice. Its confirm button carries no shortcut and Cancel answers Return.
- A deletion that cannot be undone plans once and applies that plan. The plan names the guard that kept each file, and each file is planned again right before it goes. The removal stands in a journal first, so the next run records a file a quit left without its record.
- A choice that a background run reads at every step stands in a thread safe cell, such as `MeetingAudioCleanupChoiceStore`, that the main actor writes in the same step as the config. A narrower choice counts from the next file on. A wider one ends the run and gets a run of its own. `MeetingAudioCleanupRunCoordinator` lets one run go at a time.
- A key whose absence must never widen a deletion decodes to its safest value.
- Code that opens a meeting's recording takes a `MeetingAudioHold` from `meetingAudioHold(for:)` on the controller before the first read, or registers in `MeetingAudioCleanupBusyRegistry` when it runs off the main actor. `MeetingPlaybackModel.load(url:hold:)` keeps the hold as long as the file is loaded, also when its view is gone. Every new player passes one.

---

## 3. VOICE AND MANUAL-ONLY PROMPTS

- CUA automatically consumes every voice-eligible definition. Do not add a separate voice mapping or command parser.
- System or AI instruction prompt changes are manual-only, including cleanup prompt preset selection. Set `voiceRestriction` on the canonical definition for any prompt control.
- Voice catalogs exclude restricted definitions. The shared executor defaults to `.voice` and rejects restricted definitions even with forged snapshots.
- Only local app UI code supplies `.manualUI` through `controller.applySetting` and `controller.setSettingFromUI` (the Settings views, `TranscriberSettingControl`, shortcuts-view, models-view and the status bar cleanup menu). Never take the mutation source from model arguments.
- A refused prompt request must terminate with the manual-only result. It must not request voice approval or fall back to desktop clicking.
- A router's settings classification is not permission to mutate a setting.

---

## 4. DISCOVERY, PLANNER AND PREREQUISITES

- The planner initially receives only public setting IDs and labels. Detailed choices and current values are supplied by `inspect_transcriber_setting` only for the relevant setting.
- Dynamic settings with private names or IDs must declare a static `publicDiscovery` group, such as calendars. Do not restore the full catalog to every CUA prompt.
- `ask_user_question` keeps the current command alive and must revalidate choices after the answer.
- Permission callbacks are manual UI affordances. Voice mutations must pass their prerequisites before invoking the setter.
- `ComputerUseSettingsTests` checks discovery of previously unknown settings and prevents independent toggle or menu bindings from returning to settings surfaces.
- CUA execution timeout excludes model thinking. Settings routing has a separate 180-second cumulative planning deadline. Clarification answer waits are excluded.
- Timeout or cancellation must not fall through to desktop execution or apply a late reply.
- Per-choice voice prerequisites belong on the canonical definition and are rechecked at mutation time.
- `activation` declares compatible model-setting dependencies and opens the shared scope and model questions before writes. `voiceUnavailable` declares other hard prerequisites.
- Only the local activation workflow may use `.confirmedPreference`, after an explicit activation or save-for-later answer. Never derive the mutation source from model arguments.
- Manual model cards may configure inactive models. Voice must distinguish saved-for-later preferences from effective model activation and report partial writes accurately.

---

## 5. CALENDAR AND MEETINGS PANE CHECKS

Calendar event forms share the same validation for inline editing and popovers. Check provider refresh separately from Mac access in the Meetings pane.
