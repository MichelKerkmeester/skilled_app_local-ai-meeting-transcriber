// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Capture Mode Switch
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The one control that picks how a meeting listens, Live meeting or In person, with the copy
// rules and metrics of its segments. Its `icon` style is the compact icon segment pair used on
// Today cards and headers. Its `named` style names both modes in the Meeting now overlay so the
// recording source is never left to an icon alone.
import TranscriberCore
import SwiftUI

extension MeetingCaptureMode {
    /// The other mode: the control only ever has two.
    var toggled: MeetingCaptureMode { self == .call ? .inPerson : .call }
}

enum MeetingCaptureModeControl {
    /// Switches the mode of the focused Today card or the live meeting. Free in every menu and
    /// unused by the list and the meeting page; Option-Command-L stays the column toggle.
    static let shortcut = TranscriberShortcut("l", .command)

    /// Segment order, left to right: the call first, as the default for a linked event.
    static let order: [MeetingCaptureMode] = [.call, .inPerson]

    /// People with sound waves for the call the tap records; the same people without waves for
    /// a room the mic alone records.
    static func symbol(for mode: MeetingCaptureMode) -> String {
        switch mode {
        case .call: return "person.2.wave.2"
        case .inPerson: return "person.2"
        }
    }

    /// The Command K title that moves to the other mode.
    static func switchTitle(from current: MeetingCaptureMode) -> String {
        "Switch to \(current.toggled.label)"
    }

    /// "Live meeting: call audio plus your mic, speakers split." for one segment's tooltip.
    static func help(for mode: MeetingCaptureMode) -> String {
        let detail = mode.detail
        guard let first = detail.first else { return mode.label }
        return "\(mode.label): \(first.lowercased())\(detail.dropFirst())"
    }

    /// The tooltip of the whole control: the mode in force and the key that switches it.
    static func controlHelp(current: MeetingCaptureMode, notice: String? = nil) -> String {
        let line = "\(help(for: current)) \(switchTitle(from: current)) with Command-L."
        guard let notice else { return line }
        return "\(notice). \(line)"
    }

    /// What an upcoming event records in, read from the observable choices: the event's own
    /// choice, else the configured default against its meeting link. Matches the controller's
    /// resolution, so the card shows what Join & transcribe will start.
    static func eventMode(
        choices: [String: MeetingCaptureMode],
        eventID: String,
        hasMeetingLink: Bool,
        fallback: MeetingCaptureModeDefault
    ) -> MeetingCaptureMode {
        choices[eventID] ?? fallback.resolve(hasMeetingLink: hasMeetingLink)
    }

    /// The key a choice for this event is kept under: the one the controller resolves when the
    /// recording starts, so the choice is consumed by that recording. Every meeting of a series on
    /// the Mac has the same event id, and each its own key.
    static func choiceKey(for event: UnifiedCalendarEvent) -> String { CalendarAnswers.key(event) }

    /// "Live meeting", "Live meeting, then In person" or "In person, 3 switches": the stored mode
    /// of a meeting for its header line, nil for a meeting recorded before modes existed.
    static func summary(mode: MeetingCaptureMode?, segments: [MeetingCaptureModeSegment]) -> String? {
        let stretches = segments.filter { $0.end > $0.start }
        guard stretches.count > 1, let first = stretches.first else { return mode?.label }
        if stretches.count == 2 { return "\(first.mode.label), then \(stretches[1].mode.label)" }
        return "\(first.mode.label), \(stretches.count - 1) switches"
    }

    /// "Live meeting 0:00 to 12:00, In person 12:00 to 40:00": every stretch for the tooltip.
    static func segmentsHelp(_ segments: [MeetingCaptureModeSegment]) -> String? {
        let stretches = segments.filter { $0.end > $0.start }
        guard stretches.count > 1 else { return nil }
        return stretches.map { "\($0.mode.label) \(clock($0.start)) to \(clock($0.end))" }.joined(separator: ", ")
    }

