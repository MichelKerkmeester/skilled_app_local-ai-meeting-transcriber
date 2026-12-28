// ───────────────────────────────────────────────────────────────
// MODULE: Template Block Editor Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import HeadlessPresentationTestSupport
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

    @Test("the example stands inline from the two column breakpoint and no palette panel stands")
    func panelFolds() {
        let wide = TemplateBlocksLogic.panels(width: 1225, mode: .blocks, factor: 1)
        #expect(!wide.showsPalette)
        #expect(wide.showsExampleInline)
        let below900 = TemplateBlocksLogic.panels(width: 899, mode: .blocks, factor: 1)
        #expect(!below900.showsPalette)
        #expect(!below900.showsExampleInline)
        #expect(TemplateBlocksLogic.panels(width: 900, mode: .blocks, factor: 1).showsExampleInline)
        #expect(!TemplateBlocksLogic.panels(
            width: 1349, mode: .blocks, factor: 1.5).showsExampleInline)
        #expect(TemplateBlocksLogic.panels(
            width: 1350, mode: .blocks, factor: 1.5).showsExampleInline)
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
                #expect(!panels.showsPalette, "width \(width) at \(factor)x")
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
            source: source, choice: planningChoice, savedNotes: nil )
        #expect(sections.map(\.heading) == ["Summary", "Decisions", "Next steps", "Own heading"])
        #expect(sections[0].lines == [.text("A short overview of what the meeting covered and what it settled.")])
        #expect(sections[1].lines == [.bullet("Eight people will join the first group."), .bullet("Use the team list to create accounts.")])
        #expect(sections[2].lines.first == .task(title: "Book the first training", due: nil, owner: nil, isChecked: false))
        #expect(sections[3].lines == [.text("Write it well.")])
    }

    @Test("an invented meeting fills a placeholder body and notes the model line elsewhere")
    func inventedExampleFallbacks() {
        let fixture = MeetingTemplatesPageLogic.fixture(id: "fixture-planning-session")
        let source = "## Overview\n{{summary}}\n\n## Notes\n"
        let sections = TemplateBlocksLogic.exampleSections(
            source: source, choice: planningChoice, savedNotes: nil )
        #expect(sections[0].lines == [.text(fixture.summary)])
        #expect(sections[1].lines == [.note(MeetingTemplateSkeleton.modelWritesLine)])
    }

    @Test("a saved meeting shows its lines under matching headings and absence elsewhere")
    func savedExample() {
        let source = "## Summary\nx\n\n## Decisions\nx\n\n## Questions\nx\n"
        let notes = "## SUMMARY\nSaved overview.\n\n## decisions\n- Saved decision.\n"
        let sections = TemplateBlocksLogic.exampleSections(
            source: source, choice: .saved(meetingID: 7), savedNotes: notes )
        #expect(sections.map(\.heading) == ["Summary", "Decisions", "Questions"])
        #expect(sections[0].lines == [.text("Saved overview.")])
        #expect(sections[1].lines == [.bullet("Saved decision.")])
        #expect(sections[2].lines == [.note("Not in this meeting.")])
    }

    @Test("the example follows an edit to the draft with no other source")
    func exampleFollowsEdits() {
        let before = TemplateBlocksLogic.exampleSections(
            source: "## Needs\nUse the words.\n", choice: planningChoice, savedNotes: nil )
        let after = TemplateBlocksLogic.exampleSections(
            source: "## Requests\nUse the words.\n", choice: planningChoice, savedNotes: nil )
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
        // The shown text leaves the trailing breaks off, and a write puts the same breaks
        // back, so the stored text keeps them while the box holds the shown lines alone.
        #expect(TemplateBlocksLogic.withoutTrailingBreaks("Use the client words.\n\n") == "Use the client words.")
        #expect(TemplateBlocksLogic.trailingBreakRun(of: "Use the client words.\r\n\r\n") == "\r\n\r\n")
        #expect(TemplateBlocksLogic.trailingBreakCount(in: "Use the client words.\n\n") == 2)
        // Break sequences count a CRLF pair as one break, and the box grows by the
        // breaks a person typed at the end of the shown text.
        #expect(TemplateBlocksLogic.trailingBreakSequenceCount(in: "words\r\n\r\n") == 2)
        #expect(TemplateBlocksLogic.trailingBreakSequenceCount(in: "words\n\n") == 2)
        #expect(TemplateBlocksLogic.trailingBreakSequenceCount(in: "words\r") == 1)
        #expect(TemplateBlocksLogic.trailingBreakSequenceCount(in: "words") == 0)
        #expect(TemplateBlocksLogic.editorBodyHeight(
            text: "words", width: 300, factor: 1, trailingBreaks: 2) == 60)
        // A line of spaces at the end stands in the text view, so it counts as a line.
        #expect(TemplateBlocksLogic.wrappedLineCount(text: "Use the client words.\n  ", width: 300, factor: 1) == 2)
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
            source: skeleton, choice: planningChoice, savedNotes: nil )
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
        state.dragCardIndex = 2
        state.dragInsertionIndex = 1
        state.cancelDrag()
        #expect(state.dragInsertionIndex == nil)
        #expect(state.dragCancelled)
        state.endDrag()
        #expect(!state.isDraggingBlock)
        #expect(!state.dragCancelled)
    }

    @Test("card text and its heading share one edge at rest and while typing")
    @MainActor
    func cardTextSharesHeadingEdge() async throws {
        let holder = TemplateBlockCardProbeState(
            source: "## Needs\n- Use the client words to describe each request.\n\n"
                + "## Next steps\n- [ ] Give each task an owner and a due date. Use the date that was said in the call.\n",
            prompt: "Use short sentences. Name each speaker.")
        let state = TemplateBlocksWorkspaceState()
        let probe = RenderedViewProbe(
            TemplateBlockCardsColumn(source: Binding(get: { holder.source }, set: { holder.source = $0 }),
                                     prompt: Binding(get: { holder.prompt }, set: { holder.prompt = $0 }),
                                     hasLayout: true, isReadOnly: false,
                                     state: state,
                                     cardFrames: .constant([:]), editorFrame: .constant(.zero),
                                     onRemoveBlock: { _, _, _ in }, onInsertAfterChosen: { _ in },
                                     onDragChanged: { _, _ in }, onDragEnded: { _, _ in })
                .frame(width: 460, height: 560),
            width: 460, height: 560)
        defer { probe.close() }
        await probe.settle()
        let heading = try #require(probe.node(label: "Heading"))
        let instructions = try #require(probe.nodes.first { node in
            let text = node.label ?? node.value ?? ""
            return text.hasPrefix("Instructions") && text.contains("whole note")
        })
        // At rest the card words start at the frame edge its heading starts at.
        let restWords = try #require(probe.nodes.first {
            ($0.label ?? $0.value ?? "").contains("Use the client words to describe each request.")
        })
        #expect(abs(restWords.frame.minX - heading.frame.minX) <= 2.5)
        // At rest a card with one body line and one faint sample line stands about
        // 72 points high. The card with a two-line body and two sample tasks stands
        // about 110 with the wider sample pitch.
        if let card = probe.node(label: "Needs, Bullets, block 1 of 2") {
            #expect(abs(card.frame.height - 72) <= 4,
                    "the Needs card stands \(card.frame.height) points high at rest")
        } else { Issue.record("The Needs card stands in the column") }
        if let card = probe.node(label: "Next steps, Tasks, block 2 of 2") {
            #expect(abs(card.frame.height - 110) <= 4,
                    "the Next steps card stands \(card.frame.height) points high at rest")
        } else { Issue.record("The Next steps card stands in the column") }
        // Choosing the card puts its words in the boxed field, whose padding stands
        // between the heading edge and its first glyph. The whole note editor stands
        // at its heading edge with no container inset and no line fragment padding.
        state.chosenBlockIndex = 0
        await probe.settle()
        guard let cardEditor = textEditors(in: probe.window.contentView)
            .first(where: { $0.string.contains("client words") }),
              let wholeEditor = textEditors(in: probe.window.contentView)
            .first(where: { $0.string.contains("Use short sentences") }) else {
            Issue.record("The card and whole note editors stand in the drawn column")
            return
        }
        #expect(wholeEditor.textContainerInset.width == 0)
        #expect(wholeEditor.textContainer?.lineFragmentPadding == 0)
        #expect(cardEditor.textContainerInset.width == 0)
        #expect(cardEditor.textContainer?.lineFragmentPadding == 0)
        if let glyphX = firstGlyphScreenX(in: wholeEditor) {
            #expect(abs(glyphX - instructions.frame.minX) <= 2.5)
        } else { Issue.record("The whole note editor laid out its first line") }
        if let glyphX = firstGlyphScreenX(in: cardEditor) {
            #expect(abs(glyphX - (heading.frame.minX + TranscriberTheme.spacing8)) <= 2.5)
        } else { Issue.record("The card editor laid out its first line") }
        // Typing in the card keeps the same edge. The typed words stand in the draft.
        type(" More words here.", atEndOf: cardEditor, in: probe.window)
        await probe.settle()
        #expect(holder.source.contains("More words here."))
        #expect(cardEditor.textContainerInset.width == 0)
        #expect(cardEditor.textContainer?.lineFragmentPadding == 0)
        if let glyphX = firstGlyphScreenX(in: cardEditor) {
            #expect(abs(glyphX - (heading.frame.minX + TranscriberTheme.spacing8)) <= 2.5)
        } else { Issue.record("The card editor laid out its first line after typing") }
    }

    @Test("every card editor stands as high as its box at every width, after a resize and edits")
    @MainActor
    func cardEditorsStandAsHighAsTheirBoxes() async throws {
        let structured = "# {{title}}\n\nDate: {{date}}\nAttendees: {{attendees}}\n\n"
            + "## Summary\n{{summary}}\n\n## Action items\n{{action_items}}\n\n## Decisions\n{{decisions}}\n"
        let clientCall = "## Needs\n- Use the client words to describe each request.\n\n"
            + "## Answers\n- Name the person who gave each answer.\n\n"
            + "## Next steps\n- [ ] Give each task an owner and a due date. Use the date that was said in the call.\n"
        let templates = [
            (structured, "Summarize the meeting using the structured skeleton below."),
            (clientCall, "Use short sentences. Name each speaker."),
        ]
        for (source, prompt) in templates {
            for width in [400.0, 700.0, 900.0] {
                let holder = TemplateBlockEditorHeightProbeState(
                    source: source, prompt: prompt, width: width, chosenBlockIndex: 0)
                let probe = RenderedViewProbe(
                    TemplateBlockCardsColumnProbe(holder: holder).frame(width: 1000, height: 1100),
                    width: 1000, height: 1100)
                await probe.settle(12, milliseconds: 25)
                expectEditorsFitBoxes(in: probe.window.contentView)
                probe.close()
            }
        }
        // One standing column through a resize, a caret at the end of a card, a wheel turn
        // over the card and a line typed and deleted at its end.
        let holder = TemplateBlockEditorHeightProbeState(
            source: structured,
            prompt: "Summarize the meeting using the structured skeleton below.", width: 400,
            chosenBlockIndex: 0)
        let probe = RenderedViewProbe(
            TemplateBlockCardsColumnProbe(holder: holder).frame(width: 1000, height: 1100),
            width: 1000, height: 1100)
        defer { probe.close() }
        await probe.settle(12, milliseconds: 25)
        expectEditorsFitBoxes(in: probe.window.contentView)
        holder.width = 900
        await probe.settle(12, milliseconds: 25)
        expectEditorsFitBoxes(in: probe.window.contentView)
        holder.width = 700
        await probe.settle(12, milliseconds: 25)
        expectEditorsFitBoxes(in: probe.window.contentView)
        // The Summary card editor shows its guidance words, since its code stands in Text.
        guard let summary = textEditors(in: probe.window.contentView)
            .first(where: { $0.accessibilityLabel() == "Summary text" }),
              let scroll = summary.enclosingScrollView else {
            Issue.record("The summary editor and its box stand in the column")
            return
        }
        #expect(probe.window.makeFirstResponder(summary))
        summary.setSelectedRange(NSRange(location: (summary.string as NSString).length, length: 0))
        await probe.settle()
        // The caret at the end of the shown text stands on its last line, whole inside
        // the box, and the box has not scrolled itself to put it there.
        if let manager = summary.layoutManager {
            var lastLine: CGRect = .zero
            manager.enumerateLineFragments(
                forGlyphRange: NSRange(location: 0, length: (summary.string as NSString).length)
            ) { rect, _, _, _, stop in
                lastLine = rect
                stop.pointee = false
            }
            let caretLineEnd = lastLine.maxY + summary.textContainerInset.height
            #expect(caretLineEnd <= scroll.frame.height + 1,
                    "the last line stands in its box at \(caretLineEnd) against \(scroll.frame.height)")
        } else { Issue.record("The summary editor laid out its lines") }
        #expect(abs(scroll.contentView.bounds.origin.y) <= 0.5)
        // A wheel turn over the card leaves the card where it stands.
        let wheel = try #require(CGEvent(scrollWheelEvent2Source: nil, units: .pixel, wheelCount: 2,
                                         wheel1: 0, wheel2: -40, wheel3: 0))
        scroll.scrollWheel(with: try #require(NSEvent(cgEvent: wheel)))
        await probe.settle(4, milliseconds: 10)
        #expect(abs(scroll.contentView.bounds.origin.y) <= 0.5,
                "a wheel turn over the card moved the card by \(scroll.contentView.bounds.origin.y)")
        expectEditorsFitBoxes(in: probe.window.contentView)
        // A line typed at the end stands in the box, and the stored block keeps the breaks
        // it ends with. Deleting the line gives the stored block back whole.
        summary.setSelectedRange(NSRange(location: (summary.string as NSString).length, length: 0))
        summary.insertText("\nAdded line.", replacementRange: summary.selectedRange())
        await probe.settle(12, milliseconds: 25)
        expectEditorsFitBoxes(in: probe.window.contentView)
        #expect(holder.source.contains("Added line.\n\n## Action items"))
        let end = (summary.string as NSString).length
        summary.insertText("", replacementRange: NSRange(location: max(0, end - 12), length: min(12, end)))
        await probe.settle(12, milliseconds: 25)
        expectEditorsFitBoxes(in: probe.window.contentView)
        #expect(holder.source.contains("{{summary}}\n\n## Action items"))
    }

    @Test("return at the end of a card starts a new line for the next word")
    @MainActor
    func returnAtEndOfCardStartsNewLine() async throws {
        let initial = "# Title words\n\nDate line words\n\n## Summary\nsummary words here\n\n"
            + "## Action items\n{{action_items}}\n"
        let holder = TemplateBlockEditorHeightProbeState(
            source: initial, prompt: "Use short sentences. Name each speaker.", width: 700)
        let probe = RenderedViewProbe(
            TemplateBlockCardsColumnProbe(holder: holder).frame(width: 1000, height: 1100),
            width: 1000, height: 1100)
        defer { probe.close() }
        await probe.settle(10, milliseconds: 20)
        try await clickCard(containing: "summary words here", in: probe)
        let summary = try #require(cardEditor(
            label: "Summary text", containing: "summary words here", in: probe.window.contentView))
        await focusEnd(of: summary, probe: probe)
        let plainBox = boxHeight(of: summary)
        pressReturn(in: summary)
        await probe.settle(10, milliseconds: 20)
        // The new line stands in the editor while the keyboard is in the card.
        #expect(summary.string == "summary words here\n")
        #expect(summary.selectedRange().location == (summary.string as NSString).length)
        #expect(abs(boxHeight(of: summary) - (plainBox + 20)) <= 1.5,
                "the box grew by one line to \(boxHeight(of: summary)) from \(plainBox)")
        #expect(holder.source == initial)
        expectEditorsFitBoxes(in: probe.window.contentView)
        await typeWord("next", in: summary, probe: probe)
        #expect(summary.string == "summary words here\nnext")
        #expect(holder.source.contains("summary words here\nnext\n\n## Action items"))
        #expect(abs(boxHeight(of: summary) - (plainBox + 20)) <= 1.5)
        expectEditorsFitBoxes(in: probe.window.contentView)
        await undoUntil(summary, reaches: "summary words here", probe: probe)
        #expect(summary.string == "summary words here")
        #expect(holder.source == initial)
    }

    @Test("return at the end of the top card and the whole note starts a new line")
    @MainActor
    func returnAtEndOfTopAndWholeNoteStartsNewLine() async throws {
        let initial = "# Title words\n\nDate line words\n\n## Summary\nsummary words here\n\n"
            + "## Action items\n{{action_items}}\n"
        let initialPrompt = "Use short sentences. Name each speaker."
        let holder = TemplateBlockEditorHeightProbeState(
            source: initial, prompt: initialPrompt, width: 700)
        let probe = RenderedViewProbe(
            TemplateBlockCardsColumnProbe(holder: holder).frame(width: 1000, height: 1100),
            width: 1000, height: 1100)
        defer { probe.close() }
        await probe.settle(10, milliseconds: 20)
        try await clickTop(in: probe)
        let top = try #require(cardEditor(
            label: "Top of the note", containing: "Date line words", in: probe.window.contentView))
        let topCore = "# Title words\n\nDate line words"
        await focusEnd(of: top, probe: probe)
        let topBox = boxHeight(of: top)
        pressReturn(in: top)
        await probe.settle(10, milliseconds: 20)
        #expect(top.string == topCore + "\n")
        #expect(top.selectedRange().location == (top.string as NSString).length)
        #expect(abs(boxHeight(of: top) - (topBox + 20)) <= 1.5,
                "the top box grew by one line to \(boxHeight(of: top)) from \(topBox)")
        #expect(holder.source == initial)
        await typeWord("next", in: top, probe: probe)
        #expect(top.string == topCore + "\nnext")
        #expect(holder.source.contains("Date line words\nnext\n\n## Summary"))
        #expect(abs(boxHeight(of: top) - (topBox + 20)) <= 1.5)
        await undoUntil(top, reaches: topCore, probe: probe)
        #expect(top.string == topCore)
        #expect(holder.source == initial)
        let whole = try #require(cardEditor(
            label: "Instructions", containing: "Use short sentences", in: probe.window.contentView))
        await focusEnd(of: whole, probe: probe)
        let wholeBox = boxHeight(of: whole)
        pressReturn(in: whole)
        await probe.settle(10, milliseconds: 20)
        #expect(whole.string == initialPrompt + "\n")
        #expect(whole.selectedRange().location == (whole.string as NSString).length)
        #expect(abs(boxHeight(of: whole) - (wholeBox + 20)) <= 1.5,
                "the whole note box grew by one line to \(boxHeight(of: whole)) from \(wholeBox)")
        #expect(holder.prompt == initialPrompt)
        #expect(holder.source == initial)
        await typeWord("next", in: whole, probe: probe)
        #expect(whole.string == initialPrompt + "\nnext")
        #expect(holder.prompt == initialPrompt + "\nnext")
        #expect(holder.source == initial)
        #expect(abs(boxHeight(of: whole) - (wholeBox + 20)) <= 1.5)
        expectEditorsFitBoxes(in: probe.window.contentView)
        await undoUntil(whole, reaches: initialPrompt, probe: probe)
        #expect(whole.string == initialPrompt)
        #expect(holder.prompt == initialPrompt)
        #expect(holder.source == initial)
    }

    @Test("three returns at the end of a card keep the blank lines before the next word")
    @MainActor
    func returnThreeTimesKeepsBlankLines() async throws {
        let initial = "## Summary\nsummary words here\n\n## Action items\n{{action_items}}\n"
        let holder = TemplateBlockEditorHeightProbeState(
            source: initial, prompt: "Use short sentences.", width: 700)
        let probe = RenderedViewProbe(
            TemplateBlockCardsColumnProbe(holder: holder).frame(width: 1000, height: 1100),
            width: 1000, height: 1100)
        defer { probe.close() }
        await probe.settle(10, milliseconds: 20)
        try await clickCard(containing: "summary words here", in: probe)
        let summary = try #require(cardEditor(
            label: "Summary text", containing: "summary words here", in: probe.window.contentView))
        await focusEnd(of: summary, probe: probe)
        let plainBox = boxHeight(of: summary)
        pressReturn(in: summary)
        await probe.settle(6, milliseconds: 15)
        pressReturn(in: summary)
        await probe.settle(6, milliseconds: 15)
        pressReturn(in: summary)
        await probe.settle(10, milliseconds: 20)
        #expect(summary.string == "summary words here\n\n\n")
        #expect(summary.selectedRange().location == (summary.string as NSString).length)
        #expect(abs(boxHeight(of: summary) - (plainBox + 60)) <= 1.5,
                "the box grew by three lines to \(boxHeight(of: summary)) from \(plainBox)")
        #expect(holder.source == initial)
        expectEditorsFitBoxes(in: probe.window.contentView)
        await typeWord("next", in: summary, probe: probe)
        #expect(summary.string == "summary words here\n\n\nnext")
        #expect(holder.source.contains("summary words here\n\n\nnext\n\n## Action items"))
        await undoUntil(summary, reaches: "summary words here", probe: probe)
        #expect(summary.string == "summary words here")
        #expect(holder.source == initial)
    }

    @Test("return and backspace at the end of a card give the stored text back")
    @MainActor
    func returnThenBackspaceRestoresStoredText() async throws {
        let initial = "## Summary\nsummary words here\n\n## Action items\n{{action_items}}\n"
        let holder = TemplateBlockEditorHeightProbeState(
            source: initial, prompt: "Use short sentences.", width: 700)
        let probe = RenderedViewProbe(
            TemplateBlockCardsColumnProbe(holder: holder).frame(width: 1000, height: 1100),
            width: 1000, height: 1100)
        defer { probe.close() }
        await probe.settle(10, milliseconds: 20)
        try await clickCard(containing: "summary words here", in: probe)
        let summary = try #require(cardEditor(
            label: "Summary text", containing: "summary words here", in: probe.window.contentView))
        await focusEnd(of: summary, probe: probe)
        let plainBox = boxHeight(of: summary)
        pressReturn(in: summary)
        await probe.settle(10, milliseconds: 20)
        #expect(summary.string == "summary words here\n")
        summary.deleteBackward(nil)
        await probe.settle(10, milliseconds: 20)
        #expect(summary.string == "summary words here")
        #expect(abs(boxHeight(of: summary) - plainBox) <= 1.5)
        #expect(holder.source == initial)
        let undo = try #require(summary.undoManager)
        #expect(undo.canUndo)
        undo.undo()
        await probe.settle(10, milliseconds: 20)
        // The return and its deletion stand in one typing step in the undo history.
        #expect(summary.string == "summary words here")
        #expect(holder.source == initial)
        #expect(!undo.canUndo)
    }

    @Test("return and leaving a card drop the typed break and keep the stored text")
    @MainActor
    func returnThenLeavingRestoresStoredText() async throws {
        let initial = "## Summary\nsummary words here\n\n## Action items\n{{action_items}}\n"
        let holder = TemplateBlockEditorHeightProbeState(
            source: initial, prompt: "Use short sentences.", width: 700)
        let probe = RenderedViewProbe(
            TemplateBlockCardsColumnProbe(holder: holder).frame(width: 1000, height: 1100),
            width: 1000, height: 1100)
        defer { probe.close() }
        await probe.settle(10, milliseconds: 20)
        try await clickCard(containing: "summary words here", in: probe)
        let summary = try #require(cardEditor(
            label: "Summary text", containing: "summary words here", in: probe.window.contentView))
        await focusEnd(of: summary, probe: probe)
        let plainBox = boxHeight(of: summary)
        pressReturn(in: summary)
        await probe.settle(10, milliseconds: 20)
        #expect(summary.string == "summary words here\n")
        #expect(holder.source == initial)
        _ = probe.window.makeFirstResponder(nil)
        await probe.settle(12, milliseconds: 25)
        // A break with no word after it leaves the view with the keyboard.
        #expect(summary.string == "summary words here")
        #expect(abs(boxHeight(of: summary) - plainBox) <= 1.5)
        #expect(holder.source == initial)
        let undo = try #require(summary.undoManager)
        #expect(undo.canUndo)
        await focusEnd(of: summary, probe: probe)
        undo.undo()
        await probe.settle(10, milliseconds: 20)
        #expect(summary.string == "summary words here\n")
        #expect(holder.source == initial)
        undo.undo()
        await probe.settle(10, milliseconds: 20)
        #expect(summary.string == "summary words here")
        #expect(holder.source == initial)
    }

    @Test("return at the end of a CRLF card keeps the stored breaks in their kind")
    @MainActor
    func returnAtEndOfCRLFCardKeepsBreakKind() async throws {
        let initial = "## Summary\r\nsummary words here\r\n\r\n"
            + "## Action items\r\n{{action_items}}\r\n"
        let holder = TemplateBlockEditorHeightProbeState(
            source: initial, prompt: "Use short sentences.", width: 700)
        let probe = RenderedViewProbe(
            TemplateBlockCardsColumnProbe(holder: holder).frame(width: 1000, height: 1100),
            width: 1000, height: 1100)
        defer { probe.close() }
        await probe.settle(10, milliseconds: 20)
        try await clickCard(containing: "summary words here", in: probe)
        let summary = try #require(cardEditor(
            label: "Summary text", containing: "summary words here", in: probe.window.contentView))
        await focusEnd(of: summary, probe: probe)
        pressReturn(in: summary)
        await probe.settle(10, milliseconds: 20)
        #expect(summary.string == "summary words here\n")
        #expect(holder.source == initial)
        await typeWord("next", in: summary, probe: probe)
        #expect(summary.string == "summary words here\nnext")
        let expected = "## Summary\r\nsummary words here\r\nnext\r\n\r\n"
            + "## Action items\r\n{{action_items}}\r\n"
        #expect(holder.source == expected)
        await undoUntil(summary, reaches: "summary words here", probe: probe)
        #expect(summary.string == "summary words here")
        #expect(holder.source == initial)
    }

    @Test("return in the middle of a card starts the rest on a new line")
    @MainActor
    func returnInMiddleStartsNewLine() async throws {
        let initial = "## Summary\nsummary words here\n\n## Action items\n{{action_items}}\n"
        let holder = TemplateBlockEditorHeightProbeState(
            source: initial, prompt: "Use short sentences.", width: 700)
        let probe = RenderedViewProbe(
            TemplateBlockCardsColumnProbe(holder: holder).frame(width: 1000, height: 1100),
            width: 1000, height: 1100)
        defer { probe.close() }
        await probe.settle(10, milliseconds: 20)
        try await clickCard(containing: "summary words here", in: probe)
        let summary = try #require(cardEditor(
            label: "Summary text", containing: "summary words here", in: probe.window.contentView))
        #expect(probe.window.makeFirstResponder(summary))
        summary.setSelectedRange(NSRange(location: 8, length: 0))
        await probe.settle(6, milliseconds: 15)
        let plainBox = boxHeight(of: summary)
        pressReturn(in: summary)
        await probe.settle(10, milliseconds: 20)
        #expect(summary.string == "summary \nwords here")
        #expect(summary.selectedRange().location == 9)
        #expect(abs(boxHeight(of: summary) - (plainBox + 20)) <= 1.5)
        #expect(holder.source.contains("summary \nwords here\n\n## Action items"))
        await typeWord("next", in: summary, probe: probe)
        #expect(summary.string == "summary \nnextwords here")
        #expect(holder.source.contains("summary \nnextwords here\n\n## Action items"))
        await undoUntil(summary, reaches: "summary words here", probe: probe)
        #expect(summary.string == "summary words here")
        #expect(holder.source == initial)
    }

    @Test("marked text after a return at the end of a card survives settling and commits whole")
    @MainActor
    func markedTextAfterReturnCommitsWhole() async throws {
        let initial = "## Summary\nsummary words here\n\n## Action items\n{{action_items}}\n"
        let holder = TemplateBlockEditorHeightProbeState(
            source: initial, prompt: "Use short sentences.", width: 700)
        let probe = RenderedViewProbe(
            TemplateBlockCardsColumnProbe(holder: holder).frame(width: 1000, height: 1100),
            width: 1000, height: 1100)
        defer { probe.close() }
        await probe.settle(10, milliseconds: 20)
        try await clickCard(containing: "summary words here", in: probe)
        let summary = try #require(cardEditor(
            label: "Summary text", containing: "summary words here", in: probe.window.contentView))
        await focusEnd(of: summary, probe: probe)
        let plainBox = boxHeight(of: summary)
        pressReturn(in: summary)
        await probe.settle(10, milliseconds: 20)
        #expect(summary.string == "summary words here\n")
        summary.setMarkedText("wo", selectedRange: NSRange(location: 2, length: 0),
                              replacementRange: summary.selectedRange())
        await probe.settle(10, milliseconds: 20)
        #expect(summary.hasMarkedText())
        #expect(summary.string == "summary words here\nwo")
        expectEditorsFitBoxes(in: probe.window.contentView)
        summary.unmarkText()
        await probe.settle(6, milliseconds: 15)
        #expect(!summary.hasMarkedText())
        await typeWord("rd", in: summary, probe: probe)
        await probe.settle(10, milliseconds: 20)
        #expect(summary.string == "summary words here\nword")
        #expect(holder.source.contains("summary words here\nword\n\n## Action items"))
        #expect(abs(boxHeight(of: summary) - (plainBox + 20)) <= 1.5)
        await undoUntil(summary, reaches: "summary words here", probe: probe)
        #expect(summary.string == "summary words here")
        #expect(holder.source == initial)
    }

    @Test("a blank line stored between words stays through opening, focusing and leaving")
    @MainActor
    func storedBlankLineBetweenWordsStays() async throws {
        let initial = "## Summary\nfirst words\n\nsecond words\n\n"
            + "## Action items\n{{action_items}}\n"
        let holder = TemplateBlockEditorHeightProbeState(
            source: initial, prompt: "Use short sentences.", width: 700)
        let probe = RenderedViewProbe(
            TemplateBlockCardsColumnProbe(holder: holder).frame(width: 1000, height: 1100),
            width: 1000, height: 1100)
        defer { probe.close() }
        await probe.settle(10, milliseconds: 20)
        try await clickCard(containing: "first words", in: probe)
        let summary = try #require(cardEditor(
            label: "Summary text", containing: "first words", in: probe.window.contentView))
        let plainBox = boxHeight(of: summary)
        #expect(summary.string == "first words\n\nsecond words")
        #expect(holder.source == initial)
        await focusEnd(of: summary, probe: probe)
        #expect(summary.string == "first words\n\nsecond words")
        #expect(holder.source == initial)
        _ = probe.window.makeFirstResponder(nil)
        await probe.settle(12, milliseconds: 25)
        #expect(summary.string == "first words\n\nsecond words")
        #expect(abs(boxHeight(of: summary) - plainBox) <= 1.5)
        #expect(holder.source == initial)
    }

    @MainActor
    private func cardEditor(label: String, containing text: String, in view: NSView?) -> NSTextView? {
        textEditors(in: view).first { $0.accessibilityLabel() == label }
            ?? textEditors(in: view).first { $0.string.contains(text) }
    }

    @MainActor
    private func focusEnd<Content: View>(of editor: NSTextView,
                                          probe: RenderedViewProbe<Content>) async {
        #expect(probe.window.makeFirstResponder(editor))
        editor.setSelectedRange(NSRange(location: (editor.string as NSString).length, length: 0))
        await probe.settle(6, milliseconds: 15)
    }

    @MainActor
    private func pressReturn(in editor: NSTextView) {
        editor.doCommand(by: #selector(NSResponder.insertNewline(_:)))
    }

    @MainActor
    private func typeWord<Content: View>(_ word: String, in editor: NSTextView,
                                         probe: RenderedViewProbe<Content>) async {
        for letter in word {
            editor.insertText(String(letter), replacementRange: editor.selectedRange())
            await probe.settle(4, milliseconds: 15)
        }
    }

    @MainActor
    private func undoUntil<Content: View>(_ editor: NSTextView, reaches target: String,
                                          probe: RenderedViewProbe<Content>) async {
        var steps = 0
        while editor.string != target, steps < 12 {
            guard let undo = editor.undoManager, undo.canUndo else { break }
            undo.undo()
            steps += 1
            await probe.settle(6, milliseconds: 20)
        }
        #expect(editor.string == target, "undo reached the text before typing, at \(editor.string)")
        #expect(steps > 0, "the typed text stood in the undo history")
    }

    @MainActor
    private func boxHeight(of editor: NSTextView) -> CGFloat {
        editor.enclosingScrollView?.frame.height ?? -1
    }

    @MainActor
    private func expectEditorsFitBoxes(in view: NSView?) {
        let editors = textEditors(in: view)
        #expect(!editors.isEmpty)
        for editor in editors {
            guard let scroll = editor.enclosingScrollView else {
                Issue.record("Every editor stands in a box")
                continue
            }
            let label = editor.accessibilityLabel() ?? "editor"
            var used = -1.0
            if let manager = editor.layoutManager, let container = editor.textContainer {
                used = manager.usedRect(for: container).height
            }
            #expect(editor.frame.height <= scroll.frame.height + 1,
                    "\(label): text view \(editor.frame.height) stands in a box of \(scroll.frame.height)")
            #expect(used <= scroll.frame.height + 1,
                    "\(label): laid out text \(used) stands in a box of \(scroll.frame.height)")
            #expect(abs(scroll.contentView.bounds.origin.y) <= 0.5,
                    "\(label): its box scrolled by itself to \(scroll.contentView.bounds.origin.y)")
        }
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
                                      chosenBlockIndex: 2, onChoice: { _ in })
                .frame(width: 360, height: 560),
            width: 360, height: 560)
        defer { probe.close() }
        await probe.settle()
        let book = try #require(probe.nodes.first {
            $0.label == "Book the first training" || $0.value == "Book the first training" })
        let send = try #require(probe.nodes.first {
            $0.label == "Send the account list" || $0.value == "Send the account list" })
        let taskPitch = abs(book.frame.minY - send.frame.minY)
        #expect(taskPitch >= 26 && taskPitch <= 30)
        let answers = try #require(probe.nodes.first { $0.label == "Answers" || $0.value == "Answers" })
        let nextSteps = try #require(probe.nodes.first { $0.label == "Next steps" || $0.value == "Next steps" })
        let sectionPitch = abs(nextSteps.frame.minY - answers.frame.minY)
        #expect(sectionPitch >= 68 && sectionPitch <= 84)
    }

    @Test("the example section headings share one edge and its tasks keep one line at the least example width")
    @MainActor
    func platedSectionOutsets() async throws {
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
                                      chosenBlockIndex: 2, onChoice: { _ in })
                .frame(width: 296, height: 560),
            width: 296, height: 560)
        defer { probe.close() }
        await probe.settle()
        // Every section heading stands on the one text edge. A heading or task may stand
        // in the accessibility value instead of the label, as the wider example reads them.
        let needs = try #require(probe.nodes.first { $0.label == "Needs" || $0.value == "Needs" },
                                 "no Needs heading among \(probe.strings)")
        let nextSteps = try #require(probe.nodes.first { $0.label == "Next steps" || $0.value == "Next steps" },
                                     "no Next steps heading among \(probe.strings)")
        #expect(abs(nextSteps.frame.minX - needs.frame.minX) <= 2,
                "the chosen section heading stands with the words above at \(nextSteps.frame.minX) and \(needs.frame.minX)")
        // Both tasks keep one line, one control height apart, at this width.
        let book = try #require(probe.nodes.first { $0.label == "Book the first training" || $0.value == "Book the first training" },
                                "no first task among \(probe.strings)")
        let send = try #require(probe.nodes.first { $0.label == "Send the account list" || $0.value == "Send the account list" },
                                "no second task among \(probe.strings)")
        let taskPitch = abs(book.frame.minY - send.frame.minY)
        #expect(taskPitch >= 26 && taskPitch <= 30,
                "the tasks stand one line apart at a pitch of \(taskPitch)")
    }

    @Test("the example panel compares the chosen meeting's loaded notes")
    func examplePanelEqualityIncludesChosenMeeting() {
        let chosen = TemplateBlockExampleMeeting(
            id: -1, title: "Chosen title", dateLabel: "08.12.2026 at 10:30", lengthLabel: "35 min",
            notes: "## Needs\n- Training before Christmas\n")
        let base = TemplateBlockExamplePanel(
            source: "## Needs\n- Use the client words.\n", choice: .saved(meetingID: -1),
            savedMeetings: [], overrideMeeting: nil, chosenMeeting: nil, onChoice: { _ in })
        let loaded = TemplateBlockExamplePanel(
            source: "## Needs\n- Use the client words.\n", choice: .saved(meetingID: -1),
            savedMeetings: [], overrideMeeting: nil, chosenMeeting: chosen, onChoice: { _ in })
        #expect(base != loaded)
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
                                          onChoice: { _ in })
                    .frame(width: 360, height: 400),
                width: 360, height: 400)
            defer { probe.close() }
            await probe.settle()
            #expect(probe.nodes.contains {
                $0.label == "Training before Christmas" || $0.value == "Training before Christmas" },
                    "the chosen meeting notes stand in the example")
            #expect(probe.nodes.contains {
                $0.label?.hasPrefix("Chosen title") == true || $0.value?.hasPrefix("Chosen title") == true },
                    "the chosen meeting title stands over its notes")
        }
        do {
            let probe = RenderedViewProbe(
                TemplateBlockExamplePanel(source: source, choice: .saved(meetingID: -2),
                                          savedMeetings: [listed], overrideMeeting: nil,
                                          onChoice: { _ in })
                    .frame(width: 360, height: 400),
                width: 360, height: 400)
            defer { probe.close() }
            await probe.settle()
            #expect(probe.nodes.contains {
                $0.label?.hasPrefix(MeetingTemplateSkeleton.defaultFixture.title) == true
                    || $0.value?.hasPrefix(MeetingTemplateSkeleton.defaultFixture.title) == true },
                    "a saved choice with no meeting behind it falls back to the invented example")
            #expect(!probe.nodes.contains {
                $0.label == "Training before Christmas" || $0.value == "Training before Christmas" })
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

    /// One click through the window as the mouse sends it, on the middle of a node.
    @MainActor
    private func click<Content: View>(on node: RenderedAccessibilityNode,
                                      in probe: RenderedViewProbe<Content>) throws {
        TranscriberHeadlessPresentationOrderInTransparent(probe.window)
        let point = probe.window.convertPoint(fromScreen: CGPoint(x: node.frame.midX, y: node.frame.midY))
        for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
            probe.window.sendEvent(try #require(NSEvent.mouseEvent(
                with: type, location: point, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                windowNumber: probe.window.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)))
        }
    }

    /// Clicks the words of a card at rest, as a person clicks the card to edit it.
    @MainActor
    private func clickCard<Content: View>(containing text: String,
                                          in probe: RenderedViewProbe<Content>) async throws {
        let node = try #require(probe.nodes.first {
            ($0.label ?? $0.value ?? "").contains(text)
        }, "no card words \(text) at rest")
        try click(on: node, in: probe)
        await probe.settle(10, milliseconds: 20)
    }

    /// Clicks the head of the note at rest, as a person clicks it to edit it.
    @MainActor
    private func clickTop<Content: View>(in probe: RenderedViewProbe<Content>) async throws {
        let node = try #require(probe.node(label: "Top of the note"))
        try click(on: node, in: probe)
        await probe.settle(10, milliseconds: 20)
    }
}

