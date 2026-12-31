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
    /// Timed events of the shown calendars the link filter held back, once copies are merged.
    var hiddenEventCount = 0
}

/// Merges the copies of one range from the Mac and the connected accounts into one entry per
/// meeting. The first copy in source order stands, as the Mac copy does in the upcoming lists,
/// and the later copies only add their people and their meeting link. Where one copy comes from
/// a calendar that is off in Settings and the other from one that is on, the on copy stands, so
/// its reminder and link stay.
enum CalendarRangeMerger {
    static func merge(
        _ groups: [[UnifiedCalendarEvent]],
        hiddenIDs: Set<String> = [],
        linksOnly: Bool = false,
        allDay: Bool = false,
        alwaysShownKeys: Set<String> = [],
        settingsOffCalendarIDs: Set<String> = []
    ) -> [UnifiedCalendarEvent] {
        var merged: [UnifiedCalendarEvent] = []
        for event in groups.flatMap({ $0 }) {
            guard event.isAllDay == allDay,
                  !hiddenIDs.contains(event.id),
                  !hiddenIDs.contains(CalendarAnswers.key(event)),
                  !linksOnly || CalendarScreenEventRules.alwaysShown(event, alwaysShownKeys: alwaysShownKeys)
            else { continue }
            if let index = merged.firstIndex(where: { isSameMeeting($0, event) }) {
                let current = merged[index]
                if let off = current.calendarID, settingsOffCalendarIDs.contains(off),
                   !(event.calendarID.map { settingsOffCalendarIDs.contains($0) } ?? false) {
                    merged[index] = joined(event, current)
                } else {
                    merged[index] = joined(current, event)
                }
            } else {
                merged.append(event)
            }
        }
        return merged.sorted {
            if $0.startDate != $1.startDate { return $0.startDate < $1.startDate }
            return $0.title < $1.title
        }
    }

    /// How many meetings of the range the link filter holds back, once copies are merged. A
    /// meeting stays when one copy of it always shows, so the count is the merged meetings with
    /// no copy that always shows. One pass over the copies counts them, without building the
    /// merged events a second merge would build just to subtract counts.
    static func heldBackCount(
        _ groups: [[UnifiedCalendarEvent]],
        hiddenIDs: Set<String> = [],
        alwaysShownKeys: Set<String> = []
    ) -> Int {
        var seen: [UnifiedCalendarEvent] = []
        var alwaysShown: [Bool] = []
        for event in groups.flatMap({ $0 }) {
            guard !event.isAllDay,
                  !hiddenIDs.contains(event.id),
                  !hiddenIDs.contains(CalendarAnswers.key(event))
            else { continue }
            let shows = CalendarScreenEventRules.alwaysShown(event, alwaysShownKeys: alwaysShownKeys)
            if let index = seen.firstIndex(where: { isSameMeeting($0, event) }) {
                alwaysShown[index] = alwaysShown[index] || shows
            } else {
                seen.append(event)
                alwaysShown.append(shows)
            }
        }
        return alwaysShown.filter { !$0 }.count
    }

    /// Whether two copies are one meeting: the same entry on a provider, or the same title at
    /// the same start on two calendars. Two entries of one calendar always stay two meetings.
    static func isSameMeeting(_ first: UnifiedCalendarEvent, _ second: UnifiedCalendarEvent) -> Bool {
        if (first.source == .eventKit && second.source == .googleCalendar) ||
            (second.source == .eventKit && first.source == .googleCalendar),
           let a = first.calendarUID.map(entryUID), let b = second.calendarUID.map(entryUID), !a.isEmpty, !b.isEmpty {
            guard a == b else { return false }
            let left = first.resolvedCalendarOccurrence
            let right = second.resolvedCalendarOccurrence
            if left.seriesID == nil && right.seriesID == nil { return true }
            return left.originalStartTime == right.originalStartTime
                || CalendarMeetings.isSameStart(first.startDate, second.startDate)
        }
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

    /// The Mac adds "/RID=" and a number to the UID of one changed day of a series. Google does not.
    private static func entryUID(_ uid: String) -> String {
        uid.range(of: "/RID=").map { String(uid[..<$0.lowerBound]) } ?? uid
    }

    private static func calendar(of event: UnifiedCalendarEvent) -> String {
        "\(event.source.rawValue)|\(event.calendarID ?? event.accountID ?? "")"
    }

    private static func standing(_ event: UnifiedCalendarEvent, for macCopy: UnifiedCalendarEvent) -> UnifiedCalendarEvent {
        var event = event
        event.macCopyKey = CalendarAnswers.key(macCopy)
        return event
    }

    private static func joined(_ first: UnifiedCalendarEvent, _ second: UnifiedCalendarEvent) -> UnifiedCalendarEvent {
        // The connected copy carries the version and the guest list used for edits.
        if first.source == .eventKit, second.source == .googleCalendar, second.calendarUID != nil {
            return standing(second, for: first)
        }
        if first.source == .googleCalendar, first.calendarUID != nil, second.source == .eventKit {
            return standing(first, for: second)
        }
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
