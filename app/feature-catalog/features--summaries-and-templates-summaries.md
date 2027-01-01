---
title: "Skilled Transcriber app: SUMMARIES AND TEMPLATES"
description: "Feature catalog for the SUMMARIES AND TEMPLATES category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "meeting notes by a model"
  - "meeting summary"
  - "summarize a meeting"
  - "generated meeting notes"
  - "summary thinking level"
  - "meeting summary thinking"
  - "summary_thinking"
  - "thinking level for meeting notes"
  - "summary retries"
  - "meeting summary retries"
  - "summary retry count"
  - "retry a failed meeting summary"
  - "summary output language"
  - "meeting summary language"
  - "meeting_summary_output_language"
  - "write meeting notes in another language"
  - "transcript length guard"
  - "summary transcript cap"
  - "meeting_summary_max_transcript_characters"
  - "cap the transcript for a summary"
  - "summary output limit"
  - "output token limit"
  - "summary_output_limit"
  - "limit the summary output tokens"
  - "export and import templates"
  - "import meeting templates"
  - "export meeting templates"
  - "Skilled Transcriber templates json"
  - "re-summarize a meeting"
  - "re-summarize"
  - "regenerate meeting notes"
  - "apply meeting template"
---

# Skilled Transcriber app: SUMMARIES AND TEMPLATES

## Meeting notes by a model

A finished meeting recording gets markdown notes written by the selected model from the transcript.

The meeting view shows the notes under its "Notes" segment. The "Summaries" section of Settings chooses the model that writes them. In this fork a long transcript can be capped before it is sent, and the notes then end with a line that says so.

### How It Works

When a recording stops, `MeetingSession` gathers the transcript, the participant names, the written notes and the captured screen context. It calls `summarize` with the selected note template. The setting "Write a summary automatically" (on at first) stands in Settings under "After a meeting". With it off, a stop and a file import ask for no summary and the notes stay empty. A resume, a full pass or a re-transcription then rewrites only a summary that already exists and otherwise leaves the notes as they are. A pressed "Write summary" or "Regenerate summary" and the command line summarize option run either way. The title request runs either way, and the setting says a short part is still sent for it. One policy function answers for every automatic request place. The transcript it passes is the one `SpeakerStopNaming` builds, so an applied name replaces a numbered label while a suggestion leaves the label generic. The saved transcript keeps its generic labels. `summaryInstructions` appends the template text to the instructions. `transcriptCap` shortens a long transcript when `meetingSummaryMaxTranscriptCharacters` holds a limit.

The model returns markdown. `notesByRetainingManualNotes` adds a written note that the model left out under a "### Written notes" heading. When the transcript was shortened, Skilled Transcriber adds a final line that begins "> Summary made from a capped transcript:" and gives the number of characters that were not sent.

Every backend says why its reply ended. A reply that stopped at the output token limit or at the end of the model's context is refused by `MeetingSummaryOutputPolicy` and is not retried, so a summary cut by a limit is never saved as a complete one. The message names what to change. A reply that a content filter or a refusal cut short is refused in the same way, with its own message. A reply that the provider broke off, which some report with HTTP 200 and half the text, is refused and tried again. A server that gives no reason counts as finished, except ChatGPT. Its reply is streamed and counts after the `response.completed` event. When that event never comes, a finished answer message with nothing after it counts as well. A stream that ends before that is an error that is tried again. The generated meeting title follows the same reasons in every backend that gives one. A title that was cut or broken off is not used, and the meeting keeps the title it has.

A failed call saves notes that begin with "## Summary failed" and include the error text. The same notes hold the raw transcript under "## Raw Transcript" and, when the user typed any, the written notes under "### Written notes". The controller stores the result as the meeting's notes.

