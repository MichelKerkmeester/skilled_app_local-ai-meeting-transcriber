// ───────────────────────────────────────────────────────────────
// MODULE: Transcript Daylight Saving Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
import TranscriberCore
@testable import TranscriberApp

/// Lines carry the time on the clock, which jumps or runs twice when daylight saving changes.
@Suite("Transcript times across a daylight saving change")
struct TranscriptDaylightSavingTests {
    private static let amsterdam = TimeZone(identifier: "Europe/Amsterdam")!
    private static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = amsterdam
        return calendar
    }

    /// 01:50 summer or winter time, the ten minutes before the clock changes at night.
    private static func start(month: Int, day: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: 1, minute: 50))!
    }

    // Fifteen and eighty minutes in. In March the clock goes from 02:00 to 03:00.
    @Test("a line after the clock went forward keeps its place in the recording")
    func springForward() {
        let start = Self.start(month: 3, day: 29)
        let transcript = "[01:55:00] You: before\n[03:05:00] You: after\n[04:10:00] You: later"
        let lines = SpeakerBackfillService.labelLines(transcript: transcript, timelineStart: start,
                                                      timeZone: Self.amsterdam)
        #expect(lines.map(\.start) == [300, 900, 4_800])
        #expect(TranscriptPlayback.offset(lineTime: "03:05:00", meetingStart: start, recordingDuration: 6_000,
                                          calendar: Self.calendar) == 900)
        #expect(TranscriptTimeBase.fitsRecording(stamps: [6_900, 11_100, 15_000], start: start, pauses: MeetingPauses(),
                                                 recordedLength: 4_900, timeZone: Self.amsterdam))
    }

    // In October the clock goes from 03:00 back to 02:00, so 02:10 comes twice.
    @Test("a line in the hour the clock runs twice follows the line before it")
    func fallBack() {
        let start = Self.start(month: 10, day: 25)
        let transcript = "[01:55:00] You: before\n[02:10:00] You: first pass\n[02:55:00] You: on\n"
            + "[02:05:00] You: second pass\n[02:10:00] You: again\n[03:05:00] You: after"
        let lines = SpeakerBackfillService.labelLines(transcript: transcript, timelineStart: start,
                                                      timeZone: Self.amsterdam)
        #expect(lines.map(\.start) == [300, 1_200, 3_900, 4_500, 4_800, 8_100])
    }

    @Test("a recording that starts in the first pass places the second one after it")
    func startsInsideTheRepeatedHour() {
        // 02:50 summer time, a quarter of an hour before the clock reads 02:05 again.
        let start = Self.calendar.date(from: DateComponents(year: 2026, month: 10, day: 25, hour: 1, minute: 50))!
            .addingTimeInterval(3_600)
        #expect(TranscriptTimeBase.passedSeconds(of: 2 * 3_600 + 300, since: start, timeZone: Self.amsterdam) == 900)
    }

    @Test("a night without a change reads as it did")
    func ordinaryNight() {
        let start = Self.start(month: 12, day: 29)
        #expect(TranscriptTimeBase.passedSeconds(ofStamps: [6_600, 10_200, 6_599], since: start, timeZone: Self.amsterdam)
                == [0, 3_600, -1])
    }
}
