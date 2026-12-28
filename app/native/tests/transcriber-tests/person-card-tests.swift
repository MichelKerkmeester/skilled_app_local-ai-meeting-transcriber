// ───────────────────────────────────────────────────────────────
// MODULE: Person Panel Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import Observation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

// MARK: Fixture
private let panelNow = Date(timeIntervalSince1970: 1_800_000_000)

/// An invented store with one person, Jordan Vale, and whatever meetings a test adds.
private struct PanelStore {
    let url = FileManager.default.temporaryDirectory
        .appendingPathComponent("transcriber-person-panel-\(UUID().uuidString).db")
    let store: DictationStore

    init() throws {
        store = DictationStore(databaseURL: url)
        try store.migrateIfNeeded()
    }

    @discardableResult
    func meeting(_ title: String = "Invented sync", daysAgo: Double, minutes: Double = 30, notes: String = "",
                 names: [String] = ["Jordan Vale"]) throws -> Int64 {
        let start = panelNow.addingTimeInterval(-daysAgo * 86_400)
        let id = try store.insertMeeting(title: title, calendarEventID: nil, startTime: start,
                                         endTime: start.addingTimeInterval(minutes * 60), rawTranscript: "",
                                         formattedNotes: notes, micAudioPath: nil, systemAudioPath: nil,
                                         savedRecordingPath: nil)
        for name in names {
            try store.attachMeetingParticipant(meetingID: id, participant: MeetingParticipantDraft(
                participantIdentifier: "manual:\(name)", displayName: name, personID: try personID(name)))
        }
        return id
    }

    func personID(_ name: String) throws -> String? {
        try store.searchMeetingPeople(query: name).first { $0.displayName == name }?.personID
    }

    func voice(_ meetingID: Int64, label: String, person: String?, seconds: Double) throws {
        _ = try store.insertSpeakerVoiceprints([SpeakerVoiceprint(
            meetingID: meetingID, route: .system, speakerLabel: label, speakerKey: "system:\(label)",
            embedding: [Float](repeating: 0.2, count: SpeakerVoiceprintModel.dimension),
            modelKey: SpeakerVoiceprintModel.currentKey, speechSeconds: seconds)])
        if let person, let id = try personID(person) {
            try store.confirmSpeaker(meetingID: meetingID, route: .system, label: label, personID: id)
        }
    }
}

private let taskNotes = """
## Decisions
- Kept the **second** layout

## Action items
- [ ] Cut one line from the header {owner=Jordan Vale}
- [x] Send the invite {owner=Jordan Vale}
- [ ] Book the first training {owner=Jordan, due=2027-01-20}
- [ ] Write the recap {owner=Sam Ortega}
"""

// MARK: Facts
@Suite("Person panel facts", .serialized)
struct PersonPanelFactsTests {
    @Test("The last 30 days count meetings on their side of the border, and never a deleted one")
    func thirtyDayBorder() throws {
        let fixture = try PanelStore()
        try fixture.meeting(daysAgo: 0)
        try fixture.meeting(daysAgo: 29.99)
        try fixture.meeting(daysAgo: 30.01)
        try fixture.meeting(daysAgo: 1, names: ["Sam Ortega"])
        let deleted = try fixture.meeting(daysAgo: 2)
        try fixture.store.deleteMeeting(id: deleted)
        let recent = try fixture.store.recentContact(since: PersonPanelLogic.since(panelNow))
        let jordan = try #require(try fixture.personID("Jordan Vale"))
        #expect(recent.total == 3)
        #expect(recent.byPerson[jordan] == 2)
    }

