// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Notion Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pictures of the Notion-like create and edit: the draft block in its calendar's colour, the
// question before a filled draft is dropped, and the length beside the times being typed. Every
// account, calendar and event is invented.
import AppKit
import Foundation
import HeadlessPresentationTestSupport
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
enum CalendarScreenNotionShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    private static func date(_ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: day, hour: hour, minute: minute))!
    }

    private static let now = date(11, 9)
    private static let google = CalendarAccount(id: "work", email: "alex@example.com", provider: .google)

    private static func calendar(_ id: String, name: String, hex: String, primary: Bool = false) -> CalendarAccountCalendar {
        CalendarAccountCalendar(
            id: id, accountID: google.id, name: name, isPrimary: primary, colorHex: hex,
            accessRole: "writer", onlineMeetingProvider: "hangoutsMeet")
    }

    private static func seed(_ fixture: Fixture) {
        fixture.controller.calendarAccountStore = CalendarAccountStore(
            defaults: nil, initialAccounts: [google])
        fixture.controller.calendarWriteConsentStore = CalendarWriteConsentStore(
            defaults: nil, initialConsent: [google.id: true])
        fixture.controller.refreshCalendarAccounts()
        fixture.controller.calendarAnswers.setCalendars([
            calendar("team", name: "Team", hex: "#4DB8FF", primary: true),
            calendar("green", name: "Green", hex: "#33B679"),
        ], for: google.id)
        fixture.appState.selectedTab = .calendar
        fixture.appState.usesCalendarScreen = true
        fixture.appState.calendarPageDay = date(11)
    }

    private static func event(_ id: String, _ title: String, _ start: Date, _ end: Date,
                              calendarID: String, hex: String) -> UnifiedCalendarEvent {
        var event = UnifiedCalendarEvent(
            id: id, title: title, startDate: start, endDate: end, isAllDay: false,
            source: .googleCalendar, calendarID: calendarID)
        event.calendarColorHex = hex
        event.accountID = google.id
        event.canModify = true
        return event
    }

    private static func page(
        _ name: String, _ state: String, size: (Double, Double) = (1440, 900),
        zoom: TranscriberZoomStep? = nil,
        arrange: @escaping (CalendarScreenModel, CalendarScreenCommit) -> Void = { _, _ in },
        afterLayout: ((Fixture, NSWindow) -> Void)? = nil
    ) -> Shot {
        Shot(
            name: "calendar-screen-notion-\(name)", state: state,
            size: NSSize(width: size.0 - 68, height: size.1),
            zoom: zoom,
            prepare: { seed($0) },
            view: { fixture in
                let model = CalendarScreenModel(store: nil)
                let gate = CalendarScreenCommit(
                    appState: fixture.appState, controller: fixture.controller, model: model, store: nil)
                gate.announce = { _ in }
                arrange(model, gate)
                var input = CalendarPageRenderInput(now: now)
                input.events = [
                    event("evt1", "Sample review", date(11, 10), date(11, 10, 30), calendarID: "team", hex: "#4DB8FF"),
                    event("evt2", "Quillet sync", date(11, 14), date(11, 15), calendarID: "green", hex: "#33B679"),
                ]
                return AnyView(CalendarScreen(
                    appState: fixture.appState, controller: fixture.controller, model: model, gate: gate)
                    .environment(\.calendarPageNow, now)
                    .environment(\.calendarPageRenderInput, input))
            },
            afterLayout: afterLayout)
    }

    private static func makeDraft(guests: [CalendarDraftGuest] = []) -> CalendarScreenDraft {
        var draft = CalendarScreenDraft(
            slot: CalendarEditSlot(start: date(11, 16), end: date(11, 16, 30)))
        draft.event.title = "Lantern planning"
        draft.event.guests = guests.isEmpty ? nil : guests
        return draft
    }

    /// A real press on the field's accessibility frame in the transparent test window, not on
    /// the machine's pointer or keyboard. The shared field chrome draws the resting text itself,
    /// so the native field's string value cannot be used to find it.
    private static func click(_ label: String, in window: NSWindow) -> Bool {
        NSApp.accessibilitySetValue(true, forAttribute: NSAccessibility.Attribute(rawValue: "AXEnhancedUserInterface"))
        guard let content = window.contentView,
              let node = RenderedAccessibilityNode.all(content).first(where: { $0.label == label }) else {
            return false
        }
        let frame = window.convertFromScreen(node.frame)
        let point = NSPoint(x: frame.midX, y: frame.midY)
        for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
            guard let event = NSEvent.mouseEvent(
                with: type, location: point, modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
                context: nil, eventNumber: 0, clickCount: 1,
                pressure: type == .leftMouseUp ? 0 : 1) else {
                return false
            }
            window.sendEvent(event)
        }
        return true
    }

    /// Puts an invented person in the fixture library and types half of their address in the
    /// guest field. The render loop waits for the search and the floating panel; there is no
    /// fixed sleep.
    private static func typeGuest(_ fixture: Fixture, in window: NSWindow) {
        TranscriberHeadlessPresentationOrderInTransparent(window)
        let meeting = try? fixture.store.insertMeeting(
            title: "Invented earlier talk", calendarEventID: nil,
            startTime: Date(timeIntervalSince1970: 1_790_000_000),
            endTime: Date(timeIntervalSince1970: 1_790_001_800), rawTranscript: "", formattedNotes: "",
            micAudioPath: nil, systemAudioPath: nil)
        if let meeting {
            try? fixture.store.attachCalendarMeetingParticipants(meetingID: meeting, participants: [
                MeetingParticipantDraft(
                    participantIdentifier: "email:nora@example.com", displayName: "Nora Quill",
                    emailAddress: "nora@example.com"),
            ])
        }
        guard click(CalendarScreenFormCopy.guestLabel, in: window) else {
            Issue.record("no guest field stood in the picture")
            return
        }
        DispatchQueue.main.async {
            guard let editor = window.firstResponder as? NSTextView else {
                Issue.record("the guest field lost its caret")
                return
            }
            editor.selectAll(nil)
            editor.insertText("nora@example.c", replacementRange: editor.selectedRange())
        }
    }

    static func screens() -> [Shot] {
        [
            page("draft-hue",
                 "A new draft stands in the grid in the green of the calendar chosen in its form") { model, _ in
                var draft = makeDraft()
                draft.target = CalendarEventWriteTarget(
                    account: google, calendar: calendar("green", name: "Green", hex: "#33B679"))
                model.choose(.draft(draft))
            },
            page("discard",
                 "The question before a filled draft is dropped: Keep editing and Discard") { model, _ in
                model.choose(.draft(makeDraft()))
                model.dismissChoice()
            },
            page("length",
                 "The length beside the times being typed: 1h 30m in the field",
                 arrange: { model, _ in model.choose(.draft(makeDraft())) },
                 afterLayout: { _, window in typeLength(in: window) }),
            page("new-without-guests",
                 "A new event without guests saves when you leave: a quiet caption and Cancel") { model, _ in
                model.choose(.draft(makeDraft()))
            },
            page("foot-with-guests",
                 "With guests the foot stands Cancel beside Send invite, and no caption") { model, _ in
                model.choose(.draft(makeDraft(guests: [
                    CalendarDraftGuest(email: "jordan@example.com", name: "Jordan Vale"),
                ])))
            },
            page("form-150",
                 "At 150 percent the form and its foot with guests stay whole",
                 zoom: .percent150) { model, _ in
                model.choose(.draft(makeDraft(guests: [
                    CalendarDraftGuest(email: "jordan@example.com", name: "Jordan Vale"),
                ])))
            },
            page("guest-menu",
                 "With guests, Send invite has Save without mail in its open arrow menu",
                 arrange: { model, _ in
                model.choose(.draft(makeDraft(guests: [
                    CalendarDraftGuest(email: "jordan@example.com", name: "Jordan Vale"),
                ])))
            }, afterLayout: { fixture, window in
                fixture.openItemContextMenu(in: window) { $0 == "calendar-screen.form.send-options" }
            }),
            page("leave",
                 "Leaving with guests: one row with Discard at the left, Keep editing the default") { model, _ in
                model.choose(.draft(makeDraft(guests: [
                    CalendarDraftGuest(email: "jordan@example.com", name: "Jordan Vale"),
                ])))
                model.choose(.block(.event("evt2")))
            },
            page("leave-240",
                 "At 240 points the leaving choices stack full width, Send invite on top",
                 size: (308, 900)) { model, _ in
                model.choose(.draft(makeDraft(guests: [
                    CalendarDraftGuest(email: "jordan@example.com", name: "Jordan Vale"),
                ])))
                model.choose(.block(.event("evt2")))
            },
            page("suggestions",
                 "A half typed address: the field stays readable above its suggestions",
                 arrange: { model, _ in model.choose(.draft(makeDraft())) },
                 afterLayout: { fixture, window in typeGuest(fixture, in: window) }),
            page("narrow-240",
                 "At 240 points, Cancel and Send invite remain readable",
                 size: (308, 900)) { model, _ in
                model.choose(.draft(makeDraft(guests: [
                    CalendarDraftGuest(email: "jordan@example.com", name: "Jordan Vale"),
                ])))
            },
            page("saved",
                 "The saved notice stands with Undo") { _, gate in
                gate.show(
                    notice: CalendarCommitNotice(message: CalendarQuestionCopy.saved, canUndo: true),
                    failure: nil)
            },
        ]
    }

    /// Puts the caret in the length field of the hosted form and types a length into it, as a
    /// person does; the picture catches the field mid-edit after the focus change reaches the view.
    private static func typeLength(in window: NSWindow) {
        TranscriberHeadlessPresentationOrderInTransparent(window)
        guard click(CalendarScreenFormCopy.lengthLabel, in: window) else {
            Issue.record("no length field stood in the picture")
            return
        }
        DispatchQueue.main.async {
            guard let editor = window.firstResponder as? NSTextView else {
                Issue.record("the length field lost its caret")
                return
            }
            editor.selectAll(nil)
            editor.insertText("1h 30m", replacementRange: editor.selectedRange())
        }
    }
}
