// ───────────────────────────────────────────────────────────────
// MODULE: Dictionary Groups
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The dictionary as the person reads it: one group per written word, whatever number of heard
// forms stands behind it. The stored entries stay as they are, so older configs and the command
// line keep working.
// MARK: - 1. IMPORTS
import Foundation

// MARK: - 2. GROUP
public struct DictionaryGroup: Identifiable, Equatable, Sendable {
    /// The written word without case or runs of spaces.
    public let key: String
    /// The id of the first stored form. A selection by it survives an edit, which keeps ids.
    public let id: UUID
    public let word: String
    /// Every stored entry that writes this word, in the order of the dictionary.
    public let entries: [CustomWord]
    public let category: CustomWordCategory?
    public let newest: Date?
    /// Where the newest entry stands in the dictionary, which orders words without a date.
    public let newestOffset: Int

    public var ids: Set<UUID> { Set(entries.map(\.id)) }

    /// The spellings the app replaces with the written word. A plain word has none.
    public var heard: [CustomWord] { entries.filter(DictionaryGroups.isHeardForm) }

    public var heardText: String { heard.map(\.word).joined(separator: ", ") }

    /// Every tag of the group, without case or duplicates, in the order the forms carry them.
    public var tags: [String] { CustomWord.normalizedTags(entries.flatMap(\.tags)) }
}

// MARK: - 3. SORT AND FILTER
/// The column a grouped list sorts by. `added` is the order a list opens in.
public enum DictionaryGroupSortKey: String, CaseIterable, Identifiable, Sendable {
    case word, category, heard, tags, corrections, added

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .word: return "Word"
        case .category: return "Category"
        case .heard: return "Heard as"
        case .tags: return "Tags"
        case .corrections: return "Corrections"
        case .added: return "Added"
        }
    }

    public var defaultAscending: Bool {
        switch self {
        case .word, .category, .heard, .tags: return true
        case .corrections, .added: return false
        }
    }

    public func directionTitle(ascending: Bool) -> String {
        switch self {
        case .word, .category, .heard, .tags: return ascending ? "A to Z" : "Z to A"
        case .corrections: return ascending ? "Fewest first" : "Most first"
        case .added: return ascending ? "Oldest first" : "Newest first"
        }
    }
}

public struct DictionaryGroupSort: Hashable, Sendable {
    public var key: DictionaryGroupSortKey
    public var ascending: Bool

    public init(key: DictionaryGroupSortKey, ascending: Bool) {
        self.key = key
        self.ascending = ascending
    }

    public static let newest = DictionaryGroupSort(key: .added, ascending: false)

    public var title: String { "\(key.title), \(key.directionTitle(ascending: ascending))" }

    public func clicked(_ column: DictionaryGroupSortKey) -> DictionaryGroupSort {
        column == key ? DictionaryGroupSort(key: key, ascending: !ascending)
            : DictionaryGroupSort(key: column, ascending: column.defaultAscending)
    }
}

public enum DictionaryCategoryFilter: Hashable, Sendable {
    case all
    case category(CustomWordCategory)
    case uncategorised

    public var title: String {
        switch self {
        case .all: return "All"
        case .category(let category): return category.title
        case .uncategorised: return "No category"
        }
    }

    public func matches(_ category: CustomWordCategory?) -> Bool {
        switch self {
        case .all: return true
        case .category(let wanted): return category == wanted
        case .uncategorised: return category == nil
        }
    }
}

public struct DictionaryCategoryCount: Equatable, Sendable {
    public let filter: DictionaryCategoryFilter
    public let count: Int

    public init(filter: DictionaryCategoryFilter, count: Int) {
        self.filter = filter
        self.count = count
    }
}

// MARK: - 4. GROUPS
public enum DictionaryGroups {
    public static func isHeardForm(_ entry: CustomWord) -> Bool {
        guard let replacement = entry.replacement, !replacement.isEmpty else { return false }
        return replacement != entry.word
    }

