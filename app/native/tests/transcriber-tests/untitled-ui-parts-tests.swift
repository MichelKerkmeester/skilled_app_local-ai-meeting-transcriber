// ───────────────────────────────────────────────────────────────
// MODULE: Untitled UI Parts Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// What the shared parts owe a person at the keyboard and with VoiceOver, measured against the
// reference library they are based on: the keys of a Mac list and radio group, and spoken words
// for what a colour or a size alone says on screen.
import AppKit
import SwiftUI
import Testing
@testable import TranscriberApp

@Observable private final class SpokenRowChoice { var id = "rename" }

@Suite("Parts on Untitled UI", .serialized)
@MainActor
struct UntitledUIPartsTests {
    private typealias Key = (code: UInt16, characters: String)
    private let left: Key = (123, "\u{F702}")
    private let right: Key = (124, "\u{F703}")
    private let down: Key = (125, "\u{F701}")
    private let up: Key = (126, "\u{F700}")
    private let home: Key = (115, "\u{F729}")
    private let end: Key = (119, "\u{F72B}")
    private let forwardDelete: Key = (117, "\u{F728}")
    private let returnKey: Key = (36, "\r")

    private func send(_ key: Key, to window: NSWindow) {
        for type in [NSEvent.EventType.keyDown, .keyUp] {
            guard let event = NSEvent.keyEvent(
                with: type, location: .zero, modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
                context: nil, characters: key.characters, charactersIgnoringModifiers: key.characters,
                isARepeat: false, keyCode: key.code) else { return }
            window.sendEvent(event)
        }
    }

    /// Walks the key loop as Tab does and sends one key at each stop until the check holds.
    private func walk<Content: View>(_ probe: RenderedViewProbe<Content>, send key: Key,
                                     until check: () -> Bool) async -> Bool {
        TranscriberFocusModality.shared.setInput(.keyboard)
        defer { TranscriberFocusModality.shared.setInput(.pointer) }
        probe.window.makeFirstResponder(probe.window.contentView)
        for step in 0..<6 {
            let from = step == 0 ? probe.window.contentView
                : (probe.window.firstResponder as? NSView ?? probe.window.contentView)
            if let from { probe.window.selectKeyView(following: from) }
            await probe.settle(2)
            send(key, to: probe.window)
            await probe.settle(4)
            if check() { return true }
        }
        return check()
    }

    @Test("the title of an empty state is a heading")
    func emptyStateTitleIsHeading() async throws {
        let probe = RenderedViewProbe(
            TranscriberEmptyState(symbol: "tray", title: "No meetings yet", detail: "Record one to see it here."),
            width: 520, height: 320)
        defer { probe.close() }
        await probe.settle()
        let headings = probe.nodes.filter { $0.role == "AXHeading" }.flatMap(\.text)
        #expect(headings.contains("No meetings yet"), "headings: \(headings), all: \(probe.strings)")
    }

    @Test("Right opens a closed disclosure and Left closes it")
    func disclosureArrows() async throws {
        let probe = RenderedViewProbe(TranscriberDisclosure(title: "Sources") { Text("Hidden until opened") },
                                      width: 420, height: 200, actsAsKey: true)
        defer { probe.close() }
        await probe.settle(12)
        let shows = { probe.strings.contains("Hidden until opened") }
        #expect(await walk(probe, send: right, until: shows), "Right opened nothing: \(probe.strings)")
        send(right, to: probe.window)
        await probe.settle(6)
        #expect(shows(), "a second Right closed it again")
        send(left, to: probe.window)
        await probe.settle(12)
        #expect(!shows(), "Left closed nothing: \(probe.strings)")
    }

    @Test("the arrows of the recording indicator choose the next and the last style")
    func indicatorArrows() async throws {
        final class Chosen { var styles: [RecordingIndicatorStyle] = [] }
        let chosen = Chosen()
        // A button takes the keyboard only with the Mac's keyboard navigation on, which the
        // render host setting stands in for.
        let probe = RenderedViewProbe(
            RecordingIndicatorStylePicker(selection: .minimal) { chosen.styles.append($0) }
                .environment(\.transcriberTabButtonsTakeFocus, true),
            width: 640, height: 560, actsAsKey: true)
        defer { probe.close() }
        await probe.settle(12)
        #expect(await walk(probe, send: down, until: { !chosen.styles.isEmpty }), "Down chose nothing")
        #expect(chosen.styles == [.minimal], "Down from the first row chose \(chosen.styles)")
        send(down, to: probe.window)
        await probe.settle(6)
        send(up, to: probe.window)
        await probe.settle(6)
        #expect(chosen.styles == [.minimal, .notch, .minimal], "chose \(chosen.styles)")
    }

