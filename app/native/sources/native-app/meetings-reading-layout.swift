// ───────────────────────────────────────────────────────────────
// MODULE: Meetings Reading Layout
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pure rules of the Desk and Cards views: the date groups with their sums, what a meeting's
// notes hold for a reader, the words of a card and how the arrows walk a grid. Nothing here
// draws, so a test reaches every rule without a window.
import AppKit
import Foundation
import Observation
import TranscriberCore

extension PerformanceCounters.Name {
    /// The reading groups of the desk or card list were built again.
    static let readingGroupsMade = PerformanceCounters.Name(rawValue: "readingGroupsMade")
    /// A month heading of the reading groups was formatted.
    static let readingMonthTitlesFormatted = PerformanceCounters.Name(rawValue: "readingMonthTitlesFormatted")
}

// MARK: - 1. GRID DIRECTION
/// An arrow key on a grid of cards.
enum TranscriberTileGridDirection: Equatable, Sendable {
    case left, right, up, down
}

// MARK: - 2. GROUPS
enum MeetingsReadingLayout {
    /// The view decides how the recent days group: Desk parts today from the rest of the week.
    enum Grouping: Equatable {
        case desk, cards
    }

    struct Group: Identifiable, Equatable {
        let id: String
        let title: String
        var rows: [FolderMeetingRow]

        var seconds: TimeInterval { rows.reduce(0) { $0 + $1.durationSeconds } }

        /// The count and recorded length at the end of a heading, such as "2 meetings · 49m".
        var facts: String {
            "\(FolderBrowserLogic.countLabel(rows.count)) · \(TranscriberDateFormatting.hoursMinutes(seconds))"
        }
    }

    /// A recorded length as the app writes it on its own, such as "25m" or "2h 5m". Nil without
    /// a whole minute, so a note stands without a length.
    static func lengthLabel(_ seconds: Double) -> String? {
        guard Int((seconds / 60).rounded()) > 0 else { return nil }
        return TranscriberDateFormatting.hoursMinutes(seconds)
    }

    /// One line of facts, such as a date, a length and a folder. The middle dot is glued to the
    /// word before it with a non-breaking space, so a wrap ends a line after the dot, never
    /// before it.
    static func factsLine(_ parts: [String?]) -> String {
        parts.compactMap { part in
            guard let part, !part.isEmpty else { return nil }
            return part
        }
        .joined(separator: "\u{00A0}· ")
    }

    /// Newest group first, unless the list is sorted oldest first. The sort applies within each
    /// group. A meeting whose start cannot be read stands in a last group of its own. Month names
    /// are formatted once per distinct month and read in the given locale and calendar.
    static func groups(_ rows: [FolderMeetingRow], by grouping: Grouping, sort: FolderSort, now: Date,
                       calendar: Calendar = .current, locale: Locale = .current,
                       scope: String = "") -> [Group] {
        PerformanceCounters.count(.readingGroupsMade, scope: scope)
        let week = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        let previous = calendar.date(byAdding: .weekOfYear, value: -1, to: week) ?? week
        var monthStyle = Date.FormatStyle().month(.wide)
        monthStyle.locale = locale
        monthStyle.timeZone = calendar.timeZone
        var monthYearStyle = monthStyle.year()
        var monthNames: [Date: String] = [:]
        var found: [String: (order: Date, group: Group)] = [:]
        for row in rows {
            let date = MeetingBrowserLogic.parseDate(row.startTime, timeZone: calendar.timeZone)
            let key: String
            let title: String
            let order: Date
            if let date {
                if grouping == .desk, calendar.isDate(date, inSameDayAs: now) {
                    (key, title, order) = ("today", "Today", calendar.startOfDay(for: now))
                } else if date >= week {
                    (key, title, order) = ("week", grouping == .desk ? "Earlier this week" : "This week", week)
                } else if date >= previous {
                    (key, title, order) = ("last-week", "Last week", previous)
                } else {
                    let month = calendar.dateInterval(of: .month, for: date)?.start ?? date
                    let name: String
                    if let kept = monthNames[month] {
                        name = kept
                    } else {
                        PerformanceCounters.count(.readingMonthTitlesFormatted, scope: scope)
                        name = calendar.isDate(date, equalTo: now, toGranularity: .year)
                            ? date.formatted(monthStyle) : date.formatted(monthYearStyle)
                        monthNames[month] = name
                    }
                    (key, title, order) = ("month-\(Int(month.timeIntervalSince1970))", name, month)
                }
            } else {
                (key, title, order) = ("undated", "No date", .distantPast)
            }
            found[key, default: (order, Group(id: key, title: title, rows: []))].group.rows.append(row)
        }
        let oldestFirst = sort.key == .lastMeeting && sort.ascending
        return found.values
            .sorted { left, right in
                if left.group.id == "undated" || right.group.id == "undated" { return right.group.id == "undated" }
                return oldestFirst ? left.order < right.order : left.order > right.order
            }
            .map { entry in
                var group = entry.group
                group.rows = FolderBrowserLogic.sortedMeetings(group.rows, by: sort)
                return group
            }
    }

