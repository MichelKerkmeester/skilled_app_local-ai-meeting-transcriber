// ───────────────────────────────────────────────────────────────
// MODULE: People, Dictionary, Templates And Dictations Page Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import SwiftUI
import TranscriberCore
import Testing
@testable import TranscriberApp

/// The text of one page file, for a rule that only shows as an ink or a face in the view code.
private func pageSource(_ name: String) throws -> String {
    let url = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("sources/native-app/\(name)")
    return try String(contentsOf: url, encoding: .utf8)
}

/// The words that follow the first `anchor`, up to `length` characters.
private func passage(_ source: String, after anchor: String, length: Int = 260) throws -> String {
    let range = try #require(source.range(of: anchor))
    return String(source[range.upperBound...].prefix(length))
}

// MARK: - 1. PEOPLE
@Suite("People page repairs")
struct PeoplePageRepairTests {
    private let now = Date(timeIntervalSince1970: 1_765_447_200)

    private func person(_ id: String, _ name: String) -> PeopleListItem {
        .person(PersonWithVoice(personID: id, displayName: name, sampleCount: 1, lastHeardAt: now,
                                meetingCount: 1, namedByContacts: false,
                                email: "\(id)@example.com", source: .local))
    }

    @Test("Where the address has no room, Source and Contact take the room it leaves")
    func columnsComeBackWithoutTheAddress() {
        let items = [person("avery", "Avery Quinn"), person("jordan", "Jordan Vale")]
        let layout = PeopleTable.layout(for: items, tableWidth: 690, scale: 1)
        #expect(!layout.shows(.email))
        #expect(layout.shows(.source) && layout.shows(.contact))
    }

    @Test("The table starts on one line and ends where the page bar ends")
    func tableEdges() throws {
        #expect(TranscriberInlineTableMetrics.pageLeading == 22)
        #expect(TranscriberInlineTableMetrics.pageTrailing == 16)
        for file in ["people-view.swift", "dictionary-view.swift"] {
            let source = try pageSource(file)
            #expect(source.contains("TranscriberInlineTableMetrics.pageLeading"), "\(file)")
            #expect(source.contains("TranscriberInlineTableMetrics.pageTrailing"), "\(file)")
        }
    }

    @Test("Every field label of the person panel is gray, and Undo is white")
    func panelInks() throws {
        let source = try pageSource("person-details-view.swift")
        let readRow = try passage(source, after: "private func readRowButton(", length: 500)
        #expect(readRow.contains("textTertiary") && !readRow.contains("textPrimary"))
        let value = try passage(source, after: "Text(PeopleCopy.DetailsTab.value)")
        #expect(try #require(value.components(separatedBy: ".transcriberCut").first).contains("textTertiary"))
        let undo = try passage(source, after: "Text(PeopleCopy.DetailsTab.undoRemove)")
        #expect(try #require(undo.components(separatedBy: ".transcriberCut").first).contains("textPrimary"))
    }

    @Test("The words under the list are set in the caption step")
    func footnoteSize() throws {
        let footnote = try passage(try pageSource("people-view.swift"),
                                   after: "private var footnote: some View {", length: 200)
        #expect(footnote.contains("caption()"))
    }

    @Test("A speaker's last meeting keeps its date whole, since the date leads")
    func speakerCueLeadsWithTheDate() throws {
        let source = try pageSource("meeting-speaker-assignment-view.swift")
        #expect(source.contains("date + \" · \" + cue.title"))
    }
}

// MARK: - 2. DICTIONARY
@Suite("Dictionary page repairs")
struct DictionaryPageRepairTests {
    @Test("Short heard forms keep their column where the standing floor would drop it")
    func shortHeardFormsKeepTheirColumn() {
        var measured = DictionaryColumns.Measured(word: 112, category: 90, tagsMinimum: 96, corrections: 72)
        let width: CGFloat = 112 + 90 + 90 + 72 + 16 * 3
        #expect(DictionaryColumns.plan(width: width, measured: measured, gap: 16, scale: 1).heard == nil)
        measured.heard = 80
        let plan = DictionaryColumns.plan(width: width, measured: measured, gap: 16, scale: 1)
        #expect((plan.heard ?? 0) >= 80)
    }

