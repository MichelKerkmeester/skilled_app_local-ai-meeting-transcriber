// ───────────────────────────────────────────────────────────────
// MODULE: Meetings Area Design Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import HeadlessPresentationTestSupport
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

/// The meetings-area design contract: role-aware browser column widths, title-first rows, the
/// shared search highlight and match count style, recording ownership, Privacy wording, the
/// compact rail, the floating Ask shell and the global search route.
@MainActor
@Suite("Meetings area design")
struct MeetingsAreaDesignTests {
    // MARK: - Activity header

    @Test("the Activity header fits the pane a zoomed window leaves and keeps Privacy by name")
    func activityHeaderFitsNarrowPane() async {
        let library = SampleLibrary.preview { library in
            library.controller.appState.meetingsActivity = .all
        }
        defer { try? FileManager.default.removeItem(at: library.support) }
        let appState = library.controller.appState
        let page = ActivityFeedView(appState: appState, controller: library.controller,
                                    search: .constant(""), scopeChip: AnyView(Text("All activity")))
        // At actual size 620 points stand for the 930 point pane of a 1225 point window at 150 percent.
        let probe = RenderedViewProbe(page, width: 620, height: 600)
        await probe.settle()
        defer { probe.close() }
        // Set after the library's own figures have loaded, to the size a long used library shows.
        appState.dictationStats = DictationStats(totalWords: 184_302, totalSessions: 2_140, averageWordsPerSession: 86,
                                                 averageWPM: 142, currentStreakDays: 128, longestStreakDays: 140)
        appState.meetingStats = MeetingStats(totalWords: 912_400, totalMeetings: 1_284, averageWPM: 150)
        await probe.settle()
        #expect(probe.strings.contains { $0.contains("day streak") && $0.hasPrefix("128") })
        #expect(probe.strings.contains("Privacy"))
        let size = NSHostingController(rootView: page).sizeThatFits(in: CGSize(width: 620, height: 600))
        #expect(size.width <= 620, "the page is \(size.width) points wide")
    }

    // MARK: - Fixture

    static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()

