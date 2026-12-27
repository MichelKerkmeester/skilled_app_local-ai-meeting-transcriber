// ───────────────────────────────────────────────────────────────
// MODULE: Person Given Focus Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import HeadlessPresentationTestSupport
import Observation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

/// The holder a part under test stands behind. It takes the keyboard when it appears, so
/// removing it shows who takes the keyboard next.
@MainActor
@Observable
private final class PersonGivenFocusHolderModel {
    var showsField = true
    var holderPressed = false
}

/// A plain mutable box for a binding a probe passes to the part under test.
@MainActor
private final class PersonGivenFocusBox<Value> {
    var value: Value
    init(_ value: Value) { self.value = value }
}

/// The holder in front of the part under test, as in the panel divider probe.
private struct PersonGivenFocusHolderProbe<Content: View>: View {
    let model: PersonGivenFocusHolderModel
    @FocusState private var fieldFocused: Bool
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            if model.showsField {
                Text("Invented holder")
                    .focusable()
                    .focused($fieldFocused)
                    .onAppear { fieldFocused = true }
                    .onKeyPress(keys: [KeyEquivalent("a")]) { _ in
                        model.holderPressed = true
                        return .handled
                    }
            }
            content()
            Spacer(minLength: 0)
            Color.white
                .frame(height: 2)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.black)
        .padding(TranscriberTheme.spacing12)
    }
}

/// One card of the insights page alone, with the page focus state behind it, so a grip focus
/// arrival reads in the inputs the card already reads. The resting hover stands, as a card
/// under the pointer shows its grip.
@MainActor
private struct PersonGivenFocusCardProbe: View {
    let moved: PersonGivenFocusBox<[Int]>
    @FocusState private var focusedCard: InsightsCard?

    var body: some View {
        let inputs = InsightsCardsInputs(
            snapshot: nil, errorMessage: nil, range: .thirtyDays, metric: .words,
            layout: InsightsCardLayout(), focusedCard: focusedCard, draggedCard: nil,
            dropTarget: nil, narrow: false, columns: 2, tight: false, cardGap: 12,
            freeHeight: 0, modelTight: false, modelColumnWidth: 120, appColumnWidth: 120,
            wordsColumns: false, zoom: 1, day: Date(), openBreakdowns: [], pinnedDay: nil,
            streakPageIndex: 0, achievements: [], canExport: false, isRefreshing: false,
            isUpdating: false, showsCuriosities: false, reduceMotion: false,
            restingHoverIndex: nil, restingInteraction: nil, initialSection: .streak,
            reportsLayout: false, storyFolded: false, rankingRows: nil, rankingFailed: false)
        return InsightsEditableCard(
            card: .words, inputs: inputs, restingHover: true, focusedCard: $focusedCard,
            actions: InsightsCardEditingActions(
                move: { moved.value.append($0) }, hide: {}, sections: { [] },
                dragChanged: { _ in }, dragEnded: {}),
            dragSession: InsightsDragSession()
        ) {
            Text("Words body").frame(width: 320, height: 160)
        }
        .frame(width: 420, height: 300, alignment: .topLeading)
    }
}

/// The matching threshold cell of the dictionary form, with its steps recorded.
@MainActor
private struct PersonGivenFocusMatchProbe: View {
    let steps: PersonGivenFocusBox<[Int]>
    @FocusState private var focus: DictionaryCell?
    @State private var isPresented = false

    var body: some View {
        DictionaryMatchCell(
            showsMeter: true, threshold: 0.5, focus: $focus,
            focusValue: DictionaryCell(row: DictionaryTable.newRowID, column: .threshold),
            isRowHovered: false, isPresented: $isPresented,
            onStep: { steps.value.append($0) }, onSet: { _ in }, onOpen: {}, onTab: { _ in false })
        .frame(width: 320, height: 80, alignment: .topLeading)
    }
}

/// The record a direct gate probe reports to its test.
@MainActor
private final class PersonGivenFocusDirectProbeState {
    let steps = PersonGivenFocusBox(0)
    let reports = PersonGivenFocusBox<[Bool]>([])
}

/// One plain part behind the gate alone, with buttons beside it that mark a code move.
@MainActor
private struct PersonGivenFocusDirectProbe: View {
    let state: PersonGivenFocusDirectProbeState
    @FocusState private var focused: Bool
    @State private var codeGaveFocus = false

    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            Color.clear
                .frame(width: 240, height: 48)
                .contentShape(Rectangle())
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Direct part")
                .transcriberPersonGivenFocus(
                    isFocused: focused, clearFocus: { focused = false },
                    codeGaveFocus: $codeGaveFocus,
                    onFocusChange: { state.reports.value.append($0) })
                .focused($focused)
                .onKeyPress(.rightArrow) {
                    state.steps.value += 1
                    return .handled
                }
            Button("Mark code focus") {
                codeGaveFocus = true
                focused = true
            }
            Button("Mark code focus only") {
                codeGaveFocus = true
            }
            Button("Take focus only") {
                focused = true
            }
        }
    }
}

