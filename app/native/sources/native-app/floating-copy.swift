// ───────────────────────────────────────────────────────────────
// MODULE: Floating Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

/// The words the floating surfaces say, grouped by the surface that speaks them.
enum FloatingCopy {
    /// Words that more than one floating surface says with one meaning.
    enum Shared {
        static let computerUse = "Computer use"
        static let quill = "Quill"
        static let done = "Done"
        static let dismiss = "Dismiss"
        static let paused = "Paused"
        static let meeting = "Meeting"
        static let listeningStatus = "Listening…"
        static let workingStatus = "Working…"
        static let collapseInstruction = "Collapse instruction"
        static let expandInstruction = "Expand instruction"
        static let pauseMeeting = "Pause meeting"
        static let resumeMeeting = "Resume meeting"
        static let stopMeetingRecording = "Stop meeting recording"
        static let stopAndSaveMeeting = "Stop and save meeting"
        static let cancelDictation = "Cancel dictation"
        static let finishDictation = "Finish dictation"
    }

    /// The words of the floating dictation indicator.
    enum Indicator {
        static let cursorOwnershipLostTitle = "Cursor updates stopped · Still recording"
        static let transcriptionFailedTitle = "Live transcription stopped · Still recording"
        static let cursorOwnershipLostCompact = "Cursor stopped"
        static let transcriptionFailedCompact = "Live text stopped"
        static let cursorOwnershipLostDetail = "Cursor updates stopped. Still recording. The final dictation will be saved in history."
        static let transcriptionFailedDetail = "Live transcription stopped. Still recording. Audio and the available transcript will be saved for recovery when you stop."
        static let meetingPausedStatus = "Meeting paused"
        static let meetingRecordingStatus = "Meeting recording"
        static let transcribingTitle = "Transcribing"
        static let stopComputerUseHelp = "Stop computer use"
        static let connectingTitle = "Connecting"
        static let computerUseFallbackTitle = "Starting CUA"
        static let transcriberTitle = "Transcriber"
        static let preparingDictationTitle = "Preparing dictation"
        static let preparingTitle = "Preparing"
        static let dictatingTitle = "Dictating"
        static let listeningTitle = "Listening"

        static func meetingStartingTooltip(_ message: String) -> String {
            "The meeting is starting. \(message)"
        }
        static let microphoneStartupTooltip = "Microphone startup is still pending. Click or press Escape to cancel."
    }

    /// The words of the notch surface and its instruction preview.
    enum Notch {
        static let needsInput = "Needs input"
        static let failed = "Failed"
        static let working = "Working"
        static let notice = "Notice"
        static let ready = "Ready"
        static let stillRecording = "Still recording"
        static let quillResponse = "Response"
        static let finishInstructionRecording = "Finish instruction recording"
        static let dismissResult = "Dismiss result"
        static let cancelActivity = "Cancel activity"
        static let cancelEsc = "Cancel · Esc"

        /// The words of the notch instruction preview.
        enum Preview {
            static let title = "Expanded instruction panel"
            static let mode = "Mode"
            static let listening = "Listening"
            static let processing = "Processing"
            static let caption = "The panel stays centered beneath the visible bar. Collapsing it keeps the instruction."
            static let sampleQuillInstruction = "Make this shorter and more conversational."
            static let sampleComputerUseInstruction = "Find a time for the design review tomorrow."
            static let replaceSelectedText = "Replace selected text?"
            static let createEvent = "Create this event?"
            static let reviewOpened = "Preview review opened"
            static let cancelled = "Preview cancelled"
        }
    }

    /// The words of the recording island in the notch.
    enum Island {
        /// The second label line, which names the meeting while the title shows a short notice. The
        /// title already says Meeting or Paused by itself, and the floating capsule is only as tall
        /// as one line with air around it, so neither draws a second one.
        static func status(_ meetingStatus: String?, title: String, floating: Bool) -> String? {
            guard !floating, let meetingStatus else { return nil }
            return meetingStatus == title ? nil : meetingStatus
        }

        /// The recorded time in words, such as "4 minutes, 12 seconds".
        static func spokenTime(_ seconds: TimeInterval) -> String {
            Duration.seconds(max(0, seconds.rounded(.down)))
                .formatted(.units(allowed: [.hours, .minutes, .seconds], width: .wide))
        }
    }

