// ───────────────────────────────────────────────────────────────
// MODULE: Dictionary Words Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The dictionary as one row per written word: grouping, the category, the edit of a whole word
// and the rules of the page. Every word is invented.
import AppKit
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

private func wordID(_ n: Int) -> UUID {
    UUID(uuidString: String(format: "00000000-0000-0000-0000-%012d", n))!
}

private let start = Date(timeIntervalSince1970: 1_800_000_000)

private let entries: [CustomWord] = [
    CustomWord(id: wordID(1), word: "half week", replacement: "Halvik", addedAt: start, category: .company),
    CustomWord(id: wordID(2), word: "halvic", replacement: "halvik", matchingThreshold: 0.75,
               addedAt: start.addingTimeInterval(50), tags: ["Clients"]),
    CustomWord(id: wordID(3), word: "tell auto", replacement: "Telodo", addedAt: start.addingTimeInterval(20),
               category: .product),
    CustomWord(id: wordID(4), word: "Silparth", replacement: nil, addedAt: start.addingTimeInterval(30)),
]

@Suite("Dictionary words")
struct DictionaryWordsTests {
    private func names(_ groups: [DictionaryGroup]) -> [String] { groups.map(\.word) }

    @Test("forms of one written word stand in one row, whatever their capitals")
    func grouping() {
        let groups = DictionaryGroups.make(entries)
        #expect(names(groups) == ["Halvik", "Telodo", "Silparth"])
        #expect(groups[0].heard.map(\.word) == ["half week", "halvic"])
        #expect(groups[0].heardText == "half week, halvic")
        #expect(groups[0].category == .company)
        #expect(groups[0].id == wordID(1))
        #expect(groups[2].heard.isEmpty)
        #expect(groups[2].heardText == "")
    }

    @Test("a new table starts with the newest word first, by the newest of its forms, and every heading sorts")
    func sorting() {
        let groups = DictionaryGroups.make(entries)
        #expect(names(DictionaryGroups.sorted(groups, by: .newest, counts: [:])) == ["Halvik", "Silparth", "Telodo"])
        let counts = [wordID(1): 2, wordID(2): 3, wordID(3): 9]
        let most = DictionaryGroupSort(key: .corrections, ascending: false)
        #expect(names(DictionaryGroups.sorted(groups, by: most, counts: counts)) == ["Telodo", "Halvik", "Silparth"])
        for ascending in [true, false] {
            let byCategory = DictionaryGroups.sorted(groups, by: .init(key: .category, ascending: ascending), counts: [:])
            #expect(byCategory.last?.word == "Silparth", "a word without a category stands last")
            let byHeard = DictionaryGroups.sorted(groups, by: .init(key: .heard, ascending: ascending), counts: [:])
            #expect(byHeard.last?.word == "Silparth")
        }
        #expect(DictionaryGroupSort.newest.clicked(.word) == DictionaryGroupSort(key: .word, ascending: true))
        #expect(DictionaryGroupSort(key: .word, ascending: true).clicked(.word).ascending == false)
    }

    @Test("the chips count the words of each category, and No category shows only when such a word exists")
    func categories() {
        let counts = DictionaryGroups.categoryCounts(DictionaryGroups.make(entries))
        #expect(counts.map(\.filter.title) == ["All", "Company", "Person", "Product", "Term", "No category"])
        #expect(counts.map(\.count) == [3, 1, 0, 1, 0, 1])
        let all = DictionaryGroups.categoryCounts(DictionaryGroups.make(Array(entries.prefix(3))))
        #expect(!all.contains { $0.filter == .uncategorised })
    }

