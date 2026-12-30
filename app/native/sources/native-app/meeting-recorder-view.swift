// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Recorder View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The floating recorder of a meeting: one line with the time, the sound, Pause and Stop, and a card
// with the title, Open, Mark and Note while the pointer is on it. A hidden recorder is a small dot in
// the same place, and the pointer on it opens the same card. It stays at actual size under the
// main window zoom: lengths here are plain points and theme sizes come from `TranscriberTheme.fixed`.
// The view only draws. The controller owns the window, and every button calls what the menu bar calls.
import AppKit
import Observation
import SwiftUI
import TranscriberCore

// MARK: - 1. WORDS AND CONTROLS


/// The controls of the recorder, in the order the Tab key walks them.
enum MeetingRecorderControl: CaseIterable, Equatable {
    /// `hide` hides a shown window and keeps a hidden one shown, at the same place.
    case open, hide, transcript, mark, note, pause, stop
}

/// What the recorder's window shows.
enum MeetingRecorderForm: Equatable {
    case dot, line, card
}

/// The keys the recorder answers while it holds the keyboard.
enum MeetingRecorderKey: Equatable {
    case tab, backTab, activate, escape
}

// MARK: - 2. LAYOUT

/// Where each part of the line and the card stands, from the top left of the recorder. The view draws
/// these sizes and the pointer reads them, so what is drawn is what takes a click.
enum MeetingRecorderLayout {
    static let width: CGFloat = 416
    /// The free room a narrow screen keeps beside the recorder.
    static let screenMargin: CGFloat = TranscriberStep.space8
    static let controlHeight = TranscriberControlSize.regular.height
    static let lineInset: CGFloat = TranscriberStep.space10
    static let lineHeight = controlHeight + 2 * lineInset
    /// The card padding and the hairline edge inside it.
    static let padding = TranscriberTheme.fixed.spacing16 + 1
    static let gap = TranscriberTheme.fixed.spacing8
    static let partGap = TranscriberTheme.fixed.spacing12
    static let headingHeight: CGFloat = 38
    /// The step from the title to the state line under it.
    static let headingGap: CGFloat = TranscriberStep.space5
    static let waveHeight: CGFloat = 24
    static let dotSide: CGFloat = 8
    static let timeWidth: CGFloat = 40
    static let pauseWidth: CGFloat = 76
    static let stopWidth: CGFloat = 52
    static let openWidth: CGFloat = 72
    static let markWidth: CGFloat = 66
    static let noteWidth: CGFloat = 64
    /// Mark has no edge, so its glyph stands on the card's left line and its padding hangs over it.
    static let markHang = gap
    static let cardHeight = 2 * padding + headingHeight + partGap + waveHeight + partGap + controlHeight
    static let noteRowHeight = gap + controlHeight
    /// The plate of the hidden recorder, and the area that takes the pointer.
    static let dotPlate = controlHeight
    static let iconWidth = controlHeight
    /// As wide as its words in the compact button type, with that size's side room. The native
    /// face follows the window zoom and the recorder does not, so the factor comes off again.
    static var transcriptWidth: CGFloat {
        let words = (LiveTranscriptCopy.Recorder.showTranscript as NSString)
            .size(withAttributes: [.font: TranscriberTheme.nativeCaptionMedium]).width
        return ceil(words / TranscriberTheme.zoom.factor) + 2 * TranscriberControlSize.compact.sidePadding
    }
    /// How long the card takes to grow between its line and its expanded face.
    static let expandDuration = 0.16

    static func height(expanded: Bool, noteOpen: Bool) -> CGFloat {
        guard expanded else { return lineHeight }
        return cardHeight + (noteOpen ? noteRowHeight : 0)
    }

