// ───────────────────────────────────────────────────────────────
// MODULE: Person Details Store Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import SQLite3
import Testing
@testable import TranscriberCore

// MARK: - 1. FIXTURE
/// An invented library in a folder of its own, so its pre-details backup lands in a folder no
/// other test sees. Every test migrates it on its own store.
private struct DetailsLibrary {
    let root = FileManager.default.temporaryDirectory
        .appendingPathComponent("transcriber-person-details-\(UUID().uuidString)", isDirectory: true)
    var url: URL { root.appendingPathComponent("transcriber.db") }
    var backupRoot: URL { root.appendingPathComponent("Skilled Transcriber Backups", isDirectory: true) }
    let store: DictationStore
    let now = Date(timeIntervalSince1970: 1_800_000_000)

    init(migrate: Bool = true) throws {
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let local = DictationStore(databaseURL: root.appendingPathComponent("transcriber.db"))
        if migrate { try local.migrateIfNeeded() }
        store = local
    }

    func sql(_ text: String) throws {
        var db: OpaquePointer?
        #expect(sqlite3_open(url.path, &db) == SQLITE_OK)
        defer { sqlite3_close(db) }
        var error: UnsafeMutablePointer<CChar>?
        let executed = sqlite3_exec(db, text, nil, nil, &error) == SQLITE_OK
        let detail = error.map { String(cString: $0) } ?? text
        #expect(executed, "\(detail)")
    }

    func backupFiles() -> [String] {
        (try? FileManager.default.contentsOfDirectory(atPath: backupRoot.path)) ?? []
    }

    /// One meeting with one invented person in it, returned by the person's id.
    @discardableResult
    func person(_ name: String, identifier: String? = nil, email: String? = nil,
                meetingTitle: String = "Invented sync") throws -> String {
        let id = try meeting(title: meetingTitle, names: [(name, identifier ?? "manual:\(name)", email)])
        return try personID(name)!
    }

    @discardableResult
    func meeting(title: String = "Invented sync",
                 names: [(String, String, String?)]) throws -> Int64 {
        let meetingID = try store.insertMeeting(title: title, calendarEventID: nil, startTime: now,
                                                endTime: now.addingTimeInterval(1_800), rawTranscript: "",
                                                formattedNotes: "", micAudioPath: nil, systemAudioPath: nil,
                                                savedRecordingPath: nil)
        for (name, identifier, email) in names {
            try store.attachMeetingParticipant(meetingID: meetingID, participant: MeetingParticipantDraft(
                participantIdentifier: identifier, displayName: name, emailAddress: email))
        }
        return meetingID
    }

    func personID(_ name: String) throws -> String? {
        try store.searchMeetingPeople(query: name).first { $0.displayName == name }?.personID
    }

    func fullDetails() -> PersonDetails {
        var details = PersonDetails()
        details.jobTitle = "Product lead"
        details.company = "Zorvane"
        details.department = "Product"
        details.sinceMonth = 3
        details.sinceYear = 2024
        details.location = "Rotterdam"
        details.timeZoneIdentifier = "Europe/Amsterdam"
        details.birthdayISO = "1988-03-14"
        details.gender = "Man"
        details.pronouns = "he/him"
        details.languages = "English, Dutch"
        details.phone = "+31 10 555 0100"
        details.note = "Prefers short calls before noon."
        details.customFields = [PersonCustomField(label: "Team", value: "Core", position: 7)]
        return details
    }
}

// MARK: - 2. MIGRATION
@Suite("Person details migration", .serialized)
struct PersonDetailsMigrationTests {
    @Test("A fresh library gets the tables and no backup, since nobody stands in it yet")
    func freshLibrary() throws {
        let library = try DetailsLibrary()
        #expect(try library.store.personDetailsAvailable())
        #expect(library.backupFiles().isEmpty)
        #expect(try library.store.personDetailsByPerson().isEmpty)
    }