    @Test("search matches the word and every heard form, and a filter keeps a word while one form passes")
    @MainActor
    func search() {
        let model = DictionaryPageModel()
        let index = model.index(of: entries)
        func shown(_ text: String, _ category: DictionaryCategoryFilter = .all,
                   threshold: DictionaryThresholdFilter = .all) -> [String] {
            var query = DictionaryQuery()
            query.search = text
            query.threshold = threshold
            return model.shown(index, query: query, category: category, sort: .newest).map(\.word)
        }
        #expect(shown("half") == ["Halvik"])
        #expect(shown("HALVIC") == ["Halvik"])
        #expect(shown("telo") == ["Telodo"])
        #expect(shown("", .category(.product)) == ["Telodo"])
        #expect(shown("", .uncategorised) == ["Silparth"])
        #expect(shown("", threshold: .loose) == ["Halvik"])
    }

    @Test("a category is stored, read back, left out when none and survives a config without it")
    func categoryCoding() throws {
        let data = try JSONEncoder().encode(entries)
        #expect(try JSONDecoder().decode([CustomWord].self, from: data) == entries)
        let old = Data(#"[{"word":"Silparth","matching_threshold":0.85}]"#.utf8)
        #expect(try JSONDecoder().decode([CustomWord].self, from: old).first?.category == nil)
        let unknown = Data(#"[{"word":"Silparth","category":"planet"}]"#.utf8)
        #expect(try JSONDecoder().decode([CustomWord].self, from: unknown).first?.category == nil)
        let text = String(decoding: try JSONEncoder().encode([entries[3]]), as: UTF8.self)
        #expect(!text.contains("category"))
    }

    @Test("export and import keep the category, and an import without one leaves the stored one")
    func categoryImport() throws {
        let exported = try CustomWordDictionaryCodec.encode(entries)
        #expect(try CustomWordDictionaryCodec.decode(exported).map(\.category) == entries.map(\.category))
        let bare = [CustomWord(word: "half week", replacement: "Halvik", matchingThreshold: 0.9)]
        let merged = CustomWordDictionaryCodec.merge(bare, into: entries)
        #expect(merged.words[0].category == .company)
        #expect(merged.words[0].matchingThreshold == 0.9)
        let named = [CustomWord(word: "Silparth", replacement: nil, category: .term)]
        #expect(CustomWordDictionaryCodec.merge(named, into: entries).words[3].category == .term)
    }

    @Test("a config file write keeps the category of every word")
    func categoryConfigFile() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("dictionary-words-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appendingPathComponent("config.json")
        try Data(#"{"custom_words" : [], "other" : 1}"#.utf8).write(to: url)
        let snapshot = try DictionaryConfigFile.read(url)
        let written = try DictionaryConfigFile.write(entries, over: snapshot)
        #expect(written.verified)
        #expect(DictionaryConfigFile.readBack(url)?.map(\.category) == entries.map(\.category))
    }

    @Test("an edit saves the word, the category and every form in one change and keeps the ids")
    func editing() throws {
        let group = DictionaryGroups.make(entries)[0]
        var draft = DictionaryGroupDraft(editing: group)
        #expect(draft.applying(replacing: group, in: entries, now: start).map(\.id) == entries.map(\.id))
        draft.written = "Halvik Group"
        draft.category = .term
        draft.forms[1].spelling = "hall vick"
        draft.forms[1].threshold = 0.95
        draft.forms.append(.init(id: wordID(9), spelling: "halvig", tags: ["New"]))
        #expect(draft.problem(replacing: group, in: entries) == nil)
        let saved = draft.applying(replacing: group, in: entries, now: start)
        #expect(saved.map(\.id) == [wordID(1), wordID(2), wordID(9), wordID(3), wordID(4)])
        #expect(saved.prefix(3).allSatisfy { $0.replacement == "Halvik Group" && $0.category == .term })
        #expect(saved[1].word == "hall vick")
        #expect(saved[1].matchingThreshold == 0.95)
        #expect(saved[1].addedAt == entries[1].addedAt)
        #expect(saved[1].tags == ["Clients"])
        draft.forms.removeFirst()
        #expect(draft.applying(replacing: group, in: entries, now: start).map(\.id).first == wordID(2))
    }

    @Test("a renamed plain word takes the new spelling, and a form added to it keeps it plain")
    func editingPlain() {
        let group = DictionaryGroups.make(entries)[2]
        var draft = DictionaryGroupDraft(editing: group)
        draft.written = "Silparth Two"
        let renamed = draft.applying(replacing: group, in: entries, now: start).last
        #expect(renamed?.word == "Silparth Two")
        #expect(renamed?.replacement == nil)
        draft.forms.append(.init(id: wordID(9), spelling: "sill path"))
        let both = draft.applying(replacing: group, in: entries, now: start).suffix(2)
        #expect(both.map(\.word) == ["Silparth Two", "sill path"])
        #expect(both.map(\.replacement) == [nil, "Silparth Two"])
    }

    @Test("an edit that would repeat a stored spelling or empty one says why")
    func editProblems() {
        let group = DictionaryGroups.make(entries)[0]
        var draft = DictionaryGroupDraft(editing: group)
        draft.forms[0].spelling = "Tell Auto"
        #expect(draft.problem(replacing: group, in: entries) == .taken("Tell Auto"))
        draft.forms[0].spelling = "halvic"
        #expect(draft.problem(replacing: group, in: entries) == .taken("halvic"))
        draft.forms[0].spelling = " "
        #expect(draft.problem(replacing: group, in: entries) == .emptyForm)
        draft.written = ""
        #expect(draft.problem(replacing: group, in: entries) == .emptyWord)
        draft.written = "Halvik"
        draft.forms = []
        #expect(draft.problem(replacing: group, in: entries) == .noForm)
    }

    @Test("the table drops Heard as before Category and keeps Corrections to the last")
    func columns() {
        for scale: CGFloat in [1, 1.5, 2] {
            var last = 0
            for width in stride(from: CGFloat(200), through: 1920, by: 8) {
                let measured = DictionaryColumns.Measured(word: 100 * scale, category: 80 * scale, corrections: 72 * scale)
                let plan = DictionaryColumns.plan(width: width, measured: measured, gap: 16 * scale, scale: scale)
                let shown = [true, plan.category != nil, plan.heard != nil].filter { $0 }.count
                #expect(shown >= last, "a column that showed must not leave as the page widens")
                last = shown
                if plan.heard != nil { #expect(plan.category != nil) }
                let used = plan.word + (plan.category.map { $0 + 16 * scale } ?? 0)
                    + (plan.heard.map { $0 + 16 * scale } ?? 0) + 16 * scale + plan.corrections
                #expect(used <= width + 1, "no column is cut at \(width) and \(scale)")
                #expect(plan.corrections >= 72 * scale)
            }
        }
    }

    @Test("the foot and the pane say the count and the day counting began")
    func copy() {
        let day = start
        let began = DictionaryPageCopy.day(day)
        #expect(DictionaryPageCopy.footer(words: 7, corrections: 98, since: day)
            == "\(DictionaryPageCopy.words(7)) · \(DictionaryPageCopy.corrections(98)) since \(began)")
        #expect(DictionaryPageCopy.footer(words: 1, corrections: 1, since: nil)
            == "\(DictionaryPageCopy.words(1)) · \(DictionaryPageCopy.corrections(1))")
        #expect(DictionaryPageCopy.facts(count: 31, since: day, lastUsed: day, now: day)
            == "31 corrections since \(began) · Last\u{00A0}used\u{00A0}today")
        #expect(DictionaryPageCopy.facts(count: 0, since: day, lastUsed: nil)
            == "No corrections counted yet, counting since \(began)")
        #expect(DictionaryPageCopy.deleteMessage(words: 1, forms: 3).contains("all 3 of its forms"))
    }