    public static func key(of written: String) -> String {
        CustomWordDictionaryCodec.normalizedWordKey(written)
    }

    public static func written(of entry: CustomWord) -> String {
        entry.replacement.flatMap { $0.isEmpty ? nil : $0 } ?? entry.word
    }

    /// The groups in the order their first entry stands in the dictionary.
    public static func make(_ words: [CustomWord]) -> [DictionaryGroup] {
        var order: [String] = []
        var members: [String: [(offset: Int, entry: CustomWord)]] = [:]
        for (offset, entry) in words.enumerated() {
            let key = key(of: written(of: entry))
            if members[key] == nil { order.append(key) }
            members[key, default: []].append((offset, entry))
        }
        return order.map { key in
            let list = members[key] ?? []
            let newest = list.max { a, b in
                let x = a.entry.addedAt ?? .distantPast, y = b.entry.addedAt ?? .distantPast
                return x == y ? a.offset < b.offset : x < y
            }
            return DictionaryGroup(
                key: key, id: list[0].entry.id, word: written(of: list[0].entry), entries: list.map(\.entry),
                category: list.lazy.compactMap(\.entry.category).first,
                newest: newest?.entry.addedAt, newestOffset: newest?.offset ?? 0)
        }
    }

    /// The number of written words the entries make: one group per written form, as the page lists.
    public static func wordCount(of words: [CustomWord]) -> Int {
        make(words).count
    }

    public static func categoryCounts(_ groups: [DictionaryGroup]) -> [DictionaryCategoryCount] {
        var counts: [CustomWordCategory?: Int] = [:]
        for group in groups { counts[group.category, default: 0] += 1 }
        var result = [DictionaryCategoryCount(filter: .all, count: groups.count)]
        result += CustomWordCategory.allCases.map {
            DictionaryCategoryCount(filter: .category($0), count: counts[$0] ?? 0)
        }
        if let none = counts[nil], none > 0 {
            result.append(DictionaryCategoryCount(filter: .uncategorised, count: none))
        }
        return result
    }

    /// The written word and every heard form, folded once so a keystroke folds only the query.
    public static func searchText(of group: DictionaryGroup) -> String {
        DictionaryBrowser.foldedKey(([group.word] + group.entries.map(\.word)).joined(separator: "\n"))
    }

    /// The corrections counted for every form of a group.
    public static func count(of group: DictionaryGroup, in counts: [UUID: Int]) -> Int {
        group.entries.reduce(0) { $0 + (counts[$1.id] ?? 0) }
    }

    /// Words equal in the sorted column keep the order of the dictionary, and words without a
    /// category or a heard form stand last in either direction.
    public static func sorted(_ groups: [DictionaryGroup], by sort: DictionaryGroupSort,
                              counts: [UUID: Int]) -> [DictionaryGroup] {
        let indexed = Array(groups.enumerated())
        func ordered<Value: Comparable>(_ value: (DictionaryGroup) -> Value?) -> [DictionaryGroup] {
            let keyed = indexed.map { (offset: $0.offset, group: $0.element, key: value($0.element)) }
            return keyed.sorted { a, b in
                switch (a.key, b.key) {
                case (nil, nil): return a.offset < b.offset
                case (nil, _): return false
                case (_, nil): return true
                case let (x?, y?): return x == y ? a.offset < b.offset : (sort.ascending ? x < y : x > y)
                }
            }.map(\.group)
        }
        switch sort.key {
        case .word: return ordered { DictionaryBrowser.foldedKey($0.word) }
        case .category: return ordered { $0.category.map(\.title) }
        case .heard: return ordered { $0.heard.isEmpty ? nil : DictionaryBrowser.foldedKey($0.heardText) }
        case .tags: return ordered { $0.tags.isEmpty ? nil : DictionaryBrowser.foldedKey($0.tags.joined(separator: ", ")) }
        case .corrections: return ordered { count(of: $0, in: counts) }
        case .added:
            let oldest = groups.sorted { a, b in
                let x = a.newest ?? .distantPast, y = b.newest ?? .distantPast
                return x == y ? a.newestOffset < b.newestOffset : x < y
            }
            return sort.ascending ? oldest : Array(oldest.reversed())
        }
    }

