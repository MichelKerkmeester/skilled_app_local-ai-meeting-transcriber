// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Panel Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
/// The words of the right panel. Words the present page and its popover already say stay in
/// `CalendarCopy`.
enum CalendarScreenPanelCopy {
    static let recording = "Recording"
    static let liveMeeting = "Live meeting"
    static let next = "Next"
    static let nothingComing = "No meeting coming up."
    static let openTasks = "Open tasks"
    static let thisWeek = "This week"
    static let today = "today"
    static let allDay = "All day"
    static let event = "Event"
    static let invitation = "Invitation"
    static let openDay = "Open day"
    static let newEvent = "New event"
    static let duplicate = "Duplicate event"
    static let editEvent = "Edit event"
    static let cancelMeeting = "Cancel meeting"
    static let deleteEvent = "Delete event"

    /// The word of the remove action, in the panel, the row menu and Actions alike. A meeting
    /// with guests is cancelled, an event without them is deleted. The gate asks about mail
    /// exactly when guests are there, so the word follows the same count of them.
    @MainActor
    static func removeWord(for event: UnifiedCalendarEvent) -> String {
        CalendarScreenCommit.hasGuests(event) ? cancelMeeting : deleteEvent
    }
    static let googleMeet = "Google Meet"
    static let teams = "Microsoft Teams"
    static let zoom = "Zoom"
    static let videoCall = "Video call"
    static let atStart = "At the start"
    static let notAnswered = "You have not answered."
    static let declined = "You declined. The block stays struck through."
    static let allowEditingTitle = "Allow editing to add events"
    static let alsoPossible = "Also possible"
    static let pickWritable = "Pick a calendar you can already write to."
    static let calendar = "Calendar"
    static let noAccounts = "No accounts connected"
    static let connectSentence = "Connect Google or Microsoft to see and change their events. "
        + "Recorded meetings still show."
    static let connectGoogle = "Connect Google"
    static let connectMicrosoft = "Connect Microsoft"

    static func answered(_ response: CalendarEventResponse) -> String {
        switch response {
        case .accepted: "Accepted"
        case .tentative: "Maybe"
        case .declined: "Declined"
        case .needsAction: "Not answered"
        }
    }

    static func nextIn(_ words: String) -> String { "\(next), \(words)" }

    static func accepted(_ count: Int) -> String { "\(count) accepted" }

    static func invited(by name: String) -> String { "\(name) invited you. \(notAnswered)" }

    static func every(_ weekday: String) -> String { "Every \(weekday)" }

    static func weekNumber(_ number: Int) -> String { "Week \(number)" }

    static func chosenTimeKept(_ time: String) -> String { "Your chosen time is kept: \(time)." }

    static func before(minutes: Int) -> String {
        if minutes % 1_440 == 0 { return count(minutes / 1_440, "day") + " before" }
        if minutes % 60 == 0 { return count(minutes / 60, "hour") + " before" }
        return count(minutes, "minute") + " before"
    }

    private static func count(_ number: Int, _ unit: String) -> String {
        number == 1 ? "1 \(unit)" : "\(number) \(unit)s"
    }
}