    @Test("VoiceOver reads a row as word, category, heard forms and corrections, and the struck line as heard")
    @MainActor
    func accessibility() {
        #expect(DictionaryPageCopy.rowLabel(word: "Halvik", category: .company, heard: ["half week", "halvic"], count: 31)
            == "Halvik, Company, heard as half week, halvic, 31 corrections")
        #expect(DictionaryPageCopy.rowLabel(word: "Silparth", category: nil, heard: [], count: 1)
            == "Silparth, \(DictionaryPageCopy.noCategory), no heard forms, \(DictionaryPageCopy.corrections(1))")
        let line = DictionarySentence.Line(before: "We ship the ", written: "Halvik", after: " page.", heard: "half week")
        #expect(line.text == "We ship the Halvik page.")
        #expect(line.heardText == "We ship the half week page.")
        #expect(String(DictionaryWordDetailView.struck(line).characters) == line.heardText)
        #expect(String(DictionaryWordDetailView.marked(line).characters) == line.text)
        // The written word takes the one search highlight, so its plate is the search tint.
        let marked = DictionaryWordDetailView.marked(line)
        #expect(marked.runs.contains { $0.backgroundColor == TranscriberTheme.searchHighlight })
    }

    @Test("Escape leaves editing before it clears the search, Return edits and Command-K lists")
    func keys() {
        func outcome(_ command: TranscriberListCommand, editing: Bool) -> DictionaryListLogic.Outcome {
            DictionaryListLogic.outcome(for: command, cellFocused: editing, hasMarked: false, hasQuery: true, hasRows: true)
        }
        #expect(outcome(.escape, editing: true) == .escapeCell)
        #expect(outcome(.escape, editing: false) == .clearQuery)
        #expect(outcome(.activate, editing: false) == .edit)
        #expect(outcome(.activate, editing: true) == .commitCell)
        #expect(outcome(.moveDown, editing: false) == .moveDown)
        #expect(outcome(.moveDown, editing: true) == .ignore)
        #expect(outcome(.shortcut(DictionaryShortcuts.actions), editing: false) == .toggleActions)
        #expect(outcome(.shortcut(DictionaryShortcuts.add), editing: false) == .action(DictionaryShortcuts.add))
    }
}

