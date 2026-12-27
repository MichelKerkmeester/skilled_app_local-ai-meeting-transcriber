// ───────────────────────────────────────────────────────────────
// MODULE: Dictionary Review Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The review of one suggestion at a time: its evidence in saved meetings, the checked fix
// and its undo, near matches, and every word and key the review view draws. Every store is
// a synthetic one of its own and every word is invented.
import Foundation
import Testing
@testable import TranscriberApp
@testable import TranscriberCore

@Suite("Dictionary review")
struct DictionaryReviewTests {
    private func meeting(id: Int64, title: String, startTime: String, transcript: String,
                         recordingPath: String? = nil) -> DictionarySuggestionEvidenceSearch.Meeting {
        DictionarySuggestionEvidenceSearch.Meeting(id: id, title: title, startTime: startTime,
                                                   transcript: transcript, recordingPath: recordingPath)
    }

    @Test("the newest meeting gives the place, with its line times and every match counted")
    func newestPlace() {
        let evidence = DictionarySuggestionEvidenceSearch.make(observed: "brannix", meetings: [
            meeting(id: 1, title: "Old sync", startTime: "2026-12-01T10:00:00Z",
                    transcript: "[01:00] You: The brannix page is old."),
            meeting(id: 2, title: "Quillet design review", startTime: "2026-12-09T10:00:00Z",
                    transcript: "[04:05] You: Let us start.\n[04:12] You: Then we show the brannix team how the new header works.\n[04:18] Sam: The brannix logo sits left.",
                    recordingPath: "kept.wav"),
        ])
        #expect(evidence.totalMatches == 3)
        #expect(evidence.meetingCount == 2)
        #expect(evidence.place?.title == "Quillet design review")
        #expect(evidence.place?.before == "Then we show the ")
        #expect(evidence.place?.heard == "brannix")
        #expect(evidence.place?.after == " team how the new header works.")
        #expect(evidence.place?.startSeconds == 252)
        #expect(evidence.place?.endSeconds == 258)
        #expect(evidence.place?.recordingPath == "kept.wav")
    }

    @Test("a place is offered only with a kept recording, and whole words only are heard")
    func wholeWordsAndRecording() {
        let plain = DictionarySuggestionEvidenceSearch.make(observed: "brannix", meetings: [
            meeting(id: 1, title: "Sync", startTime: "2026-12-09T10:00:00Z",
                    transcript: "[00:01] You: The brannixx page and xbrannix stay.\n[00:02] You: The brannix, page counts."),
        ])
        #expect(plain.totalMatches == 1)
        #expect(plain.place?.recordingPath == nil)
        #expect(plain.place?.after == ", page counts.")

        let phrase = DictionarySuggestionEvidenceSearch.make(observed: "tell Odo", meetings: [
            meeting(id: 1, title: "Sync", startTime: "2026-12-09T10:00:00Z",
                    transcript: "[00:01] You: The tell Odo plan and tell Odo alone stand here."),
        ])
        #expect(phrase.totalMatches == 2)
        #expect(phrase.place?.heard == "tell Odo")

        let speaker = DictionarySuggestionEvidenceSearch.make(observed: "brannix", meetings: [
            meeting(id: 1, title: "Sync", startTime: "2026-12-09T10:00:00Z",
                    transcript: "[00:01] brannix: The page counts, brannix said."),
        ])
        #expect(speaker.totalMatches == 1)
    }

    @Test("one search counts every match, past two hundred, in every meeting")
    func searchCountsEveryMatch() {
        let transcript = (0..<250).map { _ in "[00:01] You: The brannix page." }.joined(separator: "\n")
        let evidence = DictionarySuggestionEvidenceSearch.make(observed: "brannix", meetings: [
            meeting(id: 1, title: "Sync", startTime: "2026-12-09T10:00:00Z", transcript: transcript),
            meeting(id: 2, title: "Later sync", startTime: "2026-12-10T10:00:00Z",
                    transcript: "[00:01] You: The brannix page.\n[00:02] You: The brannix again."),
        ])
        #expect(evidence.totalMatches == 252)
        #expect(evidence.meetingCount == 2)
        #expect(evidence.matches.map(\.matchCount) == [2, 250])
    }

