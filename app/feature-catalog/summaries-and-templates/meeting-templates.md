---
title: "Meeting note templates"
description: "A meeting template gives the summary model the sections and optional structured output skeleton with validated placeholders to follow for one meeting."
trigger_phrases:
  - "meeting note templates"
  - "meeting template"
  - "default meeting template"
  - "built-in templates"
  - "structured meeting template"
  - "output skeleton"
version: 1.0.0.0
---

# Meeting note templates

## 1. OVERVIEW

A meeting template gives the summary model the sections to follow for one meeting, as a prompt alone or as a prompt plus a structured output skeleton with placeholders.

A user picks a template in the template menu of a recording meeting or an eligible finished meeting showing its document. The user sets a default in the "Meeting notes" section of the "Meetings" pane of Settings or manages the same custom templates and read-only starters on the dedicated **Templates** page under Library in the sidebar. A Granola import does not show the finished-meeting template action. The Templates page shows the five built-in starters with their skeletons and keeps Auto prompt-only.

---

## 2. HOW IT WORKS

### Template definitions

`MeetingTemplates` holds the `MeetingTemplates.auto` definition, the `builtIns` list and the custom definitions built from `CustomMeetingTemplate` entries. Each `MeetingTemplateDefinition` carries an id, a title, an icon, a kind, a prompt body and an optional output `skeleton`. The five built-ins carry skeletons matching their existing headings; Auto has no skeleton. A `MeetingTemplateSnapshot` copies the id, the name, the kind, the prompt and the optional skeleton.

### Structured skeletons and placeholders

A custom template gains an optional `skeleton` string stored in `config.json` only when present, so prompt-only entries keep their existing shape. A skeleton is markdown with placeholders in the form `{{name}}`, where `name` matches `[a-z][a-z0-9_]*`. The escapes `{{{{` and `}}}}` render as literal `{{` and `}}` before placeholder matching, and lone braces stay literal. Placeholders are recognised only in the skeleton; the prompt stays verbatim.

The first pass registers six placeholders. The app fills `{{title}}`, `{{date}}` and `{{attendees}}` from the meeting title, start date and sanitised participant names, using the empty phrases "Untitled meeting", "Date not recorded" and "None noted.". The model fills `{{summary}}`, `{{action_items}}` and `{{decisions}}`, which stay visible in the skeleton block with a short model legend. Unknown, malformed, unclosed and over-16 KB skeletons fail validation in the editor and skip an imported entry; an empty or whitespace-only skeleton normalises to nil.

The placeholder registry, parser, validator, app-fill renderer, instruction composer and two invented fixture previews live in `meeting-template-skeleton.swift`. The preview makes no provider call and reads no meeting from the library.

### Resolution and storage

`resolveSnapshot` returns the requested template. When the request is empty or names the auto template, it uses the configured `defaultMeetingTemplateID` and falls back to auto. `resolveExactSnapshot` returns nil for an id that no longer resolves, and the app then reports that the template is gone. `MeetingTemplates.snapshot` reuses the id, the name, the prompt and the stored skeleton from the meeting record when a stored prompt or skeleton exists, and otherwise resolves the template by id. In this fork a stored prompt or skeleton is kept when only the name is missing. `MeetingRecord` carries `selectedTemplateSkeleton`, stored in the nullable `selected_template_skeleton` column; old rows read nil and stay prompt-only.

### Where the prompt and skeleton go

For a prompt-only template, `summaryInstructions` closes the system prompt with "Follow this note template exactly:" and the template prompt, byte-identical to before. For a structured template, the app substitutes the app placeholders and appends the skeleton block after the prompt block and output-language sentence: the skeleton instruction, the model placeholder legend and the rendered output skeleton. A skeleton-only template omits the prompt heading. An eligible recording meeting and a finished, non-processing meeting showing its document, other than a Granola import, show "Change template" with Command-T. The panel has an Auto row, a "Built-in templates" section, a "Custom templates" section when custom templates exist and a "Manage templates…" action that opens the Templates page. A pending choice changes "Regenerate summary" to "Apply template" with Command-R, and `applyMeetingTemplate` performs the re-summary. The default setting with the `meeting_template` id offers the auto template, the built-in templates and the custom templates.

The Templates page edits a template as blocks beside a live example. A pure reader splits the string that decides the note into a lead part and one block per level two or three heading outside a code fence. The lead and the blocks partition the string, so they join back byte for byte, and opening the page or switching between Blocks and Text writes nothing. A layout template reads its blocks from the layout and shows its whole prompt above them. A prompt only template reads its blocks from the prompt and shows its lead part as the whole note text. A lead part of a layout that holds words stands as its own first card named Top of the note, which cannot move. Each card edits its heading words and its body lines through the ranges the reader gives. A marker shared by every written line is not drawn in its card. It is written back unchanged, and a new written line gets the same marker.

