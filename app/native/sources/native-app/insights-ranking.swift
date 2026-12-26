// ───────────────────────────────────────────────────────────────
// MODULE: Insights Ranking
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pure figures of the Insights story and of the ranking of people, folders and templates.
import Foundation
import TranscriberCore

// MARK: - 1. BUCKETS
/// The span one point of a weekly figure holds.
enum InsightsBucketUnit: Equatable {
    case day, week, month

    var noun: String {
        switch self {
        case .day: return "day"
        case .week: return "week"
        case .month: return "month"
        }
    }

    static func story(for range: InsightsRange) -> InsightsBucketUnit {
        switch range {
        case .sevenDays: return .day
        case .thirtyDays, .ninetyDays: return .week
        case .twelveMonths, .allTime: return .month
        }
    }
}

/// The days of one point, clipped to the range, and what they add up to.
struct InsightsBucket: Equatable {
    /// The Monday or the first of the month the bucket belongs to, which may lie before the range.
    let anchor: Date
    let first: Date
    let last: Date
    var value: Double
}

enum InsightsBuckets {
    /// Every bucket from `start` to `end`, also the empty ones, so a silent week shows as zero.
    static func make(_ samples: [(date: Date, value: Double)], from start: Date, to end: Date,
                     unit: InsightsBucketUnit, calendar: Calendar) -> [InsightsBucket] {
        var buckets: [InsightsBucket] = []
        var day = calendar.startOfDay(for: start)
        let last = calendar.startOfDay(for: end)
        var index: [Date: Int] = [:]
        while day <= last {
            let anchor = anchor(of: day, unit: unit, calendar: calendar)
            if let existing = index[anchor] {
                let bucket = buckets[existing]
                buckets[existing] = InsightsBucket(anchor: anchor, first: bucket.first, last: day, value: 0)
            } else {
                index[anchor] = buckets.count
                buckets.append(InsightsBucket(anchor: anchor, first: day, last: day, value: 0))
            }
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        for sample in samples {
            if let at = index[anchor(of: sample.date, unit: unit, calendar: calendar)] { buckets[at].value += sample.value }
        }
        return buckets
    }

    static func anchor(of date: Date, unit: InsightsBucketUnit, calendar: Calendar) -> Date {
        let day = calendar.startOfDay(for: date)
        switch unit {
        case .day: return day
        case .week:
            let offset = TranscriberDateFormatting.columnIndex(for: day, calendar: calendar)
            return calendar.date(byAdding: .day, value: -offset, to: day) ?? day
        case .month:
            let parts = calendar.dateComponents([.year, .month], from: day)
            return calendar.date(from: DateComponents(year: parts.year, month: parts.month, day: 1)) ?? day
        }
    }

    /// The days of a bucket, such as "11.11 – 15.11", a single day, or the month's name.
    static func label(_ bucket: InsightsBucket, unit: InsightsBucketUnit, namesYear: Bool, calendar: Calendar) -> String {
        switch unit {
        case .day: return TranscriberDateFormatting.dayMonth(bucket.first, calendar: calendar)
        case .week:
            let first = TranscriberDateFormatting.dayMonth(bucket.first, calendar: calendar)
            guard !calendar.isDate(bucket.first, inSameDayAs: bucket.last) else { return first }
            return "\(first) – \(TranscriberDateFormatting.dayMonth(bucket.last, calendar: calendar))"
        case .month:
            let parts = calendar.dateComponents([.month, .year], from: bucket.first)
            let name = TranscriberDateFormatting.shortMonthNames[min(max((parts.month ?? 1) - 1, 0), 11)]
            return namesYear ? "\(name) \((parts.year ?? 0) % 100)" : name
        }
    }
}

// MARK: - 2. STORY
/// The one sentence and the one line that tell how recorded meeting time changed.
struct InsightsStory: Equatable {
    let headline: String
    /// Nil when the period holds no meeting, which the headline says.
    let detail: String?
    let caption: String
    /// Empty when there is no chart to draw.
    let points: [TranscriberLineChartPoint]

    /// A change under this reads as about the same time.
    static let sameSeconds: Double = 15 * 60

    static func headline(seconds: Double, earlier: Double) -> String {
        let change = seconds - earlier
        guard abs(change) >= sameSeconds else { return "You spent about the same time in meetings." }
        let minutes = Int((abs(change) / 60).rounded())
        let amount: String
        if minutes < 60 {
            amount = "\(minutes) minutes"
        } else {
            let hours = Int((abs(change) / 3600).rounded())
            amount = hours == 1 ? "1 hour" : "\(hours) hours"
        }
        return "You spent \(amount) \(change < 0 ? "less" : "more") in meetings."
    }

