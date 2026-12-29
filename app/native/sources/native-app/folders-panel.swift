// ───────────────────────────────────────────────────────────────
// MODULE: Folders Panel
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The facts of the folder panel as pure values: the totals, the longest and next
// meetings, the meetings of the last eight weeks, the people most often there, the
// open tasks with their nearest dates and the recent meetings. A line with no data
// is absent, so the panel draws only what the library holds.
import Foundation
import SwiftUI
import TranscriberCore

// MARK: - 1. FACTS
/// One open task, as the panel lists it.
struct FolderPanelTask: Equatable, Sendable {
    let title: String
    let due: Date?
    let meetingTitle: String
}

/// The facts of one folder, computed once from the light rows already loaded.
struct FolderPanelStats: Equatable {
    var totalDuration: TimeInterval = 0
    var meetingCount = 0
    var longestTitle: String?
    var longestDuration: TimeInterval = 0
    var nextTitle: String?
    var nextDate: Date?
    /// Direct subfolders with their subtree meeting counts.
    var subfolders: [(id: Int64, name: String, count: Int)] = []
    /// Meeting counts of the last eight weeks, oldest first, with their week numbers.
    var perWeek: [(week: Int, count: Int)] = []
    /// People by how many meetings of the folder they were in, most first.
    var people: [(name: String, count: Int)] = []
    var openTasks: [FolderPanelTask] = []
    /// The newest meetings by day, newest first.
    var recent: [FolderMeetingRow] = []

    var averageDuration: TimeInterval {
        meetingCount > 0 ? totalDuration / TimeInterval(meetingCount) : 0
    }

    static func == (lhs: FolderPanelStats, rhs: FolderPanelStats) -> Bool {
        lhs.totalDuration == rhs.totalDuration && lhs.meetingCount == rhs.meetingCount
            && lhs.longestTitle == rhs.longestTitle && lhs.longestDuration == rhs.longestDuration
            && lhs.nextTitle == rhs.nextTitle && lhs.nextDate == rhs.nextDate
            && lhs.subfolders.map { "\($0.id):\($0.count)" } == rhs.subfolders.map { "\($0.id):\($0.count)" }
            && lhs.perWeek.map { "\($0.week):\($0.count)" } == rhs.perWeek.map { "\($0.week):\($0.count)" }
            && lhs.people.map { "\($0.name):\($0.count)" } == rhs.people.map { "\($0.name):\($0.count)" }
            && lhs.openTasks == rhs.openTasks
            && lhs.recent.map(\.id) == rhs.recent.map(\.id)
    }
}

// MARK: - 2. RULES
enum FolderPanelLogic {
    /// The folder ids at and under `root`, with nil for Unfiled. A meeting whose folder
    /// is unknown counts as Unfiled.
    static func subtreeIDs(of root: Int64?, in folders: [MeetingFolder]) -> Set<Int64?> {
        guard let root else { return [nil] }
        if root == FoldersTree.libraryKey { return Set(folders.map { $0.id as Int64? }).union([nil]) }
        var ids: Set<Int64?> = [root]
        var frontier = [root]
        while let parent = frontier.popLast() {
            for folder in folders where folder.parentID == parent {
                if ids.insert(folder.id).inserted { frontier.append(folder.id) }
            }
        }
        return ids
    }

    /// The meetings at and under `root`. A meeting whose folder is unknown counts as Unfiled.
    static func subtreeMeetings(root: Int64?, folders: [MeetingFolder],
                                meetings: [FolderMeetingRow]) -> [FolderMeetingRow] {
        let known = Set(folders.map(\.id))
        let inside = subtreeIDs(of: root, in: folders)
        return meetings.filter { meeting in
            inside.contains(meeting.folderID.flatMap { known.contains($0) ? $0 : nil })
        }
    }