The block list offers Summary, Decisions, Questions, Quotes, Numbers, Per person and Timeline, then the tags title, date and people. The tags insert their placeholders in a layout and rest dimmed in a template without one. A block is added by a click or Return on a palette row, by Add a block, or by dragging a palette row into the editor. A grip moves its card by drag, by its menu, or by the arrow keys. Remove offers Undo. The template name menu opens from the caret beside the name in the page bar. It lists the custom templates and the starters with the Default badge, then New template, Duplicate, Change icon, Move up, Move down and Delete…. The name edits in place in the page bar, and its errors stand under it. Text mode keeps the instructions editor, the heading helper, the output layout editor with its line numbers and errors, Insert placeholder, and the disclosure of what is sent to the model. Both modes edit the same draft. A text the layout document editor cannot hold unchanged refuses Blocks and is edited as text only.

The edges between the block list and the editor and between the editor and the example can be pulled. The block list stands between 160 and 280 points and the example between 240 and 560 points, each at its fluid standard until a width is chosen. The editor takes the rest and keeps at least 360 points. A pull changes the panel beside the edge and the editor only, names both widths in unzoomed points beside the pointer while the edge is held, and writes the chosen width on the release. The arrow keys step a focused edge by 8 points and VoiceOver names the panel and its width. A double click or the Reset width action forgets the chosen width. All templates share the two chosen widths. Under 900 points the example folds and its edge goes with it. Under 520 points the block list folds too.

The example is built from the draft alone. It starts on one of the two invented meetings, which fill the kinds with invented lines and say the model writes an own heading. The person can pick a recent meeting of this Mac. Its saved notes then fill the section under a heading of the same name, compared without case, and a block with no match says it is not in this meeting. No model runs for the example, and no note of a saved meeting is written into a template.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-core/meeting-templates.swift` | Shared | line 149: MeetingTemplates declares the auto template, the built-ins, the skeletons and the resolution rules |
| `native/sources/transcriber-core/meeting-template-skeleton.swift` | Shared | line 373: MeetingTemplateSkeleton owns the placeholder engine, validation, instruction block and fixture preview |
| `native/sources/native-app/meeting-summary-client.swift` | Shared | line 768: summaryInstructions places the prompt or the structured skeleton block in the summary instructions |
| `native/sources/native-app/controller.swift` | Handler | line 4495: createCustomMeetingTemplate stores a new template with its optional skeleton |
| `native/sources/native-app/meeting-detail-view.swift` | Handler | Covers the template menu on eligible recording and finished meetings |
| `native/sources/native-app/settings-definitions.swift` | Handler | Declares the `meeting_template` default setting |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-template-placeholder-tests.swift` | Automated test | Checks the placeholder grammar, escapes, app fill, model legend, validation errors, size limit and fixture previews |
| `native/tests/transcriber-tests/meeting-templates-default-fallback-tests.swift` | Automated test | Checks the resolution order, stored snapshot skeleton, built-in starter skeletons and duplicate and reorder logic |
| `native/tests/transcriber-tests/meeting-summary-client-tests.swift` | Automated test | Checks prompt-only instructions, structured block order, skeleton-only templates and language preservation |
| `native/tests/transcriber-tests/dictation-store-tests.swift` | Automated test | Checks `selected_template_skeleton` round trips through insert, summary update and transcript update |
| `native/tests/transcriber-tests/template-block-document-tests.swift` | Automated test | Checks the lossless round trip of every built-in template and of hostile text, plus the range edits |
| `native/tests/transcriber-tests/template-block-editor-tests.swift` | Automated test | Checks the panel folds, the example for invented and saved meetings, drag placement and the move announcement |
| `native/tests/transcriber-tests/template-panel-width-tests.swift` | Automated test | Checks the panel limits, the coupled fit over page widths and zoom steps, the readouts while pulling and the stored widths in their own store |

---

## 4. SOURCE METADATA

- Group: Summaries and templates
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `summaries-and-templates/meeting-templates.md`
- Origin: fork-changed (template-transfer-and-snapshot-fallback)

Related references:
- [templates-manager.md](templates-manager.md) - Templates manager
- [template-export-import.md](template-export-import.md) - Export and import templates
- [resummarize.md](resummarize.md) - Re-summarize a meeting