    static func make(snapshot: InsightsSnapshot, range: InsightsRange, calendar: Calendar = .current) -> InsightsStory {
        let unit = InsightsBucketUnit.story(for: range)
        let caption = "Meeting hours per \(unit.noun)"
        guard snapshot.selected.meetings > 0 else {
            return InsightsStory(headline: "No meetings in this period.", detail: nil, caption: caption, points: [])
        }
        let seconds = snapshot.selected.meetingDurationSeconds
        let earlier = range == .allTime ? nil : snapshot.earlierMeetingSeconds
        let now = snapshot.generatedAt
        let recorded = "You recorded \(TranscriberDateFormatting.hoursMinutes(seconds))"
        let span = range == .allTime ? "in all time" : "in the last \(InsightsPageLogic.rangeLabel(range))"
        var detail = "\(recorded) \(span)."
        if let earlier, let bounds = range.earlierPeriod(now: now, calendar: calendar) {
            let last = calendar.date(byAdding: .day, value: -1, to: bounds.end) ?? bounds.end
            let relation = Int(seconds / 60) == Int(earlier / 60) ? "the same as"
                : seconds < earlier ? "down from" : "up from"
            detail = "\(recorded) \(span), \(relation) \(TranscriberDateFormatting.hoursMinutes(earlier)) between "
                + "\(TranscriberDateFormatting.dayMonth(bounds.start, calendar: calendar)) and "
                + "\(TranscriberDateFormatting.dayMonth(last, calendar: calendar))."
        }
        // With no earlier period there is nothing to compare, so the head names the subject alone.
        let headline = earlier.map { headline(seconds: seconds, earlier: $0) } ?? "Meeting time"
        return InsightsStory(headline: headline, detail: detail, caption: caption,
                             points: points(days: snapshot.dailyActivity, unit: unit, calendar: calendar))
    }

    static func points(days: [InsightsDailyActivity], unit: InsightsBucketUnit,
                       calendar: Calendar) -> [TranscriberLineChartPoint] {
        let sorted = days.sorted { $0.date < $1.date }
        guard let first = sorted.first?.date, let last = sorted.last?.date else { return [] }
        let buckets = InsightsBuckets.make(sorted.map { ($0.date, $0.meetingSeconds) }, from: first, to: last,
                                           unit: unit, calendar: calendar)
        let namesYear = calendar.component(.year, from: first) != calendar.component(.year, from: last)
        return buckets.enumerated().map { index, bucket in
            let label = InsightsBuckets.label(bucket, unit: unit, namesYear: namesYear, calendar: calendar)
            return TranscriberLineChartPoint(id: index, axisLabel: label, value: bucket.value,
                                             valueText: TranscriberDateFormatting.hoursMinutes(bucket.value))
        }
    }
}

// MARK: - 3. RANKING
/// What the ranking page ranks.
enum InsightsRankingSegment: String, CaseIterable, Hashable {
    case people, folders, templates

    var label: String {
        switch self {
        case .people: return "People"
        case .folders: return "Folders"
        case .templates: return "Templates"
        }
    }

    /// The stored symbol name the shared controls translate to their glyph.
    var symbol: String {
        switch self {
        case .people: return "person.2"
        case .folders: return "folder"
        case .templates: return "doc.text"
        }
    }
}

/// What the button over a row's details opens.
enum InsightsRankingTarget: Equatable {
    case person(InsightsRankingPerson)
    case folder(Int64)
    case template(String)
}

struct InsightsRankingRow: Identifiable, Equatable {
    let id: String
    let name: String
    let seconds: Double
    /// Against the first row, from zero to one.
    let fraction: Double
    let meetings: Int
    let target: InsightsRankingTarget?

    var time: String { TranscriberDateFormatting.hoursMinutes(seconds) }
}

struct InsightsRankingDetail: Equatable {
    let row: InsightsRankingRow
    /// The share of the speech of the row's meetings with voice data. Nil without any.
    let talkShare: Double?
    let done: Int
    let tasks: Int
    let weeks: [TranscriberLineChartPoint]
    let last: [InsightsRankingMeeting]

    var talkText: String {
        talkShare.map { "\(Int(($0 * 100).rounded()))%" } ?? "Not measured"
    }

