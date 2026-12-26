// ───────────────────────────────────────────────────────────────
// MODULE: Global Search Recents Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
@testable import TranscriberCore
@testable import TranscriberApp

/// A store with settings of its own, gone with the test.
private final class RecentsFixture {
    let name = "global-search-recents-\(UUID().uuidString)"
    let defaults: UserDefaults
    var store: GlobalSearchRecentsStore
    private var clock = 1_000_000.0

    init(private isPrivate: Bool = false) {
        defaults = UserDefaults(suiteName: name)!
        store = GlobalSearchRecentsStore(defaults: defaults, isPrivate: { isPrivate })
        store.now = { [unowned self] in
            clock += 1
            return Date(timeIntervalSince1970: clock)
        }
    }

    deinit { defaults.removePersistentDomain(forName: name) }
}

private func makeStore() throws -> DictationStore {
    let url = FileManager.default.temporaryDirectory
        .appendingPathComponent("transcriber-recents-test-\(UUID().uuidString).db")
    let store = DictationStore(databaseURL: url)
    try store.migrateIfNeeded()
    return store
}

private func addMeeting(_ store: DictationStore, _ title: String) throws -> Int64 {
    let now = Date(timeIntervalSince1970: 1_760_000_000)
    return try store.insertMeeting(title: title, calendarEventID: nil, startTime: now,
                                   endTime: now.addingTimeInterval(60), rawTranscript: "", formattedNotes: "",
                                   micAudioPath: nil, systemAudioPath: nil)
}

@MainActor
private func makeController(store: DictationStore) -> TranscriberController {
    TranscriberController(
        runtime: RuntimePaths(repoRoot: FileManager.default.temporaryDirectory, menuIcon: nil, appIcon: nil, bundlePath: nil),
        dictationStore: store,
        configStore: makeTestConfigStore())
}

@Suite("Global search recents")
struct GlobalSearchRecentsTests {
    @Test("Three searches and four meetings are kept, newest first")
    func limits() {
        let fixture = RecentsFixture()
        for words in ["one", "two", "three", "four"] { fixture.store.recordSearch(words) }
        for id in Int64(1)...5 { fixture.store.recordMeeting(id) }
        #expect(fixture.store.shown.searches.map(\.words) == ["four", "three", "two"])
        #expect(fixture.store.shown.opened.map(\.meetingID) == [5, 4, 3, 2])
    }

    @Test("The same entry moves to the top and is not listed twice")
    func repeats() {
        let fixture = RecentsFixture()
        fixture.store.recordSearch("Quillet")
        fixture.store.recordSearch("export path")
        fixture.store.recordSearch("  quillet \n")
        fixture.store.recordMeeting(7)
        fixture.store.recordMeeting(8)
        fixture.store.recordMeeting(7)
        #expect(fixture.store.shown.searches.map(\.words) == ["quillet", "export path"])
        #expect(fixture.store.shown.opened.map(\.meetingID) == [7, 8])
    }

    @Test("Blank words are not kept and long ones are cut to 200")
    func words() {
        let fixture = RecentsFixture()
        fixture.store.recordSearch("   ")
        #expect(fixture.store.stored.searches.isEmpty)
        fixture.store.recordSearch(String(repeating: "a", count: 500))
        #expect(fixture.store.stored.searches.first?.words.count == 200)
    }

    /// Guards a title or any other text of a meeting that reaches the settings.
    @Test("The stored value holds words, ids and times alone")
    func storedShape() throws {
        let fixture = RecentsFixture()
        fixture.store.recordSearch("Quillet")
        fixture.store.recordMeeting(7)
        let data = try #require(fixture.defaults.data(forKey: "globalSearch.recents.v1"))
        let value = try #require(try JSONSerialization.jsonObject(with: data) as? [String: [[String: Any]]])
        #expect(Set(value.keys) == ["searches", "opened"])
        #expect(value["searches"]?.first.map { Set($0.keys) } == ["words", "time"])
        #expect(value["opened"]?.first.map { Set($0.keys) } == ["meetingID", "time"])
    }