    /// The frame of a control, with the origin at the top left. A card that opens downward mirrors its
    /// rows, so Pause and Stop stay where they were on the line.
    static func frame(of control: MeetingRecorderControl, width: CGFloat, expanded: Bool, upward: Bool,
                      noteOpen: Bool, pointerOver: Bool = false, offersTranscript: Bool = false) -> CGRect? {
        let height = height(expanded: expanded, noteOpen: noteOpen)
        let inset = expanded ? padding : lineInset
        let actionsY = !expanded ? lineInset : (upward ? height - padding - controlHeight : padding)
        let stopX = width - padding - stopWidth
        let pauseX = stopX - gap - pauseWidth
        switch control {
        case .pause: return CGRect(x: pauseX, y: actionsY, width: pauseWidth, height: controlHeight)
        case .stop: return CGRect(x: stopX, y: actionsY, width: stopWidth, height: controlHeight)
        case .mark:
            guard expanded else { return nil }
            return CGRect(x: padding, y: actionsY, width: markWidth, height: controlHeight)
        case .note:
            guard expanded else { return nil }
            return CGRect(x: padding + markWidth + gap, y: actionsY, width: noteWidth, height: controlHeight)
        case .open:
            guard expanded else { return nil }
            let headingY = upward ? inset : height - padding - headingHeight
            return CGRect(x: width - padding - openWidth, y: headingY + (headingHeight - controlHeight) / 2,
                          width: openWidth, height: controlHeight)
        case .hide:
            guard expanded else {
                guard pointerOver else { return nil }
                return CGRect(x: pauseX - gap - iconWidth, y: actionsY, width: iconWidth, height: controlHeight)
            }
            let headingY = upward ? inset : height - padding - headingHeight
            return CGRect(x: width - padding - openWidth - gap - iconWidth,
                          y: headingY + (headingHeight - controlHeight) / 2, width: iconWidth, height: controlHeight)
        case .transcript:
            guard expanded, offersTranscript else { return nil }
            let soundY = upward ? padding + headingHeight + partGap
                : padding + controlHeight + (noteOpen ? noteRowHeight : 0) + partGap
            return CGRect(x: width - padding - transcriptWidth, y: soundY, width: transcriptWidth, height: waveHeight)
        }
    }

    /// The frame of the note field, nil while it is closed.
    static func noteFrame(width: CGFloat, upward: Bool) -> CGRect {
        let height = height(expanded: true, noteOpen: true)
        let y = upward ? height - padding - controlHeight - noteRowHeight : padding + controlHeight + gap
        return CGRect(x: padding, y: y, width: width - 2 * padding, height: controlHeight)
    }
}

// MARK: - 3. PLACEMENT

/// Where the line and the card stand on a screen, in screen coordinates.
@MainActor
enum MeetingRecorderPlacement {
    static let edgeInset: CGFloat = TranscriberStep.space8
    static let notchGap = TranscriberTheme.fixed.spacing16

    static func lineSize(in visibleFrame: NSRect) -> NSSize {
        NSSize(width: min(MeetingRecorderLayout.width, visibleFrame.width - 2 * MeetingRecorderLayout.screenMargin),
               height: MeetingRecorderLayout.lineHeight)
    }

    /// The line for a place. `savedCenter` is where a drag left it, and `topInset` is the height of the
    /// camera housing, 0 on a screen without one.
    static func lineFrame(anchor: IndicatorAnchor, savedCenter: CGPoint?, visibleFrame: NSRect,
                          screenFrame: NSRect, topInset: CGFloat) -> NSRect {
        let size = lineSize(in: visibleFrame)
        let origin: CGPoint
        if anchor == .notch {
            let top = min(visibleFrame.maxY, screenFrame.maxY - topInset) - notchGap
            origin = CGPoint(x: screenFrame.midX - size.width / 2, y: top - size.height)
        } else {
            let center: CGPoint
            if anchor == .custom, let savedCenter {
                center = savedCenter
            } else {
                center = FloatingIndicatorController.anchorCenter(anchor == .custom ? .midTrailing : anchor,
                                                                  in: visibleFrame, size: size)
            }
            origin = CGPoint(x: center.x - size.width / 2, y: center.y - size.height / 2)
        }
        return clamped(NSRect(origin: origin, size: size), in: visibleFrame)
    }

    /// The dot of a hidden recorder stands where the line would: on the same screen and anchor, with
    /// the same top under the camera housing, or on the place a drag left it.
    static func dotFrame(anchor: IndicatorAnchor, savedCenter: CGPoint?, visibleFrame: NSRect,
                         screenFrame: NSRect, topInset: CGFloat) -> NSRect {
        let size = NSSize(width: MeetingRecorderLayout.dotPlate, height: MeetingRecorderLayout.dotPlate)
        let center: CGPoint
        if anchor == .notch {
            let line = lineFrame(anchor: anchor, savedCenter: nil, visibleFrame: visibleFrame,
                                 screenFrame: screenFrame, topInset: topInset)
            center = CGPoint(x: screenFrame.midX, y: line.maxY - size.height / 2)
        } else if anchor == .custom, let savedCenter {
            center = savedCenter
        } else {
            center = FloatingIndicatorController.anchorCenter(anchor == .custom ? .midTrailing : anchor,
                                                              in: visibleFrame, size: size)
        }
        let origin = CGPoint(x: center.x - size.width / 2, y: center.y - size.height / 2)
        return clamped(NSRect(origin: origin, size: size), in: visibleFrame)
    }