    // MARK: - 3. GRID KEYBOARD
    /// Where an arrow lands in a grid of groups, each of which starts its own line. `index` counts
    /// across all groups. Nil when nothing stands that way.
    static func gridTarget(_ index: Int, counts: [Int], columns: Int,
                           direction: TranscriberTileGridDirection) -> Int? {
        let total = counts.reduce(0, +)
        guard total > 0, (0..<total).contains(index), columns > 0 else { return nil }
        switch direction {
        case .left: return index > 0 ? index - 1 : nil
        case .right: return index < total - 1 ? index + 1 : nil
        case .up, .down:
            var start = 0
            var group = 0
            while index >= start + counts[group] {
                start += counts[group]
                group += 1
            }
            let place = index - start
            let column = place % columns
            if direction == .down {
                if place + columns < counts[group] { return index + columns }
                // A short last line is still a line below.
                if place / columns < (counts[group] - 1) / columns { return start + counts[group] - 1 }
                guard let next = counts.indices.first(where: { $0 > group && counts[$0] > 0 }) else { return nil }
                return start + counts[group] + min(column, counts[next] - 1)
            }
            if place >= columns { return index - columns }
            guard let before = counts.indices.last(where: { $0 < group && counts[$0] > 0 }) else { return nil }
            let lastLine = (counts[before] - 1) / columns * columns
            return start - counts[before] + min(lastLine + column, counts[before] - 1)
        }
    }

    // MARK: - 2b. CARD SENTENCES
    /// Whole sentences of a summary, each keeping its end mark. A mark inside a number or a
    /// short form still ends a sentence only before a space and a capital or digit.
    static func sentences(in text: String) -> [String] {
        var result: [String] = []
        var start = text.startIndex
        var index = text.startIndex
        while index < text.endIndex {
            let character = text[index]
            if character == "." || character == "!" || character == "?" {
                let next = text.index(after: index)
                if next == text.endIndex {
                    result.append(String(text[start..<next]).trimmingCharacters(in: .whitespaces))
                    start = next
                    break
                }
                if text[next] == " " {
                    let afterSpace = text.index(after: next)
                    if afterSpace < text.endIndex, text[afterSpace].isUppercase
                        || text[afterSpace].isNumber {
                        result.append(String(text[start..<next]).trimmingCharacters(in: .whitespaces))
                        start = text.index(after: next)
                        index = text.index(after: next)
                        continue
                    }
                }
            }
            index = text.index(after: index)
        }
        let tail = String(text[start..<text.endIndex]).trimmingCharacters(in: .whitespaces)
        if !tail.isEmpty { result.append(tail) }
        return result.filter { !$0.isEmpty }
    }

    /// The lines whole sentences take when wrapped at a width in the given face.
    static func wrappedLineCount(_ text: String, textWidth: CGFloat, font: NSFont) -> Int {
        guard textWidth > 0 else { return .max }
        let spaceWidth = (" " as NSString).size(withAttributes: [.font: font]).width
        var lines = 1
        var lineWidth: CGFloat = 0
        for word in text.split(separator: " ") {
            let wordText = String(word)
            let wordWidth = (wordText as NSString).size(withAttributes: [.font: font]).width
            if wordWidth > textWidth {
                if lineWidth > 0 { lines += 1; lineWidth = 0 }
                lines += Int((wordWidth / textWidth).rounded(.up)) - 1
                lineWidth = wordWidth - CGFloat(Int(wordWidth / textWidth)) * textWidth
                continue
            }
            let extra = (lineWidth > 0 ? spaceWidth : 0) + wordWidth
            if lineWidth > 0, lineWidth + extra > textWidth {
                lines += 1
                lineWidth = wordWidth
            } else {
                lineWidth += extra
            }
        }
        return lines
    }