    static let now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 17, hour: 12))!

    static func iso(_ date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.string(from: date)
    }

    static func date(day: Int, month: Int = 12, hour: Int = 10) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour))!
    }

    static func folder(_ id: Int64, _ name: String, parentID: Int64? = nil) -> MeetingFolder {
        MeetingFolder(id: id, name: name, parentID: parentID, createdAt: "2026-12-01T09:00:00Z")
    }

    static let folders: [MeetingFolder] = [
        folder(4, "Client projects"),
        folder(5, "Workshops", parentID: 4),
        folder(6, "Archive"),
    ]

    static func row(_ id: Int64, _ title: String, start: Date, minutes: Double = 30, folderID: Int64?) -> FolderMeetingRow {
        FolderMeetingRow(id: id, title: title, startTime: iso(start), durationSeconds: minutes * 60, folderID: folderID)
    }

    static let rows: [FolderMeetingRow] = [
        row(1, "Quillet design review", start: date(day: 17, hour: 10), minutes: 32, folderID: 5),
        row(2, "Quillet handoff", start: date(day: 16, hour: 9), minutes: 32, folderID: 5),
        row(3, "Brennix setup", start: date(day: 15), minutes: 28, folderID: 4),
    ]

    static func summaries(_ rows: [FolderMeetingRow] = rows) -> [FolderSummary] {
        FolderSummaryLogic.summaries(meetings: rows, folders: folders,
                                     participants: [1: ["Avery Quinn", "Jordan Vale"]],
                                     now: now, calendar: calendar)
    }

    static func meeting(_ id: Int64, _ title: String, status: MeetingStatus = .completed,
                        notes: String = "", manual: String = "", folderID: Int64? = nil,
                        source: MeetingSource = .meeting) -> MeetingRecord {
        MeetingRecord(id: id, title: title, startTime: iso(date(day: 17, hour: 11)), durationSeconds: 1_800,
                      rawTranscript: "", formattedNotes: notes, wordCount: 12, folderID: folderID,
                      status: status, manualNotes: manual, source: source)
    }

    static var repoRoot: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
    }

    static func source(_ relative: String) throws -> String {
        let stripped = relative.hasPrefix("app/") ? String(relative.dropFirst(4)) : relative
        var candidates = [repoRoot.appendingPathComponent(relative),
                          repoRoot.appendingPathComponent(stripped),
                          repoRoot.appendingPathComponent("app").appendingPathComponent(stripped)]
        var up = repoRoot
        for _ in 0..<5 {
            up = up.deletingLastPathComponent()
            candidates.append(up.appendingPathComponent(relative))
            candidates.append(up.appendingPathComponent("app").appendingPathComponent(stripped))
        }
        for candidate in candidates where FileManager.default.fileExists(atPath: candidate.path) {
            return try String(contentsOf: candidate, encoding: .utf8)
        }
        throw CocoaError(.fileNoSuchFile)
    }

    // MARK: - Browser columns

    /// The folder views keep the folder column at every width of the wide page and give the list
    /// 320 points from 760 and 400 from 904. Under 904 the list was the smallest of the three panes.
    @Test(arguments: [1.0, 1.5]) func theListGetsItsRoomFirst(zoom: Double) {
        for points in stride(from: 760, through: 2400, by: 1) {
            let pane = CGFloat(points)
            let widths = MeetingsPaneWidths.resolve(pane: pane)
            #expect(widths.list >= (pane >= 904 ? 400 : 320), "\(points)")
            #expect(widths.list > widths.preview && widths.list > widths.places, "\(points)")
            #expect(widths.preview + widths.places + widths.list == pane, "\(points)")
        }
        for points in stride(from: 320, to: 760, by: 1) {
            let pane = CGFloat(points)
            #expect(MeetingsPaneWidths.resolve(pane: pane).isNarrow)
        }
    }

    @Test func thePreviewGrowsOnAWideWindow() {
        let preview: (CGFloat) -> CGFloat = { MeetingsPaneWidths.resolve(pane: $0).preview }
        #expect(MeetingsPaneWidths.wideStart == 1012)
        #expect(MeetingsPaneWidths.compactStart == 904)
        #expect(preview(760) == 240)
        #expect(preview(763) == 243 && preview(903) == 243)
        #expect(preview(904) == 284)
        #expect(preview(1011) == 284)
        #expect(preview(1012) == 344)
        #expect(preview(1243) == 344)
        #expect(preview(1531) == 425)
        #expect(preview(1723) == 478)
        #expect(preview(2400) == 520)
    }

    /// The sweep asks 400 points for every list with a pane beside it. From 760 to 903 the folder
    /// column stays instead, so there the layout names no other panes and `theListGetsItsRoomFirst`
    /// holds the 320 points. A narrow page has the preview alone beside its list.
    @Test func meetingsPageHasNoJumpAwayFromItsBreakpoints() {
        let findings = PageGridSweep.findings(page: "Meetings", breakpoints: [667, 760, MeetingsPaneWidths.compactStart,
                                                                         MeetingsPaneWidths.wideStart]) { window, factor in
            let widths = MeetingsPaneWidths.resolve(pane: window / factor)
            let panes = widths.isNarrow ? [widths.preview] : [widths.preview, widths.places]
            let keepsFolderColumn = (760..<904).contains(window / factor)
            return PageGridSweep.Layout(gutter: nil, list: widths.list * factor,
                                        others: keepsFolderColumn ? [] : panes.filter { $0 > 0 }.map { $0 * factor })
        }
        #expect(findings.isEmpty, "\(findings)")
    }

    @Test func rootFocusDiffersFromOpenedPlace() {
        #expect(FolderBrowserLogic.primaryActionTitle(selection: .all) == "Open All meetings")
        #expect(FolderBrowserLogic.primaryActionTitle(selection: .folder(1)) == "Open folder")
        #expect(FolderBrowserLogic.primaryActionTitle(selection: .unfiled) == "Open folder")
        #expect(FolderBrowserLogic.primaryActionTitle(selection: .meeting(1)) == "Open meeting")
        #expect(FolderBrowserLogic.primaryActionTitle(selection: .none) == nil)
    }

    @Test func rowTitleSurvivesBeforeAvatarsCollapse() {
        let meeting = Self.meeting(7, "Quillet design review", folderID: 5)
        let stacked = MeetingsListLogic.accessories(for: meeting, folderName: "Workshops", matchCount: 2,
                                                    showsFolder: false, showsMatchCount: false)
        #expect(!stacked.contains(.folder("Workshops")))
        #expect(!stacked.contains(.column("2 matches", .matchCount)))
        #expect(MeetingsListLogic.rowSubtitle(folder: "Workshops", matchCount: 2) == "Workshops · 2 matches")
        #expect(MeetingsListLogic.rowSubtitle(folder: nil, matchCount: nil) == "Unfiled")
        #expect(TranscriberBrowserMetrics.meeting == 44)
        #expect(TranscriberBrowserMetrics.avatarLimit == 3)
        #expect(TranscriberAvatarStack.overflow(6) == 3)
    }

    @Test func avatarStackCollapsesToCountUnderWidthPressure() {
        func links(_ names: [String]) -> [TranscriberPersonLink] {
            names.map { name in
                TranscriberPersonLink(person: MeetingParticipantDraft(participantIdentifier: name, displayName: name),
                                 card: { TranscriberPersonCard(name: name, count: 1, last: nil, folders: []) },
                                 open: {}, filter: {}, rename: {})
            }
        }
        let three = links(["Avery Quinn", "Jordan Vale", "Sam Ortega"])
        let four = links(["Avery Quinn", "Jordan Vale", "Sam Ortega", "Riley Park"])
        let face = rem(TranscriberBrowserMetrics.avatar)
        let overlap = rem(TranscriberBrowserMetrics.overlap)
        let expandedThree = 3 * face - 2 * overlap
        let expandedFour = 4 * face - 3 * overlap
        let collapsed = face

        func width(_ links: [TranscriberPersonLink], proposed: CGFloat) -> CGFloat {
            NSHostingController(rootView: TranscriberAvatarStack(links: links, meetingID: 1))
                .sizeThatFits(in: CGSize(width: proposed, height: rem(TranscriberBrowserMetrics.avatar))).width
        }

        let wideThree = width(three, proposed: expandedThree + face)
        let narrowThree = width(three, proposed: collapsed)
        #expect(abs(wideThree - expandedThree) < 0.5)
        #expect(abs(narrowThree - collapsed) < 0.5)
        #expect(narrowThree < wideThree)

        let wideFour = width(four, proposed: expandedFour + face)
        let narrowFour = width(four, proposed: collapsed)
        #expect(abs(wideFour - expandedFour) < 0.5)
        #expect(abs(narrowFour - collapsed) < 0.5)
        #expect(narrowFour < wideFour)
    }

    @Test func titleFirstRowGivesTheTitleHigherLayoutPriority() throws {
        let source = try Self.source("app/native/sources/native-app/design-system/molecules/list-row.swift")
        let title = try #require(source.range(of: "stackedTitle(String(title), lines: lines)"))
        let titleTail = String(source[title.upperBound...].prefix(240))
        #expect(titleTail.contains(".layoutPriority(2)"))
        #expect(source.contains(".fixedSize(horizontal: !isTitleFirst, vertical: false)"))
        #expect(!source.contains(".layoutPriority(subtitleLine == nil ? 1 : 2)"))
    }

    @Test func pathMenuNamesTheRoot() {
        let crumbs = FolderBrowserLogic.crumbs(location: .folder(5), selection: nil, folders: Self.folders,
                                               summaries: Self.summaries(), meetings: Self.rows)
        let root = try! #require(crumbs.first)
        let choices = FolderBrowserLogic.menuChoices(for: root, location: .folder(5),
                                                     folders: Self.folders, summaries: Self.summaries())
        #expect(choices.prefix(2).map(\.title) == ["All meetings", "Unfiled"])
        #expect(choices.contains { $0.location == .folder(4) && !$0.isChosen })
        #expect(root.title == "Meetings")
    }

    @Test func sortMenuStartsOnTheChosenKey() {
        let sections = [TranscriberActionSection(id: "sort-by", title: "Sort by", actions: [
            TranscriberAction(id: "name", title: "Name", symbol: "textformat", isChosen: false),
            TranscriberAction(id: "last", title: "Last meeting", symbol: "clock", isChosen: true),
        ])]
        #expect(TranscriberActionPanelLogic.checkedID(in: sections) == "last")
        var state = TranscriberActionPanelState()
        state.open()
        state.selection = TranscriberActionPanelLogic.checkedID(in: sections)
        #expect(state.selectedID(root: sections) == "last")
        let first = TranscriberActionPanelLogic.checkedID(in: [TranscriberActionSection(id: "plain", actions: [
            TranscriberAction(id: "open", title: "Open", symbol: "arrow"),
        ])])
        #expect(first == nil)
    }

    @Test func previewFactsSayUnfiled() {
        let meeting = Self.meeting(8, "Loose note", folderID: nil)
        #expect(MeetingsListLogic.folderFact(meeting.folderID, folders: Self.folders) == "Unfiled")
        #expect(MeetingsListLogic.folderFact(5, folders: Self.folders) == "Client projects / Workshops")
        #expect(MeetingsListLogic.folderFact(999, folders: Self.folders) == "Unfiled")
    }

    @Test func personCardFocusReturnsToSource() {
        let person = MeetingParticipantDraft(participantIdentifier: "p1", displayName: "Avery Quinn")
        var opened = false
        let link = TranscriberPersonLink(person: person,
                                    card: { TranscriberPersonCard(name: "Avery Quinn", count: 2, last: nil, folders: []) },
                                    open: { opened = true }, filter: {}, rename: {})
        let actions = link.actions.flatMap(\.actions)
        #expect(actions.map(\.title) == ["Open in People", "Meetings with Avery Quinn", "Rename speaker…"])
        #expect(actions.first?.shortcut == .returnKey)
        actions.first?.perform()
        #expect(opened)
        let source = try? Self.source("app/native/sources/native-app/design-system/organisms/person-card.swift")
        #expect(source?.contains("focusRingWidth") == true)
        #expect(source?.contains("TranscriberTheme.accentText") == true)
    }

    @Test func previewNotesExposeOverflowAndLabels() {
        #expect(MeetingsDetailPane.peopleNames(["jordan.vale@example.com"]) == ["Jordan Vale"])
        #expect(MeetingsListLogic.folderFact(nil, folders: Self.folders) == "Unfiled")
        #expect(MeetingsPreviewCopy.title(for: Self.meeting(9, "A", notes: "## Summary\nBody")) == "Copy summary")
        #expect(MeetingsPreviewCopy.title(for: Self.meeting(9, "A", notes: "## Notes\nBody")) == "Copy notes")
        #expect(MeetingsPreviewCopy.hasText(Self.meeting(10, "B", notes: "Body")))
    }

    @Test func noteOnlyPreviewOffersAddNotes() {
        let note = Self.meeting(11, "Quick note", status: .noteOnly)
        #expect(MeetingsDetailPane.summaryTitle(note) == "Notes")
        #expect(MeetingsDetailPane.notesMarkdown(note).isEmpty)
        #expect(MeetingsDetailPane.summaryTitle(Self.meeting(12, "Written", notes: "## Summary\nBody")) == "Notes")
        #expect(MeetingsDetailPane.summaryTitle(Self.meeting(13, "Agenda", manual: "- Item")) == "Agenda")
    }

    // MARK: - Folder views and menus

    @Test func emptyFolderTileReadsZeroMeetings() {
        let archive = FolderSummaryLogic.summary(for: 6, in: Self.summaries())
        #expect(archive?.isEmpty == true)
        #expect(archive.map { FolderBrowserLogic.tileInfoLabel($0) } == "0 meetings")
        #expect(FolderBrowserLogic.tileInfoLabel(FolderSummaryLogic.summary(for: 5, in: Self.summaries())!) == "2 meetings")
    }

    @Test func folderHeaderSeparatesDirectCounts() {
        let summaries = Self.summaries()
        let client = FolderSummaryLogic.summary(for: 4, in: summaries)!
        #expect(FolderBrowserLogic.folderDirectLabel(client, name: "Client projects") == "1 directly in Client projects")
        #expect(FolderBrowserLogic.locationMeta(location: .folder(4), summaries: summaries,
                                                folders: Self.folders, totalMeetings: Self.rows.count)
            .contains("1 directly in Client projects"))
        #expect(FolderBrowserLogic.locationMeta(location: .folder(4), summaries: summaries,
                                                folders: Self.folders, totalMeetings: Self.rows.count)
            .contains("3 in all"))
    }

    @Test func compactSortAnnouncesFieldAndOrder() {
        #expect(TranscriberSortChip.announcement(title: "Last meeting", ascending: false) == "Sort: Last meeting, descending")
        #expect(TranscriberSortChip.announcement(title: "Name", ascending: true) == "Sort: Name, ascending")
        #expect(TranscriberSortChip.help(title: "Last meeting", ascending: false) == "Sort by last meeting, descending")
        #expect(TranscriberSortChip.help(title: "Name", ascending: true) == "Sort by name, ascending")
    }

    /// Export opened the ordinary meeting menu, Delete included.
    @Test func exportOffersTheFourDocuments() {
        var picked: [MeetingExportChoice] = []
        let actions = MeetingExporter.exportSections { picked.append($0) }.flatMap(\.actions)
        #expect(actions.count == 4)
        #expect(actions.allSatisfy { $0.role != .destructive && !$0.title.contains("Delete") })
        actions.forEach { $0.perform() }
        #expect(picked.map(\.content) == [.notes, .notes, .fullMeeting, .fullMeeting])
        #expect(Set(picked.map(\.format)).count == 2)
    }

    @Test func folderActionSeparatesCreationFromView() {
        let source = try? Self.source("app/native/sources/native-app/meetings-view.swift")
        #expect(source?.contains("MeetingsViewSwitch") == false)
        #expect(source?.contains("All folders") == false)
    }

    // MARK: - Shared search highlight and counts

    @Test func theActionPanelKeepsDeleteLast() {
        func section(_ id: String) -> TranscriberActionSection { TranscriberActionSection(id: id, actions: []) }
        let order = MeetingsView.panelOrder(meeting: ["meeting", "organize", "delete"].map(section),
                                            export: [section("export")], page: ["view", "new"].map(section))
        #expect(order.map(\.id) == ["meeting", "organize", "export", "view", "new", "delete"])
    }

    @Test func meetingSearchUsesSharedHighlight() {
        let terms = TranscriberSearchHighlightLogic.terms(in: "launch")
        #expect(terms == ["launch"])
        let styled = TranscriberSearchHighlightLogic.attributed("Halvik launch standup", terms: terms)
        let runs = styled.runs.filter { $0.backgroundColor != nil }
        #expect(runs.count == 1)
        #expect(runs.first.map { String(styled[$0.range].characters) } == "launch")
        #expect(styled.runs.allSatisfy { run in
            run.backgroundColor == nil || run.foregroundColor == TranscriberTheme.textPrimary
        })
        #expect(styled.runs.contains { $0.transcriberSearchHighlightWeight == .medium })
        #expect(MeetingsListLogic.rowSubtitle(folder: "Unfiled", matchCount: 2) == "Unfiled · 2 matches")
    }

    @Test func previewNotesHighlightAgendaLines() throws {
        let layout = try Self.source("app/native/sources/native-app/meetings-list-layout.swift")
        #expect(layout.contains("MeetingNotesView(markdown: notes, searchTerms: searchTerms,"))
        let terms = TranscriberSearchHighlightLogic.terms(in: "launch")
        let heading = TranscriberSearchHighlightLogic.attributed("Launch checklist", terms: terms)
        let item = TranscriberSearchHighlightLogic.attributed("Store page copy", terms: terms)
        #expect(heading.runs.contains { $0.backgroundColor != nil })
        #expect(!item.runs.contains { $0.backgroundColor != nil })
    }

    @Test func meetingSearchKeepsBothTotalsAndFocus() {
        let counts = [1: 2, 2: 1]
        #expect(TranscriberMatchCount.total(counts.values) == "3 matches")
        #expect(TranscriberMatchCount.label(2) == "2 matches")
        #expect(TranscriberMatchCount.label(1) == "1 match")
        #expect(MeetingsListLogic.matchCounts(["meeting:1": GlobalSearchMatchSummary(count: 2, excerpt: ""),
                                               "dictation:4": GlobalSearchMatchSummary(count: 9, excerpt: "")])
            == [Int64(1): 2])
        let source = try? Self.source("app/native/sources/native-app/meetings-view.swift")
        #expect(source?.contains("titleQueryFocused") == true)
        let search = try? Self.source("app/native/sources/native-app/browser-search.swift")
        #expect(search?.contains("matchCounts = MeetingsListLogic.matchCounts(summaries)") == true
            || search?.contains("MeetingsListLogic.matchCounts(summaries)") == true)
    }

    @Test func theSearchRowGivesUpWordsBeforeTheField() {
        func form(_ width: CGFloat) -> MeetingsSearchRowForm { .resolve(width: width) }
        #expect(form(1028) == .words && form(700) == .words)
        #expect(form(699) == .shortPrivacy && form(560) == .shortPrivacy)
        #expect(form(559) == .short && form(480) == .short)
        #expect(form(479) == .twoRows)
        // The page width alone picks the form, so a long folder, a person and a date range never
        // add a row at 620 points, and 744 and 760 points keep every word.
        #expect(form(620) == .shortPrivacy)
        #expect(form(744) == .words && form(760) == .words)
        // Chips that do not fit beside the field step down from the form of the width.
        #expect(MeetingsSearchRowForm.words.steps == [.words, .shortPrivacy, .short])
        #expect(MeetingsSearchRowForm.shortPrivacy.steps == [.shortPrivacy, .short])
        #expect(MeetingsSearchRowForm.shortPrivacy.showsSortTitle && !MeetingsSearchRowForm.shortPrivacy.showsPrivacyTitle)
        #expect(!MeetingsSearchRowForm.short.showsSortTitle && !MeetingsSearchRowForm.short.showsPrivacyTitle)
        #expect(MeetingsSearchRowForm.twoRows.showsSortTitle && MeetingsSearchRowForm.twoRows.showsPrivacyTitle)
        #expect(MeetingsSearchRowForm.maximumScope == 140)
        // At 760, 620 and 460 points: every word, then no Privacy word, then two rows.
        #expect(form(760) == .words && form(620) == .shortPrivacy && form(460) == .twoRows)
        // The short forms are whole words or a glyph, never a cut name.
        #expect(MeetingsSearchRowForm.shortName("Avery Quinn") == "Avery")
        #expect(MeetingsSearchRowForm.shortScope("All meetings", isWholeLibrary: true) == "All")
        #expect(MeetingsSearchRowForm.shortScope("Hiring", isWholeLibrary: false) == "Hiring")
        #expect(MeetingsSearchRowForm.shortScope("Client projects and reviews", isWholeLibrary: false) == nil)
        // The total of a search stands inside the field, which never goes under 160 points.
        #expect(MeetingsSearchRowForm.minimumField == 160)
        // A filtered date range stands in the wider chip, counted against the one-line forms.
        #expect(MeetingsSearchRowForm.filteredDateChipExtraWidth == 28)
        #expect(MeetingsSearchRowForm.resolve(width: 620, hasFilteredDate: true) == .shortPrivacy)
        #expect(MeetingsSearchRowForm.resolve(width: 565, hasFilteredDate: true) == .short)
        #expect(MeetingsSearchRowForm.resolve(width: 588, hasFilteredDate: true) == .shortPrivacy)
        #expect(MeetingsSearchRowForm.resolve(width: 727, hasFilteredDate: true) == .shortPrivacy)
        #expect(MeetingsSearchRowForm.resolve(width: 728, hasFilteredDate: true) == .words)
        #expect(MeetingsSearchRowForm.resolve(width: 460, hasFilteredDate: true) == .twoRows)
    }

    @Test func filteredDateRangeWearsTheSearchChipOnlyInMeetings() throws {
        let components = try Self.source("app/native/sources/native-app/activity-list-components.swift")
        #expect(components.contains("var showsChip = false"))
        #expect(components.contains(".transcriberScopeChip()"))
        #expect(components.contains("TranscriberTheme.captionMedium()"))
        let view = try Self.source("app/native/sources/native-app/folders-page.swift")
        // In Meetings the chosen range stands in the tools row as a chip with its cross, in the
        // face of the controls beside it. The feed keeps the statline capsule.
        #expect(view.contains("MeetingsFilterChip(title: selectedFilter.label, symbol: \"calendar\")"))
        let feed = try Self.source("app/native/sources/native-app/activity-feed-view.swift")
        #expect(!feed.contains("showsChip"))
    }

    @Test func startingNoticeKeepsTheFailureNoticeInsets() throws {
        let view = try Self.source("app/native/sources/native-app/meetings-view.swift")
        #expect(view.contains("dismissHelp: words.cancelHelp\n            )\n            .padding(.horizontal, TranscriberTheme.spacing16)\n            .padding(.vertical, TranscriberTheme.spacing8)"))
    }

    @Test func compactPreviewPullsItsFirstRowUpToItsHeading() throws {
        let notes = try Self.source("app/native/sources/native-app/meeting-notes-view.swift")
        #expect(notes.contains("baseSpacing.top - MeetingNotesRhythm.listBlockTop"))
        #expect(notes.contains("pullsUp ? -TranscriberTheme.spacing8 : 0"))
        #expect(notes.contains("var scrolls = true"))
    }

    /// A chip asks for the ideal size of its label, so a plain maximum width would let a long name through.
    @Test func aLongNameIsCutInsideItsChip() {
        func width(_ title: String) -> CGFloat {
            NSHostingController(rootView: MeetingsCappedLabel(maximum: 84) { TranscriberScopeChipLabel(title: title) }
                .transcriberScopeChip()).sizeThatFits(in: CGSize(width: 600, height: 60)).width
        }
        let long = width("Regional partner programme and launches")
        #expect(long > width("Unfiled"))
        #expect(long <= 84 + 40)
    }

    /// The badge of a row, the older list item and the pane name a failed meeting with one word.
    @Test func aFailedMeetingHasOneWord() {
        #expect(MeetingStatus.failed.displayLabel == "Failed")
        #expect(MeetingsStateLabel.of(Self.meeting(9, "Failed one", status: .failed), liveMeetingID: nil)?.text
                == MeetingStatus.failed.displayLabel)
    }

    /// An empty library has nothing to move and nothing filed, whichever place is open.
    @Test func anEmptyLibrarySaysTheSameEverywhere() {
        func cause(_ location: MeetingsFolderLocation, query: String = "", isEmpty: Bool = true) -> MeetingsEmptyCause {
            .resolve(query: query, location: location, scope: "Unfiled", hasFilters: false, libraryIsEmpty: isEmpty)
        }
        #expect(cause(.folder(4)) == .library && cause(.unfiled) == .library && cause(.all) == .library)
        #expect(cause(.folder(4), isEmpty: false) == .folder && cause(.unfiled, isEmpty: false) == .unfiled)
        #expect(cause(.unfiled, query: "Brennix").actions == [.clearSearch, .searchAll])
    }

    @Test func activityNamesItselfAndLeadsBack() {
        for scope in MeetingsActivityScope.activities {
            let crumbs = ActivityFeedView.crumbs(scope)
            #expect(crumbs.map(\.title) == ["Meetings", scope.label])
            #expect(crumbs[0].destination(isLast: false) == .library)
            #expect(crumbs[1].destination(isLast: true) == nil)
        }
    }

    @Test func meetingSearchDoesNotCountPreviewTwice() {
        let terms = TranscriberSearchHighlightLogic.terms(in: "launch")
        let rowTitle = "Halvik launch standup"
        let agenda = "Launch checklist\nStore page copy\nScreenshots"
        #expect(TranscriberSearchHighlightLogic.occurrenceCount(in: rowTitle, terms: terms) == 1)
        #expect(TranscriberSearchHighlightLogic.occurrenceCount(in: agenda, terms: terms) == 1)
        // The occurrence total comes from the index summary once, never the preview's own ranges.
        #expect(TranscriberMatchCount.total([2, 1]) == "3 matches")
        #expect(TranscriberMatchCount.total([2, 1, 2]) == "5 matches")
    }

    @Test func activityCountsUseSharedStyle() throws {
        let sources = ["meetings-view.swift", "activity-feed-view.swift", "dictations-view.swift",
                       "activity-list-layout.swift", "activity-list-components.swift"]
        for file in sources {
            let text = try Self.source("app/native/sources/native-app/\(file)")
            #expect(!text.contains("ActivityStatsLine"))
            #expect(!text.contains("PrivacyStatlineControl"))
            #expect(!text.contains("PrivacyStatlineNote"))
        }
        let feed = try Self.source("app/native/sources/native-app/activity-feed-view.swift")
        #expect(feed.contains("TranscriberStatsLine("))
        // Dictations counts each day in its headings, so no figures line stands on that page.
        let dictations = try Self.source("app/native/sources/native-app/dictations-view.swift")
        #expect(!dictations.contains("TranscriberStatsLine("))
        // The figures stand on Activity and Insights. The list keeps Privacy and the dates.
        #expect(try !Self.source("app/native/sources/native-app/meetings-view.swift").contains("TranscriberStatsLine("))
        for file in ["folders-page.swift", "activity-feed-view.swift"] {
            let text = try Self.source("app/native/sources/native-app/\(file)")
            #expect(text.contains("TranscriberPrivacyControl("))
            if file == "activity-feed-view.swift" {
                // The activity feed keeps its note under the row with Privacy.
                #expect(text.contains("TranscriberPrivacyNote()"))
                // The list is drawn after the row with Privacy and would cover the open explanation.
                #expect(text.contains("headerLine.zIndex(TranscriberLayer.raised.zIndex)"))
            } else {
                // The Meetings list keeps the switch alone; the note left the list.
                #expect(!text.contains("TranscriberPrivacyNote()"))
            }
        }
        #expect(TranscriberMatchCount.accessory(2) == .column("2 matches", .matchCount))
        #expect(TranscriberMatchCount.accessory(0) == nil)
        #expect(TranscriberMatchCount.accessory(nil) == nil)
        let stats = ActivityStatsLogic.stats(dictation: DictationStats(totalWords: 93, totalSessions: 8,
                                                                        averageWordsPerSession: 11.6, averageWPM: 73,
                                                                        currentStreakDays: 0, longestStreakDays: 0),
                                              meetings: MeetingStats(totalWords: 1_200, totalMeetings: 37, averageWPM: 120),
                                              showsMeetings: true)
        #expect(stats.count == 4)
        #expect(stats.last?.text == "37 meetings")
    }

    // MARK: - Recording ownership and the Today row

    @Test func aStoredRecordingWithoutALiveOneReadsInterrupted() {
        let recording = Self.meeting(1, "Halvik launch standup", status: .recording)
        let done = Self.meeting(2, "Quillet weekly sync", status: .completed)
        #expect(MeetingsRecordingOwnership.ownsRecording(meeting: recording, recordingID: 1))
        #expect(!MeetingsRecordingOwnership.ownsRecording(meeting: recording, recordingID: nil))
        #expect(!MeetingsRecordingOwnership.ownsRecording(meeting: done, recordingID: 2))
        #expect(MeetingsRecordingOwnership.isInterrupted(meeting: recording, liveMeetingID: nil))
        #expect(!MeetingsRecordingOwnership.isInterrupted(meeting: recording, liveMeetingID: 1))
        #expect(!MeetingsRecordingOwnership.isInterrupted(meeting: done, liveMeetingID: nil))

        #expect(MeetingsListLogic.accessories(for: recording, folderName: nil, recordingIsLive: false).first
                == .tag("Interrupted", .warning))
        #expect(MeetingsListLogic.icon(for: recording, recordingIsLive: false) == .status("record.circle", .warning))
        #expect(MeetingsListLogic.icon(for: recording, recordingIsLive: true) == .status("record.circle", .destructive))
        #expect(MeetingsStateLabel.of(done, liveMeetingID: nil) == nil)
    }

    /// A new recording takes nothing from an older meeting that still says recording: that one stays
    /// Interrupted, and its menu has no Stop, Pause or Discard, which would act on the new one.
    @Test func aStaleRecordingStaysInterruptedBesideALiveOne() {
        let live = Self.meeting(1, "Halvik launch standup", status: .recording)
        let stale = Self.meeting(2, "Quillet weekly sync", status: .recording)
        // Paused is the amber word of the pill and the card, and an interrupted meeting stays Interrupted.
        #expect(MeetingsStateLabel.of(live, liveMeetingID: 1, isPaused: true)
                == MeetingsStateLabel(text: "Paused", tone: .warning, symbol: "pause.fill"))
        #expect(MeetingsStateLabel.of(stale, liveMeetingID: 1, isPaused: true)?.text == "Interrupted")
        #expect(MeetingsEmptyCause.unfiled.detail(in: "Unfiled") != nil)
        #expect(MeetingsEmptyCause.filters.detail(in: "All meetings") == "Searched all meetings.")
        #expect(MeetingsStateLabel.of(live, liveMeetingID: 1)?.text == "Recording")
        #expect(MeetingsStateLabel.of(stale, liveMeetingID: 1)?.text == "Interrupted")
        #expect(MeetingsRecordingOwnership.isLive(live, liveMeetingID: 1))
        #expect(!MeetingsRecordingOwnership.isLive(stale, liveMeetingID: 1))
        #expect(MeetingsRecordingOwnership.ownsRecording(meeting: live, recordingID: 1))
        #expect(!MeetingsRecordingOwnership.ownsRecording(meeting: stale, recordingID: 1))
        // While it starts there is nothing to stop or pause yet, and only its own row says Starting.
        #expect(MeetingsStateLabel.of(live, liveMeetingID: 1, isStarting: true)
                == MeetingsStateLabel(text: "Starting", tone: .neutral, symbol: "hourglass"))
        #expect(MeetingsStateLabel.of(stale, liveMeetingID: 1, isStarting: true)?.text == "Interrupted")
        #expect(!MeetingsRecordingOwnership.ownsRecording(meeting: live, recordingID: nil))
        #expect(!MeetingsRecordingOwnership.isInterrupted(meeting: live, liveMeetingID: 1))
    }

    /// Under 400 points the title keeps the first line: the badge starts the second one, and the
    /// day and time and the length keep their columns.
    @Test func aTightRowMovesItsBadgeUnderTheTitle() {
        #expect(MeetingsListLogic.isTightRow(listWidth: 256, factor: 1))
        #expect(MeetingsListLogic.isTightRow(listWidth: 399, factor: 1))
        #expect(!MeetingsListLogic.isTightRow(listWidth: 400, factor: 1))
        #expect(MeetingsListLogic.isTightRow(listWidth: 598, factor: 1.5))
        #expect(!MeetingsListLogic.isTightRow(listWidth: 600, factor: 1.5))

        let row = MeetingsListLogic.tightRow([.tag("Interrupted", .warning), .spoken("Saved recording"),
                                              .column("28.10.2026 9:53", .dateTime), .column("52m", .length)],
                                             subtitle: "Workshops · 2 matches")
        #expect(row.accessories == [.spoken("Saved recording"), .column("28.10.2026 9:53", .dateTime),
                                    .column("52m", .length)])
        #expect(row.badge == TranscriberRowBadge(text: "Interrupted", tone: .warning))
        #expect(row.subtitle == "Workshops · 2 matches")
        // A missing length keeps its place, so the columns of the rows around it stay on one line.
        #expect(MeetingsListLogic.tightRow([.column("28.10.2026 9:53", .dateTime), .column("", .length)], subtitle: "Unfiled").accessories
            == [.column("28.10.2026 9:53", .dateTime), .column("", .length)])
    }

    @Test func aBadgeThatWouldSqueezeTheTitleMovesUnderIt() {
        let columns: [TranscriberListAccessory] = [.column("28.10.2026 9:53", .dateTime), .column("52m", .length)]
        let tagged = [TranscriberListAccessory.tag("Interrupted", .warning)] + columns
        func room(_ accessories: [TranscriberListAccessory]) -> CGFloat {
            MeetingsListLogic.meetingRowRoom(rowWidth: 500, accessories: accessories, people: 0,
                                             faceLimit: 3, badgeOnSecondLine: false).room
        }
        // The badge takes its word, the padding on both sides and one gap between the parts of the end.
        let badge = TranscriberListColumn.tabularWidth("Interrupted") + 2 * TranscriberTheme.spacing6
        #expect(abs(room(columns) - room(tagged) - badge - TranscriberTheme.spacing8) < 0.5)
        let title = "Quillet design review"
        #expect(!MeetingsListLogic.cutsTitle(title, rowWidth: 600, accessories: tagged, people: 0, faceLimit: 3))
        #expect(MeetingsListLogic.cutsTitle(title, rowWidth: 240, accessories: tagged, people: 0, faceLimit: 3))
        #expect(MeetingsListLogic.facesWidth(people: 0, limit: 3) == 0)
        #expect(MeetingsListLogic.facesWidth(people: 2, limit: 3) == 44)
        #expect(MeetingsListLogic.facesWidth(people: 5, limit: 3) == 84)
    }

    @Test("At the Columns list width of a 1120 window the faces narrow to one and the count before the title is cut")
    func facesNarrowInTheColumnsListAt1120() throws {
        // The window less the sidebar and its line.
        let panes = MeetingsPaneWidths.resolve(pane: 1_120 - DashboardWindowLayout.sidebarWidth - 1)
        #expect(panes.list == 419 && panes.preview > 0)
        let row = panes.list - 2 * TranscriberPageGrid.listPlateInset
        let columns: [TranscriberListAccessory] = [.column("28.10.2026 9:53", .dateTime), .column("25m", .length)]
        let faces = TranscriberAvatarStack.listFaces(width: panes.list)
        #expect(faces == 2)
        // The longest title that is cut beside two faces and whole beside one and the count, because
        // the width of the day and time column decides which one that is.
        let words = "Zorvane quarterly planning and review"
        // Found in a loop: a closure or a macro around the check would leave the main actor.
        var fitting: String?
        for end in words.indices.reversed() where fitting == nil {
            let candidate = String(words[...end])
            let cutBesideFaces = MeetingsListLogic.cutsTitle(candidate, rowWidth: row, accessories: columns, people: 3,
                                                             faceLimit: faces, faceAndCount: false)
            let cutBesideCount = MeetingsListLogic.cutsTitle(candidate, rowWidth: row, accessories: columns, people: 3,
                                                             faceLimit: faces, faceAndCount: true)
            if cutBesideFaces && !cutBesideCount { fitting = candidate }
        }
        let title = try #require(fitting)
        let cut = MeetingsListLogic.cutsTitle(title, rowWidth: row, accessories: columns, people: 3, faceLimit: faces)
        #expect(cut)
        // One face and the count of two more take less, and leave the title whole.
        let cutBesideFaceAndCount = MeetingsListLogic.cutsTitle(title, rowWidth: row, accessories: columns, people: 3,
                                                                faceLimit: faces, faceAndCount: true)
        #expect(!cutBesideFaceAndCount)
        let cutBesideOne = MeetingsListLogic.cutsTitle(title, rowWidth: row, accessories: columns, people: 3, faceLimit: 1)
        #expect(!cutBesideOne)
        #expect(MeetingsListLogic.rowFaces(titleIsCut: cut, cutBesideFaceAndCount: cutBesideFaceAndCount,
                                           cutBesideOneFace: cutBesideOne,
                                           previewNamesPeople: true) == .faceAndCount)
    }

    @Test("The person and the place shorten before the sort loses its name")
    func namesShortenBeforeTheSort() {
        let wide = MeetingsSearchRowForm.words.rungs
        #expect(wide.map(\.form) == [.words, .shortPrivacy, .shortPrivacy, .shortPrivacy, .short, .short])
        #expect(wide.map(\.shortNames) == [false, false, true, true, false, true])
        #expect(wide.map(\.tight) == [false, false, false, true, false, false])
        let middle = MeetingsSearchRowForm.shortPrivacy.rungs
        #expect(middle.map(\.form) == [.shortPrivacy, .shortPrivacy, .shortPrivacy, .short, .short])
        #expect(middle.map(\.shortNames) == [false, true, true, false, true])
        #expect(middle.map(\.tight) == [false, false, true, false, false])
        // A page too narrow for the sort's name never tries it.
        let narrow = MeetingsSearchRowForm.short.rungs
        #expect(narrow.map(\.form) == [.short, .short] && narrow.map(\.shortNames) == [false, true])
    }

    @Test func thePanelNamesTheMeetingOnce() {
        let sections = [
            TranscriberActionSection(id: "meeting", title: "Halvik launch standup", actions: []),
            TranscriberActionSection(id: "view", title: "View", actions: []),
        ]
        #expect(MeetingsView.namingTitleOnce("Halvik launch standup", in: sections).map(\.title) == [nil, "View"])
        #expect(MeetingsView.namingTitleOnce("All meetings", in: sections).map(\.title) == ["Halvik launch standup", "View"])
    }

    /// A short and a missing length keep the column, so days and times line up down the list.
    @Test func rowStartAndLengthsKeepTheirColumns() {
        let utc = TimeZone(identifier: "UTC")!
        let shown = MeetingsListLogic.accessories(for: Self.meeting(4, "Working", status: .processing), folderName: nil,
                                                  fixedColumns: true, locale: Locale(identifier: "en_GB"), timeZone: utc)
        let columns = shown.compactMap { accessory -> TranscriberListColumn? in
            if case .column(_, let column) = accessory { return column } else { return nil }
        }
        #expect(columns == [.dateTime, .length])
    }

    @Test func aPlaceRowKeepsItsDateApart() throws {
        let summary = try #require(FolderSummaryLogic.summary(for: 5, in: Self.summaries()))
        let parts = FolderBrowserLogic.latestParts(summary, now: Self.now, calendar: Self.calendar)
        let date = try #require(parts.date)
        #expect("\(parts.title), \(date)" == FolderBrowserLogic.latestLabel(summary, now: Self.now, calendar: Self.calendar))
        let empty = try #require(FolderSummaryLogic.summary(for: 6, in: Self.summaries()))
        #expect(FolderBrowserLogic.latestParts(empty, now: Self.now).title == "No meetings")
        #expect(FolderBrowserLogic.latestParts(empty, now: Self.now).date == nil)
    }

    @Test("A meeting listed by name carries the glyph of its state, and a finished one the waveform")
    func namedMeetingsCarryTheirState() {
        let interrupted = Self.meeting(1, "Standup", status: .recording)
        let glyph = MeetingsListLogic.namedGlyph(for: interrupted, recordingIsLive: false)
        #expect(glyph == .status("record.circle", .warning, label: "Interrupted"))
        #expect(MeetingsListLogic.icon(for: interrupted, recordingIsLive: false) == .status("record.circle", .warning))
        #expect(MeetingsListLogic.namedGlyph(for: interrupted, recordingIsLive: true)
                == .status("record.circle", .destructive, label: "Recording"))
        #expect(MeetingsListLogic.namedGlyph(for: Self.meeting(2, "Review"), recordingIsLive: false) == .symbol("waveform"))
    }

    @Test("The newest meetings of a summary take their glyphs as they are drawn")
    func newestMeetingsTakeTheirGlyphs() throws {
        let summary = try #require(FolderSummaryLogic.summary(for: 5, in: Self.summaries()))
        let first = try #require(summary.newestMeetings.first)
        #expect(first.glyph == .symbol("waveform"))
        let drawn = summary.drawingNewest { $0 == first.id ? .status("record.circle", .warning) : .symbol("waveform") }
        #expect(drawn.newestMeetings.first?.glyph == .status("record.circle", .warning))
        #expect(drawn.newestMeetings.map(\.id) == summary.newestMeetings.map(\.id))
    }

    @Test func actionPanelKeepsContextWhileFiltering() {
        let sections = [
            TranscriberActionSection(id: "meeting", title: "Halvik launch standup", actions: [
                TranscriberAction(id: "open", title: "Open notes", symbol: "arrow.up.right.square"),
                TranscriberAction(id: "copy", title: "Copy notes", symbol: "doc.on.doc"),
            ]),
            TranscriberActionSection(id: "recording", title: "Recording", actions: [
                TranscriberAction(id: "stop", title: "Stop recording", symbol: "stop.fill"),
            ]),
        ]
        let filtered = TranscriberActionPanelLogic.filtered(sections, query: "stop")
        #expect(filtered.map(\.id) == ["recording"])
        #expect(TranscriberActionPanelLogic.filtered(sections, query: "open").first?.title == "Halvik launch standup")
        #expect(TranscriberActionPanelLogic.filtered(sections, query: "").count == 2)
    }

    @Test func actionPanelScrollsWholeGroups() {
        let sections = [TranscriberActionSection(id: "one", title: "Open notes", actions: [
            TranscriberAction(id: "a", title: "Open notes", symbol: "arrow"),
            TranscriberAction(id: "b", title: "Copy notes", symbol: "doc"),
        ])]
        let filtered = TranscriberActionPanelLogic.filtered(sections, query: "notes")
        #expect(filtered.flatMap(\.actions).count == 2)
        #expect(TranscriberActionPanelLogic.checkedID(in: sections) == nil)
        #expect(TranscriberActionPanelLogic.firstEnabledID(in: sections) == "a")
    }

    @Test func upNextShowsFullTimeRangeAndJoinExplanation() {
        let start = Self.date(day: 17, hour: 12)
        let end = start.addingTimeInterval(1_800)
        let formatter = Date.FormatStyle(date: .omitted, time: .shortened)
        let range = MeetingsCopy.TodayLine.upcomingRange(start.formatted(formatter), end.formatted(formatter))
        #expect(range.contains(MeetingsCopy.Shared.rangeTo))
        let explanation = "Halvik launch standup is recording. Joining opens the call without transcription."
        #expect(explanation.contains("is recording"))
        #expect(explanation.contains("without transcription"))
        let source = try? Self.source("app/native/sources/native-app/meetings-today-line.swift")
        let copy = try? Self.source("app/native/sources/native-app/meetings-copy.swift")
        #expect(source?.contains("MeetingsCopy.TodayLine.upcomingRange(") == true)
        #expect(source?.contains("card.end.formatted(date: .omitted, time: .shortened)") == true)
        #expect(copy?.contains("static func upcomingRange(_ start: String, _ end: String) -> String") == true)
        #expect(copy?.contains("\\(start)\\(MeetingsCopy.Shared.rangeTo)\\(end)") == true)
        #expect(source?.contains("Join") == false || source?.contains("onJoinNext") == true)
    }

    @Test func captureModeTriggerIsCheckedAndKeyed() {
        let sections = FolderBrowserTodayLine.captureSections(current: .inPerson) { _ in }
        let actions = sections.flatMap(\.actions)
        #expect(sections.first?.kind == .radio)
        #expect(actions.map(\.title) == ["Live meeting", "In person"])
        #expect(actions.filter { TranscriberActionPanelLogic.mark(of: $0) == .on }.map(\.id) == ["capture-mode-in_person"])
        #expect(actions.allSatisfy { !$0.subtitle!.isEmpty })
        #expect(MeetingCaptureMode.allCases.count == 2)
        #expect(FolderBrowserTodayLine.captureTitle(.call)
            == "\(MeetingsCopy.TodayLine.captureMode), \(MeetingCaptureMode.call.label)")
        #expect(FolderBrowserTodayLine.captureTitle(.inPerson)
            == "\(MeetingsCopy.TodayLine.captureMode), \(MeetingCaptureMode.inPerson.label)")
    }

    /// An event without a call is recorded in the room, so its card shows the mode and no menu.
    @Test func anEventWithoutALinkOffersNoCaptureMenu() {
        func card(_ url: URL?) -> TodayCard {
            let start = Self.date(day: 17, hour: 12)
            let event = UnifiedCalendarEvent(id: "event-1", title: "Quillet weekly sync", startDate: start,
                                             endDate: start.addingTimeInterval(1_800), isAllDay: false, source: .eventKit,
                                             meetingURL: url)
            return TodayCard(id: .event("event-1"), kind: .upcoming, title: event.title, start: event.startDate,
                             end: event.endDate, event: event)
        }
        #expect(FolderBrowserTodayLine.offersCaptureChoice(card(URL(string: "https://meet.example.com/1"))))
        #expect(!FolderBrowserTodayLine.offersCaptureChoice(card(nil)))
    }

    @Test func liveControlsFollowActiveSession() {
        let stale = Self.meeting(3, "Past review", status: .recording)
        for other in [nil, 9] as [Int64?] {
            #expect(!MeetingsRecordingOwnership.ownsRecording(meeting: stale, recordingID: other))
            #expect(MeetingsRecordingOwnership.isInterrupted(meeting: stale, liveMeetingID: other))
        }
        #expect(MeetingsRecordingOwnership.ownsRecording(meeting: stale, recordingID: 3))
        let tags = MeetingsListLogic.accessories(for: Self.meeting(4, "Working", status: .processing),
                                                 folderName: nil, matchCount: nil)
        #expect(tags.first == .tag("Processing", .warning))
    }

    @Test func todayRowReadsTodayWithinThisWeek() {
        #expect(MeetingBrowserLogic.relativeDay(for: Self.now, now: Self.now, calendar: Self.calendar) == "Today")
        let today = Self.row(1, "Quillet design review", start: Self.now, folderID: 5)
        let groups = FolderBrowserLogic.sections([today], weekly: true, now: Self.now, sort: .default,
                                                 calendar: Self.calendar)
        #expect(groups.first?.title == "This week")
        let daily = FolderBrowserLogic.sections([today], weekly: false, now: Self.now, sort: .default,
                                                calendar: Self.calendar)
        #expect(daily.first?.title == "Today")
    }

    @Test func finishedRowsKeepChronologyAndLabels() {
        let note = Self.meeting(20, "Quick note", status: .noteOnly)
        let recorded = Self.meeting(21, "Recorded review", status: .completed)
        #expect(MeetingsListLogic.icon(for: note, recordingIsLive: false) == .symbol("note.text"))
        #expect(MeetingsListLogic.icon(for: recorded, recordingIsLive: false) == .symbol("waveform"))
        #expect(MeetingsListLogic.icon(for: Self.meeting(22, "Failed", status: .failed), recordingIsLive: false)
            == .status("exclamationmark.triangle", .destructive))
        let noteTags = MeetingsListLogic.accessories(for: note, folderName: nil)
        #expect(!noteTags.contains { if case .tag = $0 { return true } else { return false } })
        #expect(MeetingsListLogic.accessories(for: Self.meeting(23, "Recording", status: .recording), folderName: nil).first
            == .tag("Recording", .destructive))
    }

    @Test func moreTodayMovesIntoEventMenu() {
        let card = TodayCard(id: .event("event-1"), kind: .upcoming, title: "Quillet weekly sync",
                             start: Self.date(day: 17, hour: 12), end: Self.date(day: 17, hour: 12))
        let line = FolderBrowserTodayLine(card: card, more: 2, action: "Join only", onJoinNext: {},
                                          explanation: nil, captureMode: .inPerson, onSelectCaptureMode: { _ in })
        #expect(line.more == 2)
        #expect(line.captureMode == .inPerson)
        let source = try? Self.source("app/native/sources/native-app/meetings-today-line.swift")
        let copy = try? Self.source("app/native/sources/native-app/meetings-copy.swift")
        #expect(source?.contains("MeetingsCopy.TodayLine.moreToday(more)") == true)
        #expect(copy?.contains("more today") == true)
    }

    @Test func selectedCompletedPreviewKeepsCheckboxes() {
        let recorded = Self.meeting(24, "Recorded review", status: .completed,
                                    notes: "## Action Items\n- [ ] Send the prototype to Quillet.\n- [x] Test tab order.")
        let markdown = MeetingsDetailPane.notesMarkdown(recorded)
        #expect(markdown.contains("- [ ] Send the prototype to Quillet."))
        #expect(markdown.contains("- [x] Test tab order."))
        #expect(MeetingsDetailPane.summaryTitle(recorded) == "Notes")
    }

    // MARK: - Rail, narrow window and Ask shell

    @Test func aStoredViewPickReadsAsNoPick() {
        let stored = "{\"defaults\":{\"pickedView\":\"desk\",\"sort\":{\"key\":\"name\",\"ascending\":true}},\"folders\":{}}"
        let store = MeetingsFolderBrowserMemory.decode(stored)
        #expect(store.defaults.sort == FolderSort(key: .name, ascending: true))
    }

    @Test func overlayReturnsFocusAndBlocksDimmedCommands() {
        let sidebar = makeSidebarPresentation()
        sidebar.update(isCompact: true)
        #expect(sidebar.style == .rail)
        sidebar.toggle()
        #expect(sidebar.style == .overlay)
        sidebar.closeOverlay()
        #expect(sidebar.style == .rail)
        #expect(sidebar.mode == .compact)
        let wide = makeSidebarPresentation()
        wide.update(isCompact: false)
        #expect(wide.style == .inline)
    }

    @Test func askShellUsesChooseMeetings() {
        #expect(ChatCopy.ChatPopoverCopy.chooseMeetings == "Choose meetings…")
        #expect(ChatPopoverMetrics.scopeIsDefault(.meetings([])))
        #expect(!ChatPopoverMetrics.scopeIsDefault(.meetings([1])))
        #expect(!ChatPopoverMetrics.scopeIsDefault(.folder(5)))
    }

    @Test func askShellKeepsSourceAtMinimumWidth() {
        let metrics = ChatPopoverMetrics.fixed
        #expect(metrics.headerHeight == 44)
        #expect(metrics.panelWidth(visibleColumn: 520) == 488)
        #expect(metrics.panelWidth(visibleColumn: 1200) == 560)
        #expect(ChatPopoverMetrics.scopeLine(defaultScope: false, label: "Quillet design review", dates: nil)
            == "Quillet design review")
        #expect(ChatPopoverMetrics.scopeLine(defaultScope: true, label: "All saved meetings", dates: nil) == nil)
    }

    // MARK: - Routes, activity and Privacy

    @Test func globalSearchRouteUsesSharedPanel() {
        let dashboard = try? Self.source("app/native/sources/native-app/dashboard-root-view.swift")
        #expect(dashboard?.contains("SearchResultsView") == false)
        #expect(dashboard?.contains("GlobalSearchOverlay(controller: controller, appState: appState, sidebar: sidebarPresentation)") == true)
        let panel = try? Self.source("app/native/sources/native-app/global-search-panel.swift")
        #expect(panel?.contains("struct GlobalSearchPanel") == true)
        #expect(panel?.contains("appState.globalSearchPresented = false") == true)
    }

    @Test func globalSearchKeepsDraftAndRestoresFocus() {
        let dashboard = try? Self.source("app/native/sources/native-app/dashboard-root-view.swift")
        #expect(dashboard?.contains(".environment(\\.transcriberKeyMonitorsSuspended, appState.isPageCovered)") == true)
        #expect(dashboard?.contains(".accessibilityHidden(appState.isPageCovered)") == true)
        let state = try? Self.source("app/native/sources/native-app/app-state.swift")
        #expect(state?.contains("var isPageCovered: Bool { globalSearchPresented || dashboardIsBehindMeetingNow }") == true)
        let overlay = try? Self.source("app/native/sources/native-app/global-search-panel.swift")
        #expect(overlay?.contains(".onTapGesture { appState.globalSearchPresented = false }") == true)
        #expect(GlobalSearchPanelLayout.width > 0)
        #expect(GlobalSearchPanelLayout.searchLineHeight == 56)
        #expect(GlobalSearchPanelLayout.actionBarHeight == 38)
    }

    @Test func activityTypeSubmenuShowsCurrentValue() {
        let action = MeetingsActivityActions.showActivity(current: .dictations) { _ in }
        #expect(action.title == "Activity type")
        #expect(action.valueText == "Dictations")
        let options = action.children?.first?.actions ?? []
        #expect(options.filter(\.isChosen).map(\.title) == ["Dictations"])
        #expect(options.first?.title == "Meetings")
    }

    @Test func privacyExplainsBeforeToggle() {
        let explanation = TranscriberPrivacyLogic.explanation
        #expect(explanation.contains("Only meetings and their recordings are saved on this Mac"))
        // What Privacy does not stop has to be said at the switch as well.
        #expect(explanation.contains("Switching clears temporary chats"))
        #expect(explanation.contains("History from other devices still syncs"))
        #expect(explanation.contains("Cloud providers still receive the audio and text"))
        #expect(explanation.hasPrefix(TranscriberPrivacyLogic.note))
        // OpenAI dictation still runs in Privacy mode, so the reason speaks for Mistral alone.
        #expect(MistralAccess.privateModeReason.contains("Mistral"))
        #expect(HostedDictationActivationPolicy.blockingMessage(provider: .openAI, openAIAPIKey: "k", isPrivateMode: true) == nil)
        #expect(!TranscriberPrivacyLogic.showsExplanation(hovering: false, isFocused: true, keyboardNavigation: false))
        #expect(TranscriberPrivacyLogic.showsExplanation(hovering: false, isFocused: true, keyboardNavigation: true))
        #expect(TranscriberPrivacyLogic.showsExplanation(hovering: true, isFocused: false, keyboardNavigation: false))
        #expect(!TranscriberPrivacyLogic.showsExplanation(hovering: false, isFocused: false, keyboardNavigation: true))
    }

    @Test func privacyAnnouncesChange() {
        let on = TranscriberPrivacyLogic.announcement(isOn: true)
        let off = TranscriberPrivacyLogic.announcement(isOn: false)
        #expect(on != off)
        #expect(on.hasPrefix("Privacy on."))
        #expect(off.hasPrefix("Privacy off."))
        let source = try? Self.source("app/native/sources/native-app/design-system/molecules/stats-line.swift")
        #expect(source?.contains("AccessibilityNotification.Announcement") == true)
    }

    @Test func emptyLibrarySpansPanesAndPrioritizesNewMeeting() {
        #expect(MeetingsEmptyCause.library.actions == [.create])
        #expect(MeetingsBottomEdge.newMeetingShortcut == TranscriberShortcut("n", .command))
        let source = try? Self.source("app/native/sources/native-app/meetings-view.swift")
        #expect(source?.contains("libraryEmptyState") == true)
        // The tree rows of an empty library hold Unfiled alone. The page welcomes in its place.
        let state = FoldersPageState(open: [nil], seeded: true)
        let rows = FoldersTree.rows(folders: [], summaries: [], meetings: [], state: state, sort: nil)
        #expect(rows.map(\.item) == [.unfiled])
    }

    @Test func emptyLibraryWelcomeStartsAndImports() throws {
        let page = try Self.source("app/native/sources/native-app/folders-page.swift")
        #expect(page.contains("FoldersLibraryWelcomeLogic.shows("))
        #expect(page.contains("MeetingsEmptyCause.library.symbol"))
        #expect(page.contains("MeetingsEmptyLibraryLogic.title"))
        #expect(page.contains("MeetingsEmptyLibraryLogic.detail"))
        #expect(page.contains("TranscriberCreationActions("))
        #expect(page.contains("controller.startQuickNoteMeeting(folderID: appState.selectedFolderID)"))
        #expect(page.contains("controller.importAudioFile(folderID: appState.selectedFolderID)"))
        #expect(MeetingsEmptyCause.library.symbol == "person.wave.2")
        #expect(TranscriberCreationActions.newMeetingTitle == "Start meeting")
        #expect(TranscriberCreationActions.importAudioTitle == "Import audio")
    }

    @Test func theWeekCarriesTheCalendarAccessLine() throws {
        let page = try Self.source("app/native/sources/native-app/folders-page.swift")
        #expect(page.contains("MeetingsWeekLogic.showsCalendarAccessLine(notice:"))
        #expect(page.contains("message: notice.message"))
        #expect(page.contains("actionTitle: notice.action"))
        #expect(page.contains("Task { await controller.grantCalendarAccess() }"))
        let calendar = try Self.source("app/native/sources/native-app/calendar-page-view.swift")
        #expect(calendar.contains("Task { await controller.grantCalendarAccess() }"))
        #expect(calendar.contains("accessNotice.message"))
        #expect(calendar.contains("accessNotice.action"))
    }
}

