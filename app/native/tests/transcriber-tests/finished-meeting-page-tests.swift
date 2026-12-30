// ───────────────────────────────────────────────────────────────
// MODULE: Finished Meeting Page Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The presses of a finished meeting and of a Calendar task, made on the whole page: a time that
// opens its lines, sound that can be stopped, a search that stays, and failures with another try.
import AppKit
import Foundation
import SwiftUI
import Testing
@testable import TranscriberApp
@testable import TranscriberCore

@MainActor
@Suite("Finished meeting page", .serialized)
struct FinishedMeetingPageTests {
    private let transcript = """
    [00:00:05] You: Thanks for joining, the date is what we settle today.
    [00:00:31] Speaker 1: The old exporter stays until the migration ends.
    [00:01:02] You: Who checks the import on a clean Mac?
    [00:01:15] Speaker 1: I test the exporter on my own machine.
    [00:01:40] You: Then the exporter ships on Friday.
    """
    private let decision = "## Decisions\n1. Keep the exporter. [00:31](#t=31)\n"

    private func picture(_ name: String, _ bitmap: NSBitmapImageRep?) throws {
        guard let folder = ProcessInfo.processInfo.environment["TRANSCRIBER_TASK_SHOTS"] else { return }
        try #require(bitmap?.representation(using: .png, properties: [:]))
            .write(to: URL(fileURLWithPath: folder).appendingPathComponent("\(name).png"))
    }

    private func meeting(in library: SampleLibrary, notes: String) -> Int64 {
        let start = Date(timeIntervalSince1970: 1_775_000_000)
        return (try? library.store.insertMeeting(
            title: "Planning", calendarEventID: nil, startTime: start, endTime: start.addingTimeInterval(120),
            rawTranscript: transcript, formattedNotes: notes, micAudioPath: nil, systemAudioPath: nil)) ?? -1
    }

    private func wait(_ page: MeetingPageProbe, until ready: () -> Bool) async {
        for _ in 0..<150 where !ready() { await page.settle(2) }
    }

    private func views<Found: NSView>(_ type: Found.Type, in view: NSView?) -> [Found] {
        guard let view else { return [] }
        return ((view as? Found).map { [$0] } ?? []) + view.subviews.flatMap { views(type, in: $0) }
    }

