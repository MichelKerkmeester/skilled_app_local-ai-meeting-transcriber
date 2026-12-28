// ───────────────────────────────────────────────────────────────
// MODULE: People Page Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The invented library the People pictures are drawn from: six people with a month of meetings,
// open tasks, voice samples and one voice nobody has named.
import Foundation
import TranscriberCore
@testable import TranscriberApp

/// Which invented people a picture seeds.
enum PeopleShotLibrary: Equatable {
    case month
    /// The same month with names too long for their column.
    case longNames
    /// Jordan with 60 meetings, for a timeline longer than one page.
    case sixtyMeetings
    /// The meeting weeks of the approved panel drawings, with three people.
    case panelDrawing
}

/// Which typed details a picture seeds for its people.
enum PeopleShotDetails: Equatable {
    /// The job titles and companies of the approved drawings, with Jordan fully filled.
    case drawing
    /// No typed details at all.
    case empty
    /// Jordan with values long enough to wrap in the panel.
    case longValues
    /// Jordan with twenty own fields.
    case manyFields
    /// Jordan with the typed details of the panel drawings.
    case panelDrawing
}

extension Fixture {
    /// 13:35 on 10.12.2026 in this Mac's zone, the day and clock the People pictures are drawn on.
    static var peopleShotNow: Date { peopleShotDate(10, 13, 35) }

    static func peopleShotDate(_ day: Int, _ hour: Int, _ minute: Int, month: Int = 12, year: Int = 2026) -> Date {
        Calendar(identifier: .gregorian).date(from: DateComponents(year: year, month: month, day: day,
                                                                   hour: hour, minute: minute)) ?? Date()
    }

    private static let peopleShotEmails = [
        "Avery": "avery.quinn@example.com", "Jordan": "jordan.vale@example.com", "Sam": "sam.ortega@example.com",
        "Rune": "rune.brandt@example.com", "Lena": "lena.mori@example.com", "Tomas": "tomas.keller@example.com",
    ]