    @Test("The card reads talk time as a share of the measured seconds, together as recorded length and only open tasks")
    func cardFacts() throws {
        let fixture = try PanelStore()
        let first = try fixture.meeting(daysAgo: 1, minutes: 45, notes: taskNotes, names: ["Jordan Vale", "Sam Ortega"])
        try fixture.meeting(daysAgo: 2, minutes: 15)
        try fixture.meeting(daysAgo: 60, minutes: 90)
        try fixture.voice(first, label: "Speaker 1", person: "Jordan Vale", seconds: 30)
        try fixture.voice(first, label: "Speaker 2", person: nil, seconds: 70)
        let id = try #require(try fixture.personID("Jordan Vale"))
        let data = try PersonPanelLogic.read(databaseURL: fixture.url, personID: id, name: "Jordan Vale",
                                             others: ["Sam Ortega"], now: panelNow)
        #expect(data.togetherSeconds == 60 * 60)
        #expect(data.talkShare == 0.3)
        #expect(data.tasks.map(\.text) == ["Cut one line from the header", "Book the first training"])
        #expect(data.tasks.map(\.due) == [nil, "2027-01-20"])
        #expect(data.timeline.count == 3)
        #expect(data.timeline[0].line == PeopleCopy.Panel.openTasksLine(2))
        #expect(PersonPanelLogic.talkLabel(data.talkShare) == "30%")
        #expect(PersonPanelLogic.togetherLabel(0) == PeopleCopy.Panel.zeroDuration)
    }

    @Test("A person with no measured voice reads a dash")
    func noMeasuredVoice() throws {
        let fixture = try PanelStore()
        try fixture.meeting(daysAgo: 1)
        let id = try #require(try fixture.personID("Jordan Vale"))
        let data = try PersonPanelLogic.read(databaseURL: fixture.url, personID: id, name: "Jordan Vale",
                                             others: [], now: panelNow)
        #expect(data.talkShare == nil)
        #expect(PersonPanelLogic.talkLabel(nil) == PeopleCopy.Panel.notMeasuredDash)
    }

    @Test("A first name owns a task only while nobody else has it")
    func firstNameOwner() {
        #expect(PersonPanelLogic.owns("jordan", name: "Jordan Vale", others: ["Sam Ortega"]))
        #expect(!PersonPanelLogic.owns("Jordan", name: "Jordan Vale", others: ["Jordan Ray"]))
        #expect(PersonPanelLogic.owns("Jordan Vale", name: "Jordan Vale", others: ["Jordan Ray"]))
        #expect(!PersonPanelLogic.owns(nil, name: "Jordan Vale", others: []))
    }

    @Test("The timeline line is the open tasks, else the first decision, else nothing")
    func timelineLine() {
        #expect(PersonPanelLogic.line(openTasks: 1, notes: taskNotes) == PeopleCopy.Panel.openTasksLine(1))
        #expect(PersonPanelLogic.line(openTasks: 0, notes: taskNotes) == "Kept the second layout")
        #expect(PersonPanelLogic.line(openTasks: 0, notes: "Plain words") == nil)
        #expect(PersonPanelLogic.line(openTasks: 0,
            notes: "## Summary\n***\nWords.\n\n## Decisions\n- Kept the second layout") == "Kept the second layout")
        #expect(PersonPanelLogic.openTasksLine(12) == PeopleCopy.Panel.openTasksLine(12))
    }

    @Test("Sixty meetings come newest first in pages of 20")
    func timelinePages() throws {
        let fixture = try PanelStore()
        for index in 0..<60 { try fixture.meeting("Meeting \(index)", daysAgo: Double(index)) }
        let id = try #require(try fixture.personID("Jordan Vale"))
        var rows: [PersonTimelineRow] = []
        var pages = 0
        var more = true
        while more {
            let page = try PersonPanelLogic.timelinePage(databaseURL: fixture.url, personID: id, name: "Jordan Vale",
                                                         others: [], offset: rows.count)
            #expect(page.rows.count == 20)
            rows += page.rows
            more = page.hasMore
            pages += 1
        }
        #expect(pages == 3)
        #expect(rows.map(\.title) == (0..<60).map { "Meeting \($0)" })
    }

    @Test("A tick marks that task done in the notes and leaves a changed line alone")
    func tick() throws {
        let task = try #require(PersonPanelLogic.openTasks(meetingID: 1, notes: taskNotes, name: "Jordan Vale",
                                                           others: []).first)
        let changed = try #require(PersonPanelLogic.ticked(taskNotes, task: task))
        #expect(changed.contains("- [x] Cut one line from the header {owner=Jordan Vale}"))
        #expect(PersonPanelLogic.ticked(changed, task: task) == nil)
        #expect(PersonPanelLogic.ticked("## Action items\n- [ ] Something else", task: task) == nil)
    }
}