    @Test("A library from before gets one dated backup, keeps its people and migrates once only")
    func oldLibraryBacksUpOnce() throws {
        let library = try DetailsLibrary()
        let id = try library.person("Ada Synthetic")
        // The state of a library written before typed details: people stand, the tables do not.
        try library.sql("""
            DROP TABLE IF EXISTS meeting_people_merge_details;
            DROP TABLE IF EXISTS meeting_person_custom_fields;
            DROP TABLE IF EXISTS meeting_person_details;
            DELETE FROM local_migrations WHERE identifier = 'meeting_person_details_v1';
            """)
        try library.store.migrateIfNeeded()
        #expect(try library.store.personDetailsAvailable())
        #expect(library.backupFiles().count == 1)
        #expect(library.backupFiles().first?.hasPrefix("transcriber-before-person-details-") == true)
        #expect(try library.personID("Ada Synthetic") == id)
        _ = id
        try library.store.migrateIfNeeded()
        #expect(library.backupFiles().count == 1)
    }

    @Test("An own field keeps its group on a copy of a library from before the group column")
    func groupColumnOnOldCopy() throws {
        let library = try DetailsLibrary()
        let id = try library.person("Ada Synthetic")
        var details = PersonDetails()
        details.customFields = [PersonCustomField(label: "Team", value: "Core", position: 0, group: .work)]
        try library.store.savePersonDetails(personID: id, details: details, today: library.now)
        #expect(try library.store.personDetails(personID: id).customFields.first?.group == .work)
        // A copy of the library, brought back to the schema from before the group column.
        let copyURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("transcriber-person-details-copy-\(UUID().uuidString).db")
        defer { try? FileManager.default.removeItem(at: copyURL) }
        try library.sql("VACUUM INTO '\(copyURL.path)'")
        var db: OpaquePointer?
        #expect(sqlite3_open(copyURL.path, &db) == SQLITE_OK)
        var error: UnsafeMutablePointer<CChar>?
        let dropped = sqlite3_exec(db, "ALTER TABLE meeting_person_custom_fields DROP COLUMN \"group\"",
                                   nil, nil, &error) == SQLITE_OK
        let detail = error.map { String(cString: $0) } ?? "drop group column"
        sqlite3_close(db)
        #expect(dropped, "\(detail)")
        let copy = DictationStore(databaseURL: copyURL)
        try copy.migrateIfNeeded()
        let migrated = try copy.personDetails(personID: id)
        #expect(migrated.customFields.map(\.label) == ["Team"])
        #expect(migrated.customFields.first?.value == "Core")
        #expect(migrated.customFields.first?.group == .contact,
                "a field from before the column stands in Contact")
        // The columns an older build reads still read on the migrated copy.
        var oldDB: OpaquePointer?
        #expect(sqlite3_open(copyURL.path, &oldDB) == SQLITE_OK)
        defer { sqlite3_close(oldDB) }
        let oldRows = try MeetingChatSQL.rows(
            "SELECT id, label, value, position FROM meeting_person_custom_fields", db: oldDB
        ) { MeetingChatSQL.text($0, 1) }
        #expect(oldRows == ["Team"])
        var withPersonal = migrated
        withPersonal.customFields.append(
            PersonCustomField(label: "City", value: "Rotterdam", position: 1, group: .personal))
        try copy.savePersonDetails(personID: id, details: withPersonal, today: library.now)
        let reread = try copy.personDetails(personID: id)
        #expect(reread.customFields.map(\.group) == [.contact, .personal])
    }

    @Test("A backup that cannot be made leaves no tables behind, and the next launch succeeds")
    func failedBackupRetries() throws {
        let library = try DetailsLibrary()
        _ = try library.person("Ada Synthetic")
        try library.sql("""
            DROP TABLE IF EXISTS meeting_people_merge_details;
            DROP TABLE IF EXISTS meeting_person_custom_fields;
            DROP TABLE IF EXISTS meeting_person_details;
            DELETE FROM local_migrations WHERE identifier = 'meeting_person_details_v1';
            """)
        // A file where the backups folder belongs makes the copy impossible.
        try Data("blocked".utf8).write(to: library.backupRoot)
        try library.store.migrateIfNeeded()
        #expect(try library.store.personDetailsAvailable() == false)
        try FileManager.default.removeItem(at: library.backupRoot)
        try library.store.migrateIfNeeded()
        #expect(try library.store.personDetailsAvailable())
        #expect(library.backupFiles().count == 1)
    }
}

