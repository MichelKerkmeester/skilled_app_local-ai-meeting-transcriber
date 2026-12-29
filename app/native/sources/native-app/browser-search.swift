// ───────────────────────────────────────────────────────────────
// MODULE: Browser Search
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The search model of the Folders page. The tree index is built once per library, summaries,
// sort and regional formatting revision; each query projects rows and scoped match ids from it
// without grouping, sorting or rebuilding the tree again.
import Foundation
import Observation
import SwiftUI
import TranscriberCore

// MARK: - 1. PROJECTION
/// The rows and scoped match ids one query produces from an immutable tree index.
struct FoldersProjection: Equatable {
    var rows: [FoldersTree.Row] = []
    var matchIDs: [String] = []
    var trimmedQuery = ""
    var chosen: FoldersTree.Row? = nil
    var selection: FoldersTree.Row? = nil
    var meetingOrder: [Int64] = []
}

/// The row selection the page's bar, preview, week strip and panel follow. Kept apart from the
/// result rows, so a query whose selection stays the same wakes none of them.
struct BrowserSelection: Equatable {
    var chosen: FoldersTree.Row? = nil
    var selection: FoldersTree.Row? = nil
    var meetingOrder: [Int64] = []

    static let empty = BrowserSelection()
}

/// The immediate result of a query: visible rows and the scoped ids whose match counts decorate
/// them.
struct BrowserResult: Equatable {
    var rows: [FoldersTree.Row] = []
    var matchIDs: [String] = []
    var requestKey = ""
    var trimmedQuery = ""

    static let empty = BrowserResult()
}

// MARK: - 2. TREE INDEX
/// The immutable structure of the filtered Folders list: ordered children, ordered direct
/// meetings, ancestor links and summaries. A query walks it without rebuilding dictionaries or
/// sorting unchanged children.
struct FoldersTreeIndex {
    enum RootEntry: Equatable {
        case unfiled
        case folder(MeetingFolder)
    }

    let revision: Int
    let folders: [MeetingFolder]
    let summaries: [FolderSummary]
    let meetings: [FolderMeetingRow]
    let sort: FolderSort?
    let known: Set<Int64>
    let summariesByID: [Int64?: FolderSummary]
    /// Every meeting as one folder over the others, nil where the page shows none.
    let library: FolderSummary?
    let newestFirst: [FolderMeetingRow]
    let children: [Int64?: [MeetingFolder]]
    let direct: [Int64?: [FolderMeetingRow]]
    let newestDirect: [Int64?: [FolderMeetingRow]]
    let topFolders: [MeetingFolder]
    let rootOrder: [RootEntry]
    let parents: [Int64: Int64?]
    let ancestors: [Int64: [Int64]]
    let subtreeIDs: [Int64?: Set<Int64?>]
    let localeIdentifier: String
    let calendarIdentifier: Calendar.Identifier
    let firstWeekday: Int
    let timeZoneIdentifier: String
    let formattingRevision: Int