    /// Whole sentences that fit in two lines. The first sentence stands whole even when it
    /// alone needs more, so a card cuts only that sentence.
    static func fittedCardText(sentences: [String], textWidth: CGFloat, font: NSFont) -> String {
        var fitted: [String] = []
        for sentence in sentences {
            let candidate = (fitted + [sentence]).joined(separator: " ")
            if fitted.isEmpty || wrappedLineCount(candidate, textWidth: textWidth, font: font) <= 2 {
                fitted.append(sentence)
            } else {
                break
            }
        }
        return fitted.joined(separator: " ")
    }
}

// MARK: - 4. NOTES FOR A READER
/// The parts of a meeting's notes the reading area draws in its own order: the summary, the
/// decisions and the action items, and every other line as markdown under them.
struct MeetingsReadingNotes: Equatable, Sendable {
    var summary = ""
    var decisions: [String] = []
    var actions: [MeetingNotesStructure.ActionItem] = []
    var rest = ""
    /// The summary as plain sentences, which a card stops at whole sentences.
    var summarySentences: [String] = []

    /// Notes with none of the three parts read best as the preview draws them.
    var hasParts: Bool { !summary.isEmpty || !decisions.isEmpty || !actions.isEmpty }
    var openCount: Int { actions.filter { !$0.isDone }.count }

    /// "2 open" while a task is open, "All done" once every task is ticked, nothing without tasks.
    var footLabel: String? {
        guard !actions.isEmpty else { return nil }
        return openCount > 0 ? "\(openCount) open" : "All done"
    }

    /// The summary as plain words, fitted whole sentences first.
    var cardText: String {
        cardText(textWidth: rem(MeetingsCardsMetrics.leastWidth) - 2 * TranscriberTheme.spacing12,
                 font: AppFonts.font(size: TranscriberTheme.textSize(MeetingsCardsMetrics.summaryTextSize)))
    }

    /// Whole sentences of the summary that fit in two lines at the given text width. A first
    /// sentence too long for two lines stands whole and the card cuts it.
    func cardText(textWidth: CGFloat, font: NSFont) -> String {
        MeetingsReadingLayout.fittedCardText(sentences: summarySentences, textWidth: textWidth, font: font)
    }

    /// The plain words of a summary section, with its headings and list marks taken off.
    static func plainSummary(_ summary: String) -> String {
        let words = summary.components(separatedBy: "\n").compactMap { line -> String? in
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            guard !trimmed.isEmpty, !NotesDividerLine.isDividerLine(trimmed),
                  MeetingsPreviewCopy.heading(trimmed) == nil else { return nil }
            let body = MeetingNotesStructure.listBody(in: line) ?? trimmed
            let styled = try? AttributedString(markdown: body, options: .init(
                interpretedSyntax: .inlineOnlyPreservingWhitespace))
            return styled.map { String($0.characters) } ?? body
        }
        return words.joined(separator: " ")
    }

    static func read(_ markdown: String) -> MeetingsReadingNotes {
        let structure = MeetingNotesStructure.parse(markdown)
        var notes = MeetingsReadingNotes(decisions: structure.decisions.map(\.text), actions: structure.actions)
        let consumed = Set(structure.decisions.map(\.line) + structure.actions.map(\.line))
        var summary: [String] = []
        var rest: [String] = []
        /// The heading of a decisions or actions part, kept back until a line under it needs it.
        var heldHeading: String?
        var kind = MeetingNotesStructure.Section.other
        var summaryLevel: Int?
        var readSummary = false
        var inFence = false
        let lines = markdown.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: "\n")
        let titleLine = titleLine(of: lines)
        for (index, line) in lines.enumerated() {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("```") || trimmed.hasPrefix("~~~") {
                inFence.toggle()
            } else if !inFence, let heading = MeetingsPreviewCopy.heading(trimmed) {
                if let level = summaryLevel, heading.level <= level { summaryLevel = nil }
                kind = MeetingNotesStructure.section(forHeading: heading.text)
                heldHeading = nil
                if kind != .other {
                    heldHeading = line
                } else if !readSummary, MeetingsPreviewCopy.namesSummary(heading.text) {
                    summaryLevel = heading.level
                    readSummary = true
                } else if summaryLevel != nil {
                    summary.append(line)
                } else if index != titleLine {
                    rest.append(line)
                }
                continue
            }
            if consumed.contains(index) { continue }
            if kind == .other, summaryLevel != nil {
                summary.append(line)
            } else {
                if let held = heldHeading, !trimmed.isEmpty {
                    rest.append(held)
                    heldHeading = nil
                }
                rest.append(line)
            }
        }
        notes.summary = summary.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        notes.summarySentences = MeetingsReadingLayout.sentences(in: plainSummary(notes.summary))
        notes.rest = droppingEmptyHeadings(rest).joined(separator: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return notes
    }

