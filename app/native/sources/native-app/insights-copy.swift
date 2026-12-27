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

    /// The period choices of the page bar and the action panel.
    enum Period {
        static let sevenDays = "7 days"
        static let thirtyDays = "30 days"
        static let ninetyDays = "90 days"
        static let twelveMonths = "12 months"
        static let allTime = "All time"
    }

    /// The words of the activity chart, its metric switch, its footer and the first dictation notice.
    enum Chart {
        static let dictated = "Dictated"
        static let meetings = InsightsCopy.Share.meetings
        static let day = "day"
        static let week = "week"
        static let month = "month"
        static let word = "word"
        static let words = "words"
        static let meeting = "meeting"
        static let meetingPlural = "meetings"
        static let dailyActivity = "Daily activity"
        static let activityMetric = "Activity metric"
        static let periodTotals = "Period totals"
        static let clearSelection = "Clear selection"
        static let noActivityYet = "No activity yet"
        static let noDictationWords = "No dictation words in this period yet."
        static let noMeetingsInPeriod = "No meetings in this period yet."
        static let busiestDay = "Busiest day"
        static let busiestWeek = "Busiest week"
        static let busiestMonth = "Busiest month"
        static let firstDictationToday = "First dictation today"
        static let today = "today"

        static func wordsPer(_ period: String) -> String { "Words dictated per \(period)" }

        static func meetingsPer(_ period: String) -> String { "Meetings recorded per \(period)" }

        static func firstDictationOn(_ date: String) -> String { "First dictation on \(date)" }

        static func dayWord(_ date: String) -> String { "on \(date)" }

        static func firstDictationTitle(destination: String) -> String { "Your first dictation is in \(destination)" }

        static func firstDictationMessage(words: Int, dayText: String) -> String {
            "You dictated \(words.formatted()) words \(dayText). Dictate again tomorrow to reach a two\u{2011}day streak."
        }

        static func paceLabel(_ week: String, pace: Int) -> String { "\(week) · \(pace.formatted()) WPM" }

        static func paceValue(_ pace: Int) -> String { "\(pace) WPM" }

        static func chartLabel(_ subtitle: String) -> String { "\(subtitle) chart" }

        static func wordCount(_ words: Int) -> String { words == 1 ? "1 word" : "\(words.formatted()) words" }

        static func activeDaysCaption(active: Int, total: Int) -> String {
            "\(active) of \(max(total, active)) days active"
        }
    }

    /// The words around the overview page: its bar, actions, states, toasts and copied summary.
    enum Page {
        static let overview = "Overview"
        static let timeRange = "Time range"
        static let copySummary = "Copy summary"
        static let saveImage = "Save image"
        static let saveImageHelp = "Save an image of your aggregate figures"
        static let searchCardsPlaceholder = "Search cards…"
        static let searchCardsLabel = "Search cards"
        static let cardsHelp = "Show, hide and arrange cards"
        static let refreshInsights = "Refresh insights"
        static let copyImage = "Copy image"
        static let askAboutActivity = "Ask about activity"
        static let openDictations = "Open Dictations"
        static let period = "Period"
        static let searchActionsPlaceholder = "Search insights actions…"
        static let searchActionsLabel = "Search insights actions"
        static let allStatsStayHere = "All stats stay on this Mac."
        static let updatingFigures = "Updating figures"
        static let refreshingInsights = "Refreshing local insights"
        static let couldNotRefresh = "Couldn't refresh"
        static let showingPreviousResults = "Showing the previous results."
        static let noActivityDetail = "Dictate or record a meeting to see activity here."
        static let showAllTime = "Show all time"
        static let allCardsHidden = "All cards are hidden"
        static let noCardsToShow = "No cards to show in this period"
        static let useCardsDetail = "Use Cards to choose which cards appear."
        static let couldNotLoadActivity = "Couldn't load your activity"
        static let activityStillOnThisMac = "Your meetings and dictations are still on this Mac."
        static let loadingYourActivity = "Loading your activity"
        static let shareUnavailable = "No activity in this period to share. Choose a longer period."
        static let unfold = "Unfold"
        static let fold = "Fold"
        static let showTheChart = "Show the chart"
        static let hideTheChart = "Hide the chart"
        static let copiedSummary = "Copied summary"
        static let copiedImage = "Copied image"
        static let imageNotCopied = "The image couldn't be copied"
        static let savedImage = "Saved image"
        static let imageNotSaved = "The image couldn't be saved"

        static func copySummaryHelp(_ shortcut: String) -> String {
            "Copy your aggregate figures as text (\(shortcut))"
        }

        static func activityFileName(app: String, label: String) -> String {
            "\(app) activity – \(label).png"
        }

        static func customType(_ number: Int) -> String { "Custom type \(number)" }

        static func summaryRange(_ rangeLabel: String) -> String { "Insights for \(rangeLabel)" }

        static func summaryWordsDictated(_ words: String, _ detail: String) -> String {
            "Words dictated: \(words) (\(detail))"
        }

        static func summaryWordsTranscribed(_ words: String, _ detail: String) -> String {
            "Words transcribed: \(words) (\(detail))"
        }

        static func summaryMeetings(_ meetings: String, _ detail: String) -> String {
            "Meetings: \(meetings) (\(detail))"
        }

        static func summaryDictationPace(_ pace: Int) -> String {
            "Dictation pace: \(pace) words per minute"
        }

        static func summaryCurrentStreak(_ days: String) -> String { "Current streak: \(days)" }

        static func summaryAllTimeBest(_ days: String) -> String { "All-time best: \(days)" }

        static let summaryDictationsByApp = "Dictations by app: "

        static let summaryMeetingsByType = "Meetings by type: "

        static func summaryAllTime(words: String, transcribed: String, meetings: String, pace: Int) -> String {
            "All time: \(words) words dictated, \(transcribed) words transcribed, \(meetings) meetings, \(pace) WPM dictation pace"
        }
    }

    /// The words of the period totals, the lifetime strip and the notices about activity in a period.
    enum Totals {
        static let meetingWords = "Meeting words"
        static let transcribed = "Transcribed"
        static let wordsDictatedLower = "words dictated"
        static let wordsTranscribedLower = "words transcribed"
        static let dictationPaceLower = "dictation pace"
        static let allTimeTotals = "All time totals"

        static func dictationCaption(_ count: Int) -> String {
            count == 1 ? "1 dictation" : "\(count.formatted()) dictations"
        }

        static func quietPeriodTitle(_ rangeLabel: String) -> String {
            "No activity in these \(rangeLabel)"
        }

        static func quietPeriodMessage(meetings: Int, dictatedWords: Int) -> String {
            "You have \(meetings.formatted()) \(meetings == 1 ? InsightsCopy.Chart.meeting : InsightsCopy.Chart.meetingPlural) and \(dictatedWords.formatted()) dictated words in All time."
        }
    }

    /// The words of the breakdown cards, their rows, the words card and the typing card.
    enum Breakdown {
        static let otherApps = "Other apps"
        static let otherTypes = "Other types"
        static let otherModels = "Other models"
        static let showAllTypes = "Show all types"
        static let showFewer = "Show fewer"
        static let showFewerRows = "Show fewer rows"
        static let showEveryRow = "Show every row"
        static let endpointNotRecorded = "Endpoint not recorded"
        static let wordsWrittenForYou = "Words written for you"
        static let suggestionsAccepted = "Suggestions accepted"
        static let ofSuggestionsShown = "Of suggestions shown"
        static let dictationsByModel = "Dictations by model"
        static let noDictationsYet = "No dictations yet"
        static let dictateOnceForApps = "Dictate once to see your apps here."
        static let noCompletedMeetingsDetail = "Finish a transcript to see meeting types and common words here."
        static let mostUsedWords = "Most-used words"
        static let dictations = "Dictations"
        static let noWordsInPeriod = "No words to show for this period yet."
        static let typingSuggestions = "Typing suggestions"

        static func onDeviceRoute(_ backend: String) -> String { "On-device · \(backend)" }

        static func unrecordedModelNote(_ sessions: Int) -> String {
            let noun = sessions == 1 ? "session" : "sessions"
            return "Model not recorded for \(sessions.formatted()) earlier or synced \(noun). New dictations on this Mac will appear here by model."
        }

        static func takenLastDays(_ days: Int) -> String { "Taken, last \(days) days" }

        static func firstDictationRow(_ words: Int) -> String {
            "1 session · \(words.formatted()) words"
        }

        static func meetingsCountPhrase(_ count: Int) -> String {
            count == 1 ? "1 meeting" : "\(count.formatted()) meetings"
        }

        static func wordCountLabel(word: String, count: Int) -> String {
            "\(word), used \(count.formatted()) times"
        }

        static func rankedMeterLabel(_ name: String, _ percentage: String) -> String {
            "\(name) meter, \(percentage)"
        }

        static func rankedRowHint(sessions: Int, percentage: String) -> String {
            "\(sessions) \(sessions == 1 ? "session" : "sessions"), \(percentage)"
        }
    }

    /// The words of the Curiosities card.
    enum Curiosities {
        static let title = "Curiosities"
        static let expanded = "Expanded"
        static let collapsed = "Collapsed"
        static let metricTitle = "English words before a language switch"
        static let loading = "Loading curiosity…"
        static let noEligibleSwitches = "No eligible language switches recorded yet."
        static let loadFailed = "Couldn't load this curiosity. Try again."
        static let footerNote = "Just for fun: the median English stretch in Bodhan Flex Mixed dictations during this period. Estimated on this Mac from the original transcript; Romanized switches may be missed."
    }

    /// The words of the cards menu, the cards panel, the card controls and their VoiceOver lines.
    enum CardEditing {
        static let cards = "Cards"
        static let noFiguresInThisPeriod = "No figures in this period"
        static let undo = "Undo"
        static let redo = "Redo"
        static let history = "History"
        static let reset = "Reset"
        static let resetLayout = "Reset layout"
        static let close = "Close"
        static let noCardsFound = "No cards found"
        static let switchOn = "On"
        static let switchOff = "Off"
        static let groupActivity = "Activity"
        static let groupBreakdowns = "Breakdowns"
        static let groupPeople = "People"
        static let groupMore = "More"

        static func countLabel(shown: Int, total: Int) -> String { "\(shown) of \(total)" }

        /// The one line under a card name in the panel. It names what the card draws, so the
        /// switch needs no second reading of the page.
        static func panelSubtitle(_ card: InsightsCard) -> String {
            switch card {
            case .periodTotals: return "Words, meetings and pace for this period"
            case .dailyActivity: return "Dictated and meeting activity, day by day"
            case .ranking: return "Meetings with each person"
            case .wordScale: return "Words dictated per day in colour bands"
            case .streak: return "Current streak and all-time best"
            case .apps: return "Sessions and words in each app"
            case .meetingTypes: return "Meetings by type with counts"
            case .models: return "Sessions and words by model"
            case .typingSuggestions: return "Accepted typing suggestions and their rate"
            case .achievements: return "Badges for meetings, hours, words and more"
            case .words: return "Words you dictate most often"
            case .allTimeTotals: return "Words, meetings and pace since you started"
            case .curiosities: return "A small finding from this period"
            }
        }
        static let moveEarlier = "Move earlier"
        static let moveLater = "Move later"
        static let hide = "Hide"
        static let dragHint = "Drag the grip or heading, or use the arrow keys on the grip, to move this card."

        static func cardLabel(_ title: String) -> String { "\(title) card" }

        static func dragHelp(_ title: String) -> String { "Drag \(title), or open card actions" }

        static func reorderLabel(_ title: String) -> String { "Reorder \(title)" }

        static func hideLabel(_ title: String) -> String { "Hide \(title)" }

        static func hiddenCard(_ title: String) -> String { "Hidden \(title)" }
    }
}