    @Test("a line without a clock counts its place from the start of the meeting")
    func untimedPlace() {
        let evidence = DictionarySuggestionEvidenceSearch.make(observed: "brannix", meetings: [
            meeting(id: 1, title: "Imported", startTime: "2026-12-09T10:00:00Z",
                    transcript: "First line of the import stands here.\nThen we show the brannix team today."),
        ])
        let wordsBefore = 7
        #expect(evidence.place?.startSeconds == Double(wordsBefore) / 3)
        #expect((evidence.place?.endSeconds ?? 0) > (evidence.place?.startSeconds ?? 0))
    }

    @Test("the fix replaces whole words in line bodies only, never in times or speaker names")
    func replacingWholeWords() {
        let transcript = "[00:01] brannix: The brannixx and xbrannix stay.\n[00:02] You: The brannix, team and brannix stand."
        let fixed = DictionarySuggestionEvidenceSearch.replacing(observed: "brannix", with: "Brennix", in: transcript)
        #expect(fixed.count == 2)
        #expect(fixed.text == "[00:01] brannix: The brannixx and xbrannix stay.\n[00:02] You: The Brennix, team and Brennix stand.")
        let phrase = DictionarySuggestionEvidenceSearch.replacing(
            observed: "tell Odo", with: "Telodo",
            in: "[00:01] You: The tell Odo plan and tell Odo alone stand here.")
        #expect(phrase.count == 2)
        #expect(phrase.text == "[00:01] You: The Telodo plan and Telodo alone stand here.")
    }