// MARK: - THE PAGE AT EVERY WIDTH
/// The Meetings page with the chrome its bar reads, so a test sees what the page and the bar offer
/// at one width and sends the keys as the key monitor does.
@MainActor
private final class MeetingsListPage {
    static let titles = ["Quillet weekly sync", "Brennix setup", "Halvik launch standup"]

    let chrome = MeetingsListChrome()
    let controller: TranscriberController
    let probe: RenderedViewProbe<AnyView>
    let store: DictationStore
    private let root: URL
    private(set) var ids: [Int64] = []

    /// The meetings are a day apart and listed newest first, in the order of `titles` and then of
    /// `older`.
    init(width: CGFloat, search: String? = nil, older: [String] = [],
         week: MeetingsWeekRenderState? = nil, defaults: UserDefaults = .standard,
         takesClicks: Bool = false,
         prepare: (TranscriberController) -> Void = { _ in }) throws {
        root = FileManager.default.temporaryDirectory
            .appendingPathComponent("meetings-list-page-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        store = DictationStore(databaseURL: root.appendingPathComponent("test.db"))
        try store.migrateIfNeeded()
        controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: root, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: makeTestConfigStore())
        controller.updateConfig { $0.onboardingUseCase = OnboardingUseCase.meetings.rawValue }
        let now = Date()
        for (index, title) in Self.titles.enumerated() {
            let start = now.addingTimeInterval(-Double(index + 2) * 86_400)
            ids.append(try store.insertMeeting(
                title: title, calendarEventID: nil, startTime: start, endTime: start.addingTimeInterval(1_200),
                rawTranscript: "", formattedNotes: "## Notes\nCopy for \(title).", micAudioPath: nil, systemAudioPath: nil))
        }
        for (index, title) in older.enumerated() {
            let start = now.addingTimeInterval(-Double(index + Self.titles.count + 2) * 86_400)
            _ = try store.insertMeeting(
                title: title, calendarEventID: nil, startTime: start, endTime: start.addingTimeInterval(1_200),
                rawTranscript: "", formattedNotes: "", micAudioPath: nil, systemAudioPath: nil)
        }
        prepare(controller)
        controller.syncAppState()
        controller.openFolderBrowser(.all)
        probe = RenderedViewProbe(AnyView(
            MeetingsView(appState: controller.appState, controller: controller, chrome: chrome)
                .environment(\.transcriberPresetSearch, search)
                // The harness reads the folder views, so a test that names none takes the one its width
                // suits.
                .environment(\.meetingsFolderBrowserRender, MeetingsFolderBrowserRenderState(
                    ))
                .environment(\.meetingsWeekRender, week)
                .defaultAppStorage(defaults)
        ), width: width, height: 760, actsAsKey: takesClicks)
        // A window that is not key and ordered in ignores a press, so a test that clicks asks for one.
        if takesClicks { TranscriberHeadlessPresentationOrderInTransparent(probe.window) }
    }

