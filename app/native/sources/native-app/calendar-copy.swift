// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0

/// The words the Calendar page shows, grouped by the part of the page that draws them.
enum CalendarCopy {
    /// The pane beside the week and the month.
    enum DetailPane {
        static let nothingThisWeek = "Nothing this week"
        static let summary = "Summary"
        static let lastTime = "Last time"
        static let nothingFromBefore = "Nothing from before"
        static let addToMeetings = "Add to meetings"
        static let open = "Open"
        static let stop = "Stop"
        static let play = "Play"
        static let recorded = "Recorded"
        static let toCome = "To come"

        static func openTasks(_ count: Int) -> String {
            count == 1 ? "1 open task" : "\(count) open tasks"
        }

        static func startsIn(_ startsIn: String) -> String { "· \(startsIn)" }

        static func rowLabel(title: String, time: String, duration: String, startsIn: String?) -> String {
            "\(title), \(time), \(duration)\(startsIn.map { ", \($0)" } ?? "")"
        }
    }

    /// The words the event form says about write consent.
    enum CalendarEditingCopy {
        static let writeNotConsented = "Allow editing for this calendar account in Settings > Meetings first."
        static let viewOnly = "View only. Allow editing in Settings > Meetings to change events."
    }

    /// What an event form says when a typed date or time cannot be read.
    enum CalendarTypedCopy {
        static let unreadable = "Enter a time such as 14:30 and a date such as 2026-12-18."
    }

    /// The event form, its popovers and its fields.
    enum EventEditor {
        static let noWritableCalendar = "No writable calendar is available."
        static let invalidTimeRange = "The event needs a valid time range."
        static let repeats = "Repeats"
        static let allDay = "All day"
        static let organizer = "organizer"
        static let optional = "optional"
        static let going = "Going?"
        static let yes = "Yes"
        static let maybe = "Maybe"
        static let no = "No"
        static let join = "Join"
        static let openInOutlook = "Open in Outlook"
        static let openInGoogleCalendar = "Open in Google Calendar"
        static let deleteOccurrenceQuestion = "Delete this occurrence?"
        static let deleteEventQuestion = "Delete this event?"
        static let addTeamsMeeting = "Add Teams meeting"
        static let addSkypeMeeting = "Add Skype meeting"
        static let addGoogleMeet = "Add Google Meet"
        static let newEvent = "New event"
        static let createFailed = "The event wasn't added. Your details are still here."
        static let addEvent = "Add event"
        static let title = "Title"
        static let date = "Date"
        static let startDate = "Start date"
        static let endDate = "End date"
        static let addEndDate = "Add end date"
        static let time = "Time"
        static let startTime = "Start time"
        static let endTime = "End time"
        static let to = "to"
        static let endAfterStart = "The end must be after the start."
        static let location = "Location"
        static let addPlace = "Add a place"
        static let notes = "Notes"
        static let addNotes = "Add notes"
        static let meetingLink = "Meeting link"
        static let changesOnlyThisOccurrence = "Changes only this occurrence."
        static let allowEditingToAddEvents =
            "Allow editing on an account with a writable calendar to add events"

        static func timeRange(_ from: String, _ to: String) -> String {
            "\(from) \(Self.to) \(to)"
        }

        static func allDayDetail(_ day: String) -> String { "\(day) · \(Self.allDay)" }

        static func guestCount(_ count: Int) -> String {
            count == 1 ? "1 guest" : "\(count) guests"
        }

        static func guestName(_ displayName: String) -> String { "\(displayName) (you)" }

        static func showAll(_ count: Int) -> String { "Show all \(count)" }

        static func showAllGuests(_ count: Int) -> String { "Show all \(count) guests" }

        static func providerDetail(_ provider: String) -> String { "\(provider) · Can edit" }

        static func saveFailedMessage(_ provider: String) -> String {
            "\(provider) couldn't save this edit. Your changes are still here."
        }

        static func addToCalendar(_ name: String) -> String { "Add to \(name)" }

        static func calendarChoice(_ calendarName: String, _ email: String) -> String {
            "\(calendarName) · \(email)"
        }
    }

    /// The calendar account and Mac access cards in Settings.
    enum Integration {
        static let microsoftConfigured = "Microsoft Graph is configured."
        static let microsoftNotConfigured =
            "Microsoft Graph is not configured. Add a Microsoft Graph client ID in Settings to connect Outlook calendars."
        static let addEventNeedsEditing = "To add events, allow editing on an account below."
        static let canEditEvents = "Can edit events"
        static let turnOffEditing = "Turn off editing"
        static let allowEditing = "Allow editing"
        static let calendarAccounts = "Calendar accounts"
        static let checking = "Checking…"
        static let connectGoogle = "Connect Google"
        static let connectMicrosoft = "Connect Microsoft"
        static let checkingCalendarAccess = "Checking calendar access…"
        static let noAccountsConnected = "No accounts connected"
        static let connectDetail = "Connect Google or Microsoft and allow editing to add events."
        static let clientID = "Client ID"
        static let applicationClientID = "Application (client) ID"
        static let copyClientIDHint =
            "Copy the Application (client) ID of your Microsoft app registration."
        static let openAppRegistrations = "Open app registrations"
        static let microsoftGraphSetup = "Microsoft Graph setup"
        static let configured = "Configured"
        static let notConfigured = "Not configured"
        static let calendarsOnThisMac = "Calendars on this Mac"
        static let manageAccounts = "Manage accounts"
        static let manageAccountsHelp =
            "Add or remove accounts in macOS Internet Accounts. Changes also affect other apps on this Mac."
        static let openCalendar = "Open Calendar"
        static let openCalendarHelp =
            "Manage local calendars and subscriptions in Apple Calendar."
        static let accessGranted = "Access granted"
        static let calendarAccessOff =
            "Calendar access is off. Allow it to show meetings from calendars on your Mac."
        static let calendarAccessOffInMac = "Calendar access is off in macOS."
        static let allowAccess = "Allow access"
        static let reviewAccess = "Review access"
        static let show = "Show"
        static let hideAccountEvents = "Hide this account's events"
        static let showAccountEvents = "Show this account's events"
        static let canEdit = "Can edit"
        static let viewOnly = "View only"
        static let makeViewOnly = "Make view only"