    var tasksText: String {
        tasks == 0 ? "No tasks" : "\(done) of \(tasks)"
    }

    static func meetingsLine(_ count: Int, range: InsightsRange) -> String {
        let noun = count == 1 ? "1 meeting" : "\(count) meetings"
        return range == .allTime ? "\(noun) in all time" : "\(noun) in \(InsightsPageLogic.rangeLabel(range))"
    }
}

enum InsightsRanking {
    static let cardRows = 5

    /// The groups one meeting counts toward, each with its row id and name.
    private static func keys(of meeting: InsightsRankingMeeting, segment: InsightsRankingSegment,
                             owners: Set<String>) -> [(id: String, name: String, target: InsightsRankingTarget?)] {
        switch segment {
        case .people:
            var seen: Set<String> = []
            return meeting.people.filter { !owners.contains($0.id) && seen.insert($0.id).inserted }
                .map { ($0.id, $0.name, .person($0)) }
        case .folders:
            guard let id = meeting.folderID, let name = meeting.folderName else { return [("unfiled", "Unfiled", nil)] }
            return [("folder-\(id)", name, .folder(id))]
        case .templates:
            guard let name = meeting.templateName else { return [("unclassified", "Unclassified", nil)] }
            // Grouped by name as Meetings by type is, so both count one template the same way.
            return [("type:\(name.lowercased())", name, meeting.templateID.map { .template($0) })]
        }
    }

    /// The rows, most time first and by name on a tie.
    static func rows(_ source: InsightsRankingSource, segment: InsightsRankingSegment) -> [InsightsRankingRow] {
        var totals: [String: (name: String, seconds: Double, meetings: Int, target: InsightsRankingTarget?)] = [:]
        // The source lists the newest meeting first, which gives a row its newest name and target.
        for meeting in source.meetings {
            for key in keys(of: meeting, segment: segment, owners: source.ownerPersonIDs) {
                var total = totals[key.id] ?? (key.name, 0, 0, key.target)
                total.seconds += meeting.seconds
                total.meetings += 1
                totals[key.id] = total
            }
        }
        let sorted = totals.sorted { left, right in
            if left.value.seconds != right.value.seconds { return left.value.seconds > right.value.seconds }
            let order = left.value.name.localizedCaseInsensitiveCompare(right.value.name)
            return order == .orderedSame ? left.key < right.key : order == .orderedAscending
        }
        let first = max(sorted.first?.value.seconds ?? 0, 1)
        return sorted.map { id, total in
            InsightsRankingRow(id: id, name: total.name, seconds: total.seconds,
                               fraction: min(1, total.seconds / first), meetings: total.meetings, target: total.target)
        }
    }

    /// The meetings behind one row, newest first.
    static func meetings(_ source: InsightsRankingSource, segment: InsightsRankingSegment,
                         row: String) -> [InsightsRankingMeeting] {
        source.meetings.filter { meeting in
            keys(of: meeting, segment: segment, owners: source.ownerPersonIDs).contains { $0.id == row }
        }
    }

    static func talkShare(_ meetings: [InsightsRankingMeeting], personID: String) -> Double? {
        let heard = meetings.flatMap(\.speech)
        let whole = heard.reduce(0) { $0 + $1.seconds }
        guard whole > 0 else { return nil }
        return heard.filter { $0.personID == personID }.reduce(0) { $0 + $1.seconds } / whole
    }

    /// Done against all action items of the notes. With an owner only the items written for exactly
    /// that name count, since guessing who a task belongs to would credit the wrong person.
    static func tasks(notes: [String], owner: String?) -> (done: Int, total: Int) {
        let items = notes.flatMap { MeetingNotesStructure.parse($0).actions }
            .filter { owner == nil || $0.owner == owner }
        return (items.filter(\.isDone).count, items.count)
    }