    static func clamped(_ frame: NSRect, in visibleFrame: NSRect) -> NSRect {
        let x = min(max(frame.minX, visibleFrame.minX + edgeInset),
                    max(visibleFrame.minX, visibleFrame.maxX - edgeInset - frame.width))
        let y = min(max(frame.minY, visibleFrame.minY + edgeInset),
                    max(visibleFrame.minY, visibleFrame.maxY - edgeInset - frame.height))
        return NSRect(x: x, y: y, width: frame.width, height: frame.height)
    }

    /// The card with the note field must fit above the line to open upward, so opening the field never
    /// turns an open card over.
    static func opensUpward(line: NSRect, visibleFrame: NSRect) -> Bool {
        let tallest = MeetingRecorderLayout.height(expanded: true, noteOpen: true)
        return line.minY - actionOffset + tallest <= visibleFrame.maxY
    }

    /// How far the card's edge passes the line's, so the two keep Pause and Stop at one place.
    static let actionOffset = MeetingRecorderLayout.padding - MeetingRecorderLayout.lineInset

    static func cardFrame(line: NSRect, noteOpen: Bool, upward: Bool) -> NSRect {
        let height = MeetingRecorderLayout.height(expanded: true, noteOpen: noteOpen)
        let y = upward ? line.minY - actionOffset : line.maxY + actionOffset - height
        return NSRect(x: line.minX, y: y, width: line.width, height: height)
    }

    /// The live transcript stands under the recorder, above it where there is no room below, and
    /// beside it where neither fits.
    static func transcriptFrame(recorder: NSRect, visibleFrame: NSRect,
                                panelSize: NSSize = FloatingMeetingTranscriptPlacement.panelSize) -> NSRect {
        let size = NSSize(width: max(recorder.width, panelSize.width), height: panelSize.height)
        let x = min(max(recorder.midX - size.width / 2, visibleFrame.minX), visibleFrame.maxX - size.width)
        if recorder.minY - size.height >= visibleFrame.minY {
            return NSRect(x: x, y: recorder.minY - size.height, width: size.width, height: size.height)
        }
        if recorder.maxY + size.height <= visibleFrame.maxY {
            return NSRect(x: x, y: recorder.maxY, width: size.width, height: size.height)
        }
        return FloatingMeetingTranscriptPlacement.frame(beside: recorder, visibleFrame: visibleFrame)
    }
}

// MARK: - 4. MODEL

@MainActor
@Observable
final class MeetingRecorderModel {
    var width = MeetingRecorderLayout.width
    var isExpanded = false
    /// Whether this meeting's window is hidden, so its resting form is the dot.
    var isHidden = false
    /// The pointer is on the line, which then offers to hide the window.
    var isPointerOver = false
    /// The card of a hidden window offers the transcript, which does not open by itself there.
    var offersTranscript = false
    var opensUpward = true
    var isPaused = false
    var isStarting = false
    var title = LiveTranscriptCopy.Recorder.defaultTitle
    /// A notice or warning of the meeting, drawn where the sound is.
    var notice: String?
    /// The full words of a warning whose notice is one short line. Nil for any other notice.
    var noticeDetail: String?
    var isLoading = false
    private(set) var isNoteOpen = false
    var draft = ""
    var noteFailed = false
    /// Set for a moment after a mark was stored.
    var isMarked = false
    var focus: MeetingRecorderControl?
    /// Fixed bar levels for a picture, which cannot wait for live audio.
    var frozenLevels: [CGFloat]?
    @ObservationIgnored var recordedTime: () -> MeetingRecordedTime? = { nil }
    @ObservationIgnored var power: () -> Float = { -160 }
    /// The meeting the open note belongs to, so a note typed before a stop still reaches it.
    @ObservationIgnored var noteMeetingID: Int64?
    @ObservationIgnored var meetingID: () -> Int64? = { nil }
    /// Stores a mark, or a note with its text. `leaving` asks to keep a text the store refuses,
    /// because the field it stands in is about to go.
    @ObservationIgnored var addNote: (Int64, String?, _ leaving: Bool) -> Bool = { _, _, _ in false }
    @ObservationIgnored var onPause: () -> Void = {}
    @ObservationIgnored var onStop: () -> Void = {}
    @ObservationIgnored var onOpen: () -> Void = {}
    @ObservationIgnored var onSetHidden: (Bool) -> Void = { _ in }
    @ObservationIgnored var onShowTranscript: () -> Void = {}
    /// A press on the dot, which opens the card at once.
    @ObservationIgnored var onReveal: () -> Void = {}
    /// The window takes or gives back the keyboard and its size with the field.
    @ObservationIgnored var onNoteOpenChanged: (Bool) -> Void = { _ in }
    @ObservationIgnored var onClose: () -> Void = {}

