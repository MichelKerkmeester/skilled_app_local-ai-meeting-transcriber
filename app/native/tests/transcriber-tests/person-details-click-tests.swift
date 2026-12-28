// ───────────────────────────────────────────────────────────────
// MODULE: Person Details Click Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// One click on a Details row, then typed letters, in a hosted window that acts as key. Every
// name and value here is invented.
import AppKit
import Foundation
import HeadlessPresentationTestSupport
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

// MARK: - 1. PAGE
/// The People page on one person, clicked and typed into as a person would.
@MainActor
struct ClickPage {
    let library: SampleLibrary
    let personID: String
    let probe: RenderedViewProbe<AnyView>
    var drafts: PeopleDrafts { library.controller.appState.peopleDrafts }

    static func open(details: PersonDetails = PersonDetails(),
                     tab: PersonPanelTab = .details) async throws -> ClickPage {
        let library = SampleLibrary.preview()
        let personID = try #require(library.store.searchMeetingPeople(query: "Jordan Vale").first?.personID)
        try library.store.savePersonDetails(personID: personID, details: details)
        let view = PeopleView(appState: library.controller.appState, controller: library.controller,
                              chrome: MeetingsListChrome())
            .environment(\.peopleInitialSelection, PeopleListLogic.personItemID(personID))
            .environment(\.peopleInitialPanel, tab)
            .environment(\.meetingsTodayNow, Date(timeIntervalSince1970: 1_800_000_000))
        let probe = RenderedViewProbe(AnyView(view), width: 1225, height: 1100, actsAsKey: true)
        TranscriberHeadlessPresentationOrderInTransparent(probe.window)
        let page = ClickPage(library: library, personID: personID, probe: probe)
        if tab == .details {
            #expect(await page.wait { probe.node(label: PeopleCopy.addField) != nil },
                    "no Details rows: \(probe.strings)")
        } else {
            await probe.settle(30)
        }
        return page
    }

    func close() {
        TranscriberMenuPanelHost.shared.close(notify: false)
        probe.close()
        try? FileManager.default.removeItem(at: library.support)
    }

    /// Lets the page redraw until `condition` holds, for up to four seconds on a busy machine.
    func wait(until condition: () -> Bool) async -> Bool {
        for _ in 0..<200 where !condition() { await probe.settle(1) }
        return condition()
    }

    func row(_ label: String, _ value: String? = nil) throws -> RenderedAccessibilityNode {
        let spoken = PeopleCopy.DetailsTab.said(label, value)
        return try #require(probe.node(label: spoken), "no row \(spoken) in \(probe.strings)")
    }

    /// One real click, at the middle of the node or `inset` points in from its left edge.
    func click(_ node: RenderedAccessibilityNode, inset: CGFloat? = nil) async throws {
        let frame = node.frame
        let screen = NSPoint(x: inset.map { frame.minX + $0 } ?? frame.midX, y: frame.midY)
        try await click(at: probe.window.convertPoint(fromScreen: screen))
    }

    /// One real click at a point of the window.
    func click(at point: NSPoint) async throws {
        for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
            let event = try #require(NSEvent.mouseEvent(
                with: type, location: point, modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: probe.window.windowNumber,
                context: nil, eventNumber: 0, clickCount: 1, pressure: 1))
            probe.window.sendEvent(event)
        }
        await probe.settle(20)
    }

    /// Letters into whatever holds the keyboard, at its cursor, and nowhere when nothing does.
    func type(_ text: String) async throws {
        for character in text {
            let editor = try #require(probe.window.firstResponder as? NSTextView,
                                      "nothing to type into, keyboard at \(holder)")
            editor.insertText(String(character), replacementRange: editor.selectedRange())
            await probe.settle(1)
        }
        await probe.settle(8)
    }

    /// A command key through the application, as the page's own key monitor receives it.
    func press(_ characters: String, code: UInt16) async throws {
        NSApp.sendEvent(try key(characters, code: code))
        await probe.settle(20)
    }

    private func key(_ characters: String, code: UInt16) throws -> NSEvent {
        try #require(NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: probe.window.windowNumber,
            context: nil, characters: characters, charactersIgnoringModifiers: characters,
            isARepeat: false, keyCode: code))
    }

    /// What holds the keyboard, for a failure message.
    var holder: String {
        guard let editor = probe.window.firstResponder as? NSTextView,
              let field = editor.delegate as? NSTextField else {
            return String(describing: probe.window.firstResponder.map { Swift.type(of: $0) })
        }
        let frame = field.convert(field.bounds, to: nil)
        return "\(field.accessibilityLabel() ?? "?") [\(field.stringValue)] at \(Int(frame.minX)),\(Int(frame.minY))"
    }
}

private func filledDetails() -> PersonDetails {
    var details = PersonDetails()
    details.jobTitle = "Product lead"
    details.company = "Zorvane"
    return details
}

// MARK: - 2. ONE CLICK
extension PersonDetailsViewTests {
    typealias Copy = PeopleCopy.DetailsTab

    @Test("One click on an empty text row and typed letters stand in the field",
          arguments: [Copy.jobTitle, Copy.company, Copy.department, Copy.location, Copy.age,
                      Copy.gender, Copy.pronouns, Copy.phone])
    @MainActor
    func oneClickTypes(label: String) async throws {
        let page = try await ClickPage.open()
        defer { page.close() }
        try await page.click(page.row(label))
        try await page.type("42")
        let draft = try #require(page.drafts.details, "the click opened no form")
        let fields = [draft.jobTitle, draft.company, draft.department, draft.location, draft.ageText,
                      draft.gender, draft.pronouns, draft.phone]
        #expect(fields.filter { $0 == "42" }.count == 1, "\(label): \(fields), keyboard at \(page.holder)")
    }