@Suite("Person given focus", .serialized)
@MainActor
struct PersonGivenFocusTests {
    @Test("removable tags take no Delete when nobody chose them")
    func tagsStealNoDelete() async throws {
        TranscriberFocusModality.shared.setInput(.pointer)
        let model = PersonGivenFocusHolderModel()
        let removed = PersonGivenFocusBox<[String]>([])
        let tags = [
            TranscriberTagGroup.Tag(id: "one", label: "Alpha"),
            TranscriberTagGroup.Tag(id: "two", label: "Beta"),
        ]
        let probe = RenderedViewProbe(
            PersonGivenFocusHolderProbe(model: model) {
                TranscriberTagGroup(title: "Tags", tags: tags, style: .removable,
                                    onRemove: { removed.value.append($0.id) })
            }, width: 520, height: 320)
        defer { probe.close() }
        await probe.settle(16, milliseconds: 25)
        #expect(!focusedLabels(probe).contains("Alpha") && !focusedLabels(probe).contains("Beta"),
                "a tag held the keyboard at open: \(focusedLabels(probe))")
        await leaveHolder(probe, model: model, keys: [(51, "\u{7F}")])
        #expect(removed.value.isEmpty,
                "Delete removed a tag nobody chose: \(removed.value), focused \(focusedLabels(probe))")
    }

    @Test("underline tabs change no selection when nobody gave them the keyboard")
    func underlineTabsStealNoSelection() async throws {
        // The render host setting stands in for keyboard navigation being on, which alone
        // lets a tab button take the keyboard in the real app too.
        TranscriberFocusModality.shared.setInput(.pointer)
        let model = PersonGivenFocusHolderModel()
        let selection = PersonGivenFocusBox("One")
        let probe = RenderedViewProbe(
            PersonGivenFocusHolderProbe(model: model) {
                TranscriberUnderlineTabs(options: ["One", "Two", "Three"],
                                         selection: Binding(get: { selection.value }, set: { selection.value = $0 }),
                                         accessibilityLabel: "Probe underline tabs", title: { $0 })
                    .environment(\.transcriberTabButtonsTakeFocus, true)
            }, width: 520, height: 320)
        defer { probe.close() }
        await probe.settle(16, milliseconds: 25)
        await leaveHolder(probe, model: model, keys: [(124, "\u{F703}")])
        #expect(selection.value == "One",
                "an arrow changed the tab nobody chose: \(selection.value), focused \(focusedLabels(probe))")
    }

    @Test("a given underline tab row still moves by arrow")
    func underlineTabsGivenRowMoves() async throws {
        TranscriberFocusModality.shared.setInput(.pointer)
        let selection = PersonGivenFocusBox("One")
        let probe = RenderedViewProbe(
            TranscriberUnderlineTabs(options: ["One", "Two", "Three"],
                                     selection: Binding(get: { selection.value }, set: { selection.value = $0 }),
                                     accessibilityLabel: "Probe underline tabs", title: { $0 })
                .environment(\.transcriberTabButtonsTakeFocus, true),
            width: 520, height: 320)
        defer { probe.close() }
        await probe.settle(16, milliseconds: 25)
        #expect(await walkAndSend(probe, attempts: 6, send: { sendKeyPair(probe.window, 124, "\u{F703}") },
                                 check: { selection.value != "One" }),
                "the right arrow after the key loop gave the row the keyboard changed no tab: \(selection.value), focused \(focusedLabels(probe))")
    }

    @Test("toolbar tabs change no selection when nobody gave them the keyboard")
    func toolbarTabsStealNoSelection() async throws {
        // The render host setting stands in for keyboard navigation being on, as above.
        TranscriberFocusModality.shared.setInput(.pointer)
        let model = PersonGivenFocusHolderModel()
        let selection = PersonGivenFocusBox("One")
        let probe = RenderedViewProbe(
            PersonGivenFocusHolderProbe(model: model) {
                TranscriberToolbarTabs(tabs: ["One", "Two", "Three"].map {
                    TranscriberToolbarTab(id: $0, title: $0, symbol: "gearshape")
                }, selection: Binding(get: { selection.value }, set: { selection.value = $0 }),
                    accessibilityLabel: "Probe toolbar tabs")
                    .environment(\.transcriberTabButtonsTakeFocus, true)
            }, width: 520, height: 320)
        defer { probe.close() }
        await probe.settle(16, milliseconds: 25)
        await leaveHolder(probe, model: model, keys: [(124, "\u{F703}")])
        #expect(selection.value == "One",
                "an arrow changed the tab nobody chose: \(selection.value), focused \(focusedLabels(probe))")
    }

    @Test("a given toolbar tab row still moves by arrow")
    func toolbarTabsGivenRowMoves() async throws {
        TranscriberFocusModality.shared.setInput(.pointer)
        let selection = PersonGivenFocusBox("One")
        let probe = RenderedViewProbe(
            TranscriberToolbarTabs(tabs: ["One", "Two", "Three"].map {
                TranscriberToolbarTab(id: $0, title: $0, symbol: "gearshape")
            }, selection: Binding(get: { selection.value }, set: { selection.value = $0 }),
                accessibilityLabel: "Probe toolbar tabs")
                .environment(\.transcriberTabButtonsTakeFocus, true),
            width: 520, height: 320)
        defer { probe.close() }
        await probe.settle(16, milliseconds: 25)
        #expect(await walkAndSend(probe, attempts: 6, send: { sendKeyPair(probe.window, 124, "\u{F703}") },
                                 check: { selection.value != "One" }),
                "the right arrow after the key loop gave the row the keyboard changed no tab: \(selection.value), focused \(focusedLabels(probe))")
    }

    @Test("the bar chart pins no bar when nobody gave it the keyboard, and Return still pins a given chart")
    func barChartStealNoPin() async throws {
        TranscriberFocusModality.shared.setInput(.pointer)
        let model = PersonGivenFocusHolderModel()
        let pinned = PersonGivenFocusBox<Date?>(nil)
        let day = Date(timeIntervalSince1970: 1_700_000_000)
        let points = (0..<5).map { index in
            TranscriberBarChartPoint(id: "bar-\(index)",
                                     date: day.addingTimeInterval(Double(index) * 86_400),
                                     value: Double(index + 1), dateLabel: "Day \(index + 1)")
        }
        let probe = RenderedViewProbe(
            PersonGivenFocusHolderProbe(model: model) {
                TranscriberBarChart(points: points, accessibilityLabel: "Probe bar chart",
                                    unitName: "words",
                                    pinned: Binding(get: { pinned.value }, set: { pinned.value = $0 }))
                    .frame(width: 420, height: 220)
            }, width: 520, height: 420)
        defer { probe.close() }
        await probe.settle(16, milliseconds: 25)
        await leaveHolder(probe, model: model, keys: [(124, "\u{F703}"), (36, "\r")])
        #expect(pinned.value == nil,
                "Return pinned a bar nobody chose: \(String(describing: pinned.value)), focused \(focusedLabels(probe))")
        #expect(await walkAndSend(probe, attempts: 4, send: {
            sendKeyPair(probe.window, 124, "\u{F703}")
            sendKeyPair(probe.window, 36, "\r")
        }, check: { pinned.value != nil }),
                "Return after the key loop gave the chart the keyboard pinned no bar: focused \(focusedLabels(probe))")
    }

    @Test("the line chart draws no cursor for an arrow when nobody gave it the keyboard, and arrows still move a given chart")
    func lineChartStealNoCursor() async throws {
        TranscriberFocusModality.shared.setInput(.pointer)
        let model = PersonGivenFocusHolderModel()
        let points = (0..<4).map { index in
            TranscriberLineChartPoint(id: index, axisLabel: "Week \(index + 1)",
                                      value: Double(index + 1), valueText: "\(index + 1) words")
        }
        let probe = RenderedViewProbe(
            PersonGivenFocusHolderProbe(model: model) {
                TranscriberLineChart(points: points, accessibilityLabel: "Probe line chart")
                    .frame(width: 420, height: 220)
            }, width: 520, height: 420)
        defer { probe.close() }
        await probe.settle(16, milliseconds: 25)
        #expect(probe.node(label: "Probe line chart") != nil,
                "no line chart node in \(probe.strings)")
        await leaveHolder(probe, model: model, keys: [])
        let steadyBitmap = windowBitmap(probe)
        #expect(steadyBitmap != nil, "no bitmap of the line chart at rest")
        sendKeyPair(probe.window, 124, "\u{F703}")
        await probe.settle(8, milliseconds: 25)
        #expect(windowBitmap(probe) == steadyBitmap,
                "an arrow drew a cursor on a chart nobody chose, focused \(focusedLabels(probe))")
        #expect(await walkAndSend(probe, attempts: 4, send: { sendKeyPair(probe.window, 124, "\u{F703}") },
                                 check: { windowBitmap(probe) != steadyBitmap }),
                "the right arrow after the key loop gave the chart the keyboard drew no cursor")
    }

    @Test("the calendar heatmap reads no day for an arrow when nobody gave it the keyboard, and arrows still read a given chart")
    func heatmapStealNoDay() async throws {
        TranscriberFocusModality.shared.setInput(.pointer)
        let model = PersonGivenFocusHolderModel()
        let start = Date(timeIntervalSince1970: 1_700_000_000)
        let days = (0..<14).map { index in
            TranscriberCalendarHeatmapDay(date: start.addingTimeInterval(Double(index) * 86_400), value: index + 1)
        }
        let probe = RenderedViewProbe(
            PersonGivenFocusHolderProbe(model: model) {
                TranscriberCalendarHeatmap(days: days, now: start.addingTimeInterval(13 * 86_400),
                                           accessibilityLabel: "Probe heatmap")
            }, width: 620, height: 520)
        defer { probe.close() }
        await probe.settle(16, milliseconds: 25)
        #expect(probe.node(label: "Probe heatmap") != nil,
                "no heatmap node in \(probe.strings)")
        await leaveHolder(probe, model: model, keys: [])
        let steadyBitmap = windowBitmap(probe)
        #expect(steadyBitmap != nil, "no bitmap of the heatmap at rest")
        sendKeyPair(probe.window, 124, "\u{F703}")
        await probe.settle(8, milliseconds: 25)
        #expect(windowBitmap(probe) == steadyBitmap,
                "an arrow read a day nobody chose, focused \(focusedLabels(probe))")
        #expect(await walkAndSend(probe, attempts: 24, send: { sendKeyPair(probe.window, 124, "\u{F703}") },
                                 check: { windowBitmap(probe) != steadyBitmap }),
                "the right arrow after the key loop gave the chart the keyboard read no day")
    }

    @Test("the match cell steps no threshold when nobody gave it the keyboard, and arrows still step a given cell")
    func matchCellStealNoStep() async throws {
        TranscriberFocusModality.shared.setInput(.pointer)
        let model = PersonGivenFocusHolderModel()
        let steps = PersonGivenFocusBox<[Int]>([])
        let probe = RenderedViewProbe(
            PersonGivenFocusHolderProbe(model: model) {
                PersonGivenFocusMatchProbe(steps: steps)
            }, width: 520, height: 320)
        defer { probe.close() }
        await probe.settle(16, milliseconds: 25)
        await leaveHolder(probe, model: model, keys: [(124, "\u{F703}")])
        #expect(steps.value.isEmpty,
                "an arrow stepped a threshold nobody chose: \(steps.value), focused \(focusedLabels(probe))")
        #expect(await walkAndSend(probe, attempts: 4, send: { sendKeyPair(probe.window, 124, "\u{F703}") },
                                 check: { steps.value == [1] }),
                "the right arrow after the key loop gave the cell the keyboard stepped nothing: \(steps.value)")
    }

    @Test("the contact cell shows its words for no stolen focus")
    func contactCellPlateFollowsGivenFocus() async throws {
        TranscriberFocusModality.shared.setInput(.pointer)
        let model = PersonGivenFocusHolderModel()
        let label = PeopleTable.contactLabel(3, of: 10)
        let probe = RenderedViewProbe(
            PersonGivenFocusHolderProbe(model: model) {
                PeopleContactCell(count: 3, total: 10)
                    .frame(width: 320, height: 80, alignment: .topLeading)
                    .padding(.top, 40)
            }, width: 520, height: 320)
        defer { probe.close() }
        await probe.settle(16, milliseconds: 25)
        #expect(probe.node(label: label) != nil, "no contact cell node in \(probe.strings)")
        let restPlate = try #require(brightPixelsAbove(probe, label: label),
                                     "no bitmap above the contact cell at rest")
        #expect(await focusHolder(probe, model: model),
                "the holder never took the keyboard, so its leaving proves nothing: focused \(focusedLabels(probe))")
        model.showsField = false
        await probe.settle(20, milliseconds: 25)
        #expect(brightPixelsAbove(probe, label: label) == restPlate,
                "the contact cell showed its words plate after the holder left with nobody giving it the keyboard")

    }

    @Test("the insights grip still moves a given card by arrow")
    func insightsGripArrowMovesGivenCard() async throws {
        TranscriberFocusModality.shared.setInput(.pointer)
        let moved = PersonGivenFocusBox<[Int]>([])
        let probe = RenderedViewProbe(
            PersonGivenFocusCardProbe(moved: moved), width: 620, height: 520)
        defer { probe.close() }
        await probe.settle(16, milliseconds: 25)
        try await focusByAccessibility(probe, label: "Reorder Most-used words")
        sendKeyPair(probe.window, 125, "\u{F701}")
        await probe.settle(8, milliseconds: 25)
        #expect(moved.value == [1],
                "the down arrow after assistive focus on the grip moved no card: \(moved.value), focused \(focusedLabels(probe))")
    }

    @Test("a palette row takes no hint when nobody gave it the keyboard, and a press still inserts a given row")
    func paletteStealNoInsert() async throws {
        TranscriberFocusModality.shared.setInput(.pointer)
        let model = PersonGivenFocusHolderModel()
        let inserted = PersonGivenFocusBox<[TemplateBlockKind]>([])
        let state = TemplateBlocksWorkspaceState()
        let probe = RenderedViewProbe(
            PersonGivenFocusHolderProbe(model: model) {
                TemplateBlocksPalette(
                    hasLayout: true, isReadOnly: false, state: state, rowFrames: .constant([:]),
                    onInsertAfterChosen: { inserted.value.append($0) },
                    onInsertBlankAfterChosen: {}, onTag: { _ in },
                    onDragChanged: { _, _ in }, onDragEnded: { _, _ in })
                    .frame(width: 320, height: 420, alignment: .topLeading)
            }, width: 520, height: 620)
        defer { probe.close() }
        await probe.settle(16, milliseconds: 25)
        await leaveHolder(probe, model: model, keys: [(36, "\r")])
        #expect(inserted.value.isEmpty && state.hintKind == nil,
                "a palette row took the keyboard nobody gave: inserted \(inserted.value), hint \(String(describing: state.hintKind)), focused \(focusedLabels(probe))")
        TranscriberHeadlessPresentationOrderInTransparent(probe.window)
        await probe.settle(6, milliseconds: 25)
        pressNode(probe, label: "Summary. A short overview of the meeting.")
        await probe.settle(8, milliseconds: 25)
        #expect(inserted.value.count == 1 && state.hintKind == .summary,
                "a press on a palette row inserted no block and took no hint: \(inserted.value), hint \(String(describing: state.hintKind)), focused \(focusedLabels(probe))")
    }

    @Test("a chosen chat skills row still selects by Return")
    func chatRowReturnSelectsChosenRow() async throws {
        TranscriberFocusModality.shared.setInput(.pointer)
        let fixture = try Fixture.make()
        fixture.addChatSkills()
        let probe = RenderedViewProbe(
            ChatSkillsManagerView(appState: fixture.controller.appState, controller: fixture.controller,
                                  onClose: {}, initialSelection: "template-hiring"),
            width: 760, height: 600)
        defer { probe.close() }
        await probe.settle(20, milliseconds: 25)
        let row = try #require(probe.node(label: "Daily"), "no Daily skill row in \(probe.strings)")
        row.focus()
        await probe.settle(8, milliseconds: 25)
        sendKeyPair(probe.window, 36, "\r")
        await probe.settle(10, milliseconds: 25)
        #expect(probe.strings.contains("Your daily stand-up summary layout."),
                "Return on the chosen row showed no Daily detail: \(probe.strings)")
    }

    @Test("Tab arms an arrival and typing, a shortcut, a letter and a press end it")
    func tabArrivalFact() throws {
        #expect(TranscriberFocusModalityLogic.tabArrival(for: .keyDown, keyCode: 48) == true)
        #expect(TranscriberFocusModalityLogic.tabArrival(for: .keyDown, keyCode: 0) == false)
        #expect(TranscriberFocusModalityLogic.tabArrival(for: .keyDown, keyCode: 124) == false)
        #expect(TranscriberFocusModalityLogic.tabArrival(for: .leftMouseDown) == false)
        #expect(TranscriberFocusModalityLogic.tabArrival(for: .keyUp, keyCode: 48) == nil)
        #expect(TranscriberFocusModalityLogic.tabArrival(for: .mouseMoved) == nil)

        let modality = TranscriberFocusModality()
        func applyKey(_ keyCode: UInt16, _ characters: String, _ modifiers: NSEvent.ModifierFlags,
                      _ responder: TranscriberFocusModalityLogic.Responder) throws {
            let event = try #require(NSEvent.keyEvent(
                with: .keyDown, location: .zero, modifierFlags: modifiers,
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: 0,
                context: nil, characters: characters, charactersIgnoringModifiers: characters,
                isARepeat: false, keyCode: keyCode))
            modality.apply(event, responder: responder)
        }
        try applyKey(48, "\t", [], .control)
        #expect(modality.lastKeyWasTab && modality.lastInput == .keyboard,
                "Tab armed no arrival: tab \(modality.lastKeyWasTab), input \(modality.lastInput)")
        try applyKey(0, "a", [], .fieldEditor)
        #expect(!modality.lastKeyWasTab,
                "typing in a field left the Tab arrival armed")
        #expect(modality.lastInput == .keyboard,
                "typing in a field moved the ring modality: \(modality.lastInput)")
        try applyKey(48, "\t", [.shift], .fieldEditor)
        #expect(modality.lastKeyWasTab, "Shift-Tab in a field armed no arrival")
        try applyKey(18, "1", [.command], .control)
        #expect(!modality.lastKeyWasTab,
                "a Command shortcut left the Tab arrival armed")
        try applyKey(48, "\t", [], .textEditor)
        #expect(modality.lastKeyWasTab, "Tab in a text editor armed no arrival")
        try applyKey(0, "a", [], .control)
        #expect(!modality.lastKeyWasTab, "a letter after Tab left the arrival armed")
        let mouseDown = try #require(NSEvent.mouseEvent(
            with: .leftMouseDown, location: .zero, modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: 0,
            context: nil, eventNumber: 0, clickCount: 1, pressure: 1))
        modality.apply(mouseDown, responder: .control)
        #expect(!modality.lastKeyWasTab && modality.lastInput == .pointer,
                "a press left a Tab arrival armed: tab \(modality.lastKeyWasTab), input \(modality.lastInput)")
        modality.setInput(.keyboard)
        #expect(modality.lastKeyWasTab, "a direct keyboard set armed no arrival")
        modality.setInput(.pointer)
        #expect(!modality.lastKeyWasTab, "a direct pointer set left an arrival armed")
    }

    @Test("the gate hands a stolen focus back and keeps a press, a code move and a Tab arrival")
    func directGateKeepsGivenFocus() async throws {
        TranscriberFocusModality.shared.setInput(.pointer)
        let model = PersonGivenFocusHolderModel()
        let probeState = PersonGivenFocusDirectProbeState()
        let probe = RenderedViewProbe(
            PersonGivenFocusHolderProbe(model: model) {
                PersonGivenFocusDirectProbe(state: probeState)
            }, width: 520, height: 320)
        defer { probe.close() }
        await probe.settle(16, milliseconds: 25)
        TranscriberHeadlessPresentationOrderInTransparent(probe.window)
        await probe.settle(6, milliseconds: 25)
        await leaveHolder(probe, model: model, keys: [(124, "\u{F703}")])
        #expect(probeState.steps.value == 0 && !probeState.reports.value.contains(true),
                "the part stepped or reported focus nobody gave: steps \(probeState.steps.value), reports \(probeState.reports.value)")
        #expect(probe.node(label: "Mark code focus")?.press() == true,
                "no code move button to press")
        await probe.settle(8, milliseconds: 25)
        sendKeyPair(probe.window, 124, "\u{F703}")
        await probe.settle(8, milliseconds: 25)
        #expect(probeState.steps.value == 1 && probeState.reports.value.contains(true),
                "a code move the caller marked took no focus: steps \(probeState.steps.value), reports \(probeState.reports.value)")
        pressNode(probe, label: "Direct part")
        await probe.settle(8, milliseconds: 25)
        sendKeyPair(probe.window, 124, "\u{F703}")
        await probe.settle(8, milliseconds: 25)
        #expect(probeState.steps.value == 2,
                "a press on the part gave it no keyboard for the arrow: steps \(probeState.steps.value), reports \(probeState.reports.value)")
        #expect(await walkAndSend(probe, attempts: 4, send: { sendKeyPair(probe.window, 124, "\u{F703}") },
                                 check: { probeState.steps.value == 3 }),
                "a Tab walk gave the part no keyboard for the arrow: steps \(probeState.steps.value), reports \(probeState.reports.value)")
    }

    @Test("a code mark with no arrival behind it opens no gate when the holder leaves")
    func unspentCodeMarkOpensNoGate() async throws {
        TranscriberFocusModality.shared.setInput(.pointer)
        let model = PersonGivenFocusHolderModel()
        let probeState = PersonGivenFocusDirectProbeState()
        let probe = RenderedViewProbe(
            PersonGivenFocusHolderProbe(model: model) {
                PersonGivenFocusDirectProbe(state: probeState)
            }, width: 520, height: 320)
        defer { probe.close() }
        await probe.settle(16, milliseconds: 25)
        #expect(probe.node(label: "Mark code focus only")?.press() == true,
                "no mark only button to press")
        // The wait stands past the short life of a mark, so only an unspent mark remains.
        await probe.settle(20, milliseconds: 25)
        await leaveHolder(probe, model: model, keys: [(124, "\u{F703}")])
        #expect(probeState.steps.value == 0 && !probeState.reports.value.contains(true),
                "an unspent code mark opened the gate for a stolen focus: steps \(probeState.steps.value), reports \(probeState.reports.value)")
        // A direct set stands in for the arrival the focus engine makes when it hands the
        // keyboard to the part, as the key loop walks do for a Tab arrival.
        #expect(probe.node(label: "Take focus only")?.press() == true,
                "no take focus button to press")
        await probe.settle(8, milliseconds: 25)
        sendKeyPair(probe.window, 124, "\u{F703}")
        await probe.settle(8, milliseconds: 25)
        #expect(probeState.steps.value == 0 && !probeState.reports.value.contains(true),
                "an unspent code mark accepted a later arrival: steps \(probeState.steps.value), reports \(probeState.reports.value)")
    }

    @Test("a second press and a mark while the part holds the focus leave no mark for a stolen focus")
    func secondPressAndMarkLeaveNoGate() async throws {
        TranscriberFocusModality.shared.setInput(.pointer)
        let model = PersonGivenFocusHolderModel()
        // The holder stands hidden at open, so it takes the keyboard by appearing later,
        // as a field that joins the page does.
        model.showsField = false
        let probeState = PersonGivenFocusDirectProbeState()
        let probe = RenderedViewProbe(
            PersonGivenFocusHolderProbe(model: model) {
                PersonGivenFocusDirectProbe(state: probeState)
            }, width: 520, height: 320)
        defer { probe.close() }
        await probe.settle(16, milliseconds: 25)
        TranscriberHeadlessPresentationOrderInTransparent(probe.window)
        await probe.settle(6, milliseconds: 25)
        pressNode(probe, label: "Direct part")
        await probe.settle(8, milliseconds: 25)
        sendKeyPair(probe.window, 124, "\u{F703}")
        await probe.settle(8, milliseconds: 25)
        #expect(probeState.steps.value == 1 && probeState.reports.value.contains(true),
                "a press on the part gave it no keyboard for the arrow: steps \(probeState.steps.value), reports \(probeState.reports.value)")
        // The second press lands while the part already holds the keyboard, and the mark
        // button sets a code mark with no arrival behind it.
        pressNode(probe, label: "Direct part")
        await probe.settle(8, milliseconds: 25)
        #expect(probe.node(label: "Mark code focus only")?.press() == true,
                "no mark only button to press")
        await probe.settle(20, milliseconds: 25)
        sendKeyPair(probe.window, 124, "\u{F703}")
        await probe.settle(8, milliseconds: 25)
        #expect(probeState.steps.value == 2,
                "the part lost the keyboard a press gave it while it still held it: steps \(probeState.steps.value)")
        #expect(await focusHolder(probe, model: model),
                "the holder never took the keyboard, so its leaving proves nothing: focused \(focusedLabels(probe))")
        await probe.settle(8, milliseconds: 25)
        #expect(probeState.reports.value.last == false,
                "the part still reported the keyboard while the holder held it: \(probeState.reports.value)")
        let stepsAtLoss = probeState.steps.value
        let reportsAfterLoss = probeState.reports.value.count
        model.showsField = false
        await probe.settle(20, milliseconds: 25)
        sendKeyPair(probe.window, 124, "\u{F703}")
        await probe.settle(8, milliseconds: 25)
        #expect(probeState.steps.value == stepsAtLoss
                && !probeState.reports.value[reportsAfterLoss...].contains(true),
                "a mark left by a second press or a code mark opened the gate for a stolen focus: steps \(probeState.steps.value), reports \(probeState.reports.value)")
        // A direct set stands in for the arrival the focus engine makes when it hands the
        // keyboard to the part, as the key loop walks do for a Tab arrival.
        #expect(probe.node(label: "Take focus only")?.press() == true,
                "no take focus button to press")
        await probe.settle(8, milliseconds: 25)
        sendKeyPair(probe.window, 124, "\u{F703}")
        await probe.settle(8, milliseconds: 25)
        #expect(probeState.steps.value == stepsAtLoss
                && !probeState.reports.value[reportsAfterLoss...].contains(true),
                "a mark left by a second press or a code mark accepted a later arrival: steps \(probeState.steps.value), reports \(probeState.reports.value)")
    }

    /// Sends the holder a letter until it answers, which proves the holder held the keyboard,
    /// then removes it and sends the keys a stolen focus would swallow.
    private func leaveHolder<Content: View>(
        _ probe: RenderedViewProbe<Content>, model: PersonGivenFocusHolderModel,
        keys: [(UInt16, String)]
    ) async {
        #expect(await focusHolder(probe, model: model),
                "the holder never took the keyboard, so its leaving proves nothing: focused \(focusedLabels(probe))")
        model.showsField = false
        await probe.settle(20, milliseconds: 25)
        for (keyCode, characters) in keys {
            sendKeyPair(probe.window, keyCode, characters)
        }
        await probe.settle(8, milliseconds: 25)
    }

    /// Moves the keyboard to the named control as an assistive app does. The host stands as
    /// first responder first, as keys go to the first responder.
    private func focusByAccessibility<Content: View>(
        _ probe: RenderedViewProbe<Content>, label: String
    ) async throws {
        probe.window.makeFirstResponder(probe.window.contentView)
        let selector = NSSelectorFromString("setAccessibilityFocused:")
        let found = probe.nodes.first { $0.label == label && $0.node.responds(to: selector) }
            ?? probe.node(label: label)
        let node = try #require(found, "no control \(label)")
        node.focus()
        await probe.settle(8, milliseconds: 25)
    }

    /// Steps the key loop and sends one key at each stop until the check holds. The walk
    /// reports keyboard navigation as a Tab walk would, and puts the pointer modality back
    /// when it ends.
    private func walkAndSend<Content: View>(
        _ probe: RenderedViewProbe<Content>, attempts: Int,
        send: () -> Void, check: () -> Bool
    ) async -> Bool {
        TranscriberFocusModality.shared.setInput(.keyboard)
        defer { TranscriberFocusModality.shared.setInput(.pointer) }
        probe.window.makeFirstResponder(probe.window.contentView)
        for iteration in 0..<attempts {
            let following = iteration == 0
                ? probe.window.contentView
                : (probe.window.firstResponder as? NSView ?? probe.window.contentView)
            if let following {
                probe.window.selectKeyView(following: following)
            }
            await probe.settle(2, milliseconds: 20)
            send()
            await probe.settle(4, milliseconds: 20)
            if check() { return true }
        }
        return check()
    }

    private func focusedLabels<Content: View>(_ probe: RenderedViewProbe<Content>) -> [String] {
        probe.nodes.filter(\.isFocused).compactMap(\.label)
    }

    private func focusHolder<Content: View>(_ probe: RenderedViewProbe<Content>,
                                             model: PersonGivenFocusHolderModel) async -> Bool {
        model.showsField = true
        model.holderPressed = false
        for _ in 0..<20 where !model.holderPressed {
            sendKey(probe.window, keyCode: 0, characters: "a")
            await probe.settle(1, milliseconds: 20)
        }
        return model.holderPressed
    }

    /// A fresh bitmap of the whole hosted window, for a part whose cursor or tooltip is
    /// its only drawn answer to an arrow.
    private func windowBitmap<Content: View>(_ probe: RenderedViewProbe<Content>) -> Data? {
        guard let host = probe.window.contentView else { return nil }
        host.layoutSubtreeIfNeeded()
        let rect = host.bounds
        guard let bitmap = host.bitmapImageRepForCachingDisplay(in: rect) else { return nil }
        host.cacheDisplay(in: rect, to: bitmap)
        return bitmap.tiffRepresentation
    }

    /// Bright pixels in the strip above a cell frame, where its words plate stands while it
    /// holds the keyboard. A fresh bitmap of the whole host stands behind the count, as the
    /// panel divider probe reads its grip.
    private func brightPixelsAbove<Content: View>(
        _ probe: RenderedViewProbe<Content>, label: String
    ) -> Int? {
        guard let cellFrame = probe.node(label: label)?.frame,
              let host = probe.window.contentView else { return nil }
        host.layoutSubtreeIfNeeded()
        let rect = host.bounds
        guard let bitmap = host.bitmapImageRepForCachingDisplay(in: rect) else { return nil }
        host.cacheDisplay(in: rect, to: bitmap)
        let scale = CGFloat(bitmap.pixelsWide) / max(1, rect.width)
        let footIsFirstRow = (bitmap.colorAt(x: 1, y: 1)?.usingColorSpace(.sRGB)?.brightnessComponent ?? 0) > 0.8
        let center = probe.window.convertPoint(fromScreen: NSPoint(x: cellFrame.midX, y: cellFrame.minY - 12))
        var bright = 0
        for dx in stride(from: -60, through: 60, by: 4) {
            for dy in stride(from: -10, through: 10, by: 4) {
                let windowPoint = NSPoint(x: center.x + CGFloat(dx), y: center.y + CGFloat(dy))
                let fromFoot = Int(windowPoint.y * scale)
                let y = footIsFirstRow ? fromFoot : bitmap.pixelsHigh - 1 - fromFoot
                let x = Int(windowPoint.x * scale)
                guard x >= 0, x < bitmap.pixelsWide, y >= 0, y < bitmap.pixelsHigh else { continue }
                if (bitmap.colorAt(x: x, y: y)?.usingColorSpace(.sRGB)?.brightnessComponent ?? 0) > 0.5 {
                    bright += 1
                }
            }
        }
        return bright
    }

    /// Presses the centre of the named control. The window stands ordered in transparent
    /// before the press, as the panel divider probe orders its window.
    private func pressNode<Content: View>(_ probe: RenderedViewProbe<Content>, label: String) {
        guard let frame = probe.node(label: label)?.frame else {
            Issue.record("no control \(label) to press")
            return
        }
        pressPoint(probe.window, at: NSPoint(x: frame.midX, y: frame.midY))
    }

    /// Presses one screen point in a window.
    private func pressPoint(_ window: NSWindow, at screenPoint: NSPoint) {
        let point = window.convertPoint(fromScreen: screenPoint)
        for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
            guard let event = NSEvent.mouseEvent(
                with: type, location: point, modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
                context: nil, eventNumber: 0, clickCount: 1, pressure: 1) else { return }
            window.sendEvent(event)
        }
    }

    private func sendKeyPair(_ window: NSWindow, _ keyCode: UInt16, _ characters: String) {
        for type in [NSEvent.EventType.keyDown, .keyUp] {
            guard let event = NSEvent.keyEvent(
                with: type, location: .zero, modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
                context: nil, characters: characters, charactersIgnoringModifiers: characters,
                isARepeat: false, keyCode: keyCode) else { return }
            window.sendEvent(event)
        }
    }

    private func sendKey(_ window: NSWindow, keyCode: UInt16, characters: String) {
        guard let event = NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
            context: nil, characters: characters, charactersIgnoringModifiers: characters,
            isARepeat: false, keyCode: keyCode) else { return }
        window.sendEvent(event)
    }
}
