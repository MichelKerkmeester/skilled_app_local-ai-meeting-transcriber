---
title: "Skilled Transcriber app: Feature Catalog"
description: "The feature inventory of the forked Skilled Transcriber app, one entry per feature, each anchored to a file and line of the source tree."
last_updated: "2026-12-25"
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "Skilled Transcriber app feature catalog"
  - "Skilled Transcriber app features"
  - "fork features of the Skilled Transcriber app"
  - "feature catalog"
---

# Skilled Transcriber app: Feature Catalog

## Overview

Skilled Transcriber records meetings and dictation on a Mac and turns them into transcripts, notes and summaries with local or hosted models. A person uses it before, during and after a meeting or while dictating into any app, and an agent works with the same library through the command line.

| Category | Features | Details |
|---|---|---|
| [Dictation](#dictation) | 19 | [features--dictation-hotkeys.md](features--dictation-hotkeys.md), [features--dictation-live.md](features--dictation-live.md), [features--dictation-history.md](features--dictation-history.md) |
| [Transcription models](#transcription-models) | 22 | [features--transcription-models-models-page.md](features--transcription-models-models-page.md), [features--transcription-models-local-backends.md](features--transcription-models-local-backends.md), [features--transcription-models-mlx-backends.md](features--transcription-models-mlx-backends.md), [features--transcription-models-hosted-backends.md](features--transcription-models-hosted-backends.md), [features--transcription-models-live-captions.md](features--transcription-models-live-captions.md) |
| [Meeting recording](#meeting-recording) | 29 | [features--meeting-recording-recording-control.md](features--meeting-recording-recording-control.md), [features--meeting-recording-audio-capture.md](features--meeting-recording-audio-capture.md), [features--meeting-recording-live-recording.md](features--meeting-recording-live-recording.md), [features--meeting-recording-recording-files.md](features--meeting-recording-recording-files.md), [features--meeting-recording-speakers.md](features--meeting-recording-speakers.md), [features--meeting-recording-meeting-lifecycle.md](features--meeting-recording-meeting-lifecycle.md) |
| [Meeting detection](#meeting-detection) | 22 | [features--meeting-detection-detected-meetings.md](features--meeting-detection-detected-meetings.md), [features--meeting-detection-call-end.md](features--meeting-detection-call-end.md), [features--meeting-detection-calendar.md](features--meeting-detection-calendar.md), [features--meeting-detection-scheduled-meetings.md](features--meeting-detection-scheduled-meetings.md), [features--meeting-detection-meeting-now.md](features--meeting-detection-meeting-now.md) |
| [Meetings library](#meetings-library) | 38 | [features--meetings-library-meetings-list.md](features--meetings-library-meetings-list.md), [features--meetings-library-today.md](features--meetings-library-today.md), [features--meetings-library-calendar-page.md](features--meetings-library-calendar-page.md), [features--meetings-library-calendar-writing.md](features--meetings-library-calendar-writing.md), [features--meetings-library-folders.md](features--meetings-library-folders.md), [features--meetings-library-meeting-detail.md](features--meetings-library-meeting-detail.md), [features--meetings-library-notes.md](features--meetings-library-notes.md), [features--meetings-library-playback.md](features--meetings-library-playback.md), [features--meetings-library-people.md](features--meetings-library-people.md), [features--meetings-library-processing.md](features--meetings-library-processing.md), [features--meetings-library-speaker-names.md](features--meetings-library-speaker-names.md), [features--meetings-library-people-page.md](features--meetings-library-people-page.md) |
| [Summaries and templates](#summaries-and-templates) | 18 | [features--summaries-and-templates-summaries.md](features--summaries-and-templates-summaries.md), [features--summaries-and-templates-summary-backends.md](features--summaries-and-templates-summary-backends.md), [features--summaries-and-templates-templates.md](features--summaries-and-templates-templates.md) |
| [Meeting chat](#meeting-chat) | 11 | [features--meeting-chat-chat.md](features--meeting-chat-chat.md), [features--meeting-chat-answers.md](features--meeting-chat-answers.md) |
| [Dictionary](#dictionary) | 11 | [features--dictionary-word-matching.md](features--dictionary-word-matching.md), [features--dictionary-dictionary-screen.md](features--dictionary-dictionary-screen.md) |
| [Transcript cleanup](#transcript-cleanup) | 8 | [features--transcript-cleanup.md](features--transcript-cleanup.md) |
| [Search and insights](#search-and-insights) | 7 | [features--search-and-insights-search.md](features--search-and-insights-search.md), [features--search-and-insights-insights.md](features--search-and-insights-insights.md) |
| [Computer use](#computer-use) | 7 | [features--computer-use.md](features--computer-use.md) |
| [Export and hooks](#export-and-hooks) | 7 | [features--export-and-hooks.md](features--export-and-hooks.md) |
| [Command line](#command-line) | 40 | [features--command-line-history.md](features--command-line-history.md), [features--command-line-tools.md](features--command-line-tools.md), [features--command-line-meetings.md](features--command-line-meetings.md), [features--command-line-speakers.md](features--command-line-speakers.md), [features--command-line-speaker-suggestions.md](features--command-line-speaker-suggestions.md), [features--command-line-speaker-review.md](features--command-line-speaker-review.md), [features--command-line-dictionary-tools.md](features--command-line-dictionary-tools.md), [features--command-line-dictionary-words.md](features--command-line-dictionary-words.md) |
| [App shell](#app-shell) | 35 | [features--app-shell-menu-bar.md](features--app-shell-menu-bar.md), [features--app-shell-sidebar.md](features--app-shell-sidebar.md), [features--app-shell-settings.md](features--app-shell-settings.md), [features--app-shell-preferences.md](features--app-shell-preferences.md), [features--app-shell-onboarding.md](features--app-shell-onboarding.md), [features--app-shell-appearance.md](features--app-shell-appearance.md), [features--app-shell-integrations.md](features--app-shell-integrations.md), [features--app-shell-about.md](features--app-shell-about.md), [features--app-shell-menus-and-dialogs.md](features--app-shell-menus-and-dialogs.md) |

---

## Dictation

| Feature | What it does |
|---|---|
| [Dictation hotkey](features--dictation-hotkeys.md#dictation-hotkey) | Starts and stops dictation from any app with a system-wide keyboard shortcut that uses the recording mode saved in Settings. |
| [Hold to talk](features--dictation-hotkeys.md#hold-to-talk) | Records while you hold the dictation shortcut and stops the take when you release the key. |
| [Press to toggle](features--dictation-hotkeys.md#press-to-toggle) | Starts dictation on one press of a key combination and stops it on the next press. |
| [Double-tap dictation](features--dictation-hotkeys.md#double-tap-dictation) | Two quick taps of the dictation key start a hands-free session and a later press stops it. |
| [Live streaming dictation](features--dictation-live.md#live-streaming-dictation) | Shows the transcript at the cursor while you speak, chunk by chunk, with a local streaming model. |
| [Watch text appear](features--dictation-live.md#watch-text-appear) | Writes committed text into the focused app while you speak, before the final transcript replaces it. |
| [Insert dictated text](features--dictation-hotkeys.md#insert-dictated-text) | Pastes the finished transcript into the frontmost app at the cursor and restores the previous clipboard contents. |
| [Custom paste shortcut](features--dictation-hotkeys.md#custom-paste-shortcut) | Lets you record a custom keyboard chord that Skilled Transcriber sends when it pastes text. |
| [Floating recording indicator](features--dictation-live.md#floating-recording-indicator) | Shows the dictation state on a small floating panel and offers stop and cancel controls while recording. |
| [Notch recording indicator](features--dictation-live.md#notch-recording-indicator) | Shows dictation and meeting activity around the camera notch and reports outcomes beside it. |
| [Recording indicator style](features--dictation-live.md#recording-indicator-style) | Chooses between the classic floating pill, the minimal style and the notch surface. |
| [Pause media during dictation](features--dictation-live.md#pause-media-during-dictation) | Pauses media that is already playing on the speakers when a dictation starts and resumes it when the dictation ends. |
| [Mute system audio while dictating](features--dictation-live.md#mute-system-audio-while-dictating) | Quiets the default output device for the length of a dictation and puts the previous values back afterwards. |
| [App context for dictation](features--dictation-live.md#app-context-for-dictation) | Reads the frontmost app, the text before the cursor and the selected text for the cleanup prompt. |
| [Dictations history](features--dictation-history.md#dictations-history) | Read, copy, play, improve or delete a saved dictation in a day-grouped feed with search and filters. |
| [Failed dictation recovery](features--dictation-history.md#failed-dictation-recovery) | Retry a failed recording on this Mac with a local model, discard it or open its audio in Finder. |
| [Hosted dictation fallback](features--dictation-history.md#hosted-dictation-fallback) | Transcribes the saved recording with a local model when a hosted dictation provider fails. |
| [Voice notes](features--dictation-history.md#voice-notes) | Records a voice note and saves its transcript in the history rather than pasting it into the front app. |
| [Microphone selection](features--dictation-live.md#microphone-selection) | Chooses the input device that dictation records from, or lets the app follow the system input. |

---

## Transcription models

| Feature | What it does |
|---|---|
| [Models page](features--transcription-models-models-page.md#models-page) | Choose the model for meetings, dictation, summaries and live captions, install models and compare two on a saved recording. |
| [Model downloads](features--transcription-models-models-page.md#model-downloads) | Downloads a model's files with live progress, pause and resume and validates each file. |
| [MedASR license terms](features--transcription-models-local-backends.md#medasr-license-terms) | Collects your acceptance of Google's MedASR terms in a scrollable alert and records it in a versioned local file. |
| [Parakeet speech backend](features--transcription-models-local-backends.md#parakeet-speech-backend) | Loads a FluidAudio Core ML model and decodes dictation, live caption windows and meeting audio on the Mac. |
| [Phonon-2.5 backend](features--transcription-models-local-backends.md#phonon-25-backend) | Transcribes dictation and meeting audio in 25 languages on the Mac with a FluidAudio Core ML model. |
| [Whisper speech backend](features--transcription-models-local-backends.md#whisper-speech-backend) | Loads a WhisperKit Core ML model and returns text with optional segment and word timings for dictation, live captions and meetings. |
| [Qwen3 ASR backend](features--transcription-models-local-backends.md#qwen3-asr-backend) | Loads a Core ML model and transcribes audio with automatic detection or a pinned language. |
| [Granite Speech backend](features--transcription-models-mlx-backends.md#granite-speech-backend) | Loads IBM's Granite Speech 4.1 through MLX and transcribes audio on the GPU. |
| [Voxtral backend](features--transcription-models-mlx-backends.md#voxtral-backend) | Loads Mistral's Voxtral Mini through MLX and transcribes audio on the GPU with automatic language detection. |
| [Bodhan speech backend](features--transcription-models-hosted-backends.md#bodhan-speech-backend) | Transcribes Indian-language speech with the Bodhan Core and Flex models, with a precision, language and output script choice. |
| [Nemotron streaming backend](features--transcription-models-live-captions.md#nemotron-streaming-backend) | Turns speech into live text while dictation or a meeting runs. |
| [Parakeet Live live caption model](features--transcription-models-live-captions.md#parakeet-live-live-caption-model) | The default live caption backend, writing fast English captions during meetings. |
| [Preview of the final model live caption backend](features--transcription-models-live-captions.md#preview-of-the-final-model-live-caption-backend) | Writes live text from the final transcript model while a meeting runs. |
| [Cohere Transcribe backend](features--transcription-models-hosted-backends.md#cohere-transcribe-backend) | Transcribes dictation with a selected language and returns the text when processing finishes. |
| [SenseVoice backend](features--transcription-models-local-backends.md#sensevoice-backend) | Transcribes audio locally with the SenseVoice Small model. |
| [MedASR backend](features--transcription-models-local-backends.md#medasr-backend) | Transcribes English medical dictation locally after the user accepts the model terms. |
| [Apple Speech backend](features--transcription-models-local-backends.md#apple-speech-backend) | Transcribes audio with the system speech analyzer and the language assets that the operating system manages. |
| [Gemma audio backend](features--transcription-models-mlx-backends.md#gemma-audio-backend) | Transcribes a dictation recording on this Mac with the native MLX engine for the selected Gemma 4 model. |
| [OpenAI dictation backend](features--transcription-models-hosted-backends.md#openai-dictation-backend) | Streams microphone audio to OpenAI over a WebSocket and uses the returned transcript as the dictation result. |
| [Mistral transcription](features--transcription-models-hosted-backends.md#mistral-transcription) | With a Mistral key, dictation, live meeting text and finished transcripts use the Voxtral 3.1 models after one confirmation that audio leaves this Mac. |
| [Whisper language](features--transcription-models-local-backends.md#whisper-language) | Pins the spoken language that a Whisper model decodes, or lets WhisperKit detect it. |
| [Bodhan language](features--transcription-models-hosted-backends.md#bodhan-language) | Tells a Bodhan model which Indian language to expect, or lets the model detect it. |

---

## Meeting recording

| Feature | What it does |
|---|---|
| [Start and stop a meeting recording](features--meeting-recording-recording-control.md#start-and-stop-a-meeting-recording) | Start a meeting recording from the menu bar or a hotkey and stop it when the meeting ends. |
| [Meeting microphone capture](features--meeting-recording-audio-capture.md#meeting-microphone-capture) | Records the meeting microphone on its own capture graph and follows the input route while the meeting runs. |
| [System audio capture](features--meeting-recording-audio-capture.md#system-audio-capture) | Captures the audio that other apps play and adds it to the meeting as the system audio track. |
| [Core Audio tap capture](features--meeting-recording-audio-capture.md#core-audio-tap-capture) | Records the system audio mix from a private aggregate device during a meeting, and rebuilds the tap when capture is lost. |
| [Live transcript](features--meeting-recording-live-recording.md#live-transcript) | Shows the captions of a recording meeting while it runs, with committed lines and the tails still streaming. |
| [Model choice per meeting](features--meeting-recording-live-recording.md#model-choice-per-meeting) | One control picks the live and final transcription model of a meeting, before, during and after it or as the default. |
| [Transcript beside the indicator](features--meeting-recording-live-recording.md#transcript-beside-the-indicator) | Shows a compact live transcript panel when you hover the recording indicator during a meeting. |
| [Pause and resume a recording](features--meeting-recording-recording-control.md#pause-and-resume-a-recording) | Hold a recording without ending the meeting and resume it with the same control. |
| [Hide the recording window](features--meeting-recording-recording-control.md#hide-the-recording-window) | Hide the floating recording window as a small dot during a meeting. |
| [Live meeting or In person](features--meeting-recording-live-recording.md#live-meeting-or-in-person) | Picks whether a meeting records as Live meeting with call audio or In person with the mic alone, before or during it. |
| [Screen recording of a meeting](features--meeting-recording-recording-files.md#screen-recording-of-a-meeting) | Records the meeting screen into a video file and writes the meeting audio into the same file. |
| [Choose the screen to record](features--meeting-recording-recording-files.md#choose-the-screen-to-record) | Lets you pick the window or display to record before a meeting screen recording starts. |
| [Echo cancellation](features--meeting-recording-audio-capture.md#echo-cancellation) | Cleans speaker playback out of the microphone track before transcription, using the system audio as the reference. |
| [Microphone bleed filter](features--meeting-recording-audio-capture.md#microphone-bleed-filter) | Drops microphone sentences that repeat the system audio in the same moment, and caps every transcript line at 600 characters and 90 seconds. |
| [Speaker labels](features--meeting-recording-speakers.md#speaker-labels) | Puts a speaker label at the start of every transcript line so a reader can tell who spoke. |
| [Identify in-room speakers](features--meeting-recording-speakers.md#identify-in-room-speakers) | Diarizes the microphone track of a meeting recording so the transcript can name each person in the room. |
| [Speaker labeling failure signal](features--meeting-recording-speakers.md#speaker-labeling-failure-signal) | Writes the reason of a failed system audio speaker labeling to stderr and to a log file in the support folder. |
| [Keep meeting audio](features--meeting-recording-recording-files.md#keep-meeting-audio) | Decides whether the audio of a meeting is dropped, kept without a question or kept after an answer. |
| [Import an audio file](features--meeting-recording-meeting-lifecycle.md#import-an-audio-file) | Turns an audio file into a meeting with a transcript, notes and a saved recording. |
| [Chunk cut waits for the speech end](features--meeting-recording-audio-capture.md#chunk-cut-waits-for-the-speech-end) | Waits for the end of speech before a forced chunk cut rotates, up to the hard limit extension, then cuts anyway. |
| [Quick note meeting](features--meeting-recording-meeting-lifecycle.md#quick-note-meeting) | Starts a meeting recording at once, with no calendar event and no detected meeting. |
| [Follow-up meeting](features--meeting-recording-meeting-lifecycle.md#follow-up-meeting) | Starts a new meeting linked to a completed one and carries the earlier notes into its summary. |
| [Resume a finished meeting](features--meeting-recording-meeting-lifecycle.md#resume-a-finished-meeting) | Reopens a completed meeting for more recording and appends the new transcript to the earlier one. |
| [Discard a recording](features--meeting-recording-recording-control.md#discard-a-recording) | Stop and discard ends a live meeting recording and processes nothing. |
| [Recording file format](features--meeting-recording-recording-files.md#recording-file-format) | Chooses the file format of a saved meeting recording, WAV by default with the microphone and the system audio on separate channels. |
| [Microphone recovery](features--meeting-recording-audio-capture.md#microphone-recovery) | Opens a recovery episode when the microphone track stops delivering samples, warns on the meeting page and retries capture. |
| [Voice memory](features--meeting-recording-speakers.md#voice-memory) | Stores one voice sample per speaker of a finished meeting in local tables so those voices can be recognized later. |
| [Automatic speaker naming](features--meeting-recording-speakers.md#automatic-speaker-naming) | Names a speaker label after the person whose confirmed voice the label matches, for a finished meeting or an imported audio file. |
| [Live speaker names](features--meeting-recording-live-recording.md#live-speaker-names) | Shows a provisional person name on a remote line of the live transcript while the meeting records. |

---

## Meeting detection

| Feature | What it does |
|---|---|
| [Meeting detection](features--meeting-detection-detected-meetings.md#meeting-detection) | Combines microphone, camera, app, browser and audio signals to decide that a meeting is taking place. |
| [Browser call detection](features--meeting-detection-detected-meetings.md#browser-call-detection) | Reads the page URL of a browser window or tab and reports a call that runs there. |
| [Camera activity detection](features--meeting-detection-detected-meetings.md#camera-activity-detection) | Listens to the system camera devices and reports when any of them is running. |
| [Microphone activity detection](features--meeting-detection-detected-meetings.md#microphone-activity-detection) | Watches the default input device and reports when the microphone is running. |
| [App audio attribution](features--meeting-detection-detected-meetings.md#app-audio-attribution) | Asks CoreAudio which processes are running audio input and maps each one to an app. |
| [Detected meeting prompt](features--meeting-detection-detected-meetings.md#detected-meeting-prompt) | Shows a small card that names the detected meeting and offers to start transcribing it. |
| [Detected meeting notifications](features--meeting-detection-detected-meetings.md#detected-meeting-notifications) | A Settings switch turns the detected meeting card on or off. |
| [Mute detection for an app](features--meeting-detection-detected-meetings.md#mute-detection-for-an-app) | Skips meeting detection for calls from apps a person marks as muted. |
| [Auto-record detected meetings](features--meeting-detection-detected-meetings.md#auto-record-detected-meetings) | Starts recording at once when a detected meeting's platform is in the auto-record list. |
| [Stop recording automatically](features--meeting-detection-call-end.md#stop-recording-automatically) | Stops a meeting recording when the call ends, at once with Undo or after a countdown, and shows a quiet notice when the end is only likely. |
| [Call-end detection](features--meeting-detection-call-end.md#call-end-detection) | Reads each call source's own end signals and applies the stop path its class earns, from a stop at once with Undo to a quiet notice. |
| [Calendar monitoring](features--meeting-detection-calendar.md#calendar-monitoring) | Reads events and attendees from the macOS calendars for meeting detection and the upcoming meetings list. |
| [Calendar access](features--meeting-detection-calendar.md#calendar-access) | Asks for full macOS Calendar access and shows in Settings and onboarding whether that access is allowed. |
| [Include or hide calendars](features--meeting-detection-calendar.md#include-or-hide-calendars) | Lets you include or hide each calendar, and hidden calendars stay out of the meeting lists. |
| [Upcoming meetings window](features--meeting-detection-scheduled-meetings.md#upcoming-meetings-window) | Chooses how far ahead the menu bar and reminders look for coming meetings. |
| [Scheduled meeting reminders](features--meeting-detection-scheduled-meetings.md#scheduled-meeting-reminders) | Shows a panel for a calendar meeting with a join link when it starts or a chosen lead time before. |
| [Calendar auto-record](features--meeting-detection-scheduled-meetings.md#calendar-auto-record) | Records a calendar meeting with a join link when it begins and asks first when a call may already run. |
| [Default join action](features--meeting-detection-scheduled-meetings.md#default-join-action) | Chooses which of the three meeting actions is armed on the meeting panel's primary button and on the Today band. |
| [Upcoming meetings in the menu bar](features--meeting-detection-scheduled-meetings.md#upcoming-meetings-in-the-menu-bar) | Lists the coming calendar meetings in groups in the menu bar menu, with the time of each event and a submenu to record or hide it. |
| [Google Calendar account](features--meeting-detection-calendar.md#google-calendar-account) | Signs Google and Microsoft calendar accounts in with OAuth, keeps their tokens in the credential vault and lists their events. |
| [Meetings with a link only](features--meeting-detection-calendar.md#meetings-with-a-link-only) | Hides calendar events without a join link from the meeting surfaces while the cached event list keeps them. |
| [Meeting now overlay](features--meeting-detection-meeting-now.md#meeting-now-overlay) | Shows a full-screen card on every display when a calendar meeting is about to start, with the countdown and the join or transcribe actions. |

---

## Meetings library

| Feature | What it does |
|---|---|
| [Meetings screen](features--meetings-library-meetings-list.md#meetings-screen) | One page lists every folder and its meetings in a tree, with search, filters, a week strip and a side panel that opens on a click. |
| [Today overview](features--meetings-library-today.md#today-overview) | The week timeline and Today band at the top of the Meetings page show the days with meetings and the meetings of today, with panels to join coming meetings. |
| [Calendar day](features--meetings-library-calendar-page.md#calendar-day) | Shows your meetings and calendar events in a day, week or month grid, with a calendar column, an all-day strip and a details panel. |
| [Calendar event writing](features--meetings-library-calendar-writing.md#calendar-event-writing) | Create, edit, copy, move and delete calendar events from the Calendar page. |
| [Calendar commit gate](features--meetings-library-calendar-writing.md#calendar-commit-gate) | Routes every calendar write through one gate, asks about mail only when guests are involved and takes the last write back with Command Z. |
| [Calendar column](features--meetings-library-calendar-page.md#calendar-column) | Searches the shown events, picks a day in the small month and hides or shows each calendar on this page only. |
| [Calendar invitation answer](features--meetings-library-calendar-page.md#calendar-invitation-answer) | Lets you answer an invitation Yes, Maybe or No from the panel or the row menu, with a question about mail before each answer. |
| [Hide past days](features--meetings-library-meetings-list.md#hide-past-days) | Hide the days before today from the week strip on the Meetings and Folders pages so the days that count keep their width. |
| [Meetings list keyboard and actions](features--meetings-library-meetings-list.md#meetings-list-keyboard-and-actions) | Drive the meetings list from the keyboard, with an action bar that names the primary action and Command-K for every action. |
| [Meetings activity feed](features--meetings-library-today.md#meetings-activity-feed) | The activity scope of the Meetings page lists meetings and dictations in one day-grouped keyboard list with search, filters and a gray line of figures. |
| [Meeting folders](features--meetings-library-folders.md#meeting-folders) | Lets you group meetings into named folders in a tree and create, rename, move and delete the folders. |
| [Do not share](features--meetings-library-meeting-detail.md#do-not-share) | Marks a meeting so every export refuses or asks and every AI that reads it gets the rule before its text. |
| [Import files as meetings](features--meetings-library-folders.md#import-files-as-meetings) | Turns markdown, text, VTT and SRT files or a folder into a preview of meetings and stores the accepted items in the Imported folder. |
| [Folder browser](features--meetings-library-folders.md#folder-browser) | Shows every folder in one tree list on the Meetings page, with a folder scope, a side panel and a hover person card. |
| [Meeting list filters](features--meetings-library-meetings-list.md#meeting-list-filters) | Filter the meetings list by sort key and order, date range, scope, source and Privacy. |
| [Meeting detail view](features--meetings-library-meeting-detail.md#meeting-detail-view) | Shows one meeting page with its path bar, tabs, notes editor, outline, details rail and action bar. |
| [Meeting notes editing](features--meetings-library-notes.md#meeting-notes-editing) | Edit a meeting's notes in an always-editable block editor that renders Markdown as styled text and saves each change. |
| [Rich text notes editor](features--meetings-library-notes.md#rich-text-notes-editor) | Format notes with a floating bar, block handles, divider blocks and Markdown commands in an always-editable editor. |
| [Meeting transcript view](features--meetings-library-playback.md#meeting-transcript-view) | Shows a meeting's transcript as speaker turns with a find bar, following playback and transcript editing. |
| [Meeting participants](features--meetings-library-people.md#meeting-participants) | Lists the people attached to a meeting and lets you add, remove and find them. |
| [Save a participant as a contact](features--meetings-library-people.md#save-a-participant-as-a-contact) | Writes a new person to Apple Contacts from the participants menu and attaches that person to the meeting. |
| [Recording player](features--meetings-library-playback.md#recording-player) | Plays the saved audio of a meeting with a waveform you can drag, a speed menu and a skip silence choice. |
| [Re-transcribe a recording](features--meetings-library-processing.md#re-transcribe-a-recording) | Runs the chosen model over the saved recording of a finished meeting again and replaces its transcript and notes. |
| [Automatic full pass after a meeting](features--meetings-library-processing.md#automatic-full-pass-after-a-meeting) | Transcribes the saved recording in full after a meeting ends and replaces the live transcript, unless you edited it. |
| [Split a stored long recording](features--meetings-library-processing.md#split-a-stored-long-recording) | Splits one stored long recording into separate meetings at clock cuts or long silences, dry run first, with one backup. |
| [Rename a meeting](features--meetings-library-meeting-detail.md#rename-a-meeting) | Lets you type a new meeting title in the header field and save it to the meeting. |
| [People directory](features--meetings-library-people.md#people-directory) | Lists the people of the meetings on the Meetings screen and opens the meetings each person attended. |
| [Related meetings](features--meetings-library-meeting-detail.md#related-meetings) | Lists the meetings that share a person first and then the rest of the open meeting's folder, five rows to a page. |
| [Meeting video playback](features--meetings-library-playback.md#meeting-video-playback) | Plays the screen recordings captured for a meeting and offers the controls that start, pause or stop a capture. |
| [Name a speaker](features--meetings-library-speaker-names.md#name-a-speaker) | Click the avatar or name in a transcript row to name the person who spoke, for a whole speaker or just one line |
| [Speaker name suggestions](features--meetings-library-speaker-names.md#speaker-name-suggestions) | A name the voice matcher is not sure enough to apply waits as a chip above the transcript until you accept or reject it |
| [Speaker names in exports, summaries and chat](features--meetings-library-speaker-names.md#speaker-names-in-exports-summaries-and-chat) | Shows the applied speaker name in place of its label in the view, exports, summary, chat and command line |
| [Speaker names after a re-transcription](features--meetings-library-speaker-names.md#speaker-names-after-a-re-transcription) | Re-transcribing renumbers the speakers, so names are matched to voices again and unplaced people are listed |
| [Review older meetings for speaker names](features--meetings-library-speaker-names.md#review-older-meetings-for-speaker-names) | Listens again to meetings that kept their recording and proposes speaker names for you to accept or reject |
| [People page](features--meetings-library-people-page.md#people-page) | Lists the voices this Mac remembers with a contact bar over 30 days per person and opens one person in a panel with card, details, timeline and voice. |
| [Voice samples of a person](features--meetings-library-people.md#voice-samples-of-a-person) | Plays the newest stored voice sample of a person from the People table and deletes samples one by one. |
| [Forget stored voices](features--meetings-library-people.md#forget-stored-voices) | Forgets the voice of one person or every stored voice on this Mac from the People screen. |
| [Voice match calibration](features--meetings-library-people.md#voice-match-calibration) | Replays each automatic naming threshold over the confirmed voice samples and shows how often it named them right, wrong or not at all. |

---

## Summaries and templates

| Feature | What it does |
|---|---|
| [Meeting notes by a model](features--summaries-and-templates-summaries.md#meeting-notes-by-a-model) | Writes markdown notes from the transcript with the model chosen in Settings when a meeting recording stops. |
| [Meeting summary provider](features--summaries-and-templates-summary-backends.md#meeting-summary-provider) | Chooses which service writes meeting notes and which model answers in meeting chat. |
| [Sign in with ChatGPT](features--summaries-and-templates-summary-backends.md#sign-in-with-chatgpt) | Signs in to a ChatGPT account from Settings and makes ChatGPT the summary backend. |
| [Custom LLM endpoint](features--summaries-and-templates-summary-backends.md#custom-llm-endpoint) | Sends meeting notes to an OpenAI-compatible or Anthropic Messages endpoint that the user runs. |
| [Ollama and LM Studio servers](features--summaries-and-templates-summary-backends.md#ollama-and-lm-studio-servers) | Sends meeting notes to an Ollama or LM Studio model server that the user runs. |
| [Summary thinking level](features--summaries-and-templates-summaries.md#summary-thinking-level) | Sets how much reasoning effort ChatGPT and OpenAI get for meeting summaries and meeting chat. |
| [Summary retries](features--summaries-and-templates-summaries.md#summary-retries) | Sets how often a failed meeting summary is run again before the error is reported. |
| [Summary output language](features--summaries-and-templates-summaries.md#summary-output-language) | Adds one sentence to the template prompt so the model writes the notes in the chosen language. |
| [Transcript length guard](features--summaries-and-templates-summaries.md#transcript-length-guard) | Keeps a long transcript inside a character limit and states how many characters were left out. |
| [Summary output limit](features--summaries-and-templates-summaries.md#summary-output-limit) | Caps the tokens a summary model may write for one meeting, with no added limit as the default. |
| [Meeting note templates](features--summaries-and-templates-templates.md#meeting-note-templates) | Pick a note template for a meeting so the summary model follows its sections and optional placeholder skeleton. |
| [Templates manager](features--summaries-and-templates-templates.md#templates-manager) | Manage custom templates and read-only starters on the Templates page: create, duplicate, edit, delete, reorder, set default, export and import. |
| [Export and import templates](features--summaries-and-templates-summaries.md#export-and-import-templates) | Exports custom meeting templates to a versioned JSON file and imports them back into the Templates page. |
| [Re-summarize a meeting](features--summaries-and-templates-summaries.md#re-summarize-a-meeting) | Sends a saved meeting through the summary backend again and replaces its generated notes. |
| [Claude Code summaries](features--summaries-and-templates-summary-backends.md#claude-code-summaries) | Runs the installed Claude Code command line on this Mac to write meeting notes from the transcript. |
| [Anthropic API summaries](features--summaries-and-templates-summary-backends.md#anthropic-api-summaries) | Sends the meeting transcript to the Anthropic Messages API and saves the returned notes. |
| [OpenAI API summaries](features--summaries-and-templates-summary-backends.md#openai-api-summaries) | Sends the meeting transcript to the OpenAI Responses API and saves the returned notes. |
| [On-device summary model](features--summaries-and-templates-summary-backends.md#on-device-summary-model) | Writes meeting notes with a downloaded Gemma 4 model that runs on this Mac. |

---

## Meeting chat

| Feature | What it does |
|---|---|
| [Chat about meetings](features--meeting-chat-chat.md#chat-about-meetings) | Lets you ask questions about saved meetings from the Chat page in the main window, the separate chat window and the floating Ask panel. |
| [Chat scope](features--meeting-chat-chat.md#chat-scope) | Chooses which saved meetings and dates a chat conversation may search. |
| [Chat citations](features--meeting-chat-answers.md#chat-citations) | Shows the meeting passage behind every numbered marker in a chat answer and opens the meeting at the cited passage. |
| [Chat attachments](features--meeting-chat-answers.md#chat-attachments) | Lets you attach images, PDFs, Markdown and text files to a chat question while the original files stay on disk. |
| [Chat model choice](features--meeting-chat-answers.md#chat-model-choice) | Chooses the model, thinking, creativity and instructions for one chat through a searchable picker and a settings panel. |
| [Chat quick actions](features--meeting-chat-chat.md#chat-quick-actions) | Offers the composer prepared questions for next steps, decisions, a follow-up email and a weekly recap. |
| [Chat library and document tools](features--meeting-chat-answers.md#chat-library-and-document-tools) | Lets the assistant search saved history and read attached documents through tools while it answers. |
| [Export a chat answer](features--meeting-chat-answers.md#export-a-chat-answer) | Copies a finished chat answer or saves it as Markdown or PDF with its numbered sources. |
| [Chat passage retrieval](features--meeting-chat-answers.md#chat-passage-retrieval) | Selects the meeting passages a chat answer is built on and sends them to the model as evidence. |
| [Chat sessions](features--meeting-chat-chat.md#chat-sessions) | Keeps each chat conversation as a session you can reopen, rename or delete. |
| [Chat skills](features--meeting-chat-answers.md#chat-skills) | Opens a searchable menu of chat skills grouped by source, and Manage skills shows, hides, reorders, previews, duplicates, edits and deletes them. |

---

## Dictionary

| Feature | What it does |
|---|---|
| [Dictionary in meeting transcripts](features--dictionary-word-matching.md#dictionary-in-meeting-transcripts) | Spells your saved words the same way in meeting transcripts, imported recordings and live captions. |
| [Vocabulary prompt for meeting models](features--dictionary-word-matching.md#vocabulary-prompt-for-meeting-models) | Feeds saved dictionary terms to the Whisper model as prompt tokens when it transcribes meeting audio. |
| [Dictionary screen](features--dictionary-dictionary-screen.md#dictionary-screen) | Lists saved words one row each with category, heard forms, tags and correction counts, with a pane to add, edit, tag and delete them. |
| [Custom word matching](features--dictionary-word-matching.md#custom-word-matching) | Replaces near-miss transcribed words with the saved spelling once the match score reaches the entry threshold. |
| [Matching threshold](features--dictionary-word-matching.md#matching-threshold) | Decides how similar a transcribed word must be to a saved word before the dictionary replaces it. |
| [Word replacements](features--dictionary-word-matching.md#word-replacements) | Stores the match word and its replacement text in each dictionary entry. |
| [Import and export the dictionary](features--dictionary-dictionary-screen.md#import-and-export-the-dictionary) | Saves the word list to a portable JSON file and loads one back while an import reports what it added, updated, skipped and adjusted. |
| [Word suggestions from corrections](features--dictionary-word-matching.md#word-suggestions-from-corrections) | Notices a correction you make in the focused app text after a dictation and offers to add it to the dictionary. |
| [Dictionary search, sort and filters](features--dictionary-dictionary-screen.md#dictionary-search-sort-and-filters) | Narrows the word list with search text, a category chip and the Show, Tag and Threshold filters, then sorts it by a heading or the Sort page. |
| [Dictionary tags](features--dictionary-dictionary-screen.md#dictionary-tags) | Tags group dictionary words, stand beside each heard form in the pane and filter the word list. |
| [Dictionary bulk actions](features--dictionary-dictionary-screen.md#dictionary-bulk-actions) | Marks many words with Command-click or Shift-click and adds a tag, sets the match or deletes them in one step. |

---

## Transcript cleanup

| Feature | What it does |
|---|---|
| [AI transcript cleanup](features--transcript-cleanup.md#ai-transcript-cleanup) | Sends a dictated transcript to a language model and inserts the cleaned reply in place of the raw words. |
| [Filler word removal](features--transcript-cleanup.md#filler-word-removal) | Drops spoken fillers such as uh and um from dictation text and from meeting transcripts. |
| [Cleanup prompts manager](features--transcript-cleanup.md#cleanup-prompts-manager) | Lets you save cleanup instructions as named presets and pick the active one. |
| [Cleanup model source](features--transcript-cleanup.md#cleanup-model-source) | Reads the newest on-device cleanup model builds from a signed catalog and keeps the last verified release set when verification fails. |
| [On-device cleanup model](features--transcript-cleanup.md#on-device-cleanup-model) | Checks a pinned set of model files by size and SHA-256 before the app loads the weights. |
| [Cleanup thinking level](features--transcript-cleanup.md#cleanup-thinking-level) | Sets how much reasoning the hosted cleanup model spends before it returns the cleaned text. |
| [Per-app dictation formatting](features--transcript-cleanup.md#per-app-dictation-formatting) | Applies the capitalization and final period of the saved rule for the app that receives the dictated text. |
| [Formatting by app settings](features--transcript-cleanup.md#formatting-by-app-settings) | Adds an app, picks a template and sets capitalization and the final period for that app. |

---

## Search and insights

| Feature | What it does |
|---|---|
| [Global search panel](features--search-and-insights-search.md#global-search-panel) | Searches dictations, meetings, commands and chats from one panel that floats over the dashboard. |
| [Search results view](features--search-and-insights-search.md#search-results-view) | An unreachable two-tab list of dictation and meeting matches that no code in the app opens anymore. |
| [Insights](features--search-and-insights-insights.md#insights) | Shows your dictation and meeting totals, activity charts, streaks and rankings for a chosen period, with cards you can arrange, hide and restore. |
| [Share insights](features--search-and-insights-insights.md#share-insights) | Saves the Insights figures as a local PNG image of totals, streaks and anonymous breakdowns and copies the same picture to the clipboard. |
| [Word analytics](features--search-and-insights-search.md#word-analytics) | Keeps the dictated word total and its Insights breakdown on this Mac and sends no network analytics. |
| [Insights word analysis](features--search-and-insights-search.md#insights-word-analysis) | Counts how often each word appears in dictations and meeting transcripts, minus stop words for the detected language. |
| [Achievements](features--search-and-insights-insights.md#achievements) | Turns library milestones into tiered badges on eight tracks and celebrates one newly reached tier in a card. |

---

## Computer use

| Feature | What it does |
|---|---|
| [Computer use agent](features--computer-use.md#computer-use-agent) | Observes the active screen and runs one tool action at a time until a spoken task is done or stopped. |
| [Computer use actions](features--computer-use.md#computer-use-actions) | Screen reads, clicks, typing, key presses, scrolling, dragging and browser calls that Skilled Transcriber can run on the Mac. |
| [Cursor overlay](features--computer-use.md#cursor-overlay) | Holds the shared marker for a computer use action and lets the floating indicator decide when to show it. |
| [Questions during a run](features--computer-use.md#questions-during-a-run) | Asks the user to pick or type a missing choice before the spoken command continues. |
| [Computer use settings](features--computer-use.md#computer-use-settings) | Chooses the planner, the Planner provider row and model, the thinking effort and the execution timeout. |
| [On-device planner](features--computer-use.md#on-device-planner) | Chooses each computer use step with a local Gemma model instead of a hosted model. |
| [Browser automation](features--computer-use.md#browser-automation) | Lists and drives Google Chrome tabs for a computer use run through AppleScript. |

---

## Export and hooks

| Feature | What it does |
|---|---|
| [Export a meeting](features--export-and-hooks.md#export-a-meeting) | Writes a meeting's notes, transcript or full record to a Markdown or PDF file. |
| [Automatic Markdown export](features--export-and-hooks.md#automatic-markdown-export) | Writes each finished meeting to a folder you choose, as Markdown, PDF or both. |
| [Post-meeting hook](features--export-and-hooks.md#post-meeting-hook) | Runs an executable you choose after each completed meeting and records the run in a log. |
| [Import from Granola](features--export-and-hooks.md#import-from-granola) | Reads a Granola CSV or ZIP export and adds each document as a meeting with its summary, notes and transcript. |
| [iCloud sync](features--export-and-hooks.md#icloud-sync) | Shows the private text sync state in Settings, and this local-only build has no iCloud container so sync stays off. |
| [Sync with iPhone or iPad](features--export-and-hooks.md#sync-with-iphone-or-ipad) | Shows a QR code and a copyable link for iPhone or iPad, but this local-only build cannot pair a device. |
| [Record origin badge](features--export-and-hooks.md#record-origin-badge) | Marks a dictation or meeting that came from an iPhone, an iPad or a Granola import. |

---

## Command line

| Feature | What it does |
|---|---|
| [Show the command spec](features--command-line-history.md#show-the-command-spec) | Lists every transcriber-cli command with its usage line, summary and examples as JSON. |
| [Show resolved paths](features--command-line-history.md#show-resolved-paths) | Shows which support folder and database file transcriber-cli resolved, with the bundle and executable paths. |
| [Read model terms](features--command-line-tools.md#read-model-terms) | Prints the MedASR terms and prohibited use policy and records acceptance on this Mac only when the accept flag is passed. |
| [Transcribe an audio file](features--command-line-tools.md#transcribe-an-audio-file) | Transcribes a local audio file with a local model or Mistral on request and prints text, Markdown or JSON. |
| [List meetings](features--command-line-meetings.md#list-meetings) | Prints recent meetings with the id, title, start time, duration, word count, folder, status and applied template. |
| [Get a meeting](features--command-line-meetings.md#get-a-meeting) | Returns one stored meeting as JSON with the raw transcript, the formatted notes and the audio and recording paths. |
| [Search meetings](features--command-line-meetings.md#search-meetings) | Finds stored meetings that hold every word of a query and prints the id, title, start time and an excerpt. |
| [Update meeting notes](features--command-line-meetings.md#update-meeting-notes) | Replaces the stored notes of one meeting with text from standard input or a file and keeps stored colors on words that did not change. |
| [List people for speaker naming](features--command-line-speakers.md#list-people-for-speaker-naming) | Lists the people of the meeting library with their person id, display name and confirmed voice sample count. |
| [Show the speakers of a meeting](features--command-line-speakers.md#show-the-speakers-of-a-meeting) | Lists the speaker labels of one meeting with the applied name, the suggestions and their confidence, and the people ruled out. |
| [Name a speaker label](features--command-line-speakers.md#name-a-speaker-label) | Names a speaker label of one meeting that has no name yet, locks it and makes its voice teaching evidence. |
| [Rename a speaker label](features--command-line-speakers.md#rename-a-speaker-label) | Moves a speaker label that already holds a name to another person, with the same lock and teaching rules as a first name. |
| [Clear a speaker name](features--command-line-speaker-suggestions.md#clear-a-speaker-name) | Remove the name from a speaker label of one meeting, so the label reads Speaker N again and its voice print stops teaching. |
| [Accept a speaker suggestion](features--command-line-speaker-suggestions.md#accept-a-speaker-suggestion) | Turn a waiting name suggestion on one speaker label into a locked user name and keep the review batch of that suggestion. |
| [Reject a speaker suggestion](features--command-line-speaker-suggestions.md#reject-a-speaker-suggestion) | Mark a speaker label as not a given person and retract their suggestion or name so the matcher stops proposing them there. |
| [Remove an unused person](features--command-line-speaker-suggestions.md#remove-an-unused-person) | Delete a person nothing in the library refers to, given by id or exact name, and refuse and list the uses when anything still does. |
| [Run the older meetings speaker review](features--command-line-speaker-review.md#run-the-older-meetings-speaker-review) | Listens again to the kept recordings of older meetings and stores name suggestions from stored voices as one review batch, and names no one. |
| [List speaker review batches](features--command-line-speaker-review.md#list-speaker-review-batches) | Lists the review batches of the library, newest first, with start time, meetings and counts, to find the batch id the other review commands take. |
| [Show a speaker review batch](features--command-line-speaker-review.md#show-a-speaker-review-batch) | Lists the name rows of one review batch with the meeting, the label, the person, the state and how sure each suggestion is. |
| [Accept a speaker review batch](features--command-line-speaker-review.md#accept-a-speaker-review-batch) | Accepts every suggestion of one review batch that nobody decided yet, one by one, as Accept all on the review sheet of the app does. |
| [Reject a speaker review batch](features--command-line-speaker-review.md#reject-a-speaker-review-batch) | Rejects every suggestion of one review batch that nobody decided yet, so the matcher stops proposing those people on those labels. |
| [Undo a speaker review batch](features--command-line-speaker-review.md#undo-a-speaker-review-batch) | Removes one review batch: its voice prints, the names it suggested or applied and the rejections made on its labels since it began. |
| [List the dictionary words](features--command-line-dictionary-tools.md#list-the-dictionary-words) | Lists the dictionary words with the screen's search, filters and sort, and the shown, total and tag counts. |
| [Show a dictionary word](features--command-line-dictionary-words.md#show-a-dictionary-word) | Prints one dictionary word, found by its id or by its text. |
| [Add dictionary words](features--command-line-dictionary-words.md#add-dictionary-words) | Adds one or more words to the dictionary in config.json, with a dated backup and a read-back check. |
| [Edit dictionary words](features--command-line-dictionary-words.md#edit-dictionary-words) | Edits the replacement, threshold, tags or text of dictionary words in config.json, keeping their ids and added dates. |
| [Remove dictionary words](features--command-line-dictionary-words.md#remove-dictionary-words) | Deletes words from the dictionary in config.json, found by id or text. |
| [Import a dictionary file](features--command-line-dictionary-tools.md#import-a-dictionary-file) | Merges a portable dictionary file or a config.json into the dictionary and counts what it added, updated, skipped and adjusted. |
| [Export the dictionary](features--command-line-dictionary-tools.md#export-the-dictionary) | Writes the dictionary as a portable JSON file to a new path or returns its words, and never changes config.json. |
| [Try the dictionary on a text](features--command-line-dictionary-tools.md#try-the-dictionary-on-a-text) | Runs the dictionary over a text or meeting transcript line by line and lists each replacement, saving nothing. |
| [Manage meeting folders from the command line](features--command-line-meetings.md#manage-meeting-folders-from-the-command-line) | Manages the meeting folder tree and filing from the command line, with dry runs, private backups, a confirmed delete and an open-app relay. |
| [Read and change app settings from the command line](features--command-line-tools.md#read-and-change-app-settings-from-the-command-line) | Lists, reads, changes and resets plain app settings by section through the running app or config.json and refuses secrets and paths. |
| [Import files from the command line](features--command-line-meetings.md#import-files-from-the-command-line) | Reads markdown, text, VTT and SRT files or a folder with the same reader as the app, prints the preview and writes only with --yes. |
| [List dictations](features--command-line-history.md#list-dictations) | Lists recent dictations with their ID, timestamp, duration, word count and app context, without transcript text. |
| [Get a dictation](features--command-line-history.md#get-a-dictation) | Returns one dictation record by ID, including its raw text. |
| [Sample history](features--command-line-history.md#sample-history) | Gives bounded samples of the saved sources you select for a fixed interval. |
| [Read a history record](features--command-line-history.md#read-a-history-record) | Reads one current text record from a history source, with the revision that identifies it. |
| [List skills](features--command-line-history.md#list-skills) | Lists the built-in history tasks and the meeting templates you can run over local history. |
| [Get a skill](features--command-line-history.md#get-a-skill) | Shows the instructions of one history skill or one meeting template. |
| [Inspect and drive the running window](features--command-line-tools.md#inspect-and-drive-the-running-window) | Lets an agent draw the running app's window to a PNG, print its accessibility tree, press keys, click and open a sidebar destination. |

---

## App shell

| Feature | What it does |
|---|---|
| [Menu bar menu](features--app-shell-menu-bar.md#menu-bar-menu) | Opens the dashboard, controls meeting recording, switches models and reaches settings and updates from the menu bar. |
| [Menu bar icon](features--app-shell-menu-bar.md#menu-bar-icon) | Chooses the symbol the app draws in the menu bar and in the idle floating indicator. |
| [Dashboard window](features--app-shell-menu-bar.md#dashboard-window) | One resizable window holds every Skilled Transcriber screen and brings the app forward when it opens. |
| [Sidebar navigation](features--app-shell-sidebar.md#sidebar-navigation) | The sidebar opens the app screens and the meeting folders from one column that folds to an icon rail. |
| [Group and reorder sidebar rows](features--app-shell-sidebar.md#group-and-reorder-sidebar-rows) | You can group sidebar rows and move and fold them while the app keeps the layout after a restart. |
| [Settings page and panes](features--app-shell-settings.md#settings-page-and-panes) | One Settings page in the main window holds every setting in eleven sections, with search, back and forward history and deep links. |
| [Launch at login](features--app-shell-preferences.md#launch-at-login) | Registers the app as a macOS login item so it starts when you log in. |
| [Application menus](features--app-shell-menu-bar.md#application-menus) | Builds the application, Edit, View, Meeting and Window menus of the macOS menu bar. |
| [Onboarding](features--app-shell-onboarding.md#onboarding) | Sets up the app on first start on one checklist page in a resizable window, with a card per step, a skip per step and Finish setup later. |
| [Onboarding permission gate](features--app-shell-onboarding.md#onboarding-permission-gate) | Asks for each macOS permission inside its own setup card and marks the step done when access is granted. |
| [Permissions settings](features--app-shell-preferences.md#permissions-settings) | Lists each system permission with its grant state, a grant button and an always-visible arrow button that opens the matching System Settings pane. |
| [Permission drag guide](features--app-shell-onboarding.md#permission-drag-guide) | Shows a floating guide over System Settings with a draggable app row for the permission list. |
| [Shortcuts screen](features--app-shell-settings.md#shortcuts-screen) | The Shortcuts tab lists every shortcut of the app in one table and records a new key for a global shortcut in its row. |
| [Theme and appearance](features--app-shell-appearance.md#theme-and-appearance) | One dark Raycast-styled theme with neutral controls draws every screen, and the Appearance pane adds a theme picker for the meeting overlay. |
| [Keyboard focus rings](features--app-shell-appearance.md#keyboard-focus-rings) | A control shows its focus ring only after keyboard navigation moved focus, and a pointer press clears every stuck ring. |
| [Local theme connector](features--app-shell-integrations.md#local-theme-connector) | Lets an MCP client list, read, create, update, apply, delete and preview meeting overlay themes on this Mac, with no network call. |
| [Sound effects](features--app-shell-appearance.md#sound-effects) | Plays cue sounds for dictation and model events, and lets the meeting overlay play chimes, system sounds, a custom file or a Spotify song with a music pause. |
| [App updates](features--app-shell-about.md#app-updates) | Checks for app updates through Sparkle and installs the update you pick. |
| [What's New in Skilled Transcriber](features--app-shell-about.md#whats-new-in-skilled-transcriber) | Opens the latest feature tour from the application menu or the menu bar icon menu. |
| [Privacy mode](features--app-shell-preferences.md#privacy-mode) | Keeps new activity temporary and saves only meetings and their recordings. |
| [Diagnostic incident reports](features--app-shell-about.md#diagnostic-incident-reports) | Shows an anonymized diagnostic summary after a failure and can open a prefilled GitHub issue. |
| [App data and downloaded models](features--app-shell-preferences.md#app-data-and-downloaded-models) | Shows how much disk space the app data and downloaded models use, with a bar and a row per category. |
| [About screen](features--app-shell-about.md#about-screen) | Shows the version, update guidance, support links, licenses, notices and credited libraries on one page. |
| [Feature tour](features--app-shell-about.md#feature-tour) | Dims the dashboard and walks you through the latest tour, one callout per step. |
| [Marauder's Map countdown](features--app-shell-menu-bar.md#marauders-map-countdown) | Plays a chosen clip in the seconds before a calendar meeting starts and shows the remaining time in the menu bar. |
| [Shortcuts app actions](features--app-shell-integrations.md#shortcuts-app-actions) | Gives the Shortcuts app and Siri actions that start and stop dictation or a meeting recording and read back the last dictation or notes. |
| [Clear history](features--app-shell-preferences.md#clear-history) | Deletes all saved dictations or all saved meetings after a destructive confirmation. |
| [Main window zoom](features--app-shell-menu-bar.md#main-window-zoom) | Zooms the main window from the View menu like a browser, from 67 to 200 percent, and remembers the level. |
| [Agent terminal](features--app-shell-integrations.md#agent-terminal) | Runs a shell or agent beside the meeting library, starting only on a click on Start, with a permanent notice and off in private mode. |
| [Item context menu](features--app-shell-menus-and-dialogs.md#item-context-menu) | Right-click, Control-click or Shift-F10 on an item opens a floating panel with only that item's actions, and Command-K labels its item and page groups. |
| [Phosphor icons](features--app-shell-appearance.md#phosphor-icons) | Draws every changeable glyph as a generated Phosphor vector in Bold, Fill or Regular, with composed badges and translation of stored SF Symbol names. |
| [Custom Menu panel](features--app-shell-menus-and-dialogs.md#custom-menu-panel) | Every dropdown, context menu, picker, pop-up button, chip and date field is a custom Menu panel v2 control. |
| [Shared dialog](features--app-shell-menus-and-dialogs.md#shared-dialog) | One shared dialog card draws every question and message of the app, with one anatomy and keys that never start a delete on Return. |
| [Undo after a delete](features--app-shell-preferences.md#undo-after-a-delete) | A delete waits about eight seconds before it runs, and a notice with Undo or Command Z takes it back while it waits. |
| [Responsive sidebar overlay](features--app-shell-sidebar.md#responsive-sidebar-overlay) | In a narrow window the sidebar starts as the icon rail and opens as an overlay above the page. |

---

## Notes

- Each detail entry carries an origin line. `upstream` marks a feature the fork did not touch. `fork-added` marks a feature that exists through a fork feature. `fork-changed` marks an upstream feature whose behavior a fork feature changed. The fork feature names are the ones in [`../maintenance/features.tsv`](../maintenance/features.tsv).
- Run `scripts/checks/check_catalog_anchors.py` after any change to the source tree, because a changed file moves lines.
- This catalog covers the native app. See the [agent skill catalog](../../sk-cli--skilled-transcriber/references/feature-catalog/feature-catalog.md).

### Fork features

| Fork feature | Entry | Mark |
|---|---|---|
| `auto-record-detected-meetings` | [Meeting detection](features--meeting-detection-detected-meetings.md#meeting-detection) | fork-changed |
| `auto-record-detected-meetings` | [Detected meeting prompt](features--meeting-detection-detected-meetings.md#detected-meeting-prompt) | fork-changed |
| `auto-record-detected-meetings` | [Detected meeting notifications](features--meeting-detection-detected-meetings.md#detected-meeting-notifications) | fork-changed |
| `auto-record-detected-meetings` | [Auto-record detected meetings](features--meeting-detection-detected-meetings.md#auto-record-detected-meetings) | fork-added |
| `call-end-detection` | [Call-end detection](features--meeting-detection-call-end.md#call-end-detection) | fork-added |
| `call-end-detection` | [Stop recording automatically](features--meeting-detection-call-end.md#stop-recording-automatically) | fork-changed |
| `call-end-detection` | [Split a stored long recording](features--meetings-library-processing.md#split-a-stored-long-recording) | fork-added |
| `capture-mode-switch` | [Live meeting or In person](features--meeting-recording-live-recording.md#live-meeting-or-in-person) | fork-added |
| `harden-meeting-hook-runner` | [Post-meeting hook](features--export-and-hooks.md#post-meeting-hook) | fork-changed |
| `dictionary-threshold-and-import-diagnostics` | [Matching threshold](features--dictionary-word-matching.md#matching-threshold) | fork-changed |
| `dictionary-threshold-and-import-diagnostics` | [Word replacements](features--dictionary-word-matching.md#word-replacements) | fork-changed |
| `dictionary-threshold-and-import-diagnostics` | [Import and export the dictionary](features--dictionary-dictionary-screen.md#import-and-export-the-dictionary) | fork-changed |
| `global-search-terms-and-cli-search` | [Global search panel](features--search-and-insights-search.md#global-search-panel) | fork-changed |
| `global-search-terms-and-cli-search` | [Show the command spec](features--command-line-history.md#show-the-command-spec) | fork-changed |
| `global-search-terms-and-cli-search` | [Search meetings](features--command-line-meetings.md#search-meetings) | fork-added |
| `template-transfer-and-snapshot-fallback` | [Meeting note templates](features--summaries-and-templates-templates.md#meeting-note-templates) | fork-changed |
| `template-transfer-and-snapshot-fallback` | [Templates manager](features--summaries-and-templates-templates.md#templates-manager) | fork-changed |
| `template-transfer-and-snapshot-fallback` | [Export and import templates](features--summaries-and-templates-summaries.md#export-and-import-templates) | fork-added |
| `template-transfer-and-snapshot-fallback` | [Re-summarize a meeting](features--summaries-and-templates-summaries.md#re-summarize-a-meeting) | fork-changed |
| `late-calendar-auto-record` | [Calendar auto-record](features--meeting-detection-scheduled-meetings.md#calendar-auto-record) | fork-changed |
| `meeting-now-overlay` | [Meeting now overlay](features--meeting-detection-meeting-now.md#meeting-now-overlay) | fork-added |
| `summary-output-language-and-length-guard` | [Meeting notes by a model](features--summaries-and-templates-summaries.md#meeting-notes-by-a-model) | fork-changed |
| `summary-output-language-and-length-guard` | [Summary output language](features--summaries-and-templates-summaries.md#summary-output-language) | fork-added |
| `summary-output-language-and-length-guard` | [Transcript length guard](features--summaries-and-templates-summaries.md#transcript-length-guard) | fork-added |
| `auto-export-overwrite-and-log-rotation` | [Automatic Markdown export](features--export-and-hooks.md#automatic-markdown-export) | fork-changed |
| `system-diarization-failure-signal` | [Speaker labeling failure signal](features--meeting-recording-speakers.md#speaker-labeling-failure-signal) | fork-added |
| `defer-forced-chunk-rotation-to-speech-end` | [Chunk cut waits for the speech end](features--meeting-recording-audio-capture.md#chunk-cut-waits-for-the-speech-end) | fork-changed |
| `meeting-chat-excerpt-cap-and-stop-words` | [Chat passage retrieval](features--meeting-chat-answers.md#chat-passage-retrieval) | fork-changed |
| `meeting-chat-excerpt-cap-and-stop-words` | [Insights word analysis](features--search-and-insights-search.md#insights-word-analysis) | fork-changed |
| `meeting-custom-words` | [Whisper speech backend](features--transcription-models-local-backends.md#whisper-speech-backend) | fork-changed |
| `meeting-custom-words` | [Live transcript](features--meeting-recording-live-recording.md#live-transcript) | fork-changed |
| `meeting-custom-words` | [Import an audio file](features--meeting-recording-meeting-lifecycle.md#import-an-audio-file) | fork-changed |
| `meeting-custom-words` | [Re-transcribe a recording](features--meetings-library-processing.md#re-transcribe-a-recording) | fork-changed |
| `meeting-custom-words` | [Dictionary in meeting transcripts](features--dictionary-word-matching.md#dictionary-in-meeting-transcripts) | fork-added |
| `meeting-custom-words` | [Vocabulary prompt for meeting models](features--dictionary-word-matching.md#vocabulary-prompt-for-meeting-models) | fork-added |
| `meeting-custom-words` | [Custom word matching](features--dictionary-word-matching.md#custom-word-matching) | fork-changed |
| `dictionary-sort-filter-tags` | [Dictionary screen](features--dictionary-dictionary-screen.md#dictionary-screen) | fork-changed |
| `dictionary-sort-filter-tags` | [Word suggestions from corrections](features--dictionary-word-matching.md#word-suggestions-from-corrections) | fork-changed |
| `dictionary-sort-filter-tags` | [Dictionary search, sort and filters](features--dictionary-dictionary-screen.md#dictionary-search-sort-and-filters) | fork-added |
| `dictionary-sort-filter-tags` | [Dictionary tags](features--dictionary-dictionary-screen.md#dictionary-tags) | fork-added |
| `dictionary-sort-filter-tags` | [Dictionary bulk actions](features--dictionary-dictionary-screen.md#dictionary-bulk-actions) | fork-added |
| `local-build-settings` | [iCloud sync](features--export-and-hooks.md#icloud-sync) | fork-changed |
| `local-build-settings` | [App updates](features--app-shell-about.md#app-updates) | fork-changed |
| `speaker-identification` | [Voice memory](features--meeting-recording-speakers.md#voice-memory) | fork-added |
| `speaker-identification` | [Automatic speaker naming](features--meeting-recording-speakers.md#automatic-speaker-naming) | fork-added |
| `speaker-identification` | [Live speaker names](features--meeting-recording-live-recording.md#live-speaker-names) | fork-added |
| `speaker-identification` | [Name a speaker](features--meetings-library-speaker-names.md#name-a-speaker) | fork-added |
| `speaker-identification` | [Speaker name suggestions](features--meetings-library-speaker-names.md#speaker-name-suggestions) | fork-added |
| `speaker-identification` | [Speaker names in exports, summaries and chat](features--meetings-library-speaker-names.md#speaker-names-in-exports-summaries-and-chat) | fork-added |
| `speaker-identification` | [Speaker names after a re-transcription](features--meetings-library-speaker-names.md#speaker-names-after-a-re-transcription) | fork-added |
| `speaker-identification` | [Review older meetings for speaker names](features--meetings-library-speaker-names.md#review-older-meetings-for-speaker-names) | fork-added |
| `people-page` | [People page](features--meetings-library-people-page.md#people-page) | fork-added |
| `people-page` | [Voice samples of a person](features--meetings-library-people.md#voice-samples-of-a-person) | fork-added |
| `people-page` | [Forget stored voices](features--meetings-library-people.md#forget-stored-voices) | fork-added |
| `people-page` | [Voice match calibration](features--meetings-library-people.md#voice-match-calibration) | fork-added |
| `speaker-identification` | [Clear history](features--app-shell-preferences.md#clear-history) | fork-changed |
| `speaker-identification` | [Settings page and panes](features--app-shell-settings.md#settings-page-and-panes) | fork-changed |
| `people-page` | [Sidebar navigation](features--app-shell-sidebar.md#sidebar-navigation) | fork-changed |
| `speaker-identification` | [Get a meeting](features--command-line-meetings.md#get-a-meeting) | fork-changed |
| `speaker-identification` | [Update meeting notes](features--command-line-meetings.md#update-meeting-notes) | fork-changed |
| `speaker-identification` | [Export a meeting](features--export-and-hooks.md#export-a-meeting) | fork-changed |
| `speaker-identification` | [Chat citations](features--meeting-chat-answers.md#chat-citations) | fork-changed |
| `speaker-identification` | [Export a chat answer](features--meeting-chat-answers.md#export-a-chat-answer) | fork-changed |
| `speaker-identification` | [Chat library and document tools](features--meeting-chat-answers.md#chat-library-and-document-tools) | fork-changed |
| `mic-bleed-transcript` | [Microphone bleed filter](features--meeting-recording-audio-capture.md#microphone-bleed-filter) | fork-added |
| `mic-bleed-transcript` | [Echo cancellation](features--meeting-recording-audio-capture.md#echo-cancellation) | fork-changed |
| `speaker-identification` | [Identify in-room speakers](features--meeting-recording-speakers.md#identify-in-room-speakers) | fork-changed |
| `speaker-identification` | [Resume a finished meeting](features--meeting-recording-meeting-lifecycle.md#resume-a-finished-meeting) | fork-changed |
| `speaker-identification` | [Speaker labels](features--meeting-recording-speakers.md#speaker-labels) | fork-changed |
| `speaker-identification` | [People directory](features--meetings-library-people.md#people-directory) | fork-changed |
| `speaker-identification` | [Meeting transcript view](features--meetings-library-playback.md#meeting-transcript-view) | fork-changed |
| `cli-speaker-assignment` | [List people for speaker naming](features--command-line-speakers.md#list-people-for-speaker-naming) | fork-added |
| `cli-speaker-assignment` | [Show the speakers of a meeting](features--command-line-speakers.md#show-the-speakers-of-a-meeting) | fork-added |
| `cli-speaker-assignment` | [Name a speaker label](features--command-line-speakers.md#name-a-speaker-label) | fork-added |
| `cli-speaker-assignment` | [Rename a speaker label](features--command-line-speakers.md#rename-a-speaker-label) | fork-added |
| `cli-speaker-assignment` | [Clear a speaker name](features--command-line-speaker-suggestions.md#clear-a-speaker-name) | fork-added |
| `cli-speaker-assignment` | [Accept a speaker suggestion](features--command-line-speaker-suggestions.md#accept-a-speaker-suggestion) | fork-added |
| `cli-speaker-assignment` | [Reject a speaker suggestion](features--command-line-speaker-suggestions.md#reject-a-speaker-suggestion) | fork-added |
| `cli-speaker-assignment` | [Remove an unused person](features--command-line-speaker-suggestions.md#remove-an-unused-person) | fork-added |
| `cli-speaker-assignment` | [Run the older meetings speaker review](features--command-line-speaker-review.md#run-the-older-meetings-speaker-review) | fork-added |
| `cli-speaker-assignment` | [List speaker review batches](features--command-line-speaker-review.md#list-speaker-review-batches) | fork-added |
| `cli-speaker-assignment` | [Show a speaker review batch](features--command-line-speaker-review.md#show-a-speaker-review-batch) | fork-added |
| `cli-speaker-assignment` | [Accept a speaker review batch](features--command-line-speaker-review.md#accept-a-speaker-review-batch) | fork-added |
| `cli-speaker-assignment` | [Reject a speaker review batch](features--command-line-speaker-review.md#reject-a-speaker-review-batch) | fork-added |
| `cli-speaker-assignment` | [Undo a speaker review batch](features--command-line-speaker-review.md#undo-a-speaker-review-batch) | fork-added |
| `cli-dictionary` | [List the dictionary words](features--command-line-dictionary-tools.md#list-the-dictionary-words) | fork-added |
| `cli-dictionary` | [Show a dictionary word](features--command-line-dictionary-words.md#show-a-dictionary-word) | fork-added |
| `cli-dictionary` | [Add dictionary words](features--command-line-dictionary-words.md#add-dictionary-words) | fork-added |
| `cli-dictionary` | [Edit dictionary words](features--command-line-dictionary-words.md#edit-dictionary-words) | fork-added |
| `cli-dictionary` | [Remove dictionary words](features--command-line-dictionary-words.md#remove-dictionary-words) | fork-added |
| `cli-dictionary` | [Import a dictionary file](features--command-line-dictionary-tools.md#import-a-dictionary-file) | fork-added |
| `cli-dictionary` | [Export the dictionary](features--command-line-dictionary-tools.md#export-the-dictionary) | fork-added |
| `cli-dictionary` | [Try the dictionary on a text](features--command-line-dictionary-tools.md#try-the-dictionary-on-a-text) | fork-added |
| `cli-meeting-folders` | [Manage meeting folders from the command line](features--command-line-meetings.md#manage-meeting-folders-from-the-command-line) | fork-added |
| `cli-settings` | [Read and change app settings from the command line](features--command-line-tools.md#read-and-change-app-settings-from-the-command-line) | fork-added |
| `do-not-share` | [Do not share](features--meetings-library-meeting-detail.md#do-not-share) | fork-added |
| `file-import` | [Import files as meetings](features--meetings-library-folders.md#import-files-as-meetings) | fork-added |
| `file-import` | [Import files from the command line](features--command-line-meetings.md#import-files-from-the-command-line) | fork-added |
| `main-window-zoom` | [Main window zoom](features--app-shell-menu-bar.md#main-window-zoom) | fork-added |
| `agent-terminal` | [Agent terminal](features--app-shell-integrations.md#agent-terminal) | fork-added |
| `two-channel-recording` | [Recording file format](features--meeting-recording-recording-files.md#recording-file-format) | fork-changed |
| `two-channel-recording` | [Re-transcribe a recording](features--meetings-library-processing.md#re-transcribe-a-recording) | fork-changed |
| `automatic-full-pass` | [Automatic full pass after a meeting](features--meetings-library-processing.md#automatic-full-pass-after-a-meeting) | fork-added |
| `mlx-speech-models` | [Granite Speech backend](features--transcription-models-mlx-backends.md#granite-speech-backend) | fork-added |
| `mlx-speech-models` | [Voxtral backend](features--transcription-models-mlx-backends.md#voxtral-backend) | fork-added |
| `mlx-speech-models` | [Transcribe an audio file](features--command-line-tools.md#transcribe-an-audio-file) | fork-changed |
| `meeting-notes-toolbar` | [Meeting notes editing](features--meetings-library-notes.md#meeting-notes-editing) | fork-changed |
| `meetings-list-review` | [Meetings screen](features--meetings-library-meetings-list.md#meetings-screen) | fork-changed |
| `meetings-list-review` | [Meeting folders](features--meetings-library-folders.md#meeting-folders) | fork-changed |
| `meetings-list-review` | [Folder browser](features--meetings-library-folders.md#folder-browser) | fork-changed |
| `meetings-list-review` | [Meeting list filters](features--meetings-library-meetings-list.md#meeting-list-filters) | fork-changed |
| `meetings-list-review` | [People directory](features--meetings-library-people.md#people-directory) | fork-changed |
| `transcript-and-player-review` | [Recording player](features--meetings-library-playback.md#recording-player) | fork-changed |
| `transcript-and-player-review` | [Meeting transcript view](features--meetings-library-playback.md#meeting-transcript-view) | fork-changed |
| `transcript-and-player-review` | [Global search panel](features--search-and-insights-search.md#global-search-panel) | fork-changed |
| `live-meeting-layout` | [Live transcript](features--meeting-recording-live-recording.md#live-transcript) | fork-changed |
| `live-meeting-layout` | [Sidebar navigation](features--app-shell-sidebar.md#sidebar-navigation) | fork-changed |
| `live-meeting-layout` | [Rich text notes editor](features--meetings-library-notes.md#rich-text-notes-editor) | fork-changed |
| `mode-style-references` | [Theme and appearance](features--app-shell-appearance.md#theme-and-appearance) | fork-changed |
| `mode-style-references` | [Keyboard focus rings](features--app-shell-appearance.md#keyboard-focus-rings) | fork-changed |
| `dark-only-raycast` | [Dashboard window](features--app-shell-menu-bar.md#dashboard-window) | fork-changed |
| `raycast-full-look` | [App data and downloaded models](features--app-shell-preferences.md#app-data-and-downloaded-models) | fork-changed |
| `raycast-layout-pilot` | [Today overview](features--meetings-library-today.md#today-overview) | fork-added |
| `raycast-layout-pilot` | [Meetings list keyboard and actions](features--meetings-library-meetings-list.md#meetings-list-keyboard-and-actions) | fork-added |
| `raycast-layout-meeting-detail` | [Meeting detail view](features--meetings-library-meeting-detail.md#meeting-detail-view) | fork-changed |
| `speaker-identification` | [Meeting detail view](features--meetings-library-meeting-detail.md#meeting-detail-view) | fork-changed |
| `raycast-layout-timeline-dictations` | [Meetings activity feed](features--meetings-library-today.md#meetings-activity-feed) | fork-changed |
| `raycast-layout-timeline-dictations` | [Dictations history](features--dictation-history.md#dictations-history) | fork-changed |
| `raycast-layout-search-sidebar` | [Global search panel](features--search-and-insights-search.md#global-search-panel) | fork-changed |
| `raycast-layout-search-sidebar` | [Sidebar navigation](features--app-shell-sidebar.md#sidebar-navigation) | fork-changed |
| `raycast-layout-search-sidebar` | [Group and reorder sidebar rows](features--app-shell-sidebar.md#group-and-reorder-sidebar-rows) | fork-changed |
| `raycast-layout-search-sidebar` | [Application menus](features--app-shell-menu-bar.md#application-menus) | fork-changed |
| `cli-ui-inspection` | [Inspect and drive the running window](features--command-line-tools.md#inspect-and-drive-the-running-window) | fork-added |
| `item-context-menu` | [Item context menu](features--app-shell-menus-and-dialogs.md#item-context-menu) | fork-added |
| `chat-skills-menu` | [Chat skills](features--meeting-chat-answers.md#chat-skills) | fork-added |
| `chat-settings-and-model-selector` | [Chat model choice](features--meeting-chat-answers.md#chat-model-choice) | fork-changed |
| `settings-modal` | [Settings page and panes](features--app-shell-settings.md#settings-page-and-panes) | fork-changed |
| `stop-and-discard` | [Discard a recording](features--meeting-recording-recording-control.md#discard-a-recording) | fork-changed |
| `phosphor-icons` | [Phosphor icons](features--app-shell-appearance.md#phosphor-icons) | fork-added |
| `custom-menu-panel` | [Custom Menu panel](features--app-shell-menus-and-dialogs.md#custom-menu-panel) | fork-added |
| `responsive-sidebar-overlay` | [Responsive sidebar overlay](features--app-shell-sidebar.md#responsive-sidebar-overlay) | fork-added |
| `veil-sounds` | [Sound effects](features--app-shell-appearance.md#sound-effects) | fork-changed |
| `veil-connector` | [Local theme connector](features--app-shell-integrations.md#local-theme-connector) | fork-added |
| `insights-achievements` | [Achievements](features--search-and-insights-insights.md#achievements) | fork-changed |
| `mistral-transcription` | [Mistral transcription](features--transcription-models-hosted-backends.md#mistral-transcription) | fork-added |
| `meeting-model-choice` | [Model choice per meeting](features--meeting-recording-live-recording.md#model-choice-per-meeting) | fork-added |
| `insights-editable-cards` | [Insights](features--search-and-insights-insights.md#insights) | fork-changed |
| `calendar-day-view` | [Calendar day](features--meetings-library-calendar-page.md#calendar-day) | fork-added |