    @Test("a near match stands between the lowered strength and the real one, and changes nothing")
    func nearMatches() {
        let words = [CustomWord(word: "telodo", replacement: "Telodo", matchingThreshold: 0.85)]
        let found = DictionarySuggestionEvidenceSearch.nearMatches(
            in: "[00:01] You: The tolodo plan stands and tolodo again.", words: words)
        #expect(found.map(\.observed) == ["tolodo"])
        #expect(found.first?.replacement == "Telodo")
        #expect(found.first?.occurrenceCount == 2)
        // The exact word stands at full strength, so it is no near match.
        #expect(DictionarySuggestionEvidenceSearch.nearMatches(
            in: "[00:01] You: The telodo plan stands.", words: words).isEmpty)
        // A word under the lowered floor is not offered either.
        #expect(DictionarySuggestionEvidenceSearch.nearMatches(
            in: "[00:01] You: The banana plan stands.", words: words).isEmpty)
        // The floor holds where the real strength stands lower.
        let lowWords = [CustomWord(word: "telodo", replacement: "Telodo", matchingThreshold: 0.80)]
        #expect(DictionarySuggestionEvidenceSearch.nearMatches(
            in: "[00:01] You: The tolodo plan stands.", words: lowWords).map(\.observed) == ["tolodo"])
        // The saved text itself is unchanged by the pass.
        let kept = MeetingTranscriptDictionary.applyReporting(
            to: "[00:01] You: The tolodo plan stands.", customWords: words)
        #expect(kept.text == "[00:01] You: The tolodo plan stands.")
    }

    // MARK: Fix over a store of its own

    private func makeStore() throws -> (DictationStore, URL) {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("review-fix-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let store = DictationStore(databaseURL: folder.appendingPathComponent("transcriber.db"))
        try store.migrateIfNeeded()
        return (store, folder)
    }

    private func insert(_ store: DictationStore, title: String, transcript: String, day: Date) throws -> Int64 {
        try store.insertMeeting(title: title, calendarEventID: nil, startTime: day,
                                endTime: day.addingTimeInterval(600), rawTranscript: transcript,
                                formattedNotes: "", micAudioPath: nil, systemAudioPath: nil)
    }

    @Test("the fix writes four matches in three meetings, skips a recording one, copies each first and undoes exactly")
    func fixAndUndo() throws {
        let (store, folder) = try makeStore()
        defer { try? FileManager.default.removeItem(at: folder) }
        let databaseURL = folder.appendingPathComponent("transcriber.db")
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        let first = try insert(store, title: "First sync",
                               transcript: "[00:01] You: The brannix team and the brannix page stand.", day: start)
        let second = try insert(store, title: "Second sync",
                                transcript: "[00:01] You: The brannix logo sits left.", day: start.addingTimeInterval(86_400))
        let third = try insert(store, title: "Third sync",
                               transcript: "[00:01] You: The brannix settings move.", day: start.addingTimeInterval(172_800))
        let live = try insert(store, title: "Live sync",
                              transcript: "[00:01] You: The brannix line is live.", day: start.addingTimeInterval(259_200))
        try store.updateMeetingStatus(id: live, status: .recording)

        let report = try DictionaryWordFixer.apply(observed: "brannix", replacement: "Brennix",
                                                   databaseURL: databaseURL, supportDirectory: folder)
        #expect(report.changedMeetingCount == 3)
        #expect(report.changedMatchCount == 4)
        #expect(report.skippedMeetingIDs == [live])
        #expect(try store.meeting(id: first)?.rawTranscript == "[00:01] You: The Brennix team and the Brennix page stand.")
        #expect(try store.meeting(id: second)?.rawTranscript == "[00:01] You: The Brennix logo sits left.")
        #expect(try store.meeting(id: live)?.rawTranscript == "[00:01] You: The brannix line is live.")
        for id in [first, second, third] {
            let copies = try FileManager.default.contentsOfDirectory(atPath: folder.path)
                .filter { $0.hasPrefix("transcript-backup-\(id)-") }
            #expect(copies.count == 1, "one copy stands for meeting \(id)")
            #expect(copies.first.flatMap { try? String(contentsOfFile: folder.appendingPathComponent($0).path, encoding: .utf8) }?.contains("brannix") == true)
        }
        // The recording meeting was skipped before any copy was taken for it.
        #expect(try FileManager.default.contentsOfDirectory(atPath: folder.path)
            .filter { $0.hasPrefix("transcript-backup-\(live)-") }.isEmpty)

        let undo = try DictionaryWordFixer.undo(report, databaseURL: databaseURL)
        #expect(Set(undo.restoredMeetingIDs) == [first, second, third])
        #expect(undo.skippedMeetingIDs.isEmpty)
        #expect(try store.meeting(id: first)?.rawTranscript == "[00:01] You: The brannix team and the brannix page stand.")

        // Clearing meetings takes the copies away, as it takes every transcript copy.
        try MeetingTranscriptRepair.removeBackups(meetingID: nil, supportDirectory: folder)
        #expect(try FileManager.default.contentsOfDirectory(atPath: folder.path)
            .filter { $0.hasPrefix("transcript-backup-") }.isEmpty)
    }

    @Test("the fix writes every match past two hundred, with its copy and its undo")
    func fixPastTwoHundred() throws {
        let (store, folder) = try makeStore()
        defer { try? FileManager.default.removeItem(at: folder) }
        let databaseURL = folder.appendingPathComponent("transcriber.db")
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        let lines = (0..<205).map { _ in "[00:01] You: The brannix page." }.joined(separator: "\n")
        let first = try insert(store, title: "Many sync", transcript: lines, day: start)
        let second = try insert(store, title: "Two sync",
                                transcript: "[00:01] You: The brannix page.\n[00:02] You: And brannix again.",
                                day: start.addingTimeInterval(86_400))

        let report = try DictionaryWordFixer.apply(observed: "brannix", replacement: "Brennix",
                                                   databaseURL: databaseURL, supportDirectory: folder)
        #expect(report.changedMeetingCount == 2)
        #expect(report.changedMatchCount == 207)
        #expect(Set(report.skippedMeetingIDs).isEmpty)
        #expect(try store.meeting(id: first)?.rawTranscript.contains("brannix") == false,
                "no early meeting is left behind the word")
        #expect(try store.meeting(id: second)?.rawTranscript.contains("brannix") == false)
        for id in [first, second] {
            let copies = try FileManager.default.contentsOfDirectory(atPath: folder.path)
                .filter { $0.hasPrefix("transcript-backup-\(id)-") }
            #expect(copies.count == 1, "one copy stands for meeting \(id)")
        }

        let undo = try DictionaryWordFixer.undo(report, databaseURL: databaseURL)
        #expect(Set(undo.restoredMeetingIDs) == [first, second])
        #expect(try store.meeting(id: first)?.rawTranscript == lines)
    }

    @Test("a copy that cannot be kept stops the change and leaves the text standing")
    func failedCopyStopsChange() throws {
        let (store, folder) = try makeStore()
        defer { try? FileManager.default.removeItem(at: folder) }
        let databaseURL = folder.appendingPathComponent("transcriber.db")
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        let first = try insert(store, title: "First sync",
                               transcript: "[00:01] You: The brannix page stands.", day: start)
        let second = try insert(store, title: "Second sync",
                                transcript: "[00:01] You: The brannix logo sits left.", day: start.addingTimeInterval(86_400))
        // The copies folder is a plain file, so no copy can be written beside the database.
        let blocked = folder.appendingPathComponent("copies-are-blocked")
        try Data("no folder here".utf8).write(to: blocked)

        let report = try DictionaryWordFixer.apply(observed: "brannix", replacement: "Brennix",
                                                   databaseURL: databaseURL, supportDirectory: blocked)
        #expect(report.changedMeetingCount == 0)
        #expect(Set(report.skippedMeetingIDs) == [first, second])
        #expect(try store.meeting(id: first)?.rawTranscript == "[00:01] You: The brannix page stands.")
        #expect(try store.meeting(id: second)?.rawTranscript == "[00:01] You: The brannix logo sits left.")
    }

    @Test("an undo leaves a meeting whose text moved on since the fix")
    func undoKeepsNewerText() throws {
        let (store, folder) = try makeStore()
        defer { try? FileManager.default.removeItem(at: folder) }
        let databaseURL = folder.appendingPathComponent("transcriber.db")
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        let first = try insert(store, title: "First sync",
                               transcript: "[00:01] You: The brannix page stands.", day: start)
        let second = try insert(store, title: "Second sync",
                                transcript: "[00:01] You: The brannix logo sits left.", day: start.addingTimeInterval(86_400))
        let report = try DictionaryWordFixer.apply(observed: "brannix", replacement: "Brennix",
                                                   databaseURL: databaseURL, supportDirectory: folder)
        #expect(report.changedMeetingCount == 2)
        try store.updateMeetingTranscript(id: second, rawTranscript: "[00:01] You: A person rewrote this line.")
        let undo = try DictionaryWordFixer.undo(report, databaseURL: databaseURL)
        #expect(undo.restoredMeetingIDs == [first])
        #expect(undo.skippedMeetingIDs == [second])
        #expect(try store.meeting(id: second)?.rawTranscript == "[00:01] You: A person rewrote this line.")
        #expect(try store.meeting(id: first)?.rawTranscript == "[00:01] You: The brannix page stands.")
    }

    @Test("no sentence of a meeting stands in the config once its evidence was read")
    func noSentenceInConfig() throws {
        let (store, folder) = try makeStore()
        defer { try? FileManager.default.removeItem(at: folder) }
        let markerSentence = "zxqsentence stands only in a meeting line about brannix today."
        _ = try insert(store, title: "Marker sync",
                       transcript: "[00:01] You: \(markerSentence)", day: Date(timeIntervalSince1970: 1_800_000_000))
        let evidence = try store.dictionarySuggestionEvidence(observed: "brannix")
        #expect(evidence.place?.text.contains("zxqsentence") == true)
        var config = AppConfig()
        config.dictionarySuggestions = [
            DictionarySuggestion(observed: "brannix", replacement: "Brennix", appContext: "Mail"),
        ]
        let data = try JSONEncoder().encode(config)
        let text = String(decoding: data, as: UTF8.self)
        #expect(!text.contains("zxqsentence"))
        #expect(!text.contains(markerSentence))
    }

    @Test("only a kept recording file makes a place playable in the store read")
    func keptRecordingOnly() throws {
        let (store, folder) = try makeStore()
        defer { try? FileManager.default.removeItem(at: folder) }
        let keptPath = folder.appendingPathComponent("kept.wav").path
        try Data(" invented sound".utf8).write(to: URL(fileURLWithPath: keptPath))
        let missingPath = folder.appendingPathComponent("missing.wav").path
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        _ = try store.insertMeeting(title: "Kept sync", calendarEventID: nil,
                                    startTime: start.addingTimeInterval(86_400),
                                    endTime: start.addingTimeInterval(86_400 + 600),
                                    rawTranscript: "[00:01] You: The brannix page stands.",
                                    formattedNotes: "", micAudioPath: nil, systemAudioPath: nil,
                                    savedRecordingPath: keptPath)
        _ = try store.insertMeeting(title: "Missing sync", calendarEventID: nil, startTime: start,
                                    endTime: start.addingTimeInterval(600),
                                    rawTranscript: "[00:01] You: The brannix page stands.",
                                    formattedNotes: "", micAudioPath: nil, systemAudioPath: nil,
                                    savedRecordingPath: missingPath)
        let evidence = try store.dictionarySuggestionEvidence(observed: "brannix")
        #expect(evidence.place?.title == "Kept sync")
        #expect(evidence.place?.recordingPath == keptPath)
    }
}

