// ───────────────────────────────────────────────────────────────
// MODULE: Design Parts Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import SwiftUI
import Testing
@testable import TranscriberApp

@MainActor
private func fitting(_ view: some View, width: CGFloat? = nil) -> CGSize {
    let sized = width.map { AnyView(view.frame(width: $0).fixedSize(horizontal: false, vertical: true)) }
        ?? AnyView(view.fixedSize())
    return NSHostingView(rootView: sized).fittingSize
}

@Suite("Design parts: menus", .serialized)
@MainActor
struct DesignPartsMenuTests {
    @Test("A group caption reads at the size of its rows")
    func captionSize() {
        let caption = fitting(TranscriberActionSectionHeader(title: "Organize")).width
        let row = TranscriberTableMeasurement.textWidth("Organize", size: TranscriberStep.text13, weight: .medium)
        #expect(caption >= row + 2 * TranscriberListMetrics.menuRowSidePadding - 1)
    }

    @Test("Only a chosen destructive row takes the red plate")
    func dangerPlate() {
        let delete = TranscriberAction(id: "d", title: "Delete", symbol: "trash", role: .destructive)
        let open = TranscriberAction(id: "o", title: "Open", symbol: "folder")
        #expect(TranscriberActionPanelLogic.plateTint(of: delete, isSelected: true) != nil)
        #expect(TranscriberActionPanelLogic.plateTint(of: delete, isSelected: false) == nil)
        #expect(TranscriberActionPanelLogic.plateTint(of: open, isSelected: true) == nil)
    }
}

@Suite("Design parts: search", .serialized)
@MainActor
struct DesignPartsSearchTests {
    @Test("The kinds stand as chips once something is searched, and the button names the order only")
    func kindsOnce() {
        #expect(GlobalSearchRowLogic.showsScopeChips(showsStartChoices: false, isPreviewing: false, hasPerson: false))
        #expect(!GlobalSearchRowLogic.showsScopeChips(showsStartChoices: true, isPreviewing: false, hasPerson: false))
        #expect(!GlobalSearchRowLogic.showsScopeChips(showsStartChoices: false, isPreviewing: false, hasPerson: true))
        #expect(GlobalSearchSort.buttonTitle(.date) == "By date")
    }

    @Test("Before typing, a chosen kind offers the way back to All after every other button")
    func allIsOfferedBack() {
        #expect(GlobalSearchRowLogic.offeredScopes(for: .all) == GlobalSearchRowLogic.startScopes)
        #expect(GlobalSearchRowLogic.offeredScopes(for: .kind(.meeting)) == GlobalSearchRowLogic.startScopes + [.all])
    }

    @Test("A second title line adds its height to that row and every row under it")
    func tallRowsMoveTheCut() {
        let plain = GlobalSearchPanelLayout.rowEdges(sections: [3])
        let tall = GlobalSearchPanelLayout.rowEdges(sections: [3], tall: [1])
        let line = GlobalSearchPanelLayout.secondTitleLineHeight
        #expect(tall == [plain[0], plain[1] + line, plain[2] + line])
    }
}

@Suite("Design parts: tags and chips", .serialized)
@MainActor
struct DesignPartsTagTests {
    private let names = ["Product", "Design partners", "Quarterly planning", "Hiring", "Research"]

    private func group(_ tags: [String]) -> TranscriberTagGroup {
        TranscriberTagGroup(title: "Tags", tags: tags.map { .init(id: $0, label: $0) }, style: .removable,
                            onRemove: { _ in }, onAdd: {})
    }

    @Test("Many tags wrap to more lines and none is left out")
    func tagsWrap() {
        let one = fitting(group(["Product"]), width: 240).height
        let many = fitting(group(names), width: 240).height
        #expect(many >= 3 * one)
    }

    @Test("A tag with a remove action draws its cross inside the tag")
    func crossInsideTheTag() {
        let tag = TranscriberTagGroup.Tag(id: "a", label: "Product")
        let plain = fitting(TranscriberRemovableTag(tag: tag, isFocused: false))
        let removable = fitting(TranscriberRemovableTag(tag: tag, isFocused: false) {})
        #expect(removable.width > plain.width + TranscriberTheme.glyphSmall)
        #expect(removable.height == plain.height)
        #expect(plain.height == rem(TranscriberControlSize.compact.height))
    }

