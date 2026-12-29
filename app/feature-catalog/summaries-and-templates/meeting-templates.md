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

The Templates page edits a template as blocks beside a live example, with its template list standing at the left. The list leads with New template, then the offered unsaved draft when one stands in its kept file, then Yours with Meeting and Daily first among the person's own templates, then Built in. Each row shows the name, its block count and the Default badge. The page opens on the default template. A kept draft is offered with Continue and Discard and never opens by itself, and Discard asks on the row first. The list edge pulls between 180 and 304 points at a standard of 224 through the shared divider and keeps its width. A pure reader splits the string that decides the note into a lead part and one block per level two or three heading outside a code fence. The lead and the blocks partition the string, so they join back byte for byte, and opening the page or switching between Blocks and Text writes nothing. A layout template reads its blocks from the layout and shows its whole prompt above them. A prompt only template reads its blocks from the prompt and shows its lead part as the whole note text. The lead part of a layout stands as the head of the note: the filled title, date and people as chips at rest, and as plain text while it is edited. Each block edits its heading words and its body lines through the ranges the reader gives. A marker shared by every written line is not drawn in its block. It is written back unchanged, and a new written line gets the same marker.

A block at rest stands without a plate, as it stands in a note: its icon in the margin, its heading, plain words on what the section writes and a faint sample in its real form. Plate, grip, form, copy and remove show on hover, on keyboard focus and while the block is chosen. While chosen, the block shows its instruction as a field and its form as a menu of Text, Bullets and Checklist, which rewrites only the markers. A line that holds only a code reads as the plain words of its kind in Blocks, and the code stands unchanged in Text. Text no block understands stays as plain text blocks. The kinds Summary, Action items, Decisions, Questions, Quotes, Numbers, Per person and Timeline, and a blank block, stand in one menu with icon, name and one line, opened by the plus between two blocks and by Add a block. Inserting chooses the new block. A grip moves its block by drag, by its menu, or by the arrow keys, and copy duplicates a block after itself. Remove offers Undo. Duplicate keeps its button at the right of the page bar. Change icon, Move up, Move down, Start from a starter and Delete stand in Actions, beside Save, Import and Export. A starter shows its lock and Read-only beside its name. A template the command line made shows Made with AI and its date beside its name. The name edits in place in the page bar, and its errors stand under it. Text mode keeps the instructions editor, the heading helper, the output layout editor with its line numbers and errors, Insert placeholder, and the disclosure of what is sent to the model. Both modes edit the same draft. A text the layout document editor cannot hold unchanged refuses Blocks and is edited as text only.

The edge between the editor and the example can be pulled. The example stands between 240 and 560 points at its fluid standard until a width is chosen. The editor takes the rest and keeps at least 360 points. A pull changes the panel beside the edge and the editor only, names both widths in unzoomed points beside the pointer while the edge is held, and writes the chosen width on the release. The arrow keys step a focused edge by 8 points and VoiceOver names the panel and its width. A double click or the Reset width action forgets the chosen width. All templates share the chosen widths. Under 900 points in the editor area the example folds and its edge goes with it. The list keeps its least width at the smallest window.

`transcriber-cli templates list, get, check, create and update` stand beside the settings command, with `--json` on each. Check reads a JSON input of name, instructions and sections (kind, heading, instruction, form and length) and names every fault with its place, storing nothing. A chosen length replaces a recognized closing sentence of another length and adds its sentence when none stands, never deciding from words inside the instruction. Create refuses a name that stands. A name two of your templates share is refused by get and update with both ids, so pass the id. Update keeps a copy of the old version beside the config in `templates-backups/` and names it in its answer. There is no delete. Setting the default needs `--set-default`. Without `--yes` the printed confirmation command quotes a file path with spaces. A write with `--yes` goes through the relay the settings command uses while the app runs, so the open page shows the template at once, and a template being edited in the app is refused. The command verifies the stored template, and the default when asked, by the id the app returned. With the app closed the command writes one key of config.json with a backup and reads it back. A template it makes carries its command line origin and date, which an older build reads without the mark.

The example is built from the draft alone. It starts on one of the two invented meetings, which fill the kinds with invented lines and say the model writes an own heading. The person can pick a recent meeting of this Mac. Its saved notes then fill the section under a heading of the same name, compared without case, and a block with no match says it is not in this meeting. No model runs for the example, and no note of a saved meeting is written into a template.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-core/meeting-templates.swift` | Shared | line 173: MeetingTemplates declares the auto template, the built-ins, the skeletons and the resolution rules |
| `native/sources/transcriber-core/meeting-template-skeleton.swift` | Shared | line 373: MeetingTemplateSkeleton owns the placeholder engine, validation, instruction block and fixture preview |
| `native/sources/native-app/meeting-summary-client.swift` | Shared | line 775: summaryInstructions places the prompt or the structured skeleton block in the summary instructions |
| `native/sources/native-app/controller.swift` | Handler | line 4405: createCustomMeetingTemplate stores a new template with its optional skeleton |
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
| `native/tests/transcriber-tests/templates-command-tests.swift` | Automated test | Checks the list order, the opening on the default, every fault and length sentence of check, create and update with its copy, a shared name refused with both ids, a quoted file path, the refusal while edited and the live relay with its new id, each with its own config |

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
