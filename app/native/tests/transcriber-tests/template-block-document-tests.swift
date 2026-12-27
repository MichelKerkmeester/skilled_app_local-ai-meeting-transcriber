// ───────────────────────────────────────────────────────────────
// MODULE: Template Block Document Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
import TranscriberCore
@testable import TranscriberApp

@Suite("Template block document")
struct TemplateBlockDocumentTests {
    /// Every stored string of the built-in templates and Auto, as the library holds them.
    static var storedStrings: [(name: String, text: String)] {
        var result: [(String, String)] = [("Auto prompt", MeetingTemplates.auto.promptBody)]
        for definition in MeetingTemplates.builtIns {
            result.append(("\(definition.title) prompt", definition.promptBody))
            if let skeleton = definition.skeleton {
                result.append(("\(definition.title) layout", skeleton))
            }
        }
        result.append(("Structured sample layout", SampleLibrary.structuredTemplate.skeleton ?? ""))
        result.append(("Headed sample prompt", SampleLibrary.headedTemplatePrompt))
        return result
    }

    @Test("every built-in template reads as blocks and joins back byte for byte")
    func builtInsRoundTrip() {
        for (name, text) in Self.storedStrings {
            let document = TemplateBlockDocument(source: text)
            #expect(document.parts.joined() == text, "\(name): lead and blocks joined differ from the stored string")
            #expect(!document.blocks.isEmpty, "\(name): expected at least one block")
        }
    }

    @Test("free text that fits no block is the lead part alone")
    func freeTextRoundTrip() {
        let text = "Just write what mattered, in the order it came up.\nNo headings at all here."
        let document = TemplateBlockDocument(source: text)
        #expect(document.blocks.isEmpty)
        #expect(document.leadText == text)
        #expect(document.parts.joined() == text)
    }

    @Test("an empty string and a heading at the first line keep their bytes")
    func emptyAndLeadingHeading() {
        #expect(TemplateBlockDocument(source: "").parts.joined() == "")
        #expect(TemplateBlockDocument(source: "").blocks.isEmpty)
        let headed = TemplateBlockDocument(source: "## Summary\nOverview.")
        #expect(headed.leadText.isEmpty)
        #expect(headed.blocks.map(\.title) == ["Summary"])
        #expect(headed.parts.joined() == "## Summary\nOverview.")
    }

    @Test("CRLF text reads its blocks and joins back byte for byte")
    func crlfRoundTrip() {
        let text = "Lead line\r\n\r\n## Summary\r\nOverview here.\r\n\r\n## Decisions\r\n- One.\r\n- Two."
        let document = TemplateBlockDocument(source: text)
        #expect(document.parts.joined() == text)
        #expect(document.blocks.map(\.title) == ["Summary", "Decisions"])
        #expect(document.blocks[1].body(in: text) == "- One.\r\n- Two.")
        #expect(document.lineBreak == "\r\n")
    }

    @Test("text with no final line break keeps its last line")
    func noFinalBreak() {
        let text = "## Summary\nOverview without a break at the end"
        let document = TemplateBlockDocument(source: text)
        #expect(document.parts.joined() == text)
        #expect(document.blocks.first?.body(in: text) == "Overview without a break at the end")
    }

    @Test("a heading inside a code fence is not a block")
    func fencedHeadingIsNotABlock() {
        let text = "## Real\n\n```\n## Example\nstill example\n```\n\n## Also real\nText."
        let document = TemplateBlockDocument(source: text)
        #expect(document.blocks.map(\.title) == ["Real", "Also real"])
        #expect(document.parts.joined() == text)
    }

    @Test("repeated headings keep their own blocks")
    func repeatedHeadings() {
        let text = "## Notes\nFirst.\n\n## Notes\nSecond.\n"
        let document = TemplateBlockDocument(source: text)
        #expect(document.blocks.count == 2)
        #expect(document.blocks.allSatisfy { $0.title == "Notes" })
        #expect(document.blocks[0].body(in: text) == "First.\n\n")
        #expect(document.blocks[1].body(in: text) == "Second.\n")
    }

    @Test("level three headings are blocks at their level")
    func levelThreeHeadings() {
        let text = "## Summary\nText.\n\n### Detail\nMore.\n"
        let document = TemplateBlockDocument(source: text)
        #expect(document.blocks.map(\.level) == [2, 3])
        #expect(document.blocks.map(\.title) == ["Summary", "Detail"])
    }

    @Test("four braces stay literal inside a block body")
    func fourBracesStayLiteral() {
        let text = "## Layout\nUse {{{{title}}}} for the braces.\n"
        let document = TemplateBlockDocument(source: text)
        #expect(document.parts.joined() == text)
        #expect(document.blocks.first?.body(in: text).contains("{{{{title}}}}") == true)
    }