    @Test("A chip's count stands in its own box and is still spoken with the name")
    func countBox() {
        let joined = fitting(TranscriberChoiceChip(title: "All 6") {}).width
        let boxed = fitting(TranscriberChoiceChip(title: "All", count: 6) {}).width
        #expect(boxed > joined)
    }
}

@Suite("Design parts: fields and dates", .serialized)
@MainActor
struct DesignPartsFieldTests {
    private static let calendar = Calendar(identifier: .gregorian)

    private static func day(_ month: Int, _ day: Int, year: Int = 2026) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
    }

    @Test("A ticked box and a chosen radio wear the dark face of the main button with a white mark")
    func darkMarks() {
        #expect(TranscriberCheckMarkInk.fill == TranscriberTheme.surfaceMark)
        #expect(TranscriberCheckMarkInk.mark == TranscriberTheme.textPrimary)
    }

    @Test("An off switch is lighter than a disabled edge")
    func offTrack() {
        #expect(TranscriberSwitchStyle.trackOffHex == TranscriberTheme.surfaceMarkHex)
        #expect(TranscriberSwitchStyle.trackOffHex != TranscriberTheme.listBorderHex)
    }

    @Test("One picked day is a range, a second one stretches it and an earlier one swaps the ends")
    func rangePicks() {
        var selection = TranscriberRangeSelection()
        selection.pick(Self.day(10, 16))
        #expect(selection.first == selection.last)
        #expect(selection.awaitsEnd)
        selection.pick(Self.day(10, 6))
        #expect(selection.first == Self.day(10, 6))
        #expect(selection.last == Self.day(10, 16))
        #expect(selection.contains(Self.day(10, 6)) && selection.contains(Self.day(10, 16)))
        #expect(!selection.contains(Self.day(10, 17)))
        selection.pick(Self.day(10, 20))
        #expect(selection.first == Self.day(10, 20) && selection.last == Self.day(10, 20))
    }

    @Test("Picked days keep both ends whole and name themselves on the chip")
    func rangeFilter() {
        let range = MeetingDateRange(Self.day(10, 16), Self.day(10, 6), calendar: Self.calendar)
        let now = Self.day(12, 1)
        #expect(range.label(now: now, calendar: Self.calendar) == "6 to 16 Oct")
        #expect(MeetingDateRange(Self.day(10, 9), Self.day(10, 9), calendar: Self.calendar)
            .label(now: now, calendar: Self.calendar) == "9 Oct")
        #expect(MeetingDateRange(Self.day(9, 28), Self.day(10, 3), calendar: Self.calendar)
            .label(now: now, calendar: Self.calendar) == "28 Sep to 3 Oct")
        #expect(MeetingDateRange(Self.day(12, 28), Self.day(1, 3, year: 2027), calendar: Self.calendar)
            .label(now: now, calendar: Self.calendar) == "28 Dec 2026 to 3 Jan 2027")
        let filter = MeetingBrowserFilter.dates(range)
        let from = MeetingBrowserLogic.threshold(for: filter, now: now, calendar: Self.calendar)
        let before = MeetingBrowserLogic.upperBound(for: filter, calendar: Self.calendar)
        func holds(_ date: Date) -> Bool {
            MeetingBrowserLogic.holds(ISO8601DateFormatter().string(from: date), from: from, before: before)
        }
        #expect(holds(Self.day(10, 6)))
        #expect(holds(Self.calendar.date(bySettingHour: 23, minute: 59, second: 0, of: Self.day(10, 16))!))
        #expect(!holds(Self.day(10, 17)))
        #expect(!holds(Self.day(10, 5)))
    }

    @Test("Pick dates opens a page that draws itself, and only Escape leaves it by key")
    func pickDatesPage() {
        var action = TranscriberAction(id: "range-pick", title: "Pick dates…", symbol: "calendar")
        action.customPage = TranscriberActionCustomPage(width: 262) { AnyView(EmptyView()) }
        let root = [TranscriberActionSection(id: "date", actions: [action])]
        var panel = TranscriberActionPanelState()
        panel.open()
        #expect(panel.choose(action, in: root[0]) == nil)
        #expect(panel.pageTitle == "Pick dates")
        func leavesToPage(_ command: TranscriberListCommand) -> Bool {
            if case .ignored = panel.handle(command, root: root) { return true }
            return false
        }
        #expect(leavesToPage(.moveDown))
        #expect(leavesToPage(.activate))
        #expect(!leavesToPage(.escape))
        #expect(panel.pageTitle == nil && panel.isOpen)
    }

    @Test("A drop area asks for the release while a file is held over it")
    func dropWords() {
        let model = TranscriberDropAreaModel(prompt: "Drop here", heldPrompt: "Let go", hint: "h", chooseTitle: "c")
        #expect(model.shownPrompt(isHeld: false) == "Drop here")
        #expect(model.shownPrompt(isHeld: true) == "Let go")
    }
}

