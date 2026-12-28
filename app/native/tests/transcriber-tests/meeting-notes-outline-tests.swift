// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Notes Outline Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@Suite("Meeting notes outline")
struct MeetingNotesOutlineTests {
    private let notes = """
    00:00 Partner feedback
    03:45 Friday rollout

    ## Summary
    The team agreed on Friday. [00:31](#t=31)

    ## Migration
    Keep the old path.

    ```
    ## Not a heading
    ```

    ## Decisions
    1. Ship to the partners. [00:22](#t=22)
    """

    @Test("The outline lists chapters and headings in reading order and leaves code fences out")
    func entriesInOrder() {
        let entries = MeetingNotesOutline.entries(in: notes)
        #expect(entries.map(\.title) == ["Partner feedback", "Friday rollout", "Summary", "Migration", "Decisions"])
        #expect(entries.first?.seconds == 0)
        #expect(entries.dropFirst().first?.seconds == 225)
        #expect(entries.allSatisfy { !$0.title.contains("Not a heading") })
    }

    @Test("A note without headings or chapters has no outline")
    func noEntries() {
        #expect(MeetingNotesOutline.entries(in: "Just a paragraph.\nAnother line.\n").isEmpty)
        #expect(MeetingNotesOutline.entries(in: "").isEmpty)
    }

    @Test("The current entry is the section at the line being read")
    func currentEntry() {
        let entries = MeetingNotesOutline.entries(in: notes)
        #expect(MeetingNotesOutline.currentEntry(in: entries, atLine: 8)?.title == "Migration")
        #expect(MeetingNotesOutline.currentEntry(in: entries, atLine: 2)?.title == "Friday rollout")
        #expect(MeetingNotesOutline.currentEntry(in: entries, atLine: 0)?.title == "Partner feedback")
    }

    @Test("The entry a heading title names is found without case")
    func entryByHeading() {
        let entries = MeetingNotesOutline.entries(in: notes)
        #expect(MeetingNotesOutline.entry(in: entries, headingTitle: "migration")?.title == "Migration")
        #expect(MeetingNotesOutline.entry(in: entries, headingTitle: nil)?.title == "Partner feedback")
        #expect(MeetingNotesOutline.entry(in: entries, headingTitle: "Missing")?.title == "Partner feedback")
    }

    @Test("A heading used twice is found by its line, in the outline and in the document")
    func repeatedHeadingByLine() throws {
        let markdown = "Intro line.\n\n## Migration\nFirst stand.\n\n## Migration\nSecond stand.\n"
        let entries = MeetingNotesOutline.entries(in: markdown)
        let repeats = entries.filter { $0.title == "Migration" }
        #expect(repeats.count == 2)
        let first = try #require(repeats.first)
        let second = try #require(repeats.last)
        #expect(MeetingNotesOutline.headingEntry(in: entries, atLine: first.line)?.id == first.id)
        #expect(MeetingNotesOutline.headingEntry(in: entries, atLine: second.line)?.id == second.id)
        #expect(MeetingNotesOutline.headingEntry(in: entries, atLine: second.line + 1)?.id == second.id,
                "reading under the second stand still names the second heading")