    init(folders: [MeetingFolder], summaries: [FolderSummary], library: FolderSummary? = nil,
         meetings: [FolderMeetingRow], sort: FolderSort?, revision: Int, localeIdentifier: String = "",
         calendarIdentifier: Calendar.Identifier = .gregorian, firstWeekday: Int = 2,
         timeZoneIdentifier: String = "", formattingRevision: Int = 0) {
        self.revision = revision
        self.folders = folders
        self.summaries = summaries
        self.meetings = meetings
        self.sort = sort
        self.localeIdentifier = localeIdentifier
        self.calendarIdentifier = calendarIdentifier
        self.firstWeekday = firstWeekday
        self.timeZoneIdentifier = timeZoneIdentifier
        self.formattingRevision = formattingRevision

        let known = Set(folders.map(\.id))
        self.known = known
        let byID = Dictionary(summaries.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        summariesByID = byID
        // Without a folder every meeting stands in one list already.
        let shownLibrary = folders.isEmpty || meetings.isEmpty ? nil : library
        self.library = shownLibrary
        newestFirst = shownLibrary == nil ? [] : FolderBrowserLogic.sortedMeetings(meetings, by: .default)

        func ordered(_ list: [MeetingFolder]) -> [MeetingFolder] {
            guard let sort else { return list }
            let sorted = FolderBrowserLogic.sorted(list.compactMap { byID[$0.id] }, by: sort)
            let folderByID = Dictionary(list.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            return sorted.compactMap { $0.id.flatMap { folderByID[$0] } }
        }

        var childrenRaw: [Int64?: [MeetingFolder]] = [:]
        for folder in folders {
            let key = folder.parentID.flatMap { known.contains($0) ? $0 : nil }
            childrenRaw[key, default: []].append(folder)
        }
        var orderedChildren: [Int64?: [MeetingFolder]] = [:]
        for (key, list) in childrenRaw { orderedChildren[key] = ordered(list) }
        children = orderedChildren
        let orderedTop = orderedChildren[nil] ?? []
        topFolders = orderedTop

        var directRaw: [Int64?: [FolderMeetingRow]] = [:]
        for meeting in meetings {
            let key = meeting.folderID.flatMap { known.contains($0) ? $0 : nil }
            directRaw[key, default: []].append(meeting)
        }
        let meetingSort = sort?.key == .lastMeeting || sort?.key == .recordedTime
            ? (sort ?? .default) : .default
        func inOrder(_ list: [FolderMeetingRow]) -> [FolderMeetingRow] {
            FolderBrowserLogic.sortedMeetings(list, by: meetingSort)
        }
        var orderedDirect: [Int64?: [FolderMeetingRow]] = [:]
        var newest: [Int64?: [FolderMeetingRow]] = [:]
        for (key, list) in directRaw {
            orderedDirect[key] = inOrder(list)
            if list.count > FoldersTree.newestShown {
                let recent = Array(FolderBrowserLogic.sortedMeetings(list, by: .default)
                    .prefix(FoldersTree.newestShown))
                newest[key] = inOrder(recent)
            }
        }
        direct = orderedDirect
        newestDirect = newest

        if sort?.key == .name {
            let ascending = sort?.ascending ?? true
            var items: [(name: String, entry: RootEntry)] = [("Unfiled", .unfiled)]
            items += orderedTop.map { ($0.name, .folder($0)) }
            items.sort {
                ascending
                    ? $0.name.localizedStandardCompare($1.name) == .orderedAscending
                    : $0.name.localizedStandardCompare($1.name) == .orderedDescending
            }
            rootOrder = items.map(\.entry)
        } else {
            rootOrder = [.unfiled] + orderedTop.map(RootEntry.folder)
        }

        var parentByID: [Int64: Int64?] = [:]
        for folder in folders {
            parentByID[folder.id] = folder.parentID.flatMap { known.contains($0) ? $0 : nil }
        }
        parents = parentByID
        var chains: [Int64: [Int64]] = [:]
        for folder in folders {
            var chain: [Int64] = []
            var current: Int64? = folder.id
            var seen: Set<Int64> = []
            while let id = current, seen.insert(id).inserted {
                chain.insert(id, at: 0)
                current = parentByID[id] ?? nil
            }
            chains[folder.id] = chain
        }
        ancestors = chains

        var subtrees: [Int64?: Set<Int64?>] = [:]
        subtrees[nil] = [nil]
        for folder in folders {
            var ids: Set<Int64?> = [folder.id]
            var frontier = [folder.id]
            while let parent = frontier.popLast() {
                for child in folders where child.parentID == parent {
                    if ids.insert(child.id).inserted { frontier.append(child.id) }
                }
            }
            subtrees[folder.id] = ids
        }
        subtreeIDs = subtrees
    }

    /// The rows and scoped match ids of one query. A title is compared once per projection, and
    /// the same hits expand the tree and fill the scoped ids in the original library order.
    func project(query: String, state: FoldersPageState, scope: FoldersScope) -> FoldersProjection {
        let words = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let rows: [FoldersTree.Row]
        var hits: Set<Int64> = []
        if !words.isEmpty {
            for meeting in meetings where
                meeting.title.range(of: words, options: [.caseInsensitive, .diacriticInsensitive]) != nil {
                hits.insert(meeting.id)
            }
        }
        if words.isEmpty {
            rows = emptyRows(state: state, scope: scope)
        } else {
            rows = queryRows(words: words, hits: hits, scope: scope)
        }
        let matchIDs = words.isEmpty ? [] : scopedMatchIDs(hits: hits, scope: scope)
        var chosen = state.chosen.flatMap { item in rows.first { $0.item == item } }
        if chosen == nil, !query.trimmingCharacters(in: .whitespaces).isEmpty {
            chosen = rows.first { $0.meeting != nil } ?? rows.first
        }
        let selection = chosen ?? rows.first
        return FoldersProjection(
            rows: rows, matchIDs: matchIDs, trimmedQuery: words, chosen: chosen,
            selection: selection,
            meetingOrder: FoldersTree.meetingOrder(rows, from: selection?.item))
    }

    private func emptyRows(state: FoldersPageState, scope: FoldersScope) -> [FoldersTree.Row] {
        func level(_ key: Int64?, item: FoldersTree.Item, depth: Int,
                   parent: FoldersTree.Item?) -> [FoldersTree.Row] {
            guard state.open.contains(key) else {
                return [FoldersTree.Row(item: item, depth: depth, parent: parent,
                                        folder: summariesByID[key])]
            }
            var rows = [FoldersTree.Row(item: item, depth: depth, parent: parent,
                                        folder: summariesByID[key], isOpen: true)]
            if key != nil {
                for folder in children[key] ?? [] {
                    rows += level(folder.id, item: .folder(folder.id), depth: depth + 1, parent: item)
                }
            }
            let all = direct[key] ?? []
            var hidden = 0
            var shown = all
            if !state.showsAll.contains(key), all.count > FoldersTree.newestShown {
                hidden = all.count - FoldersTree.newestShown
                shown = newestDirect[key] ?? []
            }
            rows += shown.map {
                FoldersTree.Row(item: .meeting($0.id), depth: depth + 1, parent: item, meeting: $0)
            }
            if hidden > 0 {
                rows.append(FoldersTree.Row(item: .older(key), depth: depth + 1, parent: item,
                                            hiddenCount: hidden))
            }
            return rows
        }
        /// Meetings stands over every folder and keeps the newest first under every sort.
        func libraryRows() -> [FoldersTree.Row] {
            guard let library else { return [] }
            let key = FoldersTree.libraryKey
            let isOpen = state.open.contains(key)
            var rows = [FoldersTree.Row(item: .library, depth: 0, parent: nil, folder: library, isOpen: isOpen)]
            guard isOpen else { return rows }
            let shown = state.showsAll.contains(key)
                ? newestFirst[...] : newestFirst.prefix(FoldersTree.libraryShown)
            rows += shown.map {
                FoldersTree.Row(item: .recent($0.id), depth: 1, parent: .library, meeting: $0)
            }
            if shown.count < newestFirst.count {
                rows.append(FoldersTree.Row(item: .older(key), depth: 1, parent: .library,
                                            hiddenCount: newestFirst.count - shown.count))
            }
            return rows
        }
        func directRows(_ key: Int64?, parent: FoldersTree.Item) -> [FoldersTree.Row] {
            let all = direct[key] ?? []
            var hidden = 0
            var shown = all
            if !state.showsAll.contains(key), all.count > FoldersTree.newestShown {
                hidden = all.count - FoldersTree.newestShown
                shown = newestDirect[key] ?? []
            }
            var rows = shown.map {
                FoldersTree.Row(item: .meeting($0.id), depth: 0, parent: parent, meeting: $0)
            }
            if hidden > 0 {
                rows.append(FoldersTree.Row(item: .older(key), depth: 0, parent: parent,
                                            hiddenCount: hidden))
            }
            return rows
        }
        switch scope {
        case .all:
            var rows = libraryRows()
            for entry in rootOrder {
                switch entry {
                case .unfiled:
                    rows += level(nil, item: .unfiled, depth: 0, parent: nil)
                case .folder(let folder):
                    rows += level(folder.id, item: .folder(folder.id), depth: 0, parent: nil)
                }
            }
            return rows
        case .unfiled:
            return directRows(nil, parent: .unfiled)
        case .folder(let id):
            guard known.contains(id) else { return [] }
            var rows: [FoldersTree.Row] = []
            for folder in children[id] ?? [] {
                rows += level(folder.id, item: .folder(folder.id), depth: 0, parent: .folder(id))
            }
            rows += directRows(id, parent: .folder(id))
            return rows
        }
    }

    private func queryRows(words: String, hits: Set<Int64>, scope: FoldersScope) -> [FoldersTree.Row] {
        var nameHits: Set<Int64> = []
        for folder in folders where
            folder.name.range(of: words, options: [.caseInsensitive, .diacriticInsensitive]) != nil {
            nameHits.insert(folder.id)
        }
        let unfiledNameMatches = "Unfiled".range(
            of: words, options: [.caseInsensitive, .diacriticInsensitive]) != nil

        func nameMatches(_ key: Int64?) -> Bool {
            guard let key else { return unfiledNameMatches }
            return nameHits.contains(key)
        }
        func level(_ key: Int64?, item: FoldersTree.Item, depth: Int,
                   parent: FoldersTree.Item?) -> [FoldersTree.Row] {
            var under: [FoldersTree.Row] = []
            if key != nil {
                for folder in children[key] ?? [] {
                    under += level(folder.id, item: .folder(folder.id), depth: depth + 1, parent: item)
                }
            }
            if let held = direct[key] {
                for meeting in held where hits.contains(meeting.id) {
                    under.append(FoldersTree.Row(item: .meeting(meeting.id), depth: depth + 1,
                                                 parent: item, meeting: meeting))
                }
            }
            guard !under.isEmpty || nameMatches(key) else { return [] }
            var row = FoldersTree.Row(item: item, depth: depth, parent: parent,
                                      folder: summariesByID[key], isOpen: !under.isEmpty)
            row.found = FoldersTree.Found(under.compactMap(\.meeting))
            return [row] + under
        }
        func directRows(_ key: Int64?, parent: FoldersTree.Item) -> [FoldersTree.Row] {
            (direct[key] ?? []).filter { hits.contains($0.id) }.map {
                FoldersTree.Row(item: .meeting($0.id), depth: 0, parent: parent, meeting: $0)
            }
        }
        switch scope {
        case .all:
            var rows: [FoldersTree.Row] = []
            for entry in rootOrder {
                switch entry {
                case .unfiled:
                    rows += level(nil, item: .unfiled, depth: 0, parent: nil)
                case .folder(let folder):
                    rows += level(folder.id, item: .folder(folder.id), depth: 0, parent: nil)
                }
            }
            return rows
        case .unfiled:
            return directRows(nil, parent: .unfiled)
        case .folder(let id):
            guard known.contains(id) else { return [] }
            var rows: [FoldersTree.Row] = []
            for folder in children[id] ?? [] {
                rows += level(folder.id, item: .folder(folder.id), depth: 0, parent: .folder(id))
            }
            rows += directRows(id, parent: .folder(id))
            return rows
        }
    }

    private func scopedMatchIDs(hits: Set<Int64>, scope: FoldersScope) -> [String] {
        let inside: Set<Int64?>?
        switch scope {
        case .all:
            inside = nil
        case .unfiled:
            inside = subtreeIDs[nil]
        case .folder(let id):
            inside = subtreeIDs[id] ?? [id]
        }
        var ids: [String] = []
        for meeting in meetings where hits.contains(meeting.id) {
            if let inside {
                let key = meeting.folderID.flatMap { known.contains($0) ? $0 : nil }
                guard inside.contains(key) else { continue }
            }
            ids.append("meeting:\(meeting.id)")
            if ids.count == GlobalSearchIndex.maximumSummaryCount { break }
        }
        return ids
    }
}

// MARK: - 3. SEARCH MODEL
/// The search state of the Folders page. It lives with the browser owner across document visits,
/// so a person who returns finds their words and their results as they left them.
struct BrowserSearchInput {
    let index: FoldersTreeIndex
    let state: FoldersPageState
    let filterKey: String
}

extension BrowserSearchInput: Equatable {
    static func == (lhs: BrowserSearchInput, rhs: BrowserSearchInput) -> Bool {
        lhs.index.revision == rhs.index.revision
            && lhs.state == rhs.state
            && lhs.filterKey == rhs.filterKey
    }
}

typealias BrowserDecorator = @MainActor (String, [String]) async throws -> [String: GlobalSearchMatchSummary]

@MainActor
@Observable
final class BrowserSearch {
    /// An observer for the hidden speed walk: told the search state and whether the decoration
    /// read for this query has landed.
    static var observer: (@MainActor (String, String, Int, [String], Int, Bool) -> Void)?

    var query = "" {
        didSet {
            guard query != oldValue else { return }
            queryMirror = query
            projectQuery()
        }
    }
    private(set) var result: BrowserResult = .empty
    private(set) var selectionState: BrowserSelection = .empty
    private(set) var matchCounts: [Int64: Int] = [:]
    private(set) var generation = 0
    @ObservationIgnored private var queryMirror = ""
    @ObservationIgnored private var selectionMirror = BrowserSelection.empty
    @ObservationIgnored private var matchCountsMirror: [Int64: Int] = [:]
    @ObservationIgnored private var requestKeyMirror = ""
    @ObservationIgnored private var input: BrowserSearchInput?
    @ObservationIgnored private var decorate: BrowserDecorator?
    @ObservationIgnored private var decorationTask: Task<Void, Never>?

    nonisolated init() {}

    init(input: BrowserSearchInput, decorate: BrowserDecorator? = nil) {
        self.input = input
        self.decorate = decorate
        projectQuery()
    }

    /// Hands the current tree index and page state to the search. An unchanged input keeps the
    /// projected result, so width steps and unrelated draws do no search work.
    func update(input newInput: BrowserSearchInput, decorate newDecorate: BrowserDecorator? = nil) {
        if let newDecorate { decorate = newDecorate }
        if let input, input == newInput { return }
        input = newInput
        projectQuery()
    }

    private func projectQuery() {
        guard let input else { return }
        PerformanceCounters.count(.foldersSearchProjections)
        let projection = input.index.project(
            query: queryMirror, state: input.state, scope: input.state.scope)
        let trimmed = queryMirror.trimmingCharacters(in: .whitespacesAndNewlines)
        let requestKey = ([trimmed, input.filterKey, String(input.index.revision)]
            + projection.matchIDs).joined(separator: "|")
        requestKeyMirror = requestKey
        result = BrowserResult(
            rows: projection.rows, matchIDs: projection.matchIDs,
            requestKey: requestKey, trimmedQuery: trimmed)
        let selection = BrowserSelection(
            chosen: projection.chosen, selection: projection.selection,
            meetingOrder: projection.meetingOrder)
        if selection != selectionMirror {
            selectionMirror = selection
            selectionState = selection
        }
        generation &+= 1
        let token = generation
        decorationTask?.cancel()
        if !matchCountsMirror.isEmpty {
            matchCountsMirror = [:]
            matchCounts = [:]
        }
        let ids = projection.matchIDs
        let rowCount = projection.rows.count
        guard !trimmed.isEmpty, let decorate else {
            decorationTask = nil
            BrowserSearch.observer?(queryMirror, trimmed, rowCount, ids, 0, true)
            return
        }
        BrowserSearch.observer?(queryMirror, trimmed, rowCount, ids, 0, false)
        let scopeKey = input.filterKey
        let revision = input.index.revision
        decorationTask = Task { [weak self] in
            do {
                let summaries = try await decorate(trimmed, ids)
                try Task.checkCancellation()
                guard let self, self.accepts(token: token, trimmed: trimmed, scopeKey: scopeKey,
                                             revision: revision, requestKey: requestKey) else { return }
                let counts = MeetingsListLogic.matchCounts(summaries)
                self.matchCountsMirror = counts
                self.matchCounts = counts
                BrowserSearch.observer?(
                    self.queryMirror, trimmed, rowCount, ids, counts.values.reduce(0, +), true)
            } catch is CancellationError {
                return
            } catch {
                guard let self, self.accepts(token: token, trimmed: trimmed, scopeKey: scopeKey,
                                             revision: revision, requestKey: requestKey) else { return }
                if !self.matchCountsMirror.isEmpty {
                    self.matchCountsMirror = [:]
                    self.matchCounts = [:]
                }
                BrowserSearch.observer?(self.queryMirror, trimmed, rowCount, ids, 0, true)
            }
        }
    }

    private func accepts(token: Int, trimmed: String, scopeKey: String,
                          revision: Int, requestKey: String) -> Bool {
        guard generation == token,
              queryMirror.trimmingCharacters(in: .whitespacesAndNewlines) == trimmed,
              input?.filterKey == scopeKey,
              input?.index.revision == revision,
              requestKeyMirror == requestKey else { return false }
        return true
    }
}
