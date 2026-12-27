// ───────────────────────────────────────────────────────────────
// MODULE: Global Search Layout Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import SwiftUI
import Testing
@testable import TranscriberCore
@testable import TranscriberApp

// MARK: - 1. HELPERS
private enum SearchFixture {
    static let utc = TimeZone(identifier: "UTC")!
    static let morning = Date(timeIntervalSince1970: 1_760_003_580)
    static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = utc
        return calendar
    }

    static func result(
        _ kind: GlobalSearchKind = .dictation,
        title: String = "Weekly review",
        excerpt: String = "Send the notes",
        app: String = "",
        media: Bool = true,
        date: Date = morning
    ) -> GlobalSearchResult {
        GlobalSearchResult(kind: kind, sourceID: "1", date: date, title: title, excerpt: excerpt,
                           appName: app, bundleID: "", mediaAvailable: media)
    }
}

// MARK: - 2. SCOPE
@Suite("Global search scope menu")
struct GlobalSearchScopeTests {
    @Test("The menu lists All, every kind once and People right after Meetings")
    func optionsOrder() throws {
        let options = GlobalSearchScope.options
        #expect(options.first == .all)
        #expect(options.count == GlobalSearchKind.allCases.count + 2)
        let meetings = try #require(options.firstIndex(of: .kind(.meeting)))
        #expect(options[meetings + 1] == .people)
        #expect(Set(options).count == options.count)
        #expect(options.map(\.label).prefix(4) == [SearchCopy.Scope.all, SearchCopy.Kind.dictations, SearchCopy.Kind.meetings, SearchCopy.Scope.people])
    }

    /// Guards a button, a row or a menu line with an empty gap where its glyph should be.
    @Test("Every scope and every kind of row has a shipped glyph")
    func scopeGlyphs() {
        for symbol in GlobalSearchScope.options.map(\.symbol) + GlobalSearchKind.allCases.map(\.rowSymbol) {
            #expect(TranscriberGlyphTranslation.descriptor(for: symbol) != nil, "\(symbol) has no glyph")
        }
    }

    @Test("Choosing a scope sets the request as the chips did and reads back as the same scope")
    func applyingAScope() {
        var request = GlobalSearchRequest(text: "budget", app: "Slack")
        request.person = MeetingParticipantDraft(participantIdentifier: "p", displayName: "A", emailAddress: nil)

        let kind = GlobalSearchScope.kind(.dictation).applied(to: request)
        #expect(kind.kind == .dictation && !kind.showsPeople && kind.person == nil && kind.app == "Slack")
        #expect(GlobalSearchScope(kind) == .kind(.dictation))

        let people = GlobalSearchScope.people.applied(to: request)
        #expect(people.showsPeople && people.kind == .meeting && people.app.isEmpty && people.person == nil)
        #expect(GlobalSearchScope(people) == .people)

        let all = GlobalSearchScope.all.applied(to: people)
        #expect(all.kind == nil && !all.showsPeople)
        #expect(GlobalSearchScope(all) == .all)
        #expect(all.text == "budget")
    }

    /// Guards a Clear filters button that leaves the People list as it was.
    @Test("Clearing filters keeps the words and leaves the People list, but not an opened person")
    func clearingFilters() {
        let people = GlobalSearchScope.people.applied(to: GlobalSearchRequest(text: "zeppelin", period: .week))
        let cleared = people.clearingFilters()
        #expect(GlobalSearchScope(cleared) == .all && cleared.period == .all && cleared.text == "zeppelin")

        var opened = people
        opened.person = MeetingParticipantDraft(participantIdentifier: "p", displayName: "A", emailAddress: nil)
        let kept = opened.clearingFilters()
        #expect(kept.showsPeople && kept.person == opened.person && kept.kind == nil && kept.period == .all)
    }
}

// MARK: - 3. ROWS
@Suite("Global search rows")
struct GlobalSearchRowTests {
    @Test("A result is two lines: kind icon, title over the app and excerpt, count and date columns")
    func resultRow() {
        let row = GlobalSearchRowLogic.row(
            for: SearchFixture.result(excerpt: "Send the notes\nto finance", app: "Mail"),
            calendar: SearchFixture.calendar)
        #expect(row.icon == .symbol("mic"))
        #expect(row.title == "Weekly review")
        #expect(row.subtitle == "Mail · Send the notes to finance")
        #expect(row.accessories == [.column("", .matchCount), .column("09.10.2025")])
        #expect(row.spokenCount == nil)
    }

    /// Guards a row with no excerpt that loses the app it came from.
    @Test("A row without an excerpt names its app on the second line, and keeps the row's height")
    func secondLineWithoutExcerpt() {
        let dictation = SearchFixture.result(title: "Send the notes", excerpt: "Send the notes", app: "Notes")
        #expect(GlobalSearchRowLogic.row(for: dictation).subtitle == SearchCopy.Row.dictatedIn("Notes"))
        let meeting = SearchFixture.result(.meeting, title: "Send the notes", excerpt: "", app: "Zoom")
        #expect(GlobalSearchRowLogic.row(for: meeting).subtitle == "Zoom")
        #expect(GlobalSearchRowLogic.row(for: SearchFixture.result(excerpt: "")).subtitle.isEmpty)
        #expect(GlobalSearchPanelLayout.rowHeight == TranscriberRowHeight.twoLine.height)
    }

    @Test("A meeting result carries its day and time in one column, and under the title when narrow")
    func meetingRowDateTime() {
        let gb = Locale(identifier: "en_GB")
        let meeting = GlobalSearchRowLogic.row(
            for: SearchFixture.result(.meeting, excerpt: "to finance"),
            calendar: SearchFixture.calendar, locale: gb)
        #expect(meeting.accessories == [.column("", .matchCount), .column("09.10.2025 9:53", .dateTime)])
        let narrow = GlobalSearchRowLogic.row(
            for: SearchFixture.result(.meeting, excerpt: "to finance"),
            shape: .dateBelow, calendar: SearchFixture.calendar, locale: gb)
        #expect(narrow.accessories.isEmpty)
        #expect(narrow.subtitle == "09.10.2025 9:53 · to finance")
        // At midnight a 24 hour region reads 00:00 and a 12 hour region reads 12 with AM.
        let midnight = Date(timeIntervalSince1970: 1_759_968_000)
        let atMidnightGB = GlobalSearchRowLogic.row(
            for: SearchFixture.result(.meeting, date: midnight),
            calendar: SearchFixture.calendar, locale: gb)
        #expect(atMidnightGB.accessories.last == .column("09.10.2025 00:00", .dateTime))
        let atMidnightUS = GlobalSearchRowLogic.row(
            for: SearchFixture.result(.meeting, date: midnight),
            calendar: SearchFixture.calendar, locale: Locale(identifier: "en_US"))
        #expect(atMidnightUS.accessories.last == .column("09.10.2025 12:00\u{202F}AM", .dateTime))
    }