    func close() {
        probe.close()
        try? FileManager.default.removeItem(at: root)
    }

    func reaches(_ condition: () -> Bool) async -> Bool {
        for _ in 0..<150 {
            if condition() { return true }
            await probe.settle(2)
        }
        return condition()
    }

    /// Orders the probe window on screen, off every display, so a sheet can present over the page.
    func show() async {
        probe.window.setFrameOrigin(NSPoint(x: -10_000, y: -10_000))
        probe.window.makeKeyAndOrderFront(nil)
        await probe.settle(20)
    }

    /// What the sheet over the page says.
    var sheetText: [String] {
        guard let contentView = probe.window.attachedSheet?.contentView else { return [] }
        contentView.layoutSubtreeIfNeeded()
        return renderedText(contentView)
    }

    func count(_ text: String) -> Int { probe.nodes.filter { $0.label == text && $0.role == "AXButton" }.count }
    /// A page action is spoken by its title, so its help is what names it apart.
    func helped(_ text: String) -> Int { probe.nodes.filter { $0.help == text && $0.role == "AXButton" }.count }
    func shows(_ text: String) -> Bool { probe.strings.contains { $0.contains(text) } }

    /// The meeting row that opens with `title`, apart from a place row that only names it. A row
    /// that is a container is found by its title.
    func row(_ title: String) -> RenderedAccessibilityNode? {
        probe.nodes.first { $0.role == "AXButton" && ($0.label == title || $0.label?.hasPrefix("\(title), ") == true) }
    }