    /// Guards a second place that writes the key, or a line that logs the words.
    @Test("Only the store names the key, and it logs nothing")
    func oneWriter() throws {
        let sources = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("sources")
        var naming: [String] = []
        let files = try #require(FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil))
        for case let file as URL in files where file.pathExtension == "swift" {
            if try String(contentsOf: file, encoding: .utf8).contains("globalSearch.recents") {
                naming.append(file.lastPathComponent)
            }
        }
        #expect(naming == ["global-search-recents.swift"])
        let store = try String(contentsOf: sources.appendingPathComponent("native-app/global-search-recents.swift"), encoding: .utf8)
        for writer in ["print(", "NSLog", "os_log", "Logger", "stderr", "URLSession"] {
            #expect(!store.contains(writer), "\(writer)")
        }
    }

    @Test("A missing or broken value is two empty lists")
    func brokenValue() {
        let fixture = RecentsFixture()
        #expect(fixture.store.stored == .init())
        fixture.defaults.set(Data("not json".utf8), forKey: GlobalSearchRecentsStore.key)
        #expect(fixture.store.shown == .init())
        fixture.store.recordMeeting(1)
        #expect(fixture.store.shown.opened.map(\.meetingID) == [1])
    }

    @Test("Privacy mode records nothing and shows nothing, and the lists come back without it")
    func privacyMode() {
        let fixture = RecentsFixture()
        fixture.store.recordSearch("before")
        var hidden = fixture.store
        hidden.isPrivate = { true }
        hidden.recordSearch("secret")
        hidden.recordMeeting(3)
        #expect(hidden.shown == .init())
        #expect(fixture.store.shown.searches.map(\.words) == ["before"])
        #expect(fixture.store.shown.opened.isEmpty)
    }

    @Test("One entry, one list and both lists can be cleared, and stay cleared")
    func clearing() {
        let fixture = RecentsFixture()
        fixture.store.recordSearch("one")
        fixture.store.recordSearch("two")
        fixture.store.recordMeeting(1)
        fixture.store.recordMeeting(2)
        fixture.store.removeSearch("two")
        fixture.store.removeMeeting(1)
        #expect(fixture.store.shown.searches.map(\.words) == ["one"])
        #expect(fixture.store.shown.opened.map(\.meetingID) == [2])
        fixture.store.clearSearches()
        #expect(fixture.store.shown.searches.isEmpty && !fixture.store.shown.opened.isEmpty)
        fixture.store.recordSearch("three")
        fixture.store.clearOpened()
        #expect(!fixture.store.shown.searches.isEmpty && fixture.store.shown.opened.isEmpty)
        fixture.store.clearAll()
        let again = GlobalSearchRecentsStore(defaults: fixture.defaults, isPrivate: { false })
        #expect(again.stored == .init())
        #expect(fixture.defaults.object(forKey: GlobalSearchRecentsStore.key) == nil)
    }

    @Test("The panel lists searches then meetings, chooses the first and walks them to both ends")
    @MainActor func presentation() async {
        let fixture = RecentsFixture()
        fixture.store.recordMeeting(1)
        fixture.store.recordMeeting(2)
        fixture.store.recordSearch("Quillet")
        let model = GlobalSearchRecentsPresentation()
        await model.load(fixture.store) { ids in
            ids.map { RecentMeetingRow(id: $0, title: "Meeting \($0)", startTime: "", durationSeconds: 60, folderName: nil) }
        }
        #expect(model.ids == [.search("Quillet"), .meeting(2), .meeting(1)])
        #expect(model.selection == .search("Quillet"))
        model.move(1)
        model.move(5)
        #expect(model.selection == .meeting(1))
        model.move(-9)
        #expect(model.selection == .search("Quillet"))
    }