    static func detail(_ source: InsightsRankingSource, segment: InsightsRankingSegment, row: InsightsRankingRow,
                       notes: [String], range: InsightsRange, now: Date,
                       calendar: Calendar = .current) -> InsightsRankingDetail {
        let meetings = meetings(source, segment: segment, row: row.id)
        var owner: String?
        var share: Double?
        if case .person(let person) = row.target {
            owner = person.name
            share = talkShare(meetings, personID: person.id)
        }
        let closed = tasks(notes: notes, owner: owner)
        let unit: InsightsBucketUnit = range == .twelveMonths || range == .allTime ? .month : .week
        let start = range.startDate(now: now, calendar: calendar) ?? meetings.map(\.date).min() ?? now
        let buckets = InsightsBuckets.make(meetings.map { ($0.date, $0.seconds) }, from: start, to: now,
                                           unit: unit, calendar: calendar)
        let namesYear = calendar.component(.year, from: start) != calendar.component(.year, from: now)
        let weeks = buckets.enumerated().map { index, bucket in
            // A week is named by its Monday, also when the range starts later in it.
            let label = unit == .week ? TranscriberDateFormatting.dayMonth(bucket.anchor, calendar: calendar)
                : InsightsBuckets.label(bucket, unit: unit, namesYear: namesYear, calendar: calendar)
            return TranscriberLineChartPoint(id: index, axisLabel: label, value: bucket.value,
                                             valueText: TranscriberDateFormatting.hoursMinutes(bucket.value))
        }
        return InsightsRankingDetail(row: row, talkShare: share, done: closed.done, tasks: closed.total,
                                     weeks: weeks, last: Array(meetings.prefix(3)))
    }

    /// The row an arrow key moves to, held at both ends.
    static func row(after chosen: String?, by offset: Int, in rows: [InsightsRankingRow]) -> String? {
        guard !rows.isEmpty else { return nil }
        guard let index = rows.firstIndex(where: { $0.id == chosen }) else { return rows[0].id }
        return rows[min(max(index + offset, 0), rows.count - 1)].id
    }

    /// When a meeting was, such as "Today 11:03" or "09.12.2026 9:53".
    static func dateText(_ date: Date, now: Date, calendar: Calendar = .current, locale: Locale = .current) -> String {
        guard calendar.isDate(date, inSameDayAs: now) else {
            return TranscriberDateFormatting.listDateTime(date, locale: locale, timeZone: calendar.timeZone)
        }
        var clock = Date.FormatStyle(date: .omitted, time: .shortened)
        clock.locale = locale
        clock.timeZone = calendar.timeZone
        return "Today \(date.formatted(clock))"
    }
}

/// Keeps the ranking rows, one row's meeting numbers and its figures for the source,
/// segment, row, notes, range and moment they were read under. While that key stands
/// the kept values come back as they are, so a redraw or a resize parses no notes and
/// rebuilds no bucket over the whole source again. It is a class because the page reads it
/// while it draws, and a write to view state there would ask for the next draw.
@MainActor
final class InsightsRankingMemo {
    private struct RowsKey: Equatable {
        let source: InsightsRankingSource
        let segment: InsightsRankingSegment
    }

    private var rowsKey: RowsKey?
    private(set) var rows: [InsightsRankingRow] = []

    func rows(source: InsightsRankingSource, segment: InsightsRankingSegment) -> [InsightsRankingRow] {
        let key = RowsKey(source: source, segment: segment)
        if rowsKey == key { return rows }
        rowsKey = key
        rows = InsightsRanking.rows(source, segment: segment)
        return rows
    }

    private struct MeetingsKey: Equatable {
        let source: InsightsRankingSource
        let segment: InsightsRankingSegment
        let rowID: String
    }

    private var meetingsKey: MeetingsKey?
    private(set) var meetingIDs: [Int64] = []

    func meetingIDs(source: InsightsRankingSource, segment: InsightsRankingSegment,
                              rowID: String) -> [Int64] {
        let key = MeetingsKey(source: source, segment: segment, rowID: rowID)
        if meetingsKey == key { return meetingIDs }
        meetingsKey = key
        meetingIDs = InsightsRanking.meetings(source, segment: segment, row: rowID).map(\.id)
        return meetingIDs
    }

    private struct DetailKey: Equatable {
        let source: InsightsRankingSource
        let segment: InsightsRankingSegment
        let row: InsightsRankingRow
        let notes: [String]
        let range: InsightsRange
        let now: Date
    }

    private var detailKey: DetailKey?
    private(set) var detail: InsightsRankingDetail?

    func detail(source: InsightsRankingSource, segment: InsightsRankingSegment,
                         row: InsightsRankingRow, notes: [String], range: InsightsRange,
                         now: Date) -> InsightsRankingDetail {
        let key = DetailKey(source: source, segment: segment, row: row, notes: notes, range: range, now: now)
        if detailKey == key, let detail { return detail }
        let read = InsightsRanking.detail(source, segment: segment, row: row, notes: notes, range: range, now: now)
        detailKey = key
        detail = read
        return read
    }
}