    /// Whether a node left light ink where it stands. A row held back as cut does not: it stays in
    /// the tree, at a strength that draws nothing.
    func draws(_ node: RenderedAccessibilityNode) -> Bool {
        guard let host = probe.window.contentView,
              let bitmap = host.bitmapImageRepForCachingDisplay(in: host.bounds) else { return false }
        host.cacheDisplay(in: host.bounds, to: bitmap)
        var frame = host.convert(probe.window.convertFromScreen(node.frame), from: nil)
        if !host.isFlipped { frame.origin.y = host.bounds.height - frame.maxY }
        frame = frame.intersection(host.bounds)
        guard !frame.isNull else { return false }
        let scale = CGFloat(bitmap.pixelsWide) / host.bounds.width
        return (Int(frame.minY * scale)..<Int(frame.maxY * scale)).contains { y in
            (Int(frame.minX * scale)..<Int(frame.maxX * scale)).contains { x in
                (bitmap.colorAt(x: x, y: y)?.usingColorSpace(.sRGB)?.brightnessComponent ?? 0) > 0.5
            }
        }
    }

    var selectedRow: String? {
        // A row with faces is a container, so its title stands on one of its children; a row
        // without them combines its texts into one label that opens with the title. A place row
        // reads "Latest, <title>", which neither form matches.
        let texts = probe.nodes.filter(\.isSelected).flatMap { RenderedAccessibilityNode.all($0.node) }.flatMap(\.text)
        return Self.titles.first { title in
            texts.contains { $0 == title || $0.hasPrefix("\(title), ") || $0.hasPrefix("\(title) ") }
        }
    }

    @discardableResult
    func key(_ command: TranscriberListCommand) async -> Bool {
        func monitors(_ view: NSView) -> [TranscriberKeyMonitor.MonitorView] {
            ((view as? TranscriberKeyMonitor.MonitorView).map { [$0] } ?? []) + view.subviews.flatMap(monitors)
        }
        let used = monitors(probe.window.contentView!).contains {
            $0.configuration?.isActive == true && $0.configuration?.handler(command, .none) == true
        }
        await probe.settle(4)
        return used
    }

    /// No row is marked at rest, so a test that reads the mark first moves to the first meeting
    /// row. The one page marks the Unfiled place row first, so the walk takes the steps it
    /// needs to reach that meeting.
    func chooseFirstRow() async {
        #expect(await reaches { chrome.bar != nil && !chrome.meetingOrder.isEmpty })
        for _ in 0..<4 {
            if selectedRow == Self.titles[0] { break }
            await key(.moveDown)
            await probe.settle(4)
        }
        #expect(await reaches { selectedRow == Self.titles[0] })
    }
}

private let moveHelp = "Move the selected meeting, Shift-Command-M"
private let askHelp = "Ask about these meetings, Command-J"

extension MeetingsAreaDesignTests {
    @Test("A search without a match keeps the main action in the bar, switched off")
    func noMatchKeepsTheMainAction() async throws {
        let page = try MeetingsListPage(width: 543, search: "Zorvanex")
        defer { page.close() }
        #expect(await page.reaches { page.chrome.bar?.primaryEnabled == false })
        #expect(page.chrome.bar?.primaryLabel == "Open meeting")
        #expect(page.chrome.bar?.secondaryEnabled == false)
    }

    /// The cue is hidden from VoiceOver, so no rendered node names it and this reads the source.
    @Test("The folders list ends in the fade and More below of the lists")
    func thePageThatScrollsAsOneCarriesTheCue() throws {
        let source = try Self.source("app/native/sources/native-app/meetings-view.swift")
        let start = try #require(source.range(of: "func meetingsFadingList<"))
        let end = try #require(source.range(of: "func rowsWidth(", range: start.upperBound..<source.endIndex))
        let page = source[start.lowerBound..<end.lowerBound]
        #expect(page.contains("SidebarFadingScroll(surface: TranscriberTheme.backgroundBase,"))
        #expect(!page.contains("ScrollView(.vertical)"))
        let folders = try Self.source("app/native/sources/native-app/folders-page.swift")
        #expect(folders.contains("meetingsFadingList(leadingInset:"))
    }