    /// The facts of the folder at `root` from the meetings at and under it. The next meeting
    /// also reads the coming calendar events of the folder: an event belongs to the folder of
    /// the last meeting of its series, as the week colours read it, so a planned meeting with
    /// no stored meeting still stands as the next one.
    static func stats(root: Int64?, folders: [MeetingFolder], meetings: [FolderMeetingRow],
                      peopleByMeeting: [Int64: [String]], tasks: [FolderPanelTask],
                      now: Date, calendar: Calendar = .current,
                      upcoming: [UnifiedCalendarEvent] = [], seriesMeetings: [MeetingRecord] = [],
                      knownAs: [String: Set<String>] = [:]) -> FolderPanelStats {
        let known = Set(folders.map(\.id))
        func belongs(to owner: Int64?) -> Bool {
            switch root {
            case nil:
                return owner == nil
            case FoldersTree.libraryKey?:
                return true
            case let id?:
                var current = owner
                var seen = Set<Int64>()
                while let folderID = current {
                    if folderID == id { return true }
                    guard seen.insert(folderID).inserted else { return false }
                    current = folders.first { $0.id == folderID }?.parentID
                }
                return false
            }
        }
        func belongs(_ meeting: FolderMeetingRow) -> Bool {
            belongs(to: meeting.folderID.flatMap { known.contains($0) ? $0 : nil })
        }
        let held = meetings.filter(belongs)
        var stats = FolderPanelStats()
        stats.meetingCount = held.count
        stats.totalDuration = held.reduce(0) { $0 + max(0, $1.durationSeconds) }
        if let longest = held.filter({ $0.durationSeconds > 0 }).max(by: { $0.durationSeconds < $1.durationSeconds }) {
            stats.longestTitle = longest.title
            stats.longestDuration = longest.durationSeconds
        }
        let dated = held.compactMap { meeting -> (FolderMeetingRow, Date)? in
            MeetingBrowserLogic.parseDate(meeting.startTime).map { (meeting, $0) }
        }
        var next: (title: String, date: Date)?
        func consider(_ title: String, _ date: Date) {
            if let current = next, date >= current.date { return }
            next = (title, date)
        }
        for meeting in dated where meeting.1 > now {
            consider(meeting.0.title, meeting.1)
        }
        for event in upcoming where !event.isAllDay && event.startDate > now {
            guard let last = CalendarPageModel.lastSeriesMeeting(
                of: event, in: seriesMeetings, knownAs: knownAs) else { continue }
            let owner = last.folderID.flatMap { known.contains($0) ? $0 : nil }
            if belongs(to: owner) { consider(event.title, event.startDate) }
        }
        if let next {
            stats.nextTitle = next.title
            stats.nextDate = next.date
        }
        stats.subfolders = folders
            .filter { root == nil ? ($0.parentID.flatMap { known.contains($0) ? $0 : nil } == nil) : $0.parentID == root }
            .map { folder in
                let inside = subtreeIDs(of: folder.id, in: folders)
                let count = meetings.filter { meeting in
                    inside.contains(meeting.folderID.flatMap { known.contains($0) ? $0 : nil })
                }.count
                return (id: folder.id, name: folder.name, count: count)
            }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        let thisWeek = MeetingsWeekLogic.weekStart(of: now, calendar: calendar)
        stats.perWeek = (0..<8).map { offset in
            let start = calendar.date(byAdding: .day, value: -7 * (7 - offset), to: thisWeek) ?? thisWeek
            let end = calendar.date(byAdding: .day, value: 7, to: start) ?? start.addingTimeInterval(7 * 86_400)
            let count = dated.filter { $0.1 >= start && $0.1 < end }.count
            return (week: calendar.component(.weekOfYear, from: start), count: count)
        }
        var counts: [String: Int] = [:]
        var seenPeople: Set<String> = []
        for meeting in held {
            seenPeople.removeAll()
            for name in peopleByMeeting[meeting.id] ?? [] where seenPeople.insert(name).inserted {
                counts[name, default: 0] += 1
            }
        }
        stats.people = counts
            .sorted { lhs, rhs in
                if lhs.value != rhs.value { return lhs.value > rhs.value }
                return lhs.key.localizedStandardCompare(rhs.key) == .orderedAscending
            }
            .prefix(3)
            .map { (name: $0.key, count: $0.value) }
        stats.openTasks = tasks.sorted { lhs, rhs in
            switch (lhs.due, rhs.due) {
            case let (l?, r?): return l < r
            case (nil, _?): return false
            case (_?, nil): return true
            case (nil, nil): return lhs.title < rhs.title
            }
        }
        stats.recent = dated.sorted { $0.1 > $1.1 }.prefix(3).map(\.0)
        return stats
    }

    /// The height and value share of each week bar, by the shared chart domain. A week with
    /// no meeting takes the chart's zero height and no share, so its stub never reads as a bar.
    static func weekBars(counts: [Int], fullHeight: CGFloat,
                         zeroHeight: CGFloat) -> [(height: CGFloat, fraction: Double)] {
        let domain = TranscriberBarChartLogic.domain(for: counts.map(Double.init))
        return counts.map { count in
            let fraction = count > 0
                ? TranscriberBarChartLogic.fraction(value: Double(count), domain: domain) : 0
            let height = count > 0
                ? max(zeroHeight, CGFloat(fraction) * fullHeight) : zeroHeight
            return (height: height, fraction: fraction)
        }
    }

