// ───────────────────────────────────────────────────────────────
// MODULE: Templates State Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pictures of the states of Templates, for the screenshot reference. Every
// name, title and address in them is invented.
import AppKit
import TranscriberCore
import SwiftUI
@testable import TranscriberApp

@MainActor
enum TemplatesStateShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    static func screens() -> [Shot] {
        [
            page("57s-templates-starter",
                 "The one to one starter in Blocks mode, read only: its lead words as instructions above the cards of its layout with no grips, and the example beside them",
                 size: NSSize(width: 1440, height: 1500)) { fixture in
                let starter = MeetingTemplates.builtIns.first { $0.skeleton?.contains("## Commitments") == true }
                fixture.templatesRenderState = TemplatesPageRenderState(selection: starter?.id)
            },
            page("57t-templates-instructions-only",
                 "A template with instructions only: the empty layout says the instructions decide it, and the sample result lists the headings they ask for",
                 size: NSSize(width: 1225, height: 1300)) { fixture in
                var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.promptOnlyTemplate)
                draft.prompt = "## Lantern Budget\nKeep each point short.\n\n### Path Decision\nSay who decided."
                fixture.templatesRenderState = TemplatesPageRenderState(selection: SampleLibrary.promptOnlyTemplateID,
                                                                        draft: draft)
            },
            page("57u-templates-missing-name",
                 "A new template with instructions and no name: the header reads Unsaved with 1 error, Save rests and Cancel is live",
                 size: NSSize(width: 1225, height: 800)) { fixture in
                let draft = MeetingTemplatesPageLogic.Draft(prompt: "Summarize the decisions and who owns them.")
                fixture.templatesRenderState = TemplatesPageRenderState(draft: draft)
            },
            page("57v-templates-long-name",
                 "A template whose long name takes two lines beside its icon, above the default switch and the fields on one right edge",
                 size: NSSize(width: 860, height: 760)) { fixture in
                var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
                draft.name = longName
                fixture.templatesRenderState = TemplatesPageRenderState(selection: SampleLibrary.structuredTemplateID,
                                                                        draft: draft)
            },
            page("57w-templates-layout-hover",
                 "A line of the layout under the pointer: the plus and the six dot grip stand left of it, inside the edge",
                 size: tall) { fixture in
                fixture.templatesRenderState = open(editor: .init(hoveredBlockIndex: 2)) { _ in }
            },
            page("57w2-templates-layout-selection",
                 "A word of the layout selected: the formatting bar over it, without Ask or Improve",
                 size: tall) { fixture in
                let word = NotesEditorRenderState(selectionBubbleIndex: 1,
                                                  selectionBubbleRange: NSRange(location: 0, length: 4))
                fixture.templatesRenderState = open(editor: word) { _ in }
            },
            page("57w3-templates-layout-insert-menu",
                 "The insert menu of the layout: the placeholders by name before the block types",
                 size: tall) { fixture in
                fixture.templatesRenderState = open(editor: .init(slashIndex: 2)) { _ in }
            },
            opening("template-placeholder",
                    page("57w6-templates-insert-placeholder",
                         "The menu of Insert placeholder under its button and on its right edge: the six placeholders by name",
                         size: board) { fixture in
                        fixture.templatesRenderState = open { _ in }
                    }),
            page("57w7-templates-title-key-focus",
                 "The name of the template holding the caret after a key: the 2 point ring with its 2 point gap around the field",
                 size: board) { fixture in
                TranscriberFocusModality.shared.apply(input: .keyDown)
                fixture.templatesRenderState = open(focus: .title) { _ in }
            },
            page("57w4-templates-layout-one-error",
                 "One unknown placeholder: the notice with Remove line, the line marked in the document and the sample result asking to fix the layout",
                 size: tall) { fixture in
                fixture.templatesRenderState = open { $0.skeleton += "\n## Follow-up\n{{owner}}" }
            },
            page("57w5-templates-layout-text-focus",
                 "The layout shown as text and holding the caret, with an unknown placeholder: ring and error edge together over the numbered lines",
                 size: tall) { fixture in
                TranscriberFocusModality.shared.apply(input: .keyDown)
                var state = open(focus: .layout) { $0.skeleton += "\n## Follow-up\n{{owner}}" }
                state.showsRawLayout = true
                fixture.templatesRenderState = state
            },
            page("57x-templates-name-error",
                 "A template without a name after the jump: the red edge around the name and Enter a template name under it, on the line the name starts on",
                 size: board) { fixture in
                var state = open { $0.name = "" }
                state.showsNameError = true
                fixture.templatesRenderState = state
            },
            page("57y-templates-row-states",
                 "The structured template open in Blocks mode: the layout lines as cards above the example of the invented meeting",
                 size: board) { fixture in
                fixture.templatesRenderState = TemplatesPageRenderState(
                    selection: SampleLibrary.structuredTemplateID,
                    draft: MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate))
            },
            page("57y2-templates-row-drop",
                 "The Decisions card dragged over the structured template: the slot where it lands",
                 size: board) { fixture in
                var state = TemplatesPageRenderState(
                    selection: SampleLibrary.structuredTemplateID,
                    draft: MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate))
                state.dragCardIndex = 2
                state.dragInsertionIndex = 1
                state.dragOrigin = CGPoint(x: 100, y: 150)
                state.dragTranslation = CGSize(width: 430, height: 120)
                fixture.templatesRenderState = state
            },
            page("57z-templates-new-draft",
                 "A fresh draft: Untitled template, no error counted, Start from a starter under the name, Cancel live and Save resting",
                 size: board) { fixture in
                fixture.templatesRenderState = TemplatesPageRenderState(draft: .init())
            },
            page("57za-templates-long-layout",
                 "A layout of 40 lines with one of 90 characters that wraps in a narrow window: the document as high as its text, the broken line marked and no scroll bar inside it",
                 size: NSSize(width: 740, height: 2200)) { fixture in
                fixture.sidebarPresentation.update(isCompact: true)
                fixture.templatesRenderState = open { $0.skeleton = longLayout }
            },
            page("57zb-templates-three-errors",
                 "Three unknown placeholders: 3 errors in the header, 1 of 3 in the notice and each line marked in the document",
                 size: tall) { fixture in
                fixture.templatesRenderState = open { $0.skeleton = "# {{title}}\n{{owner}}\n{{mood}}\n## Summary\n{{summary}}\n{{room}}" }
            },
            withScrollBars(page("57zc-templates-many",
                 "Twenty custom templates behind the name menu: one of them open in Blocks mode while the page bar keeps its name whole",
                 size: board) { fixture in
                seedMany(fixture)
                fixture.templatesRenderState = TemplatesPageRenderState(selection: "sample-3")
            }),
            page("57zd-templates-imported", "The result of an import in one quiet notice with its close button",
                 size: board) { fixture in
                fixture.templatesRenderState = TemplatesPageRenderState(
                    selection: SampleLibrary.structuredTemplateID,
                    notice: .init(message: TranscriberController.importSummary(added: 1, updated: 1, skipped: 0),
                                  isError: false))
            },
            page("57zd2-templates-importing", "An import on its way: Importing… stands dimmed beside New",
                 size: board) { fixture in
                var state = TemplatesPageRenderState(selection: SampleLibrary.structuredTemplateID, isImporting: true)
                state.staysOnList = true
                fixture.templatesRenderState = state
            },
            page("57ze-templates-import-failed", "An import that failed: the notice in the failure tone with its close button",
                 size: board) { fixture in
                fixture.templatesRenderState = TemplatesPageRenderState(
                    selection: SampleLibrary.structuredTemplateID,
                    notice: .init(message: "Could not read the template file.", isError: true))
            },
            page("57zf-templates-actions", "The Actions panel open under the header for a custom template, with Move, Duplicate, Export and Delete",
                 size: board) { fixture in
                fixture.templatesRenderState = TemplatesPageRenderState(selection: SampleLibrary.structuredTemplateID,
                                                                        opensActions: true)
            },
            page("57zg-templates-icon-picker", "The icon grid open under the icon button with the present icon marked",
                 size: board) { fixture in
                fixture.templatesRenderState = TemplatesPageRenderState(selection: SampleLibrary.structuredTemplateID,
                                                                        opensIconPicker: true)
            },
            page("57zh-templates-list-one-column",
                 "No template open at 150 percent zoom: the caret beside where a name will stand, New template at the right of the bar and the first template invitation on its board",
                 size: NSSize(width: 1225, height: 800), zoom: .percent150) { fixture in
                fixture.templatesRenderState = TemplatesPageRenderState()
            },
            page("57zi-templates-rest-short", "An open template at rest in the short window: one document, no mode switch",
                 size: NSSize(width: 1410, height: 690)) { fixture in
                fixture.templatesRenderState = open { _ in }
            },
            page("57zi2-templates-rest-150",
                 "An open template at 150 percent zoom in the usual window, the sample result under the layout",
                 size: NSSize(width: 1440, height: 2000), zoom: .percent150) { fixture in
                fixture.templatesRenderState = open { _ in }
            },
            page("57zj-templates-auto", "The starter Auto: one notice in the form of the other starters says what it is for",
                 size: board) { fixture in
                fixture.templatesRenderState = TemplatesPageRenderState(selection: MeetingTemplates.autoID)
            },
            page("57zk-templates-leave-min", "The leave question at the 520 point minimum window: the buttons stand under the text",
                 size: NSSize(width: 520, height: 760)) { fixture in
                fixture.sidebarPresentation.update(isCompact: true)
                var state = open { $0.prompt += " Flag open questions." }
                state.pendingSelection = SampleLibrary.promptOnlyTemplateID
                fixture.templatesRenderState = state
            },
            page("57zl-templates-narrow", "An open template in one column: Back, the document and the sample result under the layout",
                 size: NSSize(width: 740, height: 1700)) { fixture in
                fixture.sidebarPresentation.update(isCompact: true)
                fixture.templatesRenderState = open { _ in }
            },
            page("57zn-templates-save-failed", "A save that failed: the reason under the name in the error ink, and the draft still open",
                 size: board) { fixture in
                var state = open { $0.prompt += " Flag open questions." }
                state.saveError = "Could not save the template to config.json."
                fixture.templatesRenderState = state
            },
            page("templates-1", "The drawing: Client call edited as blocks beside the Brennix Labs onboarding example, the Next steps card chosen",
                 size: NSSize(width: 1120, height: 660)) { fixture in
                seedDrawingTemplate(fixture)
                fixture.templatesRenderState = drawingState()
            },
            page("templates-blocks-editing", "Client call edited as blocks beside its example, the Next steps card chosen",
                 size: NSSize(width: 1120, height: 660)) { fixture in
                seedDrawingTemplate(fixture)
                fixture.templatesRenderState = drawingState()
            },
            page("templates-2", "The drawing: the Next steps card dragged, its source dimmed, the drop slot where it lands",
                 size: NSSize(width: 1120, height: 660)) { fixture in
                seedDrawingTemplate(fixture)
                var state = drawingState()
                state.chosenBlockIndex = nil
                state.dragCardIndex = 2
                state.dragInsertionIndex = 1
                state.dragOrigin = CGPoint(x: 100, y: 140)
                state.dragTranslation = CGSize(width: 560, height: 167)
                fixture.templatesRenderState = state
            },
            page("templates-blocks-dragging", "The Next steps card dragged over the editor, with the ghost at the pointer",
                 size: NSSize(width: 1120, height: 660)) { fixture in
                seedDrawingTemplate(fixture)
                var state = drawingState()
                state.chosenBlockIndex = nil
                state.dragCardIndex = 2
                state.dragInsertionIndex = 1
                state.dragOrigin = CGPoint(x: 100, y: 140)
                state.dragTranslation = CGSize(width: 560, height: 167)
                fixture.templatesRenderState = state
            },
            page("templates-3", "The pointer between blocks: the insert row stands open where a block can be added",
                 size: NSSize(width: 1120, height: 660)) { fixture in
                seedDrawingTemplate(fixture)
                var state = drawingState()
                state.openInsertIndex = 1
                fixture.templatesRenderState = state
            },
            page("templates-blocks-hint", "The insert row between blocks, where the plus opens the menu of kinds",
                 size: NSSize(width: 1120, height: 660)) { fixture in
                seedDrawingTemplate(fixture)
                var state = drawingState()
                state.openInsertIndex = 1
                fixture.templatesRenderState = state
            },
            page("templates-blocks-starter", "The one to one starter read only in Blocks mode: no grips, its lead words as instructions, the example invented",
                 size: NSSize(width: 1440, height: 1000)) { fixture in
                let starter = MeetingTemplates.builtIns.first { $0.skeleton?.contains("## Commitments") == true }
                fixture.templatesRenderState = TemplatesPageRenderState(selection: starter?.id)
            },
            page("templates-blocks-text", "Client call in Text mode: the instructions and the stored layout as text, the example still beside them",
                 size: NSSize(width: 1440, height: 1000)) { fixture in
                seedDrawingTemplate(fixture)
                var state = drawingState()
                state.blocksMode = .text
                fixture.templatesRenderState = state
            },
            page("templates-blocks-empty", "A new empty template: the whole note empty above Add a block, with the line that invites a drag",
                 size: NSSize(width: 1120, height: 660)) { fixture in
                fixture.templatesRenderState = TemplatesPageRenderState(draft: .init())
            },
            page("templates-blocks-folded", "The page under the two column breakpoint: the example folds behind its button in the page bar",
                 size: NSSize(width: 800, height: 660)) { fixture in
                fixture.sidebarPresentation.update(isCompact: true)
                seedDrawingTemplate(fixture)
                fixture.templatesRenderState = drawingState()
            },
            page("templates-blocks-folded-small", "The page under the small breakpoint: the block list folds into Add a block and the editor stands alone",
                 size: NSSize(width: 500, height: 660)) { fixture in
                fixture.sidebarPresentation.update(isCompact: true)
                seedDrawingTemplate(fixture)
                fixture.templatesRenderState = drawingState()
            },
            page("templates-blocks-150", "Client call in Blocks mode at 150 percent zoom in a wide window",
                 size: NSSize(width: 1440, height: 900), zoom: .percent150) { fixture in
                seedDrawingTemplate(fixture)
                fixture.templatesRenderState = drawingState()
            },
            page("templates-blocks-40", "A template of 40 blocks: the list and the page bar stay while the editor and the example scroll together",
                 size: NSSize(width: 1120, height: 660)) { fixture in
                seedManyBlocksTemplate(fixture)
                fixture.templatesRenderState = TemplatesPageRenderState(selection: "drawing-many-blocks")
            },
            page("templates-panels-pulling", "The drawing: the example edge pulled wider, the edge bright and its two widths beside the pointer",
                 size: NSSize(width: 1120, height: 660)) { fixture in
                seedDrawingTemplate(fixture)
                var state = drawingState()
                state.previewExampleWidth = 296
                state.previewHeldY = 433
                fixture.templatesRenderState = state
            },
            page("templates-panels-pulling-blocks", "The list edge pulled wider, the edge bright and its width beside the pointer",
                 size: NSSize(width: 1120, height: 660)) { fixture in
                seedDrawingTemplate(fixture)
                var state = drawingState()
                state.previewLibraryWidth = 260
                state.previewHeldY = 433
                fixture.templatesRenderState = state
            },
            page("templates-panels-rest", "Both panel edges at rest, each with its grip mark at the middle of the edge",
                 size: NSSize(width: 1120, height: 660)) { fixture in
                seedDrawingTemplate(fixture)
                fixture.templatesRenderState = drawingState()
            },
            page("templates-panels-899", "Under the two column breakpoint the example folds behind its button and its edge goes with it",
                 size: NSSize(width: 899, height: 660)) { fixture in
                fixture.sidebarPresentation.update(isCompact: true)
                seedDrawingTemplate(fixture)
                fixture.templatesRenderState = drawingState()
            },
            page("templates-panels-520", "At the small breakpoint the block list still stands with its edge and the editor beside it",
                 size: NSSize(width: 520, height: 760)) { fixture in
                fixture.sidebarPresentation.update(isCompact: true)
                seedDrawingTemplate(fixture)
                fixture.templatesRenderState = drawingState()
            },
            page("templates-panels-1920", "The three panels in a wide window, the editor taking the room the standards leave",
                 size: NSSize(width: 1920, height: 660)) { fixture in
                seedDrawingTemplate(fixture)
                fixture.templatesRenderState = drawingState()
            },
            page("templates-panels-pulling-150", "The example edge pulled at 150 percent zoom, its widths still in unzoomed points",
                 size: NSSize(width: 1920, height: 900), zoom: .percent150) { fixture in
                seedDrawingTemplate(fixture)
                var state = drawingState()
                state.previewExampleWidth = 296
                state.previewHeldY = 433
                fixture.templatesRenderState = state
            },
            page("templates-panels-200", "Client call at 200 percent zoom in a wide window, the panels at their unzoomed widths grown",
                 size: NSSize(width: 2240, height: 1000), zoom: .percent200) { fixture in
                seedDrawingTemplate(fixture)
                fixture.templatesRenderState = drawingState()
            },
            page("templates-b-1", "Version A at rest: Meeting open on the default, the Action items block hovered with its plate and actions, the list at the left and the example beside the blocks",
                 size: NSSize(width: 1440, height: 900)) { fixture in
                seedMeetingB(fixture)
                fixture.templatesRenderState = meetingBState(hovered: 1)
            },
            page("templates-b-2", "Version A editing: the Action items block chosen with its instruction field and form, the list at the left",
                 size: NSSize(width: 1440, height: 900)) { fixture in
                seedMeetingB(fixture)
                var state = meetingBState(chosen: 1)
                var draft = state.draft
                let skeleton = (draft?.skeleton ?? "").replacingOccurrences(
                    of: "List each task and who will do it.",
                    with: "List each task, who will do it and any deadline mentioned. Keep each point to one line.")
                draft?.skeleton = skeleton
                state.draft = draft
                fixture.templatesRenderState = state
            },
            opening("template-block-insert-1",
                    page("templates-b-5", "Version A insert: the plus between Summary and Action items with the menu of kinds, icon, name and one line",
                         size: NSSize(width: 1440, height: 900)) { fixture in
                        seedMeetingB(fixture)
                        fixture.templatesRenderState = meetingBState(insertOpen: 1)
                    }),
            page("templates-made-with-ai", "A template the command line made, Made with AI and its date beside the name: the unsaved draft offered in the list with Continue and Discard, the page open on the weekly template",
                 size: NSSize(width: 1440, height: 900)) { fixture in
                seedMadeWithAI(fixture)
                fixture.templatesRenderState = madeWithAIState()
            },
            page("templates-b-starter", "The one to one starter read only: its lock and Read-only beside the name, no grips and no actions on its blocks",
                 size: NSSize(width: 1440, height: 900)) { fixture in
                seedMeetingB(fixture)
                let starter = MeetingTemplates.builtIns.first { $0.skeleton?.contains("## Commitments") == true }
                fixture.templatesRenderState = TemplatesPageRenderState(selection: starter?.id)
            },
            page("templates-b-1-150", "Version A at rest at 150 percent zoom in a wide window",
                 size: NSSize(width: 2240, height: 1000), zoom: .percent150) { fixture in
                seedMeetingB(fixture)
                fixture.templatesRenderState = meetingBState(hovered: 1)
            },
            page("templates-b-smallest", "Version A at the smallest window: the list keeps its least width, the example folds behind its button and nothing overlaps",
                 size: NSSize(width: 520, height: 760)) { fixture in
                fixture.sidebarPresentation.update(isCompact: true)
                seedMeetingB(fixture)
                fixture.templatesRenderState = meetingBState(hovered: 1)
            },
            page("templates-b-text", "Version A in Text mode: the whole instructions and layout as stored text, codes standing in Text alone",
                 size: NSSize(width: 1440, height: 900)) { fixture in
                seedMeetingB(fixture)
                var state = meetingBState()
                state.blocksMode = .text
                fixture.templatesRenderState = state
            },
            page("templates-b-discard", "The offered unsaved draft asking before it is discarded, the page open on the default template",
                 size: NSSize(width: 1440, height: 900)) { fixture in
                seedMadeWithAI(fixture)
                var state = madeWithAIState()
                state.confirmsKeptDraftDiscard = true
                fixture.templatesRenderState = state
            },
            page("templates-b-continued", "An unsaved draft continued from the list, edited beside the example with Unsaved and its bordered Save",
                 size: NSSize(width: 1440, height: 900)) { fixture in
                seedMadeWithAI(fixture)
                var state = madeWithAIState()
                state.keptDraft = nil
                var draft = state.draft
                draft?.prompt += " Keep it warm."
                state.draft = draft
                fixture.templatesRenderState = state
            },
            page("templates-b-drag", "The Action items card dragged by its grip, its source dimmed, the ghost at the pointer and the drop slot where it lands",
                 size: NSSize(width: 1440, height: 900)) { fixture in
                seedMeetingB(fixture)
                var state = meetingBState()
                state.dragCardIndex = 1
                state.dragInsertionIndex = 2
                state.dragOrigin = CGPoint(x: 100, y: 140)
                state.dragTranslation = CGSize(width: 560, height: 167)
                fixture.templatesRenderState = state
            },
            page("templates-b-undo", "A removed block under the page bar with its Undo, the note standing with two blocks",
                 size: NSSize(width: 1440, height: 900)) { fixture in
                seedMeetingB(fixture)
                var state = meetingBState()
                var draft = state.draft
                let skeleton = (draft?.skeleton ?? "").replacingOccurrences(
                    of: "\n\n## Decisions\n- List what the team agreed on.\n", with: "\n")
                draft?.skeleton = skeleton
                state.draft = draft
                state.showsBlockRemovedUndo = true
                fixture.templatesRenderState = state
            },
            page("templates-b-hover", "A hovered list row in the standing list and the head of the note hovered under the pointer",
                 size: NSSize(width: 1440, height: 900)) { fixture in
                seedMeetingB(fixture)
                var state = meetingBState(hovered: 1)
                state.hoveredLibraryRowID = dailyB.id
                state.hoveredTopChips = true
                fixture.templatesRenderState = state
            },
            opening("template-block-insert-1",
                    page("templates-b-menu-row", "Version A insert menu with the Decisions row held selected under the pointer",
                         size: NSSize(width: 1440, height: 900)) { fixture in
                        seedMeetingB(fixture)
                        var state = meetingBState(insertOpen: 1)
                        state.insertMenuSelectedID = "add-decisions"
                        fixture.templatesRenderState = state
                    }),
            page("templates-b-1920", "Version A at rest in a wide window, 1920 points across",
                 size: NSSize(width: 1920, height: 900)) { fixture in
                seedMeetingB(fixture)
                fixture.templatesRenderState = meetingBState(hovered: 1)
            },
        ]
    }

    private static let board = NSSize(width: 1440, height: 900)
    /// The width of the board, high enough to hold the layout of an open template.
    private static let tall = NSSize(width: 1440, height: 1300)
    private static let longName = "Quarterly planning and retrospective review for the whole product team"

    /// The template of the approved drawings, stored and the default, as the drawings show it:
    /// three sections whose written lines carry the markers the cards hide, under one
    /// instruction for the whole note.
    private static let drawingTemplate = CustomMeetingTemplate(
        id: "drawing-client-call",
        name: "Client call",
        prompt: "Use short sentences. Name each speaker.",
        icon: "message.fill",
        skeleton: "## Needs\n- Use the client’s words to describe each request.\n\n"
            + "## Answers\n- Name the person who gave each answer.\n\n"
            + "## Next steps\n- [ ] Give each task an owner and a due date. "
            + "Use the date that was said in the call.\n")

    private static func drawingDraft() -> MeetingTemplatesPageLogic.Draft {
        MeetingTemplatesPageLogic.Draft(template: drawingTemplate)
    }

    /// Stores the drawing template as the default, so the page opens on it clean.
    private static func seedDrawingTemplate(_ fixture: Fixture) {
        _ = fixture.controller.updateConfig {
            $0.customMeetingTemplates = [
                SampleLibrary.promptOnlyTemplate, SampleLibrary.structuredTemplate, drawingTemplate,
            ]
            $0.defaultMeetingTemplateID = drawingTemplate.id
        }
    }

    /// Stores a template of 40 blocks, so the picture can measure the long column.
    private static func seedManyBlocksTemplate(_ fixture: Fixture) {
        let skeleton = (1...40).map { "## Section \($0)\n- Line for section \($0)." }
            .joined(separator: "\n\n") + "\n"
        let template = CustomMeetingTemplate(
            id: "drawing-many-blocks",
            name: "Many blocks",
            prompt: "Use short sentences. Name each speaker.",
            icon: "message.fill",
            skeleton: skeleton)
        _ = fixture.controller.updateConfig {
            $0.customMeetingTemplates = [template]
            $0.defaultMeetingTemplateID = template.id
        }
    }

    /// The invented meeting of the approved drawings, with the notes its sections show.
    private static let drawingMeeting = TemplateBlockExampleMeeting(
        id: -1,
        title: "Brennix Labs onboarding",
        dateLabel: "08.12.2026 at 10:30",
        lengthLabel: "35 min",
        notes: "## Needs\n- Training before Christmas\n- One account per person\n\n"
            + "## Answers\n- **Jordan** offered training on Tuesday.\n"
            + "- **Sam** said the accounts were ready.\n\n"
            + "## Next steps\n- [ ] Book the first training · 15.12.2026 · JV\n"
            + "- [ ] Send the account list · 11.12.2026 · SO\n")

    /// The drawing state at rest: Client call open, its example on the invented meeting and the
    /// Next steps card chosen.
    private static func drawingState() -> TemplatesPageRenderState {
        var state = TemplatesPageRenderState(selection: "drawing-client-call", draft: drawingDraft())
        state.exampleChoice = .saved(meetingID: -1)
        state.exampleOverride = drawingMeeting
        state.chosenBlockIndex = 2
        state.staysOnList = true
        return state
    }

    /// The template of drawing version A, stored and the default: an instructions line, the
    /// filled head of the note, then three blocks whose written lines carry the markers the
    /// blocks hide.
    private static let meetingB = CustomMeetingTemplate(
        id: "drawing-meeting",
        name: "Meeting",
        prompt: "Summarize the meeting using the sections below.",
        icon: "doc.text.fill",
        skeleton: "# {{title}}\n\nDate: {{date}}\nAttendees: {{attendees}}\n\n"
            + "## Summary\nSum up the main points in a few sentences.\n\n"
            + "## Action items\n- [ ] List each task and who will do it.\n\n"
            + "## Decisions\n- List what the team agreed on.\n")

    private static let dailyB = CustomMeetingTemplate(
        id: "drawing-daily",
        name: "Daily",
        prompt: "Write the day in a few lines.\n\n## Summary\nWrite a short overview of the day.\n\n## Decisions\n- List what was agreed.\n\n## Next steps\n- [ ] List each task with its owner.",
        icon: "calendar")

    /// Stores the version A templates with Meeting as the default, so the page opens on it.
    private static func seedMeetingB(_ fixture: Fixture) {
        _ = fixture.controller.updateConfig {
            $0.customMeetingTemplates = [dailyB, meetingB]
            $0.defaultMeetingTemplateID = meetingB.id
        }
    }

    /// The invented meeting of drawing version A, with the notes its sections show.
    private static let meetingBMeeting = TemplateBlockExampleMeeting(
        id: -2,
        title: "Halvik launch",
        dateLabel: "10.12.2026 9:53",
        lengthLabel: "25m",
        notes: "## Summary\nThe team agreed on a launch date for the Halvik store. Only the screenshots still need work.\n\n"
            + "## Action items\n- [ ] Avery to update the screenshots\n- [ ] Sam to send the preview to Halvik\n\n"
            + "## Decisions\n- Launch the store on Friday.\n- Keep the current prices.")

    private static func meetingBState(hovered: Int? = nil, chosen: Int? = nil, insertOpen: Int? = nil) -> TemplatesPageRenderState {
        var state = TemplatesPageRenderState(
            selection: meetingB.id, draft: MeetingTemplatesPageLogic.Draft(template: meetingB))
        state.exampleChoice = .saved(meetingID: -2)
        state.exampleOverride = meetingBMeeting
        state.hoveredBlockIndex = hovered
        state.chosenBlockIndex = chosen
        state.openInsertIndex = insertOpen
        return state
    }

    /// A template the command line made for the weekly update, with its origin and date.
    private static let weeklyB = CustomMeetingTemplate(
        id: "drawing-weekly",
        name: "Weekly client update",
        prompt: "Write a short update for the client. Use plain language.\n\n"
            + "## Progress\nSummarize what changed for the client this week.\n\n"
            + "## Decisions\n- List what the team agreed on.\n\n"
            + "## Open questions\n- List questions that still need answers.\n\n"
            + "## Next steps\n- [ ] List each task with its owner and due date.",
        icon: "doc.text.fill",
        origin: .commandLine,
        commandLineCreatedAt: "2026-12-10T12:00:00Z")

    private static func seedMadeWithAI(_ fixture: Fixture) {
        _ = fixture.controller.updateConfig {
            $0.customMeetingTemplates = [dailyB, weeklyB, meetingB]
            $0.defaultMeetingTemplateID = meetingB.id
        }
    }

    private static func madeWithAIState() -> TemplatesPageRenderState {
        var state = TemplatesPageRenderState(
            selection: weeklyB.id, draft: MeetingTemplatesPageLogic.Draft(template: weeklyB))
        state.exampleChoice = .saved(meetingID: -3)
        state.exampleOverride = TemplateBlockExampleMeeting(
            id: -3, title: "Halvik launch", dateLabel: "10.12.2026 9:53", lengthLabel: "25m",
            notes: "## Progress\nThe Halvik store is ready for review. All product pages now show the new photos.\n\n"
                + "## Decisions\n- Launch the store on Friday.\n- Keep the current prices.\n\n"
                + "## Open questions\n- Who will approve the final screenshots?\n\n"
                + "## Next steps\n- [ ] Avery to update the screenshots today\n- [ ] Sam to send the preview by Friday")
        state.keptDraft = TemplatesDraftKeeper.KeptDraft(
            selection: weeklyB.id, id: nil, name: "Weekly client update",
            prompt: "Write a short update for the client.", icon: "doc.text.fill", skeleton: "",
            draftDefault: nil, showsRawLayout: false, narrowShowsDetail: true, stored: nil)
        return state
    }

    /// 40 lines, the third one long enough to wrap in a narrow window and the fourth one wrong.
    private static let longLayout: String = {
        let long = "Write down what was agreed, who asked for it, and which open point still needs an answer now."
        let rest = (1...36).map { $0 % 3 == 1 ? "## Part \($0 / 3 + 1)" : ($0 % 3 == 2 ? "Notes on this part" : "") }
        return (["# {{title}}", "Date: {{date}}", long, "{{owner}}"] + rest).joined(separator: "\n")
    }()

    /// The structured template open as a draft with `change` made to it.
    private static func open(focus: TemplatesPageRenderState.Field? = nil,
                             editor: NotesEditorRenderState? = nil,
                             _ change: (inout MeetingTemplatesPageLogic.Draft) -> Void) -> TemplatesPageRenderState {
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        change(&draft)
        var state = TemplatesPageRenderState(selection: SampleLibrary.structuredTemplateID, draft: draft,
                                             editor: editor, focus: focus)
        // The document states these shots draw stand in Text mode, where the layout editor is.
        state.blocksMode = .text
        return state
    }

    private static func seedMany(_ fixture: Fixture) {
        _ = fixture.controller.updateConfig {
            $0.customMeetingTemplates = (1...20).map { index in
                CustomMeetingTemplate(id: "sample-\(index)",
                                      name: index == 2 || index == 9 ? "\(longName) \(index)" : "Project review \(index)",
                                      prompt: "Keep each point short.",
                                      skeleton: index.isMultiple(of: 2) ? "## Summary\n{{summary}}" : nil)
            }
            $0.defaultMeetingTemplateID = "sample-1"
        }
    }

    private static func page(_ name: String, _ state: String, size: NSSize, zoom: TranscriberZoomStep? = nil,
                             prepare: @escaping (Fixture) -> Void) -> Shot {
        Shot(name: name, state: state, size: size, zoom: zoom, prepare: { fixture in
            // A panel left open by the shot before would hang over this one.
            TranscriberCustomPanelHost.shared.close(notify: false)
            // A caret draws its ring only after a key, so every shot starts from the pointer.
            TranscriberFocusModality.shared.apply(input: .leftMouseDown)
            fixture.seedTemplates()
            prepare(fixture)
            fixture.show(.templates)
        }, view: { $0.dashboard })
    }

    /// Draws the scroll bars that always show, as with a mouse, so the picture holds them. A
    /// picture taken off screen paints no scroller, so the knob is drawn from the scroll view.
    private static func withScrollBars(_ shot: Shot) -> Shot {
        var shot = shot
        shot.terms.showsScrollBars = true
        shot.afterLayout = { _, window in
            // The sidebar's own list starts on the window's left edge and is passed by.
            ShotScrollKnob.lay(over: window) {
                $0.convert($0.bounds, to: nil).minX > window.frame.width / 10
            }
        }
        return shot
    }

    /// A picture taken off screen paints no scroller, so this draws the knob in the room the page's
    /// own scroll view keeps for it. It reads that view as it is captured, and draws nothing where
    /// all of the page is in sight.
    final class ShotScrollKnob: NSView {
        private weak var scroll: NSScrollView?

        /// Lays a knob on every scroll view of the window that `picks` takes.
        static func lay(over window: NSWindow, where picks: (NSScrollView) -> Bool) {
            func scrolls(_ view: NSView) -> [NSScrollView] {
                (view as? NSScrollView).map { [$0] } ?? view.subviews.flatMap(scrolls)
            }
            for scroll in window.contentView.map(scrolls) ?? [] where picks(scroll) {
                let knob = ShotScrollKnob(frame: scroll.bounds)
                knob.scroll = scroll
                scroll.addSubview(knob, positioned: .above, relativeTo: nil)
            }
        }

        override var isFlipped: Bool { true }

        override func draw(_ dirtyRect: NSRect) {
            guard let scroll, let document = scroll.documentView else { return }
            let seen = scroll.contentView.bounds
            let length = document.frame.height
            guard length > seen.height + 1 else { return }
            let room = NSScroller.scrollerWidth(for: .regular, scrollerStyle: .legacy)
            let height = bounds.height * seen.height / length
            let offset = document.isFlipped ? seen.origin.y : length - seen.maxY
            let travelled = min(1, max(0, offset / (length - seen.height)))
            let knob = NSRect(x: bounds.width - room, y: (bounds.height - height) * travelled,
                              width: room, height: height).insetBy(dx: room / 4, dy: 2)
            NSColor(white: 1, alpha: 0.3).setFill()
            NSBezierPath(roundedRect: knob, xRadius: knob.width / 2, yRadius: knob.width / 2).fill()
        }
    }

    /// Opens the menu of one trigger once the page stands, so it hangs where its button is.
    private static func opening(_ itemID: String, _ shot: Shot) -> Shot {
        var shot = shot
        shot.afterLayout = { _, window in
            _ = TranscriberMenuTriggerRegistry.shared.open(matching: { $0 == itemID }, in: window)
        }
        return shot
    }

    static func components() -> [Shot] {
        [
            gallery("sample-notes-preview-long", "The sample card with long tasks, long names and five people: tasks wrap, the chips on their first line",
                    width: 620),
            gallery("sample-notes-preview-narrow", "The same card under 480 points: the chips stand under their task", width: 420),
        ]
    }

    private static func gallery(_ name: String, _ state: String, width: CGFloat) -> Shot {
        Shot(name: name, state: state, fitWidth: width + 40, view: { _ in
            AnyView(TranscriberSampleNotesPreview(content: longSample)
                .frame(width: rem(width))
                .padding(rem(20))
                .background(TranscriberTheme.backgroundBase))
        }, canvas: .sheet)
    }

    /// The gallery sample in the section order the page draws, which the convenience init does
    /// not keep: Summary, Action items, Decisions.
    private static let longSample = SampleNotesContent(
        title: "Pilot planning", date: "14 October 2026",
        attendees: ["Nila Venn", "Tomi Dax", "Oda Lund", "Bartholomew Quillfeather", "Ines Marr"],
        sections: [
            SampleNotesSection(heading: "Summary",
                               blocks: [.text("The team agreed to begin with five pilot groups and to keep the present welcome flow.")]),
            SampleNotesSection(heading: "Action items", blocks: [.actionItems([
                SampleNotesActionItem(title: "Write the invitation for the five pilot groups and ask each of them for one contact who can answer questions during the first two weeks",
                                      owner: "Bartholomew Quillfeather", due: "17 Oct"),
                SampleNotesActionItem(title: "Book the review", owner: "Nila Venn", due: "20 Oct", isChecked: true),
                SampleNotesActionItem(title: "Share the notes", owner: nil, due: nil),
            ])]),
            SampleNotesSection(heading: "Decisions",
                               blocks: [.decisions(["Start with five pilot groups", "Keep the present welcome flow until the first review"])]),
        ])
}

private extension TranscriberFocusModality {
    /// Reports a click, or a Tab for `.keyDown`, as the window's own event monitor would.
    func apply(input type: NSEvent.EventType) {
        let event = type == .keyDown
            ? NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: [], timestamp: 0, windowNumber: 0,
                               context: nil, characters: "\t", charactersIgnoringModifiers: "\t", isARepeat: false,
                               keyCode: TranscriberFocusModalityLogic.tabKeyCode)
            : NSEvent.mouseEvent(with: type, location: .zero, modifierFlags: [], timestamp: 0, windowNumber: 0,
                                 context: nil, eventNumber: 0, clickCount: 1, pressure: 1)
        if let event { apply(event, responder: .control) }
    }
}
