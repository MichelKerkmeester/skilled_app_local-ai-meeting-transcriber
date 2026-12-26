// ───────────────────────────────────────────────────────────────
// MODULE: Person Details Privacy Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
import TranscriberCore
@testable import TranscriberApp
@testable import TranscriberCLI

// MARK: - 1. FIXTURE
/// One invented library whose person carries a marker value in every typed field. The markers
/// are invented words no real library holds, so a leak onto any outgoing path is visible. The
/// shown email address is not a marker: it is the table email every path already knew.
private struct PrivacyLibrary {
    let root = FileManager.default.temporaryDirectory
        .appendingPathComponent("transcriber-person-privacy-\(UUID().uuidString)", isDirectory: true)
    var url: URL { root.appendingPathComponent("transcriber.db") }
    let store: DictationStore
    let now = Date(timeIntervalSince1970: 1_800_000_000)
    let personID: String
    let meetingID: Int64

    static let markers = [
        "MarkerJobTitle7", "MarkerCompany7", "MarkerDept7", "MarkerTown7", "Marker/Zone7",
        "1988-03-14", "MarkerGender7", "MarkerPronouns7", "MarkerLang7", "MarkerPhone7",
        "MarkerNote7", "MarkerLabel7", "MarkerValue7",
    ]

    init() throws {
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let local = DictationStore(databaseURL: root.appendingPathComponent("transcriber.db"))
        try local.migrateIfNeeded()
        store = local
        meetingID = try local.insertMeeting(title: "Invented sync", calendarEventID: nil, startTime: now,
                                            endTime: now.addingTimeInterval(1_800),
                                            rawTranscript: "Speaker 1: The invented agenda is ready.\n",
                                            formattedNotes: "## Decisions\n- Kept the second layout",
                                            micAudioPath: nil, systemAudioPath: nil, savedRecordingPath: nil)
        try local.attachMeetingParticipant(meetingID: meetingID, participant: MeetingParticipantDraft(
            participantIdentifier: "manual:privacy-person", displayName: "Jordan Synthetic",
            emailAddress: "jordan@example.com"))
        personID = try #require(
            try local.searchMeetingPeople(query: "Jordan Synthetic").first?.personID)
        var details = PersonDetails()
        details.jobTitle = "MarkerJobTitle7"
        details.company = "MarkerCompany7"
        details.department = "MarkerDept7"
        details.sinceMonth = 3
        details.sinceYear = 2024
        details.location = "MarkerTown7"
        details.timeZoneIdentifier = "Marker/Zone7"
        details.birthdayISO = "1988-03-14"
        details.gender = "MarkerGender7"
        details.pronouns = "MarkerPronouns7"
        details.languages = "MarkerLang7"
        details.phone = "MarkerPhone7"
        details.note = "MarkerNote7"
        details.customFields = [PersonCustomField(label: "MarkerLabel7", value: "MarkerValue7", position: 0)]
        try local.savePersonDetails(personID: personID, details: details, today: now)
        // A second person carries a typed age instead of a birthday.
        let otherMeeting = try local.insertMeeting(title: "Invented review", calendarEventID: nil, startTime: now,
                                                   endTime: now.addingTimeInterval(600), rawTranscript: "",
                                                   formattedNotes: "", micAudioPath: nil, systemAudioPath: nil,
                                                   savedRecordingPath: nil)
        try local.attachMeetingParticipant(meetingID: otherMeeting, participant: MeetingParticipantDraft(
            participantIdentifier: "manual:privacy-other", displayName: "Sam Synthetic"))
        if let otherID = try local.searchMeetingPeople(query: "Sam Synthetic").first?.personID {
            var typed = PersonDetails()
            typed.typedAge = 37
            typed.jobTitle = "MarkerJobTitle7"
            try local.savePersonDetails(personID: otherID, details: typed, today: now)
        }
        try local.insertSpeakerVoiceprints([SpeakerVoiceprint(
            meetingID: meetingID, route: .system, speakerLabel: "Speaker 1", speakerKey: "system:Speaker 1",
            embedding: [Float](repeating: 0.2, count: SpeakerVoiceprintModel.dimension),
            modelKey: SpeakerVoiceprintModel.currentKey, speechSeconds: 20)])
        try local.confirmSpeaker(meetingID: meetingID, route: .system, label: "Speaker 1", personID: personID)
    }

    func context() -> CLIContext {
        CLIContext(dbPath: url.path, supportDir: root.path)
    }

    func assertNoMarkers(_ text: String, _ path: String) {
        for marker in Self.markers {
            #expect(!text.contains(marker), "\(marker) reached \(path)")
        }
    }
}