    var form: MeetingRecorderForm { isExpanded ? .card : (isHidden ? .dot : .line) }
    var height: CGFloat { MeetingRecorderLayout.height(expanded: isExpanded, noteOpen: isNoteOpen) }

    func clock(at now: Date) -> String {
        recordedTime()?.clock(at: now) ?? "00:00"
    }

    func isEnabled(_ control: MeetingRecorderControl) -> Bool {
        switch control {
        case .pause, .stop, .mark, .note: return !isStarting
        case .open, .hide: return true
        case .transcript: return offersTranscript
        }
    }

    func perform(_ control: MeetingRecorderControl) {
        guard isEnabled(control) else { return }
        switch control {
        case .open: onOpen()
        case .hide:
            // A note typed before the window leaves goes into the meeting.
            if !isHidden { commitNote(leaving: true) }
            onSetHidden(!isHidden)
        case .transcript: onShowTranscript()
        case .mark: mark()
        case .note: isNoteOpen ? closeNote() : openNote()
        case .pause: onPause()
        case .stop:
            commitNote(leaving: true)
            onStop()
        }
    }

    private func mark() {
        guard let id = meetingID() else { return }
        guard addNote(id, nil, false) else {
            noteFailed = true
            return
        }
        noteFailed = false
        isMarked = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak self] in self?.isMarked = false }
    }

    func openNote() {
        guard !isStarting, let id = meetingID() else { return }
        noteMeetingID = id
        noteFailed = false
        setNoteOpen(true)
    }

    /// Escape and a second press on Note drop what is in the field.
    func closeNote() {
        draft = ""
        noteFailed = false
        setNoteOpen(false)
    }

    /// Return in the field. An empty field adds nothing, and a text the store refuses stays typed.
    func submitNote() {
        commitNote(leaving: false)
    }

    /// Stores what the field holds. Called before the recorder stops or leaves.
    func commitNote(leaving: Bool) {
        guard isNoteOpen else { return }
        let text = draft.split(whereSeparator: \.isNewline).joined(separator: " ")
            .trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty, let id = noteMeetingID else {
            closeNote()
            return
        }
        if addNote(id, text, leaving) {
            closeNote()
        } else if leaving {
            closeNote()
        } else {
            noteFailed = true
        }
    }

    private func setNoteOpen(_ open: Bool) {
        guard isNoteOpen != open else { return }
        isNoteOpen = open
        onNoteOpenChanged(open)
    }

    /// Returns false for a key the recorder leaves to the field.
    func handle(_ key: MeetingRecorderKey) -> Bool {
        switch key {
        case .tab, .backTab:
            let order = MeetingRecorderControl.allCases.filter(isEnabled)
            guard !order.isEmpty else { return true }
            let step = key == .tab ? 1 : -1
            let current = focus.flatMap(order.firstIndex) ?? (key == .tab ? -1 : order.count)
            focus = order[(current + step + order.count) % order.count]
            return true
        case .activate:
            if let focus {
                perform(focus)
                return true
            }
            guard isNoteOpen else { return false }
            submitNote()
            return true
        case .escape:
            if isNoteOpen {
                closeNote()
            } else {
                onClose()
            }
            focus = nil
            return true
        }
    }

    func reset() {
        draft = ""
        isNoteOpen = false
        noteFailed = false
        noteMeetingID = nil
        isExpanded = false
        isHidden = false
        isPointerOver = false
        offersTranscript = false
        isMarked = false
        focus = nil
        notice = nil
        noticeDetail = nil
        isLoading = false
    }
}