    /// The line of the heading that names the whole note: the first one, with every other heading
    /// under it and no words of its own. The page shows the title already.
    private static func titleLine(of lines: [String]) -> Int? {
        var title: (line: Int, level: Int)?
        var hasPart = false
        var inFence = false
        for (index, line) in lines.enumerated() {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty { continue }
            let isFence = trimmed.hasPrefix("```") || trimmed.hasPrefix("~~~")
            if isFence { inFence.toggle() }
            let heading = isFence || inFence ? nil : MeetingsPreviewCopy.heading(trimmed)
            guard let title else {
                guard let heading else { return nil }
                title = (index, heading.level)
                continue
            }
            if let heading {
                if heading.level <= title.level { return nil }
                hasPart = true
            } else if !hasPart {
                return nil
            }
        }
        return hasPart ? title?.line : nil
    }

    /// Leaves out a heading with no words under it, neither its own nor in a part below it.
    private static func droppingEmptyHeadings(_ lines: [String]) -> [String] {
        var kept: [String] = []
        for (index, line) in lines.enumerated() {
            guard let heading = MeetingsPreviewCopy.heading(line.trimmingCharacters(in: .whitespaces)) else {
                kept.append(line)
                continue
            }
            var hasWords = false
            for below in lines[(index + 1)...] {
                let trimmed = below.trimmingCharacters(in: .whitespaces)
                if let next = MeetingsPreviewCopy.heading(trimmed) {
                    if next.level <= heading.level { break }
                } else if !trimmed.isEmpty {
                    hasWords = true
                    break
                }
            }
            if hasWords { kept.append(line) }
        }
        return kept
    }
}

// MARK: - 5. MEMORY
/// The fitted card texts of one meeting, kept by text width and face. Fitting measures
/// every word of the summary, so a redraw takes the kept fit instead of measuring again.
/// The lock guards the fits, so the cache may be shared between reads of one entry.
final class MeetingsCardFitCache: @unchecked Sendable {
    private var fits: [String: String] = [:]
    private let lock = NSLock()

    var count: Int {
        lock.lock()
        defer { lock.unlock() }
        return fits.count
    }

    /// The most exact-width fits one entry keeps, so live resize steps cannot grow it without bound.
    private static let limit = 32

    func text(textWidth: CGFloat, font: NSFont, fit: () -> String) -> String {
        let key = "\(textWidth)|\(font.fontName)|\(font.pointSize)"
        lock.lock()
        if let kept = fits[key] {
            lock.unlock()
            return kept
        }
        lock.unlock()
        let fitted = fit()
        lock.lock()
        if fits.count >= Self.limit { fits.removeAll() }
        fits[key] = fitted
        lock.unlock()
        return fitted
    }
}

/// What the rows, the cards and the reading area know about a meeting's notes. The notes are
/// parsed once per meeting and notes text, never per draw. Parsing runs off the main thread in
/// batches, so a row draws at once and its open count lands when its batch is read.
@MainActor @Observable
final class MeetingsReadingMemory {
    struct Entry {
        let record: MeetingRecord
        let notes: MeetingsReadingNotes
        /// The card fits of this entry, kept with it. A new read of the notes is a
        /// new entry, so a stale fit never stands for changed words.
        var cardFits = MeetingsCardFitCache()