// MARK: - 3. STORE
@Suite("Person details store", .serialized)
struct PersonDetailsStoreTests {
    @Test("Every typed field round-trips, and an emptied form keeps only the note")
    func roundTripAndClear() throws {
        let library = try DetailsLibrary()
        let id = try library.person("Jordan Synthetic", email: "jordan@example.com")
        try library.store.savePersonDetails(personID: id, details: library.fullDetails(), today: library.now)
        let read = try library.store.personDetails(personID: id)
        #expect(read.jobTitle == "Product lead")
        #expect(read.company == "Zorvane")
        #expect(read.department == "Product")
        #expect(read.sinceMonth == 3 && read.sinceYear == 2024)
        #expect(read.location == "Rotterdam" && read.timeZoneIdentifier == "Europe/Amsterdam")
        #expect(read.birthdayISO == "1988-03-14" && read.typedAge == nil)
        #expect(read.gender == "Man" && read.pronouns == "he/him")
        #expect(read.languages == "English, Dutch")
        #expect(read.phone == "+31 10 555 0100")
        #expect(read.note == "Prefers short calls before noon.")
        #expect(read.customFields.map { "\($0.label)=\($0.value)" } == ["Team=Core"])
        #expect(read.hasAnyDetail)
        #expect(read.email == "jordan@example.com")
        _ = read
        try library.store.savePersonDetails(personID: id, details: PersonDetails(), today: library.now)
        let emptied = try library.store.personDetails(personID: id)
        #expect(emptied.jobTitle == nil && emptied.company == nil && emptied.phone == nil)
        #expect(emptied.note == "Prefers short calls before noon.")
        #expect(emptied.hasAnyDetail)
        try library.store.savePersonDetails(personID: id, details: PersonDetails(note: ""), today: library.now)
        let cleared = try library.store.personDetails(personID: id)
        #expect(!cleared.hasAnyDetail)
        #expect(try library.store.personDetailsByPerson().isEmpty)
    }

    @Test("Saving details without a note keeps the Card note, and an empty note clears it")
    func detailsSaveKeepsNote() throws {
        let library = try DetailsLibrary()
        let id = try library.person("Jordan Synthetic")
        try library.store.setPersonNote(personID: id, note: "Typed on the Card tab.")
        var details = PersonDetails()
        details.jobTitle = "Product lead"
        try library.store.savePersonDetails(personID: id, details: details, today: library.now)
        var read = try library.store.personDetails(personID: id)
        #expect(read.note == "Typed on the Card tab.")
        #expect(read.jobTitle == "Product lead")
        details.note = ""
        details.jobTitle = "Senior lead"
        try library.store.savePersonDetails(personID: id, details: details, today: library.now)
        read = try library.store.personDetails(personID: id)
        #expect(read.note == nil)
        #expect(read.jobTitle == "Senior lead")
        details.note = "Written by a full save."
        try library.store.savePersonDetails(personID: id, details: details, today: library.now)
        read = try library.store.personDetails(personID: id)
        #expect(read.note == "Written by a full save.")
    }