    @Test("A click on a filled value opens it with the cursor at its end")
    @MainActor
    func filledValueCursorAtEnd() async throws {
        let page = try await ClickPage.open(details: filledDetails())
        defer { page.close() }
        let row = try page.row(Copy.jobTitle, "Product lead")
        try await page.click(row, inset: PersonDetailsLogic.labelWidth + 40)
        try await page.type("s")
        #expect(page.drafts.details?.jobTitle == "Product leads",
                "\(page.drafts.details?.jobTitle ?? "no form"), keyboard at \(page.holder)")
    }

    @Test("Another row clicked while an unchanged one is open opens ready to type")
    @MainActor
    func switchFromUnchanged() async throws {
        let page = try await ClickPage.open()
        defer { page.close() }
        try await page.click(page.row(Copy.jobTitle))
        try await page.click(page.row(Copy.company))
        #expect(page.drafts.detailsMode == .inline(.company))
        try await page.type("ab")
        #expect(page.drafts.details?.company == "ab", "keyboard at \(page.holder)")
        #expect(page.drafts.details?.jobTitle == "")
    }

    @Test("Another row clicked while a changed one is open keeps the typed words")
    @MainActor
    func switchFromChanged() async throws {
        let page = try await ClickPage.open()
        defer { page.close() }
        try await page.click(page.row(Copy.jobTitle))
        try await page.type("ab")
        try await page.click(page.row(Copy.company))
        try await page.type("cd")
        #expect(page.drafts.details?.jobTitle == "ab", "keyboard at \(page.holder)")
        #expect(page.drafts.details?.company == "cd", "keyboard at \(page.holder)")
    }

    @Test("One click on a menu row opens its menu at once",
          arguments: [Copy.worksWithYouSince, Copy.languages])
    @MainActor
    func oneClickOpensMenu(label: String) async throws {
        let page = try await ClickPage.open()
        defer { page.close() }
        try await page.click(page.row(label))
        #expect(await page.wait { TranscriberMenuPanelHost.shared.isOpen }, "no menu for \(label)")
    }

    @Test("Add field takes the name at once and Return goes on to the value")
    @MainActor
    func addFieldTypes() async throws {
        let page = try await ClickPage.open()
        defer { page.close() }
        try await page.click(try #require(page.probe.node(label: PeopleCopy.addField)))
        try await page.type("Desk")
        try await page.press("\r", code: 36)
        try await page.type("4")
        let custom = page.drafts.details?.customFields.last
        #expect(custom?.label == "Desk" && custom?.value == "4",
                "\(custom?.label ?? "-") / \(custom?.value ?? "-"), keyboard at \(page.holder)")
    }

    @Test("A click on an own field opens its value with the cursor at its end")
    @MainActor
    func ownFieldTypes() async throws {
        var details = PersonDetails()
        details.customFields = [PersonCustomField(label: "Team", value: "Core", position: 0)]
        let page = try await ClickPage.open(details: details)
        defer { page.close() }
        try await page.click(try #require(page.probe.node(label: Copy.said("Team", "Core"))))
        try await page.type("s")
        #expect(page.drafts.details?.customFields.first?.value == "Cores", "keyboard at \(page.holder)")
    }

    @Test("Escape cancels the open row and Return saves it")
    @MainActor
    func escapeAndReturn() async throws {
        let page = try await ClickPage.open(details: filledDetails())
        defer { page.close() }
        try await page.click(page.row(Copy.jobTitle, "Product lead"))
        try await page.type("s")
        try await page.press("\u{1B}", code: 53)
        #expect(page.drafts.details == nil, "Escape left the form open")
        try await page.click(page.row(Copy.jobTitle, "Product lead"))
        try await page.type("s")
        try await page.press("\r", code: 36)
        #expect(await page.wait { page.drafts.details == nil }, "Return left the form open")
        #expect(try page.library.store.personDetails(personID: page.personID).jobTitle == "Product leads")
    }

    @Test("Tab leaves the open row without saving it")
    @MainActor
    func tabSavesNothing() async throws {
        let page = try await ClickPage.open(details: filledDetails())
        defer { page.close() }
        try await page.click(page.row(Copy.jobTitle, "Product lead"))
        try await page.type("s")
        try await page.press("\t", code: 48)
        #expect(page.drafts.details?.jobTitle == "Product leads")
        #expect(try page.library.store.personDetails(personID: page.personID).jobTitle == "Product lead")
    }
}

// MARK: - 3. OTHER INPUTS
extension PersonDetailsViewTests {
    @Test("One click on the note opens its field ready to type")
    @MainActor
    func noteTypes() async throws {
        let page = try await ClickPage.open(tab: .card)
        defer { page.close() }
        let add = try #require(page.probe.node(containing: PeopleCopy.Panel.addANote), "\(page.probe.strings)")
        try await page.click(add)
        try await page.type("ab")
        #expect(page.drafts.note?.text == "ab", "keyboard at \(page.holder)")
    }

    @Test("One click on Edit in the panel head puts the cursor at the end of the name")
    @MainActor
    func editTypesName() async throws {
        let page = try await ClickPage.open(tab: .card)
        defer { page.close() }
        #expect(await page.wait { page.probe.node(label: PeopleCopy.edit) != nil }, "\(page.probe.strings)")
        let edit = try #require(page.probe.node(label: PeopleCopy.edit), "\(page.probe.strings)")
        try await page.click(edit)
        try await page.type("s")
        #expect(page.drafts.inlineFlow.edit?.text == "Jordan Vales",
                "\(page.drafts.inlineFlow.edit?.text ?? "no edit"), keyboard at \(page.holder)")
    }
}