// MARK: Panel and page
@Suite("Person panel", .serialized)
struct PersonPanelTests {
    private func person(_ id: String = "a", _ name: String = "Jordan Vale", contacts: Bool = false) -> PersonWithVoice {
        PersonWithVoice(personID: id, displayName: name, sampleCount: 2, lastHeardAt: panelNow, meetingCount: 9,
                        namedByContacts: contacts, email: "jordan.vale@example.com", source: .calendar,
                        recentMeetingCount: 9)
    }

    @Test("A click opens on Card, another row keeps the tab, a second Return closes and an unnamed voice closes")
    func panelState() {
        var panel = PersonPanelState()
        panel.follow(personID: "a")
        #expect(!panel.isOpen)
        panel.open("a")
        #expect(panel.tab == .card)
        panel.tab = .voice
        panel.open("b")
        #expect(panel.personID == "b" && panel.tab == .voice)
        panel.toggle("b")
        #expect(!panel.isOpen)
        panel.toggle("b")
        #expect(panel.personID == "b" && panel.tab == .card)
        panel.follow(personID: nil)
        #expect(!panel.isOpen)
    }

    @Test("The panel covers the page once less than 400 points of list are left beside it")
    func coversNarrowPage() {
        for scale: CGFloat in [1, 1.5, 2] {
            let panel = 300 * scale
            #expect(!PersonPanelState.coversPage(pageWidth: panel + 400 * scale, panelWidth: panel, scale: scale))
            #expect(PersonPanelState.coversPage(pageWidth: panel + 400 * scale - 1, panelWidth: panel, scale: scale))
        }
    }

    @Test("With the panel open the table gives up Email and keeps Voice")
    func openPanelHidesColumns() {
        let factor = TranscriberTheme.zoom.factor
        let layout = PeopleTable.layout(for: [.person(person())], tableWidth: 1_400 * factor, scale: factor,
                                        panelOpen: true)
        #expect(!layout.shows(.email) && layout.shows(.voice))
        #expect(layout.shows(.name) && layout.shows(.contact))
    }

    @Test("A row reads its name, email, source, contact words, meetings, last met and samples")
    func rowWords() {
        let words = PeopleTable.accessibilityLabel(person(), recentTotal: 24, now: panelNow)
        for part in ["Jordan Vale", "jordan.vale@example.com", "Calendar", "9 of 24 meetings in the last 30 days",
                     "9 meetings", "Today", "2 samples"] {
            #expect(words.contains(part), "\(part) in \(words)")
        }
    }