    @Test("A birthday and a typed age never stand together, and a typed age keeps its year")
    func ageForms() throws {
        let library = try DetailsLibrary()
        let id = try library.person("Jordan Synthetic")
        var both = PersonDetails()
        both.birthdayISO = "1988-03-14"
        both.typedAge = 99
        try library.store.savePersonDetails(personID: id, details: both, today: library.now)
        var read = try library.store.personDetails(personID: id)
        #expect(read.birthdayISO == "1988-03-14" && read.typedAge == nil)
        var typed = PersonDetails()
        typed.typedAge = 38
        try library.store.savePersonDetails(personID: id, details: typed, today: library.now)
        read = try library.store.personDetails(personID: id)
        #expect(read.birthdayISO == nil && read.typedAge == 38)
        let year = Calendar.current.component(.year, from: library.now)
        #expect(read.typedAgeYear == year)
    }

    @Test("Refused values say why under their field and never repeat what was typed")
    func refusedValues() throws {
        let library = try DetailsLibrary()
        let id = try library.person("Jordan Synthetic")
        func refusal(_ details: PersonDetails) -> String {
            do {
                try library.store.savePersonDetails(personID: id, details: details, today: library.now)
                return "saved"
            } catch let error as DictationStoreError {
                return error.errorDescription ?? ""
            } catch {
                return "other"
            }
        }
        var future = PersonDetails()
        future.birthdayISO = "2999-01-01"
        future.jobTitle = "MarkerJobTitle7"
        #expect(refusal(future) == PersonDetailsValues.birthdayFutureMessage)
        #expect(!refusal(future).contains("MarkerJobTitle7"))
        var tooOld = PersonDetails()
        tooOld.typedAge = 131
        #expect(refusal(tooOld) == PersonDetailsValues.ageTooLargeMessage)
        var halfSince = PersonDetails()
        halfSince.sinceMonth = 3
        #expect(refusal(halfSince) == PersonDetailsValues.sinceIncompleteMessage)
        var badEmail = PersonDetails()
        badEmail.email = "not-an-address"
        #expect(refusal(badEmail) == MeetingPersonEmail.formatMessage)
        #expect(try library.store.personDetails(personID: id).hasAnyDetail == false)
    }

    @Test("Fields are held at 500 characters and the note at 5000")
    func lengthLimits() throws {
        let library = try DetailsLibrary()
        let id = try library.person("Jordan Synthetic")
        var details = PersonDetails()
        details.jobTitle = String(repeating: "a", count: 600)
        details.note = String(repeating: "b", count: 6_000)
        try library.store.savePersonDetails(personID: id, details: details, today: library.now)
        let read = try library.store.personDetails(personID: id)
        #expect(read.jobTitle?.count == 500)
        #expect(read.note?.count == 5_000)
    }

    @Test("Own fields without a label are not saved, and two with one label keep their order")
    func customFieldRules() throws {
        let library = try DetailsLibrary()
        let id = try library.person("Jordan Synthetic")
        var details = PersonDetails()
        details.customFields = [
            PersonCustomField(label: "", value: "nowhere", position: 0),
            PersonCustomField(label: "Team", value: "One", position: 1),
            PersonCustomField(label: "Team", value: "Two", position: 2),
            PersonCustomField(label: "  ", value: "blank", position: 3),
        ]
        try library.store.savePersonDetails(personID: id, details: details, today: library.now)
        let read = try library.store.personDetails(personID: id)
        #expect(read.customFields.map { "\($0.label)=\($0.value)@\($0.position)" } == ["Team=One@0", "Team=Two@1"])
    }

    @Test("Languages are held once each, in the order they were chosen")
    func languageListRule() throws {
        let library = try DetailsLibrary()
        let id = try library.person("Jordan Synthetic")
        var details = PersonDetails()
        details.languages = "Dutch, English, dutch,  French "
        try library.store.savePersonDetails(personID: id, details: details, today: library.now)
        #expect(try library.store.personDetails(personID: id).languages == "Dutch, English, French")
    }