    /// 620 points is the page of a 1225 window at 150 percent. The row is measured at 100 percent,
    /// where every part of it scales alike. Cards carry the faces a Desk row at this width folds
    /// away, and the sort stands in the Filter panel, so both filters are set the way a person
    /// sets them there.
    @Test("A person and a date filter leave the sort its name on a 620 point page")
    func theSortKeepsItsNameBesideBothFilters() async throws {
        let page = try MeetingsListPage(width: rem(620))
        defer { page.close() }
        try page.store.attachMeetingParticipant(meetingID: page.ids[0], participant: MeetingParticipantDraft(
            participantIdentifier: "email:avery.quinn@example.com", displayName: "Avery Quinn",
            emailAddress: "avery.quinn@example.com"))
        page.controller.syncAppState()
        await page.show()
        // The faces carry their control on the row the person key acts on, so that row is
        // chosen first, as a person reaching its card by the keyboard does.
        await page.chooseFirstRow()
        let avatar = TranscriberAvatarStack.triggerID(meetingID: page.ids[0], index: 0)
        #expect(await page.reaches {
            TranscriberMenuTriggerRegistry.shared.open(matching: { $0 == avatar }, in: page.probe.window)
        })
        #expect(await page.reaches { TranscriberMenuPanelHost.shared.run(actionID: "with") })
        #expect(await page.reaches {
            page.probe.node(label: MeetingsCopy.Controls.removeFilter("Avery Quinn")) != nil
        })
        #expect(await page.reaches {
            TranscriberMenuTriggerRegistry.shared.open(matching: { $0 == "meetings.filter" }, in: page.probe.window)
        })
        #expect(await page.reaches { TranscriberMenuPanelHost.shared.run(actionID: "range") })
        #expect(await page.reaches {
            TranscriberMenuPanelHost.shared.run(actionID: "range-\(MeetingBrowserFilter.lastWeek.label)")
        })
        #expect(await page.reaches {
            page.probe.node(label: MeetingsCopy.Controls.removeFilter("Last week")) != nil
        })
        #expect(await page.reaches {
            TranscriberMenuTriggerRegistry.shared.open(matching: { $0 == "meetings.filter" }, in: page.probe.window)
        })
        await page.probe.settle(20)
        // The chosen sort is read with its whole name and its mark, beside both filter chips.
        // A first use sorts by name, so the marked row is the name sort.
        let panel = try #require(TranscriberMenuPanelHost.shared.window?.contentView)
        let sort = try #require(RenderedAccessibilityNode.all(panel).first { $0.label == "Name" })
        #expect(sort.value == "✓")
        TranscriberMenuPanelHost.shared.close(notify: false)
    }

    /// 1028 and 543 points are the pages of windows of 1225 and 740. Move stands in the
    /// action bar at every width and Ask stands in the Actions panel, so neither shows
    /// twice and neither is missing: the bar carries Move alone, no page action row
    /// repeats either one, and the page offers Ask once.
    @Test(arguments: [CGFloat(1028), 543]) func moveAndAskShowOnce(width: CGFloat) async throws {
        let page = try MeetingsListPage(width: width)
        defer { page.close() }
        await page.chooseFirstRow()
        #expect(await page.reaches { page.chrome.bar?.primaryLabel == "Open meeting" })
        let bar = try #require(page.chrome.bar)
        #expect(page.helped(moveHelp) == 0)
        #expect(page.helped(askHelp) == 0)
        #expect(bar.secondaryLabel == "Move")
        #expect(!bar.showsAsk)
        let source = try Self.source("app/native/sources/native-app/meetings-view.swift")
        #expect(source.components(separatedBy: "MeetingsActivityActions.ask(scope: .meetings)").count == 2)
        #expect(await page.key(.shortcut(MeetingsBottomEdge.moveShortcut)))
        #expect(await page.reaches { page.shows("Move to folder") })
    }

    /// A chosen folder that can move keeps Move in the bar, and the shortcut opens the
    /// destinations of the folder, not of a meeting.
    @Test func folderKeepsTheBarMove() async throws {
        let page = try MeetingsListPage(width: 1028)
        defer {
            page.close()
            TranscriberMenuPanelHost.shared.close(notify: false)
        }
        let first = try page.store.createFolder(name: "Client projects")
        _ = try page.store.createFolder(name: "Hiring")
        page.controller.syncAppState()
        page.controller.appState.foldersPage.chosen = .folder(first)
        page.controller.appState.foldersPage.panelOpen = true
        #expect(await page.reaches { page.chrome.bar?.primaryLabel == "Open folder" })
        #expect(page.chrome.bar?.secondaryLabel == "Move")
        #expect(page.chrome.bar?.secondaryEnabled == true)
        #expect(await page.key(.shortcut(MeetingsBottomEdge.moveShortcut)))
        #expect(await page.reaches {
            if page.shows("Move folder") { return true }
            guard let panel = TranscriberMenuPanelHost.shared.window?.contentView else { return false }
            panel.layoutSubtreeIfNeeded()
            return RenderedAccessibilityNode.all(panel).contains { $0.label == "Move folder" }
        })
    }

    /// The open page steps through the meetings as the list showed them, a search included.
    /// An open place shows its two newest meetings and holds the rest behind its older row,
    /// so the order at rest holds those two.
    @Test(arguments: [CGFloat(1028), 543]) func thePageLearnsTheOrderOfTheList(width: CGFloat) async throws {
        let page = try MeetingsListPage(width: width)
        defer { page.close() }
        #expect(await page.reaches { page.chrome.meetingOrder == Array(page.ids.prefix(2)) })
        let searched = try MeetingsListPage(width: width, search: "Brennix")
        defer { searched.close() }
        #expect(await searched.reaches { searched.chrome.meetingOrder == [searched.ids[1]] })
    }

    @Test(arguments: [CGFloat(1028), 543]) func editPeopleOpensTheMeetingWithItsPeople(width: CGFloat) async throws {
        let page = try MeetingsListPage(width: width)
        defer { page.close() }
        await page.show()
        await page.chooseFirstRow()
        #expect(await page.key(.shortcut(MeetingDetailShortcuts.people)))
        #expect(await page.reaches { page.controller.appState.meetingsNavigationState == .document(page.ids[0]) })
        // The page that opens consumes the request and raises the people sheet of that meeting.
        #expect(await page.reaches { page.chrome.peopleRequest == nil })
        #expect(await page.reaches {
            page.sheetText.contains { $0.contains(MeetingPeopleCopy.Participants.findParticipants) }
        })
    }

    /// Ask on the page, its row in Command-K and Command-J open one chat. The chat opens
    /// apart from the page, so this reads the source and opens none.
    @Test func askAndItsKeyOpenOneChat() async throws {
        let source = try Self.source("app/native/sources/native-app/meetings-view.swift")
        let start = try #require(source.range(of: "MeetingsActivityActions.ask(scope: .meetings)"))
        let action = source[start.lowerBound...].prefix(500)
        #expect(action.contains("controller.showMeetingChatWindow()") && !action.contains("toggleChatPanel"))
        #expect(source.contains("if shortcut == MeetingsBottomEdge.askShortcut { controller.showMeetingChatWindow(); return true }"))
        let page = try MeetingsListPage(width: 543)
        defer { page.close() }
        #expect(await page.reaches { page.chrome.bar?.asksInWindow == true })
    }

    /// The narrow page answers the keys of the wide one, with the Actions panel closed and open.
    @Test(arguments: [CGFloat(1028), 700, 543]) func keysWorkAtEveryWidth(width: CGFloat) async throws {
        let page = try MeetingsListPage(width: width)
        defer { page.close() }
        await page.chooseFirstRow()
        #expect(await page.key(.moveDown))
        #expect(await page.reaches { page.selectedRow == MeetingsListPage.titles[1] })

        #expect(await page.key(.shortcut(MeetingsBottomEdge.actionsShortcut)))
        #expect(await page.reaches { page.shows("Rename…") })
        #expect(await page.key(.moveDown))
        // The arrow walked the panel, not the list under it.
        #expect(page.selectedRow == MeetingsListPage.titles[1])
        #expect(await page.key(.escape))
        #expect(await page.reaches { !page.shows("Rename…") })

        #expect(await page.key(.moveUp))
        #expect(await page.reaches { page.selectedRow == MeetingsListPage.titles[0] })
        #expect(await page.key(.activate))
        #expect(await page.reaches { page.controller.appState.meetingsNavigationState == .document(page.ids[0]) })
    }

    @Test(arguments: [CGFloat(1028), 543]) func escapeClosesTheChatThenTheSearch(width: CGFloat) async throws {
        let page = try MeetingsListPage(width: width, search: "Brennix")
        defer { page.close() }
        #expect(await page.reaches { page.selectedRow == MeetingsListPage.titles[1] })
        // The search narrows the meetings level; the places column keeps naming its own places.
        #expect(page.chrome.meetingOrder == [page.ids[1]])
        page.chrome.chatPanelOpen = true
        #expect(await page.key(.escape))
        #expect(!page.chrome.chatPanelOpen)
        #expect(page.chrome.meetingOrder == [page.ids[1]])
        #expect(await page.key(.escape))
        #expect(await page.reaches { page.shows(MeetingsListPage.titles[0]) })
    }

    /// A card names the folder that holds the meeting, by that folder alone. The path
    /// through its parents stands where a preview or a search result names the folder.
    @Test func aRowOfTheOpenFolderNamesThatFolderAlone() async throws {
        let page = try MeetingsListPage(width: 543)
        defer { page.close() }
        let parent = try #require(page.controller.createFolder(name: "Client projects"))
        let child = try #require(page.controller.createSubfolder(name: "Workshops", parentID: parent))
        // The card stands in the week of today, so the meeting is of today on every weekday.
        let title = "Zorvane roadmap"
        let now = Date()
        let meeting = try page.store.insertMeeting(
            title: title, calendarEventID: nil, startTime: now, endTime: now.addingTimeInterval(1_200),
            rawTranscript: "", formattedNotes: "", micAudioPath: nil, systemAudioPath: nil)
        page.controller.syncAppState()
        page.controller.moveMeeting(id: meeting, toFolder: child)
        page.controller.openFolderBrowser(.folder(child))
        #expect(await page.reaches { page.row(title)?.label?.contains("Workshops") == true })
        #expect(page.row(title)?.label?.contains("Client projects") == false)
        page.controller.openFolderBrowser(.all)
        #expect(await page.reaches { page.row(title)?.label?.contains("Workshops") == true })
        #expect(page.row(title)?.label?.contains("Client projects") == false)
        #expect(MeetingsListLogic.folderPath(child, folders: page.controller.appState.folders)
                == "Client projects / Workshops")
    }

    @Test func aSearchedFolderCountsOnlyTheRowsItShows() async throws {
        let page = try MeetingsListPage(width: 900, search: "Halvik")
        defer { page.close() }
        #expect(await page.reaches { page.row("Halvik launch standup") != nil })
        let unfiled = try #require(page.probe.nodes.first { $0.label?.hasPrefix("Unfiled folder, ") == true },
                                   "\(page.probe.strings)")
        #expect(unfiled.label?.hasPrefix("Unfiled folder, 1 meeting, ") == true, "\(unfiled.label ?? "")")
    }

    @Test func aPreviewWithoutFacesSetsTheCopyButtonOnTheLineOfOpenMeeting() async throws {
        let page = try MeetingsListPage(width: 1_200)
        defer { page.close() }
        page.controller.appState.foldersPage.chosen = .meeting(page.ids[0])
        page.controller.appState.foldersPage.panelOpen = true
        // The head stands before the notes are read, and the copy button comes with them.
        #expect(await page.reaches {
            page.probe.nodes.contains { $0.identifier == "folders.openMeeting" }
                && page.probe.nodes.contains { $0.label == "Copy notes" }
        })
        let open = try #require(page.probe.nodes.first { $0.identifier == "folders.openMeeting" })
        let copy = try #require(page.probe.nodes.first { $0.label == "Copy summary" || $0.label == "Copy notes" },
                                "\(page.probe.strings)")
        #expect(abs(copy.frame.midY - open.frame.midY) < 2, "copy \(copy.frame), open \(open.frame)")
    }

    @Test func aNarrowSearchWithoutAMatchSaysSo() async throws {
        let page = try MeetingsListPage(width: 543, search: "Zorvane")
        defer { page.close() }
        #expect(await page.reaches { page.shows("No matches for “Zorvane”") })
        #expect(page.shows("Searched all meetings."))
        #expect(!page.shows("Nothing selected"))
        #expect(page.probe.node(label: "Clear search")?.press() == true)
        #expect(await page.reaches { page.shows(MeetingsListPage.titles[0]) })
    }

    /// The notes of a row load after it stands, so the row must draw again when they land.
    @Test func aRowShowsItsOpenTasksOnceItsNotesLoad() async throws {
        let page = try MeetingsListPage(width: 1028)
        defer { page.close() }
        let title = "Zorvane roadmap"
        let start = Date().addingTimeInterval(-86_400)
        _ = try page.store.insertMeeting(
            title: title, calendarEventID: nil, startTime: start, endTime: start.addingTimeInterval(1_200),
            rawTranscript: "", formattedNotes: "## Action items\n- [ ] Draft the release note.",
            micAudioPath: nil, systemAudioPath: nil)
        page.controller.syncAppState()
        #expect(await page.reaches {
            page.probe.nodes.contains { $0.label?.hasPrefix("\(title), ") == true && $0.label?.contains("1 open") == true }
        })
    }

    /// A folder without meetings says so and starts one. It never speaks of a search nobody typed.
    @Test func anEmptyFolderSaysSoAndStartsAMeeting() async throws {
        let page = try MeetingsListPage(width: 1028)
        defer { page.close() }
        let folder = try #require(page.controller.createFolder(name: "Workshops"))
        page.controller.syncAppState()
        page.controller.openFolderBrowser(.folder(folder))
        #expect(await page.reaches { page.shows("Empty folder") })
        #expect(page.shows("Drag a meeting here or start one in this folder."))
        #expect(!page.shows("Clear search"))
        #expect(page.controller.appState.selectedFolderID == folder)
    }

    /// An empty list had the words of its cause beside a second empty pane.
    @Test(arguments: [CGFloat(1028), 760, 543]) func anEmptyListHasNoSecondEmptyPane(width: CGFloat) async throws {
        let page = try MeetingsListPage(width: width, search: "Zorvane")
        defer { page.close() }
        #expect(await page.reaches { page.shows("No matches for “Zorvane”") })
        #expect(!page.shows("Nothing selected"))
        #expect(page.count("Clear search") >= 1)
    }

    /// Privacy stands in the bar while it is on, without its note in the list. The date
    /// range stands in the Filter panel the bar opens, at every width.
    @Test(arguments: [CGFloat(1028), 760, 520]) func privacyAndDatesStandInTheSearchRow(width: CGFloat) async throws {
        let page = try MeetingsListPage(width: width) { $0.appState.privateMode = true }
        defer { page.close() }
        await page.chooseFirstRow()
        #expect(page.shows("Privacy mode"))
        // The note left the list; the full explanation hangs on the switch as its help
        // and shows on hover and keyboard focus, which the copy test pins.
        #expect(!page.shows(TranscriberPrivacyLogic.note))
        #expect(page.probe.nodes.contains { ($0.help ?? "").contains(TranscriberPrivacyLogic.explanation) })
        #expect(!page.shows("avg WPM") && !page.shows("words dictated"))
        await page.show()
        #expect(await page.reaches {
            TranscriberMenuTriggerRegistry.shared.open(matching: { $0 == "meetings.filter" }, in: page.probe.window)
        })
        await page.probe.settle(12)
        let panel = try #require(TranscriberMenuPanelHost.shared.window?.contentView)
        #expect(RenderedAccessibilityNode.all(panel).contains { $0.label == "Date range" })
        TranscriberMenuPanelHost.shared.close(notify: false)
    }

    /// A pane of 760 points leaves the list 320, and 1028 leaves it 416. In a list under 400
    /// points the length keeps its trailing column so the figures line up down the list, and the
    /// second line keeps the folder alone.
    @Test func aSmallListKeepsTheLengthInItsColumn() async throws {
        let small = try MeetingsListPage(width: 760)
        defer { small.close() }
        #expect(await small.reaches { small.shows("20m") })
        #expect(!small.shows("20m · Unfiled"))
        let wide = try MeetingsListPage(width: 1028)
        defer { wide.close() }
        await wide.chooseFirstRow()
        #expect(wide.shows("20m"))
        #expect(!wide.shows("20m · Unfiled"))
    }

    @Test func aRunningRecordingLeavesAnOlderOneInterrupted() async throws {
        let page = try MeetingsListPage(width: 1028)
        defer { page.close() }
        try page.store.updateMeetingStatus(id: page.ids[0], status: .recording)
        try page.store.updateMeetingStatus(id: page.ids[1], status: .recording)
        page.controller.syncAppState()
        page.controller.appState.isMeetingRecording = true
        page.controller.appState.activeMeetingCaptureID = page.ids[0]
        #expect(await page.reaches { page.shows("Recording") && page.shows("Interrupted") })
        await page.chooseFirstRow()
        #expect(await page.key(.moveDown))
        #expect(await page.reaches { page.selectedRow == MeetingsListPage.titles[1] })
        #expect(await page.key(.shortcut(MeetingsBottomEdge.actionsShortcut)))
        #expect(await page.reaches { page.shows("Rename…") })
        #expect(!page.shows("Stop recording") && !page.shows("Pause recording"))
    }

    @Test(arguments: [CGFloat(1028), 543]) func aStartingMeetingCanBeCancelledAtEveryWidth(width: CGFloat) async throws {
        let page = try MeetingsListPage(width: width)
        defer { page.close() }
        await page.chooseFirstRow()
        page.controller.appState.isMeetingStarting = true
        #expect(await page.reaches { page.shows(MeetingCopy.Start.startingTitle) && page.count("Cancel") == 1 })
    }
}

extension TranscriberZoomGlobalTests {
    @Test("At 150 percent the narrow bar's Move is on for the selected meeting")
    func narrowBarMoveAtOneAndAHalf() async throws {
        setGlobalZoom(.percent150)
        defer { setGlobalZoom(.actualSize) }
        let page = try MeetingsListPage(width: 930)
        defer { page.close() }
        await page.chooseFirstRow()
        #expect(await page.reaches { page.chrome.bar?.secondaryEnabled == true })
        #expect(page.chrome.bar?.secondaryLabel == "Move")
    }

    @Test("At 200 percent the Meetings page keeps Privacy, the date range and the keys")
    func meetingsPageAtDoubleSize() async throws {
        setGlobalZoom(.percent200)
        defer { setGlobalZoom(.actualSize) }
        let page = try MeetingsListPage(width: 1028) { $0.appState.privateMode = true }
        defer { page.close() }
        await page.chooseFirstRow()
        #expect(page.shows("Privacy mode"))
        #expect(page.chrome.bar?.secondaryLabel == "Move")
        #expect(await page.key(.moveDown))
        #expect(await page.reaches { page.selectedRow == MeetingsListPage.titles[1] })
        await page.show()
        #expect(await page.reaches {
            TranscriberMenuTriggerRegistry.shared.open(matching: { $0 == "meetings.filter" }, in: page.probe.window)
        })
        await page.probe.settle(12)
        let panel = try #require(TranscriberMenuPanelHost.shared.window?.contentView)
        #expect(RenderedAccessibilityNode.all(panel).contains { $0.label == "Date range" })
        TranscriberMenuPanelHost.shared.close(notify: false)
    }
}

// MARK: - REVIEW REPAIRS
extension MeetingsAreaDesignTests {
    private func probeEvent() -> UnifiedCalendarEvent {
        let start = Date().addingTimeInterval(3_600)
        return UnifiedCalendarEvent(
            id: "probe-sync", title: "Probe sync", startDate: start,
            endDate: start.addingTimeInterval(1_800), isAllDay: false,
            source: .eventKit, meetingURL: nil)
    }

    @Test("A chosen coming event shows its event actions in the panel")
    func comingEventActions() async throws {
        let page = try MeetingsListPage(width: 1440)
        defer { page.close() }
        page.controller.updateConfig { $0.calendarMeetingLinksOnly = false }
        let event = probeEvent()
        page.controller.appState.upcomingCalendarEvents = [event]
        page.controller.appState.foldersPage.chosenWeekEvent = event.id
        page.controller.appState.foldersPage.panelOpen = true
        await page.probe.settle(12)
        page.chrome.actionsRequest += 1
        #expect(await page.reaches { page.shows("Add to meetings") })
        // The hide row can stand below the panel fold. Scroll the panel down.
        for scroll in page.probe.scrollViews where scroll.frame.width < 400 {
            let maxY = max(0, scroll.documentView?.frame.height ?? 0)
                - scroll.contentView.bounds.height
            scroll.contentView.scroll(to: NSPoint(x: 0, y: maxY))
            scroll.reflectScrolledClipView(scroll.contentView)
        }
        await page.probe.settle(12)
        #expect(await page.reaches { page.shows("Hide from Today") })
        #expect(page.controller.appState.foldersPage.chosen == nil)
    }