    @Test("Today is named, every other day is its date")
    func dayText() {
        let calendar = SearchFixture.calendar
        #expect(GlobalSearchRowLogic.dayText(SearchFixture.morning, now: SearchFixture.morning, calendar: calendar) == SearchCopy.Row.today)
        #expect(GlobalSearchRowLogic.dayText(SearchFixture.morning, now: SearchFixture.morning.addingTimeInterval(86_400),
                                             calendar: calendar) == "09.10.2025")
    }

    @Test("A narrow row folds the count column, then moves the date to the second line")
    func foldedColumns() {
        var result = SearchFixture.result(excerpt: "to finance")
        result.matchCount = 2
        let narrow = GlobalSearchRowLogic.row(for: result, shape: .withoutCount, calendar: SearchFixture.calendar)
        #expect(narrow.accessories == [.column("09.10.2025")])
        #expect(narrow.spokenCount == "2 matches")
        let narrowest = GlobalSearchRowLogic.row(for: result, shape: .dateBelow, calendar: SearchFixture.calendar)
        #expect(narrowest.accessories.isEmpty)
        #expect(narrowest.subtitle == "09.10.2025 · to finance")
        #expect(narrowest.spokenCount == "2 matches")
    }

    @Test("A recent meeting's second line is its folder and length")
    func recentMeetingLine() {
        #expect(GlobalSearchRowLogic.recentMeetingLine(folderName: "Product", durationSeconds: 1_800) == "Product · 30m")
        #expect(GlobalSearchRowLogic.recentMeetingLine(folderName: nil, durationSeconds: 1_440) == "\(SearchCopy.Row.unfiled) · 24m")
        #expect(GlobalSearchRowLogic.recentMeetingLine(folderName: "Product", durationSeconds: 0) == "Product")
    }

    @Test("A subtitle that only repeats the title is dropped; a real excerpt stays")
    func subtitleRepeatsTitle() {
        #expect(GlobalSearchRowLogic.subtitle(excerpt: "Vantor budget review", title: "Vantor budget review") == "")
        #expect(GlobalSearchRowLogic.subtitle(excerpt: "vantor budget", title: "Vantor budget review") == "")
        #expect(GlobalSearchRowLogic.subtitle(excerpt: "Vantor budget review: cut travel", title: "Vantor budget review")
            == "cut travel")
        #expect(GlobalSearchRowLogic.subtitle(excerpt: "agreed to ship\nthe beta", title: "Vantor budget review")
            == "agreed to ship the beta")
        let row = GlobalSearchRowLogic.row(for: SearchFixture.result(title: "Send the notes", excerpt: "Send the notes"),
                                           calendar: SearchFixture.calendar)
        #expect(row.subtitle.isEmpty)
    }

    /// Guards a dictation that prints its own sentence twice on one line.
    @Test("An elided excerpt of the title is dropped, and a real one stays")
    func elidedExcerptRepeatsTitle() {
        #expect(GlobalSearchRowLogic.subtitle(excerpt: "… the Quillet review notes to th…",
                                              title: "Send the Quillet review notes t…", titleIsText: true) == "")
        #expect(GlobalSearchRowLogic.subtitle(excerpt: "... review notes ...", title: "Send the review notes today") == "")
        #expect(GlobalSearchRowLogic.subtitle(excerpt: "… and the launch moved to May …",
                                              title: "Send the Quillet review notes today", titleIsText: true)
            == "… and the launch moved to May …")
        // A meeting's title is its own words, so an excerpt that goes on from them still says something.
        #expect(GlobalSearchRowLogic.subtitle(excerpt: "planning review moved to May", title: "Quarterly planning review")
            == "planning review moved to May")
        // A short title a long sentence mentions is not a repeat.
        #expect(GlobalSearchRowLogic.subtitle(excerpt: "we agreed in the weekly sync to cut travel", title: "Weekly sync")
            == "we agreed in the weekly sync to cut travel")
    }

    @Test("A section names its kind and count, with a plus while more can load")
    func sectionTitles() {
        #expect(GlobalSearchRowLogic.sectionTitle(kind: .meeting, count: 6, hasMore: false) == "\(SearchCopy.Kind.meetings) · 6")
        #expect(GlobalSearchRowLogic.sectionTitle(kind: .meeting, count: 100, hasMore: true) == "\(SearchCopy.Kind.meetings) · 100+")
    }

    @Test("The panel is 680 points wide and as tall as its rows, between three rows and the cap")
    func panelSize() {
        #expect(GlobalSearchPanelLayout.width == 680)
        #expect(GlobalSearchPanelLayout.height(sections: 1, rows: 1) == GlobalSearchPanelLayout.minimumHeight)
        let six = GlobalSearchPanelLayout.height(sections: 3, rows: 6)
        #expect(six > GlobalSearchPanelLayout.minimumHeight && six < GlobalSearchPanelLayout.maximumHeight)
        #expect(GlobalSearchPanelLayout.height(sections: 4, rows: 40) == GlobalSearchPanelLayout.maximumHeight)
        #expect(GlobalSearchPanelLayout.height(sections: 0, rows: 0, fillsCap: true) == GlobalSearchPanelLayout.maximumHeight)
        // An open action panel grows a short panel only as far as it needs, never to the cap.
        let short = GlobalSearchPanelLayout.height(sections: 2, rows: 3)
        let withPanel = GlobalSearchPanelLayout.height(withActionPanel: 186, over: short)
        #expect(abs(withPanel - 293) < 0.001, "56 + 7 + 186 + 6 + 38, got \(withPanel)")
        #expect(GlobalSearchPanelLayout.height(withActionPanel: 100, over: short) == short)
        #expect(GlobalSearchPanelLayout.height(withActionPanel: 900, over: short) == GlobalSearchPanelLayout.maximumHeight)
    }

    /// Guards three people in a panel of 580 points, and a foot below the edge of a window of 600.
    @Test("People fit their rows, and the drawn panel stays inside its window")
    func peopleAndSmallWindows() {
        let top = GlobalSearchPanelLayout.peopleListTopPadding
        #expect(GlobalSearchPanelLayout.height(sections: 0, rows: 3, extraLines: top) == GlobalSearchPanelLayout.minimumHeight)
        #expect(GlobalSearchPanelLayout.height(sections: 0, rows: 30, extraLines: top) == GlobalSearchPanelLayout.maximumHeight)
        // 600 less 70 above and 24 below.
        #expect(GlobalSearchPanelLayout.drawnHeight(content: 580, zoom: 1, available: 506, inWindow: true) == 506)
        #expect(GlobalSearchPanelLayout.drawnHeight(content: 229, zoom: 1.5, available: 659, inWindow: true) == 343.5)
        #expect(GlobalSearchPanelLayout.drawnHeight(content: 580, zoom: 1, available: 506, inWindow: false) == 580)
    }

    /// Guards a list that ends in half a row with nothing to say it goes on.
    @Test("A longer list ends on a whole row over the More below line")
    func longListsEndOnWholeRows() throws {
        let chrome = GlobalSearchPanelLayout.searchLineHeight + GlobalSearchPanelLayout.actionBarHeight
        // Thirty people at the cap: ten whole rows, the line and no more.
        let people = try #require(GlobalSearchPanelLayout.listFit(
            panel: GlobalSearchPanelLayout.maximumHeight, chrome: chrome,
            edges: GlobalSearchPanelLayout.rowEdges(people: 30)))
        let peopleRows: CGFloat = 6 + 10 * 44
        #expect(people.rows == peopleRows)
        #expect(people.panel == chrome + people.rows + 24)
        // Six sections of five over a window of 520 by 600 stop under the second section's second row.
        let results = try #require(GlobalSearchPanelLayout.listFit(
            panel: 506, chrome: chrome, edges: GlobalSearchPanelLayout.rowEdges(sections: Array(repeating: 5, count: 6))))
        let wholeRows: CGFloat = 4 + 2 * 27 + 7 * 44
        #expect(results.rows == wholeRows)
        #expect(results.panel <= 506)
        #expect(GlobalSearchPanelLayout.listFit(panel: 580, chrome: chrome,
                                                edges: GlobalSearchPanelLayout.rowEdges(people: 3)) == nil)
        // A Show more button under the last row counts as list, so a hidden one is said too.
        let edges = GlobalSearchPanelLayout.rowEdges(sections: [3])
        let room = chrome + (edges.last ?? 0) + 8
        #expect(GlobalSearchPanelLayout.listFit(panel: room, chrome: chrome, edges: edges) == nil)
        #expect(GlobalSearchPanelLayout.listFit(panel: room, chrome: chrome, edges: edges, trailing: 44) != nil)
        #expect(GlobalSearchRowLogic.errorTitle(SearchCopy.Errors.searchLoad) == "Search couldn’t load")
        #expect(GlobalSearchPanelLayout.emptyHeight() == chrome + GlobalSearchPanelLayout.emptyStateHeight)
    }

    /// Guards a no match, no people or error panel that stands taller than the start and the
    /// shortest list.
    @Test("The empty, no match and error panels are as high as the shortest list")
    func emptyPanelHeight() {
        #expect(GlobalSearchPanelLayout.emptyHeight() == 265)
        #expect(GlobalSearchPanelLayout.emptyHeight() == GlobalSearchPanelLayout.minimumHeight)
    }

    /// Guards a long query that wraps its title and pushes the button out of the low panel.
    @Test("The empty panel's words keep to one line each")
    func emptyPanelWordsKeepOneLine() throws {
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("sources/native-app/global-search-panel.swift")
        let panel = try String(contentsOf: file, encoding: .utf8)
        let block = try #require(panel.range(of: "private func emptyBlock"))
        #expect(String(panel[block.lowerBound...].prefix(800)).contains(".lineLimit(1)"))
    }

    /// Guards a head that counts eight meetings over six drawn rows as if the list were whole.
    @Test("A section cut by the panel's height takes the plus")
    func sectionsCutByHeight() {
        // One head of 27 and six of eight rows of 44, under the list's top padding.
        #expect(GlobalSearchPanelLayout.sectionsCut(sections: [8], shownRows: 4 + 27 + 6 * 44) == [true])
        #expect(GlobalSearchPanelLayout.sectionsCut(sections: [8], shownRows: nil) == [false])
        // The cut goes through the second section alone: the first is whole, the third not drawn.
        let shown: CGFloat = 4 + 27 + 3 * 44 + 27 + 2 * 44
        #expect(GlobalSearchPanelLayout.sectionsCut(sections: [3, 5, 4], shownRows: shown) == [false, true, false])
        #expect(GlobalSearchRowLogic.sectionTitle(kind: .meeting, count: 8, hasMore: true) == "\(SearchCopy.Kind.meetings) · 8+")
    }

    /// Guards Back to results and Copy text that are only as high as their words.
    @Test("The preview's two buttons stand at the regular height")
    func previewButtonsAreRegular() throws {
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("sources/native-app/global-search-panel.swift")
        let panel = try String(contentsOf: file, encoding: .utf8)
        let preview = try #require(panel.range(of: "private func previewView"))
        #expect(String(panel[preview.lowerBound...].prefix(900)).contains(".transcriber(.quiet, size: .regular)"))
    }

    /// Guards a preview that opens plain text while the rows behind it mark the searched word.
    @Test("The preview marks the searched words in the opened text")
    func previewMarksSearchedWords() throws {
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("sources/native-app/global-search-panel.swift")
        let panel = try String(contentsOf: file, encoding: .utf8)
        let preview = try #require(panel.range(of: "private func previewView"))
        let body = String(panel[preview.lowerBound...].prefix(1_900))
        #expect(body.contains("TranscriberSearchHighlight(text, terms: TranscriberSearchHighlightLogic.terms(in: request.text)"))
        #expect(body.contains(".textSelection(.enabled)"))
    }

    /// Guards one kind alone on a second row, and a sentence that says everything once a kind is chosen.
    @Test("The start names the chosen kind and stands in rows of four and three")
    func startFollowsTheKind() {
        #expect(GlobalSearchRowLogic.startRows.map(\.count) == [4, 3])
        #expect(GlobalSearchRowLogic.startRows.flatMap { $0 } == GlobalSearchRowLogic.startScopes)
        #expect(GlobalSearchRowLogic.preSearchMessage(for: .all) == GlobalSearchRowLogic.preSearchMessage)
        #expect(GlobalSearchRowLogic.preSearchMessage(for: .kind(.meeting)) == SearchCopy.Scope.preSearch("meetings"))
        #expect(GlobalSearchRowLogic.preSearchMessage(for: .kind(.quill)) == SearchCopy.Scope.preSearch("Quill"))
        #expect(GlobalSearchScope.kind(.chat).label == SearchCopy.Kind.chats)
        #expect(GlobalSearchRowLogic.searchPlaceholder(for: .all) == SearchCopy.Scope.placeholderAll)
        #expect(GlobalSearchRowLogic.searchPlaceholder(for: .kind(.meeting)) == SearchCopy.Scope.placeholder("meetings"))
    }

    /// Guards sections cut at 100 rows that read as complete, and a foot that counts rows of an
    /// earlier query or none after an error.
    @Test("Counts say when the list was cut and stay away while they are not true")
    func countsAreTrue() {
        #expect(GlobalSearchRowLogic.isCut(count: 100, hasPerson: false, hasMore: false))
        #expect(!GlobalSearchRowLogic.isCut(count: 99, hasPerson: false, hasMore: false))
        #expect(!GlobalSearchRowLogic.isCut(count: 100, hasPerson: true, hasMore: false))
        #expect(GlobalSearchRowLogic.isCut(count: 100, hasPerson: true, hasMore: true))
        #expect(GlobalSearchRowLogic.countLine(count: 7, showsPeopleList: false, hasPerson: false, hasMore: false,
                                               isSettled: false) == "")
    }

    @Test("An untitled result shows its kind")
    func untitledResult() {
        let row = GlobalSearchRowLogic.row(for: SearchFixture.result(.meeting, title: "", media: true),
                                           calendar: SearchFixture.calendar)
        #expect(row.title == SearchCopy.Kind.meetings)
        #expect(row.icon == .symbol("waveform"))
        #expect(GlobalSearchScope.kind(.meeting).symbol == "person.wave.2")
        #expect(!row.accessories.contains { if case .text(let text) = $0 { return text.isEmpty } else { return false } })
    }

    @Test("The bar counts results, people and the top 100 cap")
    func countLine() {
        #expect(GlobalSearchRowLogic.countLine(count: 1, showsPeopleList: false, hasPerson: false, hasMore: false) == SearchCopy.Foot.results(1))
        #expect(GlobalSearchRowLogic.countLine(count: 7, showsPeopleList: false, hasPerson: false, hasMore: false) == SearchCopy.Foot.results(7))
        #expect(GlobalSearchRowLogic.countLine(count: 3, showsPeopleList: true, hasPerson: false, hasMore: false) == SearchCopy.Foot.people(3))
        #expect(GlobalSearchRowLogic.countLine(count: 100, showsPeopleList: false, hasPerson: false, hasMore: false)
            == SearchCopy.Foot.topResults)
        #expect(GlobalSearchRowLogic.countLine(count: 100, showsPeopleList: false, hasPerson: true, hasMore: true)
            == SearchCopy.Foot.meetingsMore(100))
        // Before any query the foot says how to start.
        #expect(GlobalSearchRowLogic.countLine(count: 0, showsPeopleList: false, hasPerson: false, hasMore: false,
                                               hasCompleted: false) == SearchCopy.Foot.typeToSearch)
    }

    @Test("The trigger names both choices, and the no-match copy follows the active filters")
    func triggerAndNoMatchCopy() {
        #expect(GlobalSearchSort.chipTitle(scope: SearchCopy.Scope.allKinds, sort: .date) == SearchCopy.Sort.chipTitle(scope: SearchCopy.Scope.allKinds, sort: SearchCopy.Sort.date))
        #expect(GlobalSearchSort.chipTitle(scope: SearchCopy.Scope.allKinds, sort: .matches) == SearchCopy.Sort.chipTitle(scope: SearchCopy.Scope.allKinds, sort: SearchCopy.Sort.matches))
        #expect(!GlobalSearchRowLogic.hasActiveFilters(scope: .all, period: .all, app: "  "))
        #expect(GlobalSearchRowLogic.hasActiveFilters(scope: .kind(.meeting), period: .all, app: ""))
        #expect(GlobalSearchRowLogic.hasActiveFilters(scope: .all, period: .week, app: ""))
        #expect(GlobalSearchRowLogic.hasActiveFilters(scope: .all, period: .all, app: "Notes"))
        #expect(GlobalSearchRowLogic.noMatchMessage(query: " zeppelin ") == SearchCopy.Row.noMatchesFor("zeppelin"))
        #expect(GlobalSearchRowLogic.noMatchMessage(query: "") == SearchCopy.Row.noMatches)
        #expect(GlobalSearchRowLogic.preSearchMessage == SearchCopy.Scope.preSearchAll)
        // Every kind and People can be started with a click. All is what the field already does.
        #expect(GlobalSearchRowLogic.startScopes == GlobalSearchScope.options.filter { $0 != .all })
        #expect(GlobalSearchRowLogic.startScopes.contains(.people))
        #expect(SearchCopy.Action.filtersTitle == "Search filters")
        #expect(GlobalSearchActionLogic.hasActiveFilters(.init(scope: .all, period: .all, appFilter: "")) == false)
        #expect(GlobalSearchActionLogic.hasActiveFilters(.init(scope: .all, period: .week, appFilter: "")) == true)
    }

    @Test("Results group by kind in a fixed order, meetings and dictations first, keeping their order inside")
    func groupedByKind() {
        let results = [
            SearchFixture.result(.dictation, title: "D1"),
            SearchFixture.result(.meeting, title: "M1"),
            SearchFixture.result(.meeting, title: "M2"),
            SearchFixture.result(.chat, title: "C1"),
            SearchFixture.result(.dictation, title: "D2"),
        ]
        #expect(GlobalSearchRowLogic.groupedByKind(results).map(\.title) == ["M1", "M2", "D1", "D2", "C1"])
        #expect(GlobalSearchRowLogic.sections(results).map(\.kind) == [.meeting, .dictation, .chat])
        #expect(GlobalSearchRowLogic.sections([]).isEmpty)
        let chatFirst = [SearchFixture.result(.chat, title: "C1"), SearchFixture.result(.quill, title: "Q1")]
        #expect(GlobalSearchRowLogic.sections(chatFirst).map(\.kind) == [.quill, .chat])
    }
}