The meeting page shows such notes as a failure. A notice "Summary failed" stands above the notes with "Try again", which runs the same regeneration as Control-Command-R. The error of the provider stands under its "Details" line, and the lines the app wrote above the transcript stay stored and out of sight. The list and the page head mark the meeting "Summary failed".

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meeting-summary-client.swift` | Shared | line 209: MeetingSummaryClient builds the prompt and calls the chosen backend |
| `native/sources/transcriber-core/meeting-summary-output-policy.swift` | Shared | MeetingSummaryOutputPolicy refuses replies that stopped at a limit or were broken off |
| `native/sources/native-app/meeting-session.swift` | Shared | Calls the summary client when a recording finishes |
| `native/sources/native-app/speaker-stop-naming.swift` | Shared | line 21: captureThenName of `SpeakerStopNaming` builds the transcript the summary reads with the meeting's speaker names applied |
| `native/sources/native-app/controller.swift` | Handler | Saves the generated notes on the meeting record |
| `native/sources/native-app/meeting-detail-view.swift` | Handler | Shows the notes under the "Notes" segment of a meeting |
| `native/sources/native-app/settings-view.swift` | Handler | Holds the "Summaries" section that chooses the backend and model |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-summary-client-tests.swift` | Automated test | Checks prompt building, retries, failure notes and manual note retention |

### Related