        /// Whole sentences of the summary fitted to two lines, fitted once per width
        /// and face for this entry instead of on every draw.
        func cardText(textWidth: CGFloat, font: NSFont) -> String {
            cardFits.text(textWidth: textWidth, font: font) {
                notes.cardText(textWidth: textWidth, font: font)
            }
        }
    }

    private struct Held {
        let announcements: Int
        let entry: Entry
    }

    /// Meetings parsed per batch off the main thread.
    static let batchSize = 8
    /// Meetings past the one in sight that a row asks to have read ahead.
    static let lookaheadCount = 8

    /// Bumped as each batch lands, so the views redraw with the counts that arrived.
    private(set) var revision = 0
    @ObservationIgnored private var ready: [Int64: Held] = [:]
    @ObservationIgnored private var queue: [Int64] = []
    @ObservationIgnored private var queued: Set<Int64> = []
    @ObservationIgnored private var pendingRecords: [Int64: MeetingRecord] = [:]
    @ObservationIgnored private var pendingAnnouncements: [Int64: Int] = [:]
    @ObservationIgnored private var loadingGeneration: Int?
    @ObservationIgnored private var generation = 0
    /// Reads a record off the main thread for a row that holds none. The page that owns the
    /// store sets it once, and the batch reads through it.
    @ObservationIgnored var recordLoader: (@Sendable (Int64) async -> MeetingRecord?)?

    /// The ready entry, or nil while its notes are still being read. `known` is the record the
    /// page already holds. Without one, `read` asks the library once and again only after the
    /// library announces a change. A missing entry is queued for the next batch.
    func entry(id: Int64, known: MeetingRecord?, announcements: Int, read: () -> MeetingRecord?,
               priority: Bool = false) -> Entry? {
        let held = ready[id]
        let current = known
            ?? (held?.announcements == announcements ? held?.entry.record : nil)
            ?? read()
        guard let current else { return nil }
        return heldEntry(id: id, known: known, announcements: announcements, current: current,
                         priority: priority)
    }

    /// The ready entry for a page that never reads the library while it draws. Without a held
    /// or known record it queues the loader for the next batch and answers nil until that
    /// batch lands.
    func loadedEntry(id: Int64, known: MeetingRecord?, announcements: Int,
                     priority: Bool = false) -> Entry? {
        let held = ready[id]
        let current = known
            ?? (held?.announcements == announcements ? held?.entry.record : nil)
        guard let current else {
            enqueueLoad(id: id, announcements: announcements, priority: priority)
            return nil
        }
        return heldEntry(id: id, known: known, announcements: announcements, current: current,
                         priority: priority)
    }

    /// The record a landed entry holds, without reading the library again.
    func record(id: Int64) -> MeetingRecord? { ready[id]?.entry.record }

    private func heldEntry(id: Int64, known: MeetingRecord?, announcements: Int,
                           current: MeetingRecord, priority: Bool) -> Entry? {
        let held = ready[id]
        if let held, held.entry.record.formattedNotes == current.formattedNotes,
           known != nil || held.announcements == announcements {
            guard held.entry.record != current || held.announcements != announcements else {
                return held.entry
            }
            let fresh = Entry(record: current, notes: held.entry.notes, cardFits: held.entry.cardFits)
            ready[id] = Held(announcements: announcements, entry: fresh)
            return fresh
        }
        enqueue(id: id, record: current, announcements: announcements, priority: priority)
        return nil
    }

    /// Queues a meeting for the next batch without asking for its entry here.
    func request(id: Int64, record: MeetingRecord, announcements: Int, priority: Bool = false) {
        enqueue(id: id, record: record, announcements: announcements, priority: priority)
    }

    /// Stores the held entry with one action line flipped, under the record the
    /// save just wrote. The ticked meeting keeps its pane, its row and its counts
    /// as the person left them, instead of waiting for a fresh batch to land.
    func storeTicked(record: MeetingRecord, line: Int, announcements: Int) -> Bool {
        guard let held = ready[record.id],
              let index = held.entry.notes.actions.firstIndex(where: { $0.line == line }) else { return false }
        var notes = held.entry.notes
        let action = notes.actions[index]
        notes.actions[index] = MeetingNotesStructure.ActionItem(
            text: action.text, isDone: !action.isDone, owner: action.owner, due: action.due, line: action.line)
        ready[record.id] = Held(announcements: announcements, entry: Entry(record: record, notes: notes))
        pendingRecords[record.id] = nil
        if queued.contains(record.id) {
            queued.remove(record.id)
            queue.removeAll { $0 == record.id }
        }
        revision += 1
        return true
    }

