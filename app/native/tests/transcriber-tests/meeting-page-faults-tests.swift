// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Page Faults Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// What a reader sees on the meeting page and its parts, read from the drawn views. Every name in
// them is invented.
import AppKit
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
@Suite("MeetingDetail page faults", .serialized)
struct MeetingDetailPageFaultsTests {
    /// The brightest point of a rectangle of a picture, given from its top left in view points.
    private func brightest(_ image: NSBitmapImageRep, _ rect: CGRect, viewWidth: CGFloat) -> CGFloat {
        let scale = CGFloat(image.pixelsWide) / viewWidth
        var best: CGFloat = 0
        for x in max(Int(rect.minX * scale), 0)..<max(min(Int(rect.maxX * scale), image.pixelsWide), 0) {
            for y in max(Int(rect.minY * scale), 0)..<max(min(Int(rect.maxY * scale), image.pixelsHigh), 0) {
                best = max(best, image.colorAt(x: x, y: y)?.usingColorSpace(.sRGB)?.brightnessComponent ?? 0)
            }
        }
        return best
    }

    @Test("The waveform in Details is wide enough to seek in", arguments: [1_000, 1_225] as [CGFloat])
    func detailsWaveformKeepsItsWidth(width: CGFloat) async throws {
        let page = try await MeetingPageProbe.make(width: width, meeting: { $0.playerMeetingID })
        defer { page.close() }
        await page.show()
        let wave = try #require(page.frame(MeetingPlayerCopy.RecordingPlayer.recordingWaveform))
        #expect(wave.width >= rem(MeetingPlayerLayout.waveMinimumWidth), "\(wave)")
    }

    @Test("A narrow screen recording card shows its whole title")
    func screenRecordingTitleIsWhole() throws {
        let clip = MeetingVideoClip(
            kind: .meetingVideo, meetingID: 1, source: "Display", path: "missing.mp4", duration: 724)
        let card = MeetingScreenVideoCard(clips: [clip], mediaURL: { _ in nil }, playback: MeetingPlaybackModel())
        let probe = RenderedViewProbe(card.frame(width: rem(248)), width: rem(248), height: 160)
        defer { probe.close() }
        let title = MeetingPlayerCopy.Media.screenRecording
        let node = try #require(probe.nodes.first { $0.text.contains(title) })
        let whole = NotesEditorLayout.textWidth(title, size: TranscriberStep.text13, weight: .regular)
        #expect(node.frame.width >= whole - 1, "\(node.frame.width) of \(whole)")
    }

