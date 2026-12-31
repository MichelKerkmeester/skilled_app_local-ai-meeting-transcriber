// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Event Card
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import SwiftUI

// MARK: - 1. TONES
/// What state an event card stands for. Colour marks the state only: a recorded event is quiet,
/// an upcoming one is tinted toward what is next, and the live one carries the recording hue.
enum TranscriberEventCardTone: Equatable {
    case recorded, upcoming, live
}

/// The ink of one part of an event card's second line. The host composes the line from parts so
/// the part that carries meaning, such as a countdown or a live state, takes its own tone.
enum TranscriberEventCardMetaTone: Equatable {
    case primary, secondary, tertiary, upcoming, live, warning

    var color: Color {
        switch self {
        case .primary: return TranscriberTheme.textPrimary
        case .secondary: return TranscriberTheme.textRow
        case .tertiary: return TranscriberTheme.textTertiary
        case .upcoming: return TranscriberTheme.upcoming
        case .live: return TranscriberTheme.recording
        case .warning: return TranscriberTheme.warningText
        }
    }
}

/// One part of the second line of an event card, such as the start time or its length.
struct TranscriberEventCardMetaPart: Equatable {
    let text: String
    var tone: TranscriberEventCardMetaTone = .tertiary
}

/// The colour of the bar along the foot of an event card, which has the event's true length.
enum TranscriberEventCardBarTone: Equatable {
    case neutral, upcoming, live, warning

    var color: Color {
        switch self {
        case .neutral: return TranscriberTheme.textTertiary
        case .upcoming: return TranscriberTheme.upcoming
        case .live: return TranscriberTheme.recording
        case .warning: return TranscriberTheme.transcribing
        }
    }
}

/// The one action an event card draws at its trailing edge, such as Join on the next event or
/// Stop on the live one. Its spoken form stands in the card's VoiceOver actions beside it.
struct TranscriberEventCardAction: Equatable {
    let label: String
    var symbol: TranscriberPhosphorName? = nil
    /// The tooltip, which names the shortcut the action also answers to.
    var help: String? = nil
    let run: () -> Void

    static func == (lhs: TranscriberEventCardAction, rhs: TranscriberEventCardAction) -> Bool {
        lhs.label == rhs.label && lhs.symbol == rhs.symbol && lhs.help == rhs.help
    }
}

/// One VoiceOver action of an event card beside its default action.
struct TranscriberEventCardAccessibilityAction: Identifiable, Equatable {
    let title: String
    let run: () -> Void

    var id: String { title }

    static func == (lhs: TranscriberEventCardAccessibilityAction, rhs: TranscriberEventCardAccessibilityAction) -> Bool {
        lhs.title == rhs.title
    }
}

/// The numbers of the event card in unzoomed points.
enum TranscriberEventCardMetrics {
    /// The height of the length bar along the foot.
    static let barHeight: CGFloat = 3
    /// The width of the line at the leading edge of a line form.
    static let lineWidth: CGFloat = 3
    /// The share of a wide block the title column takes before the second column starts.
    static let splitLeftShare: CGFloat = 0.42
}

/// The colours and marks of the filled block of an hour grid. The hue stands under the words at
/// its strength and whole, or weakened, on the bar at the left.
struct TranscriberEventCardFill: Equatable {
    let hue: Color
    let strength: Double
    var barStrength: Double = 1
    var titleInk: Color = TranscriberTheme.textPrimary
    var detailInk: Color = TranscriberTheme.textRow
    /// An edge in the hue, for an invitation that has no answer yet.
    var isOutlined = false
    var isStruck = false
    /// The dot before the title of a meeting being recorded now.
    var showsRecordDot = false
    /// The mark in the lower corner of a meeting that has a recording.
    var showsRecordedMark = false
}

/// One line of a filled block under its time, such as the folder or the open task count.
struct TranscriberEventCardDetail: Equatable {
    let text: String
    var symbol: TranscriberPhosphorName? = nil
    var isLive = false
}

/// How many lines a filled block holds at its height, in unzoomed points. A line is taken whole
/// or not at all.
enum TranscriberEventCardBlockLayout {
    static let titleLine: CGFloat = 16
    static let timeLine: CGFloat = 14
    static let detailLine: CGFloat = 16
    static let topInset: CGFloat = TranscriberStep.space2
    static let leadingInset: CGFloat = TranscriberStep.space4
    static let trailingInset: CGFloat = TranscriberStep.space4
    /// A line of the small type: the one line of a low block, and every title line in a narrow column.
    static let smallLine: CGFloat = 14
    /// A block narrower than this takes the small type, as a week column does.
    static let narrowWidth: CGFloat = 160
    /// A long title takes the room its block has, as the hours show how much there is.
    static let mostTitleLines = 6

    struct Plan: Equatable {
        /// The title and the start stand side by side, as no second line fits.
        let isOneLine: Bool
        let titleLines: Int
        /// The title comes first. The time stands where the title leaves a line for it.
        let showsTime: Bool
        let detailLines: Int
        /// The height the planned lines take, with the room above them.
        let used: CGFloat
    }

    static func plan(height: CGFloat, wantedTitleLines: Int, details: Int, isNarrow: Bool = false) -> Plan {
        let room = height - topInset
        let line = isNarrow ? smallLine : titleLine
        guard room >= line + timeLine else {
            return Plan(isOneLine: true, titleLines: 1, showsTime: false, detailLines: 0, used: topInset + smallLine)
        }
        let titles = max(1, min(wantedTitleLines, Int(room / line), mostTitleLines))
        let left = room - CGFloat(titles) * line
        let showsTime = left >= timeLine
        let shown = showsTime ? max(0, min(details, Int((left - timeLine) / detailLine))) : 0
        return Plan(isOneLine: false, titleLines: titles, showsTime: showsTime, detailLines: shown,
                    used: topInset + CGFloat(titles) * line + (showsTime ? timeLine : 0) + CGFloat(shown) * detailLine)
    }
}

/// The form an event card takes. The card form stands on a timeline strip with its length bar.
/// The grid form stands in a calendar grid at the height of its time, and the row form stands
/// on one line with its title and one action. The action stands at rest only beside the
/// whole title. Elsewhere it lies over the row end under the pointer, so the title takes
/// the whole row at rest and never moves. The block form is filled with its hue and holds its
/// title over its time, as an hour grid with a fixed hour draws an event.
enum TranscriberEventCardForm: Equatable {
    case card, grid, row, block
}

/// How a grid block arranges its text. A stacked block stands in a narrow column with the time
/// over the title. A split block stands wide with a fixed time column and a second column.
enum TranscriberEventCardArrangement: Equatable {
    case stacked, split
}

/// How much text a grid block shows at its height. A short block stands its time and title on one
/// line, a medium block adds the people, and a tall block adds the folder.
enum TranscriberEventCardTextLevel: Equatable {
    case short, medium, tall
}