// MARK: - 5. VIEW

struct MeetingRecorderView: View {
    @Bindable var model: MeetingRecorderModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @FocusState private var noteFocused: Bool

    private typealias Layout = MeetingRecorderLayout
    private var m: TranscriberMetrics { .fixed }

    var body: some View {
        if model.form == .dot {
            hiddenDot
        } else {
            window
        }
    }

    /// The hidden recorder: a plate in the recorder's dark with the mark, amber while paused.
    private var hiddenDot: some View {
        TimelineView(clockSchedule(every: 1)) { timeline in
            Button { model.onReveal() } label: {
                dot
                    .frame(width: Layout.dotPlate, height: Layout.dotPlate)
                    .background(TranscriberTheme.backgroundBase, in: Circle())
                    .overlay { Circle().strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: m.hairline) }
                    .contentShape(Circle())
            }
            // The label draws the whole plate, so the style only has to answer the press.
            .buttonStyle(.transcriber(.quiet, compresses: false, usesDefaultHeight: false))
            .accessibilityLabel(LiveTranscriptCopy.Recorder.hiddenLabel)
            .accessibilityValue(model.isStarting ? "" : model.clock(at: timeline.date))
        }
        .transcriberHelp(LiveTranscriptCopy.Recorder.showWindow)
        .environment(\.transcriberZoomExempt, true)
    }

    private var window: some View {
        content
            // The card keeps its transport row in place by standing on the line's edge. The line
            // itself stands in the middle of its plate, as its frames in `Layout.frame` say.
            .frame(width: model.width, height: model.height,
                   alignment: model.isExpanded ? (model.opensUpward ? .bottom : .top) : .center)
            .background(TranscriberTheme.backgroundBase, in: shape)
            .overlay { shape.strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: m.hairline).allowsHitTesting(false) }
            .clipShape(shape)
            .environment(\.transcriberZoomExempt, true)
            // Reduce Motion opens the card at once. The buttons keep their place while it grows.
            .animation(TranscriberMotion.animation(.easeOut(duration: Layout.expandDuration),
                                                   reduceMotion: reduceMotion), value: model.isExpanded)
            .accessibilityElement(children: .contain)
            .accessibilityLabel(LiveTranscriptCopy.Recorder.spokenLine(time: model.isStarting ? "" : model.clock(at: Date())))
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: model.isExpanded ? m.cornerPanel : Layout.lineHeight / 2)
    }

    @ViewBuilder
    private var content: some View {
        if model.isExpanded {
            VStack(spacing: 0) {
                if model.opensUpward {
                    heading
                    soundRow.padding(.top, Layout.partGap)
                    if model.isNoteOpen { noteField.padding(.top, Layout.gap) }
                    actions.padding(.top, model.isNoteOpen ? Layout.gap : Layout.partGap)
                } else {
                    actions
                    if model.isNoteOpen { noteField.padding(.top, Layout.gap) }
                    soundRow.padding(.top, Layout.partGap)
                    heading.padding(.top, Layout.partGap)
                }
            }
            .padding(Layout.padding)
        } else {
            line
        }
    }

    private var line: some View {
        HStack(spacing: 0) {
            dot
            if model.isStarting {
                Text(LiveTranscriptCopy.Recorder.starting)
                    .font(m.headline())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(LiveTranscriptCopy.Recorder.starting)
                    .padding(.leading, Layout.gap)
                Spacer(minLength: Layout.partGap)
            } else {
                time(font: m.headline())
                    .frame(minWidth: Layout.timeWidth, alignment: .leading)
                    .padding(.leading, Layout.gap)
                sound.padding(.horizontal, Layout.partGap)
            }
            if model.isPointerOver {
                hideButton.padding(.trailing, Layout.gap)
            }
            transport
        }
        .padding(.horizontal, Layout.padding)
    }

    private var heading: some View {
        HStack(spacing: Layout.partGap) {
            dot
            VStack(alignment: .leading, spacing: Layout.headingGap) {
                Text(model.title)
                    .font(m.headline())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(model.title)
                    .transcriberHelp(model.title)
                HStack(spacing: m.spacing4) {
                    if model.isStarting {
                        Text(LiveTranscriptCopy.Recorder.starting)
                    } else {
                        Text("\(model.isPaused ? LiveTranscriptCopy.Recorder.paused : LiveTranscriptCopy.Recorder.recording) ·")
                        time(font: m.captionSemibold())
                    }
                }
                .font(m.captionMedium())
                .foregroundStyle(TranscriberTheme.textTertiary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: Layout.gap) {
                hideButton
                button(.open, width: Layout.openWidth, kind: .quiet, bordered: true, label: LiveTranscriptCopy.Recorder.openLabel) {
                    label(LiveTranscriptCopy.Recorder.open, icon: .caretRight)
                }
            }
        }
        .frame(height: Layout.headingHeight)
    }

    private var dot: some View {
        Circle()
            .fill(model.isPaused ? TranscriberTheme.transcribing : TranscriberTheme.recording)
            .frame(width: Layout.dotSide, height: Layout.dotSide)
            .accessibilityHidden(true)
    }

    /// The only part that draws again each second.
    private func time(font: Font) -> some View {
        TimelineView(clockSchedule(every: 0.5)) { timeline in
            Text(model.clock(at: timeline.date))
                .font(font)
                .monospacedDigit()
                .foregroundStyle(TranscriberTheme.textPrimary)
                .transcriberCut(model.clock(at: timeline.date))
                .fixedSize()
        }
    }

    private func clockSchedule(every interval: TimeInterval) -> MeetingClockSchedule {
        MeetingClockSchedule(every: interval, paused: model.isPaused, recorded: model.recordedTime())
    }

    private var hideButton: some View {
        button(.hide, width: Layout.iconWidth, kind: .quiet,
               label: model.isHidden ? LiveTranscriptCopy.Recorder.keepShown : LiveTranscriptCopy.Recorder.hideWindow) {
            TranscriberIcon(model.isHidden ? .pushPinSimple : .eyeSlash, size: m.glyphSmall)
                .foregroundStyle(TranscriberTheme.textPrimary)
                .accessibilityHidden(true)
        }
    }

    /// The card's sound row, with the way to the transcript at its end where the card offers it.
    private var soundRow: some View {
        HStack(spacing: Layout.partGap) {
            sound
            if model.offersTranscript {
                Button { model.perform(.transcript) } label: {
                    Text(LiveTranscriptCopy.Recorder.showTranscript)
                        .font(m.captionMedium())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .lineLimit(1)
                        .frame(width: Layout.transcriptWidth, height: Layout.waveHeight)
                }
                .buttonStyle(.transcriber(.quiet, size: .compact, bordered: true))
                .transcriberFocusRing(RoundedRectangle(cornerRadius: m.cornerMedium),
                                      isFocused: model.focus == .transcript, showsForPointer: true)
                .transcriberHelp(LiveTranscriptCopy.Recorder.showTranscript)
            }
        }
    }

    /// The sound, or the notice that needs its place.
    @ViewBuilder
    private var sound: some View {
        if let notice = model.noteFailed ? LiveTranscriptCopy.Recorder.noteFailed : model.notice {
            HStack(spacing: m.spacing6) {
                if model.isLoading && !model.noteFailed {
                    ProgressView().controlSize(.small).transcriberSpinner()
                }
                Text(notice)
                    .font(m.captionMedium())
                    .foregroundStyle(model.noteFailed || model.noticeDetail != nil
                        ? TranscriberTheme.warningText : TranscriberTheme.textPrimary)
                    .transcriberCut(notice, lines: 2)
                    .fixedSize(horizontal: false, vertical: true)
                    .transcriberHelp(model.noteFailed ? notice : model.noticeDetail ?? notice)
            }
            .frame(maxWidth: .infinity, minHeight: Layout.waveHeight, maxHeight: Layout.waveHeight, alignment: .leading)
        } else if model.isStarting {
            Color.clear.frame(height: Layout.waveHeight)
        } else {
            MeetingRecorderWave(power: model.power, isResting: model.isPaused, reduceMotion: reduceMotion,
                                frozenLevels: model.frozenLevels)
                .frame(maxWidth: .infinity)
                .frame(height: Layout.waveHeight)
                .accessibilityHidden(true)
        }
    }

    private var actions: some View {
        HStack(spacing: Layout.gap) {
            button(.mark, width: Layout.markWidth, kind: .quiet,
                   label: LiveTranscriptCopy.Recorder.markLabel, hang: Layout.markHang) {
                label(LiveTranscriptCopy.Recorder.mark, icon: model.isMarked ? .check : .bookmarkSimple)
            }
            button(.note, width: Layout.noteWidth, kind: .quiet, label: LiveTranscriptCopy.Recorder.noteLabel) {
                label(LiveTranscriptCopy.Recorder.note, icon: .pencilSimple)
            }
            Spacer(minLength: 0)
            transport
        }
        .frame(height: Layout.controlHeight)
    }

    private var transport: some View {
        HStack(spacing: Layout.gap) {
            button(.pause, width: Layout.pauseWidth, kind: .quiet, bordered: true,
                   label: model.isPaused ? LiveTranscriptCopy.Recorder.resumeLabel : LiveTranscriptCopy.Recorder.pauseLabel) {
                label(model.isPaused ? LiveTranscriptCopy.Recorder.resume : LiveTranscriptCopy.Recorder.pause,
                      icon: model.isPaused ? .play : .pause, weight: .state)
            }
            button(.stop, width: Layout.stopWidth, kind: .recording, label: LiveTranscriptCopy.Recorder.stopLabel) {
                Text(LiveTranscriptCopy.Recorder.stop)
                    .font(m.captionSemibold())
                    .foregroundStyle(TranscriberTheme.onRecordingFill)
            }
        }
    }

    private func label(_ title: String, icon: TranscriberPhosphorName,
                       weight: TranscriberGlyphWeight = .line) -> some View {
        HStack(spacing: m.spacing6) {
            TranscriberIcon(icon, size: m.glyphSmall, weight: weight)
                .accessibilityHidden(true)
            Text(title)
                .font(m.captionSemibold())
                .transcriberCut(title)
        }
        .foregroundStyle(TranscriberTheme.textPrimary)
    }

    private func button<Label: View>(_ control: MeetingRecorderControl, width: CGFloat,
                                     kind: TranscriberButtonStyle.Kind, bordered: Bool? = nil,
                                     label spoken: String, hang: CGFloat = 0,
                                     @ViewBuilder _ content: () -> Label) -> some View {
        Button { model.perform(control) } label: {
            content()
                .padding(.leading, hang)
                .frame(width: width, height: Layout.controlHeight,
                       alignment: hang > 0 ? .leading : .center)
        }
        .buttonStyle(.transcriber(kind, size: .regular, bordered: bordered))
        .disabled(!model.isEnabled(control))
        .transcriberFocusRing(RoundedRectangle(cornerRadius: m.cornerMedium), isFocused: model.focus == control,
                              showsForPointer: true)
        .transcriberHelp(spoken)
        .accessibilityLabel(spoken)
        .padding(.leading, -hang)
    }

    private var noteField: some View {
        TextField(LiveTranscriptCopy.Recorder.notePlaceholder, text: $model.draft)
            .textFieldStyle(.plain)
            .font(m.callout())
            .foregroundStyle(TranscriberTheme.textPrimary)
            .focused($noteFocused)
            .onSubmit { model.submitNote() }
            .transcriberFieldFace(isFocused: noteFocused)
            .frame(height: Layout.controlHeight)
            .accessibilityLabel(LiveTranscriptCopy.Recorder.noteLabel)
            .onAppear { DispatchQueue.main.async { noteFocused = true } }
    }
}