    @Test("Home and End go to the first and last day of the week in the range calendar")
    func rangeCalendarWeekEnds() async throws {
        final class Picks { var made: [[Date]] = [] }
        let locale = Locale(identifier: "en_GB")
        let calendar = TranscriberCalendarLogic.localeCalendar(locale)
        func day(_ number: Int) -> Date { calendar.date(from: DateComponents(year: 2025, month: 10, day: number))! }
        for (key, expected) in [(home, day(6)), (end, day(12))] {
            let picks = Picks()
            let probe = RenderedViewProbe(
                TranscriberRangeCalendarPage(first: day(8), last: day(8), locale: locale, now: { day(8) }) {
                    picks.made.append([$0, $1])
                }, width: 300, height: 400, actsAsKey: true)
            await probe.settle(12)
            send(key, to: probe.window)
            await probe.settle(4)
            for _ in 0..<2 where picks.made.isEmpty {
                send(returnKey, to: probe.window)
                await probe.settle(4)
            }
            #expect(picks.made.last == [expected, expected], "picked \(picks.made), wanted \(expected)")
            probe.close()
        }
    }

    @Test("a field error says that it is one")
    func fieldErrorIsSpoken() async throws {
        let probe = RenderedViewProbe(TranscriberFieldError("Type it like 6 Oct 2025."), width: 320, height: 60)
        defer { probe.close() }
        await probe.settle()
        #expect(probe.strings.contains("Error"), "spoken: \(probe.strings)")
        #expect(probe.strings.contains("Type it like 6 Oct 2025."), "spoken: \(probe.strings)")
    }

