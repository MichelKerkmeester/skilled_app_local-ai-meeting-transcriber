// ───────────────────────────────────────────────────────────────
// MODULE: Insights Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

/// The visible words of the Insights ranking page and its exported activity card,
/// grouped by the part that draws them.
enum InsightsCopy {
    /// The Who you meet with card, its ranking page and the person, folder and template detail.
    enum Ranking {
        static let open = "Open"
        static let openWholeRankingHelp = "Open the whole ranking"
        static let openWhoYouMeetWithLabel = "Open Who you meet with"
        static let timeCountsHelp = "Time counts the meetings that list a person or carry their voice"
        static let noPeople = "No people in these meetings yet."
        static let openPeople = "Open People"
        static let couldNotRead = "Couldn't read who you met with."
        static let tryAgain = "Try again"
        static let readingWhoYouMetWith = "Reading who you met with"
        static let whoYouMeetWith = "Who you meet with"
        static let insights = "Insights"
        static let rankedBy = "Ranked by"
        static let couldNotLoad = "Couldn't load the ranking"
        static let meetingsStayOnThisMac = "Your meetings are still on this Mac."
        static let noMeetingsInPeriod = "No meetings in this period."
        static let chooseLongerPeriod = "Choose a longer period or open People."
        static let ranking = "Ranking"
        static let openInPeople = "Open in People"
        static let openFolder = "Open folder"
        static let openTemplate = "Open template"
        static let together = "Together"
        static let talkTime = "Talk time"
        static let tasksClosed = "Tasks closed"
        static let hoursPerMonth = "Hours per month"
        static let hoursPerWeek = "Hours per week"
        static let weekStartingMonday = "Week starting Monday"
        static let lastMeetings = "Last meetings"
        static let unfiled = "Unfiled"

        static func meterLabel(_ name: String) -> String { "\(name) meter" }
    }

    /// The exported activity summary image.
    enum Share {
        static let wordsDictated = "Words dictated"
        static let wordsTranscribed = "Words transcribed"
        static let meetings = "Meetings"
        static let dictationPace = "Dictation pace"
        static let noMeetingsYet = "No meetings yet"
        static let inMeetings = "In meetings"
        static let wordsPerMinute = "Words per minute"
        static let currentStreak = "Current streak"
        static let allTimeBest = "All-time best"
        static let templateRangeLabel = "YOUR RANGE"
        static let dictationsByApp = "Dictations by app"
        static let noDictationsInPeriod = "No dictations in this period"
        static let meetingsByType = "Meetings by type"
        static let noCompletedMeetings = "No completed meetings"
        static let activitySummary = "Activity summary"
        static let dictationStreaks = "Dictation streaks"
        static let privateByDesign = "Private by design. Made on this Mac."

        static func dictationSessionCaption(_ count: Int) -> String {
            count == 1 ? "1 session" : "\(count.formatted()) sessions"
        }

        static func sessions(_ count: Int) -> String { "\(count.formatted()) sessions" }

        static func meetingsCount(_ count: Int) -> String { "\(count.formatted()) meetings" }

        static func meetingTypeName(_ index: Int) -> String { "Type \(index + 1)" }
    }
}