    /// Guards a panel that first stood at the kinds alone, then grew for the searches and
    /// again for the meetings. The stored counts stand without a query, so the rows are
    /// reserved before any title arrives and the height is taken once.
    @Test("The panel reserves the stored meeting rows before their titles arrive")
    @MainActor func reservesRowsBeforeTitles() async throws {
        final class Gate: @unchecked Sendable {
            var continuation: CheckedContinuation<[RecentMeetingRow], Never>?
        }
        let gate = Gate()
        let fixture = RecentsFixture()
        fixture.store.recordMeeting(2)
        fixture.store.recordMeeting(1)
        let model = GlobalSearchRecentsPresentation()
        let load = Task { await model.load(fixture.store) { _ in
            await withCheckedContinuation { gate.continuation = $0 }
        } }
        for _ in 0..<100 where gate.continuation == nil {
            try await Task.sleep(for: .milliseconds(10))
        }
        let opened = try #require(gate.continuation)
        #expect(model.meetings.isEmpty)
        #expect(!model.isEmpty)
        #expect(model.reservedMeetingCount == 2)
        #expect(model.meetingRowCount == 2)
        let reservedHeight = GlobalSearchPanelLayout.recentHeight(searches: 0, meetings: model.meetingRowCount, startBlock: 128)
        opened.resume(returning: [
            RecentMeetingRow(id: 1, title: "One", startTime: "", durationSeconds: 60, folderName: nil),
            RecentMeetingRow(id: 2, title: "Two", startTime: "", durationSeconds: 60, folderName: nil),
        ])
        await load.value
        #expect(model.meetings.count == 2)
        #expect(model.meetingRowCount == 2)
        #expect(GlobalSearchPanelLayout.recentHeight(searches: 0, meetings: model.meetings.count, startBlock: 128) == reservedHeight)
    }