// MARK: Review answers over a controller of its own

@MainActor
@Suite("Dictionary review answers", .serialized)
struct DictionaryReviewAnswerTests {
    private func makeController() throws -> TranscriberController {
        let support = FileManager.default.temporaryDirectory.appendingPathComponent("review-answers-\(UUID().uuidString)")
        let library = try SampleLibrary.make(support: support, vault: TestCredentialVault.forDirectory(support))
        library.controller.updateConfig {
            $0.customWords = [
                CustomWord(id: SampleLibrary.fixedID(1), word: "tell auto", replacement: "Telodo",
                           category: .product),
            ]
            $0.dictionarySuggestions = [
                DictionarySuggestion(id: SampleLibrary.fixedID(901), observed: "brannix",
                                     replacement: "Brennix", appContext: "Mail", occurrenceCount: 4),
                DictionarySuggestion(id: SampleLibrary.fixedID(902), observed: "tell Odo",
                                     replacement: "Telodo", appContext: "Mail", occurrenceCount: 2),
            ]
            $0.dictionaryReviewReviewedCount = 0
            $0.dictionaryReviewReviewedDay = ""
        }
        return library.controller
    }

    @Test("adding in the review stores the word with its category, removes the suggestion and counts today")
    func addAnswer() async throws {
        let controller = try makeController()
        _ = await controller.reviewAcceptDictionarySuggestion(
            id: SampleLibrary.fixedID(901), written: "Brennix", category: .company, fixMatches: false)
        #expect(controller.config.dictionarySuggestions.map(\.id) == [SampleLibrary.fixedID(902)])
        let added = controller.config.customWords.first { $0.word == "brannix" }
        #expect(added?.targetWord == "Brennix")
        #expect(added?.category == .company)
        #expect(added?.addedAt != nil)
        #expect(controller.config.dictionaryReviewReviewedCount == 1)
        #expect(controller.config.dictionaryReviewReviewedDay == DictionaryReviewDay.string(for: Date()))
    }