@MainActor
@Suite("Dictionary page actions", .serialized)
struct DictionaryPageActionTests {
    // VoiceOver skips the words of the cue, so a hosted page cannot be asked for them.
    @Test("A list the window cuts ends on a whole row and says that more rows follow")
    func longListShowsMoreBelow() throws {
        let page = try String(contentsOf: URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/dictionary-view.swift"), encoding: .utf8)
        #expect(page.contains("SidebarFadingScroll(surface: TranscriberTheme.backgroundBase, cue: .words(leadingInset: gutter),"))
        #expect(page.contains("SidebarWholeRow("))
    }

    /// Every action the page offered when it listed one row per entry.
    @Test("no action of the word, the marked words or the page has left Command-K")
    func actionIDs() throws {
        DictionaryBrowserState.shared.reset()
        let support = FileManager.default.temporaryDirectory.appendingPathComponent("dictionary-actions-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: support) }
        let library = try SampleLibrary.make(support: support, vault: TestCredentialVault.forDirectory(support))
        library.controller.updateConfig { $0.customWords = entries }
        let view = DictionaryView(appState: library.controller.appState, controller: library.controller)
        let word = view.actionIDs(chosen: wordID(1), marked: [])
        for id in ["edit", "tags", "threshold", "duplicate", "select", "delete", "add", "show", "filter-tag",
                   "filter-threshold", "sort", "select-all", "import", "export", "suggestions"] {
            #expect(word.contains(id), "\(id) left the actions")
        }
        let marked = view.actionIDs(chosen: wordID(1), marked: [wordID(1)])
        for id in ["marked-toggle", "select-all", "marked-threshold", "marked-tag", "marked-delete", "marked-clear",
                   "add", "import", "export"] {
            #expect(marked.contains(id), "\(id) left the actions of marked words")
        }
        #expect(Set(word).count == word.count, "an action id is listed twice")
    }
}
