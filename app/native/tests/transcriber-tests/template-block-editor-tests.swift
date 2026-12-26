// ───────────────────────────────────────────────────────────────
// MODULE: Template Block Editor Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import Observation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@Suite("Template block editor")
struct TemplateBlockEditorTests {
    private var planningChoice: TemplateBlockExampleChoice {
        .invented(fixtureID: "fixture-planning-session")
    }

    @Test("the fluid roles take their shares between their limits")
    func fluidRoles() {
        #expect(TranscriberFluidLength.blockColumn.minimum == 160)
        #expect(TranscriberFluidLength.blockColumn.maximum == 180)
        #expect(TranscriberFluidLength.blockColumn.share == 0.2)
        #expect(TranscriberFluidLength.exampleColumn.minimum == 284)
        #expect(TranscriberFluidLength.exampleColumn.maximum == 344)
        #expect(TranscriberFluidLength.exampleColumn.share == 0.375)
        #expect(TranscriberFluidLength.blockColumn.points(width: 1120, factor: 1) == 180)
        #expect(TranscriberFluidLength.blockColumn.points(width: 760, factor: 1) == 160)
        #expect(TranscriberFluidLength.exampleColumn.points(width: 1120, factor: 1) == 344)
        #expect(TranscriberFluidLength.exampleColumn.points(width: 760, factor: 1) == 285)
    }

