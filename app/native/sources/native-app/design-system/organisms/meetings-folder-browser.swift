// ───────────────────────────────────────────────────────────────
// MODULE: Meetings Folder Browser
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The folder tile and summary of the preview pane, the meeting glyph, the one-row header path
// bar whose parts open their places and the place row of the empty library. The rules behind
// them live in meetings-list-layout.swift.
// MARK: - 1. IMPORTS
import SwiftUI
import TranscriberCore

// MARK: - 2. TILE PLATE
/// The plate a tile's media draws on, kept on the tile state so every tile lifts and selects the
/// same way.
extension TranscriberTileState {
    var plateFill: Color {
        switch self {
        case .rest: return TranscriberTheme.backgroundRaised
        case .hover: return TranscriberTheme.backgroundHover
        case .selected: return TranscriberTheme.surfaceSelected
        }
    }

    var plateEdge: Color {
        switch self {
        case .rest: return TranscriberTheme.textPrimary.opacity(TranscriberTheme.opacitySubtle)
        case .hover: return TranscriberTheme.surfaceBorder
        case .selected: return TranscriberTheme.borderStrong
        }
    }
}

// MARK: - 3. FOLDER TILE
/// The round-four timeline tile: a flat raised plate with a hairline edge whose lower half is an
/// eight-week timeline of the folder's meetings, one thin bar per meeting at its date, its height
/// the meeting's length, the newest bar in Mist. The semantic zoom picks the tier from the
/// unzoomed width: small under 64, medium 64 to 119, large 120 and up. Empty is an unfilled plate
/// with a dashed edge and "Empty" from medium up; Unfiled keeps the filled plate with a dashed
/// edge.
struct FolderTile: View {
    let summary: FolderSummary
    /// The tile's width at 100 percent zoom: 48, 96 or 144. The tier is read from this.
    let width: CGFloat
    var state: TranscriberTileState = .rest

    private var tier: FolderTileTier { FolderTileTier(unzoomedWidth: width) }
    private var isEmpty: Bool { summary.isEmpty }
    private var radius: CGFloat { Self.radius(width: width) }
    /// The plate's corner at an unzoomed `width`, for the ring of an open menu around it.
    static func radius(width: CGFloat) -> CGFloat {
        switch FolderTileTier(unzoomedWidth: width) {
        case .small: return TranscriberTheme.cornerSmall
        case .medium: return TranscriberTheme.cornerMedium
        case .large: return TranscriberTheme.cornerLarge
        }
    }
    private var pad: CGFloat {
        switch tier {
        case .small: return FolderBrowserViewMetrics.tilePadSmall
        case .medium: return FolderBrowserViewMetrics.tilePadMedium
        case .large: return FolderBrowserViewMetrics.tilePadLarge
        }
    }
    private var barWidth: CGFloat {
        switch tier {
        case .small: return FolderBrowserViewMetrics.tileBarSmall
        case .medium: return FolderBrowserViewMetrics.tileBarMedium
        case .large: return FolderBrowserViewMetrics.tileBarLarge
        }
    }
    private var baseY: CGFloat { drawnHeight - pad - (tier == .large ? FolderBrowserViewMetrics.tileMonthBand : 0) }
    private var topY: CGFloat { drawnHeight * (tier == .small ? 0.30 : 0.42) }
    private var drawnWidth: CGFloat { rem(width) }
    private var drawnHeight: CGFloat { drawnWidth * Self.heightRatio }
    /// A tile's height over its width.
    nonisolated static let heightRatio: CGFloat = 0.78

    private var plateFill: Color { isEmpty ? .clear : state.plateFill }

    private var plateEdge: Color {
        if isEmpty {
            return state == .selected ? TranscriberTheme.borderStrong : TranscriberTheme.surfaceBorder
        }
        return state.plateEdge
    }

    var body: some View {
        let w = drawnWidth
        let h = drawnHeight
        ZStack {
            plate(w: w, h: h)
            if !isEmpty {
                timeline(w: w, h: h)
                topLabels(w: w, h: h)
                if tier == .large { monthLabels(w: w, h: h) }
            }
        }
        .frame(width: w, height: h)
        .accessibilityHidden(true)
    }

