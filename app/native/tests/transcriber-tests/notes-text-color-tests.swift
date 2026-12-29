// ───────────────────────────────────────────────────────────────
// MODULE: Notes Text Color Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// A color lands on exactly the chosen words and keeps every other mark, and whatever reads the
// notes afterwards keeps the words whole and never shows a tag.
import AppKit
import SwiftUI
import Testing
@testable import TranscriberCLI
@testable import TranscriberCore
@testable import TranscriberApp

private let blueWord = "Ship <span data-color=\"blue\">Friday</span> at the latest."

@MainActor
@Suite("Notes text color")
struct NotesTextColorTests {
    // MARK: - Editing

    @Test("A color lands on half a word, saves, loads and comes off again")
    func halfAWord() throws {
        let harness = Harness("Ship Friday at the latest.\n")
        defer { harness.close() }
        harness.select(block: 0, NSRange(location: 5, length: 3))
        harness.controller.setTextColor(.blue)
        let colored = "Ship <span data-color=\"blue\">Fri</span>day at the latest.\n"
        #expect(harness.markdown == colored)
        #expect(NotesBlockDocument.parse(colored).serialized() == colored)
        harness.controller.setTextColor(nil)
        #expect(harness.markdown == "Ship Friday at the latest.\n")
    }

    @Test("A color runs over two blocks and one undo takes it off both")
    func twoBlocks() throws {
        let harness = Harness("Alpha one.\n\nBeta two.\n")
        defer { harness.close() }
        let blocks = harness.controller.document.blocks
        let first = try #require(harness.controller.displayRange(for: blocks[0].id))
        let second = try #require(harness.controller.displayRange(for: blocks[1].id))
        let start = first.location + 6
        harness.controller.textView.setSelectedRange(NSRange(location: start, length: second.location + 4 - start))
        harness.controller.setTextColor(.green)
        #expect(harness.markdown
            == "Alpha <span data-color=\"green\">one.</span>\n\n<span data-color=\"green\">Beta</span> two.\n")
        harness.controller.undo()
        #expect(harness.markdown == "Alpha one.\n\nBeta two.\n")
    }

    @Test("A color inside bold and a link keeps both", arguments: [
        "Read **the whole plan** today.\n", "Read [the whole plan](https://example.com) today.\n",
    ])
    func insideMarks(source: String) throws {
        let harness = Harness(source)
        defer { harness.close() }
        harness.select(block: 0, NSRange(location: 9, length: 5))
        harness.controller.setTextColor(.coral)
        let saved = harness.markdown
        let runs = try #require(NotesBlockDocument.parse(saved).blocks.first?.inline).runs
        #expect(runs.map(\.text).joined() == "Read the whole plan today.")
        #expect(runs.filter { $0.color == "coral" }.map(\.text) == ["whole"])
        let marked = runs.filter { $0.styles.contains(.bold) || $0.link != nil }.map(\.text).joined()
        // Markdown keeps bold off the spaces beside a mark, where it would not show anyway.
        #expect(marked.filter { !$0.isWhitespace } == "thewholeplan")
        #expect(NotesBlockDocument.parse(saved).serialized() == saved)
    }

    @Test("A name this version does not know draws amber and saves as written")
    func unknownColor() {
        let source = "A <span data-color=\"teal\">word</span>.\n"
        #expect(NotesTextColor(stored: "teal") == .amber)
        #expect(NotesBlockDocument.parse(source).serialized() == source)
    }

    // MARK: - A line without words

    @Test("A typed slash says to choose words first, and typing for a color keeps the line in sight")
    func typedSlashSaysToChooseWords() throws {
        let session = NotesBlockEditorSession(markdown: "one\n", width: 720)
        let textView = session.controller.textView
        textView.setSelectedRange(NSRange(location: textView.string.utf16.count, length: 0))
        for key in "\n/" { textView.insertText(String(key), replacementRange: textView.selectedRange()) }
        func rows() -> [TranscriberAction] { TranscriberActionPanelLogic.flattened(session.slashColumns.flatMap { $0 }) }
        let line = try #require(rows().first { $0.title == "Choose words first" })
        #expect(!line.isEnabled)
        #expect(session.slashSelectedID != line.id)
        for key in "amber" { textView.insertText(String(key), replacementRange: textView.selectedRange()) }
        #expect(session.slashBlockID != nil)
        #expect(rows().map(\.title) == ["Choose words first"])
    }

    // MARK: - The list

    @Test("The list marks the present color and says where Default is gray")
    func colorList() throws {
        let session = NotesBlockEditorSession(markdown: "> A quote.\n\n\(blueWord)\n", width: 720)
        let blocks = session.document.blocks
        let quote = session.textColorSection(blockID: blocks[0].id)
        #expect(quote.actions.map(\.title)
            == ["Default, gray in a quote", "Gray", "Amber", "Coral", "Green", "Blue", "Violet"])
        #expect(quote.actions.filter { $0.mark == .on }.map(\.title) == ["Default, gray in a quote"])
        // Words of two colors mark no row.
        #expect(session.textColorSection(blockID: blocks[1].id).actions.allSatisfy { $0.mark != .on })
        session.applyTextColor(.violet, blockID: blocks[0].id)
        #expect(session.textColorChoice(blockID: blocks[0].id) == .color(.violet))
        let menu = session.blockMenuSections(for: blocks[0].id, insertsBelow: false)
        let row = try #require(TranscriberActionPanelLogic.flattened(menu).first { $0.id == TranscriberBlockActionMenu.colorID })
        #expect(row.children?.first?.actions.count == NotesTextColor.allCases.count + 1)
    }

    @Test("Every color reads at 4.5 to 1 on the note and on paper")
    func contrast() {
        for color in NotesTextColor.allCases {
            #expect(ratio(NSColor(color.ink), NSColor(TranscriberTheme.backgroundBase)) >= 4.5, "\(color) on the note")
            #expect(ratio(NSColor(color.paperInk), .white) >= 4.5, "\(color) on paper")
        }
    }

    // MARK: - Readers

    @Test("Plain readers keep the words and drop the tag")
    func plainReaders() {
        #expect(NotesColorMarkup.removing(from: blueWord) == "Ship Friday at the latest.")
        let code = "```\n<span data-color=\"blue\">kept</span>\n```"
        #expect(NotesColorMarkup.removing(from: code) == code)
        #expect(MeetingPreviewText.snippet(from: "<u>\(blueWord)</u>") == "Ship Friday at the latest.")
        #expect(MeetingNotesView.inline(blueWord).description.contains("data-color") == false)
        #expect(String(MeetingNotesView.inline(blueWord).characters) == "Ship Friday at the latest.")
        #expect(ChatNoteSuggestionLogic.alreadyInNotes(line: "Ship Friday at the latest.", in: blueWord))
        let prompt = MeetingSummaryClient.summaryUserPrompt(
            transcript: "Words.", meetingTitle: "Plan", existingNotes: blueWord,
            manualNotes: blueWord, previousMeetingNotes: blueWord)
        #expect(!prompt.contains("data-color"))
        #expect(prompt.components(separatedBy: "Ship Friday at the latest.").count == 4)
    }

    @Test("A search row shows and counts the words, never the tag")
    func searchRow() {
        // The index marks matches inside the tag too.
        let text = "Ship <span data-\u{1}color\u{2}=\"blue\">the \u{1}color\u{2} chart</span> Friday."
        let summary = GlobalSearchMatchText.summary(title: nil, text: text)
        #expect(summary.count == 1)
        #expect(summary.excerpt == "Ship the color chart Friday.")
    }

    @Test("The command line and copy give plain words")
    func commandLineAndCopy() {
        let record = MeetingRecord(id: 1, title: "Plan", startTime: "2025-10-01T09:00:00Z", durationSeconds: 60,
                                   rawTranscript: "Words.", formattedNotes: "## Plan\n\n\(blueWord)", wordCount: 1,
                                   folderID: nil, status: .completed, manualNotes: blueWord)
        let payload = MeetingDetailPayload(record)
        #expect(!payload.formattedNotes.contains("data-color"))
        #expect(!payload.manualNotes.contains("data-color"))
        let copied = MeetingDetailView.copyContent(for: record, content: .notes)
        #expect(copied.contains("Ship Friday at the latest."))
        #expect(!copied.contains("data-color"))
    }

    @Test("Chat reads plain notes")
    func chatSources() throws {
        let store = DictationStore(databaseURL: FileManager.default.temporaryDirectory
            .appendingPathComponent("colors-\(UUID()).db"))
        try store.migrateIfNeeded()
        let id = try store.insertMeeting(title: "Plan", calendarEventID: nil, startTime: Date(), endTime: Date(),
                                         rawTranscript: "Words.", formattedNotes: blueWord,
                                         micAudioPath: nil, systemAudioPath: nil)
        let chat = MeetingChatStore(databaseURL: store.resolvedDatabaseURL)
        let source = try #require(chat.sourceSnapshots(scope: .init(selection: .meetings([id]))).first)
        #expect(source.generatedNotes == "Ship Friday at the latest.")
    }

    @Test("The PDF and HTML show the color and never the tag")
    func printed() throws {
        let markdown = "## A <span data-color=\"coral\">red</span> head\n\n\(blueWord)\n- **bold** and *italic*"
        let page = MeetingExporter.buildAttributedString(from: markdown)
        #expect(page.string.contains("A red head"))
        #expect(page.string.contains("Ship Friday at the latest."))
        #expect(page.string.contains("bold and italic"))
        #expect(!page.string.contains("<span"))
        #expect(!page.string.contains("*"))
        let friday = (page.string as NSString).range(of: "Friday")
        let ink = try #require(page.attribute(.foregroundColor, at: friday.location, effectiveRange: nil) as? NSColor)
        #expect(ratio(ink, NSColor(NotesTextColor.blue.paperInk)) < 1.01)
        let html = MeetingExporter.markdownToHTML(markdown)
        #expect(html.contains("<span style=\"color:\(NotesTextColor.blue.paperHex)\">Friday</span>"))
        #expect(!html.contains("data-color"))
    }

    // MARK: - Stored marks in rows

    @Test("A decision and an action item show words, never marks")
    func structureRows() {
        let notes = """
        ## Decisions
        - Ship **Friday** with <span data-color="blue">care</span>

        ## Action items
        - [ ] Send the *final* [plan](https://example.com) @{Avery}
        """
        let structure = MeetingNotesStructure.parse(notes)
        #expect(structure.decisions.map(\.text) == ["Ship Friday with care"])
        #expect(structure.actions.map(\.text).first?.hasPrefix("Send the final plan") == true)
    }

    @Test("The calendar summary, the folder tasks and the person card show words")
    func otherRows() {
        let summary = CalendarPageModel.summary(of: "## Summary\n\n<u>We</u> ~~may~~ ship <span data-color=\"gray\">soon</span>.")
        #expect(summary == "We may ship soon.")
        let meeting = FolderMeetingRow(id: 1, title: "Plan", startTime: "2025-10-01T09:00:00Z",
                                       durationSeconds: 60, folderID: nil)
        let tasks = FolderPanelLogic.tasks(meetings: [meeting],
                                           notesByMeeting: [1: "- [ ] Send **the** <span data-color=\"blue\">plan</span>"])
        #expect(tasks.map(\.title) == ["Send the plan"])
        #expect(PersonPanelLogic.plain("Send <span data-color=\"blue\">**the** plan</span>") == "Send the plan")
    }

    // MARK: - Harness

    private final class UndoHost: NSObject, NSWindowDelegate {
        let manager: UndoManager = {
            let manager = UndoManager()
            manager.groupsByEvent = false
            return manager
        }()

        func windowWillReturnUndoManager(_ window: NSWindow) -> UndoManager? { manager }
    }

    @MainActor
    private struct Harness {
        let controller: NotesBlockEditorController
        private let window: NSWindow
        private let undoHost = UndoHost()

        init(_ source: String) {
            _ = NSApplication.shared
            controller = NotesBlockEditorController(document: NotesBlockDocument.parse(source), width: 720,
                                                    presentation: .rendered)
            window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 760, height: 500),
                              styleMask: [.borderless], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            window.delegate = undoHost
            window.contentView = controller.scrollView
        }

        var markdown: String { controller.document.serialized() }

        func select(block: Int, _ range: NSRange) {
            controller.selectText(inBlock: controller.document.blocks[block].id, range: range)
        }

        func close() {
            window.contentView = nil
            window.close()
        }
    }

    private func ratio(_ first: NSColor, _ second: NSColor) -> Double {
        func light(_ color: NSColor) -> Double {
            guard let rgb = color.usingColorSpace(.sRGB) else { return 0 }
            func linear(_ value: CGFloat) -> Double {
                value <= 0.04045 ? Double(value) / 12.92 : pow((Double(value) + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * linear(rgb.redComponent) + 0.7152 * linear(rgb.greenComponent)
                + 0.0722 * linear(rgb.blueComponent)
        }
        let values = [light(first), light(second)].sorted()
        return (values[1] + 0.05) / (values[0] + 0.05)
    }
}

@MainActor
@Suite("Notes selection bubble")
struct NotesSelectionBubbleTests {
    @Test("Every control of the bubble asks for the hand")
    func hands() {
        var kinds: [TranscriberPointerKind] = []
        TranscriberPointerLog.observer = { kinds.append($0) }
        defer { TranscriberPointerLog.observer = nil }
        let host = NSHostingView(rootView: TranscriberSelectionBubble(
            model: SelectionBubbleModel(isVisible: true), onBlockType: {}, onMark: { _ in }, onAsk: {}))
        host.frame = NSRect(x: 0, y: 0, width: 600, height: 80)
        host.layoutSubtreeIfNeeded()
        // Block type, six marks, the color, both lists, More and Ask.
        #expect(kinds.filter { $0 == .hand }.count >= 12)
        #expect(!kinds.contains(.arrow))
    }

    @Test("The menu rows over selected text carry their name and key")
    func rowHelp() throws {
        let narrowest = try #require(NotesToolbarModel().fittingSteps.last)
        let rows = narrowest.overflowSections.flatMap(\.actions)
        #expect(rows.allSatisfy { $0.help?.isEmpty == false })
        #expect(rows.first { $0.id == "overflow-mark-strikethrough" }?.help == "Strikethrough (⇧⌘S)")
        #expect(rows.first { $0.id == "overflow-mark-link" }?.help == "Link (⌘K)")
        #expect(NotesToolbarBlockType.heading1.menuHelp == "H1 Heading 1, type # and a space")
    }
}
