// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Token Catalog
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
//
// Section Index:
// 1. PRIMITIVES        2. COLOR ROLES       3. OPACITY ROLES
// 4. SPACING           5. RADII             6. SIZES
// 7. LAYOUT            8. SETUP             9. CHAT
// 10. MARKDOWN         11. SIZE LADDER      12. FLUID LENGTHS
// 13. PAGE GRID        14. ELEVATION        15. OVERLAY MOTION
// 16. EASING           17. ARTWORK          18. TYPE
// 19. CHROME MOTION    20. CHART            21. STROKES
// 22. LAYERS           23. WINDOW LEVELS    24. PLAIN STEPS
// 25. PRINTED PAGE
// ───────────────────────────────────────────────────────────────

import SwiftUI

/// The family of a token, named for the kind of value it carries.
enum TranscriberTokenFamily: CaseIterable {
    case primitive, color, opacity, spacing, radius, size, layout, setup, chat, markdown
    case ladder, fluid, grid, elevation, motion, easing, artwork, type, chromeMotion, chart
    case stroke, layer, windowLevel, step, print
}

/// The value of a token as the app resolves it. A colour role resolves to its screen value,
/// a length to its value at actual size, and a duration to its seconds.
enum TranscriberTokenValue {
    case hex(Int)
    case color(Color)
    case number(Double)
    case length(CGFloat)
    case duration(TimeInterval)
    case string(String)
    case fluid(TranscriberFluidLength)
    case elevation(TranscriberElevation)
    case easing(TranscriberTheme.EasingTokens.Curve)
    case textStyle(size: CGFloat, weight: Int, design: String)
    case animation(Animation)
    case layer(TranscriberLayer)
    case windowLevel(TranscriberWindowLevel)
}

/// One named token: what it is called, what family it belongs to, the value it resolves to,
/// and the part of the interface it is for.
struct TranscriberTokenEntry {
    let name: String
    let family: TranscriberTokenFamily
    let value: TranscriberTokenValue
    let meaning: String
    var neverFor: String? = nil
    var replacedBy: String? = nil
}