    /// The words of the meeting now overlay compositions.
    enum Overlay {
        static let headingStartingSoon = "Starting soon"
        static let headingMeetingNow = "Meeting now"
        static let hintReturnToJoin = "Return to join · Esc to dismiss"
        static let hintEscToDismiss = "Esc to dismiss"
        static let capture = "Capture"
        static let moreMeetingActions = "More meeting actions"
        static let snoozeOneMinute = "Snooze 1 min"
        static let nowPlaying = "Now playing"
        static let upNext = MomentStatus.captionUpNext
        static let snoozeForOneMinute = "Snooze for 1 minute"
        static let shellLastLogin = "Last login: this session on transcriber-tty1"
        static let shellNextCommand = "$ transcriber next"
        static let shellLoadingCalendar = "  loading calendar … ok"
        static let shellWhen = "when"
        static let shellWith = "with"
        static let shellOn = "on"
        static let shellConnecting = "connecting"
        static let shellHintPrefix = "# "
        static let editorialNextMeeting = "The next meeting"
        static let horizonUpNext = "◆  up next  ◆"
        static let now = "now"
        static let untilStart = "until start"
        static let sinceStart = "since start"
        static let breathBegin = "begin"
        static let breathUnderway = "underway"
        static let breathArrive = "arrive"
        static let breathIn = "breathe in"
        static let breathOut = "breathe out"
        static let missionControl = "TRANSCRIBER CONTROL"
        static let readoutWindow = "WINDOW"
        static let tMinus = "T-MINUS"
        static let tPlus = "T-PLUS"
        static let editorialTime = "Time"
        static let editorialGuests = "Guests"
        static let editorialCalendar = "Calendar"
        static let readoutCrew = "CREW"
        static let readoutChannel = "CHANNEL"
        static let posterWhen = "When"
        static let posterWho = "Who"
        static let posterWhere = "Where"
        static let expectedAt = "You are expected at"
        static let ornament = "◆"
        static let nextObservation = "Next observation"
        static let clockMinusPrefix = "-"
        static let liveBadge = "LIVE"

        static func otherMeetings(_ count: Int) -> String {
            count == 1 ? "1 other meeting now" : "\(count) other meetings now"
        }

        /// The alignment names the grid editor offers.
        enum Grid {
            static let topLeft = "Top left"
            static let top = "Top"
            static let topRight = "Top right"
            static let left = "Left"
            static let centre = "Centre"
            static let right = "Right"
            static let bottomLeft = "Bottom left"
            static let bottom = "Bottom"
            static let bottomRight = "Bottom right"
        }

        /// The names of the parts of a free-form card.
        enum Parts {
            static let countdown = "Countdown"
            static let title = "Title"
            static let timeAndDetails = "Time and details"
            static let buttons = "Buttons"
            static let stillOn = "Still-on line"
            static let keyboardHints = "Keyboard hints"
        }

        /// The spelled-out countdown in the editorial and invitation compositions.
        enum Spelled {
            static let startingNow = "Starting now"
            static let beganMomentsAgo = "Began moments ago"
            static let later = "Later"
            static let minute = "minute"
            static let second = "second"
            static let pluralSuffix = "s"

            private static let ones = [
                "zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine",
                "ten", "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen",
                "seventeen", "eighteen", "nineteen",
            ]
            private static let tens = [
                "", "", "twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty", "ninety",
            ]

            static func text(for moment: OverlayMoment) -> String {
                switch moment.phase {
                case .go:
                    return startingNow
                case .late:
                    let minutes = Int(-moment.remaining / 60)
                    return minutes < 1 ? beganMomentsAgo : began(phrase(minutes, minute))
                case .final:
                    return inTime(phrase(max(1, Int(moment.remaining.rounded(.up))), second))
                case .calm, .approach:
                    if moment.remaining < 3600 {
                        return inTime(phrase(max(1, Int((moment.remaining / 60).rounded(.up))), minute))
                    }
                    return later
                }
            }

            static func word(_ value: Int) -> String {
                if value >= 0, value < 20 { return ones[value] }
                if value < 100 {
                    let ten = value / 10
                    let one = value % 10
                    return one == 0 ? tens[ten] : "\(tens[ten])-\(ones[one])"
                }
                return "\(value)"
            }

            static func phrase(_ value: Int, _ unit: String) -> String {
                "\(word(value)) \(unit)\(value == 1 ? "" : pluralSuffix)"
            }

            private static func began(_ amount: String) -> String { "Began \(amount) ago" }
            static func inTime(_ amount: String) -> String { "In \(amount)" }
        }

        /// The short status words of the compositions.
        enum MomentStatus {
            static let captionStarting = "Starting"
            static let captionUnderway = "Underway"
            static let captionUpNext = "Up next"
            static let posterHappeningNow = "Happening now"
            static let scrollNow = "Now"

            static func posterStarted(_ clock: String) -> String { "Started \(clock) ago" }
            static func posterNext(_ clock: String) -> String { "Next up · in \(clock)" }
            static func scrollBegun(_ clock: String) -> String { "Begun \(clock) ago" }
            static func scrollIn(_ clock: String) -> String { "in \(clock)" }
        }

        /// The mission control telemetry labels.
        enum Mission {
            static let standby = "STANDBY"
            static let goForLaunch = "GO FOR LAUNCH"
            static let ignitionSequence = "IGNITION SEQUENCE"
            static let finalCount = "FINAL COUNT"
            static let liftoff = "LIFTOFF"
            static let inFlight = "IN FLIGHT"
        }
    }
}