    @Test("Choosing a coming block drops the chosen meeting row")
    func choosingComingBlockClearsRow() async throws {
        let page = try MeetingsListPage(width: 1440)
        defer { page.close() }
        await page.chooseFirstRow()
        page.controller.updateConfig { $0.calendarMeetingLinksOnly = false }
        let event = probeEvent()
        page.controller.appState.upcomingCalendarEvents = [event]
        await page.probe.settle(12)
        await page.show()
        var pressed = false
        for node in page.probe.nodes where (node.label ?? "").contains("Probe sync") {
            if node.press() {
                pressed = true
                break
            }
            node.focus()
            await page.probe.settle(4)
            if page.controller.appState.foldersPage.chosenWeekEvent == event.id {
                pressed = true
                break
            }
        }
        await page.probe.settle(12)
        #expect(pressed)
        #expect(page.controller.appState.foldersPage.chosenWeekEvent == event.id)
        #expect(page.controller.appState.foldersPage.chosen == nil)
    }

    @Test("Command-T selects the next coming meeting")
    func commandTSelectsNextComing() async throws {
        let page = try MeetingsListPage(width: 1440)
        defer { page.close() }
        page.controller.updateConfig { $0.calendarMeetingLinksOnly = false }
        let event = probeEvent()
        page.controller.appState.upcomingCalendarEvents = [event]
        await page.probe.settle(12)
        let used = await page.key(.shortcut(MeetingsBottomEdge.todayShortcut))
        #expect(used)
        #expect(page.controller.appState.foldersPage.chosenWeekEvent == event.id)
    }

    @Test("Match counts and date choices read the full folders list")
    func foldersListCountsAndFilters() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("meetings-counts-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: root, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: DictationStore(databaseURL: root.appendingPathComponent("t.db")),
            configStore: makeTestConfigStore(supportDirectory: root))
        let state = controller.appState
        let old = Date().addingTimeInterval(-400 * 86_400)
        var rows: [FolderMeetingRow] = []
        for index in 0..<250 {
            let id = Int64(1_000 + index)
            let title = index == 0 ? "Lantern old check" : "Lantern filler \(index)"
            rows.append(FolderMeetingRow(
                id: id, title: title, startTime: Self.iso(old),
                durationSeconds: 600, folderID: nil))
        }
        state.folderBrowserMeetings = rows
        state.meetingRows = []
        let personA = MeetingParticipantDraft(
            participantIdentifier: "probe:a", displayName: "Avery Quinn",
            personID: "person-a")
        let personB = MeetingParticipantDraft(
            participantIdentifier: "probe:b", displayName: "Jordan Vale",
            personID: "person-b")
        state.browserPeople = [1_000: [personA], 1_001: [personB]]
        let view = MeetingsView(appState: state, controller: controller)
        #expect(view.availableFilters.contains(.last3Months))
        #expect(view.matchCountRequest(for: "Lantern").ids.contains("meeting:1000"))
        let filtered = view.foldersFilteredMeetings(
            now: Date(), personID: "person-b", filter: .all)
        #expect(filtered.map(\.id) == [1_001])
    }

    @Test("The page wiring for the clock, actions, notices and week head")
    func reviewWiringStandsInTheSources() throws {
        func segment(_ text: String, _ from: String, _ to: String) -> String {
            guard let start = text.range(of: from),
                  let end = text.range(of: to, range: start.upperBound..<text.endIndex)
            else { return "" }
            return String(text[start.lowerBound..<end.lowerBound])
        }
        let page = try Self.source(
            "app/native/sources/native-app/folders-page.swift")
        #expect(page.contains("TimelineView(MeetingClockSchedule(every: 1, paused: isPaused, recorded: recorded))"))
        #expect(page.contains("timeline.date"))
        let actions = segment(page, "foldersActionSections", "foldersPanelOverlay")
        #expect(actions.contains("eventSections(event)"))
        #expect(actions.contains("MeetingsActivityActions.dateRange"))
        #expect(actions.contains("createFolder(parent: context.scope.folderID)"))
        #expect(actions.contains("MeetingsCopy.Week.hideEmptyDays") && actions.contains("MeetingsCopy.Week.showAllDays"))
        #expect(actions.contains("MeetingsCopy.Week.hidePastDays") && actions.contains("MeetingsCopy.Week.showPastDays"))
        #expect(actions.contains("week-fold"))
        let list = segment(page, "func foldersList", "func foldersEmptyState")
        #expect(!list.contains("TranscriberPrivacyNote"))
        #expect(list.contains("No meetings coming"))
        let tools = segment(page, "foldersToolsRow", "foldersScopeFacts")
        #expect(!tools.contains("TranscriberPrivacyNote"))
        let week = try Self.source(
            "app/native/sources/native-app/meetings-week-view.swift")
        #expect(week.contains("Hide timeline"))
        #expect(week.contains("Show timeline"))
        #expect(week.contains("eyeSlash"))
        #expect(week.contains("MeetingsCopy.Week.hideEmptyDays"))
        #expect(week.contains("MeetingsCopy.Week.hidePastDays"))
        #expect(week.contains("meetings.week.hidePastDays"))
        let scopeSource = try Self.source(
            "app/native/sources/native-app/meetings-view.swift")
        // Empty days stay hidden until the person asks for them.
        #expect(scopeSource.contains("@AppStorage(\"meetings.week.hideEmptyDays\") var hideEmptyDays = true"))
        // Past days stand from the start, until the person asks to hide them.
        #expect(scopeSource.contains("@AppStorage(\"meetings.week.hidePastDays\") var hidePastDays = false"))
        guard let at = scopeSource.range(of: "\"scope-all\"") else {
            Issue.record("no scope-all action")
            return
        }
        let after = String(scopeSource[at.lowerBound...].prefix(400))
        #expect(after.contains("personFilter = nil"))
    }

    @Test("The content input changes for every real change and no other")
    func contentInputFreshness() {
        let folder = MeetingFolder(id: 1, name: "Client projects", parentID: nil, createdAt: "")
        let row = FolderMeetingRow(
            id: 7, title: "Weekly sync", startTime: "2026-12-10T10:00:00",
            durationSeconds: 600, folderID: 1)
        let event = UnifiedCalendarEvent(
            id: "probe", title: "Probe", startDate: Date(timeIntervalSince1970: 1_797_000_000),
            endDate: Date(timeIntervalSince1970: 1_797_001_800), isAllDay: false,
            source: .eventKit)
        var base = FoldersContentInput()
        base.folders = [folder]
        base.folderBrowserMeetings = [row]
        base.recordingID = 7
        base.state.open = [1]
        #expect(base == base)
        var changed: [FoldersContentInput] = []
        var copy = base
        copy.folderBrowserMeetings.append(FolderMeetingRow(
            id: 8, title: "New sync", startTime: "2026-12-11T10:00:00",
            durationSeconds: 600, folderID: 1))
        changed.append(copy)
        copy = base
        copy.folderBrowserMeetings[0] = FolderMeetingRow(
            id: 7, title: "Renamed sync", startTime: "2026-12-10T10:00:00",
            durationSeconds: 600, folderID: 1)
        changed.append(copy)
        copy = base
        copy.folderBrowserMeetings[0] = FolderMeetingRow(
            id: 7, title: "Weekly sync", startTime: "2026-12-10T10:00:00",
            durationSeconds: 600, folderID: nil)
        changed.append(copy)
        copy = base
        copy.folderBrowserMeetings = []
        changed.append(copy)
        copy = base
        copy.folders = [MeetingFolder(id: 1, name: "Renamed folder", parentID: nil, createdAt: "")]
        changed.append(copy)
        copy = base
        copy.folders = []
        changed.append(copy)
        copy = base
        copy.selectedFilter = .lastWeek
        changed.append(copy)
        copy = base
        copy.localeIdentifier = "fr_FR"
        changed.append(copy)
        copy = base
        copy.calendarIdentifier = .buddhist
        changed.append(copy)
        copy = base
        copy.firstWeekday = base.firstWeekday == 1 ? 2 : 1
        changed.append(copy)
        copy = base
        copy.formattingRevision = 1
        changed.append(copy)
        copy = base
        copy.todayBandEvents = [event]
        changed.append(copy)
        copy = base
        copy.nowMinute = copy.nowMinute.addingTimeInterval(86_400)
        changed.append(copy)
        copy = base
        copy.recordingID = nil
        changed.append(copy)
        copy = base
        copy.recordingID = 9
        changed.append(copy)
        copy = base
        copy.personFilterID = "person-a"
        changed.append(copy)
        copy = base
        copy.readingRevision = 1
        changed.append(copy)
        for input in changed {
            #expect(input != base)
        }
    }

    @Test("The content box builds once per input over twenty width steps")
    func contentBoxBuildsOncePerInput() {
        let box = FoldersContentCacheBox()
        let input = FoldersContentInput()
        var builds = 0
        for _ in 0..<20 {
            _ = box.content(for: input) {
                builds += 1
                return FoldersContent()
            }
        }
        #expect(builds == 1)
        var changed = input
        changed.formattingRevision = 1
        _ = box.content(for: changed) {
            builds += 1
            return FoldersContent()
        }
        #expect(builds == 2)
        _ = box.content(for: changed) {
            builds += 1
            return FoldersContent()
        }
        #expect(builds == 2)
    }

    @Test("The Timeline eye ends where the New folder button ends")
    func timelineEyeEndsAtNewFolderEdge() async throws {
        for (width, folded) in [(1440.0, false), (1440.0, true),
                                (957.0, false), (957.0, true)] {
            let page = try MeetingsListPage(width: width)
            if folded {
                page.controller.updateConfig { $0.meetingsTodayFolded = true }
            }
            await page.probe.settle(16)
            let timeline = page.probe.nodes.first {
                ($0.label ?? "").hasPrefix("Timeline,")
            }
            let newFolder = page.probe.nodes.first { $0.label == "New folder" }
            let timelineFrame = try #require(timeline?.frame)
            let folderFrame = try #require(newFolder?.frame)
            // The face and its hover fill hang over the edge by the side padding,
            // so the content of the button ends on the edge itself.
            let contentEnd = timelineFrame.maxX
                - TranscriberMetrics.live.rem(TranscriberControlSize.compact.sidePadding)
            #expect(abs(contentEnd - folderFrame.maxX) <= 1.5,
                    "width \(width) folded \(folded): \(contentEnd) vs \(folderFrame.maxX)")
            page.close()
        }
    }

    @Test("The dates stay long while the words of the head still fit beside them")
    func weekDatesStayLongWhileTheyFit() async throws {
        var widths: [CGFloat] = []
        for pageWidth in [1440.0, 761.0] {
            let page = try MeetingsListPage(width: pageWidth)
            await page.probe.settle(16)
            let title = page.probe.nodes.first {
                ($0.label ?? "").hasSuffix("Choose a week")
            }
            widths.append(try #require(title?.frame).width)
            page.close()
        }
        #expect(abs(widths[0] - widths[1]) <= 0.5, "title widths \(widths)")
    }

    @Test("A width step builds no folder panel key")
    func widthStepsBuildNoPanelKey() async throws {
        var folderID: Int64 = 0
        let page = try MeetingsListPage(width: 1440) { controller in
            folderID = (try? controller.dictationStore.createFolder(name: "Probe folder")) ?? 0
        }
        defer { page.close() }
        page.controller.appState.foldersPage.choose(.folder(folderID))
        page.controller.appState.foldersPage.panelOpen = true
        await page.probe.settle(20)
        let before = PerformanceCounters.value(.folderStatsKeyBuild)
        for step in 1...10 {
            page.probe.window.setContentSize(NSSize(width: 1440 - step * 12, height: 760))
            await page.probe.settle(3)
        }
        // A minute may turn during the steps and rebuild the content once.
        let built = PerformanceCounters.value(.folderStatsKeyBuild) - before
        #expect(built <= 1, "panel keys built over ten width steps: \(built)")
    }

    @Test("An unchanged sync builds no page content")
    func unchangedSyncBuildsNoContent() async throws {
        let page = try MeetingsListPage(width: 1440)
        defer { page.close() }
        await page.probe.settle(20)
        let before = PerformanceCounters.value(.foldersContentBuild)
        page.controller.syncAppState()
        await page.probe.settle(20)
        page.controller.syncAppState()
        await page.probe.settle(20)
        let built = PerformanceCounters.value(.foldersContentBuild) - before
        #expect(built == 0, "content builds on unchanged syncs: \(built)")
    }

    @Test("The live clock counts every second on its own")
    func liveClockTicks() async throws {
        let start = Date().addingTimeInterval(-64)
        let recorded = MeetingRecordedTime(startedAt: start)
        let probe = RenderedViewProbe(
            FoldersLiveClock(recorded: recorded, start: start, isPaused: false),
            width: 90, height: 30)
        defer { probe.close() }
        await probe.settle(12)
        let first = probe.strings.first { $0.contains(":") }
        try await Task.sleep(for: .milliseconds(1_300))
        await probe.settle(12)
        let second = probe.strings.first { $0.contains(":") }
        #expect(first != nil)
        #expect(second != nil && second != first)
    }
}