    /// The width of a week bar in a slot of the width given: the chart's slot inset, held to
    /// the most a bar may take, so a wide panel keeps narrow bars.
    static func weekBarWidth(slotWidth: CGFloat, maximum: CGFloat) -> CGFloat {
        min(max(slotWidth * (1 - 2 * TranscriberChartMetrics.barSlotInset), 0), maximum)
    }

    /// The cache key of one folder panel read. It holds every value the stats
    /// read: the subtree rows, the folders, the people, the coming events and
    /// their series meetings, the person filter, the reading revision, the
    /// library announcements and the day. Any change of them reads a new key.
    static func statsKey(root: Int64?, subtree: [FolderMeetingRow],
                         folders: [MeetingFolder],
                         peopleByMeeting: [Int64: [String]],
                         upcoming: [UnifiedCalendarEvent],
                         seriesMeetings: [MeetingRecord],
                         knownAs: [String: Set<String>],
                         personFilterID: String?,
                         readingRevision: Int, libraryAnnouncements: Int,
                         day: Date, calendar: Calendar = .current) -> String {
        PerformanceCounters.count(.folderStatsKeyBuild)
        let rows = subtree.map {
            "\($0.id)|\($0.title)|\($0.startTime)|\($0.durationSeconds)|\($0.folderID ?? -1)"
        }
        let folderWords = folders.map {
            "\($0.id)|\($0.name)|\($0.parentID ?? -1)"
        }
        let people = subtree.map { row in
            "\(row.id):\((peopleByMeeting[row.id] ?? []).joined(separator: ","))"
        }
        let events = upcoming.map {
            "\($0.id)|\($0.title)|\($0.startDate.timeIntervalSinceReferenceDate)"
                + "|\($0.resolvedCalendarOccurrence.identityKey)"
        }
        let series = seriesMeetings.map {
            "\($0.id)|\($0.folderID ?? -1)|\($0.calendarEventID ?? "")"
                + "|\($0.calendarOccurrence?.identityKey ?? "")|\($0.startTime)"
        }
        let known = knownAs.keys.sorted().flatMap { key -> [String] in
            (knownAs[key] ?? []).sorted().map { "\(key)=\($0)" }
        }
        let dayStart = calendar.startOfDay(for: day).timeIntervalSinceReferenceDate
        let parts = [String(root ?? -1), rows.joined(separator: ","),
                     folderWords.joined(separator: ","), people.joined(separator: ","),
                     events.joined(separator: ","), series.joined(separator: ","),
                     known.joined(separator: ","), personFilterID ?? "-",
                     String(readingRevision), String(libraryAnnouncements),
                     String(dayStart)]
        return parts.joined(separator: "\u{1F}")
    }

    /// The open tasks of the given meetings, with the meeting each stands in. The note
    /// lines carry the due date where the writer set one, as `YYYY-MM-DD` after the task.
    static func tasks(meetings: [FolderMeetingRow], notesByMeeting: [Int64: String],
                      calendar: Calendar = .current) -> [FolderPanelTask] {
        var found: [FolderPanelTask] = []
        for meeting in meetings {
            guard let notes = notesByMeeting[meeting.id] else { continue }
            for line in notes.components(separatedBy: .newlines) {
                let trimmed = line.trimmingCharacters(in: .whitespaces)
                guard trimmed.hasPrefix("- [ ]") else { continue }
                var text = String(trimmed.dropFirst(5)).trimmingCharacters(in: .whitespaces)
                var due: Date?
                if let range = text.range(of: "\\d{4}-\\d{2}-\\d{2}", options: .regularExpression) {
                    let raw = String(text[range])
                    let parts = raw.split(separator: "-").compactMap { Int($0) }
                    if parts.count == 3 {
                        due = calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
                    }
                    text = text.replacingOccurrences(of: raw, with: "").trimmingCharacters(in: .whitespaces)
                }
                if let range = text.range(of: "\\{[^}]*\\}", options: .regularExpression) {
                    text = String(text[..<range.lowerBound]).trimmingCharacters(in: .whitespaces)
                }
                found.append(FolderPanelTask(title: NotesInlineParser.words(text), due: due,
                                             meetingTitle: meeting.title))
            }
        }
        return found
    }
}

