// ───────────────────────────────────────────────────────────────
// MODULE: Chat Index Layout
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The keyboard list of saved chats on the Chat page: its shortcuts, the day sections it draws
// from the stored chats, and the words of its rows and action bar.
// MARK: - 1. IMPORTS
import Foundation
import TranscriberCore
import SwiftUI

extension PerformanceCounters.Name {
    /// The chat list grouped its chats into day sections again.
    static let chatIndexSections = PerformanceCounters.Name(rawValue: "chatIndexSections")
}

// MARK: - 2. SHORTCUTS
enum ChatIndexShortcuts {
    /// Return opens the selected chat.
    static let open = TranscriberShortcut.returnKey
    static let rename = MeetingsBottomEdge.renameShortcut
    static let delete = MeetingsBottomEdge.deleteShortcut
    /// Puts the caret in the composer under the list, as Ask opens it on the other lists.
    static let ask = MeetingsBottomEdge.askShortcut
    static let actions = MeetingsBottomEdge.actionsShortcut

    /// Every key the chat list answers itself. None may belong to a menu item.
    static let listShortcuts: [TranscriberShortcut] = [ask, actions, rename, delete]
}

// MARK: - 3. SECTIONS
struct ChatIndexSection: Equatable, Identifiable {
    let id: Date
    let title: String
    let chats: [MeetingChatSession]

    static func == (lhs: ChatIndexSection, rhs: ChatIndexSection) -> Bool {
        guard lhs.id == rhs.id, lhs.title == rhs.title, lhs.chats.count == rhs.chats.count else { return false }
        return zip(lhs.chats, rhs.chats).allSatisfy { pair in
            pair.0.id == pair.1.id && pair.0.title == pair.1.title
        }
    }
}

enum ChatIndexLogic {
    static func itemID(_ chat: UUID) -> String { "chat:\(chat.uuidString)" }

    static func chatID(_ itemID: String?) -> UUID? {
        guard let itemID, itemID.hasPrefix("chat:") else { return nil }
        return UUID(uuidString: String(itemID.dropFirst("chat:".count)))
    }

    /// The chats whose titles hold every word of the search, by the local day they last changed:
    /// Today, Yesterday, then one section per earlier day, newest first within a day.
    static func sections(
        _ chats: [MeetingChatSession],
        query: String,
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> [ChatIndexSection] {
        PerformanceCounters.count(.chatIndexSections)
        let words = query.split(whereSeparator: \.isWhitespace).map(String.init)
        let matching = chats.filter { chat in
            words.allSatisfy { chat.title.range(of: $0, options: [.caseInsensitive, .diacriticInsensitive]) != nil }
        }
        let byDay = Dictionary(grouping: matching) { calendar.startOfDay(for: $0.updatedAt) }
        return byDay.keys.sorted(by: >).map { day in
            let sorted = (byDay[day] ?? []).sorted { $0.updatedAt > $1.updatedAt }
            return ChatIndexSection(id: day, title: dayTitle(day, now: now, calendar: calendar), chats: sorted)
        }
    }

    /// The heading of one day: Today or Yesterday by the list's now, then the weekday with
    /// the numbered date, such as "Monday 07.12.2026".
    static func dayTitle(_ day: Date, now: Date, calendar: Calendar = .current) -> String {
        let start = calendar.startOfDay(for: day)
        let today = calendar.startOfDay(for: now)
        if start == today { return "Today" }
        if start == calendar.date(byAdding: .day, value: -1, to: today) { return "Yesterday" }
        var weekday = Date.FormatStyle.dateTime.weekday(.wide)
        weekday.timeZone = calendar.timeZone
        return "\(start.formatted(weekday)) \(TranscriberDateFormatting.listDate(start, timeZone: calendar.timeZone))"
    }

    static func order(_ sections: [ChatIndexSection]) -> [String] {
        sections.flatMap { $0.chats.map { itemID($0.id) } }
    }

    /// The selected row: only the stored selection while it is listed. A fresh draft has no
    /// selection at all, so no row shows the plate beside a New chat title.
    static func effectiveSelection(_ selection: String?, order: [String]) -> String? {
        guard let selection, order.contains(selection) else { return nil }
        return selection
    }

    /// The trailing word of a history row: the pending mutation while one runs, else the
    /// clock time of the last change, such as "9:20".
    static func trailingWord(
        updatedAt: Date,
        pending: MeetingChatPendingMutation?,
        locale: Locale = .current,
        timeZone: TimeZone = .current
    ) -> String {
        if let pending { return MeetingChatView.pendingLabel(pending) }
        return TranscriberDateFormatting.clockTime(updatedAt, locale: locale, timeZone: timeZone)
    }

    /// The secondary line under a history row title: "2 messages · 9:34", with a pending
    /// mutation named in place of the time. Every group heading already carries the day, so the
    /// row never repeats the date and the identifying title words keep their width.
    static func metaLine(
        messages: Int?,
        updatedAt: Date,
        pending: MeetingChatPendingMutation?,
        showsMessageCount: Bool = true,
        locale: Locale = .current,
        timeZone: TimeZone = .current
    ) -> String {
        metaLine(messages: messages,
                 trailing: trailingWord(updatedAt: updatedAt, pending: pending, locale: locale, timeZone: timeZone),
                 showsMessageCount: showsMessageCount)
    }

    /// The same line when the row already worked out its trailing word, so a row formats the
    /// time once for its meta line, its accessory and what it says aloud.
    static func metaLine(messages: Int?, trailing: String, showsMessageCount: Bool = true) -> String {
        let countPart = showsMessageCount ? messages.map { count($0, "message") } : nil
        return [countPart, trailing].compactMap { $0 }.joined(separator: " · ")
    }

    /// What a chat row says aloud and shows on hover: its title, its time and how many messages
    /// it holds. The page row draws title and time only, so the count stands here.
    static func rowSpoken(
        title: String,
        messages: Int?,
        updatedAt: Date,
        pending: MeetingChatPendingMutation?,
        locale: Locale = .current,
        timeZone: TimeZone = .current
    ) -> String {
        rowSpoken(title: title, messages: messages,
                  trailing: trailingWord(updatedAt: updatedAt, pending: pending, locale: locale, timeZone: timeZone))
    }

    /// The spoken row when the row already worked out its trailing word.
    static func rowSpoken(title: String, messages: Int?, trailing: String) -> String {
        var parts = [title, trailing]
        if let messages { parts.append(count(messages, "message")) }
        return parts.joined(separator: ", ")
    }

    static func count(_ value: Int, _ noun: String) -> String {
        value == 1 ? "1 \(noun)" : "\(value) \(noun)s"
    }

    /// The left of the action bar: how many chats the list shows.
    static func chatCount(_ count: Int) -> String {
        count == 1 ? "1 chat" : "\(count) chats"
    }
}

// MARK: - 4. PRESET SEARCH
/// A search the Chat list starts with. The app never sets one; the screenshot reference sets one
/// to draw a filtered list.
private struct ChatIndexPresetSearchKey: EnvironmentKey {
    static let defaultValue: String? = nil
}

extension EnvironmentValues {
    var chatIndexPresetSearch: String? {
        get { self[ChatIndexPresetSearchKey.self] }
        set { self[ChatIndexPresetSearchKey.self] = newValue }
    }
}
