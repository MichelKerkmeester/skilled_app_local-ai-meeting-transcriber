// ───────────────────────────────────────────────────────────────
// MODULE: Sidebar Layout
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The sidebar as the person arranges it: the rows without a group, the groups they made and
// which of those are folded. Every change is a pure step from one layout to the next, so no
// step can lose a row or draw it twice.
import Foundation

// MARK: - 1. GROUP
/// One group of the person's own, named as they typed it.
struct SidebarGroup: Equatable, Identifiable {
    let id: Int
    var name: String
    var rows: [DashboardTab]
    var isFolded = false
}

// MARK: - 2. LAYOUT
struct SidebarLayout: Equatable {
    static let preferenceKey = "dashboard.sidebar.layout.v2"

    /// The rows a person can move and group, in the order everybody starts with. Chat and
    /// Terminal stand fixed at the foot and are never among them.
    static let rows: [DashboardTab] = [
        .insights, .calendar, .meetings, .people, .dictionary, .templates, .dictations
    ]

    /// The rows without a group, which always stand first.
    private(set) var menu: [DashboardTab]
    private(set) var groups: [SidebarGroup]

    static let start = SidebarLayout()

    /// Any value comes out whole: a row that is named twice stands once, a row that is missing
    /// joins the end of the rows without a group and a group without a name is dropped.
    init(menu: [DashboardTab] = SidebarLayout.rows, groups: [SidebarGroup] = []) {
        var seenRows = Set<DashboardTab>()
        var seenIDs = Set<Int>()
        func unseen(_ rows: [DashboardTab]) -> [DashboardTab] {
            rows.filter { Self.rows.contains($0) && seenRows.insert($0).inserted }
        }
        let kept = groups.compactMap { group -> SidebarGroup? in
            let name = Self.trimmed(group.name)
            guard !name.isEmpty, group.id > 0, seenIDs.insert(group.id).inserted else { return nil }
            return SidebarGroup(id: group.id, name: name, rows: unseen(group.rows), isFolded: group.isFolded)
        }
        let ungrouped = unseen(menu)
        self.menu = ungrouped + Self.rows.filter { !seenRows.contains($0) }
        self.groups = kept
    }

    /// Every movable row from the top of the sidebar.
    var allRows: [DashboardTab] { menu + groups.flatMap(\.rows) }

    func group(_ id: Int) -> SidebarGroup? { groups.first { $0.id == id } }

    /// The group a row stands in, or nil for a row without one.
    func group(of tab: DashboardTab) -> SidebarGroup? { groups.first { $0.rows.contains(tab) } }

    func rows(in groupID: Int?) -> [DashboardTab] {
        groupID.map { group($0)?.rows ?? [] } ?? menu
    }

    // MARK: Names

    static func trimmed(_ name: String) -> String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// The label over the rows without a group counts as a name in use.
    func isNameTaken(_ name: String, excluding id: Int? = nil) -> Bool {
        let name = Self.trimmed(name)
        let taken = [SidebarWords.menu] + groups.filter { $0.id != id }.map(\.name)
        return taken.contains { $0.localizedCaseInsensitiveCompare(name) == .orderedSame }
    }

    // MARK: Groups

    var nextGroupID: Int { (groups.map(\.id).max() ?? 0) + 1 }

    /// A new group stands last and takes the row it was made with out of its old place. An empty
    /// name or a name in use makes nothing.
    func addingGroup(named name: String, with tab: DashboardTab? = nil) -> SidebarLayout {
        guard !Self.trimmed(name).isEmpty, !isNameTaken(name) else { return self }
        return addingDraft(named: Self.trimmed(name), with: tab)
    }

    /// The group as it stands while its name is typed, before the name is checked.
    func addingDraft(named name: String, with tab: DashboardTab? = nil) -> SidebarLayout {
        var next = self
        let moved = tab.flatMap { Self.rows.contains($0) ? $0 : nil }
        if let moved { next.take(moved) }
        next.groups.append(SidebarGroup(id: nextGroupID, name: name, rows: moved.map { [$0] } ?? []))
        return next
    }

    func renamingGroup(_ id: Int, to name: String) -> SidebarLayout {
        let name = Self.trimmed(name)
        guard !name.isEmpty, !isNameTaken(name, excluding: id),
              let index = groups.firstIndex(where: { $0.id == id }) else { return self }
        var next = self
        next.groups[index].name = name
        return next
    }

    /// The rows of a removed group join the end of the rows without a group.
    func removingGroup(_ id: Int) -> SidebarLayout {
        guard let index = groups.firstIndex(where: { $0.id == id }) else { return self }
        var next = self
        next.menu += next.groups.remove(at: index).rows
        return next
    }