// MARK: - 3. PANEL
/// The panel row and bar sizes, in unzoomed points.
enum FolderPanelMetrics {
    /// The width of the name beside a people bar.
    static let nameWidth: CGFloat = 92
    /// The thickness of a people bar.
    static let barThickness: CGFloat = 4
    /// The height of a people row and of a tappable panel line.
    static let rowHeight: CGFloat = 24
    /// The height of an open task line.
    static let taskRowHeight: CGFloat = 32
    /// The width of a fact label.
    static let factLabelWidth: CGFloat = 104
    /// The height of the count over a week bar.
    static let weekCountHeight: CGFloat = 16
    /// The height of the week bar area.
    static let weekBarHeight: CGFloat = 40
    /// The height of the tallest week bar.
    static let fullBarHeight: CGFloat = 36
    /// The most width a week bar may take, in a panel of any width.
    static let maxWeekBarWidth: CGFloat = 24
}

/// The folder panel beside the list. Open folder stands at the top under the facts line,
/// and nothing stands pinned at the foot. Every line is left out when the data for it is
/// absent.
struct FolderPanelDetail: View {
    let summary: FolderSummary
    let stats: FolderPanelStats?
    let now: Date
    /// Draws the close cross with its hover plate, for a picture.
    var closeForceHover = false
    let onClose: () -> Void
    let onOpenFolder: (Int64?) -> Void
    let onOpenMeeting: (Int64) -> Void

    private var subfolderCount: Int { stats?.subfolders.count ?? summary.subfolderCount }

