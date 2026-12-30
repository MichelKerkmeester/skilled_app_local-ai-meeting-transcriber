// ───────────────────────────────────────────────────────────────
// MODULE: Global Search Recents
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The last searches and last opened meetings of global search. Search words are private, so the
// lists stay in this Mac's app settings: never in the config file the command line reads, never
// in a log and never sent. A meeting is kept as its id alone, so its title stays in the library.
// MARK: - 1. IMPORTS
import Foundation
import Observation
import TranscriberCore

// MARK: - 2. STORED VALUE
struct GlobalSearchRecents: Codable, Equatable, Sendable {
    struct Search: Codable, Equatable, Sendable {
        var words: String
        var time: Date
    }

    struct Opened: Codable, Equatable, Sendable {
        var meetingID: Int64
        var time: Date
    }

    var searches: [Search] = []
    var opened: [Opened] = []
}

// MARK: - 3. STORE
struct GlobalSearchRecentsStore {
    static let key = "globalSearch.recents.v1"
    static let searchLimit = 3
    static let openedLimit = 4
    /// A pasted paragraph is kept cut, so the settings never hold a whole document.
    static let wordsLimit = 200

    var defaults: UserDefaults = .standard
    var isPrivate: () -> Bool = { ContentPrivacy.shared.isEnabled }
    var now: () -> Date = { Date() }

    /// What is on disk. A missing or unreadable value is two empty lists.
    var stored: GlobalSearchRecents {
        guard let data = defaults.data(forKey: Self.key),
              let value = try? JSONDecoder().decode(GlobalSearchRecents.self, from: data) else { return .init() }
        return value
    }

    /// What the panel may list. Privacy mode shows nothing and keeps what was there.
    var shown: GlobalSearchRecents { isPrivate() ? .init() : stored }

    func recordSearch(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !isPrivate(), !trimmed.isEmpty else { return }
        let words = String(trimmed.prefix(Self.wordsLimit))
        var value = stored
        value.searches.removeAll { $0.words.caseInsensitiveCompare(words) == .orderedSame }
        value.searches.insert(.init(words: words, time: now()), at: 0)
        value.searches = Array(value.searches.prefix(Self.searchLimit))
        write(value)
    }

    func recordMeeting(_ id: Int64) {
        guard !isPrivate() else { return }
        var value = stored
        value.opened.removeAll { $0.meetingID == id }
        value.opened.insert(.init(meetingID: id, time: now()), at: 0)
        value.opened = Array(value.opened.prefix(Self.openedLimit))
        write(value)
    }

    func removeSearch(_ words: String) {
        var value = stored
        value.searches.removeAll { $0.words == words }
        write(value)
    }

    func removeMeeting(_ id: Int64) {
        var value = stored
        value.opened.removeAll { $0.meetingID == id }
        write(value)
    }

    func clearSearches() {
        var value = stored
        value.searches = []
        write(value)
    }

    func clearOpened() {
        var value = stored
        value.opened = []
        write(value)
    }

    func clearAll() { write(.init()) }

    private func write(_ value: GlobalSearchRecents) {
        guard value != stored else { return }
        if value == .init() {
            defaults.removeObject(forKey: Self.key)
        } else if let data = try? JSONEncoder().encode(value) {
            defaults.set(data, forKey: Self.key)
        }
    }
}

// MARK: - 4. PANEL STATE
/// One row of the lists under the empty field.
enum GlobalSearchRecentID: Hashable {
    case search(String)
    case meeting(Int64)

    var itemID: String {
        switch self {
        case .search(let words): return "recent-search:" + words
        case .meeting(let id): return "recent-meeting:\(id)"
        }
    }
}

/// The lists as the panel draws and walks them while the field is empty.
@MainActor @Observable
final class GlobalSearchRecentsPresentation {
    private(set) var searches: [GlobalSearchRecents.Search] = []
    private(set) var meetings: [RecentMeetingRow] = []
    /// How many meeting rows the stored list holds before their titles arrive. The counts
    /// stand in the settings without a query, so the panel reserves the rows and takes
    /// its height once.
    private(set) var reservedMeetingCount = 0
    var selection: GlobalSearchRecentID?
    private var generation = 0

    var ids: [GlobalSearchRecentID] {
        searches.map { .search($0.words) } + meetings.map { .meeting($0.id) }
    }
    var isEmpty: Bool { searches.isEmpty && meetings.isEmpty && reservedMeetingCount == 0 }
    /// The meeting rows the panel holds room for, reserved or arrived.
    var meetingRowCount: Int { max(meetings.count, reservedMeetingCount) }

    /// Takes the stored counts without reading any meeting. Returns the meeting ids whose
    /// titles a read then resolves. Searches stand at once.
    @discardableResult
    func reserve(_ store: GlobalSearchRecentsStore) -> [Int64] {
        let value = store.shown
        searches = value.searches
        let wanted = value.opened.map(\.meetingID)
        reservedMeetingCount = wanted.count
        meetings = meetings.filter { wanted.contains($0.id) }
        keepSelection()
        return wanted
    }

    /// Reads the lists. The searches and the reserved rows stand at once and the meetings
    /// fill their rows once their present titles have arrived. A failed read lists no
    /// meeting and changes nothing that is stored.
    func load(_ store: GlobalSearchRecentsStore,
              resolve: @Sendable ([Int64]) async throws -> [RecentMeetingRow]) async {
        generation += 1
        let current = generation
        let wanted = reserve(store)
        let rows = wanted.isEmpty ? [] : (try? await resolve(wanted)) ?? []
        guard current == generation, !Task.isCancelled else { return }
        meetings = rows
        reservedMeetingCount = rows.count
        keepSelection()
    }

    func move(_ delta: Int) {
        let ids = ids
        guard !ids.isEmpty else { return }
        let current = selection.flatMap(ids.firstIndex) ?? 0
        selection = ids[max(0, min(ids.count - 1, current + delta))]
        switch selection {
        case .search(let words): TranscriberToastSpeech.say(words)
        case .meeting(let id): meetings.first { $0.id == id }.map { TranscriberToastSpeech.say($0.title) }
        case nil: break
        }
    }

    private func keepSelection() {
        let ids = ids
        if selection.map(ids.contains) != true { selection = ids.first }
    }
}
