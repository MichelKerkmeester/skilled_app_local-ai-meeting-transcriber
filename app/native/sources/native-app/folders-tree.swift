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
/// What a person opened and chose on the Folders page. A folder key of nil stands for Unfiled.
/// The app keeps it while it runs, so a person who comes back finds the page as they left it.
struct FoldersPageState: Equatable {
    var open: Set<Int64?> = []
    /// The open folders that show all their meetings, not only the newest ones.
    var showsAll: Set<Int64?> = []
    var chosen: FoldersTree.Item?
    /// Counts the folders opened from outside, so the page brings the chosen one into view.
    var reveals = 0

    /// Opens a folder and every folder above it and chooses it.
    mutating func reveal(_ id: Int64, folders: [MeetingFolder]) {
        for folder in FolderBrowserLogic.ancestorChain(of: id, in: folders) {
            open.insert(folder.id)
        }
        chosen = .folder(id)
        reveals &+= 1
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
                     state: FoldersPageState, sort: FolderSort?, query: String = "") -> [Row] {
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
            FolderBrowserLogic.sortedMeetings(list, by: sort ?? .default)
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

        var rows = level(nil, item: .unfiled, depth: 0, parent: nil, name: "Unfiled")
        for folder in ordered(children[nil] ?? []) {
            rows += level(folder.id, item: .folder(folder.id), depth: 0, parent: nil, name: folder.name)
        }
        return rows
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
            next.chosen = folder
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
        next.chosen = parent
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

    /// A meeting's title, marks, open tasks, people, date, time, length and depth.
    static func spoken(meeting title: String, marks: [String], open: Int, people: [String],
                       date: String, time: String, length: String?, depth: Int) -> String {
        var parts = [title] + marks
        if open > 0 { parts.append("\(open) open") }
        parts += people
        parts += [date, time].filter { !$0.isEmpty }
        if let length { parts.append(length) }
        parts.append("level \(depth + 1)")
        return parts.joined(separator: ", ")
    }
}

// MARK: - 3. COLUMNS
/// The columns of the Folders page, the same at every depth.
enum FoldersColumn: String, CaseIterable, Hashable {
    case name, tasks, people, date, time, length

    var title: String {
        switch self {
        case .name: return "Name"
        case .tasks: return "Tasks"
        case .people: return "People"
        case .date: return "Date"
        case .time: return "Time"
        case .length: return "Length"
        }
    }

    /// The sort a click on the head picks. Tasks and Time do not sort.
    var sortKey: FolderSortKey? {
        switch self {
        case .name: return .name
        case .people: return .people
        case .date: return .lastMeeting
        case .length: return .recordedTime
        case .tasks, .time: return nil
        }
    }

    /// The columns in the order they give way to a narrow window.
    static let foldOrder: [FoldersColumn] = [.tasks, .people, .length, .time, .date]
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