    private func plate(w: CGFloat, h: CGFloat) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius)
        return ZStack {
            if !isEmpty {
                shape.fill(plateFill)
            }
            if isEmpty || summary.isUnfiled {
                shape.strokeBorder(plateEdge, style: StrokeStyle(
                    lineWidth: TranscriberTheme.hairline, dash: [FolderBrowserViewMetrics.tileDash, FolderBrowserViewMetrics.tileDashGap]))
            } else {
                shape.strokeBorder(plateEdge, lineWidth: TranscriberTheme.hairline)
            }
        }
        .frame(width: w, height: h)
    }

    private func timeline(w: CGFloat, h: CGFloat) -> some View {
        let axisBase = baseY
        let top = topY
        let padding = pad
        let bar = barWidth
        let spans = summary.recentMeetings
        let windowStart = summary.timelineWindow.start
        let windowDuration = max(summary.timelineWindow.duration, 1)
        return Canvas { context, _ in
            var axis = Path()
            axis.move(to: CGPoint(x: padding, y: axisBase))
            axis.addLine(to: CGPoint(x: w - padding, y: axisBase))
            context.stroke(axis, with: .color(TranscriberTheme.textPrimary.opacity(TranscriberTheme.opacitySubtle)), lineWidth: TranscriberTheme.hairline)
            let span = max(w - 2 * padding, 1)
            let maxHeight = max(axisBase - top, 0)
            let newest = FolderSummaryLogic.newestSpanIndex(spans)
            for (index, meeting) in spans.enumerated() {
                let fraction = min(max(meeting.start.timeIntervalSince(windowStart) / windowDuration, 0), 1)
                let x = padding + span * fraction
                let barHeight = max(FolderBrowserViewMetrics.tileShortestBar, maxHeight * min(1, meeting.duration / 3_600))
                let rect = CGRect(x: x - bar / 2, y: axisBase - barHeight, width: bar, height: barHeight)
                let color = index == newest
                    ? TranscriberTheme.accent
                    : TranscriberTheme.textPrimary.opacity(TranscriberTheme.opacityMedium)
                context.fill(Path(roundedRect: rect, cornerRadius: bar / 2), with: .color(color))
            }
        }
        .frame(width: w, height: h)
        .allowsHitTesting(false)
    }

    private func topLabels(w: CGFloat, h: CGFloat) -> some View {
        let newest = summary.newestMeetings.first
        let now = summary.timelineWindow.end
        return HStack(alignment: .top, spacing: 0) {
            if tier != .small, let newest {
                Text(FolderBrowserLogic.shortDate(newest.date, now: now))
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .transcriberCut(FolderBrowserLogic.shortDate(newest.date, now: now))
            }
            Spacer(minLength: 0)
            if tier == .large, let newest, let length = MeetingsListFormatting.recordingLength(newest.duration) {
                Text(length)
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .monospacedDigit()
                    .transcriberCut(length)
            }
        }
        .padding(.horizontal, pad)
        .padding(.top, pad)
        .frame(width: w, height: h, alignment: .top)
        .allowsHitTesting(false)
    }

    private func monthLabels(w: CGFloat, h: CGFloat) -> some View {
        let span = max(w - 2 * pad, 1)
        // Each name sits under the middle of its month, held a short name's half width inside
        // the padding so the current month never runs into the plate's rounded edge.
        let inset = pad + FolderBrowserViewMetrics.monthNameHalfWidth
        let marks = FolderSummaryLogic.monthMarks(window: summary.timelineWindow)
        return ZStack(alignment: .topLeading) {
            ForEach(Array(marks.enumerated()), id: \.offset) { pair in
                Text(pair.element.label)
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .position(x: min(max(pad + span * pair.element.fraction, inset), w - inset), y: baseY + FolderBrowserViewMetrics.monthNameDrop)
            }
        }
        .frame(width: w, height: h)
        .allowsHitTesting(false)
    }
}