    /// Seeds the month into an empty library and returns each person's id by first name. A voice
    /// person with no meeting and no address, Nora, is seeded too when `quiet` is set.
    @discardableResult
    func seedPeopleShot(_ library: PeopleShotLibrary = .month, quiet: Bool = false,
                        detailsVariant: PeopleShotDetails = .drawing) -> [String: String] {
        if library == .panelDrawing { return seedPanelDrawing() }
        todayNow = Self.peopleShotNow
        let recording = (try? SampleLibrary.writeSyntheticRecording(in: support)) ?? ""
        let long = library == .longNames
        let people: [(key: String, name: String, contact: Bool)] = [
            ("Avery", long ? "Avery Quinn-Featherstone Winterbourne of Lower Marlow" : "Avery Quinn", true),
            ("Jordan", long ? "Jordan Alexandra Vale-Castellanos de la Fuente" : "Jordan Vale", true),
            ("Sam", "Sam Ortega", false),
            ("Rune", "Rune Brandt", true),
            ("Lena", "Lena Mori", true),
            ("Tomas", "Tomas Keller", false),
        ]
        var ids: [String: String] = [:]
        var names: [String: (name: String, contact: Bool)] = [:]
        for person in people { names[person.key] = (person.name, person.contact) }

        func meeting(_ title: String, _ start: Date, minutes: Int, attendees: [String], notes: String = "") -> Int64 {
            guard let id = try? store.insertMeeting(title: title, calendarEventID: nil, startTime: start,
                                                    endTime: start.addingTimeInterval(Double(minutes) * 60),
                                                    rawTranscript: "", formattedNotes: notes, micAudioPath: nil,
                                                    systemAudioPath: nil, savedRecordingPath: recording) else { return 0 }
            for key in attendees {
                guard let person = names[key] else { continue }
                let email = Self.peopleShotEmails[key]!
                try? store.attachMeetingParticipant(meetingID: id, participant: MeetingParticipantDraft(
                    participantIdentifier: person.contact ? "contact:fixture-\(key)" : "email:\(email)",
                    displayName: person.name, emailAddress: email, personID: ids[key]))
                if ids[key] == nil {
                    ids[key] = (try? store.searchMeetingPeople(query: person.name).first?.personID) ?? nil
                }
            }
            return id
        }
        func voice(_ meetingID: Int64, _ label: String, person key: String?, seconds: Double, at date: Date) {
            _ = try? store.insertSpeakerVoiceprints([SpeakerVoiceprint(
                meetingID: meetingID, route: .system, speakerLabel: label, speakerKey: "system:\(label)",
                embedding: [Float](repeating: 0.1, count: SpeakerVoiceprintModel.dimension),
                modelKey: SpeakerVoiceprintModel.currentKey, speechSeconds: seconds, sampleStart: 1, sampleEnd: 5,
                createdAt: date)])
            if let key, let personID = ids[key] {
                try? store.confirmSpeaker(meetingID: meetingID, route: .system, label: label, personID: personID)
            }
        }

        let halvikStart = Self.peopleShotDate(10, 11, 3)
        let halvik = meeting("Halvik launch standup", halvikStart, minutes: 30, attendees: ["Avery", "Jordan"], notes: """
        ## Action items
        - [ ] Cut one line from the header {owner=\(names["Jordan"]!.name)}
        - [ ] Book the first training {owner=\(names["Jordan"]!.name), due=2026-12-15}
        """)
        let zorvaneStart = Self.peopleShotDate(10, 9, 53)
        let zorvane = meeting("Zorvane quarterly planning", zorvaneStart, minutes: 45, attendees: ["Jordan", "Sam"],
                              notes: "## Decisions\n- Checked the dictionary import")
        let quilletStart = Self.peopleShotDate(9, 9, 53)
        let quillet = meeting("Quillet design review", quilletStart, minutes: 40, attendees: ["Avery", "Jordan"],
                              notes: "## Decisions\n- Chose the second layout")
        _ = meeting("Brennix Labs onboarding", Self.peopleShotDate(8, 10, 30), minutes: 35, attendees: ["Jordan", "Rune"],
                    notes: "## Decisions\n- Walked through the accounts")
        _ = meeting("Fen-Karu launch retro", Self.peopleShotDate(4, 15, 15), minutes: 30, attendees: ["Jordan"],
                    notes: "## Decisions\n- Flagged the late handover")
        _ = meeting("Silparth hiring loop", Self.peopleShotDate(3, 11, 0), minutes: 30, attendees: ["Jordan"],
                    notes: "## Decisions\n- Two candidates made the next round")
        // Three older ones give Jordan nine meetings and 4 h 45 min together.
        for day in [2, 1] { _ = meeting("Vantor budget review", Self.peopleShotDate(day, 10, 0), minutes: 25, attendees: ["Jordan"]) }
        _ = meeting("Orvel partner check-in", Self.peopleShotDate(30, 10, 0, month: 11), minutes: 25, attendees: ["Jordan"])
        // Fifteen more without Jordan make 24 meetings in the 30 days.
        var rest: [[String]] = Array(repeating: ["Avery"], count: 10)
        for index in 0..<6 { rest[index].append("Sam") }
        rest += [["Rune"], ["Rune"], ["Lena"], ["Lena"], ["Tomas"]]
        var others: [(id: Int64, start: Date)] = []
        for (index, attendees) in rest.enumerated() {
            let start: Date
            switch attendees {
            case ["Rune"]: start = Self.peopleShotDate(index == 10 ? 7 : 1, 14, 0)
            case ["Lena"]: start = Self.peopleShotDate(index == 12 ? 7 : 1, 13, 0)
            case ["Tomas"]: start = Self.peopleShotDate(2, 16, 0)
            default: start = Self.peopleShotDate(28 - index, 15, 0, month: 11)
            }
            others.append((meeting("Weekly sync \(index + 1)", start, minutes: 25, attendees: attendees), start))
        }
        if library == .sixtyMeetings {
            for index in 0..<51 {
                _ = meeting("Planning review \(index + 1)", Self.peopleShotDate(1, 9, 0, month: 6).addingTimeInterval(Double(index) * 86_400),
                            minutes: 30, attendees: ["Jordan"])
            }
        }

        // Jordan spoke 102 of the 300 measured seconds of the recent meetings.
        voice(halvik, "Speaker 1", person: "Jordan", seconds: 34, at: halvikStart)
        voice(zorvane, "Speaker 1", person: "Jordan", seconds: 34, at: zorvaneStart)
        voice(quillet, "Speaker 1", person: "Jordan", seconds: 34, at: quilletStart)
        voice(halvik, "Speaker 2", person: "Avery", seconds: 80, at: halvikStart)
        voice(zorvane, "Speaker 2", person: "Sam", seconds: 60, at: zorvaneStart)
        voice(zorvane, "Speaker 3", person: nil, seconds: 8, at: zorvaneStart)
        voice(quillet, "Speaker 2", person: "Avery", seconds: 50, at: quilletStart)
        // The rest of the samples stand in meetings Jordan was not in, so the share stays.
        for (key, index, label) in [("Avery", 6, "Speaker 1"), ("Sam", 0, "Speaker 2"), ("Sam", 1, "Speaker 2"),
                                    ("Rune", 10, "Speaker 1"), ("Lena", 12, "Speaker 1"), ("Tomas", 14, "Speaker 1")] {
            voice(others[index].id, label, person: key, seconds: 12, at: others[index].start)
        }

        // The typed details of the approved drawings: a job title and company per person, and
        // Jordan filled through every group with the note his card shows.
        if detailsVariant != .empty {
            func saveDetails(_ key: String, _ details: PersonDetails) {
                guard let personID = ids[key] else { return }
                try? store.savePersonDetails(personID: personID, details: details, today: Self.peopleShotNow)
            }
            saveDetails("Avery", PersonDetails(jobTitle: "Design director", company: "Halvik"))
            saveDetails("Sam", PersonDetails(jobTitle: "Engineer", company: "Quillet"))
            saveDetails("Rune", PersonDetails(jobTitle: "Account lead", company: "Brennix Labs"))
            saveDetails("Lena", PersonDetails(jobTitle: "Researcher", company: "Telodo"))
            saveDetails("Tomas", PersonDetails(jobTitle: "Finance manager", company: "Vantor"))
            var jordan = PersonDetails()
            jordan.jobTitle = long
                ? "Product lead for the whole Zorvane platform team across planning and delivery"
                : "Product lead"
            jordan.company = "Zorvane"
            jordan.department = "Product"
            jordan.sinceMonth = 3
            jordan.sinceYear = 2024
            jordan.location = "Rotterdam"
            jordan.timeZoneIdentifier = "Europe/Amsterdam"
            jordan.birthdayISO = "1988-03-14"
            jordan.gender = "Man"
            jordan.pronouns = "he/him"
            jordan.languages = "English, Dutch"
            jordan.note = "Prefers short calls before noon."
            switch detailsVariant {
            case .drawing, .empty, .panelDrawing:
                break
            case .longValues:
                jordan.location = "Rotterdam, South Holland, in the office by the harbour on the third floor"
                jordan.department = "Product management for the planning and delivery platform team"
                jordan.note = "Prefers short calls before noon, keeps Thursday mornings for the planning review, and"
                    + " reads the written recap before every call so the meeting itself can stay short."
                jordan.customFields = [
                    PersonCustomField(label: "Assists with",
                                      value: "The launch checklist, the hiring loop debriefs and the partner reviews",
                                      position: 0),
                ]
            case .manyFields:
                jordan.customFields = (1...20).map { index in
                    PersonCustomField(label: "Field \(index)", value: "Value \(index)", position: index - 1)
                }
            }
            saveDetails("Jordan", jordan)
        }

        if quiet, let id = try? store.insertMeeting(
            title: "Kickoff", calendarEventID: nil, startTime: Self.peopleShotDate(1, 10, 0, month: 3),
            endTime: Self.peopleShotDate(1, 11, 0, month: 3), rawTranscript: "", formattedNotes: "",
            micAudioPath: nil, systemAudioPath: nil, savedRecordingPath: nil) {
            try? store.attachMeetingParticipant(meetingID: id, participant: MeetingParticipantDraft(
                participantIdentifier: "manual:fixture-nora", displayName: "Nora Lind"))
            ids["Nora"] = (try? store.searchMeetingPeople(query: "Nora Lind").first?.personID) ?? nil
            // A confirmed voice in March lists her, with nothing in the last 30 days.
            if let noraID = ids["Nora"] {
                _ = try? store.insertSpeakerVoiceprints([SpeakerVoiceprint(
                    meetingID: id, route: .system, speakerLabel: "Speaker 1", speakerKey: "system:Speaker 1",
                    embedding: [Float](repeating: 0.1, count: SpeakerVoiceprintModel.dimension),
                    modelKey: SpeakerVoiceprintModel.currentKey, speechSeconds: 12, sampleStart: 1, sampleEnd: 5,
                    createdAt: Self.peopleShotDate(1, 10, 0, month: 3))])
                try? store.confirmSpeaker(meetingID: id, route: .system, label: "Speaker 1", personID: noraID)
            }
        }
        controller.syncAppState()
        return ids
    }