        static func allowEditingFor(_ email: String) -> String {
            "Allow editing for \(email)?"
        }

        static func permissionPrompt(_ provider: String) -> String {
            "\(provider) will ask for permission to create and change events on this account."
        }

        static func continueTo(_ provider: String) -> String { "Continue to \(provider)" }

        static func allDayDetail(_ day: String) -> String { "\(day), all day" }

        static func eventDetails(for title: String) -> String { "Event details for \(title)" }

        static func editEvent(_ title: String) -> String { "Edit \(title)" }

        static func showAccount(_ email: String) -> String { "Show \(email)" }

        static func makeViewOnlyLabel(_ email: String) -> String { "Make \(email) view only" }

        static func allowEditingOn(_ email: String) -> String { "Allow editing on \(email)" }
    }

    /// The month grid.
    enum Month {
        static let noMeetings = "no meetings"
        static let chosen = "Chosen"

        static func more(_ moreCount: Int) -> String { "\(moreCount) more" }

        static func recordedCount(_ recorded: Int) -> String { "\(recorded) recorded" }

        static func upcomingCount(_ upcoming: Int) -> String { "\(upcoming) to come" }

        static func cellLabel(day: String, countWords: String) -> String {
            "\(day), \(countWords)"
        }
    }

    /// The Calendar page's bars, cards, hours and picker.
    enum Page {
        static let moveByWeek = "Previous or next week"
        static let moveByDay = "Previous or next day"
        static let openMeeting = "Open meeting"
        static let backToToday = "Back to today"
        static let backToTodayHelp = "Back to today (T)"
        static let joinNextMeeting = "Join next meeting"
        static let previousDay = "Previous day"
        static let nextDay = "Next day"
        static let previousWeek = "Previous week"
        static let nextWeek = "Next week"
        static let previousMonth = "Previous month"
        static let nextMonth = "Next month"
        static let detailPaneWidth = "Details pane width"
        static let chooseADay = "Choose a day"
        static let openChosenMeeting = "Open chosen meeting"
        static let openDay = "Open day"
        static let view = "View"
        static let hideCalendarAccessHelp = "Hide. Settings, Meetings turns it back on"
        static let loading = "Loading…"
        static let nothingRecordedOnThisDay = "Nothing recorded on this day"
        static let leftOpen = "Left open"
        static let prepare = "Prepare"
        static let expanded = "Expanded"
        static let collapsed = "Collapsed"
        static let kindRecorded = "recorded"
        static let kindRecording = "recording"
        static let kindUpcoming = "upcoming"

        static func failureLine(_ failure: String) -> String {
            // A system reason usually brings its own full stop.
            "\(failure.hasSuffix(".") ? String(failure.dropLast()) : failure). Recorded meetings still show."
        }

        static func dayPickerLabel(title: String, facts: String) -> String {
            "\(title), \(facts). \(Self.chooseADay)"
        }

        static func meetings(_ count: Int) -> String {
            count == 1 ? "1 meeting" : "\(count) meetings"
        }

        static func openTasks(_ count: Int) -> String {
            count == 1 ? "1 open task" : "\(count) open tasks"
        }

        static func cardTitle(_ title: String, time: String) -> String {
            "\(title), \(time)"
        }

        static func cardWithAttendees(_ title: String, time: String, attendees: [String]) -> String {
            "\(title), \(time)\(attendees.isEmpty ? "" : ", with \(attendees.joined(separator: ", "))")"
        }

        static func finishedCardLabel(_ title: String, time: String, duration: String) -> String {
            "\(title), \(time), \(duration)"
        }

        static func finishedLabel(_ count: Int) -> String {
            count == 1 ? "Finished today, 1 meeting" : "Finished today, \(count) meetings"
        }
    }

    /// Words the Calendar page shares across its parts and with other pages.
    enum Shared {
        static let calendar = "Calendar"
        static let cancel = "Cancel"
        static let delete = "Delete"
        static let edit = "Edit"
        static let editEvent = "Edit event"
        static let save = "Save"
        static let tryAgain = "Try again"
        static let close = "Close"
        static let today = "Today"
        static let markDone = "Mark as done"
        static let markNotDone = "Mark as not done"
        static let nothingLeftOpen = "Nothing left open."
        static let nothingOnThisDay = "Nothing on this day"

        static func taskToggleLabel(isDone: Bool, title: String) -> String {
            "\(isDone ? Self.markNotDone : Self.markDone): \(title)"
        }

        static func hourLabel(_ hour: Int) -> String { "\(hour):00" }

        static func blockLabel(
            title: String, start: String, end: String, kind: String, trailing: String?,
            folder: String? = nil
        ) -> String {
            "\(title), \(start) to \(end), \(kind)\(folder.map { ", in \($0)" } ?? "")\(trailing.map { ", \($0)" } ?? "")"
        }
    }
}
