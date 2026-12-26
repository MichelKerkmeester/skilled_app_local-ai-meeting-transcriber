// ───────────────────────────────────────────────────────────────
// MODULE: Meetings Page Shells
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The equatable shells of the Meetings page. A shell compares only the values that decide what its
// part draws, so a width step inside one layout class does not describe the part again.
import Foundation
import SwiftUI
import TranscriberCore

// MARK: - 1. PAGE PART INPUTS

/// Everything the Today band draws that belongs to the page value. Recording state,
/// availability and the menus come from observable objects inside the closure.
struct MeetingsTodayBandInputs: Equatable {
    /// How often the library let its pages draw again with equal rows, because something beside the
    /// rows changed that no page can observe.
    let announcements: Int
    let overview: TodayOverview
    let now: Date
    let selection: TodayCardID?
    let columns: Int
    let isCompact: Bool
    let holdsSecondRow: Bool
    let isFolded: Bool
    /// The stored row count of the open strip. A low page draws one row without changing it.
    let storedRows: Int
    let isFinishedExpanded: Bool
    let isFinishedDisclosureSelected: Bool
    let calendarAccess: CalendarAccessSnapshot?
    let accessNotice: CalendarAccessNotice?
    let maximumHeight: CGFloat?
    let isNarrow: Bool
    let showsPane: Bool
    let zoomFactor: CGFloat
}

/// Everything the path bar draws that belongs to the page value. Menu contents read the live
/// app state inside the closure.
struct MeetingsHeaderInputs: Equatable {
    let announcements: Int
    let crumbs: [FolderBrowserCrumb]
    let meta: String
    let isNarrow: Bool
    let location: MeetingsFolderLocation
    let zoomFactor: CGFloat
    /// The folder summaries decide the counts and choices of the crumb menus.
    let summaries: MeetingsSharedArray<FolderSummary>
    let rowsCount: Int
}

/// An array compared by its shared storage first. The page hands many of the same array values
/// back on a width step, so the pointer check skips a walk over every element. Arrays built
/// apart still compare by value.
struct MeetingsSharedArray<Element: Equatable>: Equatable {
    let values: [Element]

    init(_ values: [Element]) {
        self.values = values
    }

    static func == (left: Self, right: Self) -> Bool {
        if left.values.count != right.values.count { return false }
        if left.values.isEmpty { return true }
        let leftAddress = left.values.withUnsafeBufferPointer { $0.baseAddress }
        let rightAddress = right.values.withUnsafeBufferPointer { $0.baseAddress }
        if leftAddress == rightAddress { return true }
        return left.values == right.values
    }
}

// MARK: - 2. SHELLS

/// The Today band, described again only when its inputs change. A width step inside one layout
/// class changes none of them, and the band's own layout still follows the width.
struct MeetingsTodayBandShell<Content: View>: View, Equatable {
    let inputs: MeetingsTodayBandInputs
    let counterScope: String
    @ViewBuilder let content: (MeetingsTodayBandInputs) -> Content

    static func == (left: Self, right: Self) -> Bool {
        left.inputs == right.inputs
    }

    var body: some View {
        let _ = PerformanceCounters.count(.meetingsTodayBandRuns, scope: counterScope)
        content(inputs)
    }
}

/// The path bar, described again only when its crumbs, meta or controls change.
struct MeetingsHeaderShell<Content: View>: View, Equatable {
    let inputs: MeetingsHeaderInputs
    let counterScope: String
    @ViewBuilder let content: (MeetingsHeaderInputs) -> Content

    static func == (left: Self, right: Self) -> Bool {
        left.inputs == right.inputs
    }

    var body: some View {
        let _ = PerformanceCounters.count(.meetingsHeaderRuns, scope: counterScope)
        content(inputs)
    }
}

// MARK: - 3. COUNTERS

extension PerformanceCounters.Name {
    /// The Today band shell described its band again.
    static let meetingsTodayBandRuns = PerformanceCounters.Name(rawValue: "meetingsTodayBandRuns")
    /// The path bar shell described its bar again.
    static let meetingsHeaderRuns = PerformanceCounters.Name(rawValue: "meetingsHeaderRuns")
    /// The Today overview was computed rather than read from its memory.
    static let meetingsTodayOverviewsMade = PerformanceCounters.Name(rawValue: "meetingsTodayOverviewsMade")
}