    @Test("editing one block body leaves every other byte in place")
    func bodyEditTouchesOnlyItsRange() {
        let text = "Lead.\n\n## One\nFirst body.\n\n## Two\nSecond body.\n\n## Three\nThird body.\n"
        let document = TemplateBlockDocument(source: text)
        let edited = document.replacingBody(at: 1, with: "Changed body.\n")
        let reparsed = TemplateBlockDocument(source: edited)
        #expect(reparsed.blocks.map(\.title) == ["One", "Two", "Three"])
        #expect(reparsed.leadText == "Lead.\n\n")
        #expect(reparsed.blocks[0].body(in: edited) == "First body.\n\n")
        #expect(reparsed.blocks[1].body(in: edited) == "Changed body.\n")
        #expect(reparsed.blocks[2].body(in: edited) == "Third body.\n")
        #expect(edited.hasPrefix("Lead.\n\n## One\nFirst body.\n\n## Two\n"))
        #expect(edited.hasSuffix("## Three\nThird body.\n"))
    }

    @Test("renaming a heading changes only its title words")
    func renameHeading() {
        let text = "## Needs  \nBody.\n"
        let document = TemplateBlockDocument(source: text)
        #expect(document.renaming(at: 0, to: "Requests") == "## Requests  \nBody.\n")
        #expect(document.renaming(at: 0, to: "Two\nlines") == "## Two lines  \nBody.\n")
        #expect(document.renaming(at: 0, to: "   ") == text)
    }

    @Test("moving a block changes the order and no words")
    func moveBlock() {
        let text = "## One\nFirst.\n\n## Two\nSecond.\n\n## Three\nThird.\n"
        let moved = TemplateBlockDocument(source: text).movingBlock(at: 2, to: 0)
        let reparsed = TemplateBlockDocument(source: moved)
        #expect(reparsed.blocks.map(\.title) == ["Three", "One", "Two"])
        #expect(reparsed.blocks[0].body(in: moved) == "Third.\n\n")
        #expect(reparsed.blocks[1].body(in: moved) == "First.\n\n")
        #expect(reparsed.blocks[2].body(in: moved) == "Second.\n\n")
        #expect(moved == "## Three\nThird.\n\n## One\nFirst.\n\n## Two\nSecond.\n\n")
    }

    @Test("removing a block takes only its bytes")
    func removeBlock() {
        let text = "## One\nFirst.\n\n## Two\nSecond.\n\n## Three\nThird.\n"
        let removed = TemplateBlockDocument(source: text).removingBlock(at: 1)
        #expect(removed == "## One\nFirst.\n\n## Three\nThird.\n")
    }

    @Test("adding a kind block keeps the stored words where they stood")
    func insertBlock() {
        let text = "## One\nFirst.\n\n## Two\nSecond.\n"
        let document = TemplateBlockDocument(source: text)
        let middle = document.insertingBlock(TemplateBlockKind.decisions.blockText(), at: 1)
        #expect(TemplateBlockDocument(source: middle).blocks.map(\.title) == ["One", "Decisions", "Two"])
        #expect(middle.hasPrefix("## One\nFirst.\n\n## Decisions\n"))
        #expect(middle.hasSuffix("## Two\nSecond.\n"))
        let appended = document.insertingBlock(TemplateBlockKind.blankBlockText(), at: 2)
        #expect(TemplateBlockDocument(source: appended).blocks.map(\.title) == ["One", "Two", "New section"])
        #expect(appended.hasPrefix(text))
    }

    @Test("a block added to text without a final break starts on its own line")
    func insertAfterUnbrokenText() {
        let text = "Write the note."
        let document = TemplateBlockDocument(source: text)
        let inserted = document.insertingBlock(TemplateBlockKind.summary.blockText(), at: 0)
        #expect(inserted.hasPrefix("Write the note.\n## Summary\n"))
        #expect(TemplateBlockDocument(source: inserted).parts.joined() == inserted)
    }

    @Test("the format label reads tasks and bullets only when every written line agrees")
    func formatLabels() {
        #expect(TemplateBlockDocument.format(ofBody: "- [ ] One.\n- [ ] Two.\n") == .tasks)
        #expect(TemplateBlockDocument.format(ofBody: "- One.\n\n- Two.\n") == .bullets)
        #expect(TemplateBlockDocument.format(ofBody: "One.\nTwo.\n") == .plain)
        #expect(TemplateBlockDocument.format(ofBody: "- One.\nTwo.\n") == .plain)
        #expect(TemplateBlockDocument.format(ofBody: "") == .plain)
        #expect(TemplateBlockDocument.format(ofBody: "- [ ] One.\n- [x] Done.\n") == .bullets)
        #expect(TemplateBlockDocument.format(ofBody: "- [ ] One.\nPlain line.\n") == .plain)
        #expect(TemplateBlockDocument.format(ofBody: "- [ ] One.\n- [ ] Two.\n").label == "Tasks")
        #expect(TemplateBlockDocument.format(ofBody: "- One.\n").label == "Bullets")
        #expect(TemplateBlockDocument.format(ofBody: "One.\n").label == nil)
    }

