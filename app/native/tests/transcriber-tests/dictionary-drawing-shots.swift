// ───────────────────────────────────────────────────────────────
// MODULE: Dictionary Drawing Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The states of the Dictionary page with the words of its approved drawing, for the screenshot
// reference. Every word, meeting and name is invented.
import AppKit
import AVFoundation
import SQLite3
import SwiftUI
import Testing
@testable import TranscriberCore
@testable import TranscriberApp

@MainActor
enum DictionaryDrawingShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    private static let window = NSSize(width: 1120, height: 660)
    private static let began = Date(timeIntervalSince1970: 1_796_083_200)
    /// How far into its stretch the review player stands when the page opens.
    private static let reviewPlayedShare: CGFloat = 0.4

    /// The drawn words from the newest, each with its category, heard forms and corrections.
    private static let drawn: [(word: String, category: CustomWordCategory, forms: [String], count: Int)] = [
        ("Zorvane", .company, ["sorvane", "zorban"], 14),
        ("Quillet", .product, ["quilt", "quillette"], 22),
        ("Fen-Karu", .company, ["fan caroo"], 6),
        ("Halvik", .company, ["half week", "halvic", "hall vick"], 31),
        ("Telodo", .product, ["tell auto"], 9),
        ("Silparth", .company, ["sill path"], 4),
        ("OKR", .term, ["okay are"], 12),
    ]

    private static var words: [CustomWord] {
        var index = 0
        return drawn.enumerated().flatMap { position, row in
            row.forms.map { form in
                index += 1
                return CustomWord(id: SampleLibrary.fixedID(700 + index), word: form, replacement: row.word,
                                  addedAt: began.addingTimeInterval(TimeInterval(-position * 3_600)),
                                  category: row.category)
            }
        }
    }

    private static let suggestions: [DictionarySuggestion] = [
        ("brannix", "Brennix"), ("tell Odo", "Telodo"), ("fen car", "Fen-Karu"), ("sil path", "Silparth"), ("okay R", "OKR"),
    ].enumerated().map { index, pair in
        DictionarySuggestion(id: SampleLibrary.fixedID(900 + index), observed: pair.0, replacement: pair.1,
                             appContext: "Mail", occurrenceCount: 4)
    }

    /// The id of one heard form of the drawn words.
    private static func id(of form: String) -> UUID {
        words.first { $0.word == form }?.id ?? UUID()
    }

    static func screens() -> [Shot] {
        [
            shot("dictionary-1", "All words with the pane of one word and its sentences",
                 open: { .selected(id(of: "half week")) }),
            shot("dictionary-state-zero", "A word without a correction: the pane says since when it counts",
                 open: { .selected(id(of: "okay are")) }, counted: false),
            shot("dictionary-state-edit", "The pane in edit mode", open: { .editing(id(of: "half week")) }),
            shot("dictionary-state-narrow", "The page at its narrowest window", size: NSSize(width: 520, height: 760),
                 open: { .none }),
            shot("dictionary-state-narrow-pane", "The pane over the list at the narrowest window",
                 size: NSSize(width: 520, height: 760), open: { .selected(id(of: "half week")) }),
            shot("dictionary-state-1000", "The page 1000 points wide", size: NSSize(width: 1000, height: 660),
                 open: { .selected(id(of: "half week")) }),
            shot("dictionary-state-1920", "The page 1920 points wide", size: NSSize(width: 1920, height: 900),
                 open: { .selected(id(of: "half week")) }),
            shot("dictionary-state-review", "To review with its suggestions", open: { .none }, page: .review),
            shot("dictionary-2", "Review one suggestion with its sentence, sound, word and category",
                 open: { .none }, page: .review, seeding: .review(recording: true)),
            shot("dictionary-review-no-recording", "An open suggestion whose meeting keeps no recording",
                 open: { .none }, page: .review, seeding: .review(recording: false)),
            shot("dictionary-review-no-meeting", "An open suggestion from an app, with no meeting match",
                 open: { .none }, page: .review, seeding: .reviewNoMeeting),
            shot("dictionary-review-empty", "Nothing to review while a suggestion kind stands on",
                 open: { .none }, page: .review, seeding: .reviewEmpty(switchesOff: false)),
            shot("dictionary-review-switches-off", "Nothing to review with both suggestion kinds off",
                 open: { .none }, page: .review, seeding: .reviewEmpty(switchesOff: true)),
            shot("dictionary-review-long", "A suggestion with long heard and written words",
                 open: { .none }, page: .review, seeding: .reviewLong),
            shot("dictionary-review-narrow", "The review at its narrowest window, one suggestion alone",
                 size: NSSize(width: 520, height: 760), open: { .none }, page: .review,
                 seeding: .review(recording: true)),
            shot("dictionary-state-reduce-motion", "The pane under Reduce Motion, entered at once with no fade",
                 open: { .selected(id(of: "half week")) }, still: true),
            shot("dictionary-state-500", "Five hundred words, one of them long", open: { .none }, many: true),
        ]
    }

    /// What a shot seeds: the drawn words, or one of the review states with its meetings.
    enum Seeding {
        case words
        case review(recording: Bool)
        case reviewNoMeeting
        case reviewEmpty(switchesOff: Bool)
        case reviewLong
    }

    private static func shot(_ name: String, _ state: String, size: NSSize = window,
                             open: @escaping () -> DictionaryOpenState, page: DictionaryPageView = .words,
                             counted: Bool = true, many: Bool = false, still: Bool = false,
                             seeding: Seeding = .words) -> Shot {
        var kept: Fixture?
        var shot = Shot(name: name, state: state, size: size, prepare: { fixture in
            TranscriberFocusModality.shared.setInput(.pointer)
            fixture.show(.dictionary)
        }, view: { fixture in
            guard let own = try? Fixture.make() else { return fixture.dashboard }
            kept = own
            switch seeding {
            case .words:
                seed(own, counted: counted, many: many)
            case .review(let recording):
                seedReview(own, recording: recording)
            case .reviewNoMeeting:
                seedReviewNoMeeting(own)
            case .reviewEmpty(let switchesOff):
                seedReviewEmpty(own, switchesOff: switchesOff)
            case .reviewLong:
                seedReviewLong(own)
            }
            DictionaryBrowserState.shared.page = page
            DictionaryBrowserState.shared.openState = open()
            own.show(.dictionary)
            _ = kept
            if case .review(recording: true) = seeding {
                return AnyView(own.dashboard.environment(\.dictionaryReviewPlayerStart, reviewPlayedShare))
            }
            return AnyView(own.dashboard)
        })
        // The page focuses its search field when it appears. A picture draws the field at
        // rest, so the shot lets go of the caret the page took.
        shot.afterLayout = { _, window in window.makeFirstResponder(nil) }
        if still { shot.terms.reducesMotion = true }
        return shot
    }

    private static func seed(_ fixture: Fixture, counted: Bool, many: Bool) {
        var list = words
        if many {
            list += (0..<500).map { index in
                CustomWord(id: SampleLibrary.fixedID(2_000 + index),
                           word: index == 3 ? "the quarterly Fen-Karu onboarding and handover workshop for new partners"
                               : "heard form \(index)",
                           replacement: index == 3 ? "Fen-Karu Onboarding And Handover Workshop For New Partners"
                               : "Invented word \(index)",
                           addedAt: index == 3 ? began.addingTimeInterval(10) : began.addingTimeInterval(TimeInterval(-100_000 - index)))
            }
        }
        fixture.controller.updateConfig {
            $0.customWords = list
            $0.dictionarySuggestions = suggestions
        }
        let store = fixture.store
        do {
            let db = try store.openDatabase()
            defer { sqlite3_close(db) }
            try store.exec("""
                UPDATE local_migrations SET completed_at=\(Int(began.timeIntervalSince1970))
                WHERE identifier='\(DictationStore.dictionaryCorrectionsMigration)'
                """, db: db)
        } catch {
            Issue.record("the day counting began was not set: \(error)")
        }
        guard counted else { return }
        do {
            try record(store)
        } catch {
            Issue.record("the corrections were not seeded: \(error)")
        }
    }

    /// The review queue of the drawing: five suggestions, four matches of the first across
    /// three meetings, and a kept recording that holds its place at four minutes in.
    private static func seedReview(_ fixture: Fixture, recording: Bool) {
        fixture.controller.updateConfig {
            $0.customWords = words
            $0.dictionarySuggestions = suggestions
            $0.dictionaryReviewReviewedCount = 2
            $0.dictionaryReviewReviewedDay = DictionaryReviewDay.string(for: Date())
        }
        let recordingPath = recording ? writeReviewRecording(in: fixture.support) : nil
        insertReviewMeeting(fixture, title: "Quillet design review", day: reviewDay(9),
                            transcript: "[04:05] You: Let us check the header layout together.\n"
                                + "[04:12] You: \u{201C}Then we show the brannix team how the new header works.\u{201D}\n"
                                + "[04:18] Sam Okafor: The brannix logo sits at the left of every page.",
                            recordingPath: recordingPath)
        insertReviewMeeting(fixture, title: "Telodo roadmap sync", day: reviewDay(7),
                            transcript: "[02:10] You: The tell Odo plan follows the brannix rollout.\n"
                                + "[02:16] Sam Okafor: The roadmap draft is ready for comments.",
                            recordingPath: nil)
        insertReviewMeeting(fixture, title: "Fen-Karu launch retro", day: reviewDay(4),
                            transcript: "[03:44] You: The fen car checklist stays with the launch retro and the brannix page.",
                            recordingPath: nil)
        insertReviewMeeting(fixture, title: "Silparth hiring loop", day: reviewDay(3),
                            transcript: "[01:20] You: The sil path scorecard goes out on Thursday.",
                            recordingPath: nil)
        insertReviewMeeting(fixture, title: "Vantor budget review", day: reviewDay(9),
                            transcript: "[05:02] You: The okay R line moves to January.",
                            recordingPath: nil)
    }

    private static func seedReviewNoMeeting(_ fixture: Fixture) {
        fixture.controller.updateConfig {
            $0.customWords = words
            $0.dictionarySuggestions = [
                DictionarySuggestion(id: SampleLibrary.fixedID(950), observed: "vellmar",
                                     replacement: "Velmoor", appContext: "Mail", occurrenceCount: 3),
            ]
            $0.dictionaryReviewReviewedCount = 0
            $0.dictionaryReviewReviewedDay = DictionaryReviewDay.string(for: Date())
        }
    }

    private static func seedReviewEmpty(_ fixture: Fixture, switchesOff: Bool) {
        fixture.controller.updateConfig {
            $0.customWords = words
            $0.dictionarySuggestions = []
            $0.enableDictionaryCorrectionPrompts = !switchesOff
            $0.enableNearMatchSuggestions = false
        }
    }

    private static func seedReviewLong(_ fixture: Fixture) {
        fixture.controller.updateConfig {
            $0.customWords = words
            $0.dictionarySuggestions = [
                DictionarySuggestion(id: SampleLibrary.fixedID(951),
                                     observed: "the quarterly brannix onboarding and handover workshop",
                                     replacement: "Brennix Onboarding And Handover Workshop For New Partners",
                                     appContext: "Mail", occurrenceCount: 2),
            ]
        }
        insertReviewMeeting(fixture, title: "Quillet design review", day: reviewDay(9),
                            transcript: "[01:10] You: The quarterly brannix onboarding and handover workshop starts on Friday.",
                            recordingPath: nil)
    }

    private static func reviewDay(_ day: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: 12)) ?? Date()
    }

    private static func insertReviewMeeting(_ fixture: Fixture, title: String, day: Date,
                                            transcript: String, recordingPath: String?) {
        do {
            _ = try fixture.store.insertMeeting(
                title: title, calendarEventID: nil, startTime: day,
                endTime: day.addingTimeInterval(1_800), rawTranscript: transcript, formattedNotes: "",
                micAudioPath: nil, systemAudioPath: nil, savedRecordingPath: recordingPath)
        } catch {
            Issue.record("the review meeting was not seeded: \(error)")
        }
    }

    /// The level of one tenth of a second of the invented recording, uneven from block to
    /// block as speech is, so the waveform bars stand at differing heights.
    private static func reviewLevel(_ block: Int) -> Double {
        let value = sin(Double(block) * 12.9898) * 43_758.5453
        return 0.25 + 0.7 * (value - floor(value))
    }

    /// Five minutes of a tone at uneven levels, so the place at four minutes in has sound under it.
    private static func writeReviewRecording(in folder: URL) -> String? {
        let url = folder.appendingPathComponent("dictionary-review-recording.wav")
        guard let format = AVAudioFormat(standardFormatWithSampleRate: 8_000, channels: 1),
              let file = try? AVAudioFile(forWriting: url, settings: format.settings),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 8_000 * 300),
              let samples = buffer.floatChannelData?[0] else { return nil }
        buffer.frameLength = 8_000 * 300
        for index in 0..<Int(buffer.frameLength) {
            let time = Double(index) / 8_000
            samples[index] = Float(reviewLevel(index / 800) * sin(2 * .pi * 220 * time))
        }
        try? file.write(from: buffer)
        return url.path
    }

    /// The two drawn sentences stand in meetings, and every other correction in one dictation.
    private static func record(_ store: DictationStore) throws {
        let retroDay = Date(timeIntervalSince1970: 1_796_378_400)
        let sentences: [(title: String, date: Date, form: String, line: String)] = [
            ("Halvik launch standup", Date(), "half week", "[10:00:01] Jordan Vale: We ship the Halvik page on Friday."),
            ("Fen-Karu launch retro", retroDay, "halvic", "[11:00:05] Sam Okafor: The Halvik team wrote the handover."),
        ]
        var placed: [String: Int] = [:]
        for sentence in sentences {
            let meeting = try store.insertMeeting(
                title: sentence.title, calendarEventID: nil, startTime: sentence.date,
                endTime: sentence.date.addingTimeInterval(600), rawTranscript: sentence.line, formattedNotes: "",
                micAudioPath: nil, systemAudioPath: nil)
            let body = String(MeetingTranscriptDictionary.splitSpeakerPrefix(Substring(sentence.line)).body)
            try store.recordDictionaryCorrections(
                [DictionaryCorrection(wordID: id(of: sentence.form), heard: sentence.form, written: "Halvik",
                                      line: 1, body: body)],
                source: .meeting, sourceID: meeting, transcript: sentence.line, session: nil)
            placed["Halvik", default: 0] += 1
        }
        let dictation = try store.insertDictation(text: "Invented dictation", durationSeconds: 2,
                                                  startedAt: Date(), endedAt: Date())
        for row in drawn {
            let rest = row.count - placed[row.word, default: 0]
            let corrections = Array(repeating: DictionaryCorrection(wordID: id(of: row.forms[0]), heard: row.forms[0],
                                                                    written: row.word), count: rest)
            try store.recordDictionaryCorrections(corrections, source: .dictation, sourceID: dictation, session: nil)
        }
    }
}
