// ───────────────────────────────────────────────────────────────
// MODULE: Scroll Cost Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import Observation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

// Scrolling a long chat and a long transcript: the fade under the last message may only
// publish when it crosses the fold, and the transcript's shown rows and speaker names may
// only be worked out again when the messages, the filter or a shown name actually change.

@Suite("ScrollCost", .serialized)
@MainActor
struct ScrollCostTests {
    @Test("one hundred scroll steps on one side of the fold publish nothing, two crossings publish twice")
    func steadyFadePublishesOnlyCrossings() {
        let measured = ChatMeasuredSizes()
        measured.updateConversationViewport(100)
        measured.updateConversationEnd(300)
        #expect(measured.conversationFadeShows, "the fade did not stand with the end below the fold")

        let before = PerformanceCounters.value(.chatFadePublications)
        for step in 0..<100 {
            measured.updateConversationEnd(300 + CGFloat(step))
        }
        let steady = PerformanceCounters.value(.chatFadePublications) - before
        #expect(steady == 0, "scrolling on one side of the fold published the end \(steady) times")

        measured.updateConversationEnd(80)
        #expect(!measured.conversationFadeShows, "the fade still stood with the end above the fold")
        measured.updateConversationEnd(400)
        #expect(measured.conversationFadeShows, "the fade did not stand again below the fold")
        let crossings = PerformanceCounters.value(.chatFadePublications) - before
        #expect(crossings == 2, "two crossings of the fold published \(crossings) times, not twice")

        // A viewport change that crosses the fold is a crossing too, and one that does not is not.
        measured.updateConversationViewport(500)
        #expect(!measured.conversationFadeShows, "the fade still stood after the viewport grew past the end")
        let afterViewport = PerformanceCounters.value(.chatFadePublications) - before
        #expect(afterViewport == 3, "the viewport crossing published \(afterViewport - 2) times, not once")
        measured.updateConversationViewport(501)
        let steadyViewport = PerformanceCounters.value(.chatFadePublications) - before
        #expect(steadyViewport == 3, "a viewport step on one side of the fold published again")
    }

    @Test("a redrawn transcript rebuilds no projection, and one speaker edit rebuilds it once")
    func transcriptProjectionRebuildsOnlyOnEdit() async throws {
        var transcript = ""
        for index in 0..<120 {
            let speaker = index % 2 == 0 ? "Speaker 1" : "Speaker 2"
            transcript += "[00:\(String(format: "%02d", index % 60)):\(String(format: "%02d", index % 60))] \(speaker): Invented words number \(index).\n"
        }
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("scroll-cost-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent("transcriber.db")
        let store = DictationStore(databaseURL: url)
        try store.migrateIfNeeded()
        let meetingID = try store.insertMeeting(
            title: "Invented meeting", calendarEventID: nil,
            startTime: Date(timeIntervalSince1970: 1_750_000_000),
            endTime: Date(timeIntervalSince1970: 1_750_003_600),
            rawTranscript: transcript, formattedNotes: "", micAudioPath: nil,
            systemAudioPath: nil, savedRecordingPath: nil, folderID: nil)
        let names = MeetingSpeakerNamesModel(meetingID: meetingID, databaseURL: url)
        await names.reload()

        let tick = ScrollCostTick()
        let probe = RenderedViewProbe(
            ScrollCostProbe(transcript: transcript, names: names, tick: tick),
            width: 900, height: 520)
        defer { probe.close() }
        await probe.settle(30, milliseconds: 20)
        #expect(probe.node(containing: "Speaker 1") != nil, "no Speaker 1 row was drawn")

        let warm = PerformanceCounters.value(.transcriptProjectionBuilds)
        tick.value += 1
        await probe.settle(20, milliseconds: 20)
        let redraw = PerformanceCounters.value(.transcriptProjectionBuilds) - warm
        #expect(redraw == 0, "a redraw with unchanged inputs rebuilt the transcript projection \(redraw) times")

        _ = try store.confirmSpeakerAsNewPerson(meetingID: meetingID, route: .system,
                                                label: "Speaker 1", name: "Avery Quinn")
        await names.reload()
        await probe.settle(30, milliseconds: 20)
        let edit = PerformanceCounters.value(.transcriptProjectionBuilds) - warm
        #expect(edit == 1, "one speaker edit rebuilt the transcript projection \(edit) times, not once")
        #expect(probe.node(containing: "Avery Quinn") != nil, "the edited name Avery Quinn was never drawn")
    }
}

@Observable
private final class ScrollCostTick {
    var value = 0
}

private struct ScrollCostProbe: View {
    let transcript: String
    let names: MeetingSpeakerNamesModel
    @Bindable var tick: ScrollCostTick

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Tick \(tick.value)")
            MeetingTranscriptView(transcript: transcript, speakerNames: names)
        }
    }
}