// MARK: - 2. LINE LAYOUT
/// The fitting rules of the line forms, in unzoomed points. A host measures its own width and
/// passes it in, so the same block casts the same text at every zoom. No rule cuts a time.
/// A grid title breaks between whole words, while a row title ends at the last letter that
/// fits beside its time.
enum TranscriberEventCardLineLayout {
    /// Which time stands. The range stands whole or the start stands whole or none stands.
    enum TimeForm: Equatable {
        case range, start, none
    }

    /// The drawn width of one text at a type size and weight, in unzoomed points.
    static func textWidth(_ text: String, size: CGFloat, weight: NSFont.Weight) -> CGFloat {
        (text as NSString).size(withAttributes: [.font: AppFonts.font(size: size, weight: weight)]).width.rounded(.up)
    }

    /// The room between the coloured line at the leading edge and the text beside it, in
    /// unzoomed points. The grid and row forms take the same room, so a time in a row stands
    /// as far from its line as the text of a grid block does.
    static let lineTextGap: CGFloat = TranscriberStep.space8

    /// The room between the trailing edge of a row and its last text or action, in unzoomed
    /// points. A row keeps this room tight, so a title and its action stand together wherever
    /// the row truly holds both.
    static let rowTrailingInset: CGFloat = TranscriberStep.space2

    /// The same room in a row that carries no action.
    static let plainRowTrailingInset: CGFloat = TranscriberStep.space4

    /// The side padding of a row's action, tighter than a compact button's own, so the whole
    /// title and the action stand together in a narrow day column.
    static let rowActionSidePadding: CGFloat = TranscriberStep.space4

    /// The room between a row title and the action after it, in unzoomed points.
    static let rowActionGap: CGFloat = TranscriberStep.space2

    /// How a row stands: whether its time stands, whether its action stands without a
    /// pointer, whether the action lies over the end of the row under the pointer,
    /// the room its title takes and the title that stands in that room. The title's room is
    /// the same with and without a pointer, so a title never changes length when a pointer
    /// enters the row.
    struct RowLayout: Equatable {
        let showsTime: Bool
        let showsActionAtRest: Bool
        let actionOverlays: Bool
        let titleRoom: CGFloat
        let shownTitle: String?
    }

    /// The layout of a row in the width given, in unzoomed points. The action stands at rest
    /// only beside the whole title. Where the whole title does not fit with it, the title
    /// takes the whole row and the action lies over its end under the pointer. A width of
    /// zero stands for no measure yet, so the time, the whole title and the action all stand.
    static func rowLayout(title: String, startText: String?, actionLabel: String?,
                          showsGlyph: Bool, availableWidth: CGFloat,
                          titleSize: CGFloat, titleWeight: NSFont.Weight) -> RowLayout {
        let innerWidth = availableWidth > 0
            ? max(availableWidth - lineTextGap - (actionLabel == nil ? plainRowTrailingInset : rowTrailingInset), 0) : 0
        let startWidth = startText.map {
            textWidth($0, size: TranscriberStep.text11, weight: .medium)
        } ?? 0
        // The time stands beside at least the first letter of the title. A room too narrow
        // for the time and that letter drops the time, so the title takes the whole line.
        let firstLetter = title.first.map(String.init) ?? ""
        let fragmentWidth = textWidth(
            firstLetter + "…", size: titleSize, weight: titleWeight)
        // A short time keeps a least width, so the fit is tested with the width it takes.
        let timeWidth = max(startWidth, TranscriberStep.space32)
        let timeShown = startText != nil
            && (innerWidth <= 0
                || timeWidth + TranscriberStep.space6 + fragmentWidth <= innerWidth)
        let shownTimeWidth = timeShown ? timeWidth : 0
        let gapAfterTime: CGFloat = shownTimeWidth > 0 ? TranscriberStep.space6 : 0
        let trailingActionWidth = actionLabel.map {
            Self.actionWidth(label: $0, showsGlyph: showsGlyph)
        } ?? 0
        let reserve = actionLabel != nil ? rowActionGap + trailingActionWidth : 0
        let roomWithAction = max(innerWidth - shownTimeWidth - gapAfterTime - reserve, 0)
        let wholeTitleWidth = textWidth(title, size: titleSize, weight: titleWeight)
        let overlays = actionLabel != nil && innerWidth > 0
            && wholeTitleWidth > roomWithAction
        let titleRoom = overlays
            ? max(innerWidth - shownTimeWidth - gapAfterTime, 0) : roomWithAction
        let showsActionAtRest = actionLabel != nil
            && (innerWidth <= 0 || wholeTitleWidth <= roomWithAction)
        let shownTitle = rowTitle(
            title, availableWidth: innerWidth > 0 ? titleRoom : 0,
            size: titleSize, weight: titleWeight)
        return RowLayout(showsTime: timeShown, showsActionAtRest: showsActionAtRest,
                         actionOverlays: overlays,
                         titleRoom: titleRoom, shownTitle: shownTitle)
    }

    /// Whether a row can show its start and still the whole first word of its title. A page of
    /// narrow cells leaves the start to the tooltip and the spoken label where it cannot.
    static func rowKeepsStart(title: String, startText: String, availableWidth: CGFloat,
                              titleSize: CGFloat, titleWeight: NSFont.Weight) -> Bool {
        let firstWord = title.split(whereSeparator: \.isWhitespace).first.map(String.init) ?? ""
        let layout = rowLayout(title: firstWord, startText: startText, actionLabel: nil, showsGlyph: false,
                               availableWidth: availableWidth, titleSize: titleSize, titleWeight: titleWeight)
        return availableWidth <= 0 || (layout.showsTime && layout.shownTitle == firstWord)
    }

    /// The time form that stands in the room given. A room of zero stands for no measure yet, so
    /// the range stands in it.
    static func timeForm(range: String?, start: String?, availableWidth: CGFloat) -> TimeForm {
        if availableWidth <= 0 { return range != nil ? .range : .start }
        if let range, textWidth(range, size: TranscriberStep.text11, weight: .medium) <= availableWidth {
            return .range
        }
        if let start, textWidth(start, size: TranscriberStep.text11, weight: .medium) <= availableWidth {
            return .start
        }
        return .none
    }

    /// The time form of a short line, where the time and the title stand on one line. The title
    /// carries the meaning, so the range stands only beside the whole title. Without room for
    /// both, the start stands and the title takes the remaining room. Without room for the
    /// start beside the first word, no time stands. A room of zero stands for no measure yet,
    /// so the range stands in it.
    static func shortLineTimeForm(range: String?, start: String?, title: String, availableWidth: CGFloat,
                                  titleSize: CGFloat, titleWeight: NSFont.Weight,
                                  gap: CGFloat = TranscriberStep.space6) -> TimeForm {
        if availableWidth <= 0 { return range != nil ? .range : .start }
        let words = title.split(whereSeparator: \.isWhitespace).map(String.init)
        let wholeTitle = words.joined(separator: " ")
        if let range,
           textWidth(range, size: TranscriberStep.text11, weight: .medium) + gap
               + textWidth(wholeTitle, size: titleSize, weight: titleWeight) <= availableWidth {
            return .range
        }
        let firstWord = words.first ?? wholeTitle
        if let start,
           textWidth(start, size: TranscriberStep.text11, weight: .medium) + gap
               + textWidth(firstWord, size: titleSize, weight: titleWeight) <= availableWidth {
            return .start
        }
        return .none
    }