// MARK: - 4. ACTIONS AND KEYS
@Suite("Global search actions and keys")
struct GlobalSearchActionTests {
    @Test("Open on Return comes first; a person adds the way back and more meetings")
    func primaryActions() {
        let plain = GlobalSearchActionLogic.primary(.init(hasSelection: true))
        #expect(plain.map(\.id) == [.open])
        #expect(plain.first?.shortcut == .returnKey)
        #expect(plain.first?.isEnabled == true)

        let person = GlobalSearchActionLogic.primary(.init(hasSelection: false, hasPerson: true, hasMore: true))
        #expect(person.map(\.id) == [.open, .showMore, .backToPeople])
        #expect(person.first?.isEnabled == false)

        let people = GlobalSearchActionLogic.primary(.init(hasSelection: true, showsPeopleList: true))
        #expect(people.map(\.id) == [.showMeetings])
        // The action leads to meetings, so it wears the Meetings glyph and not one of people.
        #expect(people.first?.symbol == GlobalSearchScope.kind(.meeting).symbol)
    }

    @Test("A recent row opens or leaves the list, and each list with entries can be cleared")
    func recentActions() {
        let context = GlobalSearchActionContext(hasSelection: true, showsRecents: true,
                                                hasRecentSearches: true, hasRecentOpened: true)
        let items = GlobalSearchActionLogic.primary(context)
        #expect(items.map(\.id) == [.open, .removeRecent])
        #expect(items.map(\.title) == [SearchCopy.open, SearchCopy.Action.removeFromRecent])
        #expect(items.first?.shortcut == .returnKey)
        #expect(GlobalSearchActionLogic.recentClears(context).map(\.title) == [SearchCopy.Action.clearLastSearches, SearchCopy.Action.clearLastOpened])
        #expect(GlobalSearchActionLogic.recentClears(.init(showsRecents: true, hasRecentOpened: true)).map(\.id)
                    == [.clearRecentOpened])
        #expect(GlobalSearchActionLogic.recentClears(.init()).isEmpty)
        for symbol in items.map(\.symbol) + GlobalSearchActionLogic.recentClears(context).map(\.symbol) + ["clock"] {
            #expect(TranscriberGlyphTranslation.descriptor(for: symbol) != nil, "\(symbol) has no glyph")
        }
    }

    @Test("A preview offers copy and back; a failed refresh cannot copy")
    func previewActions() {
        let items = GlobalSearchActionLogic.primary(.init(isPreviewing: true, canCopyPreview: false))
        #expect(items.map(\.id) == [.copyText, .backToResults])
        #expect(items.first?.isEnabled == false)
    }

    @Test("Scope and date pages check the current choice; the People list has no dates")
    func filterPages() {
        let context = GlobalSearchActionContext(scope: .people, period: .week)
        let scopes = GlobalSearchActionLogic.scopes(context)
        #expect(scopes.count == GlobalSearchScope.options.count)
        #expect(scopes.first { $0.id == .scope(.people) }?.mark == .on)
        #expect(scopes.filter { $0.mark == .on }.count == 1)
        #expect(scopes.first { $0.id == .scope(.people) }?.symbol == GlobalSearchScope.people.symbol)

        let periods = GlobalSearchActionLogic.periods(context)
        #expect(periods.count == GlobalSearchPeriod.allCases.count)
        #expect(periods.first { $0.id == .period(.week) }?.mark == .on)
        #expect(GlobalSearchActionLogic.periods(.init(showsPeopleList: true)).isEmpty)
        #expect(GlobalSearchActionLogic.periods(.init(showsPeopleList: true, hasPerson: true)).count == 4)
    }

    @Test("The panel moves, opens and closes from the arrows, Return and Escape; Command-K toggles the actions")
    func keys() {
        #expect(GlobalSearchKeyLogic.outcome(for: .moveUp) == .move(-1))
        #expect(GlobalSearchKeyLogic.outcome(for: .moveDown) == .move(1))
        #expect(GlobalSearchKeyLogic.outcome(for: .activate) == .open)
        #expect(GlobalSearchKeyLogic.outcome(for: .escape) == .escape)
        #expect(GlobalSearchKeyLogic.outcome(for: .shortcut(GlobalSearchShortcuts.actions)) == .toggleActions)
        let other = TranscriberShortcut("e", .command)
        #expect(GlobalSearchKeyLogic.outcome(for: .shortcut(other)) == .action(other))
    }

    @Test("The panel keys are free in the app menu")
    @MainActor func keysAvoidTheMenuBar() {
        let menu = AppDelegate().standardMenus().mainMenu
        for shortcut in GlobalSearchShortcuts.listShortcuts {
            #expect(!shortcut.isOwned(by: menu), "\(shortcut.label) belongs to a menu item")
        }
    }

    @Test("A bounded action panel keeps its filter and footer and only its list scrolls")
    func boundedActionPanel() {
        // At the short 291 point panel the open action panel has 184 points between header and footer.
        #expect(GlobalSearchPanelLayout.actionPanelMaximumHeight(panelHeight: 291) == 184)
        let cap = TranscriberActionPanelLogic.listHeight(
            maximumHeight: 184, showsFilterField: true, hasBackRow: false,
            hasPreview: false, footerReserved: 0)
        #expect(cap == 149)
        #expect(cap < TranscriberListMetrics.actionPanelScrollCap)
        let withFooter = TranscriberActionPanelLogic.listHeight(
            maximumHeight: 184, showsFilterField: true, hasBackRow: true,
            hasPreview: false, footerReserved: TranscriberListMetrics.actionPanelFooterHeight + 1)
        #expect(withFooter < cap && withFooter >= TranscriberListMetrics.minimumActionPanelListHeight)
        // Without a bound the shared scroll cap is unchanged for every existing caller.
        #expect(TranscriberActionPanelLogic.listHeight(
            maximumHeight: nil, showsFilterField: true, hasBackRow: false,
            hasPreview: false, footerReserved: 0) == TranscriberListMetrics.actionPanelScrollCap)
    }

    /// Guards what VoiceOver reads at the panel itself: a result, a result whose count
    /// column folded away, a recent search and a recent meeting.
    @Test("VoiceOver reads a result, a folded result, a recent search and a recent meeting")
    @MainActor func voiceOverReadsRows() async throws {
        func day(_ number: Int) -> Date {
            Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: number, hour: 9, minute: 53))
                ?? Date(timeIntervalSince1970: 0)
        }
        let now = day(10)
        let storeURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("transcriber-search-vo-test-\(UUID().uuidString).db")
        let store = DictationStore(databaseURL: storeURL)
        try store.migrateIfNeeded()
        let controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: FileManager.default.temporaryDirectory, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: makeTestConfigStore())
        let result = GlobalSearchResult(kind: .meeting, sourceID: "1", date: day(9),
                                        title: "Halvik launch standup",
                                        excerpt: "… the store page reuses the Quillet screenshot frame.",
                                        appName: "", bundleID: "", mediaAvailable: false, matchCount: 2)
        func probe(_ view: AnyView, width: CGFloat, height: CGFloat) async -> RenderedViewProbe<AnyView> {
            let probe = RenderedViewProbe(view, width: width, height: height)
            await probe.settle(16, milliseconds: 25)
            return probe
        }
        // A result at the full width reads its title, excerpt, count and day.
        let full = await probe(AnyView(
            GlobalSearchPanel(controller: controller, appState: controller.appState, initialText: "Quillet")
                .environment(\.globalSearchRenderState, GlobalSearchRenderState(results: [result]))
                .environment(\.meetingsTodayNow, now)), width: 700, height: 620)
        defer { full.close() }
        let fullSpoken = full.strings.joined(separator: " ")
        #expect(fullSpoken.contains("Halvik launch standup"), "\(fullSpoken)")
        #expect(fullSpoken.contains("store page reuses"), "\(fullSpoken)")
        #expect(fullSpoken.contains("2 matches"), "\(fullSpoken)")
        #expect(fullSpoken.contains("09.12.2026"), "\(fullSpoken)")
        // A result in a narrow panel folds the count column away and still reads it,
        // with the day moved to its second line.
        let folded = await probe(AnyView(
            GlobalSearchPanel(controller: controller, appState: controller.appState, initialText: "Quillet",
                              containerSize: CGSize(width: 440, height: 660))
                .environment(\.globalSearchRenderState, GlobalSearchRenderState(results: [result]))
                .environment(\.meetingsTodayNow, now)), width: 440, height: 620)
        defer { folded.close() }
        let foldedSpoken = folded.strings.joined(separator: " ")
        #expect(foldedSpoken.contains("Halvik launch standup"), "\(foldedSpoken)")
        #expect(foldedSpoken.contains("store page reuses"), "\(foldedSpoken)")
        #expect(foldedSpoken.contains("2 matches"), "\(foldedSpoken)")
        #expect(foldedSpoken.contains("09.12.2026"), "\(foldedSpoken)")
        // A recent search reads its words and day, a recent meeting its title, folder,
        // length and day.
        let suite = "global-search-vo-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        var recents = GlobalSearchRecentsStore(defaults: defaults, isPrivate: { false })
        let folderID = try store.createFolder(name: "Client projects")
        let meetingID = try store.insertMeeting(title: "Zorvane quarterly planning", calendarEventID: nil,
                                                startTime: day(10), endTime: day(10).addingTimeInterval(1_500),
                                                rawTranscript: "", formattedNotes: "", micAudioPath: nil,
                                                systemAudioPath: nil, folderID: folderID)
        recents.now = { day(10) }
        recents.recordSearch("Quillet")
        recents.now = { day(9) }
        recents.recordSearch("release note")
        recents.now = { day(10) }
        recents.recordMeeting(meetingID)
        controller.globalSearchRecents = recents
        let recent = await probe(AnyView(
            GlobalSearchPanel(controller: controller, appState: controller.appState)
                .environment(\.meetingsTodayNow, now)), width: 700, height: 620)
        defer { recent.close() }
        let searchNode = try #require(recent.node(containing: "release note"))
        #expect(searchNode.text.joined(separator: " ").contains("09.12.2026"), "\(searchNode.text.joined(separator: " "))")
        let todayNode = try #require(recent.node(containing: "Quillet"))
        #expect(todayNode.text.joined(separator: " ").contains(SearchCopy.Row.today), "\(todayNode.text.joined(separator: " "))")
        let meetingNode = try #require(recent.node(containing: "Zorvane quarterly planning"))
        let meetingSpoken = meetingNode.text.joined(separator: " ")
        #expect(meetingSpoken.contains("Client projects"), "\(meetingSpoken)")
        #expect(meetingSpoken.contains("25m"), "\(meetingSpoken)")
        #expect(meetingSpoken.contains(SearchCopy.Row.today), "\(meetingSpoken)")
    }

    @Test("Arrows and Return stay with the search field, and a suspended monitor stands aside")
    func focusRules() {
        #expect(GlobalSearchFocusLogic.routesListKey(fieldFocused: true, composing: false))
        #expect(!GlobalSearchFocusLogic.routesListKey(fieldFocused: true, composing: true))
        #expect(!GlobalSearchFocusLogic.routesListKey(fieldFocused: false, composing: false))
        #expect(TranscriberKeyMonitor.isActive(true, suspended: false))
        #expect(!TranscriberKeyMonitor.isActive(true, suspended: true))
        #expect(!TranscriberKeyMonitor.isActive(false, suspended: false))
    }
}