    /// The facts under the folder name. A count of nothing is left out, unless it is all there is.
    static func countsLine(folders: Int, meetings: Int) -> String {
        var parts: [String] = []
        if folders > 0 { parts.append("\(folders) folder\(folders == 1 ? "" : "s")") }
        if meetings > 0 || folders == 0 {
            parts.append("\(meetings) direct meeting\(meetings == 1 ? "" : "s")")
        }
        return parts.joined(separator: " · ")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing20) {
                // The head stands as the meeting panel head stands: the title and its line of
                // facts close together, the main action a full step under them.
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                    HStack(alignment: .top, spacing: TranscriberTheme.spacing12) {
                        VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                            Text(summary.name)
                                .font(TranscriberTheme.title2Semibold())
                                .foregroundStyle(TranscriberTheme.textPrimary)
                                .fixedSize(horizontal: false, vertical: true)
                                .accessibilityAddTraits(.isHeader)
                            Text(Self.countsLine(folders: subfolderCount,
                                                 meetings: summary.directCount))
                                .font(TranscriberTheme.callout())
                                .foregroundStyle(TranscriberTheme.textTertiary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        TranscriberCloseButton(action: onClose, forceHover: closeForceHover)
                    }
                    Button { onOpenFolder(summary.id) } label: {
                        TranscriberButtonLabel(FoldersCopy.Actions.openFolder)
                            .padding(.horizontal, TranscriberTheme.spacing14)
                    }
                    .buttonStyle(.transcriber(.secondary, size: .regular))
                    .accessibilityIdentifier("folders.openFolder")
                }
                if let stats, !stats.people.isEmpty {
                    HStack(spacing: TranscriberTheme.spacing4) {
                        ForEach(stats.people.prefix(3), id: \.name) { person in
                            TranscriberAvatar(name: person.name)
                        }
                    }
                    .accessibilityLabel(stats.people.map(\.name).joined(separator: ", "))
                }
                if let stats, stats.meetingCount > 0 {
                    facts(stats)
                }
                if let stats, !stats.subfolders.isEmpty {
                    section("Folders") {
                        VStack(spacing: 0) {
                            ForEach(Array(stats.subfolders.enumerated()), id: \.element.id) { index, folder in
                                FolderPanelRowButton(
                                    help: "Open \(folder.name)",
                                    showsHairline: index < stats.subfolders.count - 1,
                                    action: { onOpenFolder(folder.id) }) {
                                    HStack(spacing: TranscriberTheme.spacing8) {
                                        TranscriberIcon(.folderSimple, size: TranscriberTheme.glyphMedium)
                                            .foregroundStyle(TranscriberTheme.textTertiary)
                                        Text(folder.name)
                                            .font(TranscriberTheme.callout())
                                            .foregroundStyle(TranscriberTheme.textPrimary)
                                            .transcriberCut(folder.name)
                                        Spacer(minLength: TranscriberTheme.spacing8)
                                        Text("\(folder.count)")
                                            .font(TranscriberTheme.metadata())
                                            .monospacedDigit()
                                            .foregroundStyle(TranscriberTheme.textTertiary)
                                    }
                                }
                            }
                        }
                    }
                }
                if let stats, !stats.perWeek.isEmpty {
                    section("Meetings per week") {
                        perWeekBars(stats)
                    }
                }
                if let stats, !stats.people.isEmpty {
                    section("Most often there") {
                        VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                            ForEach(stats.people, id: \.name) { person in
                                HStack(spacing: TranscriberTheme.spacing8) {
                                    TranscriberAvatar(name: person.name)
                                    Text(person.name)
                                        .font(TranscriberTheme.callout())
                                        .foregroundStyle(TranscriberTheme.textPrimary)
                                        .transcriberCut(person.name)
                                        .frame(width: rem(FolderPanelMetrics.nameWidth), alignment: .leading)
                                    GeometryReader { proxy in
                                        ZStack(alignment: .leading) {
                                            Capsule().fill(TranscriberTheme.surfacePrimary)
                                            Capsule().fill(TranscriberTheme.textPrimary)
                                                .frame(width: proxy.size.width * proportion(person.count, of: stats))
                                        }
                                    }
                                    .frame(height: rem(FolderPanelMetrics.barThickness))
                                    Text("\(person.count) of \(stats.meetingCount)")
                                        .font(TranscriberTheme.metadata())
                                        .monospacedDigit()
                                        .foregroundStyle(TranscriberTheme.textTertiary)
                                        .fixedSize()
                                }
                                .frame(height: rem(FolderPanelMetrics.rowHeight))
                            }
                        }
                    }
                }
                if let stats, !stats.openTasks.isEmpty {
                    VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                        HStack(spacing: TranscriberTheme.spacing8) {
                            sectionTitle("Open tasks")
                            TranscriberBadge(text: MeetingsCopy.Shared.openCount(stats.openTasks.count),
                                             tabularDigits: true)
                        }
                        VStack(alignment: .leading, spacing: 0) {
                            ForEach(Array(stats.openTasks.enumerated()), id: \.offset) { _, task in
                                HStack(spacing: TranscriberTheme.spacing8) {
                                    Text(task.title)
                                        .font(TranscriberTheme.callout())
                                        .foregroundStyle(TranscriberTheme.textPrimary)
                                        .transcriberCut(task.title)
                                    Spacer(minLength: TranscriberTheme.spacing8)
                                    if let due = task.due {
                                        Text(TranscriberDateFormatting.listDate(due))
                                            .font(TranscriberTheme.metadata())
                                            .monospacedDigit()
                                            .foregroundStyle(TranscriberTheme.textTertiary)
                                    }
                                }
                                .frame(height: rem(FolderPanelMetrics.taskRowHeight))
                                .overlay(alignment: .bottom) {
                                    Rectangle().fill(TranscriberTheme.listHairline).frame(height: 1)
                                }
                            }
                        }
                    }
                }
                if let stats, !stats.recent.isEmpty {
                    section("Recent meetings") {
                        VStack(spacing: 0) {
                        ForEach(stats.recent, id: \.id) { meeting in
                            FolderPanelRowButton(
                                help: "Open \(meeting.title)",
                                action: { onOpenMeeting(meeting.id) }) {
                                HStack(spacing: TranscriberTheme.spacing8) {
                                    TranscriberIcon(.waveform, size: TranscriberTheme.glyphMedium)
                                        .foregroundStyle(TranscriberTheme.textTertiary)
                                    Text(meeting.title)
                                        .font(TranscriberTheme.callout())
                                        .foregroundStyle(TranscriberTheme.textPrimary)
                                        .transcriberCut(meeting.title)
                                    Spacer(minLength: TranscriberTheme.spacing8)
                                    if let length = MeetingsListFormatting.recordingLength(meeting.durationSeconds) {
                                        Text(length)
                                            .font(TranscriberTheme.metadata())
                                            .monospacedDigit()
                                            .foregroundStyle(TranscriberTheme.textTertiary)
                                    }
                                }
                            }
                        }
                        }
                    }
                }
            }
            .padding(TranscriberTheme.spacing20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .focusSection()
        .background(TranscriberTheme.backgroundBase)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(summary.name) details")
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(TranscriberTheme.headline())
            .foregroundStyle(TranscriberTheme.textPrimary)
            .accessibilityAddTraits(.isHeader)
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            sectionTitle(title)
            content()
        }
    }

    private func proportion(_ count: Int, of stats: FolderPanelStats) -> CGFloat {
        let top = stats.people.map(\.count).max() ?? 1
        return top > 0 ? CGFloat(count) / CGFloat(top) : 0
    }

    private func facts(_ stats: FolderPanelStats) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            if let total = FolderBrowserLogic.recordedLabel(stats.totalDuration),
               let average = FolderBrowserLogic.recordedLabel(stats.averageDuration) {
                factRow("Total length", "\(total), \(average) on average")
            }
            if let title = stats.longestTitle,
               let length = FolderBrowserLogic.recordedLabel(stats.longestDuration) {
                factRow("Longest", "\(title), \(length)")
            }
            if let next = stats.nextDate {
                factRow("Next meeting", FoldersPageText.dateTime(next))
            }
        }
        .padding(.vertical, TranscriberTheme.spacing8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .top) { Rectangle().fill(TranscriberTheme.listHairline).frame(height: 1) }
        .overlay(alignment: .bottom) { Rectangle().fill(TranscriberTheme.listHairline).frame(height: 1) }
    }

    private func factRow(_ label: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing8) {
            Text(label)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .frame(width: rem(FolderPanelMetrics.factLabelWidth), alignment: .leading)
            Text(value)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .transcriberCut(value, lines: 2)
        }
        .accessibilityElement(children: .combine)
    }

    private func perWeekBars(_ stats: FolderPanelStats) -> some View {
        // The bars are the shared chart bar, scaled by the shared chart domain, so a week bar
        // and a chart bar stand in one form at any panel width.
        let bars = FolderPanelLogic.weekBars(
            counts: stats.perWeek.map(\.count),
            fullHeight: rem(FolderPanelMetrics.fullBarHeight),
            zeroHeight: TranscriberBarChartMetrics.zeroHeight)
        return HStack(alignment: .bottom, spacing: TranscriberTheme.spacing8) {
            ForEach(Array(stats.perWeek.enumerated()), id: \.offset) { index, week in
                VStack(spacing: TranscriberTheme.spacing4) {
                    Text("\(week.count)")
                        .font(TranscriberTheme.metadata())
                        .monospacedDigit()
                        .foregroundStyle(week.count > 0 ? TranscriberTheme.textPrimary : TranscriberTheme.textTertiary)
                        .frame(height: rem(FolderPanelMetrics.weekCountHeight))
                    GeometryReader { proxy in
                        TranscriberChartBar(color: TranscriberBarChartLogic.barColor(
                            fraction: bars[index].fraction,
                            ramp: .solid(TranscriberTheme.textTertiary)), wash: 0)
                            .frame(width: FolderPanelLogic.weekBarWidth(
                                slotWidth: proxy.size.width,
                                maximum: rem(FolderPanelMetrics.maxWeekBarWidth)),
                                   height: bars[index].height)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    }
                    .frame(height: rem(FolderPanelMetrics.weekBarHeight))
                    Text("\(week.week)")
                        .font(TranscriberTheme.metadata())
                        .monospacedDigit()
                        .foregroundStyle(TranscriberTheme.textTertiary)
                }
                .frame(maxWidth: .infinity)
                .accessibilityLabel(
                    "Week \(week.week), \(week.count) meeting\(week.count == 1 ? "" : "s")")
            }
        }
    }
}

/// One tappable line of the folder panel, with a quiet plate under the pointer.
private struct FolderPanelRowButton<Content: View>: View {
    let help: String
    /// A hairline at the foot of the row, parting it from the row under it.
    var showsHairline = false
    let action: () -> Void
    @ViewBuilder let content: () -> Content

    var body: some View {
        Button(action: action) {
            content()
                .frame(maxWidth: .infinity, minHeight: rem(FolderPanelMetrics.rowHeight), alignment: .leading)
                .overlay(alignment: .bottom) {
                    if showsHairline {
                        Rectangle().fill(TranscriberTheme.listHairline).frame(height: 1)
                    }
                }
                .padding(.horizontal, TranscriberTheme.spacing4)
        }
        .buttonStyle(.transcriber(.quiet))
        // The glyph and hairline stand on the heading edges, and the plate hangs past them.
        .padding(.horizontal, -TranscriberTheme.spacing4)
        .transcriberHelp(help)
        .accessibilityLabel(help)
    }
}