    /// The width a compact trailing action takes for its label, in unzoomed points. The glyph
    /// takes its room only when the action carries one.
    static func actionWidth(label: String, showsGlyph: Bool) -> CGFloat {
        let sidePadding = rowActionSidePadding * 2
        let glyph = showsGlyph ? TranscriberStep.glyph14 + TranscriberStep.space6 : 0
        return sidePadding + glyph + textWidth(label, size: TranscriberStep.text13, weight: .semibold)
    }

    /// The names that stand whole in the room given, joined as one line. A name joins only while
    /// it stands whole, so a narrow column drops the people instead of cutting a name.
    static func fittedNames(_ names: [String], availableWidth: CGFloat,
                            size: CGFloat = TranscriberStep.text13, weight: NSFont.Weight = .regular) -> String? {
        guard availableWidth > 0 else { return names.isEmpty ? nil : names.joined(separator: ", ") }
        var kept: [String] = []
        for name in names {
            let candidate = (kept + [name]).joined(separator: ", ")
            guard textWidth(candidate, size: size, weight: weight) <= availableWidth else { break }
            kept.append(name)
        }
        return kept.isEmpty ? nil : kept.joined(separator: ", ")
    }

    /// The title wrapped between words into at most the lines given. An ellipsis stands after the
    /// last whole word that fits when words stand beyond it.
    static func fittedLines(_ title: String, availableWidth: CGFloat, maxLines: Int,
                            size: CGFloat, weight: NSFont.Weight) -> [String] {
        let words = title.split(whereSeparator: \.isWhitespace).map(String.init)
        guard !words.isEmpty, maxLines > 0 else { return [] }
        guard availableWidth > 0 else { return [words.joined(separator: " ")] }
        func fits(_ text: String) -> Bool {
            textWidth(text, size: size, weight: weight) <= availableWidth
        }
        var wrapped: [[String]] = []
        var current: [String] = []
        for word in words {
            let candidate = (current + [word]).joined(separator: " ")
            if fits(candidate) {
                current.append(word)
            } else if current.isEmpty {
                wrapped.append([word])
            } else {
                wrapped.append(current)
                current = [word]
            }
        }
        if !current.isEmpty { wrapped.append(current) }
        var lines = wrapped.map { $0.joined(separator: " ") }
        for index in lines.indices where !fits(lines[index]) {
            lines[index] = truncatedWord(wrapped[index][0], availableWidth: availableWidth, size: size, weight: weight)
        }
        guard lines.count > maxLines else { return lines }
        // Words stand beyond the last line. Whole words leave the last line until the ellipsis
        // after them fits, so the break never falls inside a word.
        var kept = Array(wrapped.prefix(maxLines))
        while let last = kept.last, !fits(last.joined(separator: " ") + "…") {
            kept[kept.count - 1].removeLast()
            if kept[kept.count - 1].isEmpty { kept.removeLast() }
        }
        guard !kept.isEmpty else {
            return [truncatedWord(words[0], availableWidth: availableWidth, size: size, weight: weight)]
        }
        var result = kept.map { $0.joined(separator: " ") }
        result[result.count - 1] += "…"
        return result
    }

    /// The title wrapped between words, whose last line is cut at the last letter that fits. A
    /// narrow block so says as much of its name as it holds.
    static func filledLines(_ title: String, availableWidth: CGFloat, maxLines: Int,
                            size: CGFloat, weight: NSFont.Weight) -> [String] {
        let lines = fittedLines(title, availableWidth: availableWidth, maxLines: .max, size: size, weight: weight)
        guard maxLines > 0, lines.count > maxLines else { return Array(lines.prefix(max(maxLines, 0))) }
        let kept = lines.prefix(maxLines - 1)
        let used = kept.reduce(0) { $0 + $1.split(separator: " ").count }
        let rest = title.split(whereSeparator: \.isWhitespace).dropFirst(used).joined(separator: " ")
        return kept + [rowTitle(rest, availableWidth: availableWidth, size: size, weight: weight) ?? "…"]
    }

    /// The title of a row, cut at the last letter that fits. A row stands on one line beside
    /// its time, so the title takes every letter the room holds and ends with an ellipsis
    /// when words stand beyond it. Nil stands when not even the first letter with its
    /// ellipsis fits, so the time stands alone. A room of zero stands for no measure yet,
    /// so the whole title stands.
    static func rowTitle(_ title: String, availableWidth: CGFloat,
                         size: CGFloat, weight: NSFont.Weight) -> String? {
        let words = title.split(whereSeparator: \.isWhitespace).map(String.init)
        guard !words.isEmpty else { return nil }
        let whole = words.joined(separator: " ")
        guard availableWidth > 0 else { return whole }
        if textWidth(whole, size: size, weight: weight) <= availableWidth { return whole }
        var low = 0
        var high = whole.count
        while low < high {
            let mid = (low + high + 1) / 2
            let prefix = String(whole.prefix(mid)).trimmingCharacters(in: .whitespaces)
            if textWidth(prefix + "…", size: size, weight: weight) <= availableWidth {
                low = mid
            } else {
                high = mid - 1
            }
        }
        guard low > 0 else { return nil }
        let cut = String(whole.prefix(low)).trimmingCharacters(in: .whitespaces)
        return cut.isEmpty ? nil : cut + "…"
    }

    /// One word cut with an ellipsis. Only a word wider than the whole line takes this form.
    private static func truncatedWord(_ word: String, availableWidth: CGFloat,
                                      size: CGFloat, weight: NSFont.Weight) -> String {
        var low = 0
        var high = word.count
        while low < high {
            let mid = (low + high + 1) / 2
            let prefix = String(word.prefix(mid))
            if textWidth(prefix + "…", size: size, weight: weight) <= availableWidth {
                low = mid
            } else {
                high = mid - 1
            }
        }
        guard low > 0 else { return "…" }
        return String(word.prefix(low)) + "…"
    }
}

