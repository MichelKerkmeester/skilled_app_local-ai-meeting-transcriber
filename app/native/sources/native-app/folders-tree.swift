// ───────────────────────────────────────────────────────────────
// MODULE: Folders Tree
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pure rules of the Folders page: which folders and meetings stand in the one list at what
// depth, what a search opens, how the arrows walk it, which columns give way in a narrow window
// and what VoiceOver says of a row. Nothing here draws, so a test reaches every rule without a
// window.
import Foundation
import TranscriberCore

// MARK: - 1. PAGE STATE
/// What the one page shows at the top level: every folder, only Unfiled, or one folder
/// with its subfolders and its direct meetings.
enum FoldersScope: Equatable {
    case all
    case unfiled
    case folder(Int64)

    /// The folder key of the scope, for a folder scope only.
    var folderID: Int64? {
        if case .folder(let id) = self { return id }
        return nil
    }

    static func of(_ location: MeetingsFolderLocation) -> FoldersScope {
        switch location {
        case .library, .all: return .all
        case .unfiled: return .unfiled
        case .folder(let id): return .folder(id)
        }
    }

    var location: MeetingsFolderLocation {
        switch self {
        case .all: return .all
        case .unfiled: return .unfiled
        case .folder(let id): return .folder(id)
        }
    }

    /// The scope a new folder stands in. A folder made inside the place on
    /// screen stands there. One made elsewhere moves the page to its parent
    /// place, or to all folders at the top level, so its row stands in sight.
    static func newFolderScope(parent: Int64?, current: FoldersScope,
                               folders: [MeetingFolder]) -> FoldersScope {
        switch current {
        case .all:
            return .all
        case .unfiled:
            return parent.map(FoldersScope.folder) ?? .all
        case .folder(let scopeID):
            guard let parent else { return .all }
            if parent == scopeID { return current }
            let chain = FolderBrowserLogic.ancestorChain(of: parent, in: folders)
            return chain.contains { $0.id == scopeID } ? current : .folder(parent)
        }
    }
}

/// What a person opened and chose on the one page. A folder key of nil stands for Unfiled.
/// The app keeps it while it runs, so a person who comes back finds the page as they left it.
struct FoldersPageState: Equatable {
    var open: Set<Int64?> = []
    /// The open folders that show all their meetings, not only the newest ones.
    var showsAll: Set<Int64?> = []
    var chosen: FoldersTree.Item?
    /// The calendar event key of a coming meeting chosen on the week timeline, whose panel
    /// stands in place of the tree panel. Choosing a row clears it.
    var chosenWeekEvent: String?
    /// Counts the folders opened from outside, so the page brings the chosen one into view.
    var reveals = 0
    /// The top level the page shows.
    var scope: FoldersScope = .all
    /// True while the side panel stands open. It starts closed.
    var panelOpen = false
    /// True once the first-use state stands, so a later visit keeps the person's state.
    var seeded = false

    /// Chooses one row. A chosen row ends a coming event choice, so the page
    /// never shows two selections at once.
    mutating func choose(_ item: FoldersTree.Item?) {
        chosen = item
        chosenWeekEvent = nil
    }

    /// Chooses a coming event on the week timeline. The event choice ends a
    /// row choice, so the panel and the actions follow the event alone.
    mutating func chooseWeekEvent(_ key: String) {
        chosenWeekEvent = key
        chosen = nil
    }

    /// Drops the row choice and the coming event choice together.
    mutating func clearChoice() {
        chosen = nil
        chosenWeekEvent = nil
    }

    /// Drops what a vanished folder or meeting took with it. A scope on a
    /// gone folder falls back to all folders and closes the panel. A choice
    /// of a gone folder or meeting falls with it. Open state survives only
    /// for folders that still stand, and Unfiled always stands.
    mutating func reconcile(folderIDs: Set<Int64>, meetingIDs: Set<Int64>?) {
        open = open.filter { $0.map { folderIDs.contains($0) } ?? true }
        showsAll = showsAll.filter { $0.map { folderIDs.contains($0) } ?? true }
        if case .folder(let id) = scope, !folderIDs.contains(id) {
            scope = .all
            clearChoice()
            panelOpen = false
            return
        }
        guard let chosen else { return }
        let gone: Bool
        switch chosen {
        case .unfiled:
            gone = false
        case .folder(let id):
            gone = !folderIDs.contains(id)
        case .meeting(let id):
            gone = meetingIDs.map { !$0.contains(id) } ?? false
        case .older(let key):
            gone = key.map { !folderIDs.contains($0) } ?? false
        }
        if gone {
            clearChoice()
            panelOpen = false
        }
    }