    @Test("forward Delete removes the chosen tag as Delete does")
    func tagForwardDelete() async throws {
        final class Removed { var ids: [String] = [] }
        let removed = Removed()
        let probe = RenderedViewProbe(
            TranscriberTagGroup(title: "Tags", tags: [.init(id: "one", label: "Alpha")], style: .removable,
                                onRemove: { removed.ids.append($0.id) }),
            width: 420, height: 160, actsAsKey: true)
        defer { probe.close() }
        await probe.settle(16)
        #expect(await walk(probe, send: forwardDelete, until: { !removed.ids.isEmpty }),
                "forward Delete removed nothing")
        #expect(removed.ids.first == "one")
    }

    @Test("every shared part page names what it is based on and what was made for this app")
    func partPagesNameTheirReference() throws {
        struct Manifest: Decodable {
            struct Part: Decodable { let name: String; let page: String? }
            let components: [Part]
        }
        let app = DesignSystemManifestTests.appURL
        let manifest = try JSONDecoder().decode(
            Manifest.self, from: Data(contentsOf: app.appendingPathComponent("design-system/components.json")))
        let sources = app.appendingPathComponent("native/sources/native-app")
        let without = manifest.components.filter { part in
            guard let page = part.page,
                  let text = try? String(contentsOf: sources.appendingPathComponent(page).resolvingSymlinksInPath(),
                                         encoding: .utf8) else { return true }
            return !text.contains("| Based on |") || !text.contains("| Made for this app |")
        }
        #expect(without.isEmpty, "no reference rows: \(without.map(\.name))")
    }

    @Test("a loading button keeps its spoken name and says that it is busy")
    func loadingButtonKeepsItsName() async throws {
        let probe = RenderedViewProbe(
            Button {} label: { TranscriberButtonLabel("Save") }
                .buttonStyle(.transcriber(.primary, isLoading: true)),
            width: 240, height: 80)
        defer { probe.close() }
        await probe.settle()
        let button = try #require(probe.node(label: "Save"), "spoken: \(probe.strings)")
        #expect(button.value == "Busy")
    }

    @Test("an invalid text area says so in words under its well")
    func invalidTextAreaHasWords() async throws {
        let probe = RenderedViewProbe(
            Text("Draft").frame(width: 240, height: 60).transcriberTextArea(isInvalid: true),
            width: 320, height: 160)
        defer { probe.close() }
        await probe.settle()
        #expect(probe.strings.contains("Error"), "spoken: \(probe.strings)")
        #expect(probe.strings.contains("Check this text."), "spoken: \(probe.strings)")
    }

    /// Gathers what the parts hand to VoiceOver while the body runs.
    private func listening(_ body: (_ said: () -> [String]) async throws -> Void) async rethrows {
        final class Heard { var words: [String] = [] }
        let heard = Heard()
        let before = TranscriberToastSpeech.say
        TranscriberToastSpeech.forget()
        TranscriberToastSpeech.say = { heard.words.append($0) }
        defer { TranscriberToastSpeech.say = before; TranscriberToastSpeech.forget() }
        try await body { heard.words }
    }

    @Test("a failure notice that appears is spoken once, and a quiet one is not")
    func failureNoticeIsSpoken() async throws {
        await listening { said in
            let probe = RenderedViewProbe(VStack {
                TranscriberNotice(style: .failure, title: "Export failed", message: "The folder is full.")
                TranscriberNotice(style: .failure, title: "Export failed", message: "The folder is full.")
                TranscriberNotice(style: .info, message: "Nothing to report.")
            }, width: 560, height: 400)
            defer { probe.close() }
            await probe.settle()
            #expect(said() == ["Export failed. The folder is full."])
        }
    }

    @Test("moving through the rows of a command panel says the row and its place")
    func commandPanelRowsAreSpoken() async throws {
        struct Panel: View {
            let choice: SpokenRowChoice
            var body: some View {
                TranscriberActionPanel(
                    sections: [TranscriberActionSection(id: "a", actions: [
                        TranscriberAction(id: "rename", title: "Rename", symbol: "pencil"),
                        TranscriberAction(id: "move", title: "Move", symbol: "folder"),
                    ])],
                    selectedID: choice.id, query: .constant(""), onRun: { _ in })
            }
        }
        await listening { said in
            let choice = SpokenRowChoice()
            let probe = RenderedViewProbe(Panel(choice: choice), width: 420, height: 360)
            defer { probe.close() }
            await probe.settle()
            choice.id = "move"
            await probe.settle()
            #expect(said().last == "Move, 2 of 2", "said \(said())")
        }
    }

    @Test("a row of chips is one stop whose arrows move the choice")
    func chipRowArrows() async throws {
        final class Choice { var picked: [String] = [] }
        let choice = Choice()
        let options = ["All", "Names", "Terms"]
        let probe = RenderedViewProbe(
            HStack {
                ForEach(options, id: \.self) { option in
                    TranscriberChoiceChip(title: option, isChosen: option == "All") {}
                }
            }
            .transcriberChoiceRow(options, chosen: "All") { choice.picked.append($0) },
            width: 420, height: 80, actsAsKey: true)
        defer { probe.close() }
        await probe.settle(12)
        #expect(await walk(probe, send: right, until: { !choice.picked.isEmpty }), "Right chose nothing")
        send(left, to: probe.window)
        await probe.settle(6)
        #expect(choice.picked == ["Names", "Terms"], "chose \(choice.picked)")
    }

    @Test("a row of a drawn list says its place")
    func listPosition() async throws {
        let probe = RenderedViewProbe(Text("Avery").transcriberListPosition("b", in: ["a", "b", "c"]),
                                      width: 200, height: 60)
        defer { probe.close() }
        await probe.settle()
        let selector = NSSelectorFromString("accessibilityCustomContent")
        let said = probe.nodes.flatMap { found -> [String] in
            guard found.node.responds(to: selector),
                  let content = found.node.perform(selector)?.takeUnretainedValue() as? [AXCustomContent] else { return [] }
            return content.map(\.value)
        }
        #expect(said.contains("2 of 3"), "said \(said)")
    }

    @Test("a row with nothing chosen starts at its first chip, and Delete takes a choice back")
    func chipRowWithoutChoice() async throws {
        final class Choice { var picked: [String] = []; var cleared = 0 }
        let choice = Choice()
        let options = ["Names", "Terms", "Places"]
        func row(chosen: String?) -> some View {
            HStack {
                ForEach(options, id: \.self) { option in
                    TranscriberChoiceChip(title: option, isChosen: option == chosen) {}
                }
            }
            .transcriberChoiceRow(options, chosen: chosen, clear: { choice.cleared += 1 }) { choice.picked.append($0) }
        }
        let empty = RenderedViewProbe(row(chosen: nil), width: 420, height: 80, actsAsKey: true)
        await empty.settle(12)
        #expect(await walk(empty, send: right, until: { !choice.picked.isEmpty }), "Right chose nothing")
        #expect(choice.picked.first == "Names", "chose \(choice.picked)")
        empty.close()
        let full = RenderedViewProbe(row(chosen: "Terms"), width: 420, height: 80, actsAsKey: true)
        defer { full.close() }
        await full.settle(12)
        #expect(await walk(full, send: forwardDelete, until: { choice.cleared > 0 }), "Delete cleared nothing")
    }

    /// A chip row that chooses one value and takes no `transcriberChoiceRow` changes these counts.
    @Test("every row of chips outside the design system is one stop")
    func everyChipRowIsOneStop() throws {
        // File: chips written in it, rows of one choice made from them.
        let known = ["dictionary-review-view.swift": [1, 1], "dictionary-view.swift": [2, 1],
                     "dictionary-word-detail-view.swift": [4, 2], "global-search-panel.swift": [1, 1],
                     "person-card-view.swift": [2, 1], "shortcuts-view.swift": [1, 1]]
        let sources = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("../../sources/native-app").standardized
        var found: [String: [Int]] = [:]
        let files = try #require(FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil))
        for case let file as URL in files where file.pathExtension == "swift" {
            guard !file.path.contains("/design-system/") else { continue }
            let text = try String(contentsOf: file, encoding: .utf8)
            let chips = text.components(separatedBy: "TranscriberChoiceChip(").count - 1
            guard chips > 0 else { continue }
            found[file.lastPathComponent] = [chips, text.components(separatedBy: ".transcriberChoiceRow(").count - 1]
        }
        #expect(found == known, "a chip row changed, give it transcriberChoiceRow: \(found)")
    }
}