// MARK: - 3. EVENT CARD
/// One meeting or event on a timeline: its title over a second line of time and state, its true
/// length as a bar along its foot, and optionally the one action it offers at its trailing edge.
/// A click selects the card, a double click or Return activates it, and the trailing action runs
/// its own command without selecting. The chosen card is a raised plate with a strong edge.
/// In its grid and row forms the card stands as a meeting line: a coloured line at its leading
/// edge over its full height, no plate at rest, and its text fitted between words.
struct TranscriberEventCard: View {
    let title: String
    /// The second line, composed by the host from time, length and state parts.
    var meta: [TranscriberEventCardMetaPart] = []
    /// The length bar's width as drawn, or nil for an event with no length to draw.
    var barWidth: CGFloat? = nil
    var barTone: TranscriberEventCardBarTone = .neutral
    var tone: TranscriberEventCardTone = .recorded
    var isSelected = false
    /// The trailing action, such as Join or Stop. Nil leaves the card to selection alone.
    var action: TranscriberEventCardAction? = nil
    /// The form the card takes. The card form is the default, so a host that names no form
    /// keeps the timeline card it has.
    var form: TranscriberEventCardForm = .card
    /// How a grid block arranges its text, stacked in a narrow column or split wide.
    var arrangement: TranscriberEventCardArrangement = .stacked
    /// The colour of the line at the leading edge of a form, such as a folder colour.
    var lineColor: Color? = nil
    /// The whole time range, such as "14:00 to 14:45". It stands whole or gives way to the start.
    var timeRangeText: String? = nil
    /// The start time alone, such as "14:00", or "Now" for a meeting that stands at this moment.
    var startText: String? = nil
    /// The width the host measures for the block, in unzoomed points. Zero draws without a
    /// measure, so the range and the whole title stand.
    var availableWidth: CGFloat = 0
    /// How much text a grid block shows at its height.
    var textLevel: TranscriberEventCardTextLevel = .tall
    /// How many lines the title may take in a grid block.
    var titleLines: Int = 1
    /// The title type when a host needs a step from the form default.
    var titleFont: Font? = nil
    /// The title size and weight the fitting rules measure with.
    var titleTextSize: CGFloat = TranscriberStep.text13
    var titleTextWeight: NSFont.Weight = .semibold
    /// The first names of the people, in order. They stand whole or not at all.
    var peopleNames: [String] = []
    /// The folder name of the meeting, when it holds one.
    var folderText: String? = nil
    /// A word before the summary sentence, such as Last time. It stands only with its sentence.
    var secondaryLabel: String? = nil
    /// The summary sentence of a recorded meeting, or the last time words of a coming one.
    var secondaryText: String? = nil
    /// The open task count in words, such as "3 open tasks".
    var taskText: String? = nil
    /// The width of the time column of a split block, in unzoomed points. Every block of a day
    /// shares one width, so every title starts on one edge.
    var timeColumnWidth: CGFloat = 0
    /// The width of the trailing action slot of a split block, in unzoomed points. The slot
    /// stands in every row a host reserves it in, action or none, so the second column never
    /// moves when the action comes and goes.
    var actionReserveWidth: CGFloat = 0
    /// The colours of the block form, which draws nothing without them.
    var fill: TranscriberEventCardFill? = nil
    /// The lines of a block under its time, in the order they give way from the last.
    var details: [TranscriberEventCardDetail] = []
    /// The height the host gives a block, in unzoomed points.
    var availableHeight: CGFloat = 0
    /// The inks of a form. Nil takes the primary ink of the title and the row ink of the time.
    var titleInk: Color? = nil
    var timeInk: Color? = nil
    /// The tooltip of a line form, such as the title with its folder.
    var helpText: String? = nil
    /// Draws the hover plate without a pointer, for a gallery or a picture.
    var forceHover = false
    /// What VoiceOver reads for the card as one element.
    var accessibilityLabel: String? = nil
    /// The card's actions beside its default, such as its primary action read in words and a
    /// capture mode switch the card face has no room for.
    var accessibilityActions: [TranscriberEventCardAccessibilityAction] = []
    var onSelect: () -> Void = {}
    var onActivate: () -> Void = {}
    /// The spoken default, when a host separates it from the activated action a double click runs.
    var onAccessibilityActivate: (() -> Void)? = nil
    @State private var isHovering = false
    @State private var actionFrame: CGRect = .zero
    @FocusState private var cardFocused: Bool

    private static let hitSpace = "transcriber-event-card"

