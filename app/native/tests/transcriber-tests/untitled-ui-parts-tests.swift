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
}