    @Test("three panels stand from the two column breakpoint and the palette folds under 520")
    func panelFolds() {
        let wide = TemplateBlocksLogic.panels(width: 1225, mode: .blocks, factor: 1)
        #expect(wide.showsPalette)
        #expect(wide.showsExampleInline)
        let below900 = TemplateBlocksLogic.panels(width: 899, mode: .blocks, factor: 1)
        #expect(below900.showsPalette)
        #expect(!below900.showsExampleInline)
        #expect(TemplateBlocksLogic.panels(width: 900, mode: .blocks, factor: 1).showsExampleInline)
        #expect(!TemplateBlocksLogic.panels(width: 519, mode: .blocks, factor: 1).showsPalette)
        #expect(TemplateBlocksLogic.panels(width: 520, mode: .blocks, factor: 1).showsPalette)
        #expect(!TemplateBlocksLogic.panels(
            width: 1349, mode: .blocks, factor: 1.5).showsExampleInline)
        #expect(TemplateBlocksLogic.panels(
            width: 1350, mode: .blocks, factor: 1.5).showsExampleInline)
        #expect(!TemplateBlocksLogic.panels(
            width: 779, mode: .blocks, factor: 1.5).showsPalette)
        let textMode = TemplateBlocksLogic.panels(width: 1225, mode: .text, factor: 1)
        #expect(!textMode.showsPalette)
        #expect(textMode.showsExampleInline)
    }

    @Test("the sweep of widths and zooms keeps every panel rule")
    func panelSweep() {
        for factor in [1.0, 1.5, 2.0] {
            for width in stride(from: 417.0, through: 1920.0, by: 37.0) {
                let zoomed = width * factor
                let panels = TemplateBlocksLogic.panels(width: zoomed, mode: .blocks, factor: factor)
                #expect(panels.showsExampleInline == (width >= 900), "width \(width) at \(factor)x")
                #expect(panels.showsPalette == (width >= 520), "width \(width) at \(factor)x")
            }
        }
    }

    @Test("the block count reads in words")
    func blockCountWords() {
        #expect(TemplateBlocksLogic.blockCountText(0) == "0 blocks")
        #expect(TemplateBlocksLogic.blockCountText(1) == "1 block")
        #expect(TemplateBlocksLogic.blockCountText(40) == "40 blocks")
    }

    @Test("a layout decides the source and an unreadable text refuses Blocks")
    func sourceRules() {
        #expect(TemplateBlocksLogic.hasLayout(skeleton: "## Summary\n{{summary}}"))
        #expect(!TemplateBlocksLogic.hasLayout(skeleton: ""))
        #expect(!TemplateBlocksLogic.hasLayout(skeleton: "  \n "))
        #expect(TemplateBlocksLogic.unavailableReason(source: "## Summary\nText.\n") == nil)
        #expect(TemplateBlocksLogic.unavailableReason(source: "") == nil)
        #expect(TemplateBlocksLogic.unavailableReason(source: "Mixed\r\nline\nendings") != nil)
        #expect(TemplateBlocksLogic.unavailableReason(source: "A null\0 character") != nil)
    }

    @Test("Return adds a block after the chosen card or at the end")
    func returnPlacement() {
        #expect(TemplateBlocksLogic.returnInsertIndex(chosen: 0, count: 3) == 1)
        #expect(TemplateBlocksLogic.returnInsertIndex(chosen: 2, count: 3) == 3)
        #expect(TemplateBlocksLogic.returnInsertIndex(chosen: nil, count: 3) == 3)
        #expect(TemplateBlocksLogic.returnInsertIndex(chosen: 9, count: 3) == 3)
        #expect(TemplateBlocksLogic.returnInsertIndex(chosen: nil, count: 0) == 0)
    }

    @Test("a drag lands before the card its pointer has not passed")
    func dragPlacement() {
        let frames = [0: CGRect(x: 0, y: 0, width: 300, height: 100),
                      1: CGRect(x: 0, y: 112, width: 300, height: 100)]
        #expect(TemplateBlocksLogic.insertionIndex(pointerY: 10, cardFrames: frames, count: 2) == 0)
        #expect(TemplateBlocksLogic.insertionIndex(pointerY: 60, cardFrames: frames, count: 2) == 1)
        #expect(TemplateBlocksLogic.insertionIndex(pointerY: 400, cardFrames: frames, count: 2) == 2)
        #expect(TemplateBlocksLogic.insertionIndex(pointerY: 400, cardFrames: [:], count: 0) == 0)
    }

    @Test("a move is announced with its new place")
    func moveAnnouncement() {
        #expect(TemplateBlocksLogic.movedAnnouncement(title: "Decisions", position: 2, count: 5)
            == "Decisions moved to place 2 of 5.")
    }

    @Test("example lines keep their tasks, bullets and prose")
    func exampleLineParsing() {
        #expect(TemplateBlocksLogic.exampleLine("- [ ] Book training · 15.12.2026 · JV")
            == .task(title: "Book training", due: "15.12.2026", owner: "JV", isChecked: false))
        #expect(TemplateBlocksLogic.exampleLine("- [x] Done task · Sam Ortega")
            == .task(title: "Done task", due: nil, owner: "Sam Ortega", isChecked: true))
        #expect(TemplateBlocksLogic.exampleLine("- [ ] Only a title")
            == .task(title: "Only a title", due: nil, owner: nil, isChecked: false))
        #expect(TemplateBlocksLogic.exampleLine("- A point.") == .bullet("A point."))
        #expect(TemplateBlocksLogic.exampleLine("Some prose.") == .text("Some prose."))
        #expect(TemplateBlocksLogic.exampleLine("   ") == nil)
        #expect(TemplateBlocksLogic.ownerInitials("Jordan Vale") == "JV")
        #expect(TemplateBlocksLogic.ownerInitials("Sam") == "S")
    }

    @Test("an invented meeting fills the kinds and the next steps with sample lines")
    func inventedExample() {
        let source = "## Summary\n{{summary}}\n\n## Decisions\n{{decisions}}\n\n"
            + "## Next steps\n{{action_items}}\n\n## Own heading\nWrite it well.\n"
        let sections = TemplateBlocksLogic.exampleSections(
            source: source, choice: planningChoice, savedNotes: nil, inserted: nil)
        #expect(sections.map(\.heading) == ["Summary", "Decisions", "Next steps", "Own heading"])
        #expect(sections[0].lines == [.text("A short overview of what the meeting covered and what it settled.")])
        #expect(sections[1].lines == [.bullet("Eight people will join the first group."), .bullet("Use the team list to create accounts.")])
        #expect(sections[2].lines.first == .task(title: "Book the first training", due: nil, owner: nil, isChecked: false))
        #expect(sections[3].lines == [.text("Write it well.")])
        #expect(sections.allSatisfy { !$0.isNew })
    }

    @Test("an invented meeting fills a placeholder body and notes the model line elsewhere")
    func inventedExampleFallbacks() {
        let fixture = MeetingTemplatesPageLogic.fixture(id: "fixture-planning-session")
        let source = "## Overview\n{{summary}}\n\n## Notes\n"
        let sections = TemplateBlocksLogic.exampleSections(
            source: source, choice: planningChoice, savedNotes: nil, inserted: nil)
        #expect(sections[0].lines == [.text(fixture.summary)])
        #expect(sections[1].lines == [.note(MeetingTemplateSkeleton.modelWritesLine)])
    }

    @Test("a saved meeting shows its lines under matching headings and absence elsewhere")
    func savedExample() {
        let source = "## Summary\nx\n\n## Decisions\nx\n\n## Questions\nx\n"
        let notes = "## SUMMARY\nSaved overview.\n\n## decisions\n- Saved decision.\n"
        let sections = TemplateBlocksLogic.exampleSections(
            source: source, choice: .saved(meetingID: 7), savedNotes: notes, inserted: nil)
        #expect(sections.map(\.heading) == ["Summary", "Decisions", "Questions"])
        #expect(sections[0].lines == [.text("Saved overview.")])
        #expect(sections[1].lines == [.bullet("Saved decision.")])
        #expect(sections[2].lines == [.note("Not in this meeting.")])
    }

    @Test("a kind dragged in stands in the example as new at its place")
    func insertedExampleSection() {
        let source = "## Summary\nx\n\n## Answers\ny\n"
        let sections = TemplateBlocksLogic.exampleSections(
            source: source, choice: planningChoice, savedNotes: nil,
            inserted: (index: 1, kind: .decisions))
        #expect(sections.map(\.heading) == ["Summary", "Decisions", "Answers"])
        #expect(sections[1].isNew)
        #expect(sections[1].blockIndex == nil)
        #expect(sections[1].lines == [.bullet("Eight people will join the first group."), .bullet("Use the team list to create accounts.")])
        #expect(!sections[0].isNew && !sections[2].isNew)
    }

    @Test("the example follows an edit to the draft with no other source")
    func exampleFollowsEdits() {
        let before = TemplateBlocksLogic.exampleSections(
            source: "## Needs\nUse the words.\n", choice: planningChoice, savedNotes: nil, inserted: nil)
        let after = TemplateBlocksLogic.exampleSections(
            source: "## Requests\nUse the words.\n", choice: planningChoice, savedNotes: nil, inserted: nil)
        #expect(before.map(\.heading) == ["Needs"])
        #expect(after.map(\.heading) == ["Requests"])
    }

    @Test("saved meeting dates and lengths read as the panel shows them")
    func savedHeadLabels() {
        #expect(TemplateBlocksLogic.savedDateLabel(startTime: "2026-12-08 10:30:00")
            == "08.12.2026 at 10:30")
        #expect(TemplateBlocksLogic.savedDateLabel(startTime: "Odd stored text") == "Odd stored text")
        #expect(TemplateBlocksLogic.lengthLabel(seconds: 35 * 60) == "35 min")
        #expect(TemplateBlocksLogic.lengthLabel(seconds: 65 * 60) == "1 h 5 min")
        #expect(TemplateBlocksLogic.lengthLabel(seconds: 3600) == "1 h")
    }

    @Test("a card body is as high as its wrapped lines and no higher")
    func cardBodyHeightMeasuresLines() {
        // One short line at a card width takes one line allowance, and the blank lines
        // a stored block ends with add nothing.
        let oneLine = TemplateBlocksLogic.editorBodyHeight(
            text: "Use the client words.", width: 300, factor: 1)
        #expect(oneLine == 20)
        #expect(TemplateBlocksLogic.editorBodyHeight(
            text: "Use the client words.\n\n", width: 300, factor: 1) == oneLine)
        #expect(TemplateBlocksLogic.wrappedLineCount(text: "Use the client words.\n\n", width: 300, factor: 1) == 1)
        #expect(TemplateBlocksLogic.withoutTrailingBlankLines("Use the client words.\n\n") == "Use the client words.")
        #expect(TemplateBlocksLogic.withoutTrailingBlankLines("One.\n\nTwo.\n") == "One.\n\nTwo.")
        // A line typed or wrapped adds exactly one line allowance, at every zoom.
        #expect(TemplateBlocksLogic.wrappedLineCount(text: "One.\nTwo.", width: 300, factor: 1) == 2)
        #expect(TemplateBlocksLogic.editorBodyHeight(text: "One.\nTwo.", width: 300, factor: 1) == 40)
        #expect(TemplateBlocksLogic.editorBodyHeight(text: "One.", width: 300, factor: 1.5) == 30)
        #expect(TemplateBlocksLogic.editorBodyHeight(text: "One.", width: 300, factor: 2) == 40)
        #expect(TemplateBlocksLogic.editorBodyHeight(text: "One.\nTwo.", width: 600, factor: 2) == 80)
        // A long line wraps by its measured width, not by a character count.
        let long = "Give each task an owner and a due date. Use the date that was said in the call."
        #expect(TemplateBlocksLogic.wrappedLineCount(text: long, width: 298, factor: 1) >= 2)
        #expect(TemplateBlocksLogic.editorBodyHeight(text: long, width: 298, factor: 1) > oneLine)
        #expect(TemplateBlocksLogic.wrappedLineCount(text: long, width: 900, factor: 1) == 1)
        // A card with one body line, and the drop slot that takes its place, stand 70 high.
        #expect(TemplateBlocksMetrics.oneLineCardHeight == 70)
    }

    @Test("40 blocks read, count and build 40 example sections level with their cards")
    func fortyBlocks() {
        let skeleton = (1...40).map { "## Section \($0)\n- Line for section \($0)." }
            .joined(separator: "\n\n") + "\n"
        let document = TemplateBlockDocument(source: skeleton)
        #expect(document.blocks.count == 40)
        #expect(TemplateBlocksLogic.blockCountText(document.blocks.count) == "40 blocks")
        let sections = TemplateBlocksLogic.exampleSections(
            source: skeleton, choice: planningChoice, savedNotes: nil, inserted: nil)
        #expect(sections.count == 40)
        #expect(sections.first?.blockIndex == 0)
        #expect(sections.last?.blockIndex == 39)
        // Each card body takes one line height, so the column of 40 cards measures its
        // cards and their gaps alone, with no blank lines carried in.
        let heights = document.blocks.map {
            TemplateBlocksLogic.editorBodyHeight(
                text: TemplateBlockDocument.displayBody($0.body(in: skeleton)), width: 300, factor: 1)
        }
        #expect(heights.allSatisfy { $0 == 20 })
    }

    @Test("a short owner mark reads as two initials in the shared person chip")
    func avatarNameMarks() {
        #expect(TemplateBlocksLogic.avatarName("JV") == "J V")
        #expect(TemplateBlocksLogic.avatarName("SO") == "S O")
        #expect(TemplateBlocksLogic.avatarName("Jordan Vale") == "Jordan Vale")
        #expect(TranscriberAvatar.initials(TemplateBlocksLogic.avatarName("JV")) == "JV")
    }

    @Test("the workspace state ends a cancelled drag without a change")
    func cancelledDragState() {
        let state = TemplateBlocksWorkspaceState()
        state.dragKind = .decisions
        state.dragInsertionIndex = 1
        state.cancelDrag()
        #expect(state.dragInsertionIndex == nil)
        #expect(state.dragCancelled)
        state.endDrag()
        #expect(!state.isDraggingBlock)
        #expect(!state.dragCancelled)
        #expect(state.insertedSection == nil)
    }

    @Test("card text and its heading share one edge at rest and while typing")
    @MainActor
    func cardTextSharesHeadingEdge() async throws {
        let holder = TemplateBlockCardProbeState(
            source: "## Needs\n- Use the client words to describe each request.\n\n"
                + "## Next steps\n- [ ] Give each task an owner and a due date. Use the date that was said in the call.\n",
            prompt: "Use short sentences. Name each speaker.")
        let probe = RenderedViewProbe(
            TemplateBlockCardsColumn(source: Binding(get: { holder.source }, set: { holder.source = $0 }),
                                     prompt: Binding(get: { holder.prompt }, set: { holder.prompt = $0 }),
                                     hasLayout: true, isReadOnly: false,
                                     state: TemplateBlocksWorkspaceState(),
                                     cardFrames: .constant([:]), editorFrame: .constant(.zero),
                                     onRemoveBlock: { _, _ in }, onInsertAfterChosen: { _ in },
                                     onDragChanged: { _, _ in }, onDragEnded: { _, _ in })
                .frame(width: 460, height: 560),
            width: 460, height: 560)
        defer { probe.close() }
        await probe.settle()
        let heading = try #require(probe.node(label: "Heading"))
        let instructions = try #require(probe.node(label: "Instructions, for the whole note"))
        guard let cardEditor = textEditors(in: probe.window.contentView)
            .first(where: { $0.string.contains("client words") }),
              let wholeEditor = textEditors(in: probe.window.contentView)
            .first(where: { $0.string.contains("Use short sentences") }) else {
            Issue.record("The card and whole note editors stand in the drawn column")
            return
        }
        // At rest the first line of each editor starts at the frame edge its heading
        // starts at, with no container inset and no line fragment padding.
        #expect(wholeEditor.textContainerInset.width == 0)
        #expect(wholeEditor.textContainer?.lineFragmentPadding == 0)
        #expect(cardEditor.textContainerInset.width == 0)
        #expect(cardEditor.textContainer?.lineFragmentPadding == 0)
        if let glyphX = firstGlyphScreenX(in: wholeEditor) {
            #expect(abs(glyphX - instructions.frame.minX) <= 2.5)
        } else { Issue.record("The whole note editor laid out its first line") }
        if let glyphX = firstGlyphScreenX(in: cardEditor) {
            #expect(abs(glyphX - heading.frame.minX) <= 2.5)
        } else { Issue.record("The card editor laid out its first line") }
        // One card line stands 70 points high, and two lines stand 90.
        if let card = probe.node(label: "Needs, Bullets, block 1 of 2") {
            #expect(abs(card.frame.height - 70) <= 2)
        } else { Issue.record("The Needs card stands in the column") }
        if let card = probe.node(label: "Next steps, Tasks, block 2 of 2") {
            #expect(abs(card.frame.height - 90) <= 2)
        } else { Issue.record("The Next steps card stands in the column") }
        // Typing in the card keeps the same edge. The typed words stand in the draft.
        type(" More words here.", atEndOf: cardEditor, in: probe.window)
        await probe.settle()
        #expect(holder.source.contains("More words here."))
        #expect(cardEditor.textContainerInset.width == 0)
        #expect(cardEditor.textContainer?.lineFragmentPadding == 0)
        if let glyphX = firstGlyphScreenX(in: cardEditor) {
            #expect(abs(glyphX - heading.frame.minX) <= 2.5)
        } else { Issue.record("The card editor laid out its first line after typing") }
    }

    @Test("example tasks stand a control height apart and their sections keep the card pitch")
    @MainActor
    func exampleTaskPitch() async throws {
        let meeting = TemplateBlockExampleMeeting(
            id: -1, title: "Brennix Labs onboarding",
            dateLabel: "08.12.2026 at 10:30", lengthLabel: "35 min",
            notes: "## Needs\n- Training before Christmas\n- One account per person\n\n"
                + "## Answers\n- **Jordan** offered training on Tuesday.\n"
                + "- **Sam** said the accounts were ready.\n\n"
                + "## Next steps\n- [ ] Book the first training · 15.12.2026 · JV\n"
                + "- [ ] Send the account list · 11.12.2026 · SO\n")
        let source = "## Needs\n- Use the client words to describe each request.\n\n"
            + "## Answers\n- Name the person who gave each answer.\n\n"
            + "## Next steps\n- [ ] Give each task an owner and a due date. Use the date that was said in the call.\n"
        let probe = RenderedViewProbe(
            TemplateBlockExamplePanel(source: source, choice: .saved(meetingID: -1),
                                      savedMeetings: [], overrideMeeting: meeting,
                                      inserted: nil, chosenBlockIndex: 2, onChoice: { _ in })
                .frame(width: 360, height: 560),
            width: 360, height: 560)
        defer { probe.close() }
        await probe.settle()
        let book = try #require(probe.node(label: "Book the first training"))
        let send = try #require(probe.node(label: "Send the account list"))
        let taskPitch = abs(book.frame.minY - send.frame.minY)
        #expect(taskPitch >= 26 && taskPitch <= 30)
        let answers = try #require(probe.node(label: "Answers"))
        let nextSteps = try #require(probe.node(label: "Next steps"))
        let sectionPitch = abs(nextSteps.frame.minY - answers.frame.minY)
        #expect(sectionPitch >= 68 && sectionPitch <= 84)
    }

    @Test("the example shows the chosen meeting notes, and a meeting that went away falls back")
    @MainActor
    func exampleChosenMeeting() async throws {
        let listed = TemplateBlockExampleMeeting(
            id: -1, title: "Listed title", dateLabel: "08.12.2026 at 10:30", lengthLabel: "35 min", notes: "")
        let chosen = TemplateBlockExampleMeeting(
            id: -1, title: "Chosen title", dateLabel: "08.12.2026 at 10:30", lengthLabel: "35 min",
            notes: "## Needs\n- Training before Christmas\n")
        let source = "## Needs\n- Use the client words to describe each request.\n"
        do {
            let probe = RenderedViewProbe(
                TemplateBlockExamplePanel(source: source, choice: .saved(meetingID: -1),
                                          savedMeetings: [listed], overrideMeeting: nil, chosenMeeting: chosen,
                                          inserted: nil, onChoice: { _ in })
                    .frame(width: 360, height: 400),
                width: 360, height: 400)
            defer { probe.close() }
            await probe.settle()
            #expect(probe.node(label: "Training before Christmas") != nil,
                    "the chosen meeting notes stand in the example")
            #expect(probe.nodes.contains { ($0.label ?? "").hasPrefix("Chosen title") },
                    "the chosen meeting title stands over its notes")
        }
        do {
            let probe = RenderedViewProbe(
                TemplateBlockExamplePanel(source: source, choice: .saved(meetingID: -2),
                                          savedMeetings: [listed], overrideMeeting: nil,
                                          inserted: nil, onChoice: { _ in })
                    .frame(width: 360, height: 400),
                width: 360, height: 400)
            defer { probe.close() }
            await probe.settle()
            #expect(probe.nodes.contains { ($0.label ?? "").hasPrefix(MeetingTemplateSkeleton.defaultFixture.title) },
                    "a saved choice with no meeting behind it falls back to the invented example")
            #expect(probe.node(label: "Training before Christmas") == nil)
        }
    }

    @MainActor
    private func textEditors(in view: NSView?) -> [NSTextView] {
        guard let view, !view.isHidden else { return [] }
        return ((view as? NSTextView).map {
            $0.isEditable && !$0.isFieldEditor && $0.frame.height > 1 ? [$0] : []
        } ?? []) + view.subviews.flatMap { textEditors(in: $0) }
    }

    @MainActor
    private func firstGlyphScreenX(in editor: NSTextView) -> CGFloat? {
        guard let layout = editor.layoutManager, let container = editor.textContainer,
              !editor.string.isEmpty else { return nil }
        let glyphRange = layout.glyphRange(forCharacterRange: NSRange(location: 0, length: 1),
                                           actualCharacterRange: nil)
        let rect = layout.boundingRect(forGlyphRange: glyphRange, in: container)
        let point = NSPoint(x: editor.textContainerInset.width + container.lineFragmentPadding + rect.minX,
                            y: rect.minY)
        guard let window = editor.window else { return nil }
        return editor.convert(point, to: nil).x + window.frame.minX
    }

    @MainActor
    private func type(_ text: String, atEndOf editor: NSTextView, in window: NSWindow) {
        #expect(window.makeFirstResponder(editor))
        editor.setSelectedRange(NSRange(location: (editor.string as NSString).length, length: 0))
        editor.insertText(text, replacementRange: editor.selectedRange())
    }
}

/// The draft a hosted cards column edits, held so a typed word reaches the column again.
@Observable
@MainActor
private final class TemplateBlockCardProbeState {
    var source: String
    var prompt: String

    init(source: String, prompt: String) {
        self.source = source
        self.prompt = prompt
    }
}