    /// Opens a folder and every folder above it and chooses it.
    mutating func reveal(_ id: Int64, folders: [MeetingFolder]) {
        for folder in FolderBrowserLogic.ancestorChain(of: id, in: folders) {
            open.insert(folder.id)
        }
        choose(.folder(id))
        reveals &+= 1
    }

    /// The state of a first use: Unfiled and the top folders open, child folders closed,
    /// nothing chosen and no panel. The sort of a first use is by name and stands in the
    /// stored sort, not here.
    static func firstUse(folders: [MeetingFolder]) -> FoldersPageState {
        let known = Set(folders.map(\.id))
        var state = FoldersPageState(seeded: true)
        state.open = Set(folders
            .filter { $0.parentID.flatMap { known.contains($0) ? $0 : nil } == nil }
            .map { $0.id as Int64? })
        state.open.insert(nil)
        return state
    }
}

/// Whether the welcome stands in place of the tree: the library holds no meeting and
/// no folder, so a folder made first stays in sight. The page stands unscoped and no search stands. A scoped empty folder and a search without a match
/// keep their own states, so the welcome never covers them.
enum FoldersLibraryWelcomeLogic {
    static func shows(totalMeetingCount: Int, folderCount: Int, scope: FoldersScope, query: String) -> Bool {
        totalMeetingCount == 0 && folderCount == 0 && scope == .all
            && query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

// MARK: - 2. TREE
enum FoldersTree {
    /// One thing a row of the list stands for.
    enum Item: Hashable {
        case unfiled
        case folder(Int64)
        case meeting(Int64)
        /// The row under an open folder that shows the meetings it holds back.
        case older(Int64?)

        /// The same thing as the browser names it, nil for the row of older meetings.
        var browserItem: FolderBrowserItem? {
            switch self {
            case .unfiled: return .unfiled
            case .folder(let id): return .folder(id)
            case .meeting(let id): return .meeting(id)
            case .older: return nil
            }
        }

        /// The key of the folder this row opens, for a folder row only.
        var folderKey: Int64?? {
            switch self {
            case .unfiled: return .some(nil)
            case .folder(let id): return .some(id)
            case .meeting, .older: return nil
            }
        }
    }

    struct Row: Identifiable, Equatable {
        let item: Item
        let depth: Int
        /// The row of the folder this one stands under, nil at the top level.
        let parent: Item?
        var folder: FolderSummary?
        var meeting: FolderMeetingRow?
        var isOpen = false
        /// The meetings an older row holds back.
        var hiddenCount = 0

        var id: Item { item }
    }

    /// An open folder shows this many of its newest meetings before the row for the older ones.
    static let newestShown = 2

    static func olderTitle(_ count: Int) -> String {
        "Show \(count) older meeting\(count == 1 ? "" : "s")"
    }

    /// The rows of the list from the top down. Unfiled stands first, then the folders in the order
    /// of the sidebar, or in the order of `sort` once one is picked. A search keeps the rows that
    /// match and the folders above them, and opens those folders.
    static func rows(folders: [MeetingFolder], summaries: [FolderSummary], meetings: [FolderMeetingRow],
                     state: FoldersPageState, sort: FolderSort?, query: String = "",
                     scope: FoldersScope = .all) -> [Row] {
        let words = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let known = Set(folders.map(\.id))
        var direct: [Int64?: [FolderMeetingRow]] = [:]
        for meeting in meetings {
            direct[meeting.folderID.flatMap { known.contains($0) ? $0 : nil }, default: []].append(meeting)
        }
        var children: [Int64?: [MeetingFolder]] = [:]
        for folder in folders {
            children[folder.parentID.flatMap { known.contains($0) ? $0 : nil }, default: []].append(folder)
        }
        let byID = Dictionary(summaries.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })

        func matches(_ text: String) -> Bool {
            text.range(of: words, options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }

        func ordered(_ list: [MeetingFolder]) -> [MeetingFolder] {
            guard let sort else { return list }
            let sorted = FolderBrowserLogic.sorted(list.compactMap { byID[$0.id] }, by: sort)
            let folderByID = Dictionary(list.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            return sorted.compactMap { $0.id.flatMap { folderByID[$0] } }
        }

        func inOrder(_ list: [FolderMeetingRow]) -> [FolderMeetingRow] {
            // Meetings inside a folder stand newest first, except where the sort is by
            // their day or their length. A name sort orders the folders alone.
            let key = sort?.key
            return FolderBrowserLogic.sortedMeetings(list, by: key == .lastMeeting || key == .recordedTime ? (sort ?? .default) : .default)
        }

        /// The rows under one folder and the folder's own, or nothing where a search finds nothing
        /// in it.
        func level(_ key: Int64?, item: Item, depth: Int, parent: Item?, name: String) -> [Row] {
            var row = Row(item: item, depth: depth, parent: parent, folder: byID[key])
            let subfolders = key == nil ? [] : ordered(children[key] ?? [])
            var held = direct[key] ?? []
            if words.isEmpty {
                row.isOpen = state.open.contains(key)
                guard row.isOpen else { return [row] }
                var rows = [row]
                for folder in subfolders {
                    rows += level(folder.id, item: .folder(folder.id), depth: depth + 1, parent: item,
                                  name: folder.name)
                }
                var hidden = 0
                if !state.showsAll.contains(key), held.count > newestShown {
                    hidden = held.count - newestShown
                    let newest = FolderBrowserLogic.sortedMeetings(held, by: .default)
                    held = Array(newest.prefix(newestShown))
                }
                rows += inOrder(held).map {
                    Row(item: .meeting($0.id), depth: depth + 1, parent: item, meeting: $0)
                }
                if hidden > 0 {
                    rows.append(Row(item: .older(key), depth: depth + 1, parent: item, hiddenCount: hidden))
                }
                return rows
            }
            var under: [Row] = []
            for folder in subfolders {
                under += level(folder.id, item: .folder(folder.id), depth: depth + 1, parent: item,
                               name: folder.name)
            }
            under += inOrder(held.filter { matches($0.title) }).map {
                Row(item: .meeting($0.id), depth: depth + 1, parent: item, meeting: $0)
            }
            guard !under.isEmpty || matches(name) else { return [] }
            row.isOpen = !under.isEmpty
            return [row] + under
        }

        /// The direct meeting rows of one folder key, with the older row where they are
        /// held back. A search keeps only the matches.
        func directRows(_ key: Int64?, parent: Item) -> [Row] {
            var held = direct[key] ?? []
            if !words.isEmpty {
                return inOrder(held.filter { matches($0.title) }).map {
                    Row(item: .meeting($0.id), depth: 0, parent: parent, meeting: $0)
                }
            }
            var hidden = 0
            if !state.showsAll.contains(key), held.count > newestShown {
                hidden = held.count - newestShown
                held = Array(FolderBrowserLogic.sortedMeetings(held, by: .default).prefix(newestShown))
            }
            var rows = inOrder(held).map {
                Row(item: .meeting($0.id), depth: 0, parent: parent, meeting: $0)
            }
            if hidden > 0 {
                rows.append(Row(item: .older(key), depth: 0, parent: parent, hiddenCount: hidden))
            }
            return rows
        }

        switch scope {
        case .all:
            let unfiledRows = level(nil, item: .unfiled, depth: 0, parent: nil, name: "Unfiled")
            let topFolders = ordered(children[nil] ?? [])
            // A name sort orders Unfiled with the folders by its name. Every other order
            // keeps it first.
            if sort?.key == .name {
                var items: [(name: String, rows: [Row])] = [(name: "Unfiled", rows: unfiledRows)]
                for folder in topFolders {
                    items.append((name: folder.name,
                                  rows: level(folder.id, item: .folder(folder.id), depth: 0, parent: nil, name: folder.name)))
                }
                let ascending = sort?.ascending ?? true
                items.sort { ascending
                    ? $0.name.localizedStandardCompare($1.name) == .orderedAscending
                    : $0.name.localizedStandardCompare($1.name) == .orderedDescending }
                return items.flatMap(\.rows)
            }
            var rows = unfiledRows
            for folder in topFolders {
                rows += level(folder.id, item: .folder(folder.id), depth: 0, parent: nil, name: folder.name)
            }
            return rows
        case .unfiled:
            return directRows(nil, parent: .unfiled)
        case .folder(let id):
            guard known.contains(id) else { return [] }
            var rows: [Row] = []
            for folder in ordered(children[id] ?? []) {
                rows += level(folder.id, item: .folder(folder.id), depth: 0, parent: .folder(id), name: folder.name)
            }
            rows += directRows(id, parent: .folder(id))
            return rows
        }
    }

    // MARK: KEYS

    /// The state after a folder opens or closes. A choice inside a folder that closes moves up to
    /// the folder.
    static func toggled(_ key: Int64?, in state: FoldersPageState, rows: [Row]) -> FoldersPageState {
        var next = state
        guard next.open.contains(key) else {
            next.open.insert(key)
            return next
        }
        next.open.remove(key)
        next.showsAll.remove(key)
        let folder: Item = key.map(Item.folder) ?? .unfiled
        if let chosen = next.chosen, isInside(chosen, folder: folder, rows: rows) {
            next.choose(folder)
        }
        return next
    }

    private static func isInside(_ item: Item, folder: Item, rows: [Row]) -> Bool {
        let parents = Dictionary(rows.map { ($0.item, $0.parent) }, uniquingKeysWith: { first, _ in first })
        var current = parents[item] ?? nil
        while let above = current {
            if above == folder { return true }
            current = parents[above] ?? nil
        }
        return false
    }

    /// Left closes an open folder, and from anything else goes to the folder above.
    static func left(of row: Row, state: FoldersPageState, rows: [Row]) -> FoldersPageState? {
        if let key = row.item.folderKey, row.isOpen {
            return toggled(key, in: state, rows: rows)
        }
        guard let parent = row.parent else { return nil }
        var next = state
        next.choose(parent)
        return next
    }

    /// Right opens a closed folder.
    static func right(of row: Row, state: FoldersPageState, rows: [Row]) -> FoldersPageState? {
        guard let key = row.item.folderKey, !row.isOpen else { return nil }
        return toggled(key, in: state, rows: rows)
    }

    // MARK: SPOKEN

    /// A folder's name, its count, the date of its newest meeting and whether it is open.
    static func spoken(folder name: String, count: Int, newest: String?, isOpen: Bool, depth: Int) -> String {
        var parts = ["\(name) folder", FolderBrowserLogic.countLabel(count)]
        if let newest { parts.append("newest \(newest)") }
        parts.append(isOpen ? "open" : "closed")
        parts.append("level \(depth + 1)")
        return parts.joined(separator: ", ")
    }

    /// A meeting's title, marks, open tasks, people, day and time, length and depth.
    static func spoken(meeting title: String, marks: [String], open: Int, people: [String],
                       dateTime: String, length: String?, depth: Int) -> String {
        var parts = [title] + marks
        if open > 0 { parts.append("\(open) open") }
        parts += people
        if !dateTime.isEmpty { parts.append(dateTime) }
        if let length { parts.append(length) }
        parts.append("level \(depth + 1)")
        return parts.joined(separator: ", ")
    }
}

// MARK: - 3. COLUMNS
/// The columns of the Folders page, the same at every depth.
enum FoldersColumn: String, CaseIterable, Hashable {
    case name, tasks, people, dateTime, length

    var title: String {
        switch self {
        case .name: return "Name"
        case .tasks: return "Tasks"
        case .people: return "People"
        case .dateTime: return MeetingsCopy.Shared.dateAndTime
        case .length: return "Length"
        }
    }

    /// The sort a click on the head picks. Tasks does not sort.
    var sortKey: FolderSortKey? {
        switch self {
        case .name: return .name
        case .people: return .people
        case .dateTime: return .lastMeeting
        case .length: return .recordedTime
        case .tasks: return nil
        }
    }

    /// The columns in the order they give way to a narrow window.
    static let foldOrder: [FoldersColumn] = [.tasks, .people, .length, .dateTime]
}

/// What fits one page width: the preview and the columns beside the name.
struct FoldersPagePlan: Equatable {
    let showsPreview: Bool
    let columns: [FoldersColumn]

    /// The preview leaves first, then the columns fold, until the name keeps its least width.
    /// Every length is in points on screen. `widths` holds the width of each column beside Name,
    /// `gap` parts two columns and `insets` is the room at both ends of a row.
    static func plan(page: CGFloat, preview: CGFloat, widths: [FoldersColumn: CGFloat], nameLeast: CGFloat,
                     gap: CGFloat, insets: CGFloat) -> FoldersPagePlan {
        var shown = FoldersColumn.allCases
        func needed() -> CGFloat {
            FoldersPagePlan.needed(columns: shown, widths: widths, nameLeast: nameLeast, gap: gap, insets: insets)
        }
        if page - preview >= needed() { return FoldersPagePlan(showsPreview: true, columns: shown) }
        for column in FoldersColumn.foldOrder {
            if page >= needed() { break }
            shown.removeAll { $0 == column }
        }
        return FoldersPagePlan(showsPreview: false, columns: shown)
    }

    /// The width the shown columns need with Name at its least width, plus the gaps and insets.
    static func needed(columns: [FoldersColumn], widths: [FoldersColumn: CGFloat], nameLeast: CGFloat,
                       gap: CGFloat, insets: CGFloat) -> CGFloat {
        columns.reduce(0) { $0 + ($1 == .name ? nameLeast : widths[$1] ?? 0) }
            + CGFloat(max(columns.count - 1, 0)) * gap + insets
    }
}