    @Test("The folder of a finished meeting reads as a choice in white with a caret")
    func finishedFolderLooksClickable() async throws {
        let page = try await MeetingPageProbe.make()
        defer { page.close() }
        await page.show()
        let name = try #require(page.record?.folderID.flatMap { id in
            page.library.controller.appState.folders.first { $0.id == id }?.name
        } ?? MeetingCopy.Detail.unfiled)
        let folder = try #require(page.frame("Change folder") ?? page.frame("Add to folder"))
        let words = NotesEditorLayout.textWidth(name, size: TranscriberStep.text13, weight: .regular)
        #expect(folder.width >= words + rem(TranscriberStep.space4), "no room for a caret in \(folder)")
        let image = try #require(page.snapshot())
        #expect(brightest(image, folder, viewWidth: 1_225) > 0.85)
    }

    @Test("The capture mode of a live meeting reads in white")
    func captureModeIsWhite() async throws {
        let page = try await MeetingPageProbe.make(recording: true)
        defer { page.close() }
        await page.show()
        // The page bar says the same words in white, so only the dropdown under the head counts.
        let title = MeetingCaptureModeControl.segmentTitle(for: .call)
        let mode = try #require(page.controls.filter { $0.text.contains { $0.contains(title) } }
            .compactMap { page.frame($0) }.first { $0.minY > 100 })
        // The caret at the end is bright either way, so only the words are read.
        var words = mode
        words.size.width = max(mode.width - rem(TranscriberStep.space5), 0)
        let image = try #require(page.snapshot())
        #expect(brightest(image, words, viewWidth: 1_225) > 0.85, "\(mode)")
    }

    @Test("A numbered line is as large as a bullet")
    func numberedLinesShareTheBodySize() async throws {
        let page = try await MeetingPageProbe.make { library, id in
            try library.store.updateMeetingNotes(id: id, formattedNotes: "## Notes\n\n- Plain bullet\n\n1. Numbered line\n")
        }
        defer { page.close() }
        await page.show()
        let storage = try #require(page.editor?.textStorage)
        func size(_ words: String) throws -> CGFloat {
            let range = (storage.string as NSString).range(of: words)
            try #require(range.location != NSNotFound, "\(words) not in \(storage.string)")
            return try #require(storage.attribute(.font, at: range.location, effectiveRange: nil) as? NSFont).pointSize
        }
        #expect(try size("Numbered line") == size("Plain bullet"))
    }

    @Test("A numbered line of the reading view is as large as the words around it", arguments: [(false, false), (true, false), (true, true)])
    func readingDecisionsFollowTheBody(alignsToPageEdge: Bool, compact: Bool) throws {
        let notes = "## Decisions\n\nPlain words.\n\n1. Numbered line\n"
        let view = MeetingNotesView(markdown: notes, alignsToPageEdge: alignsToPageEdge, compact: compact)
        let probe = RenderedViewProbe(view.frame(width: 500), width: 500, height: 300)
        defer { probe.close() }
        func height(_ words: String) throws -> CGFloat {
            try #require(probe.nodes.first { $0.text.contains(words) }, "\(probe.strings)").frame.height
        }
        #expect(abs(try height("Numbered line") - height("Plain words.")) <= 1)
    }

    @Test("The owner and the date of a task are as large as its words")
    func taskChipsShareTheRowSize() {
        #expect(NotesEditorMetrics.ownerNameSize == NotesEditorMetrics.taskTextSize)
        let chips = TranscriberTaskChips(owner: "Avery Quinn", due: "Fri 10")
        let probe = RenderedViewProbe(chips.frame(width: 360), width: 360, height: 60)
        defer { probe.close() }
        let line = NotesEditorLayout.lineHeight(of: AppFonts.font(size: rem(NotesEditorMetrics.taskTextSize)))
        for words in ["Avery Quinn", "Fri 10"] {
            let height = probe.nodes.first { $0.text.contains(words) }?.frame.height ?? 0
            #expect(height >= line - 1, "\(words) is \(height) tall")
        }
        // The face, the whole name and the caret stand inside the owner chip.
        let beside = rem(NotesEditorMetrics.ownerChipPaddingX + NotesEditorMetrics.ownerChipPaddingRight
            + NotesEditorMetrics.ownerAvatarSize + NotesEditorMetrics.dueChipGlyphSize) + 2 * TranscriberTheme.spacing4
        let name = NotesEditorLayout.textWidth("Avery Quinn", size: NotesEditorMetrics.ownerNameSize)
        #expect(beside + name <= rem(NotesEditorMetrics.taskOwnerChipWidth), "\(beside + name)")
        #expect(NotesDrawnBlockView.nestedTextSize(isTask: false) == NotesEditorMetrics.bodySize)
    }

    @Test("The count stands on a heading only where the tasks follow that heading")
    func countStandsOverItsTasks() {
        let summary = NotesBlockDocument.parse("## Summary\nWords about it.\n\n- [ ] A\n").blocks
        let firstTask = summary.first { $0.kind == .task }?.id
        #expect(NotesEditorLayout.taskHeadingID(in: summary) == nil)
        #expect(NotesEditorLayout.taskLineID(in: summary) == firstTask)
        let follow = NotesBlockDocument.parse("## Follow-up\n\n- [ ] A\n").blocks
        #expect(NotesEditorLayout.taskHeadingID(in: follow) == follow.first?.id)
        #expect(NotesEditorLayout.taskLineID(in: follow) == nil)
    }

    @Test("The switch and count stand right over the first task under other words")
    func countIsDrawnOverTheTask() async throws {
        let page = try await MeetingPageProbe.make { library, id in
            try library.store.updateMeetingNotes(
                id: id, formattedNotes: "## Summary\n\nWords about the plan.\n\nMore words.\n\n- [ ] Draft the note\n")
        }
        defer { page.close() }
        await page.show()
        let order = try #require(page.frame(NotesTaskOrder.byOwnerTitle))
        let words = try #require(page.editor)
        let range = (words.string as NSString).range(of: "Draft the note")
        let onScreen = words.firstRect(forCharacterRange: range, actualRange: nil)
        let window = try #require(words.window)
        let task = window.frame.height - window.convertFromScreen(onScreen).maxY
        #expect(order.maxY <= task + 1 && task - order.maxY < 32, "switch \(order), task at \(task)")
    }

    @Test("Details under the notes starts on their edge")
    func stackedDetailsHaveNoSideRule() {
        func titleStart(standsBelow: Bool) -> CGFloat {
            let pane = TranscriberDetailPane(title: "Details", storedWidth: 300, standsBelow: standsBelow,
                                             content: { Text("Row") }, empty: { EmptyView() })
            let probe = RenderedViewProbe(pane, width: 300, height: 300)
            defer { probe.close() }
            let row = probe.nodes.first { $0.text.contains("Row") }?.frame.minX ?? -1
            // Both panes stand in a window at the same place on screen.
            return row
        }
        #expect(abs(titleStart(standsBelow: false) - titleStart(standsBelow: true) - TranscriberTheme.spacing20) <= 1)
    }

    @Test("The speaker sheet is as wide as its longest row, up to the widest dropdown")
    func speakerSheetFitsItsRows() {
        let base = MeetingSpeakerAssignmentView.width
        #expect(MeetingSpeakerAssignmentView.width(holding: []) == base)
        let long = "Quillet design review with the partner teams · 08.10.2025"
        let wide = MeetingSpeakerAssignmentView.width(holding: [long])
        #expect(wide > base && wide <= MeetingSpeakerAssignmentView.widestWidth)
    }
}