        let document = NotesBlockDocument(source: markdown)
        let starts = document.startLines()
        let headingIndexes = document.blocks.indices.filter {
            if case .heading = document.blocks[$0].kind { return true }
            return false
        }
        #expect(headingIndexes.map { starts[$0] } == repeats.map(\.line),
                "each heading block starts on the line its outline entry carries")
        #expect(document.blockIndex(atLine: second.line) == headingIndexes.last,
                "the scroll finds the second block by its line")
        #expect(document.blockIndex(atLine: first.line) == headingIndexes.first)
    }

    /// Guards against stars and other signs of the stored text in the list beside the note.
    @Test("An entry shows the words of its heading and none of its marks", arguments: [
        ("#### **OpenAI subscription**", "OpenAI subscription"),
        ("## The *new* `gateway` ~~plan~~", "The new gateway plan"),
        ("### [Release notes](https://example.com) ##", "Release notes"),
        ("## Moving to C#", "Moving to C#"),
        ("03:45 **Friday rollout**", "Friday rollout"),
    ])
    func entriesShowPlainWords(line: String, words: String) {
        #expect(MeetingNotesOutline.entries(in: line).map(\.title) == [words])
    }

    /// Guards against an entry that does nothing: headings of the fourth level and deeper stay as
    /// source in the editor and were no target of the list.
    @MainActor
    @Test("Every entry finds its heading in the note, at any level and with marks in it")
    func everyEntryScrolls() throws {
        let filler = (0..<30).map { "Paragraph \($0) of an invented note.\n\n" }.joined()
        let markdown = "## Summary\n\n\(filler)#### **Release and testing**\n\n\(filler)###### Low *level*\n\n\(filler)"
        let entries = MeetingNotesOutline.entries(in: markdown)
        let document = NotesBlockDocument(source: markdown)
        #expect(entries.map(\.title) == ["Summary", "Release and testing", "Low level"])
        #expect(document.blocks.compactMap(\.outlineTitle) == entries.map(\.title))

        let controller = NotesBlockEditorSession(markdown: markdown, width: 640).controller
        controller.scrollView.frame = NSRect(x: 0, y: 0, width: 640, height: 300)
        var places: [CGFloat] = []
        for entry in entries {
            controller.scrollToOutlineEntry(title: entry.title, isChapter: false, line: entry.line)
            places.append(controller.scrollView.contentView.bounds.minY)
        }
        #expect(places[1] > places[0] + 300, "the fourth level heading comes to the top")
        #expect(places[2] > places[1] + 300, "the sixth level heading comes to the top")
    }

    @Test("The section of a pressed time is the section its link stands in")
    func sectionOfTime() {
        let entries = MeetingNotesOutline.entries(in: notes)
        #expect(MeetingNotesOutline.sectionTitle(forSeconds: 31, in: notes, entries: entries) == "Summary")
        #expect(MeetingNotesOutline.sectionTitle(forSeconds: 22, in: notes, entries: entries) == "Decisions")
        #expect(MeetingNotesOutline.sectionTitle(forSeconds: 999, in: notes, entries: entries) == nil)
        #expect(MeetingNotesOutline.containsTimeLink(seconds: 31, in: notes))
        #expect(!MeetingNotesOutline.containsTimeLink(seconds: 32, in: notes))
    }

    @Test("A pressed time chooses its own outline entry")
    func entryOfTime() {
        let entries = MeetingNotesOutline.entries(in: notes)
        #expect(MeetingNotesOutline.entry(forSeconds: 31, in: notes, entries: entries)?.title == "Summary")
        #expect(MeetingNotesOutline.entry(forSeconds: 22, in: notes, entries: entries)?.title == "Decisions")
        #expect(MeetingNotesOutline.entry(forSeconds: 999, in: notes, entries: entries) == nil)
    }

    @Test("A chapter carries its play command in both forms, a heading carries none")
    func chapterPlayItems() {
        let entries = MeetingNotesOutline.entries(in: notes)
        let played = MeetingNotesOutline.chapterPlayItems(in: entries, canPlay: true)
        #expect(played.map(\.title) == ["00:00  Partner feedback", "03:45  Friday rollout"])
        #expect(played.allSatisfy { $0.symbol == "play.fill" })
        #expect(MeetingNotesOutline.chapterPlayTitle(canPlay: true) == "Play from a chapter")
        let sought = MeetingNotesOutline.chapterPlayItems(in: entries, canPlay: false)
        #expect(sought.map(\.title) == played.map(\.title))
        #expect(sought.allSatisfy { $0.symbol == "text.alignleft" })
        #expect(MeetingNotesOutline.chapterPlayTitle(canPlay: false) == "Go to a chapter")
    }

    @Test("A chapter on the clock plays from its place in the recording")
    func chapterOnTheClock() {
        let clockNotes = "14:12:30 Rollout\n\n## Summary\nKeep it.\n"
        let entries = MeetingNotesOutline.entries(in: clockNotes)
        #expect(entries.first?.seconds == 51_150)
        #expect(MeetingNotesOutline.chapterPlayItems(in: entries, canPlay: true).map(\.title) == ["14:12:30  Rollout"])
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        let start = calendar.date(from: DateComponents(year: 2026, month: 12, day: 10, hour: 14)) ?? Date()
        let meeting = MeetingRecord(
            id: 1, title: "Synthetic", startTime: ISO8601DateFormatter().string(from: start),
            durationSeconds: 3_600, rawTranscript: "", formattedNotes: "", wordCount: 0, folderID: nil)
        #expect(TranscriptPlayback.place(ofSourceTime: 51_150, in: meeting, calendar: calendar) == 750)
    }

    @Test("A talk bar stands for its share of the whole meeting, with an unpadded time")
    func talkShareOfMeeting() {
        var model = ContextRailModel()
        model.people = ContextRailModel.people(from: [("Avery Quinn", 680), ("Jordan Vale", 485), ("Sam Ortega", 339)])
        let avery = model.people.first { $0.name == "Avery Quinn" }
        let jordan = model.people.first { $0.name == "Jordan Vale" }
        #expect(avery != nil && jordan?.seconds == 485)
        if let avery {
            #expect(abs((model.talkShare(for: avery, totalSeconds: 1_504) ?? 0) - CGFloat(680.0 / 1_504)) < 0.0001)
        }
        #expect(jordan?.talkLabel == "8:05")
        #expect(model.talkShare(for: ContextRailModel.Person(name: "Quiet", seconds: 0), totalSeconds: 1_504) == nil)
    }

    @Test("A proof line shows the first word of its speaker name")
    func shortSpeakerName() {
        #expect(MeetingProofRules.shortSpeaker("Avery Quinn") == "Avery")
        #expect(MeetingProofRules.shortSpeaker("Speaker 1") == "Speaker")
        #expect(MeetingProofRules.shortSpeaker("Avery") == "Avery")
    }

    @Test("The header duration reads in words")
    func durationWords() {
        #expect(MeetingHeaderText.duration(seconds: 1_504) == "25 min")
        #expect(MeetingHeaderText.duration(seconds: 45) == "45s")
        #expect(MeetingHeaderText.duration(seconds: 3_660) == "1 h 1 min")
        #expect(MeetingHeaderText.duration(seconds: 0) == nil)
    }

    @Test("The proof window shows two lines before, the chosen line and two after")
    func proofWindow() {
        let window = MeetingProofRules.window(turns: Self.turns, offsets: Self.offsets, place: 31,
                                              names: ["Speaker 1": "Avery Quinn"])
        #expect(window.lines.map(\.id) == [0, 1, 2, 3, 4])
        #expect(window.selectedID == 2)
        #expect(window.selected?.speaker == "Avery Quinn")
        #expect(window.selected?.timeLabel == "00:31")
        #expect(window.selected?.text.contains("old path") == true)
    }

    @Test("A time before the first line chooses the first line")
    func proofBeforeFirst() {
        let window = MeetingProofRules.window(turns: Self.turns, offsets: Self.offsets, place: 5, names: [:])
        #expect(window.selectedID == 0)
        #expect(window.lines.first?.id == 0)
    }

    @Test("A time after the last line shows the nearest five lines")
    func proofAfterLast() {
        let window = MeetingProofRules.window(turns: Self.turns, offsets: Self.offsets, place: 500, names: [:])
        #expect(window.selectedID == 6)
        #expect(window.lines.map(\.id) == [2, 3, 4, 5, 6])
    }

    @Test("A proof without turns is empty")
    func proofEmpty() {
        let window = MeetingProofRules.window(turns: [], offsets: [:], place: 31, names: [:])
        #expect(window.lines.isEmpty)
        #expect(window.selectedID == nil)
    }

    @Test("The outline stands while the note beside it keeps its least width")
    func outlineFolds() {
        #expect(MeetingNotesLayoutRules.showsOutline(pageWidth: 1_120, railWidth: 300, hasEntries: true, factor: 1))
        #expect(MeetingNotesLayoutRules.showsOutline(pageWidth: 920, railWidth: 284, hasEntries: true, factor: 1))
        #expect(!MeetingNotesLayoutRules.showsOutline(pageWidth: 700, railWidth: 300, hasEntries: true, factor: 1))
        #expect(!MeetingNotesLayoutRules.showsOutline(pageWidth: 520, railWidth: 0, hasEntries: true, factor: 1))
        #expect(!MeetingNotesLayoutRules.showsOutline(pageWidth: 1_920, railWidth: 344, hasEntries: false, factor: 1))
    }

    @Test("The outline takes the fluid width and gives way to the least note width")
    func outlineWidths() {
        #expect(MeetingNotesLayoutRules.outlineWidth(pageWidth: 1_120, railWidth: 300, factor: 1) == 268)
        #expect(MeetingNotesLayoutRules.outlineWidth(pageWidth: 920, railWidth: 284, factor: 1) == 216)
        #expect(MeetingNotesLayoutRules.noteWidth(pageWidth: 920, railWidth: 284, outlineWidth: 216,
                                                  showsOutline: true, factor: 1) == 380)
        #expect(MeetingNotesLayoutRules.noteWidth(pageWidth: 920, railWidth: 284, outlineWidth: 0,
                                                  showsOutline: false, factor: 1) == 596)
        #expect(MeetingNotesLayoutRules.noteWidth(pageWidth: 1_920, railWidth: 344, outlineWidth: 268,
                                                  showsOutline: true, factor: 1) == 760)
    }

    @Test("The outline, note column, details rows and proof rows stand on their shared edges")
    @MainActor
    func sharedEdges() async throws {
        func localFrame<Content: View>(_ probe: RenderedViewProbe<Content>,
                                       _ node: RenderedAccessibilityNode) -> CGRect {
            let local = probe.window.convertFromScreen(node.frame)
            return CGRect(x: local.minX, y: probe.window.frame.height - local.maxY,
                          width: local.width, height: local.height)
        }
        func textFrame<Content: View>(_ probe: RenderedViewProbe<Content>, label: String) throws -> CGRect {
            let named = probe.nodes.filter { $0.label == label }
            let node = try #require(named.first { $0.role == "AXStaticText" }
                ?? named.min(by: { $0.frame.width < $1.frame.width }), "no element named \(label)")
            return localFrame(probe, node)
        }

        let pageWidth: CGFloat = 923
        let railWidth: CGFloat = 284
        let outlineWidth = MeetingNotesLayoutRules.outlineWidth(pageWidth: pageWidth, railWidth: railWidth, factor: 1)
        let noteWidth = MeetingNotesLayoutRules.noteWidth(pageWidth: pageWidth, railWidth: railWidth,
                                                          outlineWidth: outlineWidth, showsOutline: true, factor: 1)
        var model = ContextRailModel()
        model.people = ContextRailModel.people(from: [("Avery Quinn", 680), ("Jordan Vale", 485), ("Sam Ortega", 339)])
        let recorder = NotesEdgesRecorder()
        let host = NotesEdgesHost(recorder: recorder, outlineWidth: outlineWidth, noteWidth: noteWidth,
                                  railWidth: railWidth, model: model)
        let probe = RenderedViewProbe(host, width: pageWidth, height: 660)
        defer { probe.close() }
        await probe.settle()

        let title = try #require(probe.nodes.first { ($0.label ?? "").hasPrefix("Zorvane quarterly planning") },
                                 "no page title")
        let heading = try textFrame(probe, label: NotesCopy.Outline.title)
        let entry = try #require(probe.node(label: "Migration"), "no outline entry")
        #expect(abs(heading.minX - localFrame(probe, title).minX) <= 1,
                "the outline heading stands at \(heading.minX), the title at \(localFrame(probe, title).minX)")
        #expect(abs((localFrame(probe, entry).minX + TranscriberTheme.spacing8) - heading.minX) <= 1,
                "the chosen plate starts at \(localFrame(probe, entry).minX), the entry words at \(heading.minX)")
        #expect(abs((recorder.note.minX - recorder.outline.maxX)
                    - MeetingNotesLayoutRules.gap(factor: TranscriberTheme.zoom.factor)) <= 1,
                "the note stands \(recorder.note.minX - recorder.outline.maxX) points right of the outline")
        #expect(abs((recorder.details.minX - recorder.note.maxX) - TranscriberTheme.spacing20) <= 1,
                "the note ends \(recorder.details.minX - recorder.note.maxX) points before the details pane")

        let detailsTitle = try textFrame(probe, label: "Details")
        let peopleHeading = try #require(probe.nodes.first { ($0.label ?? "").hasPrefix("People") },
                                         "no People heading")
        let factsRow = try #require(probe.nodes.first { ($0.label ?? "").hasPrefix("Date:") },
                                    "no Date fact row")
        let person = try #require(probe.node(label: "Avery Quinn"), "no people row")
        let peopleFrame = localFrame(probe, peopleHeading)
        let personFrame = localFrame(probe, person)
        let outset = rem(MeetingPageMetrics.railPlateOutset)
        #expect(abs(peopleFrame.minX - detailsTitle.minX) <= 1,
                "People stands at \(peopleFrame.minX), Details at \(detailsTitle.minX)")
        #expect(abs(personFrame.minX - (peopleFrame.minX - outset)) <= 1,
                "the people plate starts at \(personFrame.minX), the headings at \(peopleFrame.minX)")
        #expect(abs(personFrame.maxX - (localFrame(probe, factsRow).maxX + outset)) <= 1,
                "the people plate ends at \(personFrame.maxX), the facts end at \(localFrame(probe, factsRow).maxX)")

        let window = MeetingProofRules.window(turns: Self.turns, offsets: Self.offsets, place: 31,
                                              names: ["Speaker 1": "Avery Quinn", "Speaker 2": "Jordan Vale",
                                                      "Speaker 3": "Sam Ortega"])
        let proof = MeetingNotesProofPane(window: window, timeLabel: "00:31", subtitle: "Avery Quinn · Migration",
                                          canPlay: true, storedWidth: railWidth,
                                          onPlay: {}, onClose: {}, onOpenTranscript: {})
        let proofProbe = RenderedViewProbe(proof, width: railWidth, height: 520)
        defer { proofProbe.close() }
        await proofProbe.settle()
        let proofTitle = try textFrame(proofProbe, label: NotesCopy.Outline.saidAt("00:31"))
        let play = try #require(proofProbe.node(label: NotesCopy.Outline.playFrom("00:31")), "no Play button")
        let close = try #require(proofProbe.node(label: "Close"), "no Close button")
        let playFrame = localFrame(proofProbe, play)
        let closeFrame = localFrame(proofProbe, close)
        #expect(playFrame.minX > proofTitle.maxX,
                "Play starts at \(playFrame.minX), beside the title ending at \(proofTitle.maxX)")
        #expect(abs(playFrame.maxX - (closeFrame.minX - TranscriberTheme.spacing8)) <= 1,
                "Play ends at \(playFrame.maxX), Close starts at \(closeFrame.minX)")
        #expect(abs(closeFrame.maxX - (railWidth - TranscriberTheme.spacing20)) <= 1,
                "Close ends at \(closeFrame.maxX), the pane inset ends at \(railWidth - TranscriberTheme.spacing20)")
        #expect(abs(playFrame.minY - proofTitle.minY) < proofTitle.height,
                "Play stands at \(playFrame.minY), the title at \(proofTitle.minY)")

        // A turn row is the widest element carrying its words: its plate, not the text
        // inside it, is what stands on the shared edges below.
        func turnNode(containing words: String) -> RenderedAccessibilityNode? {
            proofProbe.nodes
                .filter { ($0.label ?? $0.value ?? "").contains(words) }
                .max(by: { $0.frame.width < $1.frame.width })
        }
        let selected = try #require(turnNode(containing: "We keep the old path."),
                                    "no chosen turn in: \(proofProbe.strings)")
        let unchosen = try #require(turnNode(containing: "Friday works."),
                                    "no first turn in: \(proofProbe.strings)")
        #expect(abs(localFrame(proofProbe, selected).minX - (proofTitle.minX - TranscriberTheme.spacing8)) <= 1,
                "the chosen plate starts at \(localFrame(proofProbe, selected).minX), the title at \(proofTitle.minX)")
        #expect(abs(localFrame(proofProbe, unchosen).minX - proofTitle.minX) <= 1,
                "the first turn starts at \(localFrame(proofProbe, unchosen).minX), the title at \(proofTitle.minX)")
    }

    @Test("Escape closes the proof pane under no open panel")
    func proofEscape() {
        #expect(MeetingNotesLayoutRules.escapeClosesProof(isProofOpen: true, isPanelOpen: false))
        #expect(!MeetingNotesLayoutRules.escapeClosesProof(isProofOpen: true, isPanelOpen: true))
        #expect(!MeetingNotesLayoutRules.escapeClosesProof(isProofOpen: false, isPanelOpen: false))
    }

    @Test("A time link of the person stays as written, and a made up one of the model drops")
    func ownTimeLinkStays() {
        let transcript = "[00:00:44] You: First\n[00:00:47] Others: Second"
        let own = "Check this [0:45](#t=45)"
        let notes = "Made up [00:46](#t=46)\n\n### Written notes\n\n" + own
        let kept = MeetingSummaryClient.keepingValidSourceTimes(in: notes, transcript: transcript, ownNotes: own)
        #expect(kept == "Made up\n\n### Written notes\n\n" + own)
    }

    @Test("A summary time stands only where a transcript line starts")
    func summaryTimesKeptWhereLineStarts() {
        let transcript = """
        [00:00:14] Avery Quinn: Friday works.
        [00:00:31] Avery Quinn: We keep the old path.
        [00:01:02] Sam Ortega: Great.
        """
        let notes = "Friday works. [00:14](#t=14) Keep it. [00:45](#t=45) Done [01:02](#t=62)\n"
            + "- [ ] Draft it [00:31](#t=31)\n"
        let kept = MeetingSummaryClient.keepingValidSourceTimes(in: notes, transcript: transcript)
        #expect(kept == "Friday works. [00:14](#t=14) Keep it. Done [01:02](#t=62)\n- [ ] Draft it [00:31](#t=31)\n")
    }

    @Test("A summary time on the clock keeps the label of its seconds")
    func summaryClockTimes() {
        let transcript = "[09:53:31] Avery Quinn: We keep the old path.\n"
        let notes = "Keep it. [09:53:31](#t=35611) Go. [9:53](#t=35580)\n"
        let kept = MeetingSummaryClient.keepingValidSourceTimes(in: notes, transcript: transcript)
        #expect(kept == "Keep it. [9:53:31](#t=35611) Go.\n")
    }

    @Test("The summary instructions ask for a time link per sentence")
    func summaryInstructionsAskForTimes() {
        let instructions = MeetingSummaryClient.summaryInstructions(for: MeetingTemplates.auto.snapshot)
        #expect(instructions.contains("#t="))
        #expect(instructions.contains("time link"))
    }

    private static let turns: [TranscriptChatMessage] = [
        TranscriptChatMessage(id: 0, timestamp: "00:00:14", speaker: "Speaker 1", text: "Friday works."),
        TranscriptChatMessage(id: 1, timestamp: "00:00:22", speaker: "Speaker 1", text: "Partners first."),
        TranscriptChatMessage(id: 2, timestamp: "00:00:31", speaker: "Speaker 1", text: "We keep the old path."),
        TranscriptChatMessage(id: 3, timestamp: "00:00:48", speaker: "Speaker 2", text: "I will draft it."),
        TranscriptChatMessage(id: 4, timestamp: "00:01:02", speaker: "Speaker 1", text: "Who checks it?"),
        TranscriptChatMessage(id: 5, timestamp: "00:01:15", speaker: "Speaker 3", text: "I can take it."),
        TranscriptChatMessage(id: 6, timestamp: "00:01:36", speaker: "Speaker 2", text: "One list for two weeks."),
    ]

    private static let offsets: [Int: TimeInterval] = [0: 14, 1: 22, 2: 31, 3: 48, 4: 62, 5: 75, 6: 96]
}