    /// Guards lists that stayed on screen after privacy mode came on while the panel stood
    /// open. The panel reads them again when the mode changes, and this read shows nothing.
    @Test("Turning privacy mode on and reading again empties the lists, and turning it off brings them back")
    @MainActor func privacyReload() async throws {
        final class PrivacyBox: @unchecked Sendable { var enabled = false }
        let box = PrivacyBox()
        let name = "global-search-recents-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defer { defaults.removePersistentDomain(forName: name) }
        var store = GlobalSearchRecentsStore(defaults: defaults, isPrivate: { box.enabled })
        store.recordSearch("Quillet")
        store.recordMeeting(7)
        let model = GlobalSearchRecentsPresentation()
        await model.load(store) { ids in
            ids.map { RecentMeetingRow(id: $0, title: "Meeting \($0)", startTime: "", durationSeconds: 60, folderName: nil) }
        }
        #expect(model.searches.map(\.words) == ["Quillet"] && model.meetings.count == 1)
        box.enabled = true
        await model.load(store) { _ in [] }
        #expect(model.searches.isEmpty && model.meetings.isEmpty && model.reservedMeetingCount == 0 && model.isEmpty)
        box.enabled = false
        await model.load(store) { ids in
            ids.map { RecentMeetingRow(id: $0, title: "Meeting \($0)", startTime: "", durationSeconds: 60, folderName: nil) }
        }
        #expect(model.searches.map(\.words) == ["Quillet"] && model.meetings.count == 1)
        // The panel names the mode in the read that loads the lists, so a change reads again.
        let panel = try String(contentsOf: URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/global-search-panel.swift"), encoding: .utf8)
        #expect(panel.contains("privateMode: appState.privateMode"))
        #expect(panel.contains("let privateMode: Bool"))
    }

    /// Guards a row for a meeting that is gone.
    @Test("A meeting the library no longer has is left out, and a failed read lists none")
    @MainActor func goneMeetings() async {
        struct Failure: Error {}
        let fixture = RecentsFixture()
        fixture.store.recordMeeting(1)
        fixture.store.recordMeeting(2)
        let model = GlobalSearchRecentsPresentation()
        await model.load(fixture.store) { _ in
            [RecentMeetingRow(id: 1, title: "Kept", startTime: "", durationSeconds: 0, folderName: nil)]
        }
        #expect(model.ids == [.meeting(1)] && model.selection == .meeting(1))
        await model.load(fixture.store) { _ in throw Failure() }
        #expect(fixture.store.stored.opened.count == 2)
    }

    @Test("Titles are read by id in one query, renamed, filed and without deleted meetings")
    func titlesByID() throws {
        let store = try makeStore()
        let first = try addMeeting(store, "Halvik launch standup")
        let second = try addMeeting(store, "Quillet design review")
        let folder = try store.createFolder(name: "Product")
        try store.moveMeeting(id: second, toFolder: folder)
        try store.updateMeetingTitle(id: second, title: "Quillet second review")
        let rows = try store.recentMeetingRows(ids: [second, 999, first])
        #expect(rows.map(\.id) == [second, first])
        #expect(rows.map(\.title) == ["Quillet second review", "Halvik launch standup"])
        #expect(rows.map(\.folderName) == ["Product", nil])
        try store.deleteMeeting(id: second)
        #expect(try store.recentMeetingRows(ids: [second, first]).map(\.id) == [first])
        #expect(try store.recentMeetingRows(ids: []).isEmpty)
        // Retention purges the tombstone a sync deletion leaves. The read drops the
        // meeting either way, soft deleted or gone whole.
        let purged = try store.purgeSoftDeletedTextRecords(olderThan: 0, now: Date().addingTimeInterval(3_600))
        #expect(purged.meetings == 1)
        #expect(try store.recentMeetingRows(ids: [second, first]).map(\.id) == [first])
    }

    @Test("Every way to a meeting page is recorded, and deleting or clearing removes it")
    @MainActor func controllerRecords() throws {
        let fixture = RecentsFixture()
        let store = try makeStore()
        let first = try addMeeting(store, "Halvik launch standup")
        let second = try addMeeting(store, "Quillet design review")
        let controller = makeController(store: store)
        controller.globalSearchRecents = fixture.store
        controller.showMeetingDocument(id: first)
        controller.appState.meetingsNavigationState = .document(second)
        controller.showMeetingDocument(id: first)
        #expect(fixture.store.stored.opened.map(\.meetingID) == [first, second])
        fixture.store.recordSearch("Quillet")
        controller.deleteMeeting(id: first)
        #expect(fixture.store.stored.opened.map(\.meetingID) == [second])
        controller.clearMeetingHistory()
        #expect(fixture.store.stored == .init())
    }

    /// Guards a discarded draft that stayed in Last opened. Every discard path settles
    /// through the one draft delete, as a deleted meeting leaves the list.
    @Test("A discarded meeting draft leaves Last opened")
    @MainActor func discardedDraftLeavesList() async throws {
        let fixture = RecentsFixture()
        let store = try makeStore()
        let draft = try addMeeting(store, "Draft standup")
        let kept = try addMeeting(store, "Kept standup")
        let controller = makeController(store: store)
        controller.globalSearchRecents = fixture.store
        fixture.store.recordMeeting(kept)
        fixture.store.recordMeeting(draft)
        // The screen recording store loads off the main thread. Once it has, the draft
        // holds no media and the stop failure settles it through the draft delete.
        await controller.meetingScreenRecording.refreshCatalog()
        controller.resolveLiveMeetingAfterStopFailure(id: draft)
        #expect(fixture.store.stored.opened.map(\.meetingID) == [kept])
        #expect(try store.recentMeetingRows(ids: [draft, kept]).map(\.id) == [kept])
    }

    @Test("Clearing dictation history empties both lists")
    @MainActor func clearingDictations() async throws {
        let fixture = RecentsFixture()
        let controller = makeController(store: try makeStore())
        controller.globalSearchRecents = fixture.store
        fixture.store.recordSearch("Quillet")
        fixture.store.recordMeeting(4)
        await controller.clearDictationHistory()?.value
        #expect(fixture.store.stored == .init())
    }
}
