// ───────────────────────────────────────────────────────────────
// MODULE: Search Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

/// The visible words of the search panel and the search results page, grouped by the part
/// that speaks them.
enum SearchCopy {
    static let open = "Open"
    static let showMeetings = "Show meetings"
    static let copyText = "Copy text"
    static let showMoreMeetings = "Show more meetings"
    static let backToResults = "Back to results"
    static let backToPeople = "Back to people"
    static let copied = "Copied"
    static let copy = "Copy"
    static let clearSearch = "Clear search"
    static let clearFilters = "Clear filters"
    static let tryAgain = "Try again"
    static let dateRange = "Date range"
    static let filterByApp = "Filter by app…"

    enum Kind {
        static let dictations = "Dictations"
        static let meetings = "Meetings"
        static let commands = "Commands"
        static let chats = "Chats"
    }

    enum Scope {
        static let all = "All"
        static let people = "People"
        static let everything = "everything"
        static let preSearchAll = "Search everything, or start with"
        static let placeholderAll = "Search meetings and dictations…"

        static func preSearch(_ name: String) -> String { "Search \(name), or start with" }
        static func placeholder(_ name: String) -> String { "Search \(name)…" }
    }

    enum Sort {
        static let date = "Date"
        static let matches = "Matches"
        static let sortBy = "Sort by"

        static func buttonTitle(_ sort: String) -> String { "By " + sort.lowercased() }
    }

    enum Period {
        static let anyTime = "Any time"
        static let today = "Today"
        static let past7Days = "Past 7 days"
        static let past30Days = "Past 30 days"
    }

    enum Row {
        static let today = "Today"
        static let unfiled = "Unfiled"
        static let noMatches = "No matches"

        static func dictatedIn(_ app: String) -> String { "Dictated in " + app }
        static func noMatchesFor(_ query: String) -> String { "No matches for “\(query)”" }
        static func meetingCount(_ count: Int) -> String { count == 1 ? "1 meeting" : "\(count) meetings" }
    }

    enum Foot {
        static let typeToSearch = "Type to search"
        static let searching = "Searching…"
        static let opening = "Opening…"
        static let loadingMore = "Loading more…"
        static let topResults = "Top 100 results · narrow your search for more"

        static func meetingsMore(_ count: Int) -> String { "\(count) meetings · more available" }
        static func people(_ count: Int) -> String { count == 1 ? "1 person" : "\(count) people" }
        static func results(_ count: Int) -> String { count == 1 ? "1 result" : "\(count) results" }
    }

    enum Empty {
        static let lastSearches = "Last searches"
        static let lastOpened = "Last opened"
        static let unavailableTitle = "Nothing found"
        static let unavailableMessage = "No matches in what could be searched"
        static let noMatchDetail = "Try other words."
        static let noMatchFilteredDetail = "Clear the filters to search everything."
        static let errorDetail = "Your library is unchanged."
        static let noPeopleTitle = "No people found"
        static let noPeopleDetail = "People appear here once a meeting lists them."
    }

    /// What VoiceOver hears after typing: how many rows stand, then the chosen one.
    static func spokenResults(_ count: Int, chosen: String?) -> String {
        let found = count == 0 ? "No results" : "\(count) \(count == 1 ? "result" : "results")"
        return chosen.map { "\(found), \($0)" } ?? found
    }

    enum Errors {
        static let peopleLoad = "People couldn’t load."
        static let searchLoad = "Search couldn’t load."
        static let itemUnavailable = "This item is no longer available."
        static let previewRetry = "Preview couldn’t refresh. Retrying…"
        static let temporarilyUnavailable = "This item is temporarily unavailable."
        static let couldNotOpen = "This item couldn’t be opened."

        static func unavailableKinds(_ names: String) -> String { "Some results unavailable: " + names }
    }

    enum Action {
        static let scopeTitle = "Search in"
        static let filtersTitle = "Search filters"
        static let removeFromRecent = "Remove from recent"
        static let clearLastSearches = "Clear last searches"
        static let clearLastOpened = "Clear last opened"

        static var periodTitle: String { SearchCopy.dateRange }
        static var appFilterTitle: String { SearchCopy.filterByApp }
    }

    enum Panel {
        static let filterByAppLabel = "Filter by app name or bundle ID"
        static let searchScope = "Search scope"
        static let searchForTheseWords = "Search for these words"
        static let actions = "Actions"
    }

    enum Results {
        static let clear = "Clear"
        static let dictationsLower = "dictations"
        static let meetingsLower = "meetings"
        static let copyCUATrace = "Copy CUA trace"
        static let bullet = "\u{2022}"

        static func noMatching(_ name: String) -> String { "No matching \(name)" }
        static func noResultsFor(_ query: String) -> String { "No results for \"\(query)\"" }

        static func duration(seconds: Double) -> String {
            let rounded = Int(seconds.rounded())
            if rounded < 60 { return "\(rounded)s" }
            let m = rounded / 60
            let s = rounded % 60
            if m < 60 { return s > 0 ? "\(m)m \(s)s" : "\(m)m" }
            let h = m / 60
            let rm = m % 60
            return rm > 0 ? "\(h)h \(rm)m" : "\(h)h"
        }
    }
}