// MARK: - 6. WAVE

extension PerformanceCounters.Name {
    /// The bars of the meeting recorder were drawn.
    static let recorderBarDrawings = PerformanceCounters.Name(rawValue: "recorderBarDrawings")
}

struct MeetingRecorderWave: NSViewRepresentable {
    let power: () -> Float
    let isResting: Bool
    let reduceMotion: Bool
    var frozenLevels: [CGFloat]? = nil

    func makeNSView(context: Context) -> MeetingRecorderWaveView { MeetingRecorderWaveView() }
    func updateNSView(_ view: MeetingRecorderWaveView, context: Context) {
        view.configure(power: power, isResting: isResting, reduceMotion: reduceMotion, frozenLevels: frozenLevels)
    }
    static func dismantleNSView(_ view: MeetingRecorderWaveView, coordinator: ()) { view.stop() }
}

/// Solid bars in layers, as the other floating waves are, so a frame of sound lays out nothing in
/// SwiftUI and a settled wave draws nothing.
@MainActor
final class MeetingRecorderWaveView: NSView {
    static let barWidth: CGFloat = 3
    static let barStep: CGFloat = 5

    private var bars: [CALayer] = []
    private var drawn: [CGRect] = []
    private var samples: [CGFloat] = []
    private var timer: Timer?
    private var power: () -> Float = { -160 }
    private var isResting = false
    private var reduceMotion = false
    private var frozenLevels: [CGFloat]?
    private var smoothed: CGFloat = 0
    /// Keeps a test that counts these bars apart from one counting another waveform beside it.
    let counterScope = "recorder-bars-\(UUID().uuidString)"

