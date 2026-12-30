// ───────────────────────────────────────────────────────────────
// MODULE: Recording Clicks Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import os
import Testing
import TranscriberCore
@testable import TranscriberApp

/// The checkpoint save used to run on the main thread inside every live chunk, opening a connection
/// and committing there. These checks feed invented chunks through the worker that now owns the
/// save, with a recording that goes on while other main-thread work runs.
@MainActor
@Suite("RecordingClicks", .serialized)
struct RecordingClicksTests {
    private struct SavedLine: Sendable {
        let meetingID: Int64
        let start: Double
        let text: String
    }

    private func entry(_ index: Int, _ text: String? = nil) -> LiveTranscriptCheckpointEntry {
        LiveTranscriptCheckpointEntry(
            timestampLabel: "00:01:00", speaker: "You",
            startSeconds: Double(index), endSeconds: Double(index) + 0.5,
            text: text ?? "word \(index)"
        )
    }

    @Test("a thousand chunks save in order, per meeting, with nothing lost or doubled")
    func order() async throws {
        let saved = OSAllocatedUnfairLock<[SavedLine]>(initialState: [])
        let worker = LiveTranscriptWorker { meetingID, entries in
            saved.withLock { lines in
                lines += entries.map { SavedLine(meetingID: meetingID, start: $0.startSeconds, text: $0.text) }
            }
        }
        for index in 0..<1_000 {
            let meetingID: Int64 = index.isMultiple(of: 2) ? 11 : 22
            let outcome = await worker.appendLiveCheckpoints(meetingID: meetingID, entries: [entry(index)])
            #expect(outcome == .committed)
        }
        for meetingID: Int64 in [11, 22] {
            let expected = (0..<1_000).filter { ($0.isMultiple(of: 2) ? 11 : 22) == meetingID }.map { "word \($0)" }
            let actual = saved.withLock { $0.filter { $0.meetingID == meetingID }.map(\.text) }
            #expect(actual == expected)
        }

        await worker.seal()
        let late = await worker.appendLiveCheckpoints(meetingID: 11, entries: [entry(1_000)])
        #expect(late == .sealed)
        #expect(saved.withLock { $0.count } == 1_000)
    }

    @Test("the main thread goes on while a save is in flight, and the recording goes on with it")
    func clicksDuringSave() async throws {
        let gate = DispatchSemaphore(value: 0)
        let entered = OSAllocatedUnfairLock(initialState: false)
        let timedOut = OSAllocatedUnfairLock(initialState: false)
        let first = OSAllocatedUnfairLock(initialState: true)
        let saved = OSAllocatedUnfairLock<[String]>(initialState: [])
        let worker = LiveTranscriptWorker { _, entries in
            let isFirst = first.withLock { take in let was = take; take = false; return was }
            if isFirst {
                entered.withLock { $0 = true }
                if gate.wait(timeout: .now() + 10) == .timedOut { timedOut.withLock { $0 = true } }
            }
            saved.withLock { $0 += entries.map(\.text) }
        }
        let firstSave = Task { await worker.appendLiveCheckpoints(meetingID: 7, entries: [entry(0, "first")]) }
        // Wait until the save is inside the fake store, then do main-thread work: clicks, in effect.
        for _ in 0..<200 where !entered.withLock({ $0 }) { try await Task.sleep(for: .milliseconds(10)) }
        #expect(entered.withLock { $0 })
        var clicks = 0
        for _ in 0..<1_000 { clicks += 1 }
        #expect(clicks == 1_000)
        #expect(!timedOut.withLock { $0 }, "the main thread was held by the save")

        gate.signal()
        #expect(await firstSave.value == .committed)
        // The recording goes on: later chunks save behind the first, in order.
        for index in 1...20 {
            #expect(await worker.appendLiveCheckpoints(meetingID: 7, entries: [entry(index)]) == .committed)
        }
        #expect(saved.withLock { $0 } == (["first"] + (1...20).map { "word \($0)" }))
    }

    @Test("a failed save is reported, shown anyway by the caller, and costs no later line")
    func failedSaveKeepsGoing() async throws {
        let saved = OSAllocatedUnfairLock<[String]>(initialState: [])
        let worker = LiveTranscriptWorker { _, entries in
            if entries.contains(where: { $0.text == "boom" }) {
                throw NSError(domain: "RecordingClicks", code: 1, userInfo: [NSLocalizedDescriptionKey: "no room"])
            }
            saved.withLock { $0 += entries.map(\.text) }
        }
        #expect(await worker.appendLiveCheckpoints(meetingID: 3, entries: [entry(0, "kept one")]) == .committed)
        #expect(await worker.appendLiveCheckpoints(meetingID: 3, entries: [entry(1, "boom")]) == .failed)
        #expect(await worker.appendLiveCheckpoints(meetingID: 3, entries: [entry(2, "kept two")]) == .committed)
        #expect(saved.withLock { $0 } == ["kept one", "kept two"])
    }

    @Test("chunks save to a real store with no connection opened on the main thread")
    func savesToStoreOffMainThread() async throws {
        let support = FileManager.default.temporaryDirectory
            .appendingPathComponent("transcriber-recording-clicks-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: support) }
        let databaseURL = support.appendingPathComponent("transcriber.db")
        let store = DictationStore(databaseURL: databaseURL)
        try store.migrateIfNeeded()
        let now = Date()
        let meetingID = try store.insertMeeting(
            title: "Synthetic meeting", calendarEventID: nil, startTime: now,
            endTime: now.addingTimeInterval(60), rawTranscript: "", formattedNotes: "",
            micAudioPath: nil, systemAudioPath: nil
        )
        let worker = LiveTranscriptWorker(databaseURL: databaseURL)
        let connectionsBefore = PerformanceCounters.value(.mainThreadConnection, scope: databaseURL.path)
        for index in 0..<200 {
            #expect(await worker.appendLiveCheckpoints(meetingID: meetingID, entries: [entry(index)]) == .committed)
        }
        #expect(PerformanceCounters.value(.mainThreadConnection, scope: databaseURL.path) == connectionsBefore,
                "a checkpoint save opened a connection on the main thread")
        await worker.seal()

        let text = try store.liveTranscriptCheckpointText(meetingID: meetingID)
        let lines = text?.split(separator: "\n") ?? []
        #expect(lines.count == 200)
        #expect(lines.first?.contains("word 0") == true)
        #expect(lines.last?.contains("word 199") == true)
    }
}
