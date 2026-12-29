// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Event Details
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import EventKit
import Foundation

/// How an event shows its time to others.
enum CalendarAvailability: Equatable, Sendable {
    case free, tentative, busy, away, elsewhere

    var isBusy: Bool { self != .free }

    init?(graphShowAs value: String?) {
        switch value {
        case "free": self = .free
        case "tentative": self = .tentative
        case "busy": self = .busy
        case "oof": self = .away
        case "workingElsewhere": self = .elsewhere
        default: return nil
        }
    }

    init?(_ value: EKEventAvailability) {
        switch value {
        case .free: self = .free
        case .tentative: self = .tentative
        case .busy: self = .busy
        case .unavailable: self = .away
        default: return nil
        }
    }
}

/// One reminder, counted back from the start. An all day event's can fall after it, below zero.
struct CalendarReminder: Equatable, Sendable {
    let minutesBefore: Int
    var byEmail = false

    /// Google's `reminders` object. Nil stands for the calendar's own default, which the event
    /// does not list.
    static func google(_ value: [String: Any]?) -> [CalendarReminder]? {
        guard let value, value["useDefault"] as? Bool == false else { return nil }
        return (value["overrides"] as? [[String: Any]] ?? []).compactMap { entry in
            (entry["minutes"] as? Int).map {
                CalendarReminder(minutesBefore: $0, byEmail: entry["method"] as? String == "email")
            }
        }
    }

    static func eventKit(_ alarms: [EKAlarm]?, start: Date) -> [CalendarReminder] {
        // An alarm tied to a place has no time to count.
        (alarms ?? []).filter { $0.proximity == EKAlarmProximity.none }.map { alarm in
            let offset = alarm.absoluteDate.map { $0.timeIntervalSince(start) } ?? alarm.relativeOffset
            return CalendarReminder(minutesBefore: Int((-offset / 60).rounded()), byEmail: alarm.type == .email)
        }
    }
}

/// How an event repeats. A rule with a part these fields cannot hold reads as nil, so that no
/// one writes back a smaller rule than the calendar has.
struct CalendarRepeatRule: Equatable, Sendable {
    enum Frequency: String, Sendable {
        case daily, weekly, monthly, yearly
    }

    /// A weekday, 1 for Sunday, and which of them in the month: 2 for the second, -1 for the last.
    struct Weekday: Equatable, Sendable {
        let day: Int
        var ordinal: Int? = nil
    }

    let frequency: Frequency
    var interval = 1
    var weekdays: [Weekday] = []
    var daysOfMonth: [Int] = []
    var months: [Int] = []
    /// The last moment or day the series may reach.
    var until: Date? = nil
    var count: Int? = nil

    private static let ruleDays = ["SU", "MO", "TU", "WE", "TH", "FR", "SA"]
    private static let graphDays = ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"]
    private static let graphOrdinals = ["first": 1, "second": 2, "third": 3, "fourth": 4, "last": -1]

    init(
        frequency: Frequency, interval: Int = 1, weekdays: [Weekday] = [], daysOfMonth: [Int] = [],
        months: [Int] = [], until: Date? = nil, count: Int? = nil
    ) {
        self.frequency = frequency
        self.interval = interval
        self.weekdays = weekdays
        self.daysOfMonth = daysOfMonth
        self.months = months
        self.until = until
        self.count = count
    }

    /// Google's `recurrence` lines. Only the RRULE line tells the rule.
    init?(recurrence lines: [String]?) {
        let rules = (lines ?? []).filter { $0.hasPrefix("RRULE:") }
        guard rules.count == 1 else { return nil }
        var parts: [String: String] = [:]
        for pair in rules[0].dropFirst("RRULE:".count).split(separator: ";") {
            let halves = pair.split(separator: "=", maxSplits: 1).map(String.init)
            guard halves.count == 2 else { return nil }
            parts[halves[0]] = halves[1]
        }
        let known: Set = ["FREQ", "INTERVAL", "BYDAY", "BYMONTHDAY", "BYMONTH", "COUNT", "UNTIL", "WKST"]
        guard parts.keys.allSatisfy(known.contains),
              let frequency = parts["FREQ"].flatMap({ Frequency(rawValue: $0.lowercased()) }) else { return nil }
        let days = parts["BYDAY"]?.split(separator: ",").map { Self.weekday(String($0)) } ?? []
        let monthDays = parts["BYMONTHDAY"]?.split(separator: ",").map { Int($0) } ?? []
        let months = parts["BYMONTH"]?.split(separator: ",").map { Int($0) } ?? []
        guard !days.contains(nil), !monthDays.contains(nil), !months.contains(nil) else { return nil }
        self.init(
            frequency: frequency,
            interval: parts["INTERVAL"].flatMap { Int($0) } ?? 1,
            weekdays: days.compactMap { $0 },
            daysOfMonth: monthDays.compactMap { $0 },
            months: months.compactMap { $0 },
            until: parts["UNTIL"].flatMap(Self.ruleDate),
            count: parts["COUNT"].flatMap { Int($0) })
    }