    @Test("adding a variant stores the form under the word it joins")
    func addVariantAnswer() async throws {
        let controller = try makeController()
        _ = await controller.reviewAcceptDictionarySuggestion(
            id: SampleLibrary.fixedID(902), written: "Telodo", category: .product, fixMatches: false)
        let forms = controller.config.customWords.filter { $0.targetWord == "Telodo" }
        #expect(forms.map(\.word) == ["tell auto", "tell Odo"])
        #expect(forms.last?.category == .product)
    }

    @Test("not a mistake dismisses the pair and counts today, and later only puts the word aside")
    func dismissAndLater() throws {
        let controller = try makeController()
        controller.reviewDismissDictionarySuggestion(id: SampleLibrary.fixedID(901))
        #expect(controller.config.dictionarySuggestions.map(\.id) == [SampleLibrary.fixedID(902)])
        #expect(controller.config.dismissedDictionarySuggestionKeys.contains("brannix->brennix"))
        #expect(controller.config.dictionaryReviewReviewedCount == 1)

        controller.reviewDeferDictionarySuggestion(id: SampleLibrary.fixedID(902))
        let deferred = try #require(controller.config.dictionarySuggestions.first)
        #expect(deferred.snoozedUntilDay == DictionaryReviewDay.tomorrow(after: Date()))
        #expect(controller.config.dictionaryReviewReviewedCount == 1)
        #expect(DictionaryReviewLogic.visible(controller.config.dictionarySuggestions,
                                              today: DictionaryReviewDay.string(for: Date())).isEmpty)
    }

    // Fails when the last answer cannot be taken back again, so an accepted or dismissed
    // suggestion, even the last one in an empty queue, is gone for good.
    @Test("undoing an accept restores the suggestion, the words and today's count, once")
    func undoAccept() async throws {
        let controller = try makeController()
        _ = await controller.reviewAcceptDictionarySuggestion(
            id: SampleLibrary.fixedID(901), written: "Brennix", category: .company, fixMatches: false)
        #expect(controller.canUndoLastReviewAnswer)
        #expect(controller.undoLastReviewAnswer())
        #expect(controller.config.dictionarySuggestions.map(\.id)
            == [SampleLibrary.fixedID(901), SampleLibrary.fixedID(902)])
        #expect(controller.config.customWords.map(\.word) == ["tell auto"])
        #expect(controller.config.dictionaryReviewReviewedCount == 0)
        #expect(controller.config.dictionaryReviewReviewedDay == "")
        #expect(!controller.canUndoLastReviewAnswer)
        #expect(!controller.undoLastReviewAnswer())
    }

    @Test("undoing a dismissal restores the suggestion and clears its dismissed key")
    func undoDismiss() throws {
        let controller = try makeController()
        controller.reviewDismissDictionarySuggestion(id: SampleLibrary.fixedID(901))
        #expect(controller.config.dismissedDictionarySuggestionKeys.contains("brannix->brennix"))
        #expect(controller.undoLastReviewAnswer())
        #expect(controller.config.dictionarySuggestions.map(\.id)
            == [SampleLibrary.fixedID(901), SampleLibrary.fixedID(902)])
        #expect(controller.config.dismissedDictionarySuggestionKeys.isEmpty)
        #expect(controller.config.dictionaryReviewReviewedCount == 0)
    }

    @Test("putting a suggestion aside spends the undo of the answer before it")
    func deferSpendsUndo() async throws {
        let controller = try makeController()
        _ = await controller.reviewAcceptDictionarySuggestion(
            id: SampleLibrary.fixedID(901), written: "Brennix", category: nil, fixMatches: false)
        #expect(controller.canUndoLastReviewAnswer)
        controller.reviewDeferDictionarySuggestion(id: SampleLibrary.fixedID(902))
        #expect(!controller.canUndoLastReviewAnswer)
        #expect(!controller.undoLastReviewAnswer())
        #expect(controller.config.customWords.map(\.word) == ["tell auto", "brannix"])
    }
}