@Suite("Design parts: badges, tables, questions and notices", .serialized)
@MainActor
struct DesignPartsSurfaceTests {
    @Test("Every badge is 20 points high and a naming one takes the pressed wash")
    func badge() {
        for badge in [TranscriberBadge(text: "2 open"), TranscriberBadge(text: "Recording", tone: .destructive)] {
            #expect(abs(fitting(badge).height - rem(20)) <= 0.5)
        }
        #expect(TranscriberBadge.fill(.neutral)
            == TranscriberTheme.textPrimary.opacity(TranscriberTheme.stateOverlayPressed))
    }

    @Test("A folder is told apart by weight, and dates take the size of the row")
    func treeRows() {
        let folder = TranscriberFolderTreeRowContent(kind: .folder(isOpen: true, symbol: .folderSimple),
                                                     depth: 0, name: "Hiring", spoken: "Hiring")
        let meeting = TranscriberFolderTreeRowContent(kind: .meeting(glyph: .symbol("waveform")),
                                                      depth: 1, name: "Hiring plan", spoken: "Hiring plan")
        #expect(folder.nameWeight == .semibold)
        #expect(meeting.nameWeight == .regular)
        let length = FoldersPageColumns.widths()[.length] ?? 0
        #expect(length >= TranscriberTableMeasurement.textWidth("99h 59m", size: TranscriberStep.text13))
    }

    @Test("A delete question keeps Return on Cancel and gives Delete Command-Delete")
    func deleteQuestion() {
        let header = TranscriberRecordingConfirmation.Header(title: "Delete \"Hiring\"?",
                                                             message: "Subfolders will be kept.")
        let actions = TranscriberRecordingConfirmation.Actions.delete(cancel: "Cancel", confirm: "Delete",
                                                                      canConfirm: true)
        let content = TranscriberConfirmationContent.make(header: header, actions: actions)
        #expect(content.choices.map(\.title) == ["Cancel", "Delete"])
        #expect(content.choices.map(\.role) == [.cancel, .destructive])
        #expect(content.message == header.message)
        let buttons = TranscriberRecordingConfirmation.make(header: header, actions: actions).buttons
        #expect(buttons.map(\.keyEquivalent) == ["\r", "\u{8}"])
        #expect(buttons.last?.keyEquivalentModifierMask == [.command])
        let width = TranscriberConfirmationAlert.cardWidth(content: content, hostWidth: 1440,
                                                           hostIsPanel: false, screenWidth: 1440)
        #expect(width == rem(420))
    }

    @Test("A person's number boxes share one height and Edit has room under it")
    func personPanel() throws {
        let view = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("../../sources/native-app/person-card-view.swift")
        let source = try String(contentsOf: view, encoding: .utf8)
        #expect(source.contains("titleGap: PersonPanelLogic.headGap"))
        #expect(PersonPanelLogic.headGap == TranscriberStep.space8)
        // Both halves are needed: the row takes the tallest box, and each box fills it.
        #expect(source.contains(".fixedSize(horizontal: false, vertical: true)\n            }"))
        #expect(source.contains(".frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)"))
    }

    @Test("An Undo notice is one neutral box 40 high, and a warning stands without a box")
    func notices() {
        #expect(TranscriberNotice.panelIsBoxed(.info))
        #expect(!TranscriberNotice.panelIsBoxed(.warning))
        #expect(!TranscriberNotice.panelIsBoxed(.failure))
        #expect(TranscriberNotice.panelInk(.info) == nil)
        let undo = TranscriberNotice(style: .info, message: "Block removed.", actionTitle: "Undo", action: {})
        #expect(abs(fitting(undo, width: rem(600)).height - rem(40)) <= 1)
    }
}
