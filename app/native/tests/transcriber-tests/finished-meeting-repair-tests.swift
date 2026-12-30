// ───────────────────────────────────────────────────────────────
// MODULE: Finished Meeting Repair Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Coming back to a finished meeting: the sound can be stopped where it was started, and
// correcting a word keeps the person's place.
import AppKit
import Foundation
import SwiftUI
import Testing
@testable import TranscriberApp
@testable import TranscriberCore

@MainActor
@Suite("Finished meeting repairs", .serialized)
struct FinishedMeetingRepairTests {
    private let transcript = """
    [00:00:05] Exporter: Thanks for joining, the date is what we settle today.
    [00:00:31] Jordan: The old exporter stays until the migration ends.
    [00:01:02] Avery: Who checks the import on a clean Mac?
    [00:01:15] Jordan: I test the exporter on my own machine.
    [00:01:40] Avery: Then the exporter ships on Friday.
    """

    private func picture(_ name: String, _ bitmap: NSBitmapImageRep?) throws {
        guard let folder = ProcessInfo.processInfo.environment["TRANSCRIBER_TASK_SHOTS"] else { return }
        try #require(bitmap?.representation(using: .png, properties: [:]))
            .write(to: URL(fileURLWithPath: folder).appendingPathComponent("\(name).png"))
    }

    @Test("the lines around a time offer Pause while the recording sounds")
    func proofPaneCanStopTheSound() async throws {
        var presses = 0
        let window = MeetingProofWindow(lines: [MeetingProofLine(id: 1, speaker: "Jordan Vale", text: "The old exporter stays.",
                                                                 timeLabel: "00:31", seconds: 31)],
                                        selectedID: 1)
        let pane = MeetingNotesProofPane(window: window, timeLabel: "00:31", subtitle: "Jordan Vale",
                                         canPlay: true, isPlaying: true, storedWidth: 300,
                                         onPlay: { presses += 1 }, onClose: {}, onOpenTranscript: {})
        let probe = RenderedViewProbe(pane, width: 300, height: 360)
        await probe.settle()
        defer { probe.close() }
        try picture("r5-2-proof-playing", probe.snapshot())
        let pause = try #require(probe.node(label: NotesCopy.Outline.pause), "no way to stop the sound")
        #expect(pause.press())
        await probe.settle()
        #expect(presses == 1)
    }

    @Test("the search of the transcript comes back where it stood")
    func searchComesBack() async throws {
        let view = MeetingTranscriptView(transcript: transcript,
                                         place: TranscriptPlace(query: "exporter", matchIndex: 1))
            .background(TranscriberTheme.backgroundBase)
        let probe = RenderedViewProbe(view, width: 700, height: 360)
        await probe.settle(20)
        defer { probe.close() }
        try picture("r5-3-search-kept", probe.snapshot())
        #expect(probe.strings.contains { $0.contains(TranscriberMatchCount.findPosition(1, count: 3)) })
    }

    @Test("the editor is told where the found word stands in the stored words")
    func foundWordInTheStoredWords() throws {
        let words = transcript as NSString
        let first = words.range(of: "old exporter")
        let second = words.range(of: "test the exporter")
        // The speaker called Exporter is a name and no match.
        #expect(TranscriptPlace(query: "exporter", matchIndex: 0).editorRange(in: transcript)
                == NSRange(location: first.location + 4, length: 8))
        #expect(TranscriptPlace(query: "exporter", matchIndex: 1).editorRange(in: transcript)
                == NSRange(location: second.location + 9, length: 8))
        #expect(TranscriptPlace(query: "nowhere", matchIndex: 0).editorRange(in: transcript) == nil)
    }

    @Test("the editor opens on the found word, not at the top")
    func editorOpensOnTheWord() async throws {
        let text = (1...300).map { "[00:00:00] Avery: line \($0) of a long meeting." }.joined(separator: "\n")
        let range = (text as NSString).range(of: "line 200 ")
        let editor = TextEditor(text: .constant(text))
            .background(TranscriptEditorReveal(range: range, text: text))
        let probe = RenderedViewProbe(editor, width: 600, height: 300)
        await probe.settle(20)
        defer { probe.close() }
        func find(_ view: NSView) -> NSTextView? {
            (view as? NSTextView) ?? view.subviews.lazy.compactMap(find).first
        }
        let field = try #require(probe.window.contentView.flatMap(find))
        try picture("r5-3-editor-place", probe.snapshot())
        #expect(field.selectedRange() == range)
        let screen = field.firstRect(forCharacterRange: range, actualRange: nil)
        let shown = field.convert(probe.window.convertFromScreen(screen), from: nil)
        #expect(field.visibleRect.intersects(shown), "The word stands out of sight")
    }
}
