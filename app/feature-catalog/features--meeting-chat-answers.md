---
title: "Skilled Transcriber app: Meeting chat, answers"
description: "Feature catalog for the meeting chat category of the app skill."
version: 1.1.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "chat citations"
  - "sources behind an answer"
  - "open a cited passage"
  - "meeting chat sources"
  - "chat attachments"
  - "attach a file to a chat"
  - "attach a pdf to a question"
  - "chat file limits"
  - "chat model choice"
  - "meeting chat model"
  - "choose the chat provider"
  - "chat settings panel"
  - "chat default model"
  - "chat library and document tools"
  - "search history tool"
  - "read attached document in chat"
  - "query history sql"
  - "export a chat answer"
  - "copy chat answer"
  - "export chat answer as pdf"
  - "copy edited draft"
  - "chat passage retrieval"
  - "meeting chat retrieval"
  - "how chat picks meeting passages"
  - "question stop words"
  - "chat skills"
  - "chat skills menu"
  - "manage skills"
  - "hide a skill"
  - "slash skills"
---

# Skilled Transcriber app: Meeting chat, answers

[All features](feature-catalog.md) · [Chat citations](#chat-citations) · [Chat attachments](#chat-attachments) · [Chat model choice](#chat-model-choice) · [Chat library and document tools](#chat-library-and-document-tools) · [Export a chat answer](#export-a-chat-answer) · [Chat passage retrieval](#chat-passage-retrieval) · [Chat skills](#chat-skills)

---

## Chat citations

Each answer keeps the passages it used. A numbered marker or a row in the source list opens the cited excerpt, and from there you jump into the meeting while the passage still stands.

### How it works

#### The marker and the popover

- `MeetingChatView.attributedAnswer` turns each source marker in the answer into a numbered link that carries the `transcriber-citation` scheme, and it removes any other link the model wrote.
- Selecting a link in the answer opens `MeetingChatCitationView` in a popover.
- The popover shows its excerpt through `SpeakerNameCitationText`, which applies the meeting's current speaker names while the stored text still sits in the transcript. A later rename reaches the next display.
- The popover repeats the source kind from `MeetingChatSourceKind.label`, the meeting title, the date and the excerpt, which can be selected.
- On appearance it reads the meeting again through `MeetingChatCoordinator.source` and compares `revision` with the citation.

#### The list under the answer

- `MeetingChatSourcesView` groups the citations by meeting through `MeetingChatSourceGroup.grouped` and titles the disclosure through `MeetingChatSourceGroup.label`, which counts meetings and passages.
- Each row keeps the number of its marker in the answer.
- Each row shows the same named excerpt, and it follows a rename while the list is open.
- "Open in meeting" calls `TranscriberController.showMeetingChatSource`, which opens the meeting document and highlights the passage.

#### The Chat page pane

- On the Chat page the source list under the answer moves into the right pane.
- `ChatSourcePane` lists one card per source meeting with its numbers in answer order.
- The first source stands open: its meeting, date and time, length, speaker and quoted words, with Play from its place in the recording and Open in the meeting.
- The time is the place `TranscriptPlayback.place(ofSourceTime:in:)` computes from the passage stamp.
- Pressing a numbered mark in the answer chooses that source in the pane.

### Limits

- A changed meeting shows "This source changed since the answer was written." A missing one shows "This source is no longer available."
- The "Open in meeting" button stays disabled while the meeting is missing.
- When the passage no longer matches the text, the meeting screen shows "The exact passage has changed. This is the original excerpt from the answer."
- A source from notes or a title, or a meeting with no saved recording, shows no time and no Play.
- A changed or deleted source says so in the pane, and its buttons stay disabled.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-chat-citation-view.swift` | Code | line 33: MeetingChatCitationView shows one cited passage and its open action |
| `native/sources/native-app/meeting-chat-coordinator.swift` | Code | `source` reads the meeting again so the popover can compare its `revision` with the citation |
| `native/sources/native-app/speaker-name-citation-text.swift` | Code | line 53: followShownExcerpts of `SpeakerNameCitationText` keeps the shown excerpts named until the view closes |
| `native/sources/native-app/meeting-chat-view.swift` | Code | Sends answer links to the popover and lists the sources under the answer |
| `native/sources/native-app/meeting-chat-response-view.swift` | Code | `attributedAnswer` rewrites markers and drops links that are not citations |
| `native/sources/transcriber-core/meeting-chat-models.swift` | Code | `MeetingChatCitation` and `MeetingChatSourceKind` hold the evidence |
| `native/sources/native-app/controller.swift` | Code | `showMeetingChatSource` opens the meeting at the cited passage |
| `native/sources/native-app/meeting-detail-view.swift` | Code | Highlights the passage and reports a passage that changed |
| `native/tests/transcriber-tests/meeting-chat-notes-action-tests.swift` | Test | Checks `MeetingChatSourceGroup` grouping, numbering and label text |
| `native/tests/transcriber-tests/meeting-chat-presentation-tests.swift` | Test | Checks that `MeetingChatView.attributedAnswer` keeps only real citation links |

Origin: fork-changed (speaker-identification)

### Related

- [Chat about meetings](features--meeting-chat-chat.md#chat-about-meetings) - Asks and answers questions about saved meetings
- [Chat passage retrieval](#chat-passage-retrieval) - Finds the passages an answer cites
- [Speaker names in exports, summaries and chat](features--meetings-library-speaker-names.md#speaker-names-in-exports-summaries-and-chat) - Where speaker names reach the cited excerpts

---

## Chat attachments

Attach files to a question before you send it. The composer takes images, PDFs, Markdown and text files as references, so each original file stays where it is on disk.

### How it works

- A user picks the files with Attach files in the composer's plus menu or with the Attach button in the Chat page composer tool row.
- Both open a file importer limited to `ChatFileReader.supportedContentTypes`, which covers images, PDF, plain text and Markdown.
- `ChatFileReader.references` records a bookmark, a content digest, the kind and the byte count for each file.
- A second selection of the same bytes fills one slot only.
- The composer shows a chip per file with its name, kind and size, plus a thumbnail for an image or a PDF.
- It shows "Checking attachments…" while the list is prepared.
- The app stores a reference to each file on disk, not a copy.
- `MeetingChatCoordinator.attachFiles` records the list for the composer, and `removeFile` takes one file out.
- The note below the composer states that the originals stay in place and that a hosted provider receives the images and the document pages it requests.

### Limits

- The limits sit in `ChatFileReader`: `maximumFiles` files with the image count bounded in `validateLimits`, `maximumFileBytes` for one file, `maximumTotalBytes` in total and `maximumContextCharacters` of text.
- Before a send, `withOriginal` reads the file again and compares the digest, so a changed file reports `ChatFileError.changed` and a file that is gone or cannot be read reports `ChatFileError.unavailable`.
- An image needs a vision-capable provider, and the reader reports `ChatFileError.unsupportedProvider` for the other providers.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/chat-file-reader.swift` | Code | line 58: ChatFileReader resolves, checks and bounds each attachment |
| `native/sources/native-app/meeting-chat-view.swift` | Code | Runs the file importer and lays out the chips |
| `native/sources/native-app/meeting-chat-attachment-preview.swift` | Code | `MeetingChatAttachmentPreview` draws a chip and its thumbnail |
| `native/sources/native-app/meeting-chat-coordinator.swift` | Code | `attachFiles` and `removeFile` keep the list per conversation |
| `native/sources/transcriber-core/chat-file-reference.swift` | Code | `ChatFileReference` stores the reference with its kind and byte count |
| `native/tests/transcriber-tests/chat-attachment-tests.swift` | Test | Exercises `ChatFileReader` sizing, digests, changed files and provider limits |
| `native/tests/transcriber-tests/chat-pdf-processing-tests.swift` | Test | Builds `ChatFileReader` references for the PDF document tools |

Origin: upstream

### Related

- [Chat about meetings](features--meeting-chat-chat.md#chat-about-meetings) - Asks and answers questions about saved meetings
- [Chat library and document tools](#chat-library-and-document-tools) - Reads the documents a question needs

---

## Chat model choice

Pick the model for one chat without moving the others. The model chip opens a searchable picker grouped by provider, and the settings panel holds this chat's own model, thinking, creativity, instructions and search permission.

### How it works

- You open the picker from the model chip on the second line of the chat header in the chat window and the floating panel.
- On the Chat page and the column beside a meeting, you open it from the model chip in the composer tool row.
- Option-Command-M opens the picker as well.
- In the chat window the sliders button in the header, or Option-Command-I, opens the chat settings panel.
- On the Chat page the Chat settings action or Option-Command-I opens the Settings tab of the right pane.
- A chat keeps its own model, so a change in one chat never moves the next meeting summary.

#### The picker

- The chip shows the provider glyph, the model's display name from `ChatModelCatalog.displayName` and the thinking level after a middle dot. "sonnet" reads "Claude Sonnet".
- The chip is a `TranscriberMenuTrigger` that opens the app's Menu panel with a search field, built by `ChatModelPickerSections.make`.
- Search matches the provider, display name, model ID and the maker when shown.
- Each connected provider is a group, and each model row carries up to two neutral badges: Default, Thinking, Tools, Vision, On this Mac or the context window.
- The row for this chat's model carries a check.
- Each row also names the model's maker from `ModelMaker` on its second line when the maker can be named.

#### The keys

- Return chooses the highlighted model for this chat. Command-Return makes it the default for new chats.
- With the search field empty, Right opens the model's settings page with its thinking levels, its creativity steps or the reason creativity is off, and "Make default for new chats".
- Left or Escape restores the previous highlight. Choosing creativity also selects that model in the same update.
- The footer line names those keys.
- "Chat settings…" opens the panel and "Connect a provider…" opens the Meetings pane of Settings.

#### The settings record

- A chat's settings are a `MeetingChatSettings` record in the session's JSON body, so older chats decode with none and no table changed.
- `ChatRequestOverlay.config` builds each request from the chat's settings over the chat default over the meeting summary settings.
- The chat default is `chat_default` in the config. While it is unset, chats follow the summary model.
- The Meetings pane shows it as "Chat default model", with "Use summary model" to clear it.

#### The panel

- The chat settings panel docks at the trailing edge of the chat window when the window is at least 988 points wide (268 history + 420 conversation minimum + 300 inspector).
- It overlays the conversation in the floating panel or a narrower window. On the Chat page the same settings stand in the Settings tab of the right pane.
- It holds the model, the thinking level, a creativity slider, standing instructions, the meeting context, the "Search saved meetings" switch, Reset and "Use for new chats".
- The editor shows inherited instructions. Clearing them keeps this chat free of instructions until Reset.
- It shows "Files are read when attached. Meeting content goes only to the selected model. Web search is off."
- Escape closes the panel after find and before the window.

### Limits

- Creativity sets the request temperature only where `ChatCreativityPolicy` allows it: Anthropic, Ollama, LM Studio, a custom endpoint and OpenAI models without reasoning.
- Claude Code, ChatGPT and Gemma on this Mac show the slider off with the reason.
- Instructions follow the fixed source rules in the system prompt and never reach a title or a summary request.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/chat-model-catalog.swift` | Code | line 113: ChatModelCatalog lists the models, names and badges, and ChatRequestOverlay builds a chat request |
| `native/sources/native-app/chat-model-picker.swift` | Code | line 39: ChatModelPickerSections builds the picker rows, keys and the model settings page |
| `native/sources/native-app/chat-settings-inspector.swift` | Code | line 17: ChatSettingsInspector holds the chat settings panel |
| `native/sources/native-app/meeting-chat-view.swift` | Code | Shows the model chip, opens the picker and the panel and sends with the chat's settings |
| `native/sources/native-app/meeting-chat-coordinator.swift` | Code | Stores a chat's settings, and a new chat's on its first send |
| `native/sources/transcriber-core/meeting-chat-models.swift` | Code | `MeetingChatSettings` holds one chat's settings |
| `native/tests/transcriber-tests/chat-settings-and-model-selector-tests.swift` | Test | Precedence, old chats, display names, creativity support, picker rows and keys, composer alignment and key collisions |

Origin: fork-changed (chat-settings-and-model-selector)

### Related

- [Chat about meetings](features--meeting-chat-chat.md#chat-about-meetings) - Asks and answers questions about saved meetings
- [Chat sessions](features--meeting-chat-chat.md#chat-sessions) - Keeps each conversation and its answers

---

## Chat library and document tools

The assistant searches saved history and reads attached documents while it answers a question. It calls registered tools on any chat surface, and you never open a separate screen for them.

### How it works

- The assistant uses these tools while answering a question on any chat surface, including the Chat page, the column beside a meeting, the chat window and the floating Ask panel.
- The user does not open a separate screen for them, and the model receives only the tools that apply to the current request.

#### History tools

- The assistant can call `search_history` to find records in one class, `read_history` to open a returned handle and `query_history_sql` to run an analysis over the permitted tables.
- Before a SQL query runs, the meeting rows in the query copy are rewritten with the speaker names the meeting shows. Only that query copy changes and the stored text stays as it is.
- The history classes cover dictations, commands, chats and meetings.
- Search returns a page of previews with handles, and a later page arrives through `next_cursor`.
- A read returns one bounded slice of text and a `next_offset` value until the record ends.

#### Document tools

- Attached files use a separate tool set.
- `read_document` returns metadata when page is null and otherwise returns text or OCR for a page range.
- `search_document` finds a literal phrase from a start page.
- `render_document_page` returns a page image when the summary backend is ChatGPT, OpenAI or Anthropic.
- Each call takes a `document_id` issued in the attachment manifest.

### Limits

- The library tools run only in a general chat. `execute` checks `permitsLibrary` before each call, and that check requires an explicitly empty meeting selection plus a session that allows requested meeting discovery.
- A failed history read returns the message "This history source could not be verified. This is not an empty result. Other classes may still be queried."
- A failed SQL query returns a `query_error` field.
- The tools never accept a path or a URL from the model.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/chat-library-tools.swift` | Code | line 147: ChatLibraryTools executes history search, read and SQL calls for one turn |
| `native/sources/native-app/chat-history-sql.swift` | Code | line 237: nameMeetingSpeakers writes the meeting's applied speaker names into the rows model SQL reads |
| `native/sources/native-app/chat-document-tools.swift` | Code | line 83: ChatDocumentTools reads and searches the documents attached to the turn |
| `native/sources/native-app/meeting-chat-native-harness.swift` | Code | Registers the document tools and adds the library guidance to the prompt |
| `native/sources/native-app/meeting-chat-coordinator.swift` | Code | Creates the library and document tools when a request starts |
| `native/tests/transcriber-tests/task-runner-tests.swift` | Test | Checks that ChatLibraryTools reads history classes and keeps issued handles bound to the session |

Origin: fork-changed (speaker-identification)

### Related

- [Chat attachments](#chat-attachments)
- [Chat passage retrieval](#chat-passage-retrieval)
- [Speaker names in exports, summaries and chat](features--meetings-library-speaker-names.md#speaker-names-in-exports-summaries-and-chat) - Where speaker names reach the meeting text a query returns

---

## Export a chat answer

Copy a finished answer to the clipboard or save it as a file. Copy takes the answer text alone, and Export adds the question, the model and the source list.

### How it works

#### Copy

- A user meets the Copy button and the Export menu under a completed answer in the chat window or the floating Ask panel.
- On the Chat page and the column beside a meeting, Copy and Try again stand under the newest answer, while Export stands in the answer context menu and in the page Actions.
- The "Copy" button copies the answer text. Citation markers become bracketed numbers, Markdown links and HTML tags are removed, bold markers are dropped, and divider lines outside code blocks are removed.
- Divider marks inside fenced or indented code stay as written.
- The button label changes to "Copied" for a moment after a successful copy.

#### Export

- In the chat window and the floating panel the "Export" menu offers "Export answer as PDF" and "Export answer as Markdown". The Chat page answer context menu and page Actions offer the same export rows.
- When the answer has an edited draft, the menu also offers "Copy edited draft", "Export edited draft as PDF" and "Export edited draft as Markdown". The draft actions use the edited text.
- The export keeps the source list of the original answer and marks that the references belong to the original.
- The save panel opens with the chosen format.

#### The saved file

- The Markdown export starts with the chat title, the question and the provider with the model, and it adds the context label when one exists.
- A "## Sources" section repeats each numbered source with its title, date and kind, adds the timestamp when the source has one, and indents the excerpt so meeting text stays plain.
- The excerpt it writes comes from `SpeakerNameCitationText`, so it shows the meeting's current speaker names while the passage still sits in the transcript. The stored citation keeps its original text.
- When coverage exists, a closing line names how many eligible saved meetings supplied evidence.
- The app opens the saved file after a successful write and shows the alert "Export failed" when the write fails.

### Limits

- The clipboard holds no source list.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-chat-exporter.swift` | Code | line 17: MeetingChatExporter builds the clipboard text, the Markdown and the saved file |
| `native/sources/native-app/speaker-name-citation-text.swift` | Code | line 27: shownExcerpts of `SpeakerNameCitationText` names the excerpts the export writes under "## Sources" |
| `native/sources/native-app/meeting-chat-view.swift` | Code | Draws the Copy button and the export menu for a completed answer on each surface |
| `native/sources/native-app/meeting-exporter.swift` | Code | Provides `MeetingExportFormat` and `writePDF` for the export |
| `native/tests/transcriber-tests/meeting-chat-exporter-tests.swift` | Test | Checks the clipboard text, the Markdown source list and the PDF paging |

Origin: fork-changed (speaker-identification)

### Related

- [Chat citations](#chat-citations)
- [Chat about meetings](features--meeting-chat-chat.md#chat-about-meetings)
- [Speaker names in exports, summaries and chat](features--meetings-library-speaker-names.md#speaker-names-in-exports-summaries-and-chat) - Where speaker names reach the exported excerpts

---

## Chat passage retrieval

Before the model answers, the chat picks short passages from the meetings in scope and sends them as evidence. The chosen scope decides which meetings and which date range supply passages.

### How it works

- A user meets this behavior when asking a question on any chat surface, including the Chat page, the column beside a meeting, the chat window and the floating Ask panel.
- In this fork, `MeetingChatRetrieval` detects the language of each question segment and adds that language's stop words, including the Dutch list, to the English core set.

#### Passage selection

- When the user sends a question, `retrieve` limits the index to the chat scope. The scope can name all saved meetings, one folder, selected meetings and a date range.
- The method first rebuilds entries for meetings marked as changed.
- It then collects candidates from the full text index when that index is available and falls back to a text match over the passage column.
- It keeps a bounded candidate set, drops note passages that hold only a heading and assigns a source key to each selected passage.
- When the chat scope names specific meetings and the caller asks for scope context, the method also fills the packet with representative passages from those meetings, even when the question words do not occur there.

#### Question words and language

- `questionTokens` splits the question and the two most recent previous questions into words. Each segment gets its own language detection.
- A detected language other than English adds that language's stop words from `queryStopWords` on `InsightsWordAnalyzer`.
- A weak or absent hypothesis falls back to the English core set.
- The Dutch list contains `wat`, `het`, `een` and `de`, so a Dutch question does not search for its own question words and articles.

#### Evidence and coverage

- The evidence records each used meeting with its revision.
- For retrieved meeting passages, `SpeakerNameChatInput.attachingNames` reads current speaker names afresh when initial selected-scope evidence is prepared and after each `MeetingChatWorker.execute` tool call, including subsequent searches.
- The excerpts the model reads show those names in place of the stored speaker labels. Stored passages keep their original labels.
- The coverage counts the eligible meetings and the meetings that supplied a passage.
- In a broad recap, or in a chat scope with specific meetings when the caller asks for scope context, it marks a partial recap when the candidate set or the packet limit cuts the source set.

### Limits

- The store rejects an answer when a revision changes before completion.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-core/meeting-chat-retrieval.swift` | Code | line 12: MeetingChatRetrieval selects passages and builds the evidence packet |
| `native/sources/transcriber-core/insights-word-analyzer.swift` | Code | line 50: queryStopWords exposes the stop word set for each detected language |
| `native/sources/transcriber-core/meeting-chat-passages.swift` | Code | Splits transcript lines and note paragraphs into passages |
| `native/sources/native-app/speaker-name-chat-input.swift` | Code | line 15: attachingNames of `SpeakerNameChatInput` reads each meeting's speaker names into the evidence packet |
| `native/sources/native-app/meeting-chat-coordinator.swift` | Code | Runs `retrieve` for the sent question and for tool searches |
| `native/tests/transcriber-tests/meeting-chat-retrieval-tests.swift` | Test | Checks the language-based stop word sets and the Dutch token filtering |

Origin: fork-changed (meeting-chat-excerpt-cap-and-stop-words)

### Related

- [Chat citations](#chat-citations)
- [Chat library and document tools](#chat-library-and-document-tools)
- [Speaker names in exports, summaries and chat](features--meetings-library-speaker-names.md#speaker-names-in-exports-summaries-and-chat) - Where speaker names reach the passages a chat model reads

---

## Chat skills

A skill is a set of saved instructions. Picking one writes its tag in front of the draft and sends nothing. The Skills book icon in the chat header and the Shortcuts button in the Chat page composer tool row open one searchable menu, grouped by source with a line per skill. Manage skills shows, hides, reorders, previews, duplicates, edits and deletes them.

### How it works

- The menu answers what a skill is, where it comes from, what it does and how to manage it, on the chat surface where the person already is.

#### The menu

- `TranscriberHistoryTask.catalog` gives every skill a source.
- **From your history** holds the five bundled skills with a `SKILL.md`.
- **Meeting templates** holds Meeting summary and the five built-in templates.
- **Yours** holds the person's own templates, made by hand or imported.
- Each skill carries one line that says what it does.
- Built-in templates now have a real line in place of their category word.
- A custom template has an optional `description` and an `origin` of made or imported, decoded with defaults so an older config still loads.
- The Skills book icon and the page Shortcuts button are `TranscriberMenuTrigger` controls that open the app's Menu panel with its filter field, not a native menu.
- The panel lists the groups with a quiet note after each title and a description line under each row.
- For a skill with `requiresQuery == true` (currently only Project brief), a preview under the list says "Add the project or topic after it. Reads the day's history about the topic you add. Nothing is sent until you send."
- The first time it opens, a tip says "Skills are saved instructions." until the person closes it.
- New skill…, Import SKILL.md… and Manage skills… close the list.
- The filter matches the title and the description, so a search finds a skill by what it does.
- The arrow keys, Return, Escape and VoiceOver come from the shared panel.
- The slot stays one icon button next to the chat settings button, so the model chip keeps its room.

#### The slash list

- Typing "/" at the start of a composer line shows the same groups and rows under the composer, filtered on the title, the description and the tag.
- An empty query lists the shown skills, and typed letters also find a hidden one, marked **Hidden**.
- The panel header names the typed query, reading **Keep /hiring** for `/hiring` and **Keep /sum** for `/sum`.
- The plus menu's Skills… page uses the same groups and order.

#### Manage skills

- **Manage skills…** opens a sheet over the chat surface.
- The list groups every skill by source with an **In menu** checkbox column, a drag handle, and the visibility sentence in the detail pane.
- Option-Command-Up and Option-Command-Down move the selected skill inside its group, Space shows or hides it and Escape closes the sheet.
- The detail pane shows the source, the line, the visibility sentence, what it **Reads**, what it is **Also used for**, its tag and its instructions.
- For a hidden skill the visibility sentence reads "Hidden from the Skills menu and the initial / list. You can still find Hiring by typing /hir or searching Skills."
- A built-in skill offers **Duplicate to edit…** and, for a template, **Open in Templates**, beside the editing rule.
- One of yours also offers **Edit…** and **Delete…**, with a note that a template change also changes meeting summaries.
- The instructions box is taller and scrolls with a visible scroll cue.

#### Hiding and order

- Hiding a skill removes it from the menu, the "/" list and the plus menu only.
- Chat may still choose a hidden skill by itself, because its own skill list is unchanged.
- Hidden skills stay searchable in the skills menu and slash search with the **Hidden** badge.
- The hidden ids and the order are `chat_hidden_skill_ids` and `chat_skill_order` in the config.
- An id missing from the order keeps its catalog place after the ordered ones, so a new template appears at the end of its group.
- Importing a `SKILL.md` now keeps its `description:` line as the skill's line and marks it imported.

### Limits

- Ordinary skills such as Hiring have no preview part.
- A drag that would land in another group is refused and the row springs back.
- A skill that cannot be opened or imported says why in an alert.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/chat-skills-menu.swift` | Code | line 23: ChatSkillsMenu groups, orders, hides and matches skills and writes the preview |
| `native/sources/native-app/chat-skills-manager-view.swift` | Code | line 42: ChatSkillsManagerView holds the Manage skills sheet |
| `native/sources/native-app/meeting-chat-view.swift` | Code | Opens the skills menu from the Skills book icon, shows the "/" list and presents the sheet |
| `native/sources/native-app/design-system/organisms/action-panel.swift` | Code | line 1408: TranscriberActionRow draws a Menu panel row with its description line |
| `native/sources/transcriber-core/history-skill.swift` | Code | line 51: catalog gives each skill its source, line and origin |
| `native/sources/transcriber-core/meeting-templates.swift` | Code | Holds the built-in template lines and a custom template's description and origin |
| `native/tests/transcriber-tests/chat-skills-menu-tests.swift` | Test | Grouping, order, moves and drops, hiding, "/" matching on the description, config and template coding, the import, the panel filter and heights, the sheet keys and no native menu |

Origin: fork-added (chat-skills-menu)

### Related

- [Chat about meetings](features--meeting-chat-chat.md#chat-about-meetings) - Asks and answers questions about saved meetings
- [Chat model choice](#chat-model-choice) - Chooses the model and settings of a chat