    @Test("The row of views and chips leaves while there is no word and nothing to review")
    func emptyDictionaryHasNoViewsRow() {
        #expect(!DictionaryListLogic.showsViewsRow(hasWords: false, hasSuggestions: false, page: .words))
        #expect(DictionaryListLogic.showsViewsRow(hasWords: true, hasSuggestions: false, page: .words))
        #expect(DictionaryListLogic.showsViewsRow(hasWords: false, hasSuggestions: true, page: .words))
        #expect(DictionaryListLogic.showsViewsRow(hasWords: false, hasSuggestions: false, page: .review))
    }

    @Test("The Tags label keeps its place between reading and editing")
    func tagsLabelStandsOnTheTopLine() throws {
        let source = try pageSource("dictionary-word-detail-view.swift")
        #expect(source.contains("editRow(label: DictionaryPageCopy.WordDetail.tags, alignsTop: true)"))
    }
}

// MARK: - 3. TEMPLATES
@Suite("Template page repairs")
@MainActor
struct TemplatePageRepairTests {
    private func width(in room: CGFloat) -> CGFloat {
        NSHostingController(rootView: MeetingTemplateDefaultSwitch(isOn: .constant(true)))
            .sizeThatFits(in: NSSize(width: room, height: 40)).width
    }

    @Test("The default switch keeps its words while they fit and drops them only without room")
    func switchKeepsItsWords() {
        #expect(width(in: 600) > width(in: 50) + 40)
    }

    @Test("A head line of two codes reads as two chips and no bare words")
    func twoCodesOnOneLine() {
        let lead = "# {{title}}\n\n{{date}} · {{attendees}}\n"
        #expect(TemplateBlocksLogic.topChips(in: lead) == [.title, .date, .attendees])
        #expect(TemplateBlocksLogic.topLiteralLines(in: lead).isEmpty)
        // Words of the person's own stay as written.
        #expect(TemplateBlocksLogic.topLiteralLines(in: "Held {{date}} with {{attendees}}") == ["Held date with attendees"])
    }

    @Test("Sample tasks are white in the Example, and the sample forms share one ink")
    func sampleInks() throws {
        let source = try pageSource("meeting-templates-blocks-view.swift")
        let task = try passage(source, after: "attributed(title)", length: 90)
        #expect(task.contains("textPrimary"))
        let bullet = try passage(source, after: "Text(String(line.dropFirst(2)))", length: 160)
        #expect(bullet.contains("textRow") && !bullet.contains("textTertiary"))
    }

    @Test("Continue hangs on the column's edge, and Yours stands only over a template")
    func libraryColumn() throws {
        let source = try pageSource("meeting-templates-view.swift")
        #expect(try passage(source, after: "TranscriberButtonLabel(TemplatesCopy.Page.continueDraft)", length: 160)
            .contains("hangs: .leading"))
        #expect(source.contains("if !libraryTemplates.isEmpty { libraryGroupLabel(TemplatesCopy.Page.yours) }"))
    }
}

// MARK: - 4. DICTATIONS
@Suite("Dictation page repairs")
struct DictationPageRepairTests {
    @Test("The bar names no count for a search that leaves every dictation")
    func barCountSaysSomething() {
        #expect(!ActivityListLogic.showsBarCount(shown: 8, total: 8, searching: true, filtered: false))
        #expect(ActivityListLogic.showsBarCount(shown: 3, total: 8, searching: true, filtered: false))
        #expect(ActivityListLogic.showsBarCount(shown: 8, total: 8, searching: false, filtered: true))
        #expect(!ActivityListLogic.showsBarCount(shown: 8, total: 8, searching: false, filtered: false))
    }

    @Test("The row and the panel give one action one name and one icon")
    func oneNameAndIcon() throws {
        #expect(DictationsCopy.Row.improve == DictationsCopy.Actions.improveWriting)
        let panel = try pageSource("activity-list-layout.swift")
        #expect(panel.contains("title: \"Into a note\", symbol: \"square.and.pencil\""))
    }
}