    @Test("Every action a person and the page had is still offered, with Open card in place of the fold")
    @MainActor
    func actionsStay() async throws {
        let support = FileManager.default.temporaryDirectory
            .appendingPathComponent("transcriber-person-actions-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: support) }
        let library = try SampleLibrary.make(support: support, vault: TestCredentialVault.forDirectory(support), empty: true)
        // The view's model reads the library store, so the samples stand there.
        let store = library.store
        func seedMeeting(_ title: String, _ daysAgo: Double, names: [String]) throws -> Int64 {
            let start = panelNow.addingTimeInterval(-daysAgo * 86_400)
            let id = try store.insertMeeting(title: title, calendarEventID: nil, startTime: start,
                                             endTime: start.addingTimeInterval(1_800), rawTranscript: "",
                                             formattedNotes: "", micAudioPath: nil, systemAudioPath: nil,
                                             savedRecordingPath: nil)
            for name in names {
                let known = try store.searchMeetingPeople(query: name).first { $0.displayName == name }?.personID
                try store.attachMeetingParticipant(meetingID: id, participant: MeetingParticipantDraft(
                    participantIdentifier: "manual:\(name)", displayName: name, personID: known))
            }
            return id
        }
        func seedVoice(_ meetingID: Int64, _ label: String, _ name: String) throws {
            try store.insertSpeakerVoiceprints([SpeakerVoiceprint(
                meetingID: meetingID, route: .system, speakerLabel: label, speakerKey: "system:\(label)",
                embedding: [Float](repeating: 0.2, count: SpeakerVoiceprintModel.dimension),
                modelKey: SpeakerVoiceprintModel.currentKey, speechSeconds: 20)])
            let personID = try #require(try store.searchMeetingPeople(query: name).first { $0.displayName == name }?.personID)
            try store.confirmSpeaker(meetingID: meetingID, route: .system, label: label, personID: personID)
        }
        let first = try seedMeeting("Panel sync", 1, names: ["Jordan Vale"])
        let second = try seedMeeting("Panel review", 2, names: ["Jordan Vale", "Sam Ortega"])
        try seedVoice(first, "Speaker 1", "Jordan Vale")
        try seedVoice(second, "Speaker 1", "Jordan Vale")
        try seedVoice(second, "Speaker 2", "Sam Ortega")
        let view = PeopleView(appState: library.controller.appState, controller: library.controller)
        await view.model.reload()
        let chosen = try #require(view.model.people.first { $0.displayName == "Jordan Vale" })
        await view.model.select(personID: chosen.personID)
        let ids = Set(view.itemActions(.person(chosen)).map(\.id))
        for id in ["open-card", "ask-person", "rename", "edit-email", "play", "merge", "play-samples", "meetings",
                   "delete-sample", "forget"] {
            #expect(ids.contains(id), "\(id) in \(ids)")
        }
        #expect(!ids.contains("fold"))
        let voice = UnnamedVoiceRow(id: 3, meetingID: 7, meetingTitle: "Planning", speakerLabel: "Speaker 3",
                                    createdAt: panelNow)
        let voiceIDs = Set(view.itemActions(.voice(voice)).map(\.id))
        #expect(voiceIDs.isSuperset(of: ["name-voice", "play"]), "\(voiceIDs)")
        let screen = Set(view.screenActions().map(\.id))
        #expect(screen.isSuperset(of: ["ask", "review", "settings", "forget-all"]), "\(screen)")
    }

    @Test("Asking about a person opens a new chat limited to their meetings and keeps typed words")
    @MainActor
    func askScope() throws {
        let support = FileManager.default.temporaryDirectory
            .appendingPathComponent("transcriber-person-ask-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: support) }
        let library = try SampleLibrary.make(support: support, vault: TestCredentialVault.forDirectory(support), empty: true)
        let chat = library.controller.meetingChatCoordinator
        chat.composerDraft = "What is open"
        chat.startDraft(limitedTo: [4, 9])
        #expect(chat.scope == MeetingChatScope(selection: .meetings([4, 9])))
        #expect(chat.composerDraft == "What is open")
        #expect(chat.composerFiles.isEmpty)
    }

    @Test("The panel stands complete on its first frame, with no slide or fade")
    @MainActor
    func opensWithoutMotion() async throws {
        _ = NSApplication.shared
        TranscriberMotion.setting.forced = true
        defer { TranscriberMotion.setting.forced = false }
        let model = PanelProbeModel()
        let host = NSHostingView(rootView: PanelProbe(person: person(), model: model).frame(width: 640, height: 480))
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 640, height: 480),
                              styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = host
        defer { window.contentView = nil; window.close() }
        func picture() throws -> Data {
            host.layoutSubtreeIfNeeded()
            let bitmap = try #require(host.bitmapImageRepForCachingDisplay(in: host.bounds))
            host.cacheDisplay(in: host.bounds, to: bitmap)
            return try #require(bitmap.representation(using: .png, properties: [:]))
        }
        let closed = try picture()
        model.isOpen = true
        await Task.yield()
        try await Task.sleep(for: .milliseconds(30))
        let first = try picture()
        try await Task.sleep(for: .milliseconds(500))
        #expect(first != closed)
        #expect(try picture() == first)

        let file = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/people-view.swift")
        let source = try String(contentsOf: file, encoding: .utf8)
        #expect(!source.contains(".transition(") && !source.contains("withAnimation"))
    }
}

// MARK: Probe
@MainActor
@Observable
private final class PanelProbeModel {
    var isOpen = false
}

private struct PanelProbe: View {
    let person: PersonWithVoice
    let model: PanelProbeModel

    var body: some View {
        HStack(spacing: 0) {
            Color.clear
            if model.isOpen {
                PersonPanelView(person: person, data: PersonPanelData(personID: person.personID), failed: false,
                                tab: .constant(.card), samples: [], samplesLoaded: true, playingSampleID: nil,
                                now: panelNow, width: 300, onClose: {}, onEdit: {}, onRetry: {}, onTick: { _ in },
                                onOpenMeeting: { _ in }, onLoadMore: {}, onPlay: { _ in }, onDelete: { _ in },
                                onForget: {})
            }
        }
    }
}