// MARK: - 5. LAYOUT
@Suite("Global search layout")
struct GlobalSearchLayoutTests {
    /// Guards a panel that reaches past a small or a zoomed window, or that stops following a wide one.
    @Test("From 520 by 600 to 1920 points at every zoom step the panel stays inside its window",
          arguments: [CGFloat(1), 1.5, 2], [CGSize(width: 520, height: 600), CGSize(width: 800, height: 700),
                                            CGSize(width: 1000, height: 700), CGSize(width: 1120, height: 660),
                                            CGSize(width: 1920, height: 1200)])
    @MainActor func staysInside(factor: CGFloat, window: CGSize) {
        let side = GlobalSearchTransition.sideInset(windowWidth: window.width, factor: factor)
        #expect(side >= 16 * factor && side <= 24 * factor)
        let room = CGSize(width: window.width - 2 * side,
                          height: window.height - GlobalSearchTransition.topInset * factor - side)
        let width = min(GlobalSearchPanelLayout.width * factor, room.width)
        #expect(width > 0 && width + 2 * side <= window.width)
        let height = GlobalSearchPanelLayout.drawnHeight(content: GlobalSearchPanelLayout.maximumHeight, zoom: factor,
                                                         available: room.height, inWindow: true)
        #expect(height + GlobalSearchTransition.topInset * factor + side <= window.height)
    }