    @Test("a shared marker comes off for display and goes back unchanged")
    func markerRoundTrip() {
        let bullets = "- First point.\n\n- Second point.\n"
        #expect(TemplateBlockDocument.displayBody(bullets) == "First point.\n\nSecond point.\n")
        #expect(TemplateBlockDocument.writtenBody(
            displayed: TemplateBlockDocument.displayBody(bullets), storedBody: bullets) == bullets)
        let tasks = "- [ ] First task.\n- [ ] Second task.\n"
        #expect(TemplateBlockDocument.displayBody(tasks) == "First task.\nSecond task.\n")
        #expect(TemplateBlockDocument.writtenBody(
            displayed: TemplateBlockDocument.displayBody(tasks), storedBody: tasks) == tasks)
    }

    @Test("a new written line gets the shared marker back")
    func newLineGetsMarker() {
        let stored = "- First point.\n"
        let written = TemplateBlockDocument.writtenBody(
            displayed: "First point.\nSecond point.\n\n", storedBody: stored)
        #expect(written == "- First point.\n- Second point.\n\n")
    }

    @Test("a filled tag lands on a line of its own in the block body")
    func tokenInsertion() {
        let text = "## Summary\n{{summary}}\n\n## Decisions\n- One.\n"
        let document = TemplateBlockDocument(source: text)
        let inserted = document.insertingToken("{{title}}", atBlock: 1)
        #expect(TemplateBlockDocument(source: inserted).blocks[1].body(in: inserted)
            == "- One.\n{{title}}")
        #expect(inserted.hasPrefix("## Summary\n{{summary}}\n\n## Decisions\n"))
    }

    @Test("the instructions in Blocks are the lead words of every built-in prompt and layout")
    func builtInLeads() {
        for (name, text) in Self.storedStrings {
            let document = TemplateBlockDocument(source: text)
            let lead = TemplateBlocksLogic.instructionsLead(in: text)
            #expect(lead == document.leadText, "\(name): the lead differs")
            #expect(document.parts.joined() == text, "\(name): the stored text changed")
            #expect(!lead.contains("##"), "\(name): a heading stands in the instructions")
            #expect(TemplateBlocksLogic.replacingInstructionsLead(in: text, with: lead) == text,
                    "\(name): writing the lead back changed a byte")
            let rewritten = TemplateBlocksLogic.replacingInstructionsLead(in: text, with: "Lead words here.")
            #expect(TemplateBlockDocument(source: rewritten).blocks.map(\.title) == document.blocks.map(\.title),
                    "\(name): the blocks moved")
            #expect(rewritten.hasSuffix(String(text.dropFirst(document.leadText.count))),
                    "\(name): the rest of the stored text changed")
        }
        #expect(TemplateBlocksLogic.instructionsLead(in: "## Summary\nOverview.\n").isEmpty)
        #expect(TemplateBlocksLogic.replacingInstructionsLead(
            in: "## Summary\nOverview.\n", with: "New lead.") == "New lead.\n## Summary\nOverview.\n")
    }

    @Test("a length reads and rewrites only its closing sentence")
    func lengthClosingSentences() {
        #expect(TemplateBlockLength.recognized(in: "List each task. Keep each point to one line.") == .oneLine)
        #expect(TemplateBlockLength.recognized(in: "List each task. Keep each point to a few lines.") == .aFewLines)
        #expect(TemplateBlockLength.recognized(in: "Sum it up. Keep it short.") == .short)
        #expect(TemplateBlockLength.recognized(in: "Tell it fully. Write the detail the meeting holds.") == .long)
        #expect(TemplateBlockLength.recognized(in: "List each task with its owner.") == nil)
        #expect(TemplateBlockLength.oneLine.applying(to: "List each task. Keep it short.")
            == "List each task. Keep each point to one line.")
        #expect(TemplateBlockLength.asNeeded.applying(to: "List each task. Keep it short.")
            == "List each task.")
        #expect(TemplateBlockLength.long.applying(to: "List each task with its owner and due date.")
            == "List each task with its owner and due date.")
        #expect(TemplateBlocksLogic.length(ofDisplayedBody: "Tell it fully. Write the detail the meeting holds.") == .long)
        #expect(TemplateBlocksLogic.bodyWithLength(displayed: "Tell it fully.", length: .long) == "Tell it fully.")
    }

    @Test("the eight kinds carry their names and hints in list order")
    func kindCatalogue() {
        #expect(TemplateBlockKind.allCases.map(\.title)
            == ["Summary", "Action items", "Decisions", "Questions", "Quotes", "Numbers", "Per person", "Timeline"])
        #expect(TemplateBlockKind.actionItems.hint == "Lists each task and who will do it.")
        #expect(TemplateBlockKind.quotes.hint == "Keeps exact wording and names the speaker.")
        #expect(TemplateBlockKind.summary.hint == "A short overview of the meeting.")
        #expect(TemplateBlockKind.decisions.hint == "Lists what was agreed.")
        #expect(TemplateBlockKind.questions.hint == "Lists questions left open.")
        #expect(TemplateBlockKind.numbers.hint == "Keeps figures and what they count.")
        #expect(TemplateBlockKind.perPerson.hint == "Sorts points by who said them.")
        #expect(TemplateBlockKind.timeline.hint == "Puts events in the order they came up.")
        #expect(TemplateBlockKind.kind(forHeading: "decisions") == .decisions)
        #expect(TemplateBlockKind.kind(forHeading: "Needs") == nil)
    }
}