    var isRunning: Bool { timer != nil }
    var barFrames: [CGRect] { drawn }

    static func barCount(width: CGFloat) -> Int {
        max(Int((width + barStep - barWidth) / barStep), 0)
    }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.masksToBounds = true
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(power: @escaping () -> Float, isResting: Bool, reduceMotion: Bool, frozenLevels: [CGFloat]?) {
        self.power = power
        if self.reduceMotion != reduceMotion { stop() }
        self.reduceMotion = reduceMotion
        self.frozenLevels = frozenLevels
        if isResting {
            stop()
            smoothed = 0
            samples = []
        }
        self.isResting = isResting
        draw()
        startIfNeeded()
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window == nil { stop() } else { startIfNeeded() }
    }

    override func layout() {
        super.layout()
        draw()
    }

    private func startIfNeeded() {
        guard window != nil, timer == nil, !isResting, frozenLevels == nil else { return }
        // With Reduce Motion the bars step ten times a second and nothing travels.
        let timer = Timer(timeInterval: reduceMotion ? 0.1 : 1.0 / 30.0, repeats: true) { [weak self] timer in
            MainActor.assumeIsolated {
                guard let self else { return timer.invalidate() }
                self.tick()
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    func tick() {
        let level = IndicatorWaveformDynamics.amplitude(decibels: power())
        smoothed = IndicatorWaveformDynamics.smooth(level, previous: smoothed)
        if level == 0, smoothed * bounds.height < 0.5 { smoothed = 0 }
        samples.append(smoothed)
        let capacity = max(Self.barCount(width: bounds.width), 1)
        if samples.count > capacity { samples.removeFirst(samples.count - capacity) }
        draw()
    }

    private func amplitude(_ index: Int, of count: Int) -> CGFloat {
        if isResting { return 0 }
        if let frozenLevels, !frozenLevels.isEmpty { return frozenLevels[index % frozenLevels.count] }
        if reduceMotion { return smoothed * IndicatorWaveformDynamics.standingWeight(index: index, count: count) }
        // New sound enters at the right and travels to the left.
        let age = count - 1 - index
        return age < samples.count ? samples[samples.count - 1 - age] : 0
    }

    private func draw() {
        let count = Self.barCount(width: bounds.width)
        let slack = bounds.width - (CGFloat(count) * Self.barStep - (Self.barStep - Self.barWidth))
        let step = count > 1 ? Self.barStep + slack / CGFloat(count - 1) : Self.barStep
        let frames = (0..<count).map { index in
            let height = Self.barWidth + min(1, amplitude(index, of: count)) * max(bounds.height - Self.barWidth, 0)
            return CGRect(x: CGFloat(index) * step, y: (bounds.height - height) / 2,
                          width: Self.barWidth, height: height)
        }
        guard frames.count != drawn.count || zip(frames, drawn).contains(where: {
            abs($0.height - $1.height) > IndicatorWaveformDynamics.unseenBarMovement
                || abs($0.minX - $1.minX) > IndicatorWaveformDynamics.unseenBarMovement
        }) else { return }
        PerformanceCounters.count(.recorderBarDrawings, scope: counterScope)
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        while bars.count < count {
            let bar = CALayer()
            bar.cornerRadius = Self.barWidth / 2
            bar.backgroundColor = TranscriberTheme.appKitWhite
                .withAlphaComponent(CGFloat(TranscriberTheme.floatingBarFillAlpha)).cgColor
            layer?.addSublayer(bar)
            bars.append(bar)
        }
        for (index, bar) in bars.enumerated() {
            bar.isHidden = index >= count
            if index < count { bar.frame = frames[index] }
        }
        CATransaction.commit()
        drawn = frames
    }
}