    /// Guards a panel centred in the window beside a sidebar and not over
    /// the content. The sidebar widths are the dashboard's own at every form.
    @Test("The panel centres over the content beside the sidebar, inside the page gutter")
    @MainActor func panelCentresOverContent() {
        func leading(_ window: CGFloat, _ sidebar: CGFloat, _ panel: CGFloat) -> CGFloat {
            GlobalSearchTransition.panelLeading(windowWidth: window, sidebarWidth: sidebar, panelWidth: panel, factor: 1)
        }
        // Wide sidebar: 196 beside the content, the panel centred over what is left.
        let wide = DashboardWindowLayout.inlineWidth(for: .inline, factor: 1)
        #expect(abs(leading(1120, wide, 680) - 318.5) < 0.001)
        // Narrow rail, and no sidebar at all.
        let rail = DashboardWindowLayout.inlineWidth(for: .rail, factor: 1)
        #expect(abs(leading(1120, rail, 680) - 254.5) < 0.001)
        #expect(abs(leading(1120, 0, 680) - 220) < 0.001)
        // The smallest window clamps to the gutter at both sides and still holds the panel.
        let gutter = GlobalSearchTransition.sideInset(windowWidth: 520, factor: 1)
        let narrowPanel = 520 - 2 * gutter
        #expect(abs(leading(520, wide, narrowPanel) - gutter) < 0.001)
        #expect(leading(520, wide, narrowPanel) + narrowPanel + gutter <= 520 + 0.001)
        // A wide window keeps the gutter at the far side too.
        #expect(leading(1920, wide, 680) + 680 + GlobalSearchTransition.sideInset(windowWidth: 1920, factor: 1) <= 1920)
    }

