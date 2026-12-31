// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Visibility
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// What the Calendar page reads and shows of the calendars and their events, worked out from the
// page's own stored choices alone. No view and no provider read stands here, so every rule can
// be checked alone. The readers of the upcoming lists never read these choices.
import Foundation
import TranscriberCore

// MARK: - 1. CALENDARS
/// Which calendars the page reads and lists. Three stored sets decide: off in Settings, hidden
/// by the eye on this page, and shown on this page although Settings turned the calendar off.
enum CalendarScreenPageCalendars {
    /// The calendars the page must not read. The shown list wins over both others, so the stored
    /// lists can never contradict each other: a calendar the page shows is read, whatever else
    /// stands.
    static func hiddenOnPage(
        offInSettings: Set<String>, hiddenByEye: Set<String>, shownOnPage: Set<String>
    ) -> Set<String> {
        offInSettings.union(hiddenByEye).subtracting(shownOnPage)
    }

    /// Whether one calendar shows on the page, read off the same hidden set. A calendar with no
    /// id passes, as the event filters let legacy events without one through.
    static func isShown(
        calendarID: String?, offInSettings: Set<String>, hiddenByEye: Set<String>, shownOnPage: Set<String>
    ) -> Bool {
        calendarID.map {
            !hiddenOnPage(offInSettings: offInSettings, hiddenByEye: hiddenByEye, shownOnPage: shownOnPage).contains($0)
        } ?? true
    }
}

// MARK: - 2. EVENTS
/// Which events of the shown calendars the page keeps and how it draws them.
enum CalendarScreenEventRules {
    /// The keys a stored meeting names: its occurrence key and its event id. An event one of
    /// these names has a meeting behind it, so its copy always shows and draws as a meeting.
    static func namedKeys(meetings: [MeetingRecord]) -> Set<String> {
        var keys = Set<String>()
        for meeting in meetings {
            if let occurrence = meeting.calendarOccurrence {
                keys.insert(CalendarAnswers.key(occurrence))
            }
            if let id = meeting.calendarEventID, !id.isEmpty {
                keys.insert(id)
            }
        }
        return keys
    }

    /// Whether the merge keeps one timed event while the page's switch is off: a link, a stored
    /// meeting behind it, or the person made or changed it in this app.
    static func alwaysShown(_ event: UnifiedCalendarEvent, alwaysShownKeys: Set<String>) -> Bool {
        event.meetingURL != nil
            || alwaysShownKeys.contains(CalendarAnswers.key(event))
            || alwaysShownKeys.contains(event.id)
    }

    /// The keys of the shown events no meeting stands behind. They draw a step quieter than a
    /// meeting and never count as one.
    static func plainEventKeys(events: [UnifiedCalendarEvent], namedKeys: Set<String>) -> Set<String> {
        var keys = Set<String>()
        for event in events where event.meetingURL == nil
            && !namedKeys.contains(CalendarAnswers.key(event)) && !namedKeys.contains(event.id) {
            keys.insert(CalendarAnswers.key(event))
            keys.insert(event.id)
        }
        return keys
    }

    /// Whether the page treats one event as an event without a meeting.
    static func isPlain(_ event: UnifiedCalendarEvent, plainKeys: Set<String>) -> Bool {
        plainKeys.contains(CalendarAnswers.key(event)) || plainKeys.contains(event.id)
    }
}

// MARK: - 3. KEPT EVENTS
/// The stable ids of events the person made or changed in this app, with the moment each was
/// last written. A small local list: it forgets entries older than 90 days, so an event saved
/// here never vanishes the moment it is saved, and nothing old is kept forever.
enum CalendarScreenKeptEvents {
    static let key = "calendar.screen.keptEvents"
    /// How long an entry is kept, in seconds.
    static let forgetAfter: TimeInterval = 90 * 86_400

    private static func stored(_ store: UserDefaults?) -> [String: Double] {
        guard let all = store?.dictionary(forKey: key) else { return [:] }
        return all.reduce(into: [String: Double]()) { result, pair in
            if let seconds = (pair.value as? NSNumber)?.doubleValue {
                result[pair.key] = seconds
            }
        }
    }

    /// The entries still kept at `now`; older ones are forgotten.
    private static func pruned(_ all: [String: Double], at now: Date) -> [String: Double] {
        all.filter { now.timeIntervalSince(Date(timeIntervalSince1970: $0.value)) <= forgetAfter }
    }

    /// The keys still kept at `now`. The store forgets what the read forgets, so no stale key
    /// outlives its 90 days in storage either.
    static func keptKeys(_ store: UserDefaults?, now: Date) -> Set<String> {
        let all = stored(store)
        let kept = pruned(all, at: now)
        if kept.count != all.count { store?.set(kept, forKey: key) }
        return Set(kept.keys)
    }

    /// Remembers one event's key, pruning what is older than 90 days on the way.
    static func remember(_ eventKey: String, at now: Date, in store: UserDefaults?) {
        guard let store, !eventKey.isEmpty else { return }
        var all = pruned(stored(store), at: now)
        all[eventKey] = now.timeIntervalSince1970
        store.set(all, forKey: key)
    }

    static func forget(_ eventKey: String, in store: UserDefaults?) {
        guard let store else { return }
        var all = stored(store)
        guard all.removeValue(forKey: eventKey) != nil else { return }
        store.set(all, forKey: key)
    }
}