// MARK: Review view logic

@Suite("Dictionary review view")
struct DictionaryReviewViewTests {
    private let words = [
        CustomWord(word: "tell auto", replacement: "Telodo", category: .product),
        CustomWord(word: "Silparth", replacement: nil),
    ]

    private func suggestion(observed: String, replacement: String) -> DictionarySuggestion {
        DictionarySuggestion(observed: observed, replacement: replacement, appContext: "Mail")
    }

    @Test("a word already written takes the variant badge and its category, a new one takes neither")
    func badges() {
        #expect(DictionaryReviewLogic.badge(for: suggestion(observed: "brannix", replacement: "Brennix"),
                                            words: words) == .newWord)
        #expect(DictionaryReviewLogic.badge(for: suggestion(observed: "tell Odo", replacement: "Telodo"),
                                            words: words) == .addVariant)
        #expect(DictionaryReviewLogic.defaultCategory(for: suggestion(observed: "brannix", replacement: "Brennix"),
                                                      words: words) == nil)
        #expect(DictionaryReviewLogic.defaultCategory(for: suggestion(observed: "tell Odo", replacement: "Telodo"),
                                                      words: words) == .product)
    }

    @Test("the bar words and the fix words carry their counts, with the singular kept straight")
    func copy() {
        #expect(DictionaryReviewCopy.heardTimes(1) == "Heard once")
        #expect(DictionaryReviewCopy.heardTimes(4) == "Heard 4 times")
        #expect(DictionaryReviewCopy.reviewedToday(2) == "2 reviewed today")
        #expect(DictionaryReviewCopy.fixLabel(matches: 4, meetings: 3) == "Fix all 4 matches across 3 meetings")
        #expect(DictionaryReviewCopy.fixLabel(matches: 1, meetings: 1) == "Fix 1 match in 1 meeting")
        #expect(DictionaryReviewCopy.fixLabel(matches: 1, meetings: 3) == "Fix all 1 match across 3 meetings")
        #expect(DictionaryReviewCopy.queueLabel(
            suggestion: suggestion(observed: "brannix", replacement: "Brennix"),
            badge: .newWord, meetingTitle: "Quillet design review", day: "09.12.2026")
            == "brannix, becomes Brennix, New word, Quillet design review, 09.12.2026")
    }

    @Test("keys move the queue, Return answers, Delete dismisses and Space plays, while the field types")
    func keys() {
        func outcome(_ command: TranscriberListCommand, field: Bool, selection: Bool = true,
                     playable: Bool = true) -> DictionaryReviewKeyOutcome {
            DictionaryReviewKeyLogic.outcome(for: command, fieldFocused: field,
                                             hasSelection: selection, hasPlayable: playable)
        }
        #expect(outcome(.moveDown, field: false) == .moveDown)
        #expect(outcome(.moveUp, field: false) == .moveUp)
        #expect(outcome(.activate, field: false) == .add)
        #expect(outcome(.activate, field: true) == .add)
        #expect(outcome(.shortcut(TranscriberShortcut(key: .delete)), field: false) == .notMistake)
        #expect(outcome(.shortcut(TranscriberShortcut(key: .delete)), field: true) == .ignore)
        #expect(outcome(.shortcut(TranscriberShortcut(" ")), field: false) == .togglePlay)
        #expect(outcome(.shortcut(TranscriberShortcut(" ")), field: true) == .ignore)
        #expect(outcome(.shortcut(TranscriberShortcut(" ")), field: false, playable: false) == .ignore)
        #expect(outcome(.activate, field: false, selection: false) == .ignore)
    }

    @Test("the queue stands beside the decision until the decision would be squeezed")
    func layout() {
        #expect(DictionaryReviewLayout.showsQueue(pageWidth: 2000, queueWidth: 300))
        #expect(DictionaryReviewLayout.showsQueue(pageWidth: 1200, queueWidth: 300))
        #expect(!DictionaryReviewLayout.showsQueue(pageWidth: 520, queueWidth: 300))
        #expect(!DictionaryReviewLayout.showsQueue(pageWidth: 400, queueWidth: 300))
    }

    @Test("a player load is keyed by its place in the recording, not by the file alone")
    func loadKeyPerPlace() {
        func place(_ meetingID: Int64, _ start: Double, _ end: Double) -> DictionarySuggestionEvidence.Place {
            DictionarySuggestionEvidence.Place(
                meetingID: meetingID, title: "Invented sync", startTime: "2026-12-09T10:00:00Z",
                before: "The ", heard: "brannix", after: " page", startSeconds: start, endSeconds: end,
                recordingPath: "kept.wav")
        }
        let first = DictionaryReviewLoadKey.make(place: place(1, 10, 20))
        #expect(first == DictionaryReviewLoadKey.make(place: place(1, 10, 20)))
        #expect(first != DictionaryReviewLoadKey.make(place: place(1, 30, 40)),
                "another stretch of the same recording is another load")
        #expect(first != DictionaryReviewLoadKey.make(place: place(2, 10, 20)),
                "another meeting is another load")
    }

    @Test("under Reduce Motion the played fill stands still")
    func reduceMotionFill() {
        #expect(DictionaryReviewProgress.value(current: 254, start: 252, end: 258, reduceMotion: true) == 0)
        #expect(DictionaryReviewProgress.value(current: 255, start: 252, end: 258, reduceMotion: false) == 0.5)
        #expect(DictionaryReviewProgress.value(current: 999, start: 252, end: 258, reduceMotion: false) == 1)
        #expect(DictionaryReviewProgress.value(current: 0, start: 252, end: 258, reduceMotion: false) == 0)
    }

    @Test("later hides a suggestion today and brings it back on its day")
    func laterReturnsOnItsDay() throws {
        var suggestion = suggestion(observed: "brannix", replacement: "Brennix")
        suggestion.snoozedUntilDay = "2026-12-27"
        #expect(DictionaryReviewLogic.visible([suggestion], today: "2026-12-26").isEmpty)
        #expect(DictionaryReviewLogic.visible([suggestion], today: "2026-12-27").map(\.id) == [suggestion.id])
        #expect(DictionaryReviewLogic.visible([suggestion], today: "2026-12-28").map(\.id) == [suggestion.id])
        // The day stands in the saved config, so the hiding survives a restart.
        let data = try JSONEncoder().encode(suggestion)
        #expect(String(decoding: data, as: UTF8.self).contains("\"snoozed_until_day\":\"2026-12-27\""))
        #expect(try JSONDecoder().decode(DictionarySuggestion.self, from: data) == suggestion)
    }

    @Test("an open page stands at the new day after midnight")
    func midnightRollsTheShownDay() throws {
        let beforeMidnight = try #require(Calendar.current.date(from: DateComponents(
            year: 2026, month: 12, day: 26, hour: 23, minute: 59)))
        let afterMidnight = try #require(Calendar.current.date(from: DateComponents(
            year: 2026, month: 12, day: 27, hour: 0, minute: 1)))
        #expect(!DictionaryReviewDay.isNewDay("2026-12-26", at: beforeMidnight))
        #expect(DictionaryReviewDay.isNewDay("2026-12-26", at: afterMidnight))
        #expect(DictionaryReviewDay.string(for: DictionaryReviewDay.startOfNextDay(after: beforeMidnight))
            == "2026-12-27")
        let newYearsEve = try #require(Calendar.current.date(from: DateComponents(
            year: 2026, month: 12, day: 31, hour: 12)))
        #expect(DictionaryReviewDay.tomorrow(after: newYearsEve) == "2027-01-01")
        #expect(DictionaryReviewDay.string(for: DictionaryReviewDay.startOfNextDay(after: newYearsEve))
            == "2027-01-01")
    }

    @Test("the queue takes the side panel length, held at its least width on a narrow page")
    func queueWidth() {
        #expect(DictionaryReviewLayout.queueWidth(pageWidth: 924, factor: 1) == 300)
        #expect(DictionaryReviewLayout.queueWidth(pageWidth: 2000, factor: 1) == 344)
        #expect(DictionaryReviewLayout.queueWidth(pageWidth: 924, factor: 1.5) == 450)
    }

    // Fails when leaving an edit drops a refused draft again, so clicking another word, a
    // pane cover close or a page switch throws away the spelling and its reason.
    @Test("leaving an edit keeps a refused draft and stops the move that would leave it")
    func refusedEditStaysOpen() throws {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/dictionary-view.swift")
        let source = try String(contentsOf: url, encoding: .utf8)
        let leave = try #require(source.components(separatedBy: "private func leaveEdit").last?
            .components(separatedBy: "private func commitEdit").first)
        #expect(leave.contains("saveEdit()"))
        #expect(!leave.contains("draft = nil"))
        #expect(source.components(separatedBy: "guard leaveEdit()").count > 4,
                "click, page switch, cover close and the panel stop on a refused edit")
        // A draft whose spelling another word holds, or that is blank, is the refused kind.
        let words = [
            CustomWord(word: "brannix", replacement: nil),
            CustomWord(word: "telodo", replacement: "Telodo"),
        ]
        let groups = DictionaryGroups.make(words)
        let group = try #require(groups.first { $0.entries.contains { $0.word == "telodo" } })
        var draft = DictionaryGroupDraft(editing: group)
        draft.written = "brannix"
        draft.forms[0].spelling = "brannix"
        #expect(draft.problem(replacing: group, in: words) == .taken("brannix"))
        draft.written = "  "
        #expect(draft.problem(replacing: group, in: words) == .emptyWord)
    }

    @Test("the result words carry counts and no meeting text")
    func resultCopy() {
        let report = DictionaryWordFixReport(
            entries: [DictionaryWordFixReport.Entry(meetingID: 1, matchCount: 4,
                                                    original: "zxqsentence original", fixed: "zxqsentence fixed")],
            skippedMeetingIDs: [2])
        let text = DictionaryReviewCopy.addResult(report)
        #expect(text == "Added word. Fixed 4 matches in 1 meeting. Skipped 1 meeting.")
        #expect(!text.contains("zxqsentence"))
        #expect(DictionaryReviewCopy.undoResult(DictionaryWordFixUndoReport(
            restoredMeetingIDs: [1], skippedMeetingIDs: [])) == "Undone. Restored 1 meeting.")
    }
}