    @Test("The email of the Details form is the table email, with the same check")
    func emailChange() throws {
        let library = try DetailsLibrary()
        let id = try library.person("Jordan Synthetic", email: "calendar@example.com")
        var unchanged = PersonDetails()
        unchanged.jobTitle = "Lead"
        unchanged.email = nil
        try library.store.savePersonDetails(personID: id, details: unchanged, today: library.now)
        var facts = try library.store.meetingPersonFacts()[id]
        #expect(facts?.email == "calendar@example.com" && facts?.emailIsManual == false)
        _ = facts
        var changed = PersonDetails()
        changed.email = "Typed@Example.com"
        try library.store.savePersonDetails(personID: id, details: changed, today: library.now)
        facts = try library.store.meetingPersonFacts()[id]
        #expect(facts?.email == "typed@example.com" && facts?.emailIsManual == true)
        var cleared = PersonDetails()
        cleared.email = ""
        try library.store.savePersonDetails(personID: id, details: cleared, today: library.now)
        facts = try library.store.meetingPersonFacts()[id]
        #expect(facts?.email == "calendar@example.com" && facts?.emailIsManual == false)
    }

    @Test("Attaching a contact or a calendar invitation writes no detail")
    func attachWritesNothing() throws {
        let library = try DetailsLibrary()
        let id = try library.person("Jordan Synthetic")
        let second = try library.meeting(title: "Second sync", names: [
            ("Jordan Synthetic", "contact:jordan", nil),
            ("Jordan Synthetic", "calendar:jordan", nil),
        ])
        _ = second
        let read = try library.store.personDetails(personID: id)
        #expect(!read.hasAnyDetail)
        #expect(read.jobTitle == nil && read.company == nil && read.location == nil)
    }

    @Test("The note writes alone and keeps the other fields")
    func noteAlone() throws {
        let library = try DetailsLibrary()
        let id = try library.person("Jordan Synthetic")
        try library.store.savePersonDetails(personID: id, details: library.fullDetails(), today: library.now)
        try library.store.setPersonNote(personID: id, note: "  New words.  ")
        let read = try library.store.personDetails(personID: id)
        #expect(read.note == "New words.")
        #expect(read.jobTitle == "Product lead")
        try library.store.setPersonNote(personID: id, note: "")
        #expect(try library.store.personDetails(personID: id).note == nil)
        #expect(try library.store.personDetails(personID: id).jobTitle == "Product lead")
    }

    @Test("Departments already typed are listed once each")
    func departments() throws {
        let library = try DetailsLibrary()
        for (name, department) in [("Ada Synthetic", "Product"), ("Ben Synthetic", "Ops"), ("Cid Synthetic", "Product")] {
            let id = try library.person(name)
            var details = PersonDetails()
            details.department = department
            try library.store.savePersonDetails(personID: id, details: details, today: library.now)
        }
        #expect(try library.store.personDetailDepartments() == ["Ops", "Product"])
    }

    @Test("A person with details is listed without a voice, and stays listed after a forget")
    func listedWithoutVoice() throws {
        let library = try DetailsLibrary()
        let id = try library.person("Jordan Synthetic")
        var details = PersonDetails()
        details.company = "Zorvane"
        try library.store.savePersonDetails(personID: id, details: details, today: library.now)
        var listed = try library.store.peopleWithVoices()
        #expect(listed.contains { $0.personID == id && $0.sampleCount == 0 })
        let withEmail = try library.person("Sam Synthetic")
        try library.store.setManualEmail(personID: withEmail, to: "sam@example.com")
        listed = try library.store.peopleWithVoices()
        #expect(listed.contains { $0.personID == withEmail && $0.sampleCount == 0 })
    }
}

// MARK: - 4. MERGE, REMOVAL AND CLEAR
@Suite("Person details merge and removal", .serialized)
struct PersonDetailsMergeRemovalTests {
    /// Two people who share an email address, so the store accepts their merge.
    private func mergePair(_ library: DetailsLibrary) throws -> (target: String, source: String) {
        let first = try library.person("Jordan Synthetic", identifier: "email:shared@example.com",
                                       email: "shared@example.com", meetingTitle: "First sync")
        let second = try library.person("Sam Synthetic", identifier: "manual:sam",
                                         email: "shared@example.com", meetingTitle: "Second sync")
        return (first, second)
    }