@MainActor
private final class NotesEdgesRecorder {
    var outline: CGRect = .zero
    var note: CGRect = .zero
    var details: CGRect = .zero
}

/// The three columns of the finished notes page at one page width, with the note column
/// standing as the frame the editor fills.
private struct NotesEdgesHost: View {
    let recorder: NotesEdgesRecorder
    let outlineWidth: CGFloat
    let noteWidth: CGFloat
    let railWidth: CGFloat
    let model: ContextRailModel

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            TranscriberPageBar(title: "Zorvane quarterly planning",
                               facts: "10.12.2026 9:53 · 25 min · Client projects",
                               height: MeetingPageMetrics.finishedTitleBarHeight) {
                EmptyView()
            }
            HStack(alignment: .top, spacing: MeetingNotesLayoutRules.gap(factor: TranscriberTheme.zoom.factor)) {
                MeetingNotesOutlinePane(
                    entries: [MeetingOutlineEntry(title: "Summary", line: 0),
                              MeetingOutlineEntry(title: "Migration", line: 5)],
                    currentID: "5|Migration",
                    onPick: { _ in })
                    .frame(width: outlineWidth)
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { recorder.outline = $0 }
                Rectangle()
                    .fill(Color.clear)
                    .frame(width: noteWidth, height: 1)
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { recorder.note = $0 }
                TranscriberDetailPane(title: "Details", facts: "3 people · 2 open tasks",
                                      storedWidth: railWidth, onClose: {}) {
                    TranscriberDetailSection(title: "People", facts: "Talk time") {
                        TranscriberDetailsPeopleRows(model: model, totalSeconds: 1_504)
                    }
                    TranscriberDetailSection(title: "Facts") {
                        TranscriberDetailsFactsRows(facts: [("Date", "10.12.2026"), ("Folder", "Client projects")])
                    }
                } empty: {
                    EmptyView()
                }
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { recorder.details = $0 }
            }
        }
    }
}
