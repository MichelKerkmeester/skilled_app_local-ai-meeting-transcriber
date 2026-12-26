// ───────────────────────────────────────────────────────────────
// MODULE: Dictionary Page Model
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// What the Dictionary works out once per change of the words or of the correction record, so a
// keystroke or a step of a window resize only filters what is already built.
// MARK: - 1. IMPORTS
import SwiftUI
import TranscriberCore

// MARK: - 2. INDEX
struct DictionaryPageIndex {
    let words: [CustomWord]
    let groups: [DictionaryGroup]
    /// The folded search text of each group, in the order of `groups`.
    let searchTexts: [String]
    /// The group of every stored entry, so a selection by an entry id survives a regrouping.
    let groupByEntry: [UUID: Int]
    let categoryCounts: [DictionaryCategoryCount]
    let tagCounts: [DictionaryTagCount]

    init(words: [CustomWord]) {
        self.words = words
        groups = DictionaryGroups.make(words)
        searchTexts = groups.map(DictionaryGroups.searchText)
        var byEntry: [UUID: Int] = [:]
        for (index, group) in groups.enumerated() {
            for entry in group.entries { byEntry[entry.id] = index }
        }
        groupByEntry = byEntry
        categoryCounts = DictionaryGroups.categoryCounts(groups)
        tagCounts = DictionaryBrowser.tagCounts(in: words)
    }

    func group(holding entry: UUID?) -> DictionaryGroup? {
        entry.flatMap { groupByEntry[$0] }.map { groups[$0] }
    }
}

// MARK: - 3. MODEL
@MainActor
@Observable
final class DictionaryPageModel {
    private(set) var summary = DictionaryCorrectionSummary()
    private(set) var sentences: [DictionarySentence] = []
    /// The entries `sentences` belong to, so another word never shows them.
    private(set) var sentenceIDs: Set<UUID> = []

    @ObservationIgnored private var cachedIndex: DictionaryPageIndex?
    @ObservationIgnored private var cachedOrder: (sort: DictionaryGroupSort, tallies: Int, groups: [DictionaryGroup], texts: [String])?
    @ObservationIgnored private var tallyStamp = 0
    @ObservationIgnored private var cachedCounts: [UUID: Int] = [:]
    @ObservationIgnored private var cachedMeasure: (scale: CGFloat, tallies: Int, value: DictionaryColumns.Measured)?

    func index(of words: [CustomWord]) -> DictionaryPageIndex {
        if let cachedIndex, cachedIndex.words == words { return cachedIndex }
        let built = DictionaryPageIndex(words: words)
        cachedIndex = built
        cachedOrder = nil
        cachedMeasure = nil
        return built
    }

    var counts: [UUID: Int] {
        // Reading the summary keeps the view observing it.
        _ = summary
        return cachedCounts
    }

    /// The groups the search and filters leave, in the order of the sort.
    func shown(_ index: DictionaryPageIndex, query: DictionaryQuery, category: DictionaryCategoryFilter,
               sort: DictionaryGroupSort) -> [DictionaryGroup] {
        let counts = counts
        if cachedOrder?.sort != sort || cachedOrder?.tallies != tallyStamp {
            let ordered = DictionaryGroups.sorted(index.groups, by: sort, counts: counts)
            let texts = ordered.map { group in
                index.groupByEntry[group.id].map { index.searchTexts[$0] } ?? ""
            }
            cachedOrder = (sort, tallyStamp, ordered, texts)
        }
        guard let order = cachedOrder else { return [] }
        let needle = DictionaryBrowser.foldedKey(query.search.trimmingCharacters(in: .whitespacesAndNewlines))
        let resolved = query.resolved(against: index.words)
        return order.groups.indices.compactMap { position in
            DictionaryGroups.matches(order.groups[position], searchText: order.texts[position], needle: needle,
                                     query: resolved, category: category) ? order.groups[position] : nil
        }
    }

    /// The corrections of every stored word, for the foot of the list.
    func total(of index: DictionaryPageIndex) -> Int {
        let counts = counts
        return index.words.reduce(0) { $0 + (counts[$1.id] ?? 0) }
    }

    func lastUsed(_ group: DictionaryGroup) -> Date? {
        group.entries.compactMap { summary.tallies[$0.id]?.lastUsed }.max()
    }

    /// The widest cell of each measured column over every word, never only the shown ones, so a
    /// search does not move a column.
    func measured(_ index: DictionaryPageIndex, scale: CGFloat) -> DictionaryColumns.Measured {
        let counts = counts
        if let cachedMeasure, cachedMeasure.scale == scale, cachedMeasure.tallies == tallyStamp {
            return cachedMeasure.value
        }
        let value = DictionaryColumns.Measured(
            word: TranscriberTableMeasurement.preferredWidth(
                header: DictionaryGroupSortKey.word.title, values: index.groups.map(\.word),
                cellSize: TranscriberListMetrics.titleSize, cellWeight: .medium, sortable: true),
            category: TranscriberTableMeasurement.preferredWidth(
                header: DictionaryGroupSortKey.category.title,
                values: CustomWordCategory.allCases.map(\.title),
                cellSize: TranscriberListMetrics.titleSize, sortable: true),
            corrections: TranscriberTableMeasurement.preferredWidth(
                header: DictionaryGroupSortKey.corrections.title,
                values: index.groups.map { "\(DictionaryGroups.count(of: $0, in: counts))" },
                cellSize: TranscriberListMetrics.titleSize, sortable: true))
        cachedMeasure = (scale, tallyStamp, value)
        return value
    }

    func apply(_ summary: DictionaryCorrectionSummary) {
        tallyStamp &+= 1
        cachedCounts = summary.tallies.mapValues(\.count)
        self.summary = summary
    }

    func loadSummary(databaseURL: URL) async {
        let loaded = await Task.detached(priority: .userInitiated) {
            try? DictationStore(databaseURL: databaseURL, readOnly: true).dictionaryCorrectionSummary()
        }.value
        guard !Task.isCancelled, let loaded, loaded != summary else { return }
        apply(loaded)
    }

    func loadSentences(of ids: Set<UUID>, databaseURL: URL) async {
        let wanted = Array(ids)
        let loaded = await Task.detached(priority: .userInitiated) {
            (try? DictationStore(databaseURL: databaseURL, readOnly: true).dictionarySentences(wordIDs: wanted)) ?? []
        }.value
        guard !Task.isCancelled else { return }
        sentences = loaded
        sentenceIDs = ids
    }
}