    private func seedPair(_ library: DetailsLibrary) throws -> (target: String, source: String) {
        let pair = try mergePair(library)
        var target = PersonDetails()
        target.jobTitle = "Product lead"
        target.note = "Target note."
        target.customFields = [PersonCustomField(label: "Team", value: "Ops", position: 0)]
        try library.store.savePersonDetails(personID: pair.target, details: target, today: library.now)
        var source = PersonDetails()
        source.jobTitle = "Senior lead"
        source.company = "Zorvane"
        source.note = "Source note."
        source.customFields = [
            PersonCustomField(label: "Team", value: "Core", position: 0),
            PersonCustomField(label: "Desk", value: "Harbour", position: 1),
        ]
        try library.store.savePersonDetails(personID: pair.source, details: source, today: library.now)
        return pair
    }

    @Test("The preview names each value that is not carried over, per choice of who is kept")
    func mergePreview() throws {
        let library = try DetailsLibrary()
        let pair = try seedPair(library)
        let preview = try library.store.personDetailsMergePreview(
            targetID: pair.target, sourceID: pair.source, today: library.now)
        #expect(preview.conflicts.map(\.field.label) == ["Job title", "Team"])
        #expect(preview.conflicts.first?.keptValue == "Product lead")
        #expect(preview.conflicts.first?.notCarriedValue == "Senior lead")
        #expect(preview.filledFields.map(\.label) == ["Company", "Desk"])
    }

    @Test("A merge fills the empty fields, keeps both notes and both people, and undo takes it back")
    func mergeAndUndo() throws {
        let library = try DetailsLibrary()
        let pair = try seedPair(library)
        try library.store.mergeMeetingPeople(targetID: pair.target, sourceID: pair.source)
        var merged = try library.store.personDetails(personID: pair.target)
        #expect(merged.jobTitle == "Product lead")
        #expect(merged.company == "Zorvane")
        #expect(merged.note == "Target note.\n\nSource note.")
        #expect(merged.customFields.map(\.label) == ["Team", "Desk"])
        #expect(merged.customFields.first { $0.label == "Team" }?.value == "Ops")
        let sourceKept = try library.store.personDetails(personID: pair.source)
        #expect(sourceKept.jobTitle == "Senior lead" && sourceKept.company == "Zorvane")
        #expect(sourceKept.note == "Source note.")
        let mergeID = try #require(try library.store.meetingPeopleMergeHistory(limit: 1).first?.id)
        try library.store.undoMeetingPeopleMerge(id: mergeID)
        merged = try library.store.personDetails(personID: pair.target)
        #expect(merged.company == nil)
        #expect(merged.note == "Target note.")
        #expect(merged.customFields.map(\.label) == ["Team"])
        #expect(merged.jobTitle == "Product lead")
    }

    @Test("A merge moves a place and its time zone together, and undo takes both back")
    func mergeMovesPlaceAndTimeZoneAsOnePair() throws {
        let library = try DetailsLibrary()
        let pair = try mergePair(library)
        var source = PersonDetails()
        source.location = "Berlin"
        source.timeZoneIdentifier = "Europe/Berlin"
        try library.store.savePersonDetails(personID: pair.source, details: source, today: library.now)

        let preview = try library.store.personDetailsMergePreview(
            targetID: pair.target, sourceID: pair.source, today: library.now)
        #expect(preview.filledFields.map(\.label) == ["Location", "Time zone"])
        #expect(preview.conflicts.isEmpty)

        try library.store.mergeMeetingPeople(targetID: pair.target, sourceID: pair.source)
        var merged = try library.store.personDetails(personID: pair.target)
        #expect(merged.location == "Berlin")
        #expect(merged.timeZoneIdentifier == "Europe/Berlin")

        let mergeID = try #require(try library.store.meetingPeopleMergeHistory(limit: 1).first?.id)
        try library.store.undoMeetingPeopleMerge(id: mergeID)
        merged = try library.store.personDetails(personID: pair.target)
        #expect(merged.location == nil)
        #expect(merged.timeZoneIdentifier == nil)
    }