    @Test("a pressed time on a narrow page brings its lines into view")
    func narrowProofComesIntoView() async throws {
        let filler = (1...30).map { "The team went through point \($0) of the plan." }.joined(separator: "\n\n")
        let page = try await MeetingPageProbe.make(width: 740, height: 600, meeting: {
            meeting(in: $0, notes: decision + "\n## Notes\n" + filler)
        })
        defer { page.close() }
        await page.show()
        let chip = try #require(page.control(TranscriberTimeLinkLogic.accessibilityLabel(time: "00:31", verb: .seek))
                                ?? page.control(TranscriberTimeLinkLogic.accessibilityLabel(time: "00:31", verb: .play)))
        #expect(chip.press())
        await page.settle(20)
        let heading = try #require(page.allNodes.first { $0.text.contains { $0.hasPrefix("Said at") } },
                                   "the press opened no lines")
        let title = try #require(page.frame(heading))
        try picture("r6-1-narrow-proof", page.snapshot())
        #expect(title.minY >= 0 && title.maxY <= 600, "The lines stand out of sight at \(title.minY)")
        let scrolled = page.pageScroll?.contentView.bounds.minY ?? 0
        #expect(title.minY + scrolled > 600, "The note is too short to push the lines out of sight")
    }

    @Test("Play in the lines around a time turns to Pause on the page and stops the sound")
    func pageOffersPause() async throws {
        let page = try await MeetingPageProbe.make(meeting: { meeting(in: $0, notes: decision) },
                                                   prepare: { library, id in
            let file = library.support.appendingPathComponent("silence.wav")
            try WavWriter.writeWAV(samples: [Float](repeating: 0, count: 16_000 * 120), to: file)
            try library.store.updateMeetingSavedRecordingPath(id: id, path: file.path)
        })
        defer { page.close() }
        let label = TranscriberTimeLinkLogic.accessibilityLabel(time: "00:31", verb: .play)
        await page.show()
        await wait(page) { page.control(label) != nil }
        // The details pane reads the recording first, as it does before a person presses a time.
        await page.settle(30)
        try await page.press(label)
        #expect(page.has("Said at"))
        // The chip in the note and the button of the pane say the same words. The pane stands at the right.
        func paneButton() -> RenderedAccessibilityNode? {
            page.allNodes.filter { $0.label == label && $0.role == "AXButton" }
                .max { (page.frame($0)?.maxX ?? 0) < (page.frame($1)?.maxX ?? 0) }
        }
        #expect(try #require(paneButton()).press())
        await wait(page) { page.control(NotesCopy.Outline.pause) != nil }
        #expect(page.controlCount(label) == 1, "The pane does not say the sound plays")
        try picture("r6-2-page-pause", page.snapshot())
        try await page.press(NotesCopy.Outline.pause)
        await wait(page) { page.control(NotesCopy.Outline.pause) == nil }
        #expect(page.control(NotesCopy.Outline.pause) == nil, "The sound did not stop")
    }

    @Test("the search of the transcript stands as before after an edit is done")
    func searchStaysAfterDone() async throws {
        let page = try await MeetingPageProbe.make(meeting: { meeting(in: $0, notes: "## Summary\nShip it.") })
        defer { page.close() }
        await page.show()
        try await page.press(MeetingCopy.Detail.transcriptTab)
        func findField() -> NSTextField? {
            guard let spoken = page.frame(MeetingCopy.Transcript.findInTranscript) else { return nil }
            let height = page.hostWindow.frame.height
            return views(NSTextField.self, in: page.hostWindow.contentView).first {
                let place = $0.convert($0.bounds, to: nil)
                return $0.isEditable && spoken.contains(CGPoint(x: place.midX, y: height - place.midY))
            }
        }
        await wait(page) { findField() != nil }
        let field = try #require(findField())
        #expect(page.hostWindow.makeFirstResponder(field))
        let typing = try #require(field.currentEditor() as? NSTextView)
        typing.insertText("exporter", replacementRange: typing.selectedRange())
        await page.settle(20)
        try await page.press(MeetingCopy.Transcript.nextMatch)
        let second = TranscriberMatchCount.findPosition(1, count: 3)
        #expect(page.has(second))

        page.chrome.actionsRequest += 1
        func editRow() -> RenderedAccessibilityNode? {
            page.controls.first { $0.label?.contains(MeetingCopy.Detail.editTranscript) == true }
        }
        await wait(page) { editRow() != nil }
        #expect(try #require(editRow(), "no way to edit").press())
        let range = TranscriptPlace(query: "exporter", matchIndex: 1).editorRange(in: transcript)
        func editor() -> NSTextView? {
            views(NSTextView.self, in: page.hostWindow.contentView).first { $0.string == transcript }
        }
        await wait(page) { editor()?.selectedRange() == range }
        #expect(editor()?.selectedRange() == range, "The editor did not open on the found word")

        try await page.press(MeetingCopy.Shared.done)
        await wait(page) { page.has(second) }
        try picture("r6-2-search-after-done", page.snapshot())
        #expect(page.has(second), "The search was lost")
        #expect(findField()?.stringValue == "exporter")
    }

    @Test("Try again after a failed summary asks the service again, whether it fails or not")
    func tryAgainAsksAgain() async throws {
        let failed = MeetingSummaryClient.summaryFailureNotes(
            transcript: transcript, meetingTitle: "Planning", error: NSError(domain: "synthetic", code: 1))
        var asked = URL(fileURLWithPath: "/")
        var service = URL(fileURLWithPath: "/")
        func script(_ works: Bool) throws {
            try """
            #!/bin/sh
            cat > /dev/null
            echo asked >> '\(asked.path)'
            \(works ? "" : "exit 1")
            printf '%s' '{"type":"result","is_error":false,"result":"## Summary\\nThe exporter ships."}'
            """.write(to: service, atomically: true, encoding: .utf8)
            try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: service.path)
        }
        let page = try await MeetingPageProbe.make(meeting: { meeting(in: $0, notes: failed) },
                                                   prepare: { library, _ in
            asked = library.support.appendingPathComponent("asked.txt")
            service = library.support.appendingPathComponent("claude")
            library.controller.updateConfig {
                $0.meetingSummaryBackend = MeetingSummaryBackendOption.claudeCode.backend
                $0.claudeCodeExecutablePath = service.path
                $0.meetingSummaryRetryCount = 0
            }
        })
        defer { page.close() }
        func times() -> Int { (try? String(contentsOf: asked, encoding: .utf8))?.split(separator: "\n").count ?? 0 }
        await page.show()
        func offersRetry() -> Bool { page.control(MeetingCopy.Detail.tryAgain)?.isEnabledForAccessibility == true }

        try script(false)
        await wait(page) { offersRetry() }
        try await page.press(MeetingCopy.Detail.tryAgain)
        await wait(page) { times() > 0 && offersRetry() }
        let first = times()
        #expect(first > 0, "nobody was asked")
        #expect(page.has(MeetingCopy.Detail.summaryFailedTitle))
        #expect(page.record.map { MeetingSummaryClient.isSummaryFailureNotes($0.formattedNotes) } == true)
        try picture("r6-3-retry-failed", page.snapshot())

        try script(true)
        try await page.press(MeetingCopy.Detail.tryAgain)
        await wait(page) { !page.has(MeetingCopy.Detail.summaryFailedTitle) }
        #expect(times() > first)
        #expect(page.record?.formattedNotes.contains("The exporter ships.") == true)
        #expect(!page.has(MeetingCopy.Detail.summaryFailedTitle))
        try picture("r6-3-retry-worked", page.snapshot())
    }

    // MARK: - Calendar tasks

    private static func date(_ day: Int, _ hour: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))!
    }

    private let task = "## Action items\n- [ ] Send the draft"
    private let moved = "## Action items\n- [ ] Something else"

    private func library() throws -> (TranscriberController, DictationStore, MeetingRecord, URL) {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("transcriber-tick-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let store = DictationStore(databaseURL: root.appendingPathComponent("transcriber.db"))
        try store.migrateIfNeeded()
        let configStore = makeTestConfigStore(supportDirectory: root)
        configStore.save(AppConfig())
        let controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: root, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: configStore)
        let start = Self.date(10, 9)
        let id = try store.insertMeeting(
            title: "Planning", calendarEventID: nil, startTime: start, endTime: start.addingTimeInterval(1_500),
            rawTranscript: transcript, formattedNotes: task, micAudioPath: nil, systemAudioPath: nil)
        controller.syncAppState()
        return (controller, store, try #require(try store.meeting(id: id)), root)
    }

    /// Ticks, lets it fail, asks again while it still fails, then lets it work.
    private func tickFailsThenWorks(_ probe: RenderedViewProbe<some View>, store: DictationStore, id: Int64,
                                    box: String, shot: String) async throws {
        let words = MeetingsTaskTick.changedMeanwhile
        var spoken: [String] = []
        let say = TranscriberToastSpeech.say
        TranscriberToastSpeech.say = { spoken.append($0) }
        TranscriberToastSpeech.forget()
        defer { TranscriberToastSpeech.say = say }
        func heard() -> Int { spoken.filter { $0 == words }.count }
        func wait(until ready: () -> Bool) async {
            for _ in 0..<60 where !ready() { await probe.settle(2) }
        }
        try store.updateMeetingNotes(id: id, formattedNotes: moved)
        await wait { probe.node(label: box) != nil }
        #expect(try #require(probe.node(label: box), "no task to tick").press())
        await wait { heard() == 1 }
        #expect(heard() == 1, "Not said: \(spoken)")
        try picture("\(shot)-failed", probe.snapshot())
        let retry = try #require(probe.node(label: MeetingCopy.Shared.tryAgain), "no other try")
        // Later than the moment in which the same words are not said twice.
        TranscriberToastSpeech.forget()
        #expect(retry.press())
        await wait { heard() == 2 }
        #expect(heard() == 2, "A try that fails again is silent: \(spoken)")

        try store.updateMeetingNotes(id: id, formattedNotes: task)
        #expect(try #require(probe.node(label: MeetingCopy.Shared.tryAgain)).press())
        await wait { probe.node(label: MeetingCopy.Shared.tryAgain) == nil }
        #expect(try store.meeting(id: id)?.formattedNotes.contains("- [x] Send the draft") == true)
        #expect(probe.node(label: MeetingCopy.Shared.tryAgain) == nil)
    }

    @Test("a tick that fails on the new Calendar page is shown, said and tried again")
    func newCalendarPageTick() async throws {
        let (controller, store, record, root) = try library()
        defer { try? FileManager.default.removeItem(at: root) }
        let now = Self.date(10, 13)
        let model = CalendarScreenModel(store: nil)
        let context = CalendarScreenContext(
            appState: controller.appState, controller: controller, model: model,
            gate: CalendarScreenCommit(appState: controller.appState, controller: controller, model: model),
            span: CalendarScreenSpan.make(mode: .week, anchor: now, gridWidth: 900, calendar: .current),
            data: CalendarScreenData(inputs: CalendarPageRenderInput(now: now, recorded: [record]).inputs(),
                                     recordedLanded: true, eventsLanded: true),
            now: now)
        let probe = RenderedViewProbe(CalendarScreenPanelView(context: context)
            .background(TranscriberTheme.backgroundRaised), width: 360, height: 700)
        defer { probe.close() }
        await probe.settle()
        try await tickFailsThenWorks(probe, store: store, id: record.id,
                                     box: "Mark as done", shot: "r6-4-new-calendar")
    }
}