    /// The copy of the capture mode panel: the pending message, the refusal and the Try again
    /// action, and the recording source line each confirmed mode names.
    static let liveMeetingLabel = "Live meeting"
    static let inPersonLabel = "In person"
    static let liveMeetingExplanation = "Records call audio and your microphone."
    static let inPersonExplanation = "Records your microphone only."
    static let microphoneOnlyExplanation = "Microphone only."
    static let noLinkLabel = "No meeting link"
    /// The visible label of a named capture segment.
    static func segmentTitle(for mode: MeetingCaptureMode) -> String {
        mode == .call ? liveMeetingLabel : inPersonLabel
    }

    /// What the selected mode records, written under the named switch in the overlay.
    static func sourceExplanation(for mode: MeetingCaptureMode) -> String {
        mode == .call ? liveMeetingExplanation : inPersonExplanation
    }

    /// The explanation for an event that may have no link; without one it records the microphone only.
    static func sourceExplanation(for mode: MeetingCaptureMode?, hasMeetingLink: Bool) -> String {
        guard hasMeetingLink, let mode else { return microphoneOnlyExplanation }
        return sourceExplanation(for: mode)
    }

    static let pendingMessage = "Waiting for call audio."
    static let refusalMessage = "Call audio is off."
    static let retryTitle = "Try again"
    static let refusalHelp = "Announce a refusal once. Keep focus on the selector and make Try again the next Tab stop."

    /// The source line under the confirmed mode: Live meeting records call audio plus the mic,
    /// In person records the microphone only.
    static func sourceDetail(for mode: MeetingCaptureMode) -> String {
        mode == .call ? "Microphone and call audio" : "Microphone only"
    }

    static func clock(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds.rounded(.down)))
        let hours = total / 3_600
        let minutes = (total % 3_600) / 60
        let rest = total % 60
        return hours > 0
            ? String(format: "%d:%02d:%02d", hours, minutes, rest)
            : String(format: "%d:%02d", minutes, rest)
    }
}

/// Component metrics of the capture mode switch, in plain points.
enum MeetingCaptureModeSwitchMetrics {
    /// The glyph room of an icon button. The mini form is narrower, so a narrow card keeps room
    /// for its start time.
    // token-exempt(stepValue): these are widths of the box around a glyph and no glyph size
    static let miniGlyphWidth: CGFloat = 14
    static let compactGlyphWidth: CGFloat = 18
}

struct MeetingCaptureModeSwitch: View {
    /// How the two modes are drawn. `icon` keeps the compact glyph pair. `named` writes the
    /// mode labels beside the glyphs.
    enum Style: Equatable {
        case icon
        case named
    }

    enum Size {
        /// The narrow pair, for the time line of a narrow Today card.
        case mini
        /// The wider pair, for a card with room and for a dense header or panel.
        case compact
    }

    let mode: MeetingCaptureMode
    var size: Size = .compact
    var style: Style = .icon
    /// The modes the control offers. A no-link event offers In person alone, never a silent
    /// flip of a hidden Live meeting segment.
    var modes: [MeetingCaptureMode] = MeetingCaptureModeControl.order
    var notice: String? = nil
    let onSelect: (MeetingCaptureMode) -> Void

    var body: some View {
        TranscriberSegmentedControl(
            options: modes,
            selection: Binding(get: { mode }, set: onSelect),
            accessibilityLabel: "Capture mode",
            size: style == .named ? .regular : .compact,
            title: { style == .named ? MeetingCaptureModeControl.segmentTitle(for: $0) : "" },
            symbol: { MeetingCaptureModeControl.symbol(for: $0) },
            accessibilityTitle: { MeetingCaptureModeControl.segmentTitle(for: $0) },
            help: { MeetingCaptureModeControl.help(for: $0) },
            glyphWidth: size == .mini ? MeetingCaptureModeSwitchMetrics.miniGlyphWidth
                : MeetingCaptureModeSwitchMetrics.compactGlyphWidth,
            arrowsChoose: false
        )
        .transcriberHelp(MeetingCaptureModeControl.controlHelp(current: mode, notice: notice))
        .accessibilityValue(mode.label)
    }
}