    /// The library of the approved panel drawings: Jordan in the weeks of December 2026 and
    /// December 2025, Avery with twelve meetings and Sam with eight, 18 of them in the last
    /// 30 days, Jordan speaking 33 percent of the measured seconds of his recent meetings.
    @discardableResult
    func seedPanelDrawing() -> [String: String] {
        todayNow = Self.peopleShotNow
        let recording = (try? SampleLibrary.writeSyntheticRecording(in: support)) ?? ""
        var ids: [String: String] = [:]
        func day(_ day: Int, _ hour: Int, _ minute: Int, month: Int = 12, year: Int = 2026) -> Date {
            Self.peopleShotDate(day, hour, minute, month: month, year: year)
        }
        func meeting(_ title: String, _ start: Date, minutes: Int, attendees: [String]) -> Int64 {
            guard let id = try? store.insertMeeting(title: title, calendarEventID: nil, startTime: start,
                                                    endTime: start.addingTimeInterval(Double(minutes) * 60),
                                                    rawTranscript: "", formattedNotes: "", micAudioPath: nil,
                                                    systemAudioPath: nil, savedRecordingPath: recording) else { return 0 }
            let identifiers = [
                "Avery": "contact:fixture-Avery",
                "Jordan": "email:jordan.vale@example.com",
                "Sam": "email:sam.ortega@example.com",
            ]
            let names = ["Avery": "Avery Quinn", "Jordan": "Jordan Vale", "Sam": "Sam Ortega"]
            for key in attendees {
                guard let name = names[key], let identifier = identifiers[key] else { continue }
                let email = Self.peopleShotEmails[key]!
                try? store.attachMeetingParticipant(meetingID: id, participant: MeetingParticipantDraft(
                    participantIdentifier: identifier, displayName: name, emailAddress: email,
                    personID: ids[key]))
                if ids[key] == nil {
                    ids[key] = (try? store.searchMeetingPeople(query: name).first?.personID) ?? nil
                }
            }
            return id
        }
        func voice(_ meetingID: Int64, _ label: String, person key: String?, seconds: Double, at date: Date) {
            _ = try? store.insertSpeakerVoiceprints([SpeakerVoiceprint(
                meetingID: meetingID, route: .system, speakerLabel: label, speakerKey: "system:\(label)",
                embedding: [Float](repeating: 0.1, count: SpeakerVoiceprintModel.dimension),
                modelKey: SpeakerVoiceprintModel.currentKey, speechSeconds: seconds, sampleStart: 1, sampleEnd: 5,
                createdAt: date)])
            if let key, let personID = ids[key] {
                try? store.confirmSpeaker(meetingID: meetingID, route: .system, label: label, personID: personID)
            }
        }
        let zorvane = meeting("Zorvane quarterly planning", day(10, 9, 53), minutes: 45, attendees: ["Avery", "Jordan", "Sam"])
        let halvik = meeting("Halvik launch standup", day(9, 11, 3), minutes: 30, attendees: ["Avery", "Jordan"])
        let brennix = meeting("Brennix Labs onboarding", day(8, 10, 30), minutes: 35, attendees: ["Jordan"])
        _ = meeting("Product planning", day(7, 10, 0), minutes: 20, attendees: ["Jordan"])
        _ = meeting("Zorvane design review", day(4, 14, 0), minutes: 35, attendees: ["Jordan"])
        _ = meeting("Partner feedback", day(2, 11, 0), minutes: 25, attendees: ["Jordan"])
        _ = meeting("Hiring plan", day(1, 14, 30), minutes: 20, attendees: ["Jordan"])
        _ = meeting("Halvik launch review", day(27, 11, 0, month: 11), minutes: 30, attendees: ["Jordan"])
        _ = meeting("Zorvane roadmap", day(25, 9, 30, month: 11), minutes: 25, attendees: ["Jordan"])
        _ = meeting("Zorvane launch review", day(12, 15, 0, year: 2025), minutes: 30, attendees: ["Jordan"])
        _ = meeting("Planning for Zorvane", day(9, 9, 53, year: 2025), minutes: 30, attendees: ["Jordan"])
        _ = meeting("Zorvane partner briefing", day(5, 10, 0, year: 2025), minutes: 30, attendees: ["Jordan"])
        _ = meeting("Zorvane design review", day(3, 14, 30, year: 2025), minutes: 30, attendees: ["Jordan"])
        _ = meeting("Zorvane budget review", day(27, 11, 0, month: 11, year: 2025), minutes: 30, attendees: ["Jordan"])
        _ = meeting("Zorvane kickoff", day(24, 9, 0, month: 11, year: 2025), minutes: 30, attendees: ["Jordan"])
        for (title, date) in [("Avery sync", day(5, 10, 0)), ("Avery review", day(3, 10, 0)),
                              ("Avery planning", day(28, 10, 0, month: 11)), ("Avery retro", day(19, 10, 0, month: 11)),
                              ("Avery intro", day(12, 10, 0, month: 11))] {
            _ = meeting(title, date, minutes: 30, attendees: ["Avery"])
        }
        for (title, date) in [("Avery autumn one", day(30, 10, 0, month: 10)), ("Avery autumn two", day(22, 10, 0, month: 10)),
                              ("Avery autumn three", day(15, 10, 0, month: 10)), ("Avery autumn four", day(8, 10, 0, month: 10)),
                              ("Avery autumn five", day(1, 10, 0, month: 10))] {
            _ = meeting(title, date, minutes: 30, attendees: ["Avery"])
        }
        _ = meeting("Sam sync", day(9, 15, 0), minutes: 30, attendees: ["Sam"])
        _ = meeting("Sam planning", day(29, 10, 0, month: 11), minutes: 30, attendees: ["Sam"])
        _ = meeting("Sam intro", day(17, 10, 0, month: 11), minutes: 30, attendees: ["Sam"])
        for (title, date) in [("Sam autumn one", day(27, 10, 0, month: 10)), ("Sam autumn two", day(20, 10, 0, month: 10)),
                              ("Sam autumn three", day(13, 10, 0, month: 10)), ("Sam autumn four", day(6, 10, 0, month: 10))] {
            _ = meeting(title, date, minutes: 30, attendees: ["Sam"])
        }
        _ = meeting("Ops sync", day(6, 16, 0), minutes: 25, attendees: [])
        voice(zorvane, "Speaker 1", person: "Jordan", seconds: 34, at: day(10, 9, 53))
        voice(zorvane, "Speaker 2", person: "Sam", seconds: 60, at: day(10, 9, 53))
        voice(zorvane, "Speaker 3", person: nil, seconds: 8, at: day(10, 9, 53))
        voice(halvik, "Speaker 1", person: "Jordan", seconds: 34, at: day(9, 11, 3))
        voice(halvik, "Speaker 2", person: "Avery", seconds: 140, at: day(9, 11, 3))
        voice(brennix, "Speaker 1", person: "Jordan", seconds: 34, at: day(8, 10, 30))
        if let samID = ids["Sam"] {
            try? store.setManualEmail(personID: samID, to: "sam.ortega@example.com")
        }
        if let jordanID = ids["Jordan"] {
            var details = PersonDetails()
            details.jobTitle = "Product designer"
            details.company = "Zorvane"
            details.sinceMonth = 11
            details.sinceYear = 2025
            details.timeZoneIdentifier = "Europe/Amsterdam"
            details.email = "jordan.vale@example.com"
            details.customFields = [PersonCustomField(label: "Slack name", value: "@jordan", position: 0, group: .work)]
            try? store.savePersonDetails(personID: jordanID, details: details, today: Self.peopleShotNow)
        }
        controller.syncAppState()
        return ids
    }
}

// MARK: - LONG LISTS
extension Fixture {
    /// Enough people that the table runs past the window. A hand-set address keeps each one listed.
    func addPeopleBelowTheFold() {
        guard let meetingID = try? store.recentMeetings(limit: 1).first?.id else { return }
        for number in 1...14 {
            let name = "Quill Tester \(number)"
            try? store.attachMeetingParticipant(
                meetingID: meetingID,
                participant: MeetingParticipantDraft(participantIdentifier: "shot-\(number)", displayName: name, emailAddress: nil))
            if let personID = try? store.searchMeetingPeople(query: name).first(where: { $0.displayName == name })?.personID {
                try? store.setManualEmail(personID: personID, to: "tester\(number)@example.com")
            }
        }
    }

    /// Enough invented words that the list runs past the window.
    func addWordsBelowTheFold() {
        controller.updateConfig { config in
            config.customWords += (1...24).map { CustomWord(word: "Quillet \($0)", replacement: nil) }
        }
    }
}