// MARK: - 4. FOLDER SUMMARY PANE
/// The folder variant of the preview pane: the folder's large tile above its name, its facts and
/// its newest three meetings.
struct FolderSummaryDetail: View {
    let summary: FolderSummary
    let now: Date
    /// Names a place that is not a folder, such as All meetings, in place of Folder or Unfiled.
    var kindLabel: String? = nil
    var onOpenMeeting: ((Int64) -> Void)? = nil

    private var subtitle: String {
        let kind = kindLabel ?? (summary.isUnfiled ? "Unfiled" : "Folder")
        return "\(kind), \(summary.isEmpty ? "Empty" : FolderBrowserLogic.countLabel(summary.count))"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                FolderTile(summary: summary, width: 144, state: .rest)
                    .padding(.bottom, TranscriberTheme.spacing12)
                Text(summary.name)
                    .font(TranscriberTheme.paneTitle())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(subtitle)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .padding(.top, FolderBrowserViewMetrics.subtitleTopInset)
                facts
                    .padding(.top, FolderBrowserViewMetrics.sectionSpacing)
                Text(kindLabel == nil ? "Newest in this folder" : "Newest meetings")
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .padding(.top, FolderBrowserViewMetrics.sectionSpacing)
                    .padding(.bottom, TranscriberTheme.spacing4)
                if summary.newestMeetings.isEmpty {
                    Text("No meetings yet.")
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                } else {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(summary.newestMeetings, id: \.id) { latest in
                            newestRow(latest)
                        }
                    }
                }
            }
            .padding(.horizontal, FolderBrowserViewMetrics.paneHorizontalInset)
            .padding(.top, TranscriberTheme.spacing16)
            .padding(.bottom, TranscriberTheme.spacing16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(TranscriberTheme.backgroundBase)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Details")
    }

    private var facts: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing6) {
            factRow("Last meeting") {
                Text(summary.newestDate.map { FolderBrowserLogic.shortDate($0, now: now) } ?? "No meetings")
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textSecondary)
            }
            factRow("Recorded") {
                Text(FolderBrowserLogic.recordedLabel(summary.totalDuration) ?? "0m")
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .monospacedDigit()
            }
            factRow("People") {
                peopleView
            }
        }
        .padding(.vertical, TranscriberTheme.spacing12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .top) { Rectangle().fill(TranscriberTheme.listHairline).frame(height: 1) }
        .overlay(alignment: .bottom) { Rectangle().fill(TranscriberTheme.listHairline).frame(height: 1) }
    }

    private func factRow<Value: View>(_ label: String, @ViewBuilder value: () -> Value) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: FolderBrowserViewMetrics.factLabelSpacing) {
            Text(label)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .frame(width: FolderBrowserViewMetrics.factLabelWidth, alignment: .leading)
            value()
        }
        .padding(.vertical, FolderBrowserViewMetrics.factRowVerticalInset)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var peopleView: some View {
        if summary.people.isEmpty {
            Text("No one added")
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textSecondary)
        } else {
            // The narrow preview has room for one face less before the count would wrap.
            ViewThatFits(in: .horizontal) {
                faces(4)
                faces(3)
            }
            .transcriberHelp(summary.people.joined(separator: "\n"))
            .accessibilityLabel(summary.people.joined(separator: ", "))
        }
    }

    private func faces(_ limit: Int) -> some View {
        let extra = summary.people.count - limit
        return HStack(spacing: TranscriberTheme.spacing4) {
            ForEach(summary.people.prefix(limit), id: \.self) { person in
                TranscriberAvatar(name: person)
            }
            if extra > 0 {
                Text("+\(extra)")
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .fixedSize()
                    .padding(.leading, TranscriberTheme.spacing4)
            }
        }
    }

    /// The word of a meeting's state, which the row's glyph alone would not say aloud.
    private func stateWord(_ glyph: TranscriberListIcon) -> String? {
        if case .status(_, _, let label) = glyph, !label.isEmpty { return label }
        return nil
    }

    @ViewBuilder
    private func newestRow(_ latest: FolderLatestMeeting) -> some View {
        let content = HStack(spacing: TranscriberTheme.spacing8) {
            FolderMeetingGlyph(glyph: latest.glyph)
                .frame(width: FolderBrowserViewMetrics.glyphSlot)
            Text(latest.title)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .transcriberCut(latest.title)
            Spacer(minLength: TranscriberTheme.spacing8)
            Text(FolderBrowserLogic.shortDate(latest.date, now: now))
                .font(TranscriberTheme.metadata())
                .foregroundStyle(TranscriberTheme.textLabel)
                .transcriberCut(FolderBrowserLogic.shortDate(latest.date, now: now))
        }
        .frame(height: TranscriberTheme.controlHeight)
        if let onOpenMeeting {
            Button { onOpenMeeting(latest.id) } label: { content }
                .buttonStyle(.transcriberPlain)
                .accessibilityLabel([latest.title, stateWord(latest.glyph),
                                     FolderBrowserLogic.shortDate(latest.date, now: now)]
                    .compactMap { $0 }.joined(separator: ", "))
                .accessibilityHint("Open meeting")
        } else {
            content
        }
    }
}