/// The one list of the tokens of the app. The export, the tests and the documents read this
/// list, so a token stands in one place with its meaning beside it.
enum TranscriberTokenCatalog {
    static let entries: [TranscriberTokenEntry] = [

        // ═══════════════════════════════════════════════════════
        // MARK: - 1. PRIMITIVES - Raw palette values by family
        // ═══════════════════════════════════════════════════════
        // WARM SURFACES  ────────────────────────────────────────
        // The surface ladder from the window to a selected row, tinted warm.
        .init(name: "warmVoid", family: .primitive, value: .hex(TranscriberPalette.warmVoidHex),
              meaning: "The window behind the columns, and the recessed wells set into a page."),
        .init(name: "warmInk", family: .primitive, value: .hex(TranscriberPalette.warmInkHex),
              meaning: "The page, and the sidebar column beside it behind the list hairline."),
        .init(name: "warmObsidian", family: .primitive, value: .hex(TranscriberPalette.warmObsidianHex),
              meaning: "Raised surfaces: the action bar, panels, floating cards and input wells."),
        .init(name: "warmHover", family: .primitive, value: .hex(TranscriberPalette.warmHoverHex),
              meaning: "A hovered row."),
        .init(name: "warmGraphite", family: .primitive, value: .hex(TranscriberPalette.warmGraphiteHex),
              meaning: "The chip, badge and secondary button fill."),
        .init(name: "warmSelected", family: .primitive, value: .hex(TranscriberPalette.warmSelectedHex),
              meaning: "The selected row's plate."),
        .init(name: "warmListHairline", family: .primitive, value: .hex(TranscriberPalette.warmListHairlineHex),
              meaning: "The rule under a search bar, between columns and above a list's action bar."),

        // NEUTRAL GRAYS  ────────────────────────────────────────
        // Edges, icons and text steps from dark to light.
        .init(name: "slate", family: .primitive, value: .hex(TranscriberPalette.slateHex),
              meaning: "Slate: a disabled control edge and non-control tracks. An enabled edge takes surfaceBorder, a field or check box borderStrong."),
        .init(name: "iron", family: .primitive, value: .hex(TranscriberPalette.ironHex),
              meaning: "Iron: initials, a meeting's icon square and the label on a Mist fill."),
        .init(name: "ash", family: .primitive, value: .hex(TranscriberPalette.ashHex),
              meaning: "Ash: detail-pane labels and a compact switch's off knob."),
        .init(name: "smoke", family: .primitive, value: .hex(TranscriberPalette.smokeHex),
              meaning: "Smoke: the storage usage bar's other-data category tag, kept at Raycast's value."),
        .init(name: "liftedSmoke", family: .primitive, value: .hex(TranscriberPalette.liftedSmokeHex),
              meaning: "Smoke lifted to the lowest gray that keeps 4.5:1 on every surface."),
        .init(name: "white", family: .primitive, value: .hex(TranscriberPalette.whiteHex),
              meaning: "Pure White: the primary text step."),
        .init(name: "mist", family: .primitive, value: .hex(TranscriberPalette.mistHex),
              meaning: "Mist: a neutral action fill, link, focus and accent text."),

        // RATIONED HUES  ────────────────────────────────────────
        // Each hue marks one meaning and never a plain control.
        .init(name: "coral", family: .primitive, value: .hex(TranscriberPalette.coralHex),
              meaning: "Coral Pulse: live state, recording and destructive marks."),
        .init(name: "amber", family: .primitive, value: .hex(TranscriberPalette.amberHex),
              meaning: "The Transcriber extension amber: transcribing, processing and warnings."),
        .init(name: "successGreen", family: .primitive, value: .hex(TranscriberPalette.successGreenHex),
              meaning: "Success Green: done, connected, installed and a switch that is on."),
        .init(name: "infoBlue", family: .primitive, value: .hex(TranscriberPalette.infoBlueHex),
              meaning: "Info Blue: agent activity on screen and an available update."),
        .init(name: "sand", family: .primitive, value: .hex(TranscriberPalette.sandHex),
              meaning: "Warm Sand: a meeting that is still to come."),
        .init(name: "claudeBrand", family: .primitive, value: .hex(TranscriberPalette.claudeBrandHex),
              meaning: "The Claude brand coral of the Claude Code sign-in mark."),
        .init(name: "voidBlack", family: .primitive, value: .hex(TranscriberPalette.voidBlackHex),
              meaning: "Dark ink on a coral or green fill, and the camera housing black the notch surfaces continue."),
        .init(name: "warmDarkInk", family: .primitive, value: .hex(TranscriberPalette.warmDarkInkHex),
              meaning: "Warm dark ink: the words and glyph on an amber or green notice fill."),
        .init(name: "gripGray", family: .primitive, value: .hex(TranscriberPalette.gripGrayHex),
              meaning: "Resting grip gray: the mic capsule of the shortcut pill at rest."),

        // CHART HUES  ───────────────────────────────────────────
        // Used inside charts and achievement badges only.
        .init(name: "deepTeal", family: .primitive, value: .hex(TranscriberPalette.deepTealHex),
              meaning: "Deep Teal: the quiet first step of the chart heat ramp."),
        .init(name: "midTeal", family: .primitive, value: .hex(TranscriberPalette.midTealHex),
              meaning: "Mid Teal: the middle step of the chart heat ramp."),
        .init(name: "meadow", family: .primitive, value: .hex(TranscriberPalette.meadowHex),
              meaning: "Meadow: the busy step of the chart heat ramp, under its Lime peak."),
        .init(name: "teal", family: .primitive, value: .hex(TranscriberPalette.tealHex),
              meaning: "Teal: the sixth categorical series."),
        .init(name: "lime", family: .primitive, value: .hex(TranscriberPalette.limeHex),
              meaning: "Lime: the peak step of the chart heat ramp."),
        .init(name: "violet", family: .primitive, value: .hex(TranscriberPalette.violetHex),
              meaning: "Violet: the fifth categorical series."),
        .init(name: "rose", family: .primitive, value: .hex(TranscriberPalette.roseHex),
              meaning: "Rose: the seventh categorical series, apart from the first six hues."),
        .init(name: "paperGray", family: .primitive, value: .hex(TranscriberPalette.paperGrayHex),
              meaning: "Paper gray: the gray text color of a note on a printed page."),
        .init(name: "paperAmber", family: .primitive, value: .hex(TranscriberPalette.paperAmberHex),
              meaning: "Paper amber: the amber text color of a note on a printed page."),
        .init(name: "paperCoral", family: .primitive, value: .hex(TranscriberPalette.paperCoralHex),
              meaning: "Paper coral: the coral text color of a note on a printed page."),
        .init(name: "paperGreen", family: .primitive, value: .hex(TranscriberPalette.paperGreenHex),
              meaning: "Paper green: the green text color of a note on a printed page."),
        .init(name: "paperBlue", family: .primitive, value: .hex(TranscriberPalette.paperBlueHex),
              meaning: "Paper blue: the blue text color of a note on a printed page."),
        .init(name: "paperViolet", family: .primitive, value: .hex(TranscriberPalette.paperVioletHex),
              meaning: "Paper violet: the violet text color of a note on a printed page."),

        // ═══════════════════════════════════════════════════════
        // MARK: - 2. COLOR ROLES - Semantic color roles and their meanings
        // ═══════════════════════════════════════════════════════
        // BACKGROUNDS AND SURFACES  ─────────────────────────────
        // The planes a page is built from, from back to front.
        .init(name: "backgroundDeep", family: .color, value: .color(TranscriberTheme.backgroundDeep),
              meaning: "The window behind the columns and the recessed wells set into a page."),
        .init(name: "backgroundBase", family: .color, value: .color(TranscriberTheme.backgroundBase),
              meaning: "The page and the sidebar column beside it."),
        .init(name: "backgroundRaised", family: .color, value: .color(TranscriberTheme.backgroundRaised),
              meaning: "Raised surfaces such as the action bar, panels, floating cards and input wells."),
        .init(name: "backgroundHover", family: .color, value: .color(TranscriberTheme.backgroundHover),
              meaning: "A row or control under the pointer."),
        .init(name: "surfacePrimary", family: .color, value: .color(TranscriberTheme.surfacePrimary),
              meaning: "The chip, badge and secondary button fill."),
        .init(name: "surfaceSelected", family: .color, value: .color(TranscriberTheme.surfaceSelected),
              meaning: "The plate of a selected row and the fill of a primary button."),

        // EDGES AND RULES  ──────────────────────────────────────
        // Lines around controls and between parts.
        .init(name: "surfaceBorder", family: .color, value: .color(TranscriberTheme.surfaceBorder),
              meaning: "The hairline edge of a card or a divider."),
        .init(name: "borderStrong", family: .color, value: .color(TranscriberTheme.borderStrong),
              meaning: "The edge of a field or check box that must read at 3 to 1."),
        .init(name: "listHairline", family: .color, value: .color(TranscriberTheme.listHairline),
              meaning: "The rule under a search bar, between columns and above a list action bar."),
        .init(name: "listBorder", family: .color, value: .color(TranscriberTheme.listBorder),
              meaning: "The edge of a disabled control and the track of a part that is not a control."),
        .init(name: "listIron", family: .color, value: .color(TranscriberTheme.listIron),
              meaning: "Initials, a meeting icon square and a label on a Mist fill.",
              replacedBy: "surfaceMark"),

        // TEXT  ─────────────────────────────────────────────────
        // The ink steps, from titles down to placeholders.
        .init(name: "textPrimary", family: .color, value: .color(TranscriberTheme.textPrimary),
              meaning: "Primary text on every surface."),
        .init(name: "textTertiary", family: .color, value: .color(TranscriberTheme.textTertiary),
              meaning: "Tertiary text such as metadata and placeholder words."),
        .init(name: "textPlaceholder", family: .color, value: .color(TranscriberTheme.textPlaceholder),
              meaning: "The prompt inside an empty field. It is the tertiary step, so an empty field reads clearly dimmer than a typed value, and it keeps 4.5:1 on the field fill because a placeholder is often the only label a field shows. It adds no fourth text gray."),
        .init(name: "textRow", family: .color, value: .color(TranscriberTheme.textRow),
              meaning: "The words of a dense row under its title, and the resting labels of the sidebar and the action bar."),
        .init(name: "textSelection", family: .color, value: .color(TranscriberTheme.textSelection),
              meaning: "The plate behind selected text."),

        // ACCENT  ───────────────────────────────────────────────
        // Selection marks, tints, links and switches.
        .init(name: "defaultAccent", family: .color, value: .color(TranscriberTheme.defaultAccent),
              meaning: "The neutral Mist step. Selection marks, tints, links and search marks derive from it."),
        .init(name: "accent", family: .color, value: .color(TranscriberTheme.accent),
              meaning: "Fills for selection marks, check boxes, progress and played bars. Never the resting face of a button."),
        .init(name: "toggleAccent", family: .color, value: .color(TranscriberTheme.toggleAccent),
              meaning: "The track of a switch that is on. Only `TranscriberSwitchStyle` draws it."),
        .init(name: "onAccent", family: .color, value: .color(TranscriberTheme.onAccent),
              meaning: "Text and glyphs drawn on an `accent` mark: Iron, or white when white contrasts more."),
        .init(name: "accentText", family: .color, value: .color(TranscriberTheme.accentText),
              meaning: "Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill."),
        .init(name: "accentSubtle", family: .color, value: .color(TranscriberTheme.accentSubtle),
              meaning: "An accent tint at rest behind controls and selection."),

        // HIGHLIGHT AND SHADE  ──────────────────────────────────
        // Search marks, the dimming behind a sheet and the light top edge.
        .init(name: "searchHighlight", family: .color, value: .color(TranscriberTheme.searchHighlight),
              meaning: "The tint behind a search match in result text."),
        .init(name: "scrim", family: .color, value: .color(TranscriberTheme.scrim),
              meaning: "The dimming behind a sheet or panel that covers part of a page."),
        .init(name: "topHighlight", family: .color, value: .color(TranscriberTheme.topHighlight),
              meaning: "The light line along the top edge of a raised surface."),

        // STATES  ───────────────────────────────────────────────
        // What is happening now. Each color has one meaning.
        .init(name: "recording", family: .color, value: .color(TranscriberTheme.recording),
              meaning: "Live state, recording dots, waveforms and badges.",
              neverFor: "Plain controls and decoration."),
        .init(name: "transcribing", family: .color, value: .color(TranscriberTheme.transcribing),
              meaning: "Transcriber extension amber: transcribing and processing."),
        .init(name: "success", family: .color, value: .color(TranscriberTheme.success),
              meaning: "A finished, connected or installed state and a switch that is on."),
        .init(name: "info", family: .color, value: .color(TranscriberTheme.info),
              meaning: "Agent activity on screen and an available update.",
              neverFor: "Countdown strips and plain controls."),
        .init(name: "upcoming", family: .color, value: .color(TranscriberTheme.upcoming),
              meaning: "A meeting that is still to come.",
              neverFor: "Buttons, links and drop targets."),

        // BRAND, STORAGE AND HARDWARE  ──────────────────────────
        // Fixed colors outside the state system.
        .init(name: "claudeBrand", family: .color, value: .color(TranscriberTheme.claudeBrand),
              meaning: "The Claude brand mark of the sign in button."),
        .init(name: "storageDatabase", family: .color, value: .color(TranscriberTheme.storageDatabase),
              meaning: "The database category of the storage usage bar."),
        .init(name: "storageWaveformCache", family: .color, value: .color(TranscriberTheme.storageWaveformCache),
              meaning: "The waveform cache category of the storage usage bar."),
        .init(name: "storageOther", family: .color, value: .color(TranscriberTheme.storageOther),
              meaning: "Every other category of the storage usage bar."),
        .init(name: "hardwareBlack", family: .color, value: .color(TranscriberTheme.hardwareBlack),
              meaning: "The camera housing black the notch surfaces continue."),

        // STATE FILLS AND TEXT  ─────────────────────────────────
        // State colors as a fill, with the ink that reads on it.
        .init(name: "recordingFill", family: .color, value: .color(TranscriberTheme.recordingFill),
              meaning: "Labelled stop/record buttons: coral, the one live color, with dark ink so the label reads."),
        .init(name: "onRecordingFill", family: .color, value: .color(TranscriberTheme.onRecordingFill),
              meaning: "Dark ink on a recording fill."),
        .init(name: "destructiveText", family: .color, value: .color(TranscriberTheme.destructiveText),
              meaning: "Destructive labels, trash glyphs and error text on neutral surfaces and red tints."),
        .init(name: "successText", family: .color, value: .color(TranscriberTheme.successText),
              meaning: "Success status labels, legible on cards and success tints."),
        .init(name: "warningText", family: .color, value: .color(TranscriberTheme.warningText),
              meaning: "Warning labels and the call countdown strip."),
        .init(name: "infoText", family: .color, value: .color(TranscriberTheme.infoText),
              meaning: "Blue words, such as a text color in a note."),
        .init(name: "violetText", family: .color, value: .color(TranscriberTheme.violetText),
              meaning: "Violet words, such as a text color in a note."),
        .init(name: "warningBorder", family: .color, value: .color(TranscriberTheme.warningBorder),
              meaning: "The edge of an amber status surface."),

        // CHART FRAME  ──────────────────────────────────────────
        // Grid, axis, crosshair and the single series.
        .init(name: "chartGrid", family: .color, value: .color(TranscriberTheme.chartGrid),
              meaning: "Grid lines inside a chart frame."),
        .init(name: "chartAxisLabel", family: .color, value: .color(TranscriberTheme.chartAxisLabel),
              meaning: "Axis labels of a chart."),
        .init(name: "chartCrosshair", family: .color, value: .color(TranscriberTheme.chartCrosshair),
              meaning: "The crosshair that follows the pointer in a chart."),
        .init(name: "chartSeries", family: .color, value: .color(TranscriberTheme.chartSeries),
              meaning: "The neutral series colour of a chart."),
        .init(name: "chartTrack", family: .color, value: .color(TranscriberTheme.chartTrack),
              meaning: "The empty length of a meter or a bar. Neutral, so it never reads as a heat step."),

        // CHART HEAT RAMP  ──────────────────────────────────────
        // Quiet to busy, in five steps.
        .init(name: "chartSequential1", family: .color, value: .color(TranscriberTheme.chartSequential1),
              meaning: "The first step of the chart heat ramp, an empty graphite step."),
        .init(name: "chartSequential2", family: .color, value: .color(TranscriberTheme.chartSequential2),
              meaning: "Step 2 of the chart heat ramp, low to high."),
        .init(name: "chartSequential3", family: .color, value: .color(TranscriberTheme.chartSequential3),
              meaning: "Step 3 of the chart heat ramp, low to high."),
        .init(name: "chartSequential4", family: .color, value: .color(TranscriberTheme.chartSequential4),
              meaning: "Step 4 of the chart heat ramp, low to high."),
        .init(name: "chartSequential5", family: .color, value: .color(TranscriberTheme.chartSequential5),
              meaning: "Step 5 of the chart heat ramp, low to high."),

        // CHART CATEGORIES  ─────────────────────────────────────
        // One color per series, in a fixed order.
        .init(name: "chartCategory1", family: .color, value: .color(TranscriberTheme.chartCategory1),
              meaning: "The first categorical series of a chart breakdown, in blue. In the Meetings week strip and the older Calendar page it is the line of a meeting in the first top folder in side navigation order."),
        .init(name: "chartCategory2", family: .color, value: .color(TranscriberTheme.chartCategory2),
              meaning: "Categorical series 2 of a chart breakdown, in green. In the Meetings week strip and the older Calendar page it is the line of a meeting in the second top folder in side navigation order."),
        .init(name: "chartCategory3", family: .color, value: .color(TranscriberTheme.chartCategory3),
              meaning: "Categorical series 3 of a chart breakdown, in amber. In the Meetings week strip and the older Calendar page it is the line of a meeting in the third top folder in side navigation order."),
        .init(name: "chartCategory4", family: .color, value: .color(TranscriberTheme.chartCategory4),
              meaning: "Categorical series 4 of a chart breakdown, in coral. Coral stands for the present moment only and never for a folder or a calendar."),
        .init(name: "chartCategory5", family: .color, value: .color(TranscriberTheme.chartCategory5),
              meaning: "Categorical series 5 of a chart breakdown, in violet. In the Meetings week strip and the older Calendar page it is the line of a meeting in the fourth top folder in side navigation order."),
        .init(name: "chartCategory6", family: .color, value: .color(TranscriberTheme.chartCategory6),
              meaning: "Categorical series 6 of a chart breakdown, in teal. In the Meetings week strip and the older Calendar page it is the line of a meeting in the fifth top folder in side navigation order."),
        .init(name: "chartCategory7", family: .color, value: .color(TranscriberTheme.chartCategory7),
              meaning: "Categorical series 7 of a chart breakdown, in rose. In the Meetings week strip and the older Calendar page it is the line of a meeting in the sixth top folder in side navigation order. The next top folder takes the first colour again."),
        .init(name: "chartCategoryRest", family: .color, value: .color(TranscriberTheme.chartCategoryRest),
              meaning: "The folded rest of a categorical chart breakdown. In the Meetings week strip and the older Calendar page it is the line of a meeting with no folder."),

        // SINGLE-PURPOSE ROLES  ─────────────────────────────────
        // Roles that serve one place each.
        .init(name: "shadow", family: .color, value: .color(TranscriberTheme.shadow),
              meaning: "Full-strength black for shadow and scrim fills, drawn with the opacity roles."),
        .init(name: "textLabel", family: .color, value: .color(TranscriberTheme.textLabel),
              meaning: "Labels in a detail pane and a keyboard list such as row times and section headers.",
              neverFor: "Long reading text."),
        .init(name: "surfaceMark", family: .color, value: .color(TranscriberTheme.surfaceMark),
              meaning: "Initials, an icon square and a label on a Mist fill.",
              neverFor: "Body text."),
        .init(name: "printFooterInk", family: .color, value: .color(TranscriberTheme.printFooterInk),
              meaning: "The grey ink of the exported-with label printed in the foot of a branded PDF page."),
        .init(name: "dictationDivider", family: .color, value: .color(TranscriberTheme.dictationDivider),
              meaning: "The rule between a dictation text and its computer use trace in an open row: the system divider colour at the medium plain strength."),

        // ═══════════════════════════════════════════════════════
        // MARK: - 3. OPACITY ROLES - Opacity steps and alpha roles
        // ═══════════════════════════════════════════════════════
        // BORDERS  ──────────────────────────────────────────────
        // The strength of edges over any surface.
        .init(name: "surfaceBorderAlpha", family: .opacity, value: .number(Double(TranscriberTheme.surfaceBorderAlpha)),
              meaning: "White at this strength for the surface border."),
        .init(name: "borderStrongAlpha", family: .opacity, value: .number(Double(TranscriberTheme.borderStrongAlpha)),
              meaning: "The edge of a field or checkbox, which must read at 3:1 on page and card surfaces. `surfaceBorder` is for dividers and cards."),

        // ACCENT AND CONTROL STATES  ────────────────────────────
        // Rest, hover, pressed and disabled.
        .init(name: "accentTintRest", family: .opacity, value: .number(Double(TranscriberTheme.accentTintRest)),
              meaning: "An accent tint at rest behind a control."),
        .init(name: "accentTintHover", family: .opacity, value: .number(Double(TranscriberTheme.accentTintHover)),
              meaning: "An accent tint under the pointer."),
        .init(name: "accentTintPressed", family: .opacity, value: .number(Double(TranscriberTheme.accentTintPressed)),
              meaning: "An accent tint while pressed."),
        .init(name: "stateOverlayHover", family: .opacity, value: .number(Double(TranscriberTheme.stateOverlayHover)),
              meaning: "Shared neutral hover and pressed feedback steps for button fills, so every kind moves by the same two amounts."),
        .init(name: "stateOverlayPressed", family: .opacity, value: .number(Double(TranscriberTheme.stateOverlayPressed)),
              meaning: "A neutral overlay over a filled face while pressed."),
        .init(name: "disabledGraphic", family: .opacity, value: .number(Double(TranscriberTheme.disabledGraphic)),
              meaning: "The strength of a disabled shape that has no gray of its own, such as a switch track or a drawn mark. Disabled text takes `textTertiary` once and never this dimming as well."),

        // LIVE EDGE, SCRIM AND TOP LIGHT  ───────────────────────
        // Three effects that lie over a surface.
        .init(name: "liveBorderAlpha", family: .opacity, value: .number(Double(TranscriberTheme.liveBorderAlpha)),
              meaning: "The strength of the edge of a meeting, day or week block that is live now."),
        .init(name: "scrimOpacity", family: .opacity, value: .number(Double(TranscriberTheme.scrimOpacity)),
              meaning: "The one dimming behind a sheet or panel that covers part of a page. Global search and the feature tour keep a stronger one of their own, because they hold the whole window."),
        .init(name: "topHighlightOpacity", family: .opacity, value: .number(Double(TranscriberTheme.topHighlightOpacity)),
              meaning: "The white line along the top edge of a raised surface."),

        // STATUS TINTS  ─────────────────────────────────────────
        // Quiet plates and edges behind a state or a destructive action.
        .init(name: "statusFill", family: .opacity, value: .number(Double(TranscriberTheme.statusFill)),
              meaning: "The tint and the edge of every status surface: a badge, a notice or a status note. One strength for all of them, so the hue alone says how much a message matters. `TranscriberStatusTone` pairs them with the hue and its ink."),
        .init(name: "statusBorder", family: .opacity, value: .number(Double(TranscriberTheme.statusBorder)),
              meaning: "The edge strength of every status surface."),
        .init(name: "warningTintRest", family: .opacity, value: .number(Double(TranscriberTheme.warningTintRest)),
              meaning: "The tint strength of an amber status surface."),
        .init(name: "destructiveTintRest", family: .opacity, value: .number(Double(TranscriberTheme.destructiveTintRest)),
              meaning: "Red-tint opacities for destructive control rest, hover and pressed states."),
        .init(name: "destructiveTintHover", family: .opacity, value: .number(Double(TranscriberTheme.destructiveTintHover)),
              meaning: "A red tint under the pointer."),
        .init(name: "destructiveTintPressed", family: .opacity, value: .number(Double(TranscriberTheme.destructiveTintPressed)),
              meaning: "A red tint while pressed."),

        // GENERAL STEPS  ────────────────────────────────────────
        // The plain ladder for a place without a role of its own.
        .init(name: "opacityFaint", family: .opacity, value: .number(Double(TranscriberTheme.opacityFaint)),
              meaning: "The faintest plain opacity step."),
        .init(name: "opacitySubtle", family: .opacity, value: .number(Double(TranscriberTheme.opacitySubtle)),
              meaning: "A subtle plain opacity step."),
        .init(name: "opacityLight", family: .opacity, value: .number(Double(TranscriberTheme.opacityLight)),
              meaning: "A light plain opacity step."),
        .init(name: "opacityMedium", family: .opacity, value: .number(Double(TranscriberTheme.opacityMedium)),
              meaning: "A medium plain opacity step."),
        .init(name: "opacityStrong", family: .opacity, value: .number(Double(TranscriberTheme.opacityStrong)),
              meaning: "A strong plain opacity step."),
        .init(name: "opacityHeavy", family: .opacity, value: .number(Double(TranscriberTheme.opacityHeavy)),
              meaning: "The heaviest plain opacity step."),
        .init(name: "eventTint", family: .opacity, value: .number(Double(TranscriberTheme.eventTint)),
              meaning: "A calendar event block and all day bar, as a share of the calendar's hue over the page."),
        .init(name: "eventTintPast", family: .opacity, value: .number(Double(TranscriberTheme.eventTintPast)),
              meaning: "The tint of a past event block, half of the event tint."),
        .init(name: "eventTintActive", family: .opacity, value: .number(Double(TranscriberTheme.eventTintActive)),
              meaning: "The tint of a block that is being made or dragged."),
        .init(name: "eventTintPending", family: .opacity, value: .number(Double(TranscriberTheme.eventTintPending)),
              meaning: "The tint of an invitation that is not answered yet."),
        .init(name: "eventBarPast", family: .opacity, value: .number(Double(TranscriberTheme.eventBarPast)),
              meaning: "The strength of the bar at the left of a past event block."),

        // FLOATING CONTROLS  ────────────────────────────────────
        // The pill, bar and notices that float over other apps.
        .init(name: "floatingPausedMarkAlpha", family: .opacity, value: .number(Double(TranscriberTheme.floatingPausedMarkAlpha)),
              meaning: "The strength of the marks of a paused floating indicator."),
        .init(name: "floatingPillStrokeAlpha", family: .opacity, value: .number(Double(TranscriberTheme.floatingPillStrokeAlpha)),
              meaning: "The strength of the edge of the floating indicator pill."),
        .init(name: "floatingBarFillAlpha", family: .opacity, value: .number(Double(TranscriberTheme.floatingBarFillAlpha)),
              meaning: "The strength of the fill of a floating indicator bar."),
        .init(name: "floatingShortcutPillAlpha", family: .opacity, value: .number(Double(TranscriberTheme.floatingShortcutPillAlpha)),
              meaning: "The black fill of the shortcut pill beside the idle indicator."),
        .init(name: "floatingSolidPillFillAlpha", family: .opacity, value: .number(Double(TranscriberTheme.floatingSolidPillFillAlpha)),
              meaning: "The fill strength of a solid floating pill: the cursor pill and the notice pills."),
        .init(name: "floatingCursorEdgeAlpha", family: .opacity, value: .number(Double(TranscriberTheme.floatingCursorEdgeAlpha)),
              meaning: "The edge of the cursor pill while the agent acts on screen."),
        .init(name: "floatingNoticeEdgeAlpha", family: .opacity, value: .number(Double(TranscriberTheme.floatingNoticeEdgeAlpha)),
              meaning: "The white edge of a solid notice pill."),
        .init(name: "floatingNoticeInkAlpha", family: .opacity, value: .number(Double(TranscriberTheme.floatingNoticeInkAlpha)),
              meaning: "The warm dark ink of the words and glyph on an amber or green notice fill."),
        .init(name: "floatingGlassTintHoverAlpha", family: .opacity, value: .number(Double(TranscriberTheme.floatingGlassTintHoverAlpha)),
              meaning: "The glass tint of the loading pill, and of the idle pill under the pointer."),
        .init(name: "floatingGlassTintRestAlpha", family: .opacity, value: .number(Double(TranscriberTheme.floatingGlassTintRestAlpha)),
              meaning: "The glass tint of the idle pill at rest."),
        .init(name: "floatingPillTextAlpha", family: .opacity, value: .number(Double(TranscriberTheme.floatingPillTextAlpha)),
              meaning: "The words on the loading pill and on the transcribing pill."),
        .init(name: "floatingGripAlpha", family: .opacity, value: .number(Double(TranscriberTheme.floatingGripAlpha)),
              meaning: "The resting grip gray of the shortcut pill mic capsule."),
        .init(name: "floatingIdleMarkAlpha", family: .opacity, value: .number(Double(TranscriberTheme.floatingIdleMarkAlpha)),
              meaning: "The idle prompt icon and words at rest."),

        // NOTCH, WAVEFORM AND PREVIEWS  ─────────────────────────
        // Washes, bars and wells of single parts.
        .init(name: "agentWashAlpha", family: .opacity, value: .number(Double(TranscriberTheme.agentWashAlpha)),
              meaning: "The wash of agent activity over an info fill, for the computer use cursor."),
        .init(name: "notchEdgeAlpha", family: .opacity, value: .number(Double(TranscriberTheme.notchEdgeAlpha)),
              meaning: "The accent edge of the notch instruction panel under the camera."),
        .init(name: "raisedOverMaterialAlpha", family: .opacity, value: .number(Double(TranscriberTheme.raisedOverMaterialAlpha)),
              meaning: "The raised backdrop over the material of the floating transcript panel."),
        .init(name: "unplayedBarAlpha", family: .opacity, value: .number(Double(TranscriberTheme.unplayedBarAlpha)),
              meaning: "The bars of the player waveform that have not played yet."),
        .init(name: "previewBarAlpha", family: .opacity, value: .number(Double(TranscriberTheme.previewBarAlpha)),
              meaning: "The bars between the playhead and the pointer in the player waveform."),
        .init(name: "hoverLineAlpha", family: .opacity, value: .number(Double(TranscriberTheme.hoverLineAlpha)),
              meaning: "The line at the pointer over the player waveform."),
        .init(name: "inactiveBarAlpha", family: .opacity, value: .number(Double(TranscriberTheme.inactiveBarAlpha)),
              meaning: "The bars of a speaker who is not the active one."),
        .init(name: "promptPreviewWellAlpha", family: .opacity, value: .number(Double(TranscriberTheme.promptPreviewWellAlpha)),
              meaning: "The fill behind a code sample in the settings prompt preview."),
        .init(name: "mutedAccentEdgeAlpha", family: .opacity, value: .number(Double(TranscriberTheme.mutedAccentEdgeAlpha)),
              meaning: "The accent edge of a muted detection app button while it is muted."),

        // CLOSE BUTTON AND COVERS  ──────────────────────────────
        // The dismiss mark, the loading shimmer and an expired code.
        .init(name: "dismissGlyphAlpha", family: .opacity, value: .number(Double(TranscriberTheme.dismissGlyphAlpha)),
              meaning: "The glyph tint of the dismiss button on a floating panel."),
        .init(name: "dismissFillAlpha", family: .opacity, value: .number(Double(TranscriberTheme.dismissFillAlpha)),
              meaning: "The dark fill behind the glyph of the dismiss button on a floating panel."),
        .init(name: "dismissEdgeAlpha", family: .opacity, value: .number(Double(TranscriberTheme.dismissEdgeAlpha)),
              meaning: "The white edge of the dismiss button on a floating panel."),
        .init(name: "loadingShimmerBandAlpha", family: .opacity, value: .number(Double(TranscriberTheme.loadingShimmerBandAlpha)),
              meaning: "The band of the loading skeleton sweep over the text it stands for."),
        .init(name: "expiredCodeCoverAlpha", family: .opacity, value: .number(Double(TranscriberTheme.expiredCodeCoverAlpha)),
              meaning: "The raised cover over an expired pairing code, so it cannot look scannable."),

        // ROW WASHES  ───────────────────────────────────────────
        // A tint over a whole row: a match, live, coming or today.
        .init(name: "searchHighlightOpacity", family: .opacity, value: .number(Double(TranscriberTheme.searchHighlightOpacity)),
              meaning: "The strength of the tint behind a search match."),
        .init(name: "liveWash", family: .opacity, value: .number(TranscriberTheme.liveWash),
              meaning: "The wash a meeting in progress takes over its fill."),
        .init(name: "upcomingWash", family: .opacity, value: .number(TranscriberTheme.upcomingWash),
              meaning: "The wash a meeting still to come takes over its fill."),
        .init(name: "todayRowWash", family: .opacity, value: .number(TranscriberTheme.todayRowWash),
              meaning: "The wash a today row takes over the page under its day cell and lanes."),

        // ═══════════════════════════════════════════════════════
        // MARK: - 4. SPACING - Spacing lengths at actual size
        // ═══════════════════════════════════════════════════════
        // TIGHT  ────────────────────────────────────────────────
        // Inside a chip, a badge or a label with its icon.
        .init(name: "spacing2", family: .spacing, value: .length(TranscriberMetrics.fixed.spacing2),
              meaning: "A gap or inset of 2 points on the shared spacing scale."),
        .init(name: "spacing3", family: .spacing, value: .length(TranscriberMetrics.fixed.spacing3),
              meaning: "A gap or inset of 3 points on the shared spacing scale."),
        .init(name: "spacing4", family: .spacing, value: .length(TranscriberMetrics.fixed.spacing4),
              meaning: "A gap or inset of 4 points on the shared spacing scale."),
        .init(name: "spacing5", family: .spacing, value: .length(TranscriberMetrics.fixed.spacing5),
              meaning: "A gap or inset of 5 points on the shared spacing scale."),
        .init(name: "spacing6", family: .spacing, value: .length(TranscriberMetrics.fixed.spacing6),
              meaning: "A gap or inset of 6 points on the shared spacing scale."),

        // STANDARD  ─────────────────────────────────────────────
        // Between the parts of a row, a card or a form.
        .init(name: "spacing8", family: .spacing, value: .length(TranscriberMetrics.fixed.spacing8),
              meaning: "A gap or inset of 8 points on the shared spacing scale."),
        .init(name: "spacing9", family: .spacing, value: .length(TranscriberMetrics.fixed.spacing9),
              meaning: "A gap or inset of 9 points on the shared spacing scale."),
        .init(name: "spacing10", family: .spacing, value: .length(TranscriberMetrics.fixed.spacing10),
              meaning: "A gap or inset of 10 points on the shared spacing scale."),
        .init(name: "spacing12", family: .spacing, value: .length(TranscriberMetrics.fixed.spacing12),
              meaning: "A gap or inset of 12 points on the shared spacing scale."),
        .init(name: "spacing14", family: .spacing, value: .length(TranscriberMetrics.fixed.spacing14),
              meaning: "A gap or inset of 14 points on the shared spacing scale."),

        // WIDE  ─────────────────────────────────────────────────
        // Between groups and around a page.
        .init(name: "spacing16", family: .spacing, value: .length(TranscriberMetrics.fixed.spacing16),
              meaning: "A gap or inset of 16 points on the shared spacing scale."),
        .init(name: "spacing20", family: .spacing, value: .length(TranscriberMetrics.fixed.spacing20),
              meaning: "A gap or inset of 20 points on the shared spacing scale."),
        .init(name: "spacing24", family: .spacing, value: .length(TranscriberMetrics.fixed.spacing24),
              meaning: "A gap or inset of 24 points on the shared spacing scale."),
        .init(name: "spacing32", family: .spacing, value: .length(TranscriberMetrics.fixed.spacing32),
              meaning: "A gap or inset of 32 points on the shared spacing scale."),

        // ═══════════════════════════════════════════════════════
        // MARK: - 5. RADII - Corner radii in points
        // ═══════════════════════════════════════════════════════
        .init(name: "cornerButton", family: .radius, value: .length(TranscriberMetrics.fixed.cornerButton),
              meaning: "The corner of a button and a button with an icon."),
        .init(name: "cornerLink", family: .radius, value: .length(TranscriberMetrics.fixed.cornerLink),
              meaning: "The corner of a text button and a time link."),
        .init(name: "cornerUtility", family: .radius, value: .length(TranscriberMetrics.fixed.cornerUtility),
              meaning: "The corner of a tool icon that stands alone."),
        .init(name: "cornerField", family: .radius, value: .length(TranscriberMetrics.fixed.cornerField),
              meaning: "The corner of a field and a text area."),
        .init(name: "cornerClose", family: .radius, value: .length(TranscriberMetrics.fixed.cornerClose),
              meaning: "The corner of a close button."),
        .init(name: "cornerGroup", family: .radius, value: .length(TranscriberMetrics.fixed.cornerGroup),
              meaning: "The corner of the outer corners of a button group."),
        .init(name: "cornerTrigger", family: .radius, value: .length(TranscriberMetrics.fixed.cornerTrigger),
              meaning: "The corner of a closed pop-up, menu trigger or chip that opens a list."),
        .init(name: "cornerMenu", family: .radius, value: .length(TranscriberMetrics.fixed.cornerMenu),
              meaning: "The corner of a menu and the command panel."),
        .init(name: "cornerMenuRow", family: .radius, value: .length(TranscriberMetrics.fixed.cornerMenuRow),
              meaning: "The corner of a row of a menu."),
        .init(name: "cornerDatePanel", family: .radius, value: .length(TranscriberMetrics.fixed.cornerDatePanel),
              meaning: "The corner of the date field panel."),
        .init(name: "cornerTag", family: .radius, value: .length(TranscriberMetrics.fixed.cornerTag),
              meaning: "The corner of a tag and a filter chip."),
        .init(name: "cornerTagCount", family: .radius, value: .length(TranscriberMetrics.fixed.cornerTagCount),
              meaning: "The corner of the count inside a chip."),
        .init(name: "cornerBadge", family: .radius, value: .length(TranscriberMetrics.fixed.cornerBadge),
              meaning: "The corner of a badge and the count in a tab."),
        .init(name: "cornerKeyCap", family: .radius, value: .length(TranscriberMetrics.fixed.cornerKeyCap),
              meaning: "The corner of a key cap."),
        .init(name: "cornerCard", family: .radius, value: .length(TranscriberMetrics.fixed.cornerCard),
              meaning: "The corner of a card and a group of settings."),
        .init(name: "cornerCardNested", family: .radius, value: .length(TranscriberMetrics.fixed.cornerCardNested),
              meaning: "The corner of a card inside another card."),
        .init(name: "cornerTable", family: .radius, value: .length(TranscriberMetrics.fixed.cornerTable),
              meaning: "The corner of a table or list container."),
        .init(name: "cornerSelectedRow", family: .radius, value: .length(TranscriberMetrics.fixed.cornerSelectedRow),
              meaning: "The corner of the plate of a selected row."),
        .init(name: "cornerDialog", family: .radius, value: .length(TranscriberMetrics.fixed.cornerDialog),
              meaning: "The corner of an own dialog and the search window."),
        .init(name: "cornerFloatingPanel", family: .radius, value: .length(TranscriberMetrics.fixed.cornerFloatingPanel),
              meaning: "The corner of a floating panel."),
        .init(name: "cornerEventBlock", family: .radius, value: .length(TranscriberMetrics.fixed.cornerEventBlock),
              meaning: "The corner of a meeting block of a week or calendar."),
        .init(name: "cornerBubble", family: .radius, value: .length(TranscriberMetrics.fixed.cornerBubble),
              meaning: "The corner of a chat bubble."),
        .init(name: "cornerTab", family: .radius, value: .length(TranscriberMetrics.fixed.cornerTab),
              meaning: "The corner of the fill and focus ring of a tab."),
        .init(name: "cornerNavRow", family: .radius, value: .length(TranscriberMetrics.fixed.cornerNavRow),
              meaning: "The corner of a side navigation row."),
        .init(name: "cornerMicro", family: .radius, value: .length(TranscriberMetrics.fixed.cornerMicro),
              meaning: "The smallest corner for a dash or a key cap mark."),
        .init(name: "cornerTiny", family: .radius, value: .length(TranscriberMetrics.fixed.cornerTiny),
              meaning: "A tiny corner for a small mark."),
        .init(name: "cornerSmall", family: .radius, value: .length(TranscriberMetrics.fixed.cornerSmall),
              meaning: "The corner of a button, chip or badge."),
        .init(name: "cornerSelection", family: .radius, value: .length(TranscriberMetrics.fixed.cornerSelection),
              meaning: "The corner of a selection plate in a list row."),
        .init(name: "cornerMedium", family: .radius, value: .length(TranscriberMetrics.fixed.cornerMedium),
              meaning: "The corner of a field or a row."),
        .init(name: "cornerPanel", family: .radius, value: .length(TranscriberMetrics.fixed.cornerPanel),
              meaning: "The corner of a panel."),
        .init(name: "cornerLarge", family: .radius, value: .length(TranscriberMetrics.fixed.cornerLarge),
              meaning: "The corner of a card."),
        .init(name: "cornerXL", family: .radius, value: .length(TranscriberMetrics.fixed.cornerXL),
              meaning: "The largest card corner."),

        // ═══════════════════════════════════════════════════════
        // MARK: - 6. SIZES - Named sizes such as glyphs and controls
        // ═══════════════════════════════════════════════════════
        // CONTROL HEIGHTS  ──────────────────────────────────────
        // Buttons, fields and pickers.
        .init(name: "controlHeight", family: .size, value: .length(TranscriberMetrics.fixed.controlHeight),
              meaning: "The height of a regular control."),
        .init(name: "compactControlHeight", family: .size, value: .length(TranscriberMetrics.fixed.compactControlHeight),
              meaning: "The height of a compact control."),
        .init(name: "largeControlHeight", family: .size, value: .length(TranscriberMetrics.fixed.largeControlHeight),
              meaning: "The height of a large control."),

        // LINES AND FOCUS  ──────────────────────────────────────
        // The thin rule and the ring around a focused control.
        .init(name: "hairline", family: .size, value: .length(TranscriberMetrics.fixed.hairline),
              meaning: "A one point rule at every zoom."),
        .init(name: "focusRingWidth", family: .size, value: .length(TranscriberMetrics.fixed.focusRingWidth),
              meaning: "The width of the shared keyboard focus ring."),
        .init(name: "focusRingGap", family: .size, value: .length(TranscriberMetrics.fixed.focusRingGap),
              meaning: "The gap between a control and its focus ring."),

        // GLYPHS  ───────────────────────────────────────────────
        // Icon sizes from a chip to the app icon.
        .init(name: "glyphMicro", family: .size, value: .length(TranscriberMetrics.fixed.glyphMicro),
              meaning: "A glyph inside a chip or a metadata mark."),
        .init(name: "glyphSmall", family: .size, value: .length(TranscriberMetrics.fixed.glyphSmall),
              meaning: "A glyph in menus and rows."),
        .init(name: "glyphMedium", family: .size, value: .length(TranscriberMetrics.fixed.glyphMedium),
              meaning: "A glyph in the sidebar and fields."),
        .init(name: "glyphLarge", family: .size, value: .length(TranscriberMetrics.fixed.glyphLarge),
              meaning: "A glyph in headers and sheet titles."),
        .init(name: "glyphDisplay", family: .size, value: .length(TranscriberMetrics.fixed.glyphDisplay),
              meaning: "A glyph in an empty state."),
        .init(name: "glyphAppIcon", family: .size, value: .length(TranscriberMetrics.fixed.glyphAppIcon),
              meaning: "The application icon of a dictation in a search result row, between the medium and large glyph steps."),

        // ═══════════════════════════════════════════════════════
        // MARK: - 7. LAYOUT - Layout lengths for pages and panes
        // ═══════════════════════════════════════════════════════
        .init(name: "pageTop", family: .layout, value: .length(TranscriberMetrics.fixed.pageTop),
              meaning: "Top padding for page content and the sidebar header."),
        .init(name: "pageInset", family: .layout, value: .length(TranscriberMetrics.fixed.pageInset),
              meaning: "The one side margin of cards and forms."),
        .init(name: "readingWidth", family: .layout, value: .length(TranscriberMetrics.fixed.readingWidth),
              meaning: "The width of comfortable long form text."),
        .init(name: "editorColumnMaxWidth", family: .layout, value: .length(TranscriberMetrics.fixed.editorColumnMaxWidth),
              meaning: "The widest an editing column grows beside a list."),
        .init(name: "pageMaxWidth", family: .layout, value: .length(TranscriberMetrics.fixed.pageMaxWidth),
              meaning: "The widest a narrow page grows."),
        .init(name: "pageWideMaxWidth", family: .layout, value: .length(TranscriberMetrics.fixed.pageWideMaxWidth),
              meaning: "The widest a wide page grows."),
        .init(name: "draftEditorMinimumHeight", family: .layout, value: .length(TranscriberMetrics.fixed.draftEditorMinimumHeight),
              meaning: "The least height of the editable answer draft editor."),
        .init(name: "draftSheetWidth", family: .layout, value: .length(TranscriberMetrics.fixed.draftSheetWidth),
              meaning: "The width of the answer draft sheet content."),

        // ═══════════════════════════════════════════════════════
        // MARK: - 8. SETUP - Onboarding setup lengths
        // ═══════════════════════════════════════════════════════
        // CONTENT AND CARDS  ────────────────────────────────────
        // The column of a setup step.
        .init(name: "setupContentWidth", family: .setup, value: .length(TranscriberMetrics.fixed.setupContentWidth),
              meaning: "The content width of the setup surface."),
        .init(name: "setupContentTopPadding", family: .setup, value: .length(TranscriberMetrics.fixed.setupContentTopPadding),
              meaning: "The content top padding of the setup surface."),
        .init(name: "setupCardVerticalPadding", family: .setup, value: .length(TranscriberMetrics.fixed.setupCardVerticalPadding),
              meaning: "The card vertical padding of the setup surface."),

        // CHECK BOX AND RADIO  ──────────────────────────────────
        // The choice marks.
        .init(name: "setupCheckboxSize", family: .setup, value: .length(TranscriberMetrics.fixed.setupCheckboxSize),
              meaning: "The checkbox size of the setup surface."),
        .init(name: "setupCheckboxCheckSize", family: .setup, value: .length(TranscriberMetrics.fixed.setupCheckboxCheckSize),
              meaning: "The checkbox check size of the setup surface."),
        .init(name: "setupCheckboxCorner", family: .setup, value: .length(TranscriberMetrics.fixed.setupCheckboxCorner),
              meaning: "The checkbox corner of the setup surface."),
        .init(name: "setupRadioSize", family: .setup, value: .length(TranscriberMetrics.fixed.setupRadioSize),
              meaning: "The radio size of the setup surface."),
        .init(name: "setupRadioDotSize", family: .setup, value: .length(TranscriberMetrics.fixed.setupRadioDotSize),
              meaning: "The radio dot size of the setup surface."),

        // MARKS AND CHIPS  ──────────────────────────────────────
        // Small signs beside a line.
        .init(name: "setupDownloadGlyphSize", family: .setup, value: .length(TranscriberMetrics.fixed.setupDownloadGlyphSize),
              meaning: "The download glyph size of the setup surface."),
        .init(name: "setupLiveDotSize", family: .setup, value: .length(TranscriberMetrics.fixed.setupLiveDotSize),
              meaning: "The live dot size of the setup surface."),
        .init(name: "setupChipRowGap", family: .setup, value: .length(TranscriberMetrics.fixed.setupChipRowGap),
              meaning: "The chip row gap of the setup surface."),

        // WAVEFORM  ─────────────────────────────────────────────
        // The live level of the microphone check.
        .init(name: "setupWaveformHeight", family: .setup, value: .length(TranscriberMetrics.fixed.setupWaveformHeight),
              meaning: "The waveform height of the setup surface."),
        .init(name: "setupWaveformBarWidth", family: .setup, value: .length(TranscriberMetrics.fixed.setupWaveformBarWidth),
              meaning: "The waveform bar width of the setup surface."),
        .init(name: "setupWaveformPitch", family: .setup, value: .length(TranscriberMetrics.fixed.setupWaveformPitch),
              meaning: "The waveform pitch of the setup surface."),
        .init(name: "setupWaveformCorner", family: .setup, value: .length(TranscriberMetrics.fixed.setupWaveformCorner),
              meaning: "The waveform corner of the setup surface."),
        .init(name: "setupWaveformMinHeight", family: .setup, value: .length(TranscriberMetrics.fixed.setupWaveformMinHeight),
              meaning: "The waveform min height of the setup surface."),

        // ═══════════════════════════════════════════════════════
        // MARK: - 9. CHAT - Chat theme lengths and type
        // ═══════════════════════════════════════════════════════
        .init(name: "chatSidebarWidth", family: .chat, value: .length(TranscriberChatLayout.sidebarWidth),
              meaning: "The width of the chat sidebar column."),
        .init(name: "chatConversationMinimumWidth", family: .chat, value: .length(TranscriberChatLayout.conversationMinimumWidth),
              meaning: "The least width of the chat conversation column."),
        .init(name: "chatInspectorWidth", family: .chat, value: .length(TranscriberChatLayout.inspectorWidth),
              meaning: "The width of the chat inspector column."),
        .init(name: "chatDockMinimumWidth", family: .chat, value: .length(TranscriberChatLayout.dockMinimumWidth),
              meaning: "The narrowest window that holds the chat columns together."),
        .init(name: "chatHistorySearchHeight", family: .chat, value: .length(TranscriberChatLayout.historySearchHeight),
              meaning: "The height of the chat history search field."),
        .init(name: "chatHistoryFooterHeight", family: .chat, value: .length(TranscriberChatLayout.historyFooterHeight),
              meaning: "The height of the chat history footer."),
        .init(name: "chatComposerMinimumHeight", family: .chat, value: .length(TranscriberChatLayout.composerMinimumHeight),
              meaning: "The least height of the chat composer."),
        .init(name: "chatHeaderHeight", family: .chat, value: .length(TranscriberChatLayout.headerHeight),
              meaning: "The height of the chat header."),

        // ═══════════════════════════════════════════════════════
        // MARK: - 10. MARKDOWN - Markdown chat lengths and type
        // ═══════════════════════════════════════════════════════
        .init(name: "markdownBlockSpacing", family: .markdown, value: .length(TranscriberMetrics.fixed.markdownBlockSpacing),
              meaning: "The space between rendered Markdown blocks."),
        .init(name: "markdownBlankHeight", family: .markdown, value: .length(TranscriberMetrics.fixed.markdownBlankHeight),
              meaning: "The height of a blank line in rendered Markdown."),
        .init(name: "markdownHeadingTop1", family: .markdown, value: .length(TranscriberMetrics.fixed.markdownHeadingTop1),
              meaning: "The space above a Markdown heading of level 1."),
        .init(name: "markdownHeadingTop2", family: .markdown, value: .length(TranscriberMetrics.fixed.markdownHeadingTop2),
              meaning: "The space above a Markdown heading of level 2."),
        .init(name: "markdownHeadingTop3", family: .markdown, value: .length(TranscriberMetrics.fixed.markdownHeadingTop3),
              meaning: "The space above a Markdown heading of level 3."),
        .init(name: "markdownHeadingTop4", family: .markdown, value: .length(TranscriberMetrics.fixed.markdownHeadingTop4),
              meaning: "The space above a Markdown heading of level 4."),
        .init(name: "markdownHeadingTop5", family: .markdown, value: .length(TranscriberMetrics.fixed.markdownHeadingTop5),
              meaning: "The space above a Markdown heading of level 5."),
        .init(name: "markdownHeadingTop6", family: .markdown, value: .length(TranscriberMetrics.fixed.markdownHeadingTop6),
              meaning: "The space above a Markdown heading of level 6."),

        // ═══════════════════════════════════════════════════════
        // MARK: - 11. SIZE LADDER - Row heights and avatar sizes
        // ═══════════════════════════════════════════════════════
        .init(name: "rowHeightSidebar", family: .ladder, value: .length(TranscriberRowHeight.sidebar.height),
              meaning: "The row height sidebar size ladder step."),
        .init(name: "rowHeightMenu", family: .ladder, value: .length(TranscriberRowHeight.menu.height),
              meaning: "The row height menu size ladder step."),
        .init(name: "rowHeightList", family: .ladder, value: .length(TranscriberRowHeight.list.height),
              meaning: "The row height list size ladder step."),
        .init(name: "rowHeightTwoLine", family: .ladder, value: .length(TranscriberRowHeight.twoLine.height),
              meaning: "The row height two line size ladder step."),
        .init(name: "avatarChip", family: .ladder, value: .length(TranscriberAvatarSize.chip.side),
              meaning: "The avatar chip size ladder step."),
        .init(name: "avatarRow", family: .ladder, value: .length(TranscriberAvatarSize.row.side),
              meaning: "The avatar row size ladder step."),
        .init(name: "avatarFace", family: .ladder, value: .length(TranscriberAvatarSize.face.side),
              meaning: "The avatar face size ladder step."),
        .init(name: "avatarCard", family: .ladder, value: .length(TranscriberAvatarSize.card.side),
              meaning: "The avatar card size ladder step."),

        // ═══════════════════════════════════════════════════════
        // MARK: - 12. FLUID LENGTHS - Page lengths that follow the container width
        // ═══════════════════════════════════════════════════════
        .init(name: "pageGutter", family: .fluid, value: .fluid(TranscriberFluidLength.pageGutter),
              meaning: "The side margin of a page of cards or a form: 16 up to a page of 400, 24 from 600."),
        .init(name: "fluidCardGap", family: .fluid, value: .fluid(TranscriberFluidLength.fluidCardGap),
              meaning: "The gap between two cards: 12 up to a page of 444, 16 from 593."),
        .init(name: "columnGap", family: .fluid, value: .fluid(TranscriberFluidLength.columnGap),
              meaning: "The gap between two columns of a page: 16 up to a page of 533, 24 from 800."),
        .init(name: "sideColumn", family: .fluid, value: .fluid(TranscriberFluidLength.sideColumn),
              meaning: "A side column of places or names beside the main list."),
        .init(name: "sidePanel", family: .fluid, value: .fluid(TranscriberFluidLength.sidePanel),
              meaning: "A preview, rail or inspector beside the page."),
        .init(name: "blockColumn", family: .fluid, value: .fluid(TranscriberFluidLength.blockColumn),
              meaning: "The block list of the Templates page, beside its editor."),
        .init(name: "exampleColumn", family: .fluid, value: .fluid(TranscriberFluidLength.exampleColumn),
              meaning: "The live example beside the Templates editor."),

        // ═══════════════════════════════════════════════════════
        // MARK: - 13. PAGE GRID - The lines every page lays out on
        // ═══════════════════════════════════════════════════════
        // BARS AND FIXED ROWS  ──────────────────────────────────
        // The rows at the top of a page, from title to search.
        .init(name: "barHeight", family: .grid, value: .length(TranscriberPageGrid.barHeight),
              meaning: "The page bar, always the first row, and the inset of its title."),
        .init(name: "barTitleInset", family: .grid, value: .length(TranscriberPageGrid.barTitleInset),
              meaning: "The inset of the page bar title."),
        .init(name: "pathRowHeight", family: .grid, value: .length(TranscriberPageGrid.pathRowHeight),
              meaning: "The path row, always the second row of a page that has a path."),
        .init(name: "actionsRowHeight", family: .grid, value: .length(TranscriberPageGrid.actionsRowHeight),
              meaning: "The height of the actions row of a page."),
        .init(name: "searchRowHeight", family: .grid, value: .length(TranscriberPageGrid.searchRowHeight),
              meaning: "The height of the search row of a page."),
        .init(name: "pageBarInset", family: .grid, value: .length(TranscriberPageGrid.pageBarInset),
              meaning: "The room over and under a large control in the page bar, and the height that makes."),
        .init(name: "pageBarHeight", family: .grid, value: .length(TranscriberPageGrid.pageBarHeight),
              meaning: "The height of the page bar with its inset over and under a large control."),

        // INSETS AND GAPS  ──────────────────────────────────────
        // Where text and plates start, and the room between cards.
        .init(name: "gutter", family: .grid, value: .length(TranscriberPageGrid.gutter),
              meaning: "The side margin of cards and forms, at every window width."),
        .init(name: "listPlateInset", family: .grid, value: .length(TranscriberPageGrid.listPlateInset),
              meaning: "A list page runs its plates closer to the edge, with the text on a line of its own."),
        .init(name: "listTextInset", family: .grid, value: .length(TranscriberPageGrid.listTextInset),
              meaning: "The inset of the text of a list page."),
        .init(name: "sideListInset", family: .grid, value: .length(TranscriberPageGrid.sideListInset),
              meaning: "The plates of a side list column, as Settings and Templates draw it, on both sides."),
        .init(name: "contentTop", family: .grid, value: .length(TranscriberPageGrid.contentTop),
              meaning: "The first content under the bar on a page of cards, and the gap between two cards."),
        .init(name: "cardGap", family: .grid, value: .length(TranscriberPageGrid.cardGap),
              meaning: "The gap between two cards on the page grid."),

        // COLUMNS  ──────────────────────────────────────────────
        // The greatest width of text, forms and lists.
        .init(name: "readingColumn", family: .grid, value: .length(TranscriberPageGrid.readingColumn),
              meaning: "The width of the reading column of a meeting page."),
        .init(name: "readingText", family: .grid, value: .length(TranscriberPageGrid.readingText),
              meaning: "The widest reading text of a meeting page."),
        .init(name: "formColumn", family: .grid, value: .length(TranscriberPageGrid.formColumn),
              meaning: "The width of a form column."),
        .init(name: "wideColumn", family: .grid, value: .length(TranscriberPageGrid.wideColumn),
              meaning: "The widest list, table or chart page, centred beyond it."),
        .init(name: "mainListMinimum", family: .grid, value: .length(TranscriberPageGrid.mainListMinimum),
              meaning: "The least a main list keeps while other panes stand beside it."),

        // SIDE PREVIEW  ─────────────────────────────────────────
        // How wide the panel beside a list is and how it grows.
        .init(name: "previewCompact", family: .grid, value: .length(TranscriberPageGrid.previewCompact),
              meaning: "The preview pane: compact, regular, then a share of the pane above `previewGrowthStart`."),
        .init(name: "preview", family: .grid, value: .length(TranscriberPageGrid.preview),
              meaning: "The width of the preview pane."),
        .init(name: "previewMaximum", family: .grid, value: .length(TranscriberPageGrid.previewMaximum),
              meaning: "The widest the preview pane grows."),
        .init(name: "previewGrowthStart", family: .grid, value: .length(TranscriberPageGrid.previewGrowthStart),
              meaning: "The page width at which the preview pane starts to grow."),
        .init(name: "previewGrowth", family: .grid, value: .length(TranscriberPageGrid.previewGrowth),
              meaning: "The share the preview pane takes beyond its growth start."),

        // BREAKPOINTS  ──────────────────────────────────────────
        // The widths where a page changes its form.
        .init(name: "narrowBreakpoint", family: .grid, value: .length(TranscriberPageGrid.narrowBreakpoint),
              meaning: "One column below this page width. Insights and Templates change at `twoColumnBreakpoint`."),
        .init(name: "twoColumnBreakpoint", family: .grid, value: .length(TranscriberPageGrid.twoColumnBreakpoint),
              meaning: "The page width where Insights and Templates change to two columns."),

        // ═══════════════════════════════════════════════════════
        // MARK: - 14. ELEVATION - Depth steps of floating surfaces
        // ═══════════════════════════════════════════════════════
        .init(name: "drag", family: .elevation, value: .elevation(TranscriberElevation.drag),
              meaning: "A card or row held by the pointer."),
        .init(name: "floating", family: .elevation, value: .elevation(TranscriberElevation.floating),
              meaning: "A bubble, a sheet inside the window or a side panel over its page."),
        .init(name: "overlay", family: .elevation, value: .elevation(TranscriberElevation.overlay),
              meaning: "A menu, panel or tour card in front of everything in the window."),
        .init(name: "spotlight", family: .elevation, value: .elevation(TranscriberElevation.spotlight),
              meaning: "The global search panel alone."),

        // ═══════════════════════════════════════════════════════
        // MARK: - 15. OVERLAY MOTION - Motion of the overlay artwork
        // ═══════════════════════════════════════════════════════
        // ENTRANCE  ─────────────────────────────────────────────
        // How long each artwork takes to arrive.
        .init(name: "popIn", family: .motion, value: .number(Double(TranscriberTheme.MotionTokens.popIn)),
              meaning: "Pop-up entrance duration, and the scale step when a pop-up opens."),
        .init(name: "popScale", family: .motion, value: .number(Double(TranscriberTheme.MotionTokens.popScale)),
              meaning: "The scale step when a pop up opens."),
        .init(name: "riseDuration", family: .motion, value: .number(Double(TranscriberTheme.MotionTokens.riseDuration)),
              meaning: "How long an overlay surface takes to rise into place."),
        .init(name: "bloomDuration", family: .motion, value: .number(Double(TranscriberTheme.MotionTokens.bloomDuration)),
              meaning: "How long an overlay surface takes to bloom into place."),
        .init(name: "driftDuration", family: .motion, value: .number(Double(TranscriberTheme.MotionTokens.driftDuration)),
              meaning: "How long an overlay surface takes to drift into place."),
        .init(name: "dropDuration", family: .motion, value: .number(Double(TranscriberTheme.MotionTokens.dropDuration)),
              meaning: "How long an overlay surface takes to drop into place."),
        .init(name: "typewriterDuration", family: .motion, value: .number(Double(TranscriberTheme.MotionTokens.typewriterDuration)),
              meaning: "How long a typewriter entrance takes."),

        // DELAYS AND BOUNCE  ────────────────────────────────────
        // When a part starts and how far it swings past its place.
        .init(name: "entranceDelay", family: .motion, value: .number(Double(TranscriberTheme.MotionTokens.entranceDelay)),
              meaning: "The delay before an overlay entrance starts."),
        .init(name: "driftDelay", family: .motion, value: .number(Double(TranscriberTheme.MotionTokens.driftDelay)),
              meaning: "The delay before a drifting overlay starts."),
        .init(name: "riseBounce", family: .motion, value: .number(Double(TranscriberTheme.MotionTokens.riseBounce)),
              meaning: "The spring bounce of a rising overlay entrance."),
        .init(name: "bloomBounce", family: .motion, value: .number(Double(TranscriberTheme.MotionTokens.bloomBounce)),
              meaning: "The spring bounce of a blooming overlay entrance."),
        .init(name: "dropBounce", family: .motion, value: .number(Double(TranscriberTheme.MotionTokens.dropBounce)),
              meaning: "The spring bounce of a dropping overlay entrance."),

        // URGENCY  ──────────────────────────────────────────────
        // The last moments before a meeting starts.
        .init(name: "urgencyWindow", family: .motion, value: .number(Double(TranscriberTheme.MotionTokens.urgencyWindow)),
              meaning: "The urgency window before a meeting, the go moment, the start sweep and the settle time after the start."),
        .init(name: "goMoment", family: .motion, value: .number(Double(TranscriberTheme.MotionTokens.goMoment)),
              meaning: "The moment an urgency countdown reaches its meeting."),
        .init(name: "urgencySweep", family: .motion, value: .number(Double(TranscriberTheme.MotionTokens.urgencySweep)),
              meaning: "The sweep that runs at the go moment."),
        .init(name: "settleAfterStart", family: .motion, value: .number(Double(TranscriberTheme.MotionTokens.settleAfterStart)),
              meaning: "The settle time after a meeting starts."),

        // ═══════════════════════════════════════════════════════
        // MARK: - 16. EASING - Easing curves by name
        // ═══════════════════════════════════════════════════════
        .init(name: "standard", family: .easing, value: .easing(TranscriberTheme.EasingTokens.standard),
              meaning: "The standard easing curve of the overlay artwork."),
        .init(name: "soft", family: .easing, value: .easing(TranscriberTheme.EasingTokens.soft),
              meaning: "The soft easing curve of the overlay artwork."),
        .init(name: "linear", family: .easing, value: .easing(TranscriberTheme.EasingTokens.linear),
              meaning: "The linear easing curve of the overlay artwork."),

        // ═══════════════════════════════════════════════════════
        // MARK: - 17. ARTWORK - Overlay artwork values
        // ═══════════════════════════════════════════════════════
        // GLASS AND DESKTOP  ────────────────────────────────────
        // The card material and the dimming behind it.
        .init(name: "glassTintOpacity", family: .artwork, value: .number(Double(TranscriberTheme.ArtworkTokens.glassTintOpacity)),
              meaning: "Tint, fill and border opacities of the glass overlay surface."),
        .init(name: "glassFillOpacity", family: .artwork, value: .number(Double(TranscriberTheme.ArtworkTokens.glassFillOpacity)),
              meaning: "The fill opacity of the glass overlay surface."),
        .init(name: "glassBorderOpacity", family: .artwork, value: .number(Double(TranscriberTheme.ArtworkTokens.glassBorderOpacity)),
              meaning: "The border opacity of the glass overlay surface."),
        .init(name: "desktopDimFloor", family: .artwork, value: .number(Double(TranscriberTheme.ArtworkTokens.desktopDimFloor)),
              meaning: "The least the veil darkens the blurred desktop behind it."),
        .init(name: "desktopDimReducedTransparency", family: .artwork, value: .number(Double(TranscriberTheme.ArtworkTokens.desktopDimReducedTransparency)),
              meaning: "The plain dark layer over the sharp desktop when macOS reduces transparency."),

        // GLOW  ─────────────────────────────────────────────────
        // The light around the artwork, at rest and when it grows.
        .init(name: "glowRestOpacity", family: .artwork, value: .number(Double(TranscriberTheme.ArtworkTokens.glowRestOpacity)),
              meaning: "Urgency glow at rest."),
        .init(name: "glowBoost", family: .artwork, value: .number(Double(TranscriberTheme.ArtworkTokens.glowBoost)),
              meaning: "How far urgency builds the glow up."),
        .init(name: "glowRadius", family: .artwork, value: .number(Double(TranscriberTheme.ArtworkTokens.glowRadius)),
              meaning: "The radius of the urgency glow."),
        .init(name: "glowRadiusGrowth", family: .artwork, value: .number(Double(TranscriberTheme.ArtworkTokens.glowRadiusGrowth)),
              meaning: "How far the urgency glow radius grows."),
        .init(name: "sunGlowRadius", family: .artwork, value: .number(Double(TranscriberTheme.ArtworkTokens.sunGlowRadius)),
              meaning: "Synthwave sun glow at rest and how far build-up and a flare widen it, and the softer glow on the horizon grid lines."),
        .init(name: "sunGlowBuildUpGrowth", family: .artwork, value: .number(Double(TranscriberTheme.ArtworkTokens.sunGlowBuildUpGrowth)),
              meaning: "How far build up widens the sun glow."),
        .init(name: "sunGlowFlareGrowth", family: .artwork, value: .number(Double(TranscriberTheme.ArtworkTokens.sunGlowFlareGrowth)),
              meaning: "How far a flare widens the sun glow."),
        .init(name: "gridGlowRadius", family: .artwork, value: .number(Double(TranscriberTheme.ArtworkTokens.gridGlowRadius)),
              meaning: "The grid glow radius of the overlay artwork."),

        // SHADER QUALITY  ───────────────────────────────────────
        // The drawing scale and the frame times that change it.
        .init(name: "shaderScaleFloor", family: .artwork, value: .number(Double(TranscriberTheme.ArtworkTokens.shaderScaleFloor)),
              meaning: "Shader quality tiers and the GPU frame thresholds that move between them, in milliseconds."),
        .init(name: "shaderScaleStandard", family: .artwork, value: .number(Double(TranscriberTheme.ArtworkTokens.shaderScaleStandard)),
              meaning: "The usual shader scale tier."),
        .init(name: "shaderScaleFull", family: .artwork, value: .number(Double(TranscriberTheme.ArtworkTokens.shaderScaleFull)),
              meaning: "The full shader scale tier."),
        .init(name: "shaderSlowFrameMs", family: .artwork, value: .number(Double(TranscriberTheme.ArtworkTokens.shaderSlowFrameMs)),
              meaning: "The frame time that moves a shader to a slower tier."),
        .init(name: "shaderCheapFrameMs", family: .artwork, value: .number(Double(TranscriberTheme.ArtworkTokens.shaderCheapFrameMs)),
              meaning: "The frame time that moves a shader to a cheaper tier."),

        // ═══════════════════════════════════════════════════════
        // MARK: - 18. TYPE - Type roles, sizes and weights
        // ═══════════════════════════════════════════════════════
        // TITLES  ───────────────────────────────────────────────
        // From a page title down to a headline.
        .init(name: "title1", family: .type, value: .textStyle(size: 20, weight: 500, design: "default"),
              meaning: "The title1 type role at 20 points with medium weight."),
        .init(name: "title2", family: .type, value: .textStyle(size: 20, weight: 500, design: "default"),
              meaning: "The title2 type role at 20 points with medium weight."),
        .init(name: "title2Semibold", family: .type, value: .textStyle(size: 20, weight: 600, design: "default"),
              meaning: "The title2Semibold type role at 20 points with semibold weight."),
        .init(name: "title3", family: .type, value: .textStyle(size: 16, weight: 500, design: "default"),
              meaning: "The title3 type role at 16 points with medium weight."),
        .init(name: "headline", family: .type, value: .textStyle(size: 13, weight: 600, design: "default"),
              meaning: "The headline type role at 13 points with semibold weight."),

        // BODY  ─────────────────────────────────────────────────
        // Long text and the words of a control.
        .init(name: "reading", family: .type, value: .textStyle(size: 16, weight: 400, design: "default"),
              meaning: "The reading type role at 16 points with regular weight."),
        .init(name: "body", family: .type, value: .textStyle(size: 13, weight: 400, design: "default"),
              meaning: "The body type role at 13 points with regular weight."),
        .init(name: "bodyMedium", family: .type, value: .textStyle(size: 13, weight: 500, design: "default"),
              meaning: "The bodyMedium type role at 13 points with medium weight."),

        // SMALL TEXT  ───────────────────────────────────────────
        // Callouts and captions under or beside the body.
        .init(name: "callout", family: .type, value: .textStyle(size: 13, weight: 400, design: "default"),
              meaning: "The callout type role at 13 points with regular weight."),
        .init(name: "calloutMedium", family: .type, value: .textStyle(size: 13, weight: 500, design: "default"),
              meaning: "The calloutMedium type role at 13 points with medium weight."),
        .init(name: "calloutSemibold", family: .type, value: .textStyle(size: 13, weight: 600, design: "default"),
              meaning: "The calloutSemibold type role at 13 points with semibold weight."),
        .init(name: "caption", family: .type, value: .textStyle(size: 13, weight: 400, design: "default"),
              meaning: "The caption type role at 13 points with regular weight."),
        .init(name: "captionMedium", family: .type, value: .textStyle(size: 13, weight: 500, design: "default"),
              meaning: "The captionMedium type role at 13 points with medium weight."),
        .init(name: "captionSemibold", family: .type, value: .textStyle(size: 13, weight: 600, design: "default"),
              meaning: "The captionSemibold type role at 13 points with semibold weight."),

        // HEADINGS AND METADATA  ────────────────────────────────
        // Section names, dates, counts and pane titles.
        .init(name: "sectionHeading", family: .type, value: .textStyle(size: 13, weight: 600, design: "default"),
              meaning: "The sectionHeading type role at 13 points with semibold weight."),
        .init(name: "metadata", family: .type, value: .textStyle(size: 11, weight: 500, design: "default"),
              meaning: "The metadata type role at 11 points with medium weight."),
        .init(name: "metadataMonospaced", family: .type, value: .textStyle(size: 11, weight: 500, design: "monospaced"),
              meaning: "The metadataMonospaced type role at 11 points with medium weight in a monospaced design."),
        .init(name: "paneTitle", family: .type, value: .textStyle(size: 16, weight: 600, design: "default"),
              meaning: "The paneTitle type role at 16 points with semibold weight."),

        // CODE, VARIANTS AND FAMILY  ────────────────────────────
        // Special cuts, and the font the app is set in.
        .init(name: "inlineCode", family: .type, value: .textStyle(size: 13, weight: 400, design: "monospaced"),
              meaning: "The inlineCode type role at 13 points with regular weight in a monospaced design."),
        .init(name: "title3Semibold", family: .type, value: .textStyle(size: 16, weight: 600, design: "default"),
              meaning: "The title3Semibold type role at 16 points with semibold weight."),
        .init(name: "metadataRegular", family: .type, value: .textStyle(size: 11, weight: 400, design: "default"),
              meaning: "The metadataRegular type role at 11 points with regular weight."),
        .init(name: "fontFamily", family: .type, value: .string(AppFonts.family),
              meaning: "The font family every type role draws in."),

        // ═══════════════════════════════════════════════════════
        // MARK: - 19. CHROME MOTION - Chrome durations and curves
        // ═══════════════════════════════════════════════════════
        // CHANGES  ──────────────────────────────────────────────
        // A reply to a click, a page change and a reveal.
        .init(name: "feedbackDuration", family: .chromeMotion, value: .duration(TranscriberMotion.feedbackDuration),
              meaning: "The feedback duration chrome motion value."),
        .init(name: "navigationDuration", family: .chromeMotion, value: .duration(TranscriberMotion.navigationDuration),
              meaning: "The navigation duration chrome motion value."),
        .init(name: "revealDuration", family: .chromeMotion, value: .duration(TranscriberMotion.revealDuration),
              meaning: "The reveal duration chrome motion value."),

        // PRESS AND HOVER  ──────────────────────────────────────
        // How fast a control answers the pointer.
        .init(name: "pressInDuration", family: .chromeMotion, value: .duration(TranscriberMotion.pressInDuration),
              meaning: "The press in duration chrome motion value."),
        .init(name: "pressReleaseDuration", family: .chromeMotion, value: .duration(TranscriberMotion.pressReleaseDuration),
              meaning: "The press release duration chrome motion value."),
        .init(name: "hoverDuration", family: .chromeMotion, value: .duration(TranscriberMotion.hoverDuration),
              meaning: "How long a row or result takes to answer the pointer moving over it."),

        // EFFECTS  ──────────────────────────────────────────────
        // Sweeps, glows and marks that repeat.
        .init(name: "completionSweepDuration", family: .chromeMotion, value: .duration(TranscriberMotion.completionSweepDuration),
              meaning: "How long the sweep takes to draw the completion outline once around the notch."),
        .init(name: "edgeGlowDuration", family: .chromeMotion, value: .duration(TranscriberMotion.edgeGlowDuration),
              meaning: "How long the notch edge glow takes to settle back after an edge event."),
        .init(name: "pressedScale", family: .chromeMotion, value: .number(Double(TranscriberMotion.pressedScale)),
              meaning: "The visual scale of a pressed control."),
        .init(name: "pulse", family: .chromeMotion, value: .animation(TranscriberMotion.pulse),
              meaning: "A loop that goes and returns, for a mark that draws attention without leaving its place."),
        .init(name: "spin", family: .chromeMotion, value: .animation(TranscriberMotion.spin),
              meaning: "A loop that turns without returning, for a mark that shows work still running."),

        // ═══════════════════════════════════════════════════════
        // MARK: - 20. CHART - Chart colors, sizes and motion
        // ═══════════════════════════════════════════════════════
        // DATA MOTION  ──────────────────────────────────────────
        // How bars, cells and slices arrive and change.
        .init(name: "reveal", family: .chart, value: .number(Double(TranscriberChartMotion.reveal)),
              meaning: "How long a chart takes to appear."),
        .init(name: "barStaggerWindow", family: .chart, value: .number(Double(TranscriberChartMotion.barStaggerWindow)),
              meaning: "The window over which chart bars start one after another."),
        .init(name: "heatmapSweep", family: .chart, value: .number(Double(TranscriberChartMotion.heatmapSweep)),
              meaning: "How long a sweep takes to cross heatmap columns."),
        .init(name: "cellSettle", family: .chart, value: .number(Double(TranscriberChartMotion.cellSettle)),
              meaning: "How long a heatmap cell takes to settle."),
        .init(name: "sparklineDraw", family: .chart, value: .number(Double(TranscriberChartMotion.sparklineDraw)),
              meaning: "How long a sparkline takes to draw."),
        .init(name: "pieTick", family: .chart, value: .number(Double(TranscriberChartMotion.pieTick)),
              meaning: "How long a pie tick takes."),
        .init(name: "morph", family: .chart, value: .number(Double(TranscriberChartMotion.morph)),
              meaning: "How long a chart takes to morph between data."),

        // TOOLTIP AND LOADING MOTION  ───────────────────────────
        // Fades, reduced motion and the shimmer.
        .init(name: "tooltipFadeOutDelay", family: .chart, value: .number(Double(TranscriberChartMotion.tooltipFadeOutDelay)),
              meaning: "The delay before a chart tooltip fades out."),
        .init(name: "tooltipFadeIn", family: .chart, value: .number(Double(TranscriberChartMotion.tooltipFadeIn)),
              meaning: "How long a chart tooltip takes to fade in."),
        .init(name: "tooltipFadeOut", family: .chart, value: .number(Double(TranscriberChartMotion.tooltipFadeOut)),
              meaning: "How long a chart tooltip takes to fade out."),
        .init(name: "reducedMotionFade", family: .chart, value: .number(Double(TranscriberChartMotion.reducedMotionFade)),
              meaning: "The short fade a chart keeps under Reduce Motion."),
        .init(name: "shimmerSweep", family: .chart, value: .number(Double(TranscriberChartMotion.shimmerSweep)),
              meaning: "How long a shimmer sweep takes to cross."),

        // EASING CURVE  ─────────────────────────────────────────
        // The four points of the chart curve.
        .init(name: "curveX1", family: .chart, value: .number(Double(TranscriberChartMotion.curveX1)),
              meaning: "The first control point of the chart timing curve on the time axis."),
        .init(name: "curveY1", family: .chart, value: .number(Double(TranscriberChartMotion.curveY1)),
              meaning: "The first control point of the chart timing curve on the value axis."),
        .init(name: "curveX2", family: .chart, value: .number(Double(TranscriberChartMotion.curveX2)),
              meaning: "The second control point of the chart timing curve on the time axis."),
        .init(name: "curveY2", family: .chart, value: .number(Double(TranscriberChartMotion.curveY2)),
              meaning: "The second control point of the chart timing curve on the value axis."),

        // SPRINGS  ──────────────────────────────────────────────
        // The crosshair and tooltip that follow the pointer.
        .init(name: "crosshairStiffness", family: .chart, value: .number(Double(TranscriberChartMotion.crosshairStiffness)),
              meaning: "The stiffness of the chart crosshair spring."),
        .init(name: "crosshairDamping", family: .chart, value: .number(Double(TranscriberChartMotion.crosshairDamping)),
              meaning: "The damping of the chart crosshair spring."),
        .init(name: "tooltipStiffness", family: .chart, value: .number(Double(TranscriberChartMotion.tooltipStiffness)),
              meaning: "The stiffness of the chart tooltip spring."),
        .init(name: "tooltipDamping", family: .chart, value: .number(Double(TranscriberChartMotion.tooltipDamping)),
              meaning: "The damping of the chart tooltip spring."),

        // GRID AND BARS  ────────────────────────────────────────
        // The grid, the bar shape and the washes over them.
        .init(name: "plotMargin", family: .chart, value: .number(Double(TranscriberChartMetrics.plotMargin)),
              meaning: "The plot margin of a chart."),
        .init(name: "preferredAspect", family: .chart, value: .number(Double(TranscriberChartMetrics.preferredAspect)),
              meaning: "The preferred aspect of a chart."),
        .init(name: "gridDashOn", family: .chart, value: .number(Double(TranscriberChartMetrics.gridDashOn)),
              meaning: "The grid dash on of a chart."),
        .init(name: "gridDashOff", family: .chart, value: .number(Double(TranscriberChartMetrics.gridDashOff)),
              meaning: "The grid dash off of a chart."),
        .init(name: "gridRowCount", family: .chart, value: .number(Double(TranscriberChartMetrics.gridRowCount)),
              meaning: "The grid row count of a chart."),
        .init(name: "barCornerRadius", family: .chart, value: .number(Double(TranscriberChartMetrics.barCornerRadius)),
              meaning: "The bar corner radius of a chart."),
        .init(name: "barSlotInset", family: .chart, value: .number(Double(TranscriberChartMetrics.barSlotInset)),
              meaning: "The bar slot inset of a chart."),
        .init(name: "peakWash", family: .chart, value: .number(Double(TranscriberChartMetrics.peakWash)),
              meaning: "The peak wash of a chart."),
        .init(name: "pastStreakOpacity", family: .chart, value: .number(Double(TranscriberChartMetrics.pastStreakOpacity)),
              meaning: "The past streak opacity of a chart."),
        .init(name: "zeroBarHeight", family: .chart, value: .number(Double(TranscriberChartMetrics.zeroBarHeight)),
              meaning: "The zero bar height of a chart."),
        .init(name: "dimmedOpacity", family: .chart, value: .number(Double(TranscriberChartMetrics.dimmedOpacity)),
              meaning: "The dimmed opacity of a chart."),

        // PLOT AND AXIS  ────────────────────────────────────────
        // The height of a chart and the room around it.
        .init(name: "plotHeight", family: .chart, value: .number(Double(TranscriberChartMetrics.plotHeight)),
              meaning: "The plot height of a chart."),
        .init(name: "plotHeightNarrow", family: .chart, value: .number(Double(TranscriberChartMetrics.plotHeightNarrow)),
              meaning: "The plot height narrow of a chart."),
        .init(name: "plotHeightStory", family: .chart, value: .number(Double(TranscriberChartMetrics.plotHeightStory)),
              meaning: "The plot height story of a chart."),
        .init(name: "plotLeadingMargin", family: .chart, value: .number(Double(TranscriberChartMetrics.plotLeadingMargin)),
              meaning: "The plot leading margin of a chart."),
        .init(name: "plotTrailingMargin", family: .chart, value: .number(Double(TranscriberChartMetrics.plotTrailingMargin)),
              meaning: "The plot trailing margin of a chart."),
        .init(name: "plotTopMargin", family: .chart, value: .number(Double(TranscriberChartMetrics.plotTopMargin)),
              meaning: "The plot top margin of a chart."),
        .init(name: "axisLabelGap", family: .chart, value: .number(Double(TranscriberChartMetrics.axisLabelGap)),
              meaning: "The axis label gap of a chart."),
        .init(name: "axisLabelSize", family: .chart, value: .number(Double(TranscriberChartMetrics.axisLabelSize)),
              meaning: "The axis label size of a chart."),

        // CHART CARD  ───────────────────────────────────────────
        // The card that holds a chart, and its tooltip.
        .init(name: "chartCardHeight", family: .chart, value: .number(Double(TranscriberChartMetrics.chartCardHeight)),
              meaning: "The chart card height of a chart."),
        .init(name: "chartCardHeightNarrow", family: .chart, value: .number(Double(TranscriberChartMetrics.chartCardHeightNarrow)),
              meaning: "The chart card height narrow of a chart."),
        .init(name: "chartCardPadding", family: .chart, value: .number(Double(TranscriberChartMetrics.chartCardPadding)),
              meaning: "The chart card padding of a chart."),
        .init(name: "tooltipCornerRadius", family: .chart, value: .number(Double(TranscriberChartMetrics.tooltipCornerRadius)),
              meaning: "The tooltip corner radius of a chart."),

        // HEATMAP  ──────────────────────────────────────────────
        // The cells of the activity map and their card.
        .init(name: "cellHeight", family: .chart, value: .number(Double(TranscriberChartMetrics.cellHeight)),
              meaning: "The cell height of a chart."),
        .init(name: "cellHeightNarrow", family: .chart, value: .number(Double(TranscriberChartMetrics.cellHeightNarrow)),
              meaning: "The cell height narrow of a chart."),
        .init(name: "cellGap", family: .chart, value: .number(Double(TranscriberChartMetrics.cellGap)),
              meaning: "The cell gap of a chart."),
        .init(name: "cellCornerRadius", family: .chart, value: .number(Double(TranscriberChartMetrics.cellCornerRadius)),
              meaning: "The cell corner radius of a chart."),
        .init(name: "cellEntranceScale", family: .chart, value: .number(Double(TranscriberChartMetrics.cellEntranceScale)),
              meaning: "The cell entrance scale of a chart."),
        .init(name: "heatmapWidth", family: .chart, value: .number(Double(TranscriberChartMetrics.heatmapWidth)),
              meaning: "The heatmap width of a chart."),
        .init(name: "heatmapWidthNarrow", family: .chart, value: .number(Double(TranscriberChartMetrics.heatmapWidthNarrow)),
              meaning: "The heatmap width narrow of a chart."),
        .init(name: "heatmapCardWidth", family: .chart, value: .number(Double(TranscriberChartMetrics.heatmapCardWidth)),
              meaning: "The heatmap card width of a chart."),
        .init(name: "heatmapCardHeight", family: .chart, value: .number(Double(TranscriberChartMetrics.heatmapCardHeight)),
              meaning: "The heatmap card height of a chart."),
        .init(name: "heatmapCardHeightNarrow", family: .chart, value: .number(Double(TranscriberChartMetrics.heatmapCardHeightNarrow)),
              meaning: "The heatmap card height narrow of a chart."),

        // LEGEND  ───────────────────────────────────────────────
        // The swatch beside a series name.
        .init(name: "legendSwatchSize", family: .chart, value: .number(Double(TranscriberChartMetrics.legendSwatchSize)),
              meaning: "The legend swatch size of a chart."),
        .init(name: "legendSwatchRadius", family: .chart, value: .number(Double(TranscriberChartMetrics.legendSwatchRadius)),
              meaning: "The legend swatch radius of a chart."),
        .init(name: "legendGap", family: .chart, value: .number(Double(TranscriberChartMetrics.legendGap)),
              meaning: "The legend gap of a chart."),

        // SPARKLINE  ────────────────────────────────────────────
        // The small line beside a number.
        .init(name: "barGradientFloor", family: .chart, value: .number(Double(TranscriberChartMetrics.barGradientFloor)),
              meaning: "The bar gradient floor of a chart."),
        .init(name: "sparklineWidth", family: .chart, value: .number(Double(TranscriberChartMetrics.sparklineWidth)),
              meaning: "The sparkline width of a chart."),
        .init(name: "sparklineWidthNarrow", family: .chart, value: .number(Double(TranscriberChartMetrics.sparklineWidthNarrow)),
              meaning: "The sparkline width narrow of a chart."),
        .init(name: "sparklineHeight", family: .chart, value: .number(Double(TranscriberChartMetrics.sparklineHeight)),
              meaning: "The sparkline height of a chart."),
        .init(name: "sparklineLineWidth", family: .chart, value: .number(Double(TranscriberChartMetrics.sparklineLineWidth)),
              meaning: "The sparkline line width of a chart."),
        .init(name: "sparklineFillOpacity", family: .chart, value: .number(Double(TranscriberChartMetrics.sparklineFillOpacity)),
              meaning: "The sparkline fill opacity of a chart."),
        .init(name: "sparklineFloor", family: .chart, value: .number(Double(TranscriberChartMetrics.sparklineFloor)),
              meaning: "The sparkline floor of a chart."),
        .init(name: "sparklineDotSize", family: .chart, value: .number(Double(TranscriberChartMetrics.sparklineDotSize)),
              meaning: "The sparkline dot size of a chart."),

        // DONUT  ────────────────────────────────────────────────
        // The ring, its gaps and its hover.
        .init(name: "donutSize", family: .chart, value: .number(Double(TranscriberChartMetrics.donutSize)),
              meaning: "The donut size of a chart."),
        .init(name: "donutSizeNarrow", family: .chart, value: .number(Double(TranscriberChartMetrics.donutSizeNarrow)),
              meaning: "The donut size narrow of a chart."),
        .init(name: "donutThickness", family: .chart, value: .number(Double(TranscriberChartMetrics.donutThickness)),
              meaning: "The donut thickness of a chart."),
        .init(name: "donutSliceGap", family: .chart, value: .number(Double(TranscriberChartMetrics.donutSliceGap)),
              meaning: "The donut slice gap of a chart."),
        .init(name: "donutHoverGrowth", family: .chart, value: .number(Double(TranscriberChartMetrics.donutHoverGrowth)),
              meaning: "The donut hover growth of a chart."),

        // BADGES AND ACHIEVEMENTS  ──────────────────────────────
        // Medals, tiles and tier marks.
        .init(name: "legendDotSize", family: .chart, value: .number(Double(TranscriberChartMetrics.legendDotSize)),
              meaning: "The legend dot size of a chart."),
        .init(name: "badgeSize", family: .chart, value: .number(Double(TranscriberChartMetrics.badgeSize)),
              meaning: "The badge size of a chart."),
        .init(name: "badgeSizeLarge", family: .chart, value: .number(Double(TranscriberChartMetrics.badgeSizeLarge)),
              meaning: "The badge size large of a chart."),
        .init(name: "badgeRingWidth", family: .chart, value: .number(Double(TranscriberChartMetrics.badgeRingWidth)),
              meaning: "The badge ring width of a chart."),
        .init(name: "achievementCardWidth", family: .chart, value: .number(Double(TranscriberChartMetrics.achievementCardWidth)),
              meaning: "The achievement card width of a chart."),
        .init(name: "achievementTileMinWidth", family: .chart, value: .number(Double(TranscriberChartMetrics.achievementTileMinWidth)),
              meaning: "The achievement tile min width of a chart."),
        .init(name: "tierPipSize", family: .chart, value: .number(Double(TranscriberChartMetrics.tierPipSize)),
              meaning: "The tier pip size of a chart."),

        // ═══════════════════════════════════════════════════════
        // MARK: - 21. STROKES - Stroke widths and their roles
        // ═══════════════════════════════════════════════════════
        .init(name: "strokeMedium", family: .stroke, value: .length(TranscriberMetrics.fixed.strokeMedium),
              meaning: "A stroke above the hairline for a rule over a fill."),
        .init(name: "strokeStrong", family: .stroke, value: .length(TranscriberMetrics.fixed.strokeStrong),
              meaning: "A two point stroke for a rule apart from every fill."),
        .init(name: "strokeCursorRing", family: .stroke, value: .length(TranscriberMetrics.fixed.strokeCursorRing),
              meaning: "The ring stroke of the computer use cursor."),
        .init(name: "strokeHairlineHalf", family: .stroke, value: .length(TranscriberMetrics.fixed.strokeHairlineHalf),
              meaning: "Half a hairline for the edge of a drawn notes table box. It never follows the zoom, like the hairline."),

        // ═══════════════════════════════════════════════════════
        // MARK: - 22. LAYERS - Stacking order of views
        // ═══════════════════════════════════════════════════════
        .init(name: "raised", family: .layer, value: .layer(TranscriberLayer.raised),
              meaning: "A part raised over the row or card beside it."),
        .init(name: "cover", family: .layer, value: .layer(TranscriberLayer.cover),
              meaning: "A sheet or overlay covering the page under it."),
        .init(name: "panel", family: .layer, value: .layer(TranscriberLayer.panel),
              meaning: "A panel in front of the page and its scaffolding."),
        .init(name: "toast", family: .layer, value: .layer(TranscriberLayer.toast),
              meaning: "A tour invitation or notice in front of every panel."),

        // ═══════════════════════════════════════════════════════
        // MARK: - 23. WINDOW LEVELS - Floating window levels
        // ═══════════════════════════════════════════════════════
        .init(name: "floating", family: .windowLevel, value: .windowLevel(TranscriberWindowLevel.floating),
              meaning: "A floating panel or popover over the main window."),
        .init(name: "guide", family: .windowLevel, value: .windowLevel(TranscriberWindowLevel.guide),
              meaning: "A guide one step above a floating panel."),
        .init(name: "status", family: .windowLevel, value: .windowLevel(TranscriberWindowLevel.status),
              meaning: "A surface that stands with the menu bar surfaces."),
        .init(name: "menu", family: .windowLevel, value: .windowLevel(TranscriberWindowLevel.menu),
              meaning: "A menu panel over every other window."),
        .init(name: "veil", family: .windowLevel, value: .windowLevel(TranscriberWindowLevel.veil),
              meaning: "The veil over every display for a full-screen notice."),
        .init(name: "notice", family: .windowLevel, value: .windowLevel(TranscriberWindowLevel.notice),
              meaning: "A notice that stands over system windows."),

        // ═══════════════════════════════════════════════════════
        // MARK: - 24. PLAIN STEPS - Plain step values with no scaling
        // ═══════════════════════════════════════════════════════
        // SPACE  ────────────────────────────────────────────────
        // Raw distances in points.
        .init(name: "space2", family: .step, value: .length(TranscriberStep.space2),
              meaning: "A plain gap step of 2 points."),
        .init(name: "space3", family: .step, value: .length(TranscriberStep.space3),
              meaning: "A plain gap step of 3 points."),
        .init(name: "space4", family: .step, value: .length(TranscriberStep.space4),
              meaning: "A plain gap step of 4 points."),
        .init(name: "space5", family: .step, value: .length(TranscriberStep.space5),
              meaning: "A plain gap step of 5 points."),
        .init(name: "space6", family: .step, value: .length(TranscriberStep.space6),
              meaning: "A plain gap step of 6 points."),
        .init(name: "space8", family: .step, value: .length(TranscriberStep.space8),
              meaning: "A plain gap step of 8 points."),
        .init(name: "space9", family: .step, value: .length(TranscriberStep.space9),
              meaning: "A plain gap step of 9 points."),
        .init(name: "space10", family: .step, value: .length(TranscriberStep.space10),
              meaning: "A plain gap step of 10 points."),
        .init(name: "space12", family: .step, value: .length(TranscriberStep.space12),
              meaning: "A plain gap step of 12 points."),
        .init(name: "space14", family: .step, value: .length(TranscriberStep.space14),
              meaning: "A plain gap step of 14 points."),
        .init(name: "space16", family: .step, value: .length(TranscriberStep.space16),
              meaning: "A plain gap step of 16 points."),
        .init(name: "space20", family: .step, value: .length(TranscriberStep.space20),
              meaning: "A plain gap step of 20 points."),
        .init(name: "space24", family: .step, value: .length(TranscriberStep.space24),
              meaning: "A plain gap step of 24 points."),
        .init(name: "space32", family: .step, value: .length(TranscriberStep.space32),
              meaning: "A plain gap step of 32 points."),

        // CORNERS  ──────────────────────────────────────────────
        // Raw corner radii in points.
        .init(name: "corner1", family: .step, value: .length(TranscriberStep.corner1),
              meaning: "A plain corner step of 1 points."),
        .init(name: "corner2", family: .step, value: .length(TranscriberStep.corner2),
              meaning: "A plain corner step of 2 points."),
        .init(name: "corner3", family: .step, value: .length(TranscriberStep.corner3),
              meaning: "A plain corner step of 3 points."),
        .init(name: "corner4", family: .step, value: .length(TranscriberStep.corner4),
              meaning: "A plain corner step of 4 points."),
        .init(name: "corner6", family: .step, value: .length(TranscriberStep.corner6),
              meaning: "A plain corner step of 6 points."),
        .init(name: "corner8", family: .step, value: .length(TranscriberStep.corner8),
              meaning: "A plain corner step of 8 points."),
        .init(name: "corner12", family: .step, value: .length(TranscriberStep.corner12),
              meaning: "A plain corner step of 12 points."),
        .init(name: "corner14", family: .step, value: .length(TranscriberStep.corner14),
              meaning: "A plain corner step of 14 points."),
        .init(name: "corner16", family: .step, value: .length(TranscriberStep.corner16),
              meaning: "A plain corner step of 16 points."),
        .init(name: "corner20", family: .step, value: .length(TranscriberStep.corner20),
              meaning: "A plain corner step of 20 points."),

        // TEXT SIZES  ───────────────────────────────────────────
        // Raw type sizes in points.
        .init(name: "text11", family: .step, value: .length(TranscriberStep.text11),
              meaning: "A plain text size step of 11 points."),
        .init(name: "text13", family: .step, value: .length(TranscriberStep.text13),
              meaning: "A plain text size step of 13 points."),
        .init(name: "text16", family: .step, value: .length(TranscriberStep.text16),
              meaning: "A plain text size step of 16 points."),
        .init(name: "text20", family: .step, value: .length(TranscriberStep.text20),
              meaning: "A plain text size step of 20 points."),

        // GLYPH SIZES  ──────────────────────────────────────────
        // Raw icon sizes in points.
        .init(name: "glyph10", family: .step, value: .length(TranscriberStep.glyph10),
              meaning: "A plain glyph size step of 10 points."),
        .init(name: "glyph12", family: .step, value: .length(TranscriberStep.glyph12),
              meaning: "A plain glyph size step of 12 points."),
        .init(name: "glyph14", family: .step, value: .length(TranscriberStep.glyph14),
              meaning: "A plain glyph size step of 14 points."),
        .init(name: "glyph16", family: .step, value: .length(TranscriberStep.glyph16),
              meaning: "A plain glyph size step of 16 points."),
        .init(name: "glyph18", family: .step, value: .length(TranscriberStep.glyph18),
              meaning: "A plain glyph size step of 18 points."),
        .init(name: "glyph20", family: .step, value: .length(TranscriberStep.glyph20),
              meaning: "A plain glyph size step of 20 points."),
        .init(name: "glyph32", family: .step, value: .length(TranscriberStep.glyph32),
              meaning: "A plain glyph size step of 32 points."),

        // STROKES  ──────────────────────────────────────────────
        // Raw line widths in points.
        .init(name: "strokeHalf", family: .step, value: .length(TranscriberStep.strokeHalf),
              meaning: "A plain stroke step of half a point."),
        .init(name: "strokeHairline", family: .step, value: .length(TranscriberStep.strokeHairline),
              meaning: "A plain stroke step."),
        .init(name: "strokeMedium", family: .step, value: .length(TranscriberStep.strokeMedium),
              meaning: "A plain stroke step."),
        .init(name: "strokeStrong", family: .step, value: .length(TranscriberStep.strokeStrong),
              meaning: "A plain stroke step."),
        .init(name: "stroke3", family: .step, value: .length(TranscriberStep.stroke3),
              meaning: "A plain stroke step of 3 points."),

        // OPACITY  ──────────────────────────────────────────────
        // Raw opacity steps.
        .init(name: "opacityFaint", family: .step, value: .number(TranscriberStep.opacityFaint),
              meaning: "The faintest plain opacity step."),
        .init(name: "opacitySubtle", family: .step, value: .number(TranscriberStep.opacitySubtle),
              meaning: "A subtle plain opacity step."),
        .init(name: "opacityLight", family: .step, value: .number(TranscriberStep.opacityLight),
              meaning: "A light plain opacity step."),
        .init(name: "opacityMedium", family: .step, value: .number(TranscriberStep.opacityMedium),
              meaning: "A medium plain opacity step."),
        .init(name: "opacityStrong", family: .step, value: .number(TranscriberStep.opacityStrong),
              meaning: "A strong plain opacity step."),
        .init(name: "opacityHeavy", family: .step, value: .number(TranscriberStep.opacityHeavy),
              meaning: "The heaviest plain opacity step."),

        // ═══════════════════════════════════════════════════════
        // MARK: - 25. PRINTED PAGE - Printed page sizes in points
        // ═══════════════════════════════════════════════════════
        .init(name: "pageWidth", family: .print, value: .length(ExportPageMetrics.pageWidth),
              meaning: "The width of a printed US Letter page."),
        .init(name: "pageHeight", family: .print, value: .length(ExportPageMetrics.pageHeight),
              meaning: "The height of a printed US Letter page."),
        .init(name: "margin", family: .print, value: .length(ExportPageMetrics.margin),
              meaning: "The margin on every side of the printed page."),
        .init(name: "ruleGapSize", family: .print, value: .length(ExportPageMetrics.ruleGapSize),
              meaning: "The type size of the empty line that stands for a horizontal rule."),
        .init(name: "bodySize", family: .print, value: .length(ExportPageMetrics.bodySize),
              meaning: "The type size of the body words of a printed meeting."),
        .init(name: "heading1Size", family: .print, value: .length(ExportPageMetrics.heading1Size),
              meaning: "The type size of the first heading level of a printed meeting."),
        .init(name: "heading2Size", family: .print, value: .length(ExportPageMetrics.heading2Size),
              meaning: "The type size of the second heading level of a printed meeting."),
        .init(name: "heading3Size", family: .print, value: .length(ExportPageMetrics.heading3Size),
              meaning: "The type size of the third heading level of a printed meeting."),

    ]

    /// The entry of one token in one family, or nil when the catalog has none.
    static func entry(family: TranscriberTokenFamily, name: String) -> TranscriberTokenEntry? {
        entries.first { $0.family == family && $0.name == name }
    }
}
