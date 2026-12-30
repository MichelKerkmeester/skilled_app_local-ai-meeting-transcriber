// ───────────────────────────────────────────────────────────────
// MODULE: Recording Clock Cost Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// A paused recording's clock stands still, so nothing may ask for the time again until the
// recording goes on. The hosts stand far off every screen and are never ordered in.
import AppKit
import SwiftUI
import Testing
@testable import TranscriberApp

@Suite("RecordingClockCost", .serialized)
@MainActor
struct RecordingClockCostTests {
    private final class Reads {
        var count = 0
        var paused = true
    }

    private func host(_ model: MeetingRecorderModel) -> NSWindow {
        let view = NSHostingView(rootView: MeetingRecorderView(model: model))
        view.frame = NSRect(x: 0, y: 0, width: 420, height: 80)
        let window = NSWindow(contentRect: NSRect(x: -20_000, y: -20_000, width: 420, height: 80),
                              styleMask: [.borderless], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = view
        view.layoutSubtreeIfNeeded()
        return window
    }

    private func model(hidden: Bool, reads: Reads) -> MeetingRecorderModel {
        let model = MeetingRecorderModel()
        model.isHidden = hidden
        model.isPaused = reads.paused
        let start = Date(timeIntervalSinceNow: -90)
        model.recordedTime = {
            reads.count += 1
            var time = MeetingRecordedTime(startedAt: start)
            if reads.paused { time.setPaused(true, at: start.addingTimeInterval(65)) }
            return time
        }
        return model
    }

    private func readsOverTwoSeconds(_ reads: Reads) async throws -> Int {
        let before = reads.count
        try await Task.sleep(for: .milliseconds(2_200))
        return reads.count - before
    }

    @Test("a paused recorder asks for no time, and asks again once it records", arguments: [false, true])
    func pausedRecorderRests(hidden: Bool) async throws {
        let reads = Reads()
        let model = model(hidden: hidden, reads: reads)
        let window = host(model)
        defer { window.contentView = nil }
        try await Task.sleep(for: .milliseconds(700))

        #expect(try await readsOverTwoSeconds(reads) == 0)

        reads.paused = false
        model.isPaused = false
        try await Task.sleep(for: .milliseconds(200))
        #expect(try await readsOverTwoSeconds(reads) >= 2)

        reads.paused = true
        model.isPaused = true
        try await Task.sleep(for: .milliseconds(700))
        #expect(try await readsOverTwoSeconds(reads) == 0)
    }
}

@Suite("RecordingClockSchedule")
struct RecordingClockScheduleTests {
    private let now = Date(timeIntervalSince1970: 1_750_000_000)

    private func recorded(paused: Bool) -> MeetingRecordedTime {
        var time = MeetingRecordedTime(startedAt: now)
        time.setPaused(paused, at: now)
        return time
    }

    private func dates(_ schedule: MeetingClockSchedule) -> [Date] {
        Array(schedule.entries(from: now, mode: .normal).prefix { $0 < now.addingTimeInterval(60) })
    }

    @Test("a paused clock has one entry in a minute, a running one keeps its cadence")
    func entries() {
        for interval in [0.5, 1.0] {
            let still = MeetingClockSchedule(every: interval, paused: true, recorded: recorded(paused: true), from: now)
            #expect(dates(still) == [now])
            let running = MeetingClockSchedule(every: interval, paused: false, recorded: recorded(paused: false), from: now)
            #expect(dates(running) == Array(PeriodicTimelineSchedule(from: now, by: interval)
                .entries(from: now, mode: .normal).prefix { $0 < now.addingTimeInterval(60) }))
        }
    }

    @Test("a clock keeps ticking while the two readings disagree or none is published")
    func disagreement() {
        for (paused, time) in [(true, recorded(paused: false)), (false, recorded(paused: true)), (true, nil)] {
            #expect(!MeetingClockSchedule(every: 1, paused: paused, recorded: time, from: now).isStill)
        }
    }
}