    @Test("A merge keeps its own place and time zone and names both conflicts in the preview")
    func mergePlaceConflictNamesBothFields() throws {
        let library = try DetailsLibrary()
        let pair = try mergePair(library)
        var target = PersonDetails()
        target.location = "Munich"
        target.timeZoneIdentifier = "Europe/Berlin"
        try library.store.savePersonDetails(personID: pair.target, details: target, today: library.now)
        var source = PersonDetails()
        source.location = "Berlin"
        source.timeZoneIdentifier = "Europe/Madrid"
        try library.store.savePersonDetails(personID: pair.source, details: source, today: library.now)

        let preview = try library.store.personDetailsMergePreview(
            targetID: pair.target, sourceID: pair.source, today: library.now)
        #expect(preview.filledFields.isEmpty)
        #expect(preview.conflicts.map(\.field.label) == ["Location", "Time zone"])
        #expect(preview.conflicts.map(\.keptValue) == ["Munich", "Europe/Berlin"])
        #expect(preview.conflicts.map(\.notCarriedValue) == ["Berlin", "Europe/Madrid"])

        try library.store.mergeMeetingPeople(targetID: pair.target, sourceID: pair.source)
        let merged = try library.store.personDetails(personID: pair.target)
        #expect(merged.location == "Munich")
        #expect(merged.timeZoneIdentifier == "Europe/Berlin")
    }

    @Test("A merge with half a place copies neither half from the other person")
    func mergeWithHalfPlaceCopiesNeither() throws {
        let library = try DetailsLibrary()
        let pair = try mergePair(library)
        var target = PersonDetails()
        target.timeZoneIdentifier = "Europe/Berlin"
        try library.store.savePersonDetails(personID: pair.target, details: target, today: library.now)
        var source = PersonDetails()
        source.location = "Berlin"
        source.timeZoneIdentifier = "Europe/Berlin"
        try library.store.savePersonDetails(personID: pair.source, details: source, today: library.now)

        let preview = try library.store.personDetailsMergePreview(
            targetID: pair.target, sourceID: pair.source, today: library.now)
        #expect(preview.filledFields.isEmpty)
        #expect(preview.conflicts.isEmpty)

        try library.store.mergeMeetingPeople(targetID: pair.target, sourceID: pair.source)
        let merged = try library.store.personDetails(personID: pair.target)
        #expect(merged.location == nil)
        #expect(merged.timeZoneIdentifier == "Europe/Berlin")
    }

    @Test("Undo leaves a filled value that was edited since the merge standing")
    func undoKeepsEditedValue() throws {
        let library = try DetailsLibrary()
        let pair = try seedPair(library)
        try library.store.mergeMeetingPeople(targetID: pair.target, sourceID: pair.source)
        var edited = try library.store.personDetails(personID: pair.target)
        edited.company = "Edited Synthetic"
        try library.store.savePersonDetails(personID: pair.target, details: edited, today: library.now)
        let mergeID = try #require(try library.store.meetingPeopleMergeHistory(limit: 1).first?.id)
        try library.store.undoMeetingPeopleMerge(id: mergeID)
        let read = try library.store.personDetails(personID: pair.target)
        #expect(read.company == "Edited Synthetic")
    }

    @Test("Saving the details of a person merged away is refused with the reason")
    func mergedAwaySaveRefused() throws {
        let library = try DetailsLibrary()
        let pair = try seedPair(library)
        try library.store.mergeMeetingPeople(targetID: pair.target, sourceID: pair.source)
        var details = PersonDetails()
        details.company = "Elsewhere"
        do {
            try library.store.savePersonDetails(personID: pair.source, details: details, today: library.now)
            Issue.record("the save of a merged-away person should be refused")
        } catch let error as DictationStoreError {
            #expect(error.errorDescription == PersonDetailsValues.personMergedMessage)
        }
    }