    /// Guards a panel drawn centred in the window, measured on screen in the whole dashboard, so
    /// a sidebar model that never reaches the overlay shows here.
    /// The search field stands a fixed way inside the panel's leading edge at every
    /// sidebar form, so the shifts between forms are the panel's own.
    @Test("The drawn panel follows the sidebar wide, narrow and hidden")
    @MainActor func drawnPanelFollowsSidebar() async throws {
        let store = try makePanelStore()
        let controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: FileManager.default.temporaryDirectory, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: makeTestConfigStore())
        controller.appState.globalSearchPresented = true
        func fieldLeading(_ view: some View) async -> CGFloat {
            let probe = RenderedViewProbe(view, width: 1120, height: 660)
            await probe.settle(16, milliseconds: 25)
            defer { probe.close() }
            guard let field = probe.node(containing: "Search meetings and dictations") else { return -1 }
            return field.frame.minX - probe.window.frame.minX
        }
        func dashboard(_ sidebar: DashboardSidebarPresentation) -> DashboardRootView {
            DashboardRootView(appState: controller.appState, controller: controller, sidebarPresentation: sidebar)
        }
        let wideX = await fieldLeading(dashboard(DashboardSidebarPresentation()))
        let narrow = DashboardSidebarPresentation()
        narrow.toggle()
        let narrowX = await fieldLeading(dashboard(narrow))
        let hidden = DashboardSidebarPresentation()
        hidden.update(isHidden: true)
        // The dashboard hides its sidebar in a narrow window alone, so this form stands by itself.
        let hiddenX = await fieldLeading(GlobalSearchOverlay(controller: controller, appState: controller.appState,
                                                             sidebar: hidden))
        #expect(wideX > 0 && narrowX > 0 && hiddenX > 0, "wide \(wideX), narrow \(narrowX), hidden \(hiddenX)")
        // Half the sidebar edge moves a centred panel by half of it.
        #expect(abs((wideX - hiddenX) - 98.5) < 2, "wide-hidden \(wideX - hiddenX)")
        #expect(abs((narrowX - hiddenX) - 34.5) < 2, "narrow-hidden \(narrowX - hiddenX)")
    }

    private func makePanelStore() throws -> DictationStore {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("transcriber-panel-frame-test-\(UUID().uuidString).db")
        let store = DictationStore(databaseURL: url)
        try store.migrateIfNeeded()
        return store
    }

    @Test("The count column folds first, then the date moves down, then the foot keeps the keys alone")
    func foldingOrder() {
        #expect(GlobalSearchRowShape.forPanel(width: 680) == .full)
        #expect(GlobalSearchRowShape.forPanel(width: GlobalSearchPanelLayout.countColumnLeastWidth) == .full)
        #expect(GlobalSearchRowShape.forPanel(width: GlobalSearchPanelLayout.countColumnLeastWidth - 1) == .withoutCount)
        #expect(GlobalSearchRowShape.forPanel(width: GlobalSearchPanelLayout.dateColumnLeastWidth - 1) == .dateBelow)
        #expect(GlobalSearchPanelLayout.countColumnLeastWidth > GlobalSearchPanelLayout.dateColumnLeastWidth)
        #expect(GlobalSearchPanelLayout.footCountLeastWidth <= GlobalSearchPanelLayout.dateColumnLeastWidth)
    }

    /// Guards a shape chosen by number alone. Drawn rows at the three panel widths the
    /// thresholds divide at keep a long title whole while a column still stands beside
    /// it, and the same row drawn full at the narrow width is cut, so the check bites.
    @Test("Drawn rows at the three shapes keep their title whole beside the columns that stand")
    @MainActor func drawnRowsFoldWhole() throws {
        func natural(_ text: String, size: CGFloat, weight: NSFont.Weight) -> CGFloat {
            ceil((text as NSString).size(withAttributes: [.font: AppFonts.font(size: size, weight: weight)]).width)
        }
        func letters(_ letter: String, target: CGFloat, size: CGFloat, weight: NSFont.Weight) -> String {
            var text = ""
            while natural(text, size: size, weight: weight) < target { text += letter }
            return text
        }
        let dateWidth = TranscriberListColumn.date.width()
        let countWidth = TranscriberListColumn.matchCount.width()
        // The words start past the row inset, the glyph box and their gap.
        let textStart: CGFloat = 35
        func columnsStart(_ shape: GlobalSearchRowShape, panelWidth: CGFloat) -> CGFloat {
            let rowWidth = panelWidth - 12
            switch shape {
            case .full: return rowWidth - 10 - dateWidth - 8 - countWidth
            case .withoutCount: return rowWidth - 10 - dateWidth
            case .dateBelow: return rowWidth - 10
            }
        }
        // Long enough to be cut if the count column still stood at 519 points, short
        // enough to stand whole at every shape the thresholds choose.
        let target = columnsStart(.full, panelWidth: 519) - textStart + 24
        let title = letters("x", target: target, size: 13, weight: .semibold)
        let excerpt = letters("y", target: target, size: 13, weight: .regular)
        var result = SearchFixture.result(.meeting, title: title, excerpt: excerpt, app: "")
        result.matchCount = 2
        func drawn(_ shape: GlobalSearchRowShape, panelWidth: CGFloat) throws -> (pixels: [UInt8], width: Int, height: Int) {
            let row = GlobalSearchRowLogic.row(for: result, shape: shape, now: SearchFixture.morning,
                                               calendar: SearchFixture.calendar)
            let view = TranscriberListRow(icon: row.icon, title: row.title, subtitle: row.subtitle,
                subtitleBelowTitle: true, accessories: row.accessories, rowHeight: GlobalSearchPanelLayout.rowHeight,
                titleWeight: .semibold, belowLineSize: TranscriberListMetrics.titleSize,
                isSelected: false, onSelect: {}, onActivate: {}).frame(width: panelWidth - 12)
            let renderer = ImageRenderer(content: view)
            renderer.scale = 2
            let image = try #require(renderer.cgImage)
            return (try #require(Self.rgba(image)), image.width, image.height)
        }
        func inkEnd(_ drawn: (pixels: [UInt8], width: Int, height: Int), yRange: Range<Int>, beforeX: Int) -> Int {
            for x in stride(from: min(beforeX, drawn.width) - 1, through: 0, by: -1)
            where yRange.contains(where: { y in y < drawn.height && drawn.pixels[(y * drawn.width + x) * 4 + 3] > 96 }) {
                return x
            }
            return -1
        }
        func inkCount(_ drawn: (pixels: [UInt8], width: Int, height: Int), xRange: Range<Int>) -> Int {
            var count = 0
            for y in 0..<drawn.height {
                for x in xRange where x < drawn.width && drawn.pixels[(y * drawn.width + x) * 4 + 3] > 96 { count += 1 }
            }
            return count
        }
        let titleNatural = natural(title, size: 13, weight: .semibold)
        let excerptNatural = natural(excerpt, size: 13, weight: .regular)
        var derivedNarrow: [UInt8]?
        for panelWidth in [CGFloat(680), 519, 419] {
            let shape = GlobalSearchRowShape.forPanel(width: panelWidth)
            let start = columnsStart(shape, panelWidth: panelWidth)
            let proof = try drawn(shape, panelWidth: panelWidth)
            if panelWidth == 519 { derivedNarrow = proof.pixels }
            let titleEnd = inkEnd(proof, yRange: 0..<44, beforeX: Int(start * 2))
            #expect(titleEnd >= Int((textStart + titleNatural - 4) * 2),
                    "title cut at \(panelWidth) in shape \(shape): ink to \(titleEnd), whole to \((textStart + titleNatural) * 2)")
            if shape != .dateBelow {
                let excerptRow = GlobalSearchRowLogic.row(for: result, shape: shape, now: SearchFixture.morning,
                                                          calendar: SearchFixture.calendar)
                let excerptNatural = natural(excerptRow.subtitle, size: 13, weight: .regular)
                let excerptEnd = inkEnd(proof, yRange: 44..<proof.height, beforeX: Int(start * 2))
                #expect(excerptEnd >= Int((textStart + excerptNatural - 4) * 2),
                        "excerpt cut at \(panelWidth) in shape \(shape): ink to \(excerptEnd), whole to \((textStart + excerptNatural) * 2)")
            }
            // The count column stands at the wide width.
            let countRegion = Int((panelWidth - 12 - 10 - dateWidth - 8 - countWidth) * 2)..<Int((panelWidth - 12 - 10 - dateWidth - 8) * 2)
            if shape == .full {
                #expect(inkCount(proof, xRange: countRegion) > 0, "no count column drawn at \(panelWidth)")
            }
        }
        // The same row drawn full at the narrow width is cut, so the checks above bite,
        // and the derived drawing differs from it: the column has folded away.
        #expect(titleNatural > columnsStart(.full, panelWidth: 519) - textStart)
        #expect(excerptNatural < columnsStart(.withoutCount, panelWidth: 519) - textStart)
        let forced = try drawn(.full, panelWidth: 519)
        #expect(derivedNarrow != nil && derivedNarrow != forced.pixels, "the narrow row drew as the full row")
        let forcedStart = columnsStart(.full, panelWidth: 519)
        let forcedEnd = inkEnd(forced, yRange: 0..<44, beforeX: Int(forcedStart * 2))
        #expect(forcedEnd < Int((textStart + titleNatural - 4) * 2), "forced full row at 519 was not cut, ink to \(forcedEnd)")
    }

    private static func rgba(_ image: CGImage) -> [UInt8]? {
        let width = image.width
        let height = image.height
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        let drawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(data: buffer.baseAddress, width: width, height: height,
                                          bitsPerComponent: 8, bytesPerRow: width * 4,
                                          space: CGColorSpaceCreateDeviceRGB(),
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        return drawn ? pixels : nil
    }

    @Test("The recent lists stand under their titles, and the panel holds them with the kinds")
    func recentSizes() {
        // Three searches of 32 and four meetings of 44, each list under a title of 27.
        let edges = GlobalSearchPanelLayout.recentEdges(searches: 3, meetings: 4)
        #expect(edges.count == 7)
        let firstEdge: CGFloat = 4 + 27 + 32
        #expect(edges.first == firstEdge)
        let lists: CGFloat = 4 + 2 * 27 + 3 * 32 + 4 * 44
        #expect(edges.last == lists)
        // A list with nothing in it has no title.
        #expect(GlobalSearchPanelLayout.recentEdges(searches: 0, meetings: 1) == [4 + 27 + 44])
        let both = GlobalSearchPanelLayout.recentHeight(searches: 3, meetings: 4, startBlock: 100)
        let around: CGFloat = 56 + 38 + 100 + 8
        #expect(both == lists + around)
        #expect(GlobalSearchPanelLayout.recentHeight(searches: 3, meetings: 4, startBlock: 400)
                    == GlobalSearchPanelLayout.maximumHeight)
        #expect(GlobalSearchPanelLayout.recentHeight(searches: 1, meetings: 0, startBlock: 0)
                    == GlobalSearchPanelLayout.minimumHeight)
    }

    /// Guards a row choice or a recent list that slides or resizes with an animation.
    @Test("Only the panel's fade animates, and not at all with Reduce Motion")
    func nothingElseMoves() throws {
        #expect(GlobalSearchTransition.animation(reduceMotion: true) == nil)
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("sources/native-app/global-search-panel.swift")
        let panel = try String(contentsOf: file, encoding: .utf8)
        #expect(panel.components(separatedBy: ".animation(GlobalSearchTransition.animation(").count == 2)
        #expect(!panel.contains("withAnimation"))
    }
}