    /// Microsoft Graph's `recurrence` of a series master.
    init?(graph value: MicrosoftGraphEvent.Recurrence?) {
        guard let pattern = value?.pattern, let type = pattern.type else { return nil }
        let names = pattern.daysOfWeek ?? []
        let numbers = names.compactMap { Self.graphDays.firstIndex(of: $0.lowercased()).map { $0 + 1 } }
        guard numbers.count == names.count else { return nil }
        let interval = pattern.interval ?? 1
        let until = value?.range?.type == "endDate" ? value?.range?.endDate.flatMap(Self.ruleDate) : nil
        let count = value?.range?.type == "numbered" ? value?.range?.numberOfOccurrences : nil
        let month = pattern.month.map { [$0] } ?? []
        let monthDay = pattern.dayOfMonth.map { [$0] } ?? []
        switch type {
        case "daily":
            self.init(frequency: .daily, interval: interval, until: until, count: count)
        case "weekly":
            self.init(frequency: .weekly, interval: interval, weekdays: numbers.map { Weekday(day: $0) },
                      until: until, count: count)
        case "absoluteMonthly":
            self.init(frequency: .monthly, interval: interval, daysOfMonth: monthDay, until: until, count: count)
        case "absoluteYearly":
            self.init(frequency: .yearly, interval: interval, daysOfMonth: monthDay, months: month,
                      until: until, count: count)
        case "relativeMonthly", "relativeYearly":
            // "The first of these days" over several days is one date a month, which one
            // ordinal per weekday cannot say.
            guard numbers.count == 1, let ordinal = Self.graphOrdinals[pattern.index ?? "first"] else { return nil }
            let yearly = type == "relativeYearly"
            self.init(frequency: yearly ? .yearly : .monthly, interval: interval,
                      weekdays: [Weekday(day: numbers[0], ordinal: ordinal)],
                      months: yearly ? month : [], until: until, count: count)
        default:
            return nil
        }
    }

    init?(_ rule: EKRecurrenceRule?) {
        guard let rule, rule.setPositions?.isEmpty ?? true, rule.weeksOfTheYear?.isEmpty ?? true,
              rule.daysOfTheYear?.isEmpty ?? true else { return nil }
        let frequency: Frequency
        switch rule.frequency {
        case .daily: frequency = .daily
        case .weekly: frequency = .weekly
        case .monthly: frequency = .monthly
        case .yearly: frequency = .yearly
        @unknown default: return nil
        }
        self.init(
            frequency: frequency,
            interval: rule.interval,
            weekdays: (rule.daysOfTheWeek ?? []).map {
                Weekday(day: $0.dayOfTheWeek.rawValue, ordinal: $0.weekNumber == 0 ? nil : $0.weekNumber)
            },
            daysOfMonth: (rule.daysOfTheMonth ?? []).map(\.intValue),
            months: (rule.monthsOfTheYear ?? []).map(\.intValue),
            until: rule.recurrenceEnd?.endDate,
            count: rule.recurrenceEnd.flatMap { $0.occurrenceCount > 0 ? $0.occurrenceCount : nil })
    }

    /// An RRULE weekday such as `MO`, `2TU` or `-1FR`.
    private static func weekday(_ text: String) -> Weekday? {
        guard let day = ruleDays.firstIndex(of: String(text.suffix(2))) else { return nil }
        let prefix = text.dropLast(2)
        if prefix.isEmpty { return Weekday(day: day + 1) }
        return Int(prefix).map { Weekday(day: day + 1, ordinal: $0) }
    }

    /// `20261231`, `20261231T225959Z` or `2026-12-31`. A bare day is read at local midnight.
    private static func ruleDate(_ text: String) -> Date? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        if text.hasSuffix("Z") {
            formatter.timeZone = TimeZone(identifier: "UTC")
            formatter.dateFormat = "yyyyMMdd'T'HHmmss'Z'"
        } else {
            formatter.dateFormat = text.contains("-") ? "yyyy-MM-dd" : "yyyyMMdd"
        }
        return formatter.date(from: text)
    }
}