    func settingFold(_ id: Int, _ isFolded: Bool) -> SidebarLayout {
        guard let index = groups.firstIndex(where: { $0.id == id }) else { return self }
        var next = self
        next.groups[index].isFolded = isFolded
        return next
    }

    func steppingGroup(_ id: Int, by offset: Int) -> SidebarLayout {
        guard let index = groups.firstIndex(where: { $0.id == id }),
              groups.indices.contains(index + offset) else { return self }
        var next = self
        next.groups.swapAt(index, index + offset)
        return next
    }

    /// Moves a group above or below another. A nil target is the rows without a group, which
    /// stand first, so the group lands directly under them.
    func movingGroup(_ id: Int, relativeTo target: Int?, after: Bool) -> SidebarLayout {
        guard id != target, let group = group(id) else { return self }
        var next = self
        next.groups.removeAll { $0.id == id }
        guard let target else {
            next.groups.insert(group, at: 0)
            return next
        }
        guard let index = next.groups.firstIndex(where: { $0.id == target }) else { return self }
        next.groups.insert(group, at: index + (after ? 1 : 0))
        return next
    }

    // MARK: Rows

    private mutating func take(_ tab: DashboardTab) {
        menu.removeAll { $0 == tab }
        for index in groups.indices { groups[index].rows.removeAll { $0 == tab } }
    }

    /// Puts a row into a group, or among the rows without one, at a place counted after the row
    /// has left its old one. A group that is gone leaves the layout as it is.
    private func placing(_ tab: DashboardTab, in groupID: Int?, at index: (Int) -> Int) -> SidebarLayout {
        guard Self.rows.contains(tab) else { return self }
        var next = self
        next.take(tab)
        if let groupID {
            guard let group = next.groups.firstIndex(where: { $0.id == groupID }) else { return self }
            let count = next.groups[group].rows.count
            next.groups[group].rows.insert(tab, at: min(max(index(count), 0), count))
        } else {
            next.menu.insert(tab, at: min(max(index(next.menu.count), 0), next.menu.count))
        }
        return next
    }

    func moving(_ tab: DashboardTab, toEndOf groupID: Int?) -> SidebarLayout {
        placing(tab, in: groupID) { $0 }
    }

    func moving(_ tab: DashboardTab, toStartOf groupID: Int?) -> SidebarLayout {
        placing(tab, in: groupID) { _ in 0 }
    }

    func moving(_ tab: DashboardTab, relativeTo target: DashboardTab, after: Bool) -> SidebarLayout {
        guard tab != target, Self.rows.contains(target) else { return self }
        let groupID = group(of: target)?.id
        let others = rows(in: groupID).filter { $0 != tab }
        guard let index = others.firstIndex(of: target) else { return self }
        return placing(tab, in: groupID) { _ in index + (after ? 1 : 0) }
    }

    /// One step up or down among the rows that stand with it.
    func stepping(_ tab: DashboardTab, by offset: Int) -> SidebarLayout {
        let groupID = group(of: tab)?.id
        let rows = rows(in: groupID)
        guard let index = rows.firstIndex(of: tab), rows.indices.contains(index + offset) else { return self }
        return placing(tab, in: groupID) { _ in index + offset }
    }

    func canStep(_ tab: DashboardTab, by offset: Int) -> Bool {
        stepping(tab, by: offset) != self
    }
}

// MARK: - 3. STORED VALUE
extension SidebarLayout {
    private struct Stored: Codable {
        struct Group: Codable {
            var id: Int
            var name: String
            var rows: [String]?
            var folded: Bool?
        }
        var menu: [String]?
        var groups: [Group]?
    }

    /// Nothing stored, a damaged value and a value of another shape all give the start. A row
    /// name this version does not know drops out.
    init(stored: String) {
        guard let value = try? JSONDecoder().decode(Stored.self, from: Data(stored.utf8)) else {
            self.init()
            return
        }
        func tabs(_ names: [String]?) -> [DashboardTab] {
            (names ?? []).compactMap(DashboardTab.init(rawValue:))
        }
        self.init(menu: tabs(value.menu), groups: (value.groups ?? []).map {
            SidebarGroup(id: $0.id, name: $0.name, rows: tabs($0.rows), isFolded: $0.folded ?? false)
        })
    }

    var storedValue: String {
        let value = Stored(menu: menu.map(\.rawValue), groups: groups.map {
            Stored.Group(id: $0.id, name: $0.name, rows: $0.rows.map(\.rawValue), folded: $0.isFolded)
        })
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        return (try? encoder.encode(value)).flatMap { String(data: $0, encoding: .utf8) } ?? ""
    }
}