/// The draft and width a hosted cards column edits, held so a typed word or a new width
/// reaches the column again.
@Observable
@MainActor
private final class TemplateBlockEditorHeightProbeState {
    var source: String
    var prompt: String
    var width: CGFloat
    /// The workspace state the column edits with, held so the card a probe chooses
    /// stands chosen in the next render.
    let workspaceState = TemplateBlocksWorkspaceState()

    init(source: String, prompt: String, width: CGFloat, chosenBlockIndex: Int? = nil) {
        self.source = source
        self.prompt = prompt
        self.width = width
        workspaceState.chosenBlockIndex = chosenBlockIndex
    }
}

private struct TemplateBlockCardsColumnProbe: View {
    @Bindable var holder: TemplateBlockEditorHeightProbeState

    var body: some View {
        TemplateBlockCardsColumn(
            source: Binding(get: { holder.source }, set: { holder.source = $0 }),
            prompt: Binding(get: { holder.prompt }, set: { holder.prompt = $0 }),
            hasLayout: true, isReadOnly: false,
            state: holder.workspaceState,
            cardFrames: .constant([:]), editorFrame: .constant(.zero),
            onRemoveBlock: { _, _, _ in }, onInsertAfterChosen: { _ in },
            onDragChanged: { _, _ in }, onDragEnded: { _, _ in })
        .frame(width: holder.width, height: 1000, alignment: .topLeading)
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