- Origin: fork-changed (summary-output-language-and-length-guard)
- [Meeting summary provider](features--summaries-and-templates-summary-backends.md#meeting-summary-provider) - Chooses which service writes the notes
- [Meeting note templates](features--summaries-and-templates-templates.md#meeting-note-templates) - Picks the note template that shapes the output
- [Speaker names in exports, summaries and chat](features--meetings-library-speaker-names.md#speaker-names-in-exports-summaries-and-chat) - Where speaker names reach the notes and other outputs

## Summary thinking level

The summary thinking setting sets the reasoning effort that ChatGPT and OpenAI receive with meeting-summary and meeting-chat requests.

The summary thinking setting sets the reasoning effort that the ChatGPT and OpenAI backends receive with meeting-summary and meeting-chat requests.

A user meets it as the "Thinking" row of the "Summaries" section in the "Meetings" pane of Settings, and in a meeting chat as the rows of the "Thinking" section on a chat model's settings page in the model menu and as a "Thinking level" menu in the chat settings inspector. The app registers three thinking sliders: Meeting summary thinking, Transcript cleanup thinking and Computer use thinking. Only the ChatGPT and OpenAI backends carry this effort, for both meeting-summary and meeting-chat requests. Chat uses session settings over chatDefault over the summary settings.

### How It Works

The user moves the thinking slider. The app stores the choice in `meetingSummaryReasoningEffort`. `ReasoningEffortPolicy.selectableEfforts` returns the levels that the chosen model accepts. `ReasoningEffortPolicy.resolvedEffort` keeps the stored level when the model offers it and falls back to the model default otherwise. A model that the policy does not describe sends no effort.

`MeetingSummaryClient` reads the level for a summary request. The ChatGPT path hands it to `ChatGPTResponsesClient`, which writes a `reasoning` object with an `effort` value into the request. The OpenAI path writes `reasoning` into the request body when `ReasoningEffortPolicy.apiValue` returns a value. Meeting-chat requests use `ChatRequestOverlay.config`. A chat-session `reasoningEffort` overrides the chat default, which overrides the meeting-summary value. Moving the summary slider therefore does not unconditionally change an existing or overridden chat. A new chat with the same ChatGPT model and no session or chat-default override inherits the summary level.

The "Thinking" row appears only when the backend is ChatGPT or OpenAI and the model offers at least one level. The control is a discrete slider. A stored level that the current model does not offer is read as the level that `ReasoningEffortPolicy.resolvedEffort` returns. A choice the model does not offer carries the reason "This thinking level is unavailable for the selected model.".

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/models.swift` | Shared | line 2341: meetingSummaryReasoningEffort declares the stored level and the policy that validates it |
| `native/sources/native-app/settings-definitions.swift` | Handler | Declares the `summary_thinking` setting and writes the chosen level |
| `native/sources/native-app/settings-view.swift` | Handler | Renders the "Thinking" row for the ChatGPT and OpenAI backends |
| `native/sources/native-app/meeting-summary-client.swift` | Shared | Puts the resolved effort into the OpenAI request body |
| `native/sources/native-app/chatgpt-responses-client.swift` | Shared | Puts the resolved effort into the ChatGPT request body |
| `native/sources/native-app/chat-model-picker.swift` | Handler | Offers the thinking levels again on a chat model's settings page, for that chat only |
| `native/sources/native-app/chat-model-catalog.swift` | Shared | `ChatRequestOverlay.config` applies session settings over chatDefault over the summary settings |
| `native/sources/native-app/meeting-text-generation-client.swift` | Shared | Carries the effective effort into ChatGPT and OpenAI meeting-chat requests |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/models-tests.swift` | Automated test | Checks the effort each model reports and the fallback to the model default |
| `native/tests/transcriber-tests/meeting-chat-client-tests.swift` | Automated test | Checks that a chat request and its retry keep the selected effort |

### Related

- Origin: upstream
- [Meeting notes by a model](#meeting-notes-by-a-model)
- [Meeting summary provider](features--summaries-and-templates-summary-backends.md#meeting-summary-provider)

## Summary retries

The summary retries setting decides how often Skilled Transcriber runs a failed meeting summary again before it reports the error.

A user meets it as the "Summary retries" number field in the "After a meeting" section of the "Meetings" pane of Settings. The field accepts zero retries, which turns automatic retries off.

### How It Works

The field shows `meetingSummaryRetryCount` after `MeetingSummaryRetryPolicy.clampedRetryCount` limits it to the accepted range. The range runs from 0 to `maximumRetryCount`, and the unit reads "retry" or "retries". A new config starts at `defaultRetryCount`.

`withSummaryRetries` on `MeetingSummaryClient` runs the summary in a loop. After a failure it calls `effectiveRetryCount`, which consults `shouldRetry`. Cancellation, a backend that is not configured and a permanent request failure end the loop at once. An unavailable endpoint on either Ollama or LM Studio ends the loop. Other retryable failures there allow at most one retry. Custom LLM, including a localhost endpoint, is not in `isLocalBackend` and uses the clamped configured count for a retryable connection failure. A request that ran into its timeout also allows at most one retry, because the provider may charge for each repeat. The wait before an attempt comes from `retryDelay`, which doubles with each step and stops at its cap. The loop stops when the next wait would pass the time budget, and the original error reaches the app with its type and message intact.

`summarize` passes `meetingSummaryRetryCount` as the limit, and it passes `claudeCodeSummaryTimeBudget` when the backend is Claude Code. Each retry writes one log line with the attempt number and an error category.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meeting-summary-client.swift` | Shared | line 73: MeetingSummaryRetryPolicy decides which failures retry and how long to wait |
| `native/sources/native-app/models.swift` | Shared | Stores the count and clamps it when the config is decoded |
| `native/sources/native-app/settings-view.swift` | Handler | Renders the "Summary retries" number field |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-summary-client-tests.swift` | Automated test | Checks which failures retry, the retry counts and the log line |

### Related

- Origin: upstream
- [Meeting notes by a model](#meeting-notes-by-a-model)
- [Summary thinking level](#summary-thinking-level)

## Summary output language

The meeting summary output language key adds one sentence to the template prompt so the model writes the notes in the chosen language.

In this fork the `meeting_summary_output_language` key sets that language for every meeting summary. A user sets it in `config.json` in the support folder.

### How It Works

`ConfigStore` reads `AppConfig` from `config.json` in the support folder, where the key is spelled `meeting_summary_output_language`. The property on the config is `meetingSummaryOutputLanguage`. An empty value is the default and changes nothing.

The `summarize` function of `MeetingSummaryClient` passes the value to `templateSnapshot`. The function keeps the first 40 characters and trims them. It returns the template unchanged when nothing remains. Otherwise it copies the template and appends a sentence that starts with "Write the notes in" and ends with the language and a period.

For a prompt-only template, `summaryInstructions` ends with "Follow this note template exactly:" and the template prompt, including any language sentence. For a structured template, `MeetingTemplateSkeleton.instructionBlock` appends "Use this output skeleton exactly…", "Model placeholders:" and "Output skeleton:" after that prompt and language sentence. The text goes in as written, so the user names the language themselves.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meeting-summary-client.swift` | Shared | line 251: templateSnapshot appends the language sentence to the template prompt |
| `native/sources/native-app/models.swift` | Shared | line 2376: meetingSummaryOutputLanguage declares the key and its decoding |
| `native/sources/native-app/config-store.swift` | Shared | Reads and writes `config.json` |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-summary-client-tests.swift` | Automated test | Checks the appended sentence, the trimming and the cut at forty characters |
| `native/tests/transcriber-tests/models-tests.swift` | Automated test | Checks that the key round trips through the stored config |

### Related

- Origin: fork-added (summary-output-language-and-length-guard)
- [Transcript length guard](#transcript-length-guard)
- [Meeting notes by a model](#meeting-notes-by-a-model)

## Transcript length guard

The transcript cap keeps a long meeting transcript inside a character limit and names the characters that were left out.

In this fork the `meeting_summary_max_transcript_characters` key sets the limit for every summary request. A user sets it in `config.json` in the support folder.

### How It Works

`summarize` passes `meetingSummaryMaxTranscriptCharacters` to `transcriptCap` before the first request, and it prints one line to stderr when characters are dropped. A limit of zero or less sends the whole transcript. A limit below `minimumTranscriptCap` is raised to that value. For an Ollama model that is too small for the whole transcript, `ollamaTranscriptCap` gives a limit of its own, and the smaller one counts.

When the transcript is longer than the limit, the function keeps the start and the end and joins them with one marker line that states how many characters were left out. The head takes 60 percent of the space that the marker leaves, and the tail takes the rest. The marker counts against the limit, so the returned text stays inside it.

`notesWithCapNotice` then appends a blockquote line that starts with "> Summary made from a capped transcript:" and states how many characters were not sent. It removes an older notice of the same kind first, so the notes carry one notice.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meeting-summary-client.swift` | Shared | line 264: transcriptCap cuts the transcript and counts the omitted characters |
| `native/sources/native-app/models.swift` | Shared | line 2377: meetingSummaryMaxTranscriptCharacters declares the key and its decoding |
| `native/sources/native-app/config-store.swift` | Shared | Reads and writes `config.json` |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-summary-client-tests.swift` | Automated test | Checks the head and tail split, the minimum limit, the marker count and the closing notice |
| `native/tests/transcriber-tests/models-tests.swift` | Automated test | Checks that the key round trips through the stored config |

### Related

- Origin: fork-added (summary-output-language-and-length-guard)
- [Summary output language](#summary-output-language)
- [Summary retries](#summary-retries)

## Summary output limit

The output token limit setting caps the tokens a summary model may write for one meeting, with No added limit as the default and no row when the backend is ChatGPT or Claude Code.

The output token limit setting caps the tokens a summary model may write for one meeting. The default choice, "No added limit (default)", lets the model finish naturally while provider and model limits still apply.

The row sits under the "Output token limit" label in the "Advanced" disclosure of the "Summaries" section of Settings. The section draws no such row when the backend is ChatGPT or Claude Code, because those backends manage their own output limits.

### How It Works

The stored config spells the key `meeting_summary_max_output_tokens`, and the property on the config is `meetingSummaryMaxOutputTokens`. The decoding runs the value through `MeetingSummaryOutputPolicy.normalizedLimit`, so a zero or negative value means no added limit.

The row uses the `summary_output_limit` control, declared with the title "Meeting summary output token limit". Its choices are "No added limit (default)" and one "N tokens" choice per preset of `MeetingSummaryOutputPolicy.presets`, plus one choice per limit already saved in the config. When a limit is set and the resolved backend is ChatGPT or Claude Code, the control declares the unavailability reason "ChatGPT and Claude Code manage their own output limits. Select an API provider to set a limit."

`MeetingSummaryClient` passes the limit to each backend request, and `MeetingSummaryOutputPolicy` refuses a reply that stopped at the limit or at the end of the model's context, so a summary cut by a limit is never saved as a complete one. The command line reads the same key.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/settings-view.swift` | Handler | line 3520: settingsControl draws the "Output token limit" row in the "Advanced" disclosure of "Summaries" |
| `native/sources/native-app/settings-definitions.swift` | Shared | line 869: summary_output_limit declares the choices and the ChatGPT and Claude Code unavailability reason |
| `native/sources/native-app/models.swift` | Shared | line 2352: meetingSummaryMaxOutputTokens declares the key and its decoding |
| `native/sources/transcriber-core/meeting-summary-output-policy.swift` | Shared | line 8: MeetingSummaryOutputPolicy holds the presets, the normalization and the refusal of a cut reply |
| `native/sources/native-app/meeting-summary-client.swift` | Shared | Passes the limit to each backend request and refuses a reply that stopped early |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-summary-client-tests.swift` | Automated test | Checks the output policy limits and the refusal of a cut or broken reply |
| `native/tests/transcriber-tests/computer-use-settings-tests.swift` | Automated test | Checks that the summary_output_limit setting round trips through the stored config and is rejected for the ChatGPT backend |

### Related

- Origin: upstream
- [Meeting notes by a model](#meeting-notes-by-a-model)
- [Meeting summary provider](features--summaries-and-templates-summary-backends.md#meeting-summary-provider)

## Export and import templates

The Templates page exports custom meeting templates, including their optional output skeletons, in a versioned v2 JSON file and imports v2, legacy v1 and config-shaped files back into the Templates page.

The Templates page exports custom meeting templates to a versioned JSON file and imports them back into the Templates page.

In this fork, the export writes the version 2 format with an optional `skeleton` field, and the import reads v2, the legacy v1 array and the config shape. A user finds the Import and Export actions in the Templates page Actions panel, and the result appears in a page banner.

### How It Works

A user opens the Templates page and chooses "Export". The save panel suggests `transcriber-templates.json` and allows JSON content. The app writes `{ "format": "transcriber-templates", "version": 2, "templates": [...] }` where each entry holds `name`, `prompt`, `icon` and the optional keys `skeleton` and `description`, which are left out when a template has none, and reports the number of exported templates in the page banner. Starters are not exported.

Choosing "Import" opens a panel that accepts a single JSON file. The decoder accepts the v2 object, a legacy bare array of `{name, prompt, icon}` entries and a Skilled Transcriber config file with a `custom_meeting_templates` array. A file with a version above 2 is refused with a message that names the newer version, without touching stored templates. The imported templates merge into the current templates by trimmed, lowercased name, preserving existing ids and names. An existing template updates when its prompt, skeleton, icon or description differs. An entry without an icon or a description keeps the one the template already has. A new template gets a fresh ID. When templates change, the result banner names the counts of new, updated and skipped templates and lists the names of the updated ones.

An entry with an empty name, an empty prompt and skeleton or a name repeated inside the same file is skipped. An entry whose skeleton fails placeholder validation is skipped and counted, and the banner names the first placeholder error while the rest of the file still imports. Legacy v1 entries carry no skeleton and cannot fail that check. When the file is not a template list, the app reports that it could not import the templates and leaves the templates unchanged. A second import is refused while one is still running. If the merged templates cannot be saved, the app reports that the templates stay active until Skilled Transcriber quits.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-core/custom-meeting-template-codec.swift` | Shared | line 112: encode writes the version 2 envelope without ids |
| `native/sources/transcriber-core/custom-meeting-template-codec.swift` | Shared | line 72: decode reads v2, the legacy array and the config shape and refuses newer versions |
| `native/sources/transcriber-core/custom-meeting-template-codec.swift` | Shared | line 128: merge compares prompt, skeleton, icon and description by trimmed lowercased name |
| `native/sources/native-app/meeting-template-file-operations.swift` | Handler | line 17: importTemplates runs the detached read, merge, config save and completion message |
| `native/sources/native-app/meeting-template-file-operations.swift` | Handler | line 75: exportTemplates writes the current template list to the chosen JSON file |
| `native/sources/native-app/meeting-templates-view.swift` | Handler | line 3875: importTemplates opens the page's import panel and exportTemplates opens its save panel |
| `native/sources/transcriber-core/meeting-templates.swift` | Shared | line 9: CustomMeetingTemplate carries its name, prompt, icon and optional skeleton |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/custom-meeting-template-codec-tests.swift` | Automated test | Checks v2 round trip, legacy v1 array, config shape, newer-version refusal, skeleton merge, invalid-skeleton skip and no-change re-import |
| `native/tests/transcriber-tests/meeting-template-file-operations-tests.swift` | Automated test | Checks export and import messages, invalid files, invalid skeleton skip and the single-import guard |

### Related

- Origin: fork-added (template-transfer-and-snapshot-fallback)
- [Templates manager](features--summaries-and-templates-templates.md#templates-manager) - Manages custom meeting templates
- [Meeting note templates](features--summaries-and-templates-templates.md#meeting-note-templates)

## Re-summarize a meeting

Re-summarize sends a saved meeting through the summary backend again and replaces its generated notes.

In this fork, a re-summarize keeps a stored template prompt or normalized stored skeleton when the stored template name is missing. A user runs it from the "Regenerate summary" action (shown as "Apply template" when a template choice is pending) on a saved meeting or from the "Re-summarize Notes?" alert after a transcript edit.

### How It Works

A user opens a saved meeting and presses Control-Command-R for "Regenerate summary", or picks a provider and model under "Regenerate with" in the Command-K panel. The app resolves the template snapshot stored with the meeting and sends the transcript, template prompt and optional skeleton to the selected summary backend. The transcript goes through `SpeakerNameSummaryInput.transcript`, so the notes read the speaker names the meeting shows now. The generated title reads the same named transcript. On success the new notes replace the previous generated notes on the same meeting. The last edit on the page is stored right before that, and `MeetingRegenerateUndo` keeps what the store then holds for **Restore previous notes** until the app quits. Edited notes stay there when another summary follows. A pending template change shows "Apply template" and runs the same flow with the selected template. The "Re-summarize Notes?" alert offers the same action after a transcript edit when the backend is configured.

The snapshot keeps the stored template ID, name, kind, prompt and optional skeleton. With a stored ID, a stored prompt or normalized stored skeleton preserves the snapshot. If the name is also missing, it falls back to the current exact template's name or "Saved template". Re-summarize sends and saves `selectedTemplateSkeleton` together with `selectedTemplatePrompt`. When the meeting has no stored snapshot, the app resolves the stored template ID against the current templates and falls back to the configured default template or Auto.

The app checks the backend before it starts. When the backend is not configured, the completion receives `MeetingSummaryError.notConfigured` and the saved notes stay. Re-summarize snapshots the transcript it starts from and saves only while the meeting still holds that transcript. An answer for a changed transcript changes neither the notes nor the template fields or title, and the page says the meeting changed so the summary can be generated again. `runMeetingResummary` keeps overlapping requests counted until the last one settles. When the title is empty or "Meeting" and the meeting has no calendar event, the app also asks for a title and saves it unless a rename is pending. A title reply that stopped before its end is not saved.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/controller.swift` | Handler | line 8319: resummarize resolves the template snapshot and regenerates the meeting notes |
| `native/sources/native-app/speaker-name-summary-input.swift` | Shared | line 14: transcript of `SpeakerNameSummaryInput` reads a saved meeting's speaker names and names the transcript it sends |
| `native/sources/native-app/meeting-summary-client.swift` | Shared | Builds the summary and title requests for the selected backend |
| `native/sources/transcriber-core/meeting-templates.swift` | Shared | `MeetingTemplates.snapshot` builds the snapshot from the stored meeting values |
| `native/sources/native-app/meeting-detail-view.swift` | Handler | Provides the summary action and the "Re-summarize Notes?" alert |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meetings-navigation-tests.swift` | Automated test | Checks that missing backends and a Claude Code failure leave saved notes unchanged |
| `native/tests/transcriber-tests/models-tests.swift` | Automated test | Checks the `MeetingResummarizationPolicy` title rules |

### Related

- Origin: fork-changed (template-transfer-and-snapshot-fallback)
- [Meeting note templates](features--summaries-and-templates-templates.md#meeting-note-templates)
- [Meeting notes by a model](#meeting-notes-by-a-model)
- [Speaker names in exports, summaries and chat](features--meetings-library-speaker-names.md#speaker-names-in-exports-summaries-and-chat) - Where speaker names reach the notes and other outputs
