// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Shot Calendars
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The invented accounts and calendars a picture of the new Calendar page seeds into its column,
// so no picture says "No calendars read yet" over a week that plainly holds events. Every name
// and address is invented.
import Foundation
@testable import TranscriberApp

@MainActor
enum CalendarShotCalendars {
    /// The two invented accounts the sample library seeds, with their calendars below.
    static let google = SampleLibrary.calendarAccounts[0]
    static let microsoft = SampleLibrary.calendarAccounts[1]

    static let work = CalendarAccountCalendar(
        id: "work", accountID: google.id, name: "Work", isPrimary: true, colorHex: "#56C2FF",
        accessRole: "writer", onlineMeetingProvider: "hangoutsMeet")
    static let personal = CalendarAccountCalendar(
        id: "personal", accountID: google.id, name: "Personal", isPrimary: false, colorHex: "#59D499",
        accessRole: "writer", onlineMeetingProvider: nil)
    static let team = CalendarAccountCalendar(
        id: "team", accountID: microsoft.id, name: "Team", isPrimary: true, colorHex: "#A48BFF",
        accessRole: "writer", onlineMeetingProvider: nil)
    static let holidays = CalendarAccountCalendar(
        id: "holidays", accountID: microsoft.id, name: "Holidays", isPrimary: false, colorHex: "#8E8E93",
        accessRole: "reader", onlineMeetingProvider: nil)

    static let all: [CalendarAccountCalendar] = [work, personal, team, holidays]

    /// Seeds both accounts with their calendars and the write consent, and clears the Mac
    /// calendars another picture may have left, so the column stands the same in every run.
    static func seed(_ fixture: Fixture, consent: [String: Bool]? = nil) {
        fixture.controller.calendarAccountStore = CalendarAccountStore(
            defaults: nil, initialAccounts: [google, microsoft])
        fixture.controller.calendarWriteConsentStore = CalendarWriteConsentStore(
            defaults: nil, initialConsent: consent ?? [google.id: true, microsoft.id: true])
        fixture.controller.refreshCalendarAccounts()
        for account in [google, microsoft] {
            fixture.controller.calendarAnswers.setCalendars(
                all.filter { $0.accountID == account.id }, for: account.id)
        }
        fixture.appState.availableEventKitCalendars = []
    }
}