    @Test("A person with only typed details is used, so no removal takes them")
    func removalRefuses() throws {
        let library = try DetailsLibrary()
        let meetingID = try library.meeting(title: "Invented sync", names: [("Jordan Synthetic", "manual:jordan", nil)])
        let id = try #require(try library.personID("Jordan Synthetic"))
        try library.store.removeMeetingParticipant(meetingID: meetingID, participantIdentifier: "manual:jordan")
        var details = PersonDetails()
        details.company = "Zorvane"
        try library.store.savePersonDetails(personID: id, details: details, today: library.now)
        let check = try library.store.personRemovalCheck(personID: id)
        #expect(!check.canRemove)
        #expect(check.uses.first { $0.kind == .details }?.count == 1)
        let result = try library.store.removeUnusedPerson(personID: id)
        #expect(!result.canRemove)
        #expect(try library.store.personDisplayNames()[id] != nil)
        let removed = try library.store.withChatDatabase { db in
            try library.store.removeTypedNamePerson(meetingID: nil, personID: id, db: db)
        }
        #expect(!removed)
        #expect(try library.store.personDisplayNames()[id] != nil)
    }

    @Test("Clearing all meetings removes the typed details with the people")
    func clearRemovesDetails() throws {
        let library = try DetailsLibrary()
        let id = try library.person("Jordan Synthetic")
        try library.store.savePersonDetails(personID: id, details: library.fullDetails(), today: library.now)
        try library.store.clearMeetings()
        #expect(try library.store.personDetailsByPerson().isEmpty)
        #expect(try library.store.personDetails(personID: id).hasAnyDetail == false)
    }
}

@Suite("Person details backup open cleanup", .serialized)
struct PersonDetailsBackupOpenCleanupTests {
    @Test("a failed backup open closes every connection sqlite returned")
    func failedBackupOpenClosesHandles() throws {
        let library = try DetailsLibrary()
        defer { try? FileManager.default.removeItem(at: library.root) }
        let tracker = BackupOpenTracker()
        library.store.personDetailsBackupOpen = { _, handle in
            var connection: OpaquePointer?
            _ = sqlite3_open_v2(":memory:", &connection, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil)
            handle?.pointee = connection
            tracker.recordOpen(connection)
            return SQLITE_ERROR
        }
        library.store.personDetailsBackupClose = { connection in
            tracker.recordClose(connection)
            return sqlite3_close(connection)
        }
        for _ in 0..<100 {
            #expect(throws: (any Error).self) {
                try library.store.backupDatabaseBeforePersonDetails(db: nil)
            }
        }
        #expect(tracker.opened == 100)
        #expect(tracker.closed == 100)
        #expect(tracker.active == 0)
        #expect(!tracker.doubleClosed)
    }
}

private final class BackupOpenTracker {
    private let lock = NSLock()
    private var activeHandles: Set<UInt> = []
    private var openCount = 0
    private var closeCount = 0
    private var doubleClose = false

    var opened: Int { lock.lock(); defer { lock.unlock() }; return openCount }
    var closed: Int { lock.lock(); defer { lock.unlock() }; return closeCount }
    var active: Int { lock.lock(); defer { lock.unlock() }; return activeHandles.count }
    var doubleClosed: Bool { lock.lock(); defer { lock.unlock() }; return doubleClose }

    func recordOpen(_ handle: OpaquePointer?) {
        guard let handle else { return }
        lock.lock()
        activeHandles.insert(unsafeBitCast(handle, to: UInt.self))
        openCount += 1
        lock.unlock()
    }

    func recordClose(_ handle: OpaquePointer?) {
        guard let handle else { return }
        lock.lock()
        let address = unsafeBitCast(handle, to: UInt.self)
        if activeHandles.remove(address) == nil { doubleClose = true }
        closeCount += 1
        lock.unlock()
    }
}