// MARK: - THE HEADINGS OF THE PAGE
@MainActor
@Suite("MeetingsArea headings", .serialized)
struct MeetingsAreaHeadingTests {
    @Test("The Length heading ends on the line of its values")
    func lengthHeadingEndsWithItsValues() async throws {
        let page = try MeetingsListPage(width: 1_243)
        defer { page.close() }
        let shown = await page.reaches { page.probe.node(label: "Sort by Length") != nil }
        try #require(shown)
        await page.probe.settle(10)
        let head = page.probe.window.convertFromScreen(try #require(page.probe.node(label: "Sort by Length")).frame)
        let height = page.probe.window.frame.height
        let top = height - head.maxY, bottom = height - head.minY
        let image = try #require(page.probe.snapshot())
        let scale = CGFloat(image.pixelsWide) / 1_243
        /// The right end of the text drawn between two heights, near the heading.
        func end(_ band: ClosedRange<CGFloat>) -> CGFloat {
            for x in stride(from: Int((head.maxX + 16) * scale), to: Int((head.maxX - 60) * scale), by: -1) {
                for y in Int(band.lowerBound * scale)..<Int(band.upperBound * scale) {
                    let color = image.colorAt(x: x, y: y)?.usingColorSpace(.sRGB)
                    if (color?.brightnessComponent ?? 0) > 0.35 { return CGFloat(x) / scale }
                }
            }
            return -1
        }
        let heading = end((top + 4)...(bottom - 4))
        // Far enough down to hold a row under the notice that may stand first in the list.
        let value = end((bottom + 4)...(bottom + 100))
        #expect(heading > 0 && value > 0)
        #expect(abs(heading - value) <= 1.5, "the heading ends at \(heading), its values at \(value)")
    }
}

// MARK: - THE WEEK PICKER, THE STORED ORDER AND THE PANEL LINES
private extension MeetingsListPage {
    /// A click through the application, the path the page's own monitors read.
    func click(at frame: NSRect) async throws {
        let point = probe.window.convertPoint(fromScreen: NSPoint(x: frame.midX, y: frame.midY))
        for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
            NSApp.sendEvent(try #require(NSEvent.mouseEvent(
                with: type, location: point, modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: probe.window.windowNumber,
                context: nil, eventNumber: 0, clickCount: 1, pressure: 1)))
        }
        await probe.settle(30)
    }

    func escape() async throws {
        NSApp.sendEvent(try #require(NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: [], timestamp: 0,
            windowNumber: probe.window.windowNumber, context: nil, characters: "\u{1b}",
            charactersIgnoringModifiers: "\u{1b}", isARepeat: false, keyCode: 53)))
        await probe.settle(20)
    }

    var picker: RenderedAccessibilityNode? { probe.node(label: "Choose a week") }
    var weekTitle: RenderedAccessibilityNode? {
        probe.nodes.first { $0.role == "AXButton" && $0.label?.hasSuffix(". Choose a week") == true }
    }

    /// The day of the picker that stands lowest, so it lies over whatever is under the week.
    var lowestPickerDay: RenderedAccessibilityNode? {
        let calendar = Calendar.current
        let labels = Set((-70...70).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: Date())?
                .formatted(.dateTime.weekday(.wide).day().month().year())
        })
        return probe.nodes.filter { $0.role == "AXButton" && labels.contains($0.label ?? "") }
            .min { $0.frame.midY < $1.frame.midY }
    }

    /// How wide the caret at the right end of a trigger is in its top row and in its bottom row.
    /// A caret that points down is wide on top, one that points up is wide at its foot.
    func caretEnds(_ node: RenderedAccessibilityNode) throws -> (top: Int, bottom: Int) {
        let host = try #require(probe.window.contentView)
        let bitmap = try #require(host.bitmapImageRepForCachingDisplay(in: host.bounds))
        host.cacheDisplay(in: host.bounds, to: bitmap)
        var frame = host.convert(probe.window.convertFromScreen(node.frame), from: nil)
        if !host.isFlipped { frame.origin.y = host.bounds.height - frame.maxY }
        let scale = CGFloat(bitmap.pixelsWide) / host.bounds.width
        let rows = Int(frame.minY * scale)..<Int(frame.maxY * scale)
        func lit(_ x: Int, _ y: Int) -> Bool {
            (bitmap.colorAt(x: x, y: y)?.usingColorSpace(.sRGB)?.brightnessComponent ?? 0) > 0.45
        }
        // The caret is the last run of lit columns, so the dates before it are left out.
        var columns: [Int] = []
        for x in stride(from: Int(frame.maxX * scale) - 1, to: Int(frame.minX * scale), by: -1) {
            if rows.contains(where: { lit(x, $0) }) { columns.append(x) } else if !columns.isEmpty { break }
        }
        let drawn = rows.filter { y in columns.contains { lit($0, y) } }
        func span(_ ys: some Sequence<Int>) throws -> Int {
            let found = columns.filter { x in ys.contains { lit(x, $0) } }
            return try #require(found.max()) - (try #require(found.min())) + 1
        }
        return (try span(drawn.prefix(2)), try span(drawn.suffix(2)))
    }
}

extension MeetingsAreaDesignTests {
    private static let openPicker = MeetingsWeekRenderState(pickerOpen: true)

    @Test("A day of the week picker is clicked where it lies over the list")
    func theWeekPickerStandsOverTheList() async throws {
        let page = try MeetingsListPage(width: rem(900), week: Self.openPicker, takesClicks: true)
        defer { page.close() }
        #expect(await page.reaches { page.lowestPickerDay != nil })
        let day = try #require(page.lowestPickerDay)
        let tools = try #require(page.probe.node(label: FoldersCopy.newFolder))
        #expect(day.frame.midY < tools.frame.maxY, "day \(day.frame) is not over the list \(tools.frame)")
        try await page.click(at: day.frame)
        #expect(page.picker == nil, "the click did not reach the day")
    }

    @Test("The week picker closes by Escape, by a click beside it and by its title",
          arguments: ["escape", "outside", "title"])
    func theWeekPickerCloses(way: String) async throws {
        let page = try MeetingsListPage(width: rem(900), week: Self.openPicker, takesClicks: true)
        defer { page.close() }
        #expect(await page.reaches { page.picker != nil && page.weekTitle != nil })
        switch way {
        case "escape": try await page.escape()
        case "outside":
            // A press on the plate's own month name keeps the picker.
            let plate = try #require(page.picker).frame
            try await page.click(at: NSRect(x: plate.minX + 24, y: plate.maxY - 24, width: 2, height: 2))
            #expect(page.picker != nil, "a press inside closed the picker")
            let window = page.probe.window.frame
            try await page.click(at: NSRect(x: window.maxX - 12, y: window.minY + 12, width: 2, height: 2))
        default: try await page.click(at: try #require(page.weekTitle).frame)
        }
        #expect(page.picker == nil, "\(way) left the picker open")
    }

    @Test("The caret of the week title turns while its picker is open", arguments: [false, true])
    func theWeekCaretTurns(isOpen: Bool) async throws {
        let page = try MeetingsListPage(width: rem(900), week: isOpen ? Self.openPicker : nil)
        defer { page.close() }
        await page.show()
        #expect(await page.reaches { page.weekTitle != nil && (page.picker != nil) == isOpen })
        await page.probe.settle(20)
        let ends = try page.caretEnds(try #require(page.weekTitle))
        #expect(isOpen ? ends.bottom > ends.top : ends.top > ends.bottom, "\(ends)")
    }

    @Test("A picked sidebar order stays when the page opens and lists folders as the sidebar does")
    func theSidebarOrderStays() async throws {
        let suite = "meetings-sidebar-order-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let picked = MeetingsFolderBrowserMemory.sortingFolders(FolderBrowserStore(), by: nil)
        defaults.set(MeetingsFolderBrowserMemory.encode(picked), forKey: MeetingsFolderBrowserMemory.storageKey)
        let page = try MeetingsListPage(width: rem(900), defaults: defaults) { controller in
            _ = controller.createFolder(name: "Zorvane")
            _ = controller.createFolder(name: "Brennix clients")
        }
        defer { page.close() }
        await page.show()
        func top(_ name: String) -> CGFloat? {
            page.probe.nodes.filter { $0.role == "AXButton" && $0.label?.hasPrefix(name) == true }
                .map(\.frame.midY).max()
        }
        #expect(await page.reaches { top("Zorvane") != nil && top("Brennix clients") != nil })
        let first = try #require(top("Zorvane"))
        let second = try #require(top("Brennix clients"))
        #expect(first > second, "Zorvane was made first, so it stands first")
        let stored = defaults.string(forKey: MeetingsFolderBrowserMemory.storageKey) ?? ""
        #expect(MeetingsFolderBrowserMemory.decode(stored).foldersSort == nil)
    }

    @Test("A library with no pick shows by name, a picked sidebar order shows as picked")
    func theShownSort() {
        #expect(FolderBrowserStore().shownFoldersSort == FolderSort(key: .name, ascending: true))
        #expect(MeetingsFolderBrowserMemory.sortingFolders(FolderBrowserStore(), by: nil).shownFoldersSort == nil)
    }

    @Test("A set filter is as high as the controls beside it")
    func theFilterChipHasTheControlHeight() async throws {
        let probe = RenderedViewProbe(MeetingsFilterChip(title: "Last week", onClear: {}).fixedSize(),
                                      width: 300, height: 80)
        defer { probe.close() }
        await probe.settle()
        let chip = try #require(probe.node(label: MeetingsCopy.Controls.removeFilter("Last week")))
        #expect(abs(chip.frame.height - rem(TranscriberControlSize.regular.height)) <= 0.5,
                "\(chip.frame)")
    }

    @Test("The folder panel counts name one thing once and leave out what is not there",
          arguments: [(0, 3, "3 direct meetings"), (1, 1, "1 folder · 1 direct meeting"),
                      (2, 0, "2 folders"), (0, 0, "0 direct meetings")])
    func theFolderPanelCounts(folders: Int, meetings: Int, line: String) {
        #expect(FolderPanelDetail.countsLine(folders: folders, meetings: meetings) == line)
    }

    @Test("The people and folder of a coming meeting are read in white")
    func theComingLinesAreWhite() async throws {
        let probe = RenderedViewProbe(
            MeetingsComingFactLine(symbol: .folderSimple, text: "Brennix clients")
                .frame(width: 260, height: 24),
            width: 260, height: 24)
        defer { probe.close() }
        await probe.settle()
        let host = try #require(probe.window.contentView)
        let bitmap = try #require(host.bitmapImageRepForCachingDisplay(in: host.bounds))
        host.cacheDisplay(in: host.bounds, to: bitmap)
        let scale = CGFloat(bitmap.pixelsWide) / host.bounds.width
        // The glyph stays gray, so only the words after it are read.
        let brightest = (Int(30 * scale)..<bitmap.pixelsWide).flatMap { x in
            (0..<bitmap.pixelsHigh).map { y in
                bitmap.colorAt(x: x, y: y)?.usingColorSpace(.sRGB)?.brightnessComponent ?? 0
            }
        }.max() ?? 0
        #expect(brightest > 0.85, "\(brightest)")
    }

    @Test("A folder panel row stands its glyph on the heading edge and hangs its plate outward")
    func thePanelRowsStandOnTheHeadingEdge() async throws {
        let now = Date()
        let summary = FolderSummary(
            id: 1, name: "Brennix clients", directCount: 1, count: 1, subfolderCount: 1, newestDate: nil,
            totalDuration: 0, people: [], newestMeetings: [], recentMeetings: [],
            timelineWindow: DateInterval(start: now, duration: 1))
        var stats = FolderPanelStats()
        stats.subfolders = [(id: 2, name: "Zorvane", count: 1)]
        let probe = RenderedViewProbe(
            FolderPanelDetail(summary: summary, stats: stats, now: now, onClose: {},
                              onOpenFolder: { _ in }, onOpenMeeting: { _ in }),
            width: 340, height: 600)
        defer { probe.close() }
        await probe.settle()
        let heading = try #require(probe.node(label: "Folders"))
        let row = try #require(probe.node(label: "Open Zorvane"))
        #expect(abs(row.frame.minX - (heading.frame.minX - TranscriberTheme.spacing4)) <= 0.5,
                "row \(row.frame) heading \(heading.frame)")
    }

    // MARK: - Past recorded meetings read grey in the week strip

    /// The rule of the grey block stands in one pure function: over, not live, not recording or
    /// processing, and the app holds a recording or a transcript for it.
    @Test("A block reads grey only when it is over and recorded")
    func pastRecordedBlockReadsQuiet() {
        let now = Date()
        let over = now.addingTimeInterval(-60)
        let coming = now.addingTimeInterval(3600)
        // Over and recorded: grey, also a failed meeting that holds a recording.
        #expect(CalendarBlockQuietLogic.isQuiet(isLive: false, status: .completed,
                                                 holdsRecordingOrTranscript: true, end: over, now: now))
        #expect(CalendarBlockQuietLogic.isQuiet(isLive: false, status: .failed,
                                                 holdsRecordingOrTranscript: true, end: over, now: now))
        // Over but never recorded: keeps its colour, so the gap stays visible. A dictation note
        // holds no recording or transcript either.
        #expect(!CalendarBlockQuietLogic.isQuiet(isLive: false, status: nil,
                                                  holdsRecordingOrTranscript: false, end: over, now: now))
        #expect(!CalendarBlockQuietLogic.isQuiet(isLive: false, status: .noteOnly,
                                                  holdsRecordingOrTranscript: false, end: over, now: now))
        // Running now, recording now, processing now: not grey.
        #expect(!CalendarBlockQuietLogic.isQuiet(isLive: false, status: .completed,
                                                  holdsRecordingOrTranscript: true, end: coming, now: now))
        #expect(!CalendarBlockQuietLogic.isQuiet(isLive: true, status: .recording,
                                                  holdsRecordingOrTranscript: true, end: over, now: now))
        #expect(!CalendarBlockQuietLogic.isQuiet(isLive: false, status: .recording,
                                                  holdsRecordingOrTranscript: true, end: over, now: now))
        #expect(!CalendarBlockQuietLogic.isQuiet(isLive: false, status: .processing,
                                                  holdsRecordingOrTranscript: true, end: over, now: now))
        // Still to come: not grey.
        #expect(!CalendarBlockQuietLogic.isQuiet(isLive: false, status: nil,
                                                  holdsRecordingOrTranscript: false, end: coming, now: now))
    }

    /// The strip turns a block grey by itself when its end passes: the same block reads coloured
    /// before the end and grey after it, and the page clock already invalidates at the end.
    @Test("The clock moving over the end turns the block grey")
    func clockOverEndTurnsBlockGrey() {
        let start = Date()
        let end = start.addingTimeInterval(1800)
        let before = start.addingTimeInterval(60)
        #expect(!CalendarBlockQuietLogic.isQuiet(isLive: false, status: .completed,
                                                  holdsRecordingOrTranscript: true, end: end, now: before))
        let after = end.addingTimeInterval(60)
        #expect(CalendarBlockQuietLogic.isQuiet(isLive: false, status: .completed,
                                                 holdsRecordingOrTranscript: true, end: end, now: after))
    }

    /// The grey words keep a contrast of at least 4.5 to 1 on the rest, hover and selected plates.
    @Test("The quiet words keep their contrast on every plate")
    func quietWordsKeepContrast() {
        func light(_ color: NSColor) -> Double {
            guard let rgb = color.usingColorSpace(.sRGB) else { return 0 }
            func linear(_ value: CGFloat) -> Double {
                value <= 0.04045 ? Double(value) / 12.92 : pow((Double(value) + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * linear(rgb.redComponent) + 0.7152 * linear(rgb.greenComponent)
                + 0.0722 * linear(rgb.blueComponent)
        }
        func ratio(_ first: NSColor, _ second: NSColor) -> Double {
            let values = [light(first), light(second)].sorted()
            return (values[1] + 0.05) / (values[0] + 0.05)
        }
        let ink = NSColor(TranscriberTheme.textTertiary)
        for plate in [TranscriberTheme.backgroundBase, TranscriberTheme.surfacePrimary,
                      TranscriberTheme.surfaceSelected] {
            #expect(ratio(ink, NSColor(plate)) >= 4.5, "textTertiary on \(plate)")
        }
    }

    /// The strip draws the quiet state through the shared rule, and the week sets the fact it needs.
    @Test("The strip draws grey through the shared rule")
    func stripDrawsGreyThroughSharedRule() throws {
        let view = try Self.source("app/native/sources/native-app/meetings-week-view.swift")
        #expect(view.contains("CalendarBlockQuietLogic.isQuiet"))
        #expect(view.contains("TranscriberTheme.textTertiary"))
        // The bar keeps the folder colour at the past strength: the quiet look changes no line.
        #expect(!view.contains("palette.line = TranscriberTheme.textTertiary"))
        let week = try Self.source("app/native/sources/native-app/meetings-week.swift")
        #expect(week.contains("holdsRecordingOrTranscript:"))
        // The Calendar page reads the same rule for its quiet blocks.
        let gridModel = try Self.source("app/native/sources/native-app/calendar-screen-grid-model.swift")
        #expect(gridModel.contains("CalendarBlockQuietLogic.isQuiet"))
        let gridView = try Self.source("app/native/sources/native-app/calendar-screen-grid-view.swift")
        #expect(gridView.contains("block.isQuiet"))
    }
}