    /// The groups a search, the category chip and the filters of the Actions panel leave. A group
    /// stays while any of its forms passes the filters.
    public static func matches(_ group: DictionaryGroup, searchText: String, needle: String,
                               query: DictionaryQuery, category: DictionaryCategoryFilter) -> Bool {
        guard category.matches(group.category) else { return false }
        if !needle.isEmpty, !searchText.contains(needle) { return false }
        var filters = query
        filters.search = ""
        if filters.replacement == .all && filters.threshold == .all && filters.tag == .all { return true }
        return group.entries.contains { DictionaryBrowser.matches($0, query: filters) }
    }
}

// MARK: - 5. GROUP EDIT
/// One word as the pane edits it: the written form, the category and every heard form, saved in
/// one change. A form keeps its id, so the corrections counted for it stay with it.
public struct DictionaryGroupDraft: Equatable, Sendable {
    public struct Form: Equatable, Identifiable, Sendable {
        public var id: UUID
        public var spelling: String
        public var threshold: Double
        public var tags: [String]

        public init(id: UUID = UUID(), spelling: String = "",
                    threshold: Double = Double(DictionaryBrowser.defaultThresholdPercent) / 100, tags: [String] = []) {
            self.id = id
            self.spelling = spelling
            self.threshold = threshold
            self.tags = tags
        }
    }

    public var written: String
    public var category: CustomWordCategory?
    public var forms: [Form]

    public init(editing group: DictionaryGroup) {
        written = group.word
        category = group.category
        forms = group.entries.map {
            Form(id: $0.id, spelling: $0.word, threshold: $0.matchingThreshold, tags: $0.tags)
        }
    }

    public enum Problem: Equatable, Sendable {
        case emptyWord
        case emptyForm
        case noForm
        /// A stored spelling another word already holds, or one this draft holds twice.
        case taken(String)
    }

    private var writtenWord: String { written.trimmingCharacters(in: .whitespacesAndNewlines) }

    public func problem(replacing group: DictionaryGroup, in words: [CustomWord]) -> Problem? {
        if writtenWord.isEmpty { return .emptyWord }
        if forms.isEmpty { return .noForm }
        var taken = Set(words.filter { !group.ids.contains($0.id) }.map { DictionaryGroups.key(of: $0.word) })
        for form in forms {
            let spelling = form.spelling.trimmingCharacters(in: .whitespacesAndNewlines)
            if spelling.isEmpty { return .emptyForm }
            if !taken.insert(DictionaryGroups.key(of: spelling)).inserted { return .taken(spelling) }
        }
        return nil
    }

    /// The dictionary with this draft in the place of the group. An entry that was plain stays
    /// plain while its spelling is the written word, and follows a rename of it.
    public func applying(replacing group: DictionaryGroup, in words: [CustomWord], now: Date) -> [CustomWord] {
        let originals = Dictionary(group.entries.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let entries = forms.map { form -> CustomWord in
            let original = originals[form.id]
            var spelling = form.spelling.trimmingCharacters(in: .whitespacesAndNewlines)
            let plain: Bool
            if let original, original.replacement == nil, spelling == original.word {
                // A renamed plain word takes the new spelling, since it was never a mishearing.
                spelling = writtenWord
                plain = true
            } else {
                plain = spelling == writtenWord && (original.map { $0.replacement == nil } ?? true)
            }
            return CustomWord(id: form.id, word: spelling, replacement: plain ? nil : writtenWord,
                              matchingThreshold: form.threshold, addedAt: original?.addedAt ?? now,
                              tags: form.tags, category: category)
        }
        var result: [CustomWord] = []
        var placed = false
        for word in words {
            guard group.ids.contains(word.id) else {
                result.append(word)
                continue
            }
            if !placed {
                result += entries
                placed = true
            }
        }
        if !placed { result += entries }
        return result
    }
}