// MARK: - 5. MEETING GLYPH
/// The glyph before a meeting listed by name: the quiet waveform, or the glyph of its state in the
/// state's hue, which VoiceOver reads by its word.
private struct FolderMeetingGlyph: View {
    let glyph: TranscriberListIcon

    var body: some View {
        if case .status(let symbol, let tone, let label) = glyph {
            TranscriberStoredIcon(symbol: symbol, size: TranscriberTheme.glyphSmall,
                                  label: label.isEmpty ? nil : label)
                .foregroundStyle(tone == .neutral ? TranscriberTheme.textLabel : tone.ink)
        } else {
            TranscriberIcon(.waveform, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textTertiary)
                .accessibilityHidden(true)
        }
    }
}

// MARK: - 6. FOLDER BROWSER VIEW METRICS
/// Unzoomed point lengths for the folder tiles, the preview pane and its fact rows.
/// The theme applies the window zoom when it reads a length.
private enum FolderBrowserViewMetrics {
    static var tileLabelVerticalInset: CGFloat { rem(1) }
    static var tileLabelCorner: CGFloat { rem(5) }
    static var subtitleTopInset: CGFloat { TranscriberTheme.spacing3 }
    static var sectionSpacing: CGFloat { TranscriberTheme.spacing14 }
    static var paneHorizontalInset: CGFloat { rem(18) }
    static var factLabelSpacing: CGFloat { TranscriberTheme.spacing10 }
    static var factRowVerticalInset: CGFloat { rem(1.75) }
    static var tilePadSmall: CGFloat { rem(5) }
    static var tilePadMedium: CGFloat { rem(9) }
    static var tilePadLarge: CGFloat { rem(12) }
    static var tileBarSmall: CGFloat { rem(1.2) }
    static var tileBarMedium: CGFloat { rem(1.6) }
    static var tileBarLarge: CGFloat { rem(2) }
    static var tileShortestBar: CGFloat { rem(2) }
    /// The band under the timeline of a large tile that holds the month names.
    static var tileMonthBand: CGFloat { rem(12) }
    static var tileDash: CGFloat { rem(4) }
    static var tileDashGap: CGFloat { rem(TranscriberStep.space3) }
    /// Half the width of a short month name, and how far under the axis its middle stands.
    static var monthNameHalfWidth: CGFloat { rem(11) }
    static var monthNameDrop: CGFloat { rem(7) }
    static var factLabelWidth: CGFloat { rem(80) }
    /// The leading glyph slot of a newest meeting, and the wider one of the list.
    static var glyphSlot: CGFloat { rem(TranscriberStep.glyph14) }
    static var listGlyphSlot: CGFloat { rem(TranscriberStep.glyph16) }
}