    /// The drawn card without its gestures and spoken actions.
    private var plate: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                Text(title)
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(titleInk ?? TranscriberTheme.textPrimary)
                    .transcriberCut(title)
                metaLine
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let action {
                actionButton(action)
            }
        }
        .padding(.leading, TranscriberTheme.spacing8)
        .padding(.trailing, TranscriberTheme.spacing4)
        .padding(.vertical, TranscriberTheme.spacing4)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(faceWithTint)
        .overlay(alignment: .leading) {
            // A card that carries a line colour keeps it at its leading edge,
            // as the line forms do, so the colour never stands alone here.
            if let lineColor {
                Rectangle()
                    .fill(lineColor)
                    .frame(width: rem(TranscriberEventCardMetrics.lineWidth))
                    .accessibilityHidden(true)
            }
        }
        .overlay(alignment: .bottomLeading) { lengthBar }
        // The bar is clipped with the face, so its square leading corner follows the
        // card's round corner instead of standing out at the lower left.
        .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerEventBlock))
        .overlay {
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerEventBlock)
                .strokeBorder(borderColor, lineWidth: TranscriberTheme.hairline)
        }
    }

    /// Whether the hover plate stands, from the pointer or from a forced picture state.
    private var showsHover: Bool { isHovering || forceHover }

    /// The ink of the title of a line form.
    private var lineTitleInk: Color { titleInk ?? TranscriberTheme.textPrimary }

    /// The ink of the time of a line form.
    private var lineTimeInk: Color { timeInk ?? TranscriberTheme.textRow }

    /// The type of the title of a line form.
    private var lineTitleFont: Font { titleFont ?? TranscriberTheme.captionSemibold() }

    /// The drawn face of a line form: clear at rest, a quiet plate under the pointer, and a
    /// stronger plate when chosen.
    private var lineFace: Color {
        if isSelected { return TranscriberTheme.surfaceSelected }
        if showsHover { return TranscriberTheme.surfacePrimary }
        return .clear
    }

    /// The card form keeps its plate and length bar. A line form takes its coloured line in
    /// place of both, under the same gestures and spoken actions.
    @ViewBuilder
    private var plateForForm: some View {
        switch form {
        case .card:
            plate
        case .grid, .row:
            linePlate
        case .block:
            blockPlate
        }
    }

    var body: some View {
        plateForForm
        .contentShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerEventBlock))
        .transcriberRowActivation(isSelected: isSelected, action: onActivate)
        .focused($cardFocused)
        .transcriberFocusRing(RoundedRectangle(cornerRadius: TranscriberTheme.cornerEventBlock),
                              isFocused: cardFocused, placement: .outside)
        .onChange(of: cardFocused) { _, focused in
            if focused { onSelect() }
        }
        .coordinateSpace(.named(Self.hitSpace))
        .onTapGesture(count: 2, perform: onActivate)
        .transcriberPointer()
        // The gesture runs beside the button inside the card, so the place of the click decides.
        // A click on the trailing action never counts as a click on the card.
        .simultaneousGesture(SpatialTapGesture().onEnded { value in
            if action == nil || !actionFrame.contains(value.location) { onSelect() }
        })
        .onHover { isHovering = $0 }
        .onChange(of: isHovering) { _, hovering in
            // A hidden action takes no clicks, so its last frame never stands.
            if !hovering { actionFrame = .zero }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel ?? title)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction(.default, onAccessibilityActivate ?? onActivate)
        .accessibilityActions {
            ForEach(accessibilityActions) { spoken in
                Button(spoken.title) { spoken.run() }
            }
        }
        // Over the whole block, so the room beside a title or an action answers too. It
        // follows the combined element, which would otherwise not carry it.
        .transcriberWholeHelp(blockHelp)
    }

    /// The tooltip of the block: its whole title, or the host's words for it, and then its time.
    /// A block too small for a line still gives both, so it stands at every size.
    private var blockHelp: String {
        [helpText ?? title, timeRangeText ?? startText].compactMap { $0 }.joined(separator: "\n")
    }

    /// The second line: the host's parts in order, each in its tone.
    private var metaLine: some View {
        HStack(spacing: TranscriberTheme.spacing2) {
            ForEach(Array(meta.enumerated()), id: \.offset) { _, part in
                Text(part.text)
                    .font(TranscriberTheme.metadata())
                    .monospacedDigit()
                    .foregroundStyle(part.tone.color)
                    .transcriberCut(part.text)
                    .fixedSize(horizontal: true, vertical: false)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// The bar along the foot with the event's true length. It starts at the card's leading edge
    /// and is clipped by the card's corners. No bar stands for an event without a length.
    @ViewBuilder
    private var lengthBar: some View {
        if let barWidth, barWidth > 0 {
            Rectangle()
                .fill(barTone.color)
                .frame(width: barWidth, height: rem(TranscriberEventCardMetrics.barHeight))
                .offset(x: -TranscriberTheme.hairline)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    private func actionButton(_ action: TranscriberEventCardAction) -> some View {
        // A line form takes the compact action, so a Join stands small beside its title. The
        // card form keeps its primary action at the regular size.
        let compact = form != .card
        let size: TranscriberControlSize = compact ? .compact : .regular
        return Button(action: action.run) {
            TranscriberButtonLabel(action.label, size: compact ? .compact : nil, leading: action.symbol,
                              sidePadding: form == .row ? TranscriberEventCardLineLayout.rowActionSidePadding : nil)
        }
        .buttonStyle(.transcriber(compact ? .secondary : .primary, size: size))
        // The button keeps its whole label while the title gives up its end.
        .fixedSize(horizontal: true, vertical: false)
        .transcriberHelp(action.help ?? action.label)
        // Hidden from VoiceOver: the card reads its action once, in words, among its actions.
        .accessibilityHidden(true)
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(Self.hitSpace)) } action: { frame in
            let outset = TranscriberButtonStyle.hitOutset(size: size, extendsHitArea: true)
            actionFrame = frame.insetBy(dx: -rem(outset), dy: -rem(outset))
        }
    }

    private var face: Color {
        if isSelected { return TranscriberTheme.surfaceSelected }
        if showsHover { return TranscriberTheme.backgroundHover }
        return TranscriberTheme.surfacePrimary
    }

    private var borderColor: Color {
        if tone == .live { return TranscriberTheme.recording.opacity(TranscriberTheme.liveBorderAlpha) }
        if isSelected { return TranscriberTheme.borderStrong }
        return TranscriberTheme.listBorder
    }

    private var faceTint: Color {
        switch tone {
        case .upcoming:
            return TranscriberTheme.upcoming.opacity(TranscriberTheme.upcomingWash)
        case .live:
            return TranscriberTheme.recording.opacity(TranscriberTheme.liveWash)
        case .recorded:
            return Color.clear
        }
    }

    /// The face with its state tint under the words.
    private var faceWithTint: some View {
        ZStack {
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerEventBlock).fill(face)
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerEventBlock).fill(faceTint)
        }
    }

    /// The corner a line form clips to. A grid block follows the card corner, a row the small one.
    private var lineCorner: CGFloat {
        form == .row ? TranscriberTheme.cornerSmall : TranscriberTheme.cornerEventBlock
    }

    /// One meeting line: its coloured line at the leading edge over its full height, its plate
    /// only on hover or choice, and its text at the top left.
    private var linePlate: some View {
        Group {
            switch form {
            case .row:
                rowContent()
            case .grid:
                if arrangement == .split {
                    splitContent()
                } else {
                    stackedContent()
                }
            case .card, .block:
                plate
            }
        }
        .background {
            RoundedRectangle(cornerRadius: lineCorner).fill(lineFace)
        }
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(lineColor ?? TranscriberTheme.textTertiary)
                .frame(width: rem(TranscriberEventCardMetrics.lineWidth))
                .accessibilityHidden(true)
        }
        .clipShape(RoundedRectangle(cornerRadius: lineCorner))
        .overlay {
            if isSelected {
                RoundedRectangle(cornerRadius: lineCorner)
                    .strokeBorder(TranscriberTheme.borderStrong, lineWidth: TranscriberTheme.hairline)
                    .allowsHitTesting(false)
            }
        }
        .interfaceFact("eventCard", element: title, text: title,
                       font: .systemFont(ofSize: TranscriberTheme.textSize(titleTextSize),
                                         weight: titleTextWeight),
                       textStep: TranscriberTextStep.named(points: titleTextSize) ?? .text13,
                       semantic: "name")
    }

    // MARK: Block form

    private var blockShape: RoundedRectangle { RoundedRectangle(cornerRadius: TranscriberTheme.cornerEventBlock) }

    /// The filled block: an opaque face, so a block that lies over another hides it, then the
    /// hue at its strength, the bar and the words.
    private var blockPlate: some View {
        let style = fill ?? TranscriberEventCardFill(hue: TranscriberTheme.textTertiary, strength: 0)
        let isNarrow = availableWidth < TranscriberEventCardBlockLayout.narrowWidth
        let size = isNarrow ? TranscriberStep.text11 : titleTextSize
        let inner = max(availableWidth - TranscriberEventCardMetrics.lineWidth
            - TranscriberEventCardBlockLayout.leadingInset - TranscriberEventCardBlockLayout.trailingInset, 0)
        let dotRoom = style.showsRecordDot ? TranscriberStep.glyph12 + TranscriberStep.space4 : 0
        let wanted = TranscriberEventCardLineLayout.fittedLines(
            title, availableWidth: max(inner - dotRoom, 0), maxLines: TranscriberEventCardBlockLayout.mostTitleLines,
            size: size, weight: titleTextWeight).count
        let plan = TranscriberEventCardBlockLayout.plan(
            height: availableHeight, wantedTitleLines: wanted, details: details.count, isNarrow: isNarrow)
        let actionWidth = action.map {
            TranscriberEventCardLineLayout.textWidth($0.label, size: TranscriberStep.text13, weight: .semibold)
                + 2 * TranscriberControlSize.compact.sidePadding + TranscriberStep.glyph14 + TranscriberStep.space6
        } ?? 0
        let wholeTitle = TranscriberEventCardLineLayout.textWidth(title, size: size, weight: titleTextWeight)
        // The action stands only where the whole title fits beside it. The panel offers it too.
        let showsAction = action != nil && wholeTitle + dotRoom + TranscriberStep.space8 + actionWidth <= inner
            && availableHeight >= TranscriberControlSize.compact.height + 2 * TranscriberStep.space2
        let textWidth = max(showsAction ? inner - actionWidth - TranscriberStep.space8 : inner, 0)
        let lines = TranscriberEventCardLineLayout.filledLines(
            title, availableWidth: max(textWidth - dotRoom, 0), maxLines: plan.titleLines,
            size: size, weight: titleTextWeight)
        return VStack(alignment: .leading, spacing: 0) {
            if plan.isOneLine {
                blockOneLine(style, room: textWidth - dotRoom)
            } else {
                HStack(alignment: .top, spacing: TranscriberTheme.spacing4) {
                    if style.showsRecordDot { recordDot }
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                            blockTitle(style, line, isNarrow: isNarrow)
                        }
                    }
                }
                if plan.showsTime, let time = timeTextFormed(in: textWidth) {
                    blockTime(style, time)
                }
                ForEach(Array(details.prefix(plan.detailLines).enumerated()), id: \.offset) { _, detail in
                    blockDetail(style, detail, width: textWidth)
                }
            }
        }
        .padding(.leading, rem(TranscriberEventCardMetrics.lineWidth + TranscriberEventCardBlockLayout.leadingInset))
        .padding(.trailing, rem(TranscriberEventCardBlockLayout.trailingInset))
        .padding(.top, rem(TranscriberEventCardBlockLayout.topInset))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background {
            ZStack {
                blockShape.fill(TranscriberTheme.backgroundBase)
                blockShape.fill(style.hue.opacity(style.strength))
                if showsHover { blockShape.fill(TranscriberTheme.textPrimary.opacity(TranscriberTheme.opacityFaint)) }
            }
        }
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(style.hue.opacity(style.barStrength))
                .frame(width: rem(TranscriberEventCardMetrics.lineWidth))
                .accessibilityHidden(true)
        }
        .overlay(alignment: .bottomTrailing) {
            if style.showsRecordedMark, availableHeight - plan.used >= TranscriberStep.glyph14 {
                TranscriberIcon(.waveform, size: TranscriberTheme.glyphMicro)
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .padding(TranscriberTheme.spacing4)
                    .accessibilityHidden(true)
            }
        }
        .overlay(alignment: .topTrailing) {
            if showsAction, let action {
                actionButton(action)
                    .padding(.top, TranscriberTheme.spacing6)
                    .padding(.trailing, TranscriberTheme.spacing8)
            }
        }
        .clipShape(blockShape)
        .overlay {
            // At rest the edge is the page's own colour, which parts a block from the one under it.
            blockShape.strokeBorder(
                isSelected ? TranscriberTheme.textPrimary
                    : style.isOutlined ? style.hue : TranscriberTheme.backgroundBase,
                lineWidth: isSelected ? TranscriberTheme.strokeStrong : TranscriberTheme.hairline)
                .allowsHitTesting(false)
        }
        .interfaceFact("eventCard", element: title, text: title,
                       font: .systemFont(ofSize: TranscriberTheme.textSize(size), weight: titleTextWeight),
                       textStep: TranscriberTextStep.named(points: size) ?? .text13,
                       semantic: "name")
    }

    private var recordDot: some View {
        TranscriberIcon(.record, size: TranscriberTheme.glyphMicro)
            .foregroundStyle(TranscriberEventCardMetaTone.live.color)
            .frame(height: rem(TranscriberEventCardBlockLayout.titleLine))
            .accessibilityHidden(true)
    }

    private func blockTitle(_ style: TranscriberEventCardFill, _ line: String, isNarrow: Bool) -> some View {
        Text(line)
            .font(isNarrow ? TranscriberTheme.metadata().weight(.semibold) : lineTitleFont)
            .strikethrough(style.isStruck)
            .foregroundStyle(style.titleInk)
            .transcriberCut(line)
            .frame(height: rem(isNarrow ? TranscriberEventCardBlockLayout.smallLine : TranscriberEventCardBlockLayout.titleLine))
    }

    private func blockTime(_ style: TranscriberEventCardFill, _ time: String) -> some View {
        Text(time)
            .font(TranscriberTheme.metadata())
            .monospacedDigit()
            .foregroundStyle(style.detailInk)
            .transcriberCut(time)
            .fixedSize()
            .frame(height: rem(TranscriberEventCardBlockLayout.timeLine))
    }

    /// A block too low for a second line: the title in the small type, cut at the last letter that
    /// fits, and the start where the whole title and the start both fit.
    private func blockOneLine(_ style: TranscriberEventCardFill, room: CGFloat) -> some View {
        let size = TranscriberStep.text11
        let start = startText.flatMap { text -> String? in
            let need = TranscriberEventCardLineLayout.textWidth(title, size: size, weight: titleTextWeight)
                + TranscriberStep.space6 + TranscriberEventCardLineLayout.textWidth(text, size: size, weight: .medium)
            return need <= room ? text : nil
        }
        let line = TranscriberEventCardLineLayout.rowTitle(
            title, availableWidth: max(room, 1), size: size, weight: titleTextWeight) ?? ""
        return HStack(alignment: .center, spacing: TranscriberTheme.spacing6) {
            if style.showsRecordDot { recordDot }
            Text(line)
                .font(TranscriberTheme.metadata().weight(.semibold))
                .strikethrough(style.isStruck)
                .foregroundStyle(style.titleInk)
                .transcriberCut(line)
            if let start { blockTime(style, start) }
        }
        .frame(height: rem(TranscriberEventCardBlockLayout.smallLine))
    }

    private func blockDetail(_ style: TranscriberEventCardFill, _ detail: TranscriberEventCardDetail,
                             width: CGFloat) -> some View {
        let iconRoom = detail.symbol == nil ? 0 : TranscriberStep.glyph12 + TranscriberStep.space4
        let fitted = TranscriberEventCardLineLayout.fittedLines(
            detail.text, availableWidth: max(width - iconRoom, 0), maxLines: 1,
            size: TranscriberStep.text13, weight: .regular).first ?? ""
        return HStack(spacing: TranscriberTheme.spacing4) {
            if let symbol = detail.symbol {
                TranscriberIcon(symbol, size: TranscriberTheme.glyphMicro)
                    .foregroundStyle(style.detailInk)
                    .accessibilityHidden(true)
            }
            Text(fitted)
                .font(TranscriberTheme.caption())
                .foregroundStyle(detail.isLive ? TranscriberEventCardMetaTone.live.color : style.detailInk)
                .transcriberCut(fitted)
        }
        .frame(height: rem(TranscriberEventCardBlockLayout.detailLine))
    }

    /// The time text that stands in a manual room, range first and start second.
    private func timeTextFormed(in width: CGFloat) -> String? {
        switch TranscriberEventCardLineLayout.timeForm(range: timeRangeText, start: startText, availableWidth: width) {
        case .range: return timeRangeText
        case .start: return startText
        case .none: return nil
        }
    }

    /// The time text that stands on a short line, where the whole title decides the range.
    private func shortTimeTextFormed(in width: CGFloat) -> String? {
        switch TranscriberEventCardLineLayout.shortLineTimeForm(
            range: timeRangeText, start: startText, title: title, availableWidth: width,
            titleSize: titleTextSize, titleWeight: titleTextWeight) {
        case .range: return timeRangeText
        case .start: return startText
        case .none: return nil
        }
    }

    private func timeText(_ text: String) -> some View {
        Text(text)
            .font(TranscriberTheme.metadata())
            .monospacedDigit()
            .foregroundStyle(lineTimeInk)
            .transcriberCut(text)
            .fixedSize(horizontal: true, vertical: false)
    }

    /// The title lines that stand whole in the room given.
    private func titleLinesView(_ lines: [String]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                Text(line)
                    .font(lineTitleFont)
                    .foregroundStyle(lineTitleInk)
                    .transcriberCut(line)
                    .interfaceFact("eventTitle", element: title, text: title,
                                   font: .systemFont(ofSize: TranscriberTheme.textSize(titleTextSize),
                                                     weight: titleTextWeight),
                                   textStep: TranscriberTextStep.named(points: titleTextSize) ?? .text13,
                                   semantic: "name", clipped: line != title)
            }
        }
    }

    /// One labelled line of a grid block, its icon and its words standing whole.
    private func labelledLine(_ symbol: TranscriberPhosphorName, _ text: String, topGap: Bool = false) -> some View {
        HStack(spacing: TranscriberTheme.spacing4) {
            TranscriberIcon(symbol, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textTertiary)
                .accessibilityHidden(true)
            Text(text)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .transcriberCut(text)
        }
        .padding(.top, topGap ? TranscriberTheme.spacing4 : 0)
    }

    /// The people names that stand whole beside their icon in the room given.
    private func fittedPeople(width: CGFloat) -> String? {
        let room = width - TranscriberStep.glyph14 - TranscriberStep.space4
        guard room > 0 else { return nil }
        return TranscriberEventCardLineLayout.fittedNames(peopleNames, availableWidth: room)
    }

    /// The folder name fitted between words to one line in the room given.
    private func fittedFolder(width: CGFloat) -> String? {
        guard let folderText else { return nil }
        let room = width - TranscriberStep.glyph14 - TranscriberStep.space4
        guard room > 0 else { return nil }
        let lines = TranscriberEventCardLineLayout.fittedLines(
            folderText, availableWidth: room, maxLines: 1,
            size: TranscriberStep.text13, weight: .regular)
        return lines.first
    }

    private func stackedContent() -> some View {
        let innerWidth = availableWidth > 0
            ? max(availableWidth - 2 * TranscriberEventCardLineLayout.lineTextGap, 0) : 0
        let time = textLevel == .short
            ? shortTimeTextFormed(in: innerWidth)
            : timeTextFormed(in: innerWidth)
        let timeWidth = time.map {
            TranscriberEventCardLineLayout.textWidth($0, size: TranscriberStep.text11, weight: .medium)
        } ?? 0
        let titleRoom = textLevel == .short && time != nil
            ? max(innerWidth - timeWidth - TranscriberStep.space6, 0) : innerWidth
        let lines = TranscriberEventCardLineLayout.fittedLines(
            title, availableWidth: titleRoom, maxLines: max(titleLines, 1),
            size: titleTextSize, weight: titleTextWeight)
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
            if textLevel == .short {
                HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing6) {
                    if let time { timeText(time) }
                    titleLinesView(lines)
                }
            } else {
                if let time { timeText(time) }
                titleLinesView(lines)
                if textLevel == .tall {
                    if let people = fittedPeople(width: innerWidth) {
                        labelledLine(.users, people, topGap: true)
                    }
                    if let folder = fittedFolder(width: innerWidth) {
                        labelledLine(.folderSimple, folder)
                    }
                }
            }
        }
        .padding(.horizontal, TranscriberTheme.spacing8)
        .padding(.top, TranscriberTheme.spacing4)
        .padding(.bottom, TranscriberTheme.spacing2)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .clipped()
    }

    private func splitContent() -> some View {
        let horizontal = TranscriberStep.space12 * 2
        let textArea = availableWidth > 0
            ? max(availableWidth - horizontal - actionReserveWidth, 0) : 0
        let leftWidth = textArea * TranscriberEventCardMetrics.splitLeftShare
        let rightWidth = max(textArea - leftWidth - TranscriberStep.space8, 0)
        return HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
            splitLeft(width: leftWidth)
                .frame(width: rem(leftWidth), alignment: .leading)
                .clipped()
            splitRight(width: rightWidth)
                .frame(maxWidth: .infinity, alignment: .leading)
                .clipped()
        }
        .padding(.horizontal, TranscriberTheme.spacing12)
        .padding(.top, TranscriberTheme.spacing6)
        .padding(.bottom, TranscriberTheme.spacing2)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .overlay(alignment: .trailing) {
            if let action {
                actionButton(action)
                    .padding(.trailing, TranscriberTheme.spacing12)
            }
        }
        .clipped()
    }

    private func splitLeft(width: CGFloat) -> some View {
        // The shared time column stands while the title keeps its first word beside it. A
        // block too narrow for both shrinks the column to the time that stands, then to the
        // start time, then drops it, so the title never stands under the second column.
        let firstWord = title.split(whereSeparator: \.isWhitespace).first.map(String.init) ?? title
        let firstWordWidth = TranscriberEventCardLineLayout.textWidth(
            firstWord, size: titleTextSize, weight: titleTextWeight)
        let ellipsisWidth = TranscriberEventCardLineLayout.textWidth(
            "…", size: titleTextSize, weight: titleTextWeight)
        var column = timeColumnWidth
        var time = timeTextFormed(in: column)
        if column > 0, let stood = time {
            let firstRoomNeeded = firstWordWidth + ellipsisWidth
            func timeWidth(_ text: String) -> CGFloat {
                TranscriberEventCardLineLayout.textWidth(
                    text, size: TranscriberStep.text11, weight: .medium)
            }
            if width - column - TranscriberStep.space16 < firstRoomNeeded {
                column = timeWidth(stood)
                if width - column - TranscriberStep.space16 < firstRoomNeeded {
                    if let startText, startText != stood {
                        let startWidth = timeWidth(startText)
                        if width - startWidth - TranscriberStep.space16 >= firstRoomNeeded {
                            time = startText
                            column = startWidth
                        } else {
                            time = nil
                            column = 0
                        }
                    } else {
                        time = nil
                        column = 0
                    }
                }
            }
        }
        if time == nil {
            column = 0
        }
        let titleRoom = column > 0 ? max(width - column - TranscriberStep.space16, 0) : width
        let lines = TranscriberEventCardLineLayout.fittedLines(
            title, availableWidth: titleRoom, maxLines: max(titleLines, 1),
            size: titleTextSize, weight: titleTextWeight)
        return Group {
            if textLevel == .short {
                let titleWidth = TranscriberEventCardLineLayout.textWidth(
                    lines.first ?? "", size: titleTextSize, weight: titleTextWeight)
                let peopleRoom = titleRoom - titleWidth
                    - TranscriberStep.space16 - TranscriberStep.glyph14 - TranscriberStep.space4
                let people = peopleRoom > 0
                    ? TranscriberEventCardLineLayout.fittedNames(peopleNames, availableWidth: peopleRoom)
                    : nil
                HStack(alignment: .center, spacing: TranscriberTheme.spacing16) {
                    splitTime(time, columnWidth: column)
                    titleLinesView(lines)
                    if let people {
                        HStack(spacing: TranscriberTheme.spacing4) {
                            TranscriberIcon(.users, size: TranscriberTheme.glyphSmall)
                                .foregroundStyle(TranscriberTheme.textTertiary)
                                .accessibilityHidden(true)
                            Text(people)
                                .font(TranscriberTheme.caption())
                                .foregroundStyle(TranscriberTheme.textTertiary)
                                .transcriberCut(people)
                        }
                    }
                }
            } else {
                HStack(alignment: .center, spacing: TranscriberTheme.spacing16) {
                    splitTime(time, columnWidth: column)
                    VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                        titleLinesView(lines)
                        if let people = fittedPeople(width: titleRoom) {
                            labelledLine(.users, people)
                        }
                        if textLevel == .tall, let folder = fittedFolder(width: titleRoom) {
                            labelledLine(.folderSimple, folder)
                        }
                    }
                }
            }
        }
    }

    /// The time of a split block in its shared column. An empty column stands when no time fits,
    /// so the titles of the day keep their edge.
    private func splitTime(_ time: String?, columnWidth: CGFloat) -> some View {
        Group {
            if let time {
                timeText(time)
            } else {
                Color.clear
            }
        }
        .frame(width: columnWidth > 0 ? rem(columnWidth) : nil, alignment: .leading)
    }

    private func splitRight(width: CGFloat) -> some View {
        Group {
            if textLevel == .short {
                splitRightShort(width: width)
            } else {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                    if let secondaryText {
                        summaryRow(secondaryText, width: width)
                    }
                    if let taskText {
                        let suffix = textLevel == .medium ? folderText.map { " · \($0)" } ?? "" : ""
                        let room = width - TranscriberStep.glyph14 - TranscriberStep.space4
                        if room > 0 {
                            let line = TranscriberEventCardLineLayout.fittedLines(
                                taskText + suffix,
                                availableWidth: room,
                                maxLines: 1, size: TranscriberStep.text13, weight: .regular).first ?? ""
                            if !line.isEmpty {
                                labelledLine(.checkSquare, line)
                            }
                        }
                    } else if textLevel == .medium, let folder = fittedFolder(width: width) {
                        labelledLine(.folderSimple, folder)
                    }
                }
            }
        }
    }

    /// The summary sentence with its word before it, fitted between words to one line.
    private func summaryRow(_ text: String, width: CGFloat) -> some View {
        let labelWidth = secondaryLabel.map {
            TranscriberEventCardLineLayout.textWidth($0, size: TranscriberStep.text13, weight: .regular)
                + TranscriberStep.space6
        } ?? 0
        let room = width - labelWidth
        let fitted = room > 0 ? TranscriberEventCardLineLayout.fittedLines(
            text, availableWidth: room, maxLines: 1,
            size: TranscriberStep.text13, weight: .regular).first ?? "" : ""
        return HStack(spacing: TranscriberTheme.spacing6) {
            if let secondaryLabel {
                Text(secondaryLabel)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .transcriberCut(secondaryLabel)
                    .fixedSize(horizontal: true, vertical: false)
            }
            Text(fitted)
                .font(TranscriberTheme.caption())
                .foregroundStyle(lineTimeInk)
                .transcriberCut(fitted)
                .transcriberHelp(fitted == text ? blockHelp : blockHelp + "\n" + text)
        }
    }

    /// The one line of a short split block: its summary words, its task count and its folder,
    /// each standing whole while the room lasts.
    private func splitRightShort(width: CGFloat) -> some View {
        var pieces: [(text: String, ink: Color)] = []
        if let secondaryLabel, secondaryText != nil {
            pieces.append((secondaryLabel, TranscriberTheme.textTertiary))
        }
        if let secondaryText {
            pieces.append((secondaryText, lineTimeInk))
        }
        if let taskText {
            pieces.append((taskText, TranscriberTheme.textTertiary))
        }
        if let folderText {
            pieces.append((folderText, TranscriberTheme.textTertiary))
        }
        var shown: [(text: String, ink: Color)] = []
        var remaining = width
        for piece in pieces {
            guard remaining > 0 else { break }
            let separator = shown.isEmpty ? 0 : 2 * TranscriberStep.space4
                + TranscriberEventCardLineLayout.textWidth("·", size: TranscriberStep.text13, weight: .regular)
            let room = remaining - separator
            guard room > 0 else { break }
            let fitted = TranscriberEventCardLineLayout.fittedLines(
                piece.text, availableWidth: room, maxLines: 1,
                size: TranscriberStep.text13, weight: .regular).first ?? ""
            guard !fitted.isEmpty else { break }
            shown.append((fitted, piece.ink))
            remaining -= separator + TranscriberEventCardLineLayout.textWidth(
                fitted, size: TranscriberStep.text13, weight: .regular)
            if fitted != piece.text { break }
        }
        return HStack(spacing: TranscriberTheme.spacing4) {
            ForEach(Array(shown.enumerated()), id: \.offset) { index, piece in
                if index > 0 {
                    Text("·")
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .transcriberCut("·")
                }
                Text(piece.text)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(piece.ink)
                    .transcriberCut(piece.text)
            }
        }
    }

    private func rowContent() -> some View {
        // The room is decided once, so the pointer brings the action without
        // moving or shortening the title.
        let layout = TranscriberEventCardLineLayout.rowLayout(
            title: title, startText: startText, actionLabel: action?.label,
            showsGlyph: action?.symbol != nil, availableWidth: availableWidth,
            titleSize: titleTextSize, titleWeight: titleTextWeight)
        let showsAction = action != nil && !layout.actionOverlays
            && (layout.showsActionAtRest || showsHover)
        let lines = layout.shownTitle.map { [$0] } ?? []
        return HStack(alignment: .center, spacing: 0) {
            if layout.showsTime, let startText {
                Text(startText)
                    .font(TranscriberTheme.metadata())
                    .monospacedDigit()
                    .foregroundStyle(lineTimeInk)
                    .frame(minWidth: rem(TranscriberStep.space32), alignment: .trailing)
                    .fixedSize(horizontal: true, vertical: false)
                    .transcriberCut(startText)
                    .padding(.trailing, rem(TranscriberStep.space6))
            }
            titleLinesView(lines)
            Spacer(minLength: 0)
            if showsAction, let action {
                actionButton(action)
            }
        }
        .padding(.leading, rem(TranscriberEventCardLineLayout.lineTextGap))
        .padding(.trailing, rem(action == nil ? TranscriberEventCardLineLayout.plainRowTrailingInset
                                : TranscriberEventCardLineLayout.rowTrailingInset))
        .padding(.vertical, TranscriberTheme.spacing2)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .trailing) {
            // Where the whole title and the action do not stand together, the
            // action lies over the row end under the pointer, on the row's plate.
            if layout.actionOverlays, showsHover, let action {
                actionButton(action)
                    .background(lineFace)
                    .padding(.trailing, rem(TranscriberEventCardLineLayout.rowTrailingInset))
            }
        }
        .clipped()
    }
}