    /// Reads the meeting afresh the next time it is drawn.
    func forget(_ id: Int64) {
        ready[id] = nil
        pendingRecords[id] = nil
        pendingAnnouncements[id] = nil
        if queued.contains(id) {
            queued.remove(id)
            queue.removeAll { $0 == id }
        }
    }

    func forgetAll() {
        generation += 1
        ready.removeAll(keepingCapacity: true)
        queue.removeAll(keepingCapacity: true)
        queued.removeAll(keepingCapacity: true)
        pendingRecords.removeAll(keepingCapacity: true)
        pendingAnnouncements.removeAll(keepingCapacity: true)
    }

    private func enqueue(id: Int64, record: MeetingRecord, announcements: Int, priority: Bool) {
        if let held = ready[id], held.entry.record.formattedNotes == record.formattedNotes {
            return
        }
        if queued.contains(id) {
            guard pendingRecords[id]?.formattedNotes != record.formattedNotes else {
                if priority { moveToFront(id) }
                return
            }
            pendingRecords[id] = record
            pendingAnnouncements[id] = announcements
            if priority { moveToFront(id) }
            return
        }
        queued.insert(id)
        pendingRecords[id] = record
        pendingAnnouncements[id] = announcements
        if priority {
            queue.insert(id, at: 0)
        } else {
            queue.append(id)
        }
        startLoading()
    }

    private func enqueueLoad(id: Int64, announcements: Int, priority: Bool) {
        guard recordLoader != nil else { return }
        if queued.contains(id) {
            pendingAnnouncements[id] = announcements
            if priority { moveToFront(id) }
            return
        }
        queued.insert(id)
        pendingAnnouncements[id] = announcements
        if priority {
            queue.insert(id, at: 0)
        } else {
            queue.append(id)
        }
        startLoading()
    }

    private func moveToFront(_ id: Int64) {
        queue.removeAll { $0 == id }
        queue.insert(id, at: 0)
    }

    private func startLoading() {
        guard loadingGeneration == nil, !queue.isEmpty else { return }
        let generation = generation
        loadingGeneration = generation
        Task { [weak self] in
            while let batch = await self?.takeBatch(generation: generation), !batch.isEmpty {
                var resolved: [(Int64, MeetingRecord, Int)] = []
                for item in batch {
                    if let record = item.record {
                        resolved.append((item.id, record, item.announcements))
                    } else if let loader = self?.recordLoader, let record = await loader(item.id) {
                        resolved.append((item.id, record, item.announcements))
                    }
                }
                let parsed = await Task.detached(priority: .utility) {
                    resolved.map { id, record, announcements in
                        (id, announcements, record, MeetingsReadingNotes.read(record.formattedNotes))
                    }
                }.value
                await self?.storeBatch(parsed, generation: generation)
            }
            await self?.finishLoading(generation: generation)
        }
    }

    private func takeBatch(generation: Int) -> [(id: Int64, record: MeetingRecord?, announcements: Int)] {
        guard generation == self.generation, !queue.isEmpty else { return [] }
        let ids = Array(queue.prefix(Self.batchSize))
        queue.removeFirst(ids.count)
        return ids.map { id in
            queued.remove(id)
            let record = pendingRecords.removeValue(forKey: id)
            let announcements = pendingAnnouncements.removeValue(forKey: id) ?? 0
            return (id, record, announcements)
        }
    }

    private func storeBatch(_ parsed: [(Int64, Int, MeetingRecord, MeetingsReadingNotes)],
                            generation: Int) {
        guard generation == self.generation else { return }
        for (id, announcements, record, notes) in parsed {
            if let pending = pendingRecords[id], pending.formattedNotes != record.formattedNotes {
                continue
            }
            ready[id] = Held(announcements: announcements,
                             entry: Entry(record: record, notes: notes))
        }
        revision += 1
    }

    private func finishLoading(generation: Int) {
        guard loadingGeneration == generation else { return }
        loadingGeneration = nil
        startLoading()
    }
}
