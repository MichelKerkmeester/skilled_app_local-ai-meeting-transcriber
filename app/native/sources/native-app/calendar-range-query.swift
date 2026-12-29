// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Range Query
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

/// What one shown range answered: the merged events and the sources that could not be read.
/// The page holds its own answers of this kind and writes none of the upcoming lists, so a
/// wider read can never move the reminders or automatic recording.
struct CalendarRangeAnswer: Equatable {
    var events: [UnifiedCalendarEvent] = []
    var failures: [String] = []
    /// The all day events of the range, apart from `events`, which only holds timed ones.
    var allDayEvents: [UnifiedCalendarEvent] = []
}

/// Merges the copies of one range from the Mac and the connected accounts into one entry per
/// meeting. The first copy in source order stands, as the Mac copy does in the upcoming lists,
/// and the later copies only add their people and their meeting link.
enum CalendarRangeMerger {
    static func merge(
        _ groups: [[UnifiedCalendarEvent]],
        hiddenIDs: Set<String> = [],
        linksOnly: Bool = false,
        allDay: Bool = false
    ) -> [UnifiedCalendarEvent] {
        var merged: [UnifiedCalendarEvent] = []
        for event in groups.flatMap({ $0 }) {
            guard event.isAllDay == allDay,
                  !hiddenIDs.contains(event.id),
                  !hiddenIDs.contains(CalendarAnswers.key(event)),
                  !linksOnly || event.meetingURL != nil else { continue }
            if let index = merged.firstIndex(where: { isSameMeeting($0, event) }) {
                merged[index] = joined(merged[index], event)
            } else {
                merged.append(event)
            }
        }
        return merged.sorted {
            if $0.startDate != $1.startDate { return $0.startDate < $1.startDate }
            return $0.title < $1.title
        }
    }

    /// Whether two copies are one meeting: the same entry on a provider, or the same title at
    /// the same start on two calendars. Two entries of one calendar always stay two meetings.
    static func isSameMeeting(_ first: UnifiedCalendarEvent, _ second: UnifiedCalendarEvent) -> Bool {
        if first.source != .eventKit, second.source != .eventKit,
           first.resolvedCalendarOccurrence.provider == second.resolvedCalendarOccurrence.provider,
           first.resolvedCalendarOccurrence.eventID == second.resolvedCalendarOccurrence.eventID,
           !first.resolvedCalendarOccurrence.eventID.isEmpty {
            return true
        }
        guard calendar(of: first) != calendar(of: second),
              first.title.lowercased() == second.title.lowercased(),
              CalendarMeetings.isSameStart(first.startDate, second.startDate) else { return false }
        return true
    }

    private static func calendar(of event: UnifiedCalendarEvent) -> String {
        "\(event.source.rawValue)|\(event.calendarID ?? event.accountID ?? "")"
    }

    private static func joined(_ first: UnifiedCalendarEvent, _ second: UnifiedCalendarEvent) -> UnifiedCalendarEvent {
        var event = first
        if event.meetingURL == nil { event.meetingURL = second.meetingURL }
        event.joinAccount = MeetingJoinLink.preferredAccount([first.joinAccount, second.joinAccount])
        event.attendees = CalendarAttendee.deduplicated(first.attendees + second.attendees)
        var guests = first.guests
        var seen = Set(first.guests.map(\.id))
        for guest in second.guests where seen.insert(guest.id).inserted { guests.append(guest) }
        event.guests = guests
        if event.accountID == nil { event.accountID = second.accountID }
        if event.calendarName == nil { event.calendarName = second.calendarName }
        if event.calendarColorHex == nil { event.calendarColorHex = second.calendarColorHex }
        event.availability = first.availability ?? second.availability
        // One copy that says private is enough.
        event.isPrivate = first.isPrivate == true || second.isPrivate == true ? true : first.isPrivate ?? second.isPrivate
        event.reminders = first.reminders ?? second.reminders
        event.repeatRule = first.repeatRule ?? second.repeatRule
        return event
    }
}