// MARK: - 2. PATHS
@Suite("Person details privacy", .serialized)
struct PersonDetailsPrivacyTests {
    @Test("The chat history the model reads holds names only, and no details table at all")
    func chatHistory() throws {
        let library = try PrivacyLibrary()
        #expect(ChatHistorySQL.tables == ["dictations", "commands", "meetings", "quill", "cotypist", "chats"])
        #expect(!ChatHistorySQL.schema.contains("meeting_person_details"))
        let sql = try ChatHistorySQL()
        let plan = try sql.plan("SELECT text FROM meetings")
        #expect(plan == ["meetings"])
        try sql.populate(["meetings"], databaseURL: library.url, currentSession: UUID()) { _, _, _ in }
        let answer = try sql.run("SELECT text FROM meetings")
        #expect(answer.contains("Jordan Synthetic"))
        library.assertNoMarkers(answer, "the chat history")
        do {
            _ = try sql.run("SELECT * FROM meeting_person_details")
            Issue.record("the model SQL should not reach the details table")
        } catch {
            // The table is not in the model workspace, so the query refuses.
        }
    }

    @Test("The summary prompt receives names alone")
    func summaryPrompt() throws {
        let library = try PrivacyLibrary()
        let names = try library.store.searchMeetingPeople(query: "Jordan Synthetic").map(\.displayName)
        let prompt = MeetingSummaryClient.summaryUserPrompt(
            transcript: "Jordan Synthetic: The invented agenda is ready.",
            meetingTitle: "Invented sync", participantNames: names)
        #expect(prompt.contains("Jordan Synthetic"))
        library.assertNoMarkers(prompt, "the summary prompt")
    }

    @Test("An export of the meeting holds its title, notes and transcript, and no detail")
    func export() throws {
        let library = try PrivacyLibrary()
        let meeting = try #require(try library.store.meeting(id: library.meetingID))
        let markdown = MeetingExporter.buildMarkdown(
            meeting: meeting, content: .fullMeeting, speakerNames: ["Speaker 1": "Jordan Synthetic"])
        #expect(markdown.contains("Jordan Synthetic"))
        library.assertNoMarkers(markdown, "the export")
    }

    @Test("The command line people answer holds ids and names, and its refusal holds kinds only")
    func commandLine() throws {
        let library = try PrivacyLibrary()
        let rows = try SpeakerCLI.people(context: library.context(), query: "", limit: 50)
        let encoded = String(decoding: try JSONEncoder().encode(rows), as: UTF8.self)
        #expect(encoded.contains("Jordan Synthetic"))
        library.assertNoMarkers(encoded, "the command line")
        do {
            _ = try SpeakerCLI.removePerson(context: library.context(), person: library.personID,
                                            dryRun: false, notify: {})
            Issue.record("remove-person should refuse a person with typed details")
        } catch let error as CLIError {
            let body = error.errorBody
            library.assertNoMarkers(body.message + " " + (body.fix ?? ""), "the command line refusal")
            #expect(body.fix?.contains("Typed details") == true)
        }
    }

    @Test("The global search finds the person by name and no marker by any field")
    func globalSearch() throws {
        let library = try PrivacyLibrary()
        let index = try GlobalSearchIndex(databaseURL: library.url)
        let byName = try index.search(.init(text: "Jordan Synthetic", kinds: [.meeting]))
        #expect(byName.map(\.sourceID) == [String(library.meetingID)])
        for marker in PrivacyLibrary.markers {
            let hits = try index.search(.init(text: marker))
            #expect(hits.isEmpty, "\(marker) found in the global search")
        }
        #expect(try library.store.searchMeetingPeople(query: "MarkerCompany7").isEmpty)
    }

    @Test("The records a sync would send hold the meeting only")
    func syncRecords() throws {
        let library = try PrivacyLibrary()
        let records = try library.store.textRecordsNeedingSync(limit: 20)
        #expect(!records.isEmpty)
        let encoded = String(decoding: try JSONEncoder().encode(records), as: UTF8.self)
        library.assertNoMarkers(encoded, "a sync record")
    }

    @Test("A refused save repeats no typed value in its reason")
    func refusalWords() throws {
        let library = try PrivacyLibrary()
        var details = PersonDetails()
        details.jobTitle = "MarkerJobTitle7"
        details.birthdayISO = "2999-01-01"
        do {
            try library.store.savePersonDetails(personID: library.personID, details: details, today: library.now)
            Issue.record("a future birthday should be refused")
        } catch let error as DictationStoreError {
            library.assertNoMarkers(error.errorDescription ?? "", "a refusal")
        }
    }
}
