// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Templates View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import AppKit
import Observation
import SwiftUI
import UniformTypeIdentifiers
import TranscriberCore

// MARK: - 2. TEMPLATES PAGE LOGIC
/// Pure page helpers behind the Templates page: duplicate naming, bounded moves, dirty and save
/// checks, import banner mapping and the sample choice.
enum MeetingTemplatesPageLogic {
    enum MoveDirection {
        case up
        case down
    }

    struct Draft: Equatable, Codable, Sendable {
        var id: String?
        var name: String
        var prompt: String
        var icon: String
        var skeleton: String

        init(
            id: String? = nil,
            name: String = "",
            prompt: String = "",
            icon: String = MeetingTemplates.customIconFallback,
            skeleton: String = ""
        ) {
            self.id = id
            self.name = name
            self.prompt = prompt
            self.icon = icon
            self.skeleton = skeleton
        }

        init(template: CustomMeetingTemplate) {
            self.init(
                id: template.id,
                name: template.name,
                prompt: template.prompt,
                icon: MeetingTemplates.normalizedCustomIcon(named: template.icon),
                skeleton: template.skeleton ?? ""
            )
        }

        /// A starter's text as an unsaved draft, which the sample result reads and Duplicate copies.
        init(starter: MeetingTemplateDefinition) {
            self.init(name: starter.title, prompt: starter.promptBody, icon: starter.icon,
                      skeleton: starter.skeleton ?? "")
        }
    }

    struct SaveCheck: Equatable {
        let nameError: Bool
        let contentError: Bool
        let skeletonDiagnostics: [MeetingTemplateSkeletonDiagnostic]
        let normalizedSkeleton: String?
        let canSave: Bool
    }

    struct ImportBanner: Equatable {
        let message: String
        let isError: Bool
    }

    /// The page's columns in zoomed points. Beside the detail the list stands against the sidebar
    /// with the side-list inset, as the Settings list does, and the editor keeps the column gap to
    /// the list's rule and the page gutter outside. In one column both sides take the gutter and
    /// the list adds none.
    struct Columns: Equatable {
        /// The list column, its own insets included.
        let listWidth: CGFloat
        /// The inset of the list's plates inside that column.
        let listInset: CGFloat
        /// The space outside the editor, and around the list in one column.
        let gutter: CGFloat
        /// The space between the list's rule and the editor, none in one column.
        let columnGap: CGFloat
        let editorWidth: CGFloat
    }

    /// Edit and sample result share one column, never wider than the reading column, so every
    /// well and control of the document ends on one right edge.
    static func columns(pageWidth width: CGFloat, singleColumn: Bool,
                        factor: CGFloat = TranscriberTheme.zoom.factor) -> Columns {
        let gutter = TranscriberFluidLength.pageGutter.points(width: width, factor: factor)
        let widest = TranscriberPageGrid.readingColumn * factor
        if singleColumn {
            let room = max(width - gutter * 2, 0)
            return Columns(listWidth: room, listInset: 0, gutter: gutter, columnGap: 0,
                           editorWidth: min(room, widest))
        }
        let list = TranscriberFluidLength.sideColumn.points(width: width, factor: factor)
        let columnGap = TranscriberFluidLength.columnGap.points(width: width, factor: factor)
        let room = max(width - list - TranscriberTheme.hairline - columnGap - gutter, 0)
        return Columns(listWidth: list, listInset: TranscriberPageGrid.sideListInset * factor,
                       gutter: gutter, columnGap: columnGap, editorWidth: min(room, widest))
    }

    /// Under this column width the default switch stands under its label and description, so it
    /// never leaves a narrow window.
    static let switchStackBreakpoint: CGFloat = 300

    static func stacksDefaultSwitch(columnWidth width: CGFloat,
                                    factor: CGFloat = TranscriberTheme.zoom.factor) -> Bool {
        TranscriberPageGrid.isBelow(switchStackBreakpoint, width: width, factor: factor)
    }

    /// Whether the bar offers Cancel and Save. A page that nothing was changed on shows
    /// neither: the session stands only once the draft differs, once a new draft stands,
    /// or once a block is being edited. The list alone keeps the page's own actions, so
    /// a dirty draft still turns them into the pair there.
    static func showsEditSession(hasDraft: Bool, isDirty: Bool, isNewDraft: Bool,
                                 isEditingBlock: Bool, isListPage: Bool) -> Bool {
        hasDraft && (isDirty || ((isNewDraft || isEditingBlock) && !isListPage))
    }

    /// Whether the template list stands beside the editor at a page width. Below the
    /// width the least list and the least editor need together, the list folds away
    /// behind the template name and the editor takes the whole page, as the other list
    /// pages fold their pane at a narrow width.
    static func showsLibraryColumn(pageWidth: CGFloat,
                                   factor: CGFloat = TranscriberTheme.zoom.factor) -> Bool {
        pageWidth / factor >= TemplatePanelLayout.libraryLeast + TemplatePanelLayout.editorLeast
    }

    /// The template name the bar shows after the page title, none while a new draft has no name.
    static func barContext(name: String) -> String? {
        let trimmed = singleLineName(name).trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? nil : trimmed
    }

    /// The name of the open draft as the bar gets it. The bar never cuts a name, so one that does
    /// not fit its first line would widen the whole page past its pane. Such a name stays in the
    /// document title alone. A clean draft hands on an empty context there, which keeps the word
    /// "Editing" that a missing context drops.
    static func barContext(name: String, paneWidth: CGFloat, isDirty: Bool, errorCount: Int) -> String? {
        guard let context = barContext(name: name) else { return nil }
        guard paneWidth > 0,
              barLineWidth(context: context, isDirty: isDirty, errorCount: errorCount) > paneWidth
        else { return context }
        return isDirty ? nil : ""
    }

    /// How wide the bar's first line is with an open draft: its insets, the page's glyph and name,
    /// the divider and the draft's name, the status with its dot and the error count.
    static func barLineWidth(context: String, isDirty: Bool, errorCount: Int) -> CGFloat {
        func width(_ text: String, size: CGFloat, weight: Font.Weight = .regular) -> CGFloat {
            let font = TranscriberTheme.nativeFont(size: size, weight: weight)
            return ceil((text as NSString).size(withAttributes: [.font: font]).width)
        }
        let session = TranscriberEditSession.draft(context: context, isDirty: isDirty, errorCount: errorCount)
        let gap = TranscriberTheme.spacing8
        let caption = TemplatesViewMetrics.barCaptionSize
        var line = rem(TranscriberPageGrid.barTitleInset) + TranscriberTheme.spacing12
            + TranscriberTheme.glyphMedium + gap
            + width(TemplatesCopy.templates, size: TranscriberTextFont.callout.size, weight: .semibold)
        line += gap + TranscriberTheme.hairline + gap + width(context, size: caption)
        if let status = session.statusLabel {
            line += gap + width(status, size: caption)
            if session.showsStatusDot { line += TranscriberTheme.spacing6 + TranscriberTheme.spacing4 }
        }
        if let errors = session.errorLabel {
            // The warning sign and the caret stand around the words, inside the button's own sides.
            line += gap + width(errors, size: caption) + TranscriberTheme.glyphSmall * 2
                + TranscriberTheme.spacing4 * 4
        }
        return line
    }

    /// Under this page width the two buttons of the leave question stand under its text.
    static let leaveStackBreakpoint: CGFloat = 480
    /// The middle of the empty page's message, as a share of the free height on its board.
    static let emptyCentre: CGFloat = 0.29
    static let singleColumnThreshold: CGFloat = 900
    static let minimumWindowWidth: CGFloat = DashboardWindowLayout.minimumContentWidth
    static let minimumWindowHeight: CGFloat = DashboardWindowLayout.minimumContentHeight

    /// Whether a page `width` in zoomed points takes one column. The threshold grows with the zoom,
    /// as the list column does, so the editor never gets the room that is left after a zoomed list.
    static func showsSingleColumn(width: CGFloat, factor: CGFloat = TranscriberTheme.zoom.factor) -> Bool {
        width < singleColumnThreshold * factor
    }

    /// A template's name on one line: the title field wraps a long name, but Return and a pasted
    /// line break never become part of it.
    static func singleLineName(_ name: String) -> String {
        name.split(whereSeparator: \.isNewline).joined(separator: " ")
    }

    /// The width of scrolled content whose bar may stand in a `margin` of that width beside it. A
    /// margin narrower than the bar gives up only the difference.
    static func scrollContentWidth(_ width: CGFloat, margin: CGFloat, scrollerRoom: CGFloat) -> CGFloat {
        max(width - max(scrollerRoom - margin, 0), 0)
    }

    /// The height of a template row: taller when it draws a second line under the name.
    static func rowHeight(hasSubtitle: Bool) -> CGFloat {
        hasSubtitle ? TranscriberListMetrics.avatarRowHeight : TranscriberListMetrics.rowHeight
    }

    /// The placeholders of a layout as the editor marks them, read as the parser reads them: a
    /// known name stands apart from the fixed words, and anything else between braces reads as
    /// the error it is. Four braces are a literal pair and stay fixed text.
    static func placeholderInks(_ layout: String) -> [TranscriberEditorInkRun] {
        let source = layout as NSString
        var runs: [TranscriberEditorInkRun] = []
        var index = 0
        func found(_ mark: String, from start: Int) -> Int {
            source.range(of: mark, options: .literal,
                         range: NSRange(location: start, length: source.length - start)).location
        }
        while index < source.length {
            let open = found("{{", from: index)
            guard open != NSNotFound else { break }
            if source.length - open >= 4, source.substring(with: NSRange(location: open, length: 4)) == "{{{{" {
                index = open + 4
                continue
            }
            let close = found("}}", from: open + 2)
            guard close != NSNotFound else {
                let lineEnd = found("\n", from: open)
                let end = lineEnd == NSNotFound ? source.length : lineEnd
                runs.append(TranscriberEditorInkRun(range: NSRange(location: open, length: end - open), ink: .unknown))
                break
            }
            let name = source.substring(with: NSRange(location: open + 2, length: close - open - 2))
            runs.append(TranscriberEditorInkRun(
                range: NSRange(location: open, length: close + 2 - open),
                ink: MeetingTemplatePlaceholder(rawValue: name) == nil ? .unknown : .placeholder))
            index = close + 2
        }
        return runs
    }

    static func duplicatedName(for name: String, existingNames: [String]) -> String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let base = trimmed.isEmpty ? "Template Copy" : "\(trimmed) Copy"
        let existing = Set(existingNames.map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() })
        if !existing.contains(base.lowercased()) { return base }
        var suffix = 2
        while existing.contains("\(base) \(suffix)".lowercased()) {
            suffix += 1
        }
        return "\(base) \(suffix)"
    }

    /// A kept name that no stored template holds, with a copy suffix only when the name is taken.
    static func availableName(for name: String, existingNames: [String]) -> String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let base = trimmed.isEmpty ? untitledName : trimmed
        let existing = Set(existingNames.map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() })
        return existing.contains(base.lowercased()) ? duplicatedName(for: base, existingNames: existingNames) : base
    }

    /// Whether the stored template an open draft began from is still the one in the library.
    static func storedTemplateIsCurrent(id: String, baseline: CustomMeetingTemplate?,
                                        templates: [CustomMeetingTemplate]) -> Bool {
        guard let baseline, baseline.id == id,
              let stored = templates.first(where: { $0.id == id }) else { return false }
        return stored == baseline
    }

    static let keptDraftConflictMessage = TemplatesCopy.Page.keptDraftConflict

    static func destinationIndex(from index: Int, direction: MoveDirection, count: Int) -> Int? {
        guard count > 1, index >= 0, index < count else { return nil }
        let target = direction == .up ? index - 1 : index + 1
        guard target >= 0, target < count else { return nil }
        return target
    }

    static func moved<T>(_ items: [T], at index: Int, direction: MoveDirection) -> [T] {
        guard let target = destinationIndex(from: index, direction: direction, count: items.count) else {
            return items
        }
        var copy = items
        let item = copy.remove(at: index)
        copy.insert(item, at: target)
        return copy
    }

    static func isDirty(draft: Draft, original: Draft?) -> Bool {
        if let original {
            return draft != original
        }
        return !draft.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || !draft.prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || !draft.skeleton.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || draft.icon != MeetingTemplates.customIconFallback
    }

    static func normalizedSkeletonText(_ skeleton: String) -> String? {
        let trimmed = skeleton.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    static func validateSave(name: String, prompt: String, skeleton: String) -> SaveCheck {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPrompt = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedSkeleton = normalizedSkeletonText(skeleton)
        let diagnostics = MeetingTemplateSkeletonValidator.validate(normalizedSkeleton)
        let nameError = trimmedName.isEmpty
        let contentError = trimmedPrompt.isEmpty && normalizedSkeleton == nil
        return SaveCheck(
            nameError: nameError,
            contentError: contentError,
            skeletonDiagnostics: diagnostics,
            normalizedSkeleton: normalizedSkeleton,
            canSave: !nameError && !contentError && diagnostics.isEmpty
        )
    }

    /// One thing that keeps a draft from being saved, in the order the header's error count jumps
    /// to them.
    enum ErrorTarget: Equatable { case name, instructions, layout }

    /// The problems the header counts. A draft that was never saved stays quiet about its name
    /// until it has text, and about its text until it has a name.
    static func errorTargets(for draft: Draft) -> [ErrorTarget] {
        let check = validateSave(name: draft.name, prompt: draft.prompt, skeleton: draft.skeleton)
        let isStored = draft.id != nil
        var targets: [ErrorTarget] = []
        if check.nameError && (isStored || !check.contentError) { targets.append(.name) }
        if check.contentError && (isStored || !check.nameError) { targets.append(.instructions) }
        targets += check.skeletonDiagnostics.map { _ in ErrorTarget.layout }
        return targets
    }

    static let nameErrorMessage = TemplatesCopy.nameRequired
    static let contentErrorMessage = TemplatesCopy.Page.contentError

    static func defaultTemplateIDAfterDelete(deletedID: String, currentDefaultID: String) -> String {
        deletedID == currentDefaultID ? MeetingTemplates.autoID : currentDefaultID
    }

    static func reconciledSelection(
        selectedID: String?,
        previousOrder: [String],
        newOrder: [String],
        starterIDs: [String]
    ) -> String? {
        guard let selectedID else { return nil }
        if newOrder.contains(selectedID) { return selectedID }
        if let oldIndex = previousOrder.firstIndex(of: selectedID) {
            let survivors = Set(newOrder)
            if let after = previousOrder[(oldIndex + 1)...].first(where: survivors.contains) { return after }
            if let before = previousOrder[..<oldIndex].last(where: survivors.contains) { return before }
        }
        return starterIDs.first ?? newOrder.first
    }

    static func importBanner(for message: String) -> ImportBanner {
        let lower = message.lowercased()
        let isError = lower.hasPrefix("could not") || lower.contains("newer version")
        return ImportBanner(message: message, isError: isError)
    }

    static func defaultFixture() -> MeetingTemplatePreviewFixture {
        MeetingTemplateSkeleton.fixtures[0]
    }

    static func fixture(id: String) -> MeetingTemplatePreviewFixture {
        MeetingTemplateSkeleton.fixtures.first { $0.id == id } ?? defaultFixture()
    }

    static func skeletonContainsPlaceholder(_ skeleton: String) -> Bool {
        MeetingTemplateSkeletonParser.parse(skeleton).tokens.contains { token in
            if case .literal = token { return false }
            return true
        }
    }

    /// One heading the instructions ask for: its level, two or three, and its title.
    struct PromptHeading: Equatable {
        let level: Int
        let title: String
    }

    /// The level-two and level-three headings of the instructions, in order. A heading inside a
    /// fenced code block is an example, not a section, so fences are skipped.
    static func promptHeadings(_ prompt: String) -> [PromptHeading] {
        var headings: [PromptHeading] = []
        var inFence = false
        for line in prompt.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: "\n") {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("```") {
                inFence.toggle()
                continue
            }
            guard !inFence else { continue }
            let level: Int
            if trimmed.hasPrefix("### ") {
                level = 3
            } else if trimmed.hasPrefix("## ") {
                level = 2
            } else {
                continue
            }
            let title = String(trimmed.dropFirst(level + 1)).trimmingCharacters(in: .whitespaces)
            if !title.isEmpty { headings.append(PromptHeading(level: level, title: title)) }
        }
        return headings
    }

    /// The section titles an instruction-only template asks the model for, which the sample result
    /// lists instead of echoing the instructions.
    static func promptHeadingOutline(_ prompt: String) -> [String] {
        promptHeadings(prompt).map(\.title)
    }

    /// A starter's instructions as reading text, with its section lines in the medium body and
    /// every other line in the body. The marks stay as text, so a copied starter keeps them.
    static func starterInstructionsAttributed(_ text: String) -> AttributedString {
        var result = AttributedString()
        let lines = text.components(separatedBy: "\n")
        for (index, line) in lines.enumerated() {
            var segment = AttributedString(line)
            segment.font = line.hasPrefix("## ") || line.hasPrefix("### ")
                ? TranscriberTheme.bodyMedium() : TranscriberTheme.body()
            result.append(segment)
            if index < lines.count - 1 {
                result.append(AttributedString("\n"))
            }
        }
        return result
    }

    /// The model placeholder a heading gets when a layout is made from the instructions. Only
    /// three sections have one, so any other heading keeps the text written under it.
    static func modelPlaceholder(forHeading title: String) -> MeetingTemplatePlaceholder? {
        let lower = title.lowercased()
        if lower.contains("action") { return .action_items }
        if lower.contains("decision") { return .decisions }
        if lower.contains("summary") || lower.contains("overview") { return .summary }
        return nil
    }

    /// How many headings of the instructions would get no generated content in a layout made
    /// from them, which the heading helper states before it is used.
    static func sectionsWithoutModelPlaceholder(_ prompt: String) -> Int {
        promptHeadings(prompt).filter { modelPlaceholder(forHeading: $0.title) == nil }.count
    }

    /// A layout made from the instructions' level-two and level-three headings, each heading
    /// kept at its level, under the app-filled title, date and attendees lines.
    static func skeletonFromPromptHeadings(_ prompt: String) -> String? {
        let headings = promptHeadings(prompt)
        guard !headings.isEmpty else { return nil }
        var skeleton = "# {{title}}\n\nDate: {{date}}\nAttendees: {{attendees}}\n"
        for heading in headings {
            skeleton += "\n\(String(repeating: "#", count: heading.level)) \(heading.title)\n"
            if let placeholder = modelPlaceholder(forHeading: heading.title) {
                skeleton += "\(placeholder.token)\n"
            }
        }
        return skeleton.trimmingCharacters(in: .whitespacesAndNewlines) + "\n"
    }

    /// The heading helper's note: how many headings it found, which three sections the model
    /// can fill and how many headings would keep only the text written under them.
    static func headingHelperNote(headingCount: Int, withoutPlaceholder: Int) -> (lead: String, rest: String) {
        TemplatesCopy.Page.headingHelperNote(headingCount: headingCount, withoutPlaceholder: withoutPlaceholder)
    }

    /// The three sections the model fills when a layout is made from the instructions.
    static var modelFilledTitles: [String] {
        MeetingTemplatePlaceholder.modelFilled.map(\.readableName)
    }

    static func starterSkeleton() -> String {
        "# {{title}}\n\nDate: {{date}}\nAttendees: {{attendees}}\n\n## Summary\n{{summary}}\n\n## Action items\n{{action_items}}\n\n## Decisions\n{{decisions}}\n"
    }

    /// The name the sample choice shows, shorter than the sample meeting's own title.
    static func previewSampleTitle(for id: String) -> String {
        switch id {
        case "fixture-planning-session": return "Planning session"
        case "fixture-customer-call": return "Customer call"
        default: return fixture(id: id).title
        }
    }

    /// The sample result's no-model notice: the sample meeting comes from this Mac and runs without a
    /// model.
    static let previewSampleNotice = TemplatesCopy.Page.previewSampleNotice

    /// The fallback when the caret of the skeleton editor is out of reach: the token goes on a
    /// line of its own at the end, never glued to the last heading.
    static func appendingPlaceholder(_ token: String, to skeleton: String) -> String {
        if skeleton.isEmpty || skeleton.hasSuffix("\n") { return skeleton + token }
        return skeleton + "\n" + token
    }

    /// The layout with a token put in place of a UTF-16 selection, and the caret after it. A
    /// selection past the end, as after the text changed under it, gives nil so the caller
    /// appends instead.
    static func insertingPlaceholder(_ token: String, into skeleton: String,
                                     at range: NSRange) -> (text: String, caret: Int)? {
        let text = skeleton as NSString
        guard range.location != NSNotFound, range.location >= 0,
              range.location + range.length <= text.length else { return nil }
        let result = text.replacingCharacters(in: range, with: token)
        return (result, range.location + (token as NSString).length)
    }

    /// Where a UTF-16 selection lies once Save has trimmed the layout around it, or nil when it
    /// reached into the text Save took away.
    static func selectionAfterTrim(_ range: NSRange, from skeleton: String, to trimmed: String) -> NSRange? {
        let kept = (skeleton as NSString).range(of: trimmed, options: .literal)
        guard kept.location != NSNotFound, range.location >= kept.location,
              range.location + range.length <= kept.location + kept.length else { return nil }
        return NSRange(location: range.location - kept.location, length: range.length)
    }

    /// The line under the skeleton editor that counts the placeholder errors, with the verb
    /// agreeing with the count.
    static func validationSummary(errorCount: Int) -> String {
        TemplatesCopy.Page.validationSummary(errorCount: errorCount)
    }

    // MARK: Validation repair and sample result

    /// The one-based line and token a layout diagnostic points at, mapped from the validator's
    /// character offsets so the repair names and clears the exact line.
    struct DiagnosticLine: Equatable {
        let line: Int
        let text: String
        let token: String?
    }

    static func diagnosticLine(for diagnostic: MeetingTemplateSkeletonDiagnostic, in skeleton: String) -> DiagnosticLine? {
        guard let line = TranscriberLineNumberedEditorLogic.line(forCharacterOffset: diagnostic.range.lowerBound,
                                                             in: skeleton),
              let text = TranscriberLineNumberedEditorLogic.line(at: line, in: skeleton) else { return nil }
        return DiagnosticLine(line: line, text: text, token: diagnostic.token)
    }

    /// The error notice shown above the layout editor: it names the unknown placeholder and
    /// offers the one-click Remove line repair.
    static let removeLineTitle = TemplatesCopy.Page.removeLineTitle
    static let goToErrorTitle = TemplatesCopy.Page.goToErrorTitle

    struct ValidationNotice: Equatable {
        let title: String
        let message: String
        let actionTitle: String
    }

    /// The notice of the first layout error. Its title says what is wrong, on which line and,
    /// with more than one, which of them this is.
    static func validationNotice(for diagnostic: MeetingTemplateSkeletonDiagnostic, line: Int? = nil,
                                 errorCount: Int = 1) -> ValidationNotice {
        let title: String
        var message = TemplatesCopy.Page.validationDefaultMessage
        var showsLine = true
        switch diagnostic.code {
        case .unknownPlaceholder:
            title = TemplatesCopy.Page.unknownPlaceholder(diagnostic.token ?? "")
        case .malformedPlaceholder:
            title = TemplatesCopy.Page.malformedPlaceholder
            message = diagnostic.message
        case .unclosedPlaceholder:
            title = TemplatesCopy.Page.unclosedPlaceholder
            message = diagnostic.message
        case .tooLong:
            title = TemplatesCopy.Page.outputLayoutTooLong
            message = diagnostic.message
            showsLine = false
        }
        var parts = [title]
        if showsLine, let line { parts.append(TemplatesCopy.Page.lineNumber(line)) }
        if errorCount > 1 { parts.append(TemplatesCopy.Page.errorPosition(errorCount)) }
        return ValidationNotice(title: parts.joined(separator: " · "), message: message,
                                actionTitle: removeLineTitle)
    }

    /// Removes the line the error opens on when it holds nothing else, or the broken part of that
    /// line otherwise, so an earlier copy of the token on the line is left alone. The lines after it
    /// are never taken, also when an unclosed pair of braces runs on over them.
    static func removingOffendingLine(for diagnostic: MeetingTemplateSkeletonDiagnostic, in skeleton: String) -> String {
        // The validator counts characters, and a Windows line break is one of them. A lone
        // carriage return is a break of its own, so a classic Mac layout loses its whole line.
        var characters = Array(skeleton)
        let lower = diagnostic.range.lowerBound
        guard diagnostic.token?.isEmpty == false, lower >= 0, lower < diagnostic.range.upperBound,
              diagnostic.range.upperBound <= characters.count else { return skeleton }
        func isBreak(_ character: Character) -> Bool { character == "\n" || character == "\r\n" || character == "\r" }
        var start = lower
        while start > 0, !isBreak(characters[start - 1]) { start -= 1 }
        var end = lower
        while end < characters.count, !isBreak(characters[end]) { end += 1 }
        let upper = min(diagnostic.range.upperBound, end)
        let line = String(characters[start..<end]).trimmingCharacters(in: .whitespaces)
        if line == String(characters[lower..<upper]).trimmingCharacters(in: .whitespaces) {
            // The line goes with its break, or with the one before it when it is the last.
            characters.removeSubrange(end < characters.count ? start..<(end + 1) : max(start - 1, 0)..<end)
        } else {
            characters.removeSubrange(lower..<upper)
        }
        return String(characters)
    }

    /// Maps a validator character range to the UTF-16 range an AppKit text view selects, so
    /// non-ASCII text before the error never shifts the caret or splits a surrogate pair.
    static func utf16SelectionRange(for range: Range<Int>, in text: String) -> NSRange {
        let characters = Array(text)
        let lower = min(max(range.lowerBound, 0), characters.count)
        let upper = min(max(range.upperBound, lower), characters.count)
        let location = (String(characters[..<lower]) as NSString).length
        let length = (String(characters[lower..<upper]) as NSString).length
        return NSRange(location: location, length: length)
    }

    /// What the sample result says in place of the sections while the layout is invalid.
    static let brokenLayoutNote = TemplatesCopy.Page.brokenLayoutNote

    /// Whether a delayed handoff to the plain text layout editor may still run. It may reach that
    /// editor only while the editor is the one shown for the same draft, never a kept copy that a
    /// switch left out of sight.
    static func mayReachShownTextEditor(capturedDocumentID: UUID, draftDocumentID: UUID,
                                        hasDraft: Bool, showsRawEditor: Bool) -> Bool {
        hasDraft && showsRawEditor && draftDocumentID == capturedDocumentID
    }

    /// The card of one template: the sample meeting's title and people, then the sections of the
    /// layout in its order with the sample filled in. Without a layout it lists the headings the
    /// instructions ask for.
    static func previewContent(prompt: String, skeleton: String,
                               fixture: MeetingTemplatePreviewFixture) -> SampleNotesContent {
        let sample = sampleNotesContent(fixture: fixture)
        func card(_ sections: [SampleNotesSection], note: String? = nil) -> SampleNotesContent {
            SampleNotesContent(title: sample.title, date: sample.date, attendees: sample.attendees,
                               sections: sections, note: note)
        }
        guard let layout = normalizedSkeletonText(skeleton) else {
            let headings = promptHeadingOutline(prompt)
            return card(headings.map { SampleNotesSection(heading: $0) },
                        note: outlineIntro(sectionCount: headings.count))
        }
        guard MeetingTemplateSkeletonValidator.isValid(layout) else { return card([], note: brokenLayoutNote) }
        return card(layoutSections(layout, sample: sample, fixture: fixture))
    }

    /// The sections of a valid layout. A line that holds one model placeholder keeps that kind's
    /// drawing, and any other line reads as the skeleton fill writes it.
    private static func layoutSections(_ layout: String, sample: SampleNotesContent,
                                       fixture: MeetingTemplatePreviewFixture) -> [SampleNotesSection] {
        var sections: [SampleNotesSection] = []
        var current = SampleNotesSection(heading: nil)
        var lines: [String] = []
        func filled(_ text: String) -> String {
            MeetingTemplateSkeleton.preview(skeleton: text, fixture: fixture)
        }
        func flushLines() {
            guard !lines.isEmpty else { return }
            current.blocks.append(.text(lines.joined(separator: "\n")))
            lines = []
        }
        func closeSection() {
            flushLines()
            if current.heading != nil || !current.blocks.isEmpty { sections.append(current) }
        }
        for raw in layout.components(separatedBy: "\n") {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.isEmpty { continue }
            // The card's own title, date and people line already says what these lines say.
            if current.heading == nil && sections.isEmpty && repeatsCardHeader(line) { continue }
            let marks = line.prefix { $0 == "#" }
            if !marks.isEmpty, line.dropFirst(marks.count).first == " " {
                closeSection()
                let heading = String(line.dropFirst(marks.count + 1)).trimmingCharacters(in: .whitespaces)
                current = SampleNotesSection(heading: filled(heading))
                continue
            }
            switch line {
            case MeetingTemplatePlaceholder.summary.token:
                flushLines()
                current.blocks.append(.text(sample.summary))
            case MeetingTemplatePlaceholder.decisions.token:
                flushLines()
                current.blocks.append(.decisions(sample.decisions))
            case MeetingTemplatePlaceholder.action_items.token:
                flushLines()
                current.blocks.append(.actionItems(sample.actionItems))
            default:
                lines.append(filled(line))
            }
        }
        closeSection()
        return sections
    }

    /// Whether a line before the first section only echoes the title, the date or the people.
    static func repeatsCardHeader(_ line: String) -> Bool {
        let appFields = MeetingTemplatePlaceholder.appFilled.map(\.token)
        guard appFields.contains(where: line.contains) else { return false }
        let rest = appFields.reduce(line) { $0.replacingOccurrences(of: $1, with: "") }
            .trimmingCharacters(in: CharacterSet(charactersIn: "#*_-:·|,() ").union(.whitespaces))
            .lowercased()
        return ["", "date", "attendees", "title", "meeting", "participants"].contains(rest)
    }

    static func sampleNotesContent(fixture: MeetingTemplatePreviewFixture) -> SampleNotesContent {
        let decisions = fixture.decisions.components(separatedBy: "\n").compactMap { line -> String? in
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            guard trimmed.hasPrefix("- ") || trimmed.hasPrefix("* ") else { return nil }
            return String(trimmed.dropFirst(2)).trimmingCharacters(in: .whitespaces)
        }
        let baseDate = previewBaseDate(fixture.date)
        let actionItems = fixture.actionItems.components(separatedBy: "\n").enumerated().compactMap { lineIndex, line -> SampleNotesActionItem? in
            var trimmed = line.trimmingCharacters(in: .whitespaces)
            guard trimmed.hasPrefix("- [") else { return nil }
            var isChecked = false
            if trimmed.hasPrefix("- [x]") || trimmed.hasPrefix("- [X]") { isChecked = true }
            trimmed = String(trimmed.dropFirst(5)).trimmingCharacters(in: .whitespaces)
            var owner: String? = nil
            if let colon = trimmed.range(of: ": ") {
                let prefix = String(trimmed[..<colon.lowerBound]).trimmingCharacters(in: .whitespaces)
                if !prefix.isEmpty {
                    owner = prefix
                    trimmed = String(trimmed[colon.upperBound...]).trimmingCharacters(in: .whitespaces)
                }
            }
            return SampleNotesActionItem(title: trimmed, owner: owner,
                                         due: previewDueLabel(baseDate: baseDate, offsetDays: 3 * (lineIndex + 1)),
                                         isChecked: isChecked)
        }
        return SampleNotesContent(title: fixture.title, date: previewDateLabel(fixture.date),
                                  attendees: fixture.attendees, summary: fixture.summary,
                                  decisions: decisions, actionItems: actionItems)
    }

    private static func previewBaseDate(_ raw: String?) -> Date? {
        guard let raw = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else { return nil }
        let parser = DateFormatter()
        parser.locale = Locale(identifier: "en_US_POSIX")
        parser.dateFormat = "yyyy-MM-dd"
        return parser.date(from: raw)
    }

    /// The short due date of a sample action item, derived from the sample meeting's date so the
    /// invented fixture carries owner and date beside every checkbox.
    private static func previewDueLabel(baseDate: Date?, offsetDays: Int) -> String? {
        guard let baseDate, let due = Calendar(identifier: .gregorian).date(byAdding: .day, value: offsetDays, to: baseDate) else { return nil }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_GB")
        formatter.dateFormat = "d MMM"
        return formatter.string(from: due)
    }

    /// Converts an ISO fixture date to the order the meetings list reads dates in, such as
    /// "14.10.2026", returning the raw value when it is not an ISO date.
    static func previewDateLabel(_ raw: String?) -> String? {
        guard let raw = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else { return nil }
        let parser = DateFormatter()
        parser.locale = Locale(identifier: "en_US_POSIX")
        parser.dateFormat = "yyyy-MM-dd"
        guard let date = parser.date(from: raw) else { return raw }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_GB")
        formatter.dateFormat = "dd.MM.yyyy"
        return formatter.string(from: date)
    }

    /// The least height of the Instructions text, which with its padding makes the 96 point well
    /// of the board, one line of its type, and the height at which it scrolls, all in plain points.
    static let instructionsShortest: CGFloat = 72
    static let instructionsShortestZoomed: CGFloat = 56
    static let instructionsLine: CGFloat = 21
    static let instructionsTallest: CGFloat = 130

    /// The height of the Instructions field, sized to its content so a short instruction is seen
    /// whole and leaves room for the layout and its error.
    static func instructionsMinHeight(text: String) -> CGFloat {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let rows = trimmed.components(separatedBy: "\n").reduce(0) { $0 + 1 + max($1.count - 1, 0) / 72 }
        // A zoomed window is short, and the layout under this well needs the room.
        let shortest = TranscriberTheme.zoom.factor > 1 ? instructionsShortestZoomed : instructionsShortest
        return rem(min(max(shortest, CGFloat(rows) * instructionsLine), instructionsTallest))
    }

    /// The secondary line a template list row shows below its name, instead of badges that
    /// squeeze the title.
    static func listMetadata(isDefault: Bool, hasLayout: Bool, isStarter: Bool) -> String? {
        TemplatesCopy.Page.listMetadata(isDefault: isDefault, hasLayout: hasLayout, isStarter: isStarter)
    }

    /// The row focus returns to after Back in the narrow layout: the still-selected row, or
    /// the first listed row when that selection is gone.
    static func focusAfterBack(selectedID: String?, order: [String]) -> String? {
        if let selectedID, order.contains(selectedID) { return selectedID }
        return order.first
    }

    enum PrimaryAction: Equatable {
        case save
        case edit
        case duplicate
        case goToError

        var title: String {
            switch self {
            case .save: return TemplatesCopy.save
            case .edit: return TemplatesCopy.editTemplate
            case .duplicate: return TemplatesCopy.Page.duplicateToEdit
            case .goToError: return TemplatesCopy.Page.goToErrorTitle
            }
        }
    }

    /// The action the bar's primary button and Return run: Save for a changed or new draft,
    /// Edit for a stored custom template, and Duplicate to edit for a read-only starter. While
    /// the header counts a problem Save is disabled there and this becomes Go to error.
    static func primaryAction(hasDraft: Bool, isNewDraft: Bool, isDirty: Bool, starterSelected: Bool,
                              hasErrors: Bool = false) -> PrimaryAction? {
        if hasDraft {
            if hasErrors { return .goToError }
            return isDirty || isNewDraft ? .save : .edit
        }
        return starterSelected ? .duplicate : nil
    }

    // MARK: Order and copy

    /// The list and keyboard order: the operator's custom templates first, then the starters,
    /// so Up and Down walk the rows in the order the screen shows them.
    static func listOrder(customIDs: [String], starterIDs: [String]) -> [String] {
        customIDs + starterIDs
    }

    /// The template the page opens on: the default when it stands in the library, else the
    /// first starter, which is Auto. A kept draft never stands here, since it is offered.
    static func initialSelection(defaultID: String, customIDs: [String], starterIDs: [String]) -> String {
        let trimmed = defaultID.trimmingCharacters(in: .whitespacesAndNewlines)
        if customIDs.contains(trimmed) || starterIDs.contains(trimmed) { return trimmed }
        return starterIDs.first ?? trimmed
    }

    /// The Starters heading, which says once that the rows under it cannot be edited.
    static let startersHeading = TemplatesCopy.Page.startersHeading

    /// What the Auto starter is for, since its name suggests it picks a template.
    static let autoNote = (
        lead: TemplatesCopy.Page.autoLead,
        rest: TemplatesCopy.Page.autoRest
    )

    /// What every starter's detail says about editing it.
    static let starterNote = (
        lead: TemplatesCopy.Page.starterLead,
        rest: TemplatesCopy.Page.starterRest
    )

    /// The rule between the two text blocks, as the summary call applies it.
    static let layoutRule = TemplatesCopy.Page.layoutRule


    /// The help line of the Instructions block, which depends on whether a layout decides the headings.
    static func instructionsHelp(hasLayout: Bool) -> String {
        TemplatesCopy.Page.instructionsHelp(hasLayout: hasLayout)
    }

    /// The help line of the Output layout block.
    static func layoutHelp(hasLayout: Bool) -> String {
        TemplatesCopy.Page.layoutHelp(hasLayout: hasLayout)
    }

    static let emptyLayoutHint = TemplatesCopy.Page.emptyLayoutHint
    /// Under a layout that the document editor cannot hold without changing it.
    static let textOnlyNote = TemplatesCopy.Page.textOnlyNote
    static let showAsTextTitle = TemplatesCopy.Page.showAsTextTitle
    static let showAsDocumentTitle = TemplatesCopy.Page.showAsDocumentTitle
    static let sampleResultTitle = TemplatesCopy.Page.sampleResultTitle
    static let layoutFootnote = TemplatesCopy.Page.layoutFootnote
    static let noPlaceholdersNote = TemplatesCopy.Page.noPlaceholdersNote

    /// The one line under the layout editor. An empty layout has none, since the well says it.
    static func layoutCaption(_ layout: String?) -> String? {
        guard let layout else { return nil }
        return skeletonContainsPlaceholder(layout) ? layoutFootnote : noPlaceholdersNote
    }

    static let untitledName = "Untitled template"

    static func importTitle(isImporting: Bool) -> String { TemplatesCopy.Page.importTitle(isImporting: isImporting) }

    static let defaultSwitchTitle = TemplatesCopy.Page.defaultSwitchTitle
    /// The line under the default switch. The switch is part of the draft, so it takes effect on
    /// Save and only for meetings made after that.
    static let defaultSwitchHelp = TemplatesCopy.Page.defaultSwitchHelp

    /// The label above the editor that names what kind of template is open.
    static func editorKindLabel(isNew: Bool) -> String {
        TemplatesCopy.Page.editorKindLabel(isNew: isNew)
    }

    /// The read-only starter notice, which separates copying a starter from making it the default.
    static let starterNotice = (
        title: TemplatesCopy.Page.starterNoticeTitle,
        message: TemplatesCopy.Page.starterNoticeMessage
    )

    /// The notice of an open starter. Auto says what it is for in the same form.
    static func openStarterNotice(isAuto: Bool) -> (title: String, message: String) {
        isAuto ? (title: autoNote.lead, message: autoNote.rest) : starterNotice
    }

    /// The empty detail when the operator has no custom template yet.
    static let firstTemplate = (title: TemplatesCopy.Page.firstTemplateTitle,
                                detail: TemplatesCopy.Page.firstTemplateDetail)

    /// The inline guard shown when a dirty draft would be left, naming where the operator was going.
    static func leavePrompt(destination: String?) -> String {
        TemplatesCopy.Page.leavePrompt(destination: destination)
    }

    /// The sample result's intro for a template with no layout: the output depends on the meeting.
    static func outlineIntro(sectionCount: Int) -> String {
        TemplatesCopy.Page.outlineIntro(sectionCount: sectionCount)
    }
}

/// What Escape and the bar's Cancel do on the Templates page once no menu or panel holds the key:
/// a dirty draft is discarded and a new draft closes even while it is still empty. With nothing to
/// discard the narrow layout leaves the detail. A page with neither lets the key go.
enum TemplatesEscapeOrder {
    enum Action: Equatable { case discardDraft, leaveDetail, none }

    /// The keys the page takes while the caret is in Instructions or Output layout. Escape is one
    /// of them, since the header offers Cancel with it whatever holds the caret.
    static let editorShortcuts: Set<TranscriberShortcut> = [
        TemplatesShortcuts.actions, TemplatesShortcuts.save, TemplatesShortcuts.ask, .escape,
    ]

    /// Whether the header's Cancel has anything to do: it rests exactly when Escape would let the
    /// key go and no leave guard is open.
    static func canCancel(isGuardOpen: Bool, action: Action) -> Bool {
        isGuardOpen || action != .none
    }

    static func action(isDirty: Bool, isNewDraft: Bool, narrowShowsDetail: Bool) -> Action {
        if isDirty || isNewDraft { return .discardDraft }
        if narrowShowsDetail { return .leaveDetail }
        return .none
    }
}

// MARK: - 2b. KEYS
/// The keys the Templates page answers itself, shown beside their actions in the bar and panel.
enum TemplatesShortcuts {
    static let save = TranscriberShortcut("s", .command)
    static let ask = MeetingsBottomEdge.askShortcut
    static let actions = MeetingsBottomEdge.actionsShortcut
    static let newTemplate = TranscriberShortcut("n", [.command, .shift])
    static let duplicate = TranscriberShortcut("d", .command)
    static let delete = MeetingsBottomEdge.deleteShortcut
    static let importFile = TranscriberShortcut("i", [.command, .shift])
    static let exportFile = TranscriberShortcut("e", .command)

    /// The keys the header draws beside its buttons, which answer while the leave guard shows
    /// because the buttons do.
    static let header: Set<TranscriberShortcut> = [save, ask, actions]
}

// MARK: - 3. BANNER MESSAGE
private struct TemplatesBannerMessage: Identifiable, Equatable {
    let id = UUID()
    let message: String
    let isError: Bool
}

// MARK: - 4. TEMPLATES PAGE
/// The Templates page, laid out as the other library lists: a list column with the operator's
/// custom templates above the read-only starters, a detail pane for reading a starter or editing
/// a custom template as one document of instructions, output layout and sample result, and the action
/// bar with the count, New template, the primary action and the Command-K panel. The page labels
/// the stored prompt and skeleton as Instructions and Output layout.
struct TemplatesPage: View {
    let appState: AppState
    let controller: TranscriberController
    /// Where changes and every way out keep an unsaved draft. One shared keeper serves the app,
    /// and a test can pass an isolated one.
    var draftKeeper: TemplatesDraftKeeper = .shared
    /// The dashboard sidebar the Command-K panel offers to show or hide. Absent outside the
    /// dashboard, so a page drawn on its own lists no sidebar row.
    @Environment(DashboardSidebarPresentation.self) private var dashboardSidebar: DashboardSidebarPresentation?
    @Environment(\.templatesPageRenderState) private var renderState

    private enum PendingAction: Equatable {
        case select(String)
        case newDraft
        case duplicate(String)
        case backToList
    }

    private struct RemovedBlock {
        let text: String
        let index: Int
        let fromSkeleton: Bool
    }

    @State private var selection: String?
    @State private var draft: MeetingTemplatesPageLogic.Draft?
    /// The stored template this draft began from, which Save checks before replacing it.
    @State private var storedTemplate: CustomMeetingTemplate?
    /// Changes during appearance and restoration do not write or clear the kept file.
    @State private var keeperReady = false
    @State private var pendingAction: PendingAction?
    @State private var templateToDelete: CustomMeetingTemplate?
    @State private var banner: TemplatesBannerMessage?
    @State private var isImporting = false
    @State private var previewFixtureID: String = MeetingTemplatesPageLogic.defaultFixture().id
    /// Which face of the draft the editor column shows: its blocks or its stored text.
    @State private var blocksMode: TemplateBlocksMode = .blocks
    /// The block workspace state the page bar and its keys reach: hint, drag and chosen card.
    @State private var blocksState = TemplateBlocksWorkspaceState()
    /// The chosen widths of the block list and the example in unzoomed points, read from the
    /// one observable store. Every template shares them, and a pull writes one only on
    /// release. A picture reads none, so it draws the standard widths a fresh page takes.
    private var storedBlocksPanelWidth: CGFloat? {
        renderState == nil
            ? TranscriberPanelWidthStore.live.storedWidth(panel: TranscriberPanelWidthID.templatesBlocks)
            : nil
    }

    private var storedExamplePanelWidth: CGFloat? {
        renderState == nil
            ? TranscriberPanelWidthStore.live.storedWidth(panel: TranscriberPanelWidthID.templatesExample)
            : nil
    }
    /// The chosen width of the template list in unzoomed points, read from the one
    /// observable store. A picture reads none, so it draws the standard width.
    private var storedLibraryPanelWidth: CGFloat? {
        renderState == nil
            ? TranscriberPanelWidthStore.live.storedWidth(panel: TranscriberPanelWidthID.templatesLibrary)
            : nil
    }
    /// The width a held library edge stands at in unzoomed points, or nil while it stands free.
    @State private var libraryPanelPreview: CGFloat?
    /// The unsaved draft the list offers, kept beside the library. It opens only on Continue.
    @State private var keptDraftOffer: TemplatesDraftKeeper.KeptDraft?
    /// True while the draft row asks before it discards the offered draft.
    @State private var confirmingDiscardDraft = false
    /// The width a held edge stands at in unzoomed points, or nil while it stands free.
    @State private var blocksPanelPreview: CGFloat?
    @State private var examplePanelPreview: CGFloat?
    /// The height from the top of a held edge where a picture holds the pointer, in unzoomed
    /// points, or nil while the page stands free.
    @State private var panelHeldY: CGFloat?
    /// Where the live example takes its lines from, starting on an invented meeting.
    @State private var exampleChoice: TemplateBlockExampleChoice = .initial
    /// The recent meetings of this Mac the example menu offers. The entries carry no
    /// notes text, and the list clears when the page leaves.
    @State private var savedExampleMeetings: [TemplateBlockExampleMeeting] = []
    /// The notes of the chosen saved meeting, read for that choice alone.
    @State private var chosenExampleMeeting: TemplateBlockExampleMeeting?
    /// Marks each chosen-meeting read, so a slower earlier read never lands under
    /// a later choice.
    @State private var exampleChoiceSerial = 0
    /// The example meeting a picture draws, which the app never sets.
    @State private var exampleOverride: TemplateBlockExampleMeeting?
    /// True while the name in the page bar edits as a field instead of reading as text.
    @State private var editingName = false
    /// The removed block and its place, held for its Undo.
    @State private var removedBlockBackup: RemovedBlock?
    /// True while the layout shows as the text it is stored as.
    @State private var showsRawLayout = false
    /// The draft whose layout was switched between its two editors. Both stay, so each keeps its
    /// caret and its undo steps.
    @State private var keptLayoutEditors: UUID?
    /// Reaches the document editor of the open draft's layout.
    @State private var layoutHandle = NotesEditorHandle()
    /// Where the open document scrolls, in global points, which the menus of the layout stay inside.
    @State private var documentArea = CGRect.zero
    @State private var showInstructionTail = false
    @State private var showNameError = false
    @State private var showContentError = false
    @State private var draftDefault: Bool?
    /// The template row a dragged one would land in front of.
    @State private var dropTargetID: String?
    @State private var saveError: String?
    @State private var narrowShowsDetail = false
    /// True while the page is too narrow for the list and the detail side by side.
    @State private var isSingleColumn = false
    /// True while the page is too narrow for the leave question and its buttons on one line.
    @State private var stacksLeaveButtons = false
    /// The width of the pane the page stands in, which the name in the bar has to fit.
    @State private var paneWidth: CGFloat = 0
    @State private var skeletonFocusRequest = 0
    @State private var layoutEditorHandle = TemplatesLayoutEditorHandle()
    @State private var promptEditorHandle = TemplatesPromptEditorHandle()
    /// Names the opened draft for the layout editor's undo. An unsaved draft has no id, and the
    /// name stays through a save, so the history survives the first one.
    @State private var draftDocumentID = UUID()
    @State private var panel = TranscriberActionPanelState()
    @State private var showIconPicker = false
    @State private var iconAnchor = TranscriberMenuAnchorModel()
    /// Set when the operator chose to keep an instruction-only template, which hides the
    /// heading helper until another template is opened.
    @State private var keepsInstructionsOnly = false
    @FocusState private var nameFocused: Bool
    @FocusState private var skeletonFocused: Bool
    @FocusState private var promptFocused: Bool
    @FocusState private var listRowFocus: String?
    /// The list row the pointer stands on, whose plate shows.
    @State private var hoveredLibraryRowID: String?

    private var customTemplates: [CustomMeetingTemplate] {
        appState.config.customMeetingTemplates
    }

    private var storedDraft: MeetingTemplatesPageLogic.Draft? {
        storedTemplate.map { MeetingTemplatesPageLogic.Draft(template: $0) }
    }

    private var starters: [MeetingTemplateDefinition] {
        [MeetingTemplates.auto] + MeetingTemplates.builtIns
    }

    private var defaultID: String {
        appState.config.defaultMeetingTemplateID
    }

    /// The person's own templates in the order the list shows them: Meeting and Daily first.
    private var libraryTemplates: [CustomMeetingTemplate] {
        TemplateApplyRelay.libraryOrder(customTemplates: customTemplates)
    }

    private var orderedIDs: [String] {
        MeetingTemplatesPageLogic.listOrder(customIDs: libraryTemplates.map(\.id), starterIDs: starters.map(\.id))
    }

    private var selectedDefinition: MeetingTemplateDefinition? {
        if let starter = starters.first(where: { $0.id == selection }) {
            return starter
        }
        if let custom = customTemplates.first(where: { $0.id == selection }) {
            return MeetingTemplates.customDefinition(from: custom)
        }
        return nil
    }

    private var isDirty: Bool {
        guard let draft else { return false }
        return draftDefault != nil || MeetingTemplatesPageLogic.isDirty(draft: draft, original: storedDraft)
    }

    private var canCommit: Bool {
        guard isDirty, let draft else { return false }
        return MeetingTemplatesPageLogic.validateSave(name: draft.name, prompt: draft.prompt,
                                                       skeleton: draft.skeleton).canSave
    }

    private var draftBinding: Binding<MeetingTemplatesPageLogic.Draft> {
        Binding(
            get: { draft ?? MeetingTemplatesPageLogic.Draft() },
            set: { draft = $0 }
        )
    }

    private var isNewDraft: Bool {
        draft != nil && draft?.id == nil
    }

    private var currentErrorCount: Int {
        draft.map { MeetingTemplatesPageLogic.errorTargets(for: $0).count } ?? 0
    }

    /// One column with no template open, where the list is the whole page.
    private var isListPage: Bool { isSingleColumn && !narrowShowsDetail }

    private var primaryAction: MeetingTemplatesPageLogic.PrimaryAction? {
        MeetingTemplatesPageLogic.primaryAction(
            hasDraft: draft != nil,
            isNewDraft: isNewDraft,
            isDirty: isDirty,
            starterSelected: draft == nil && starters.contains { $0.id == selection },
            hasErrors: currentErrorCount > 0
        )
    }

    /// True while the page holds no custom template and nothing is open, so New template is the
    /// one thing to do and leads in the header as it does in the empty pane.
    private var invitesFirstTemplate: Bool {
        customTemplates.isEmpty && draft == nil && primaryAction == nil
    }

    var body: some View {
        let root = actionSections()
        return VStack(spacing: 0) {
            // The page has no header of its own, so the action bar is its header and draws the
            // rule. An open draft turns its item actions into the one Cancel and Save pair.
            TranscriberActionBar(
                title: TemplatesCopy.templates,
                context: draft == nil ? starters.first(where: { $0.id == selection })?.title : nil,
                titleSymbol: DashboardTab.templates.barSymbol,
                secondaryLabel: nil,
                secondaryShortcut: nil,
                onSecondary: { beginNewTemplate() },
                // A clean draft is already edited in place, so the bar keeps no Edit
                // template button for it: only Actions stand there until a block is
                // chosen or a word differs and the session above takes their place.
                primaryLabel: invitesFirstTemplate ? TemplatesCopy.newTemplate
                    : (isListPage && draft != nil ? nil
                       : (primaryAction == .edit ? nil : primaryAction?.title)),
                onPrimary: { if invitesFirstTemplate { beginNewTemplate() } else { runPrimary() } },
                primaryShortcut: invitesFirstTemplate ? nil : .returnKey,
                primaryProminence: invitesFirstTemplate ? .filled : .quiet,
                onActions: { togglePanel() },
                actionsOpen: panel.isOpen,
                placement: .headerWithRule,
                editSession: editSession,
                onSave: { persistDraft() },
                onCancel: { _ = cancelOrLeave() },
                onShowError: { goToError() }
            )
            // The page is as wide as its pane, whatever the least width of a part of it.
            .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
            if let pendingAction {
                leaveBanner(pendingAction)
            }
            pageContent
                .overlay(alignment: .bottomTrailing) {
                    if panel.isOpen { panelOverlay(root) }
                }
        }
        .background(TranscriberTheme.backgroundBase)
        .onGeometryChange(for: CGFloat.self, of: { $0.size.width }) { paneWidth = $0 }
        .transcriberKeyMonitor(
            isActive: templateToDelete == nil,
            editorShortcuts: TemplatesEscapeOrder.editorShortcuts,
            composingShortcuts: [TemplatesShortcuts.save]
        ) { command, focus in
            handleKey(command, focus: focus, root: root)
        }
        .onChange(of: panel.query) { _, _ in panel.selection = nil }
        .onChange(of: isDirty) { _, dirty in
            // The guard only stands while there is something to lose, whichever button, key or
            // panel row saved the draft or put the saved template back.
            if !dirty { pendingAction = nil }
        }
        .onChange(of: currentKeptDraft) { previous, current in
            guard renderState == nil, keeperReady, previous != nil, let current else { return }
            let databaseURL = controller.dictationStore.resolvedDatabaseURL
            let offer = keptDraftOffer
            let offerMatchesCurrent = offer.map {
                $0.id == current.id && $0.name == current.name
                    && $0.prompt == current.prompt && $0.skeleton == current.skeleton
            } ?? false
            if isDirty {
                // A dirty draft of its own stands in place of an older offered one.
                if let offer, !offerMatchesCurrent { keptDraftOffer = nil }
                draftKeeper.keep(current, beside: databaseURL)
            } else if offer == nil || offerMatchesCurrent {
                // A clean page beside an offered draft leaves the kept file standing, so
                // the offer in the list keeps the words it promises.
                draftKeeper.clearWithoutWaiting(beside: databaseURL)
            }
        }
        .onChange(of: appState.config.customMeetingTemplates) { previous, current in
            reconcileSelection(previousCustomIDs: previous.map(\.id), currentCustomIDs: current.map(\.id))
            refreshCleanDraft(from: current)
        }
        .onAppear {
            keeperReady = false
            applyRenderStateIfNeeded()
            offerKeptDraftIfNeeded()
            openInitialTemplateIfNeeded()
            loadSavedExampleMeetings()
            DispatchQueue.main.async {
                keeperReady = true
                // Through the same request a click makes, so an unsaved draft is asked about first.
                if let id = appState.templatesDestination {
                    appState.templatesDestination = nil
                    requestSelection(id)
                }
            }
        }
        .onDisappear {
            keeperReady = false
            panel.close()
            savedExampleMeetings = []
            chosenExampleMeeting = nil
            exampleChoiceSerial &+= 1
            keepDraftOnTheWayOut(waitsForWrite: false)
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.willTerminateNotification)) { _ in
            keepDraftOnTheWayOut(waitsForWrite: true)
        }
        .alert(
            TemplatesCopy.deleteTitle(templateToDelete?.name ?? ""),
            isPresented: Binding(
                get: { templateToDelete != nil },
                set: { if !$0 { templateToDelete = nil } }
            )
        ) {
            Button(TemplatesCopy.cancel, role: .cancel) {
                templateToDelete = nil
            }
            Button(TemplatesCopy.delete, role: .destructive) {
                confirmDelete()
            }
        } message: {
            Text(TemplatesCopy.deleteMessage)
        }
    }

    /// The header state of the open draft, or nil when a starter or nothing is selected.
    private var editSession: TranscriberEditSession? {
        guard let draft, MeetingTemplatesPageLogic.showsEditSession(
            hasDraft: true, isDirty: isDirty, isNewDraft: isNewDraft,
            isEditingBlock: blocksState.chosenBlockIndex != nil,
            isListPage: isListPage) else { return nil }
        let check = MeetingTemplatesPageLogic.validateSave(name: draft.name, prompt: draft.prompt,
                                                           skeleton: draft.skeleton)
        let context = MeetingTemplatesPageLogic.barContext(name: draft.name, paneWidth: paneWidth,
                                                           isDirty: isDirty, errorCount: currentErrorCount)
        return .draft(context: context,
                      isDirty: isDirty, errorCount: currentErrorCount, isValid: check.canSave,
                      hasSomethingToCancel: TemplatesEscapeOrder.canCancel(isGuardOpen: pendingAction != nil,
                                                                           action: escapeAction))
    }

    /// What Escape and Cancel would do now, read by the key and by the header's button.
    private var escapeAction: TemplatesEscapeOrder.Action {
        TemplatesEscapeOrder.action(isDirty: isDirty, isNewDraft: isNewDraft,
                                    narrowShowsDetail: isSingleColumn && narrowShowsDetail)
    }

    /// Where a pending action would take the operator, named in the leave guard.
    private func destinationName(_ action: PendingAction) -> String? {
        switch action {
        case .select(let id):
            return customTemplates.first { $0.id == id }?.name ?? starters.first { $0.id == id }?.title
        case .newDraft:
            return TemplatesCopy.Page.destinationNewTemplate
        case .duplicate(let id):
            let name = customTemplates.first { $0.id == id }?.name ?? starters.first { $0.id == id }?.title
            return name.map { TemplatesCopy.Page.destinationCopy($0) }
        case .backToList:
            return TemplatesCopy.Page.destinationTemplateList
        }
    }

    /// The inline guard a dirty draft shows before it is left: what would be lost and where the
    /// operator was going, with Keep editing as the safe default and Discard changes beside it.
    /// The glyph and the buttons stand on the first line of text, as in the editor's other notices.
    /// On a narrow page the buttons stand under the text, so neither is squeezed.
    private func leaveBanner(_ action: PendingAction) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing12) {
            TranscriberIcon(.warning, size: TranscriberTheme.glyphMedium)
                .foregroundStyle(TranscriberTheme.warningText)
                .alignmentGuide(.firstTextBaseline) { $0[.bottom] - TranscriberTheme.spacing3 }
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                Text(TemplatesCopy.Page.leaveDraftTitle)
                    .font(TranscriberTheme.calloutSemibold())
                    .foregroundStyle(TranscriberTheme.warningText)
                Text(MeetingTemplatesPageLogic.leavePrompt(destination: destinationName(action)))
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                if stacksLeaveButtons {
                    leaveButtons
                        .padding(.top, TranscriberTheme.spacing8)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if !stacksLeaveButtons { leaveButtons }
        }
        .padding(.horizontal, TranscriberTheme.spacing16)
        .padding(.vertical, TranscriberTheme.spacing10)
        .background(TranscriberTheme.warningText.opacity(TranscriberTheme.warningTintRest))
        .overlay(alignment: .bottom) {
            Rectangle().fill(TranscriberTheme.warningBorder).frame(height: TranscriberTheme.hairline)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(TemplatesCopy.Page.leaveDraftTitle)
        .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
    }

    /// Side by side, and one under the other in a pane too narrow to hold the pair.
    private var leaveButtons: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: TranscriberTheme.spacing8) { leaveChoices }
                .fixedSize()
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) { leaveChoices }
                .fixedSize()
        }
    }

    @ViewBuilder
    private var leaveChoices: some View {
        Button { keepEditing() } label: { TranscriberButtonLabel(TemplatesCopy.Page.keepEditing) }
            .buttonStyle(.transcriber(.secondary, size: .regular))
        Button { discardAndLeave() } label: { TranscriberButtonLabel(TemplatesCopy.Page.discardChanges) }
            .buttonStyle(.transcriber(.destructive, size: .regular))
    }

    private func keepEditing() {
        pendingAction = nil
    }

    private func discardAndLeave() {
        clearKeptDraft()
        let action = pendingAction
        pendingAction = nil
        if let action { run(action) }
    }

    private var pageContent: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let factor = TranscriberTheme.zoom.factor
            // At the smallest widths the list folds away behind the template name, so
            // the editor takes the whole page and no control is cut at its edge.
            let showsLibrary = MeetingTemplatesPageLogic.showsLibraryColumn(pageWidth: width, factor: factor)
            let showsDetail = showsLibrary || narrowShowsDetail || !hasOpenTemplate
            let libraryDrawn = showsLibrary ? libraryDrawnWidth(pageWidth: width, factor: factor)
                : (showsDetail ? 0 : width)
            let innerWidth = max(width - libraryDrawn
                                 - (showsLibrary && showsDetail ? TranscriberTheme.hairline : 0), 0)
            let gutter = TranscriberFluidLength.pageGutter.points(width: innerWidth)
            HStack(alignment: .top, spacing: 0) {
                if showsLibrary || !showsDetail {
                    libraryColumn(pageWidth: width, libraryWidth: libraryDrawn, showsDivider: showsDetail)
                }
            if showsDetail {
            VStack(alignment: .leading, spacing: 0) {
                if let banner {
                    bannerView(banner)
                        .padding(.horizontal, gutter)
                        .padding(.top, TranscriberTheme.spacing16)
                }
                if renderState == nil, let movedNotice = draftKeeper.movedNotice {
                    TranscriberNotice(style: .info, presentation: .panel, message: movedNotice,
                                      dismissHelp: TemplatesCopy.Page.dismissKeptDraft,
                                      onDismiss: { draftKeeper.dismissMovedNotice() })
                        .padding(.horizontal, gutter)
                        .padding(.top, TranscriberTheme.spacing16)
                }
                if renderState == nil, let notice = draftKeeper.notice {
                    TranscriberNotice(style: .info, presentation: .panel, message: notice)
                        .padding(.horizontal, gutter)
                        .padding(.top, TranscriberTheme.spacing16)
                }
                if hasOpenTemplate {
                    blocksPageBar(width: innerWidth)
                    if showNameError || saveError != nil {
                        VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                            if showNameError {
                                titleErrorText(MeetingTemplatesPageLogic.nameErrorMessage)
                            }
                            if let saveError {
                                titleErrorText(saveError)
                            }
                        }
                        .padding(.horizontal, TranscriberTheme.spacing20)
                        .padding(.top, TranscriberTheme.spacing8)
                    }
                    if let backup = removedBlockBackup {
                        TranscriberNotice(style: .info, presentation: .panel, message: TemplatesCopy.Page.rowBlockRemoved,
                                          actionTitle: TemplatesCopy.Page.undo,
                                          action: { restoreRemovedBlock(backup) })
                            .padding(.horizontal, TranscriberTheme.spacing20)
                            .padding(.top, TranscriberTheme.spacing12)
                    }
                    if let reason = blocksUnavailableReason {
                        TranscriberNotice(style: .info, presentation: .panel, message: reason)
                            .padding(.horizontal, TranscriberTheme.spacing20)
                            .padding(.top, TranscriberTheme.spacing12)
                    }
                    // Both faces stay mounted while the other shows, as the two layout editors
                    // do, so a switch back keeps each face its place in the draft.
                    ZStack(alignment: .topLeading) {
                        blocksWorkspaceView(width: innerWidth)
                            .modifier(TemplatesKeptEditor(isShown: effectiveBlocksMode == .blocks))
                        textColumn(width: innerWidth)
                            .modifier(TemplatesKeptEditor(isShown: effectiveBlocksMode == .text))
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                } else {
                    TranscriberPageBar(search: {
                        nameMenuTrigger(title: TemplatesCopy.Page.selectTemplate)
                    }, controls: {
                        newTemplateBarButton
                    })
                    noSelectionState
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .onChange(of: MeetingTemplatesPageLogic.showsSingleColumn(width: innerWidth), initial: true) {
                _, single in isSingleColumn = single
            }
            .onChange(of: nameFocused) { _, focused in if focused { skeletonFocusRequest = 0 } }
            .onChange(of: promptFocused) { _, focused in if focused { skeletonFocusRequest = 0 } }
            .onChange(of: TranscriberPageGrid.isBelow(MeetingTemplatesPageLogic.leaveStackBreakpoint,
                                                      width: width), initial: true) { _, below in
                stacksLeaveButtons = below
            }
        }
        .transcriberPageContainer()
    }

    /// Whether a template stands open on the page, as a draft or as a starter to read.
    private var hasOpenTemplate: Bool {
        draft != nil || selectedDefinition != nil
    }

    /// The stored string the blocks are read from, and whether a layout decides it.
    private var currentBlocksSource: (text: String, hasLayout: Bool)? {
        if let draft {
            let layout = TemplateBlocksLogic.hasLayout(skeleton: draft.skeleton)
            return (layout ? draft.skeleton : draft.prompt, layout)
        }
        if let starter = selectedDefinition {
            let layout = TemplateBlocksLogic.hasLayout(skeleton: starter.skeleton ?? "")
            return (layout ? (starter.skeleton ?? "") : starter.promptBody, layout)
        }
        return nil
    }

    private var blocksUnavailableReason: String? {
        guard let current = currentBlocksSource else { return nil }
        return TemplateBlocksLogic.unavailableReason(source: current.text)
    }

    private var effectiveBlocksMode: TemplateBlocksMode {
        blocksUnavailableReason == nil ? blocksMode : .text
    }

    private var exampleChoiceBinding: Binding<TemplateBlockExampleChoice> {
        Binding(
            get: { exampleChoice },
            set: { choice in
                chooseExample(choice)
            }
        )
    }

    /// Takes one example choice. A saved choice reads its notes now, off the main
    /// thread, and an invented choice drops a read still in flight.
    private func chooseExample(_ choice: TemplateBlockExampleChoice) {
        exampleChoice = choice
        switch choice {
        case .invented(let fixtureID):
            previewFixtureID = fixtureID
            exampleChoiceSerial &+= 1
            chosenExampleMeeting = nil
        case .saved(let meetingID):
            loadChosenExampleMeeting(meetingID)
        }
    }

    /// Reads the notes of one saved meeting for the example, off the main thread.
    /// The result lands only while this choice still stands, so a meeting deleted
    /// or rewritten since the menu was read shows its notes as they now are.
    private func loadChosenExampleMeeting(_ meetingID: Int64) {
        guard renderState == nil else { return }
        exampleChoiceSerial &+= 1
        let serial = exampleChoiceSerial
        if chosenExampleMeeting?.id != meetingID { chosenExampleMeeting = nil }
        let databaseURL = controller.dictationStore.resolvedDatabaseURL
        Task { @MainActor in
            let record = await Task.detached(priority: .userInitiated) { () -> MeetingRecord? in
                do { return try DictationStore(databaseURL: databaseURL).meeting(id: meetingID) }
                catch { return nil }
            }.value
            guard exampleChoiceSerial == serial,
                  case .saved(let chosenID) = exampleChoice, chosenID == meetingID else { return }
            guard let record else {
                chosenExampleMeeting = nil
                return
            }
            let notes = record.formattedNotes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                ? record.manualNotes : record.formattedNotes
            chosenExampleMeeting = TemplateBlockExampleMeeting(
                id: record.id, title: record.title,
                dateLabel: TemplateBlocksLogic.savedDateLabel(startTime: record.startTime),
                lengthLabel: TemplateBlocksLogic.lengthLabel(seconds: record.durationSeconds),
                notes: notes)
        }
    }

    private func restoreRemovedBlock(_ backup: RemovedBlock) {
        guard var current = draft else {
            removedBlockBackup = nil
            return
        }
        let source = backup.fromSkeleton ? current.skeleton : current.prompt
        let restored = TemplateBlockDocument(source: source)
            .insertingBlock(backup.text, at: backup.index)
        if backup.fromSkeleton {
            current.skeleton = restored
        } else {
            current.prompt = restored
        }
        draft = current
        removedBlockBackup = nil
    }

    // MARK: Page bar

    private func blocksPageBar(width: CGFloat) -> some View {
        // With the list folded away, the caret beside the name is how a person
        // reaches it again. The bar wraps its controls to a second line then.
        let foldedLibrary = paneWidth > 0
            && !MeetingTemplatesPageLogic.showsLibraryColumn(pageWidth: paneWidth)
        // Under 520 points the smaller inset is what keeps every control inside the pane.
        return TranscriberPageBar(measureTitle: displayName,
                           inset: TranscriberPageGrid.isBelow(520, width: width) ? TranscriberTheme.spacing12 : nil,
                           leading: {
            HStack(spacing: TranscriberTheme.spacing8) {
                nameControl
                if foldedLibrary {
                    // The caret beside the name opens the folded list. A Back button
                    // beside it would crowd the name out at the smallest width.
                    nameMenuTrigger(title: TemplatesCopy.Page.chooseTemplate)
                }
                if draft == nil {
                    TranscriberIcon(.lockSimple, size: TranscriberTheme.glyphSmall)
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .accessibilityHidden(true)
                    Text(TemplatesCopy.Page.readOnly)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .transcriberCut(TemplatesCopy.Page.readOnly)
                }
                if let madeWithAI = madeWithAILabel {
                    Text(madeWithAI)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .transcriberCut(madeWithAI)
                }
            }
            .transcriberMenuAnchor(iconAnchor)
        }, controls: {
            defaultSwitchControl(width: width)
            if !TemplateBlocksLogic.panels(width: width, mode: .blocks).showsExampleInline {
                if TranscriberPageGrid.isBelow(520, width: width) {
                    Button {
                        blocksState.showsFoldedExample.toggle()
                    } label: {
                        TranscriberIcon(.waveform, size: TranscriberTheme.glyphSmall)
                            .frame(width: rem(TranscriberControlSize.regular.height),
                                   height: rem(TranscriberControlSize.regular.height))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.transcriberIcon(size: .regular))
                    .transcriberHelp(blocksState.showsFoldedExample ? TemplatesCopy.Page.showEditorHelp : TemplatesCopy.Page.showExampleHelp)
                    .accessibilityLabel(TemplatesCopy.Page.example)
                    .accessibilityValue(blocksState.showsFoldedExample ? TemplatesCopy.Page.shown : TemplatesCopy.Page.hidden)
                } else {
                    Button {
                        blocksState.showsFoldedExample.toggle()
                    } label: {
                        TranscriberButtonLabel(TemplatesCopy.Page.example)
                    }
                    .buttonStyle(.transcriber(.secondary, size: .regular))
                    .transcriberHelp(blocksState.showsFoldedExample ? TemplatesCopy.Page.showEditorHelp : TemplatesCopy.Page.showExampleHelp)
                    .accessibilityLabel(TemplatesCopy.Page.example)
                    .accessibilityValue(blocksState.showsFoldedExample ? TemplatesCopy.Page.shown : TemplatesCopy.Page.hidden)
                }
            }
            TranscriberSegmentedControl(
                options: [TemplateBlocksMode.blocks, TemplateBlocksMode.text],
                selection: Binding(
                    get: { effectiveBlocksMode },
                    set: { mode in
                        guard mode != .blocks || blocksUnavailableReason == nil else { return }
                        takeComposedText()
                        blocksMode = mode
                    }),
                accessibilityLabel: TemplatesCopy.Page.templateEditor,
                selectedKind: .tinted,
                title: { $0.title },
                symbol: { $0.symbol }
            )
            if !TranscriberPageGrid.isBelow(520, width: width) {
                duplicateBarButton
            }
        })
    }

    /// The mark a template the command line made carries beside its name, with its date.
    private var madeWithAILabel: String? {
        let stored = storedTemplate
            ?? draft?.id.flatMap { id in customTemplates.first { $0.id == id } }
        guard let stored, stored.origin == .commandLine, let date = stored.commandLineDateLabel else { return nil }
        return TemplatesCopy.Page.madeWithAI(date: date)
    }

    private var displayName: String {
        if let draft {
            let name = MeetingTemplatesPageLogic.singleLineName(draft.name)
                .trimmingCharacters(in: .whitespaces)
            return name.isEmpty ? MeetingTemplatesPageLogic.untitledName : name
        }
        return selectedDefinition?.title ?? MeetingTemplatesPageLogic.untitledName
    }

    @ViewBuilder
    private var nameControl: some View {
        if draft != nil {
            if editingName {
                TextField("", text: nameBinding,
                          prompt: Text(MeetingTemplatesPageLogic.untitledName)
                              .foregroundStyle(TranscriberTheme.textTertiary))
                    .textFieldStyle(.plain)
                    .font(TranscriberTheme.title2Semibold())
                    // The field takes its font's one line height, so its height follows
                    // the zoom with the font at every step.
                    .frame(height: TranscriberFieldStyle.singleLineHeight(
                        for: TranscriberTheme.nativeFont(size: TranscriberStep.text20, weight: .semibold)))
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .lineLimit(1)
                    .frame(maxWidth: rem(TranscriberPageBarMetrics.titleMinimum))
                    .focused($nameFocused)
                    .onSubmit { editingName = false }
                    .onChange(of: nameFocused) { _, focused in
                        if !focused { editingName = false }
                    }
                    .accessibilityLabel(TemplatesCopy.templateName)
            } else {
                Button {
                    editingName = true
                    nameFocused = true
                } label: {
                    Text(displayName)
                        .font(TranscriberTheme.title2Semibold())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .transcriberCut(displayName)
                        .transcriberHelp(displayName)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.transcriber(.quiet, size: .compact, usesDefaultHeight: false))
                .accessibilityLabel(TemplatesCopy.Page.templateNameLabel(displayName))
                .accessibilityHint(TemplatesCopy.Page.editNameHint)
            }
        } else {
            Text(displayName)
                .font(TranscriberTheme.title2Semibold())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .transcriberCut(displayName)
                .transcriberHelp(displayName)
                .accessibilityLabel(displayName)
                .accessibilityAddTraits(.isHeader)
        }
    }

    private func nameMenuTrigger(title: String) -> some View {
        TranscriberMenuTrigger(
            itemID: "template-name-menu",
            title: TemplatesCopy.templates,
            sections: nameMenuSections(),
            kind: .quiet
        ) {
            TranscriberTriggerCaret(size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textSecondary)
                .frame(width: rem(TranscriberControlSize.compact.height),
                       height: rem(TranscriberControlSize.compact.height))
                .contentShape(Rectangle())
        }
        .transcriberHelp(title)
        .accessibilityLabel(TemplatesCopy.Page.chooseTemplate)
    }

    /// The name menu: the own templates and the starters with the default mark, then the ways to
    /// add, copy, rename the icon, reorder and delete the open template.
    private func nameMenuSections() -> [TranscriberActionSection] {
        var sections: [TranscriberActionSection] = []
        if !customTemplates.isEmpty {
            sections.append(TranscriberActionSection(id: "custom", title: TemplatesCopy.Page.yourTemplates, actions:
                libraryTemplates.map { template in
                    TranscriberAction(
                        id: "open-\(template.id)", title: template.name,
                        symbol: MeetingTemplates.normalizedCustomIcon(named: template.icon),
                        isChosen: currentTemplateID == template.id,
                        badges: template.id == defaultID
                            ? [TranscriberActionBadge(text: TemplatesCopy.Page.defaultBadge)] : [],
                        subtitle: template.id == defaultID ? TemplatesCopy.Page.defaultForNewMeetings : nil) {
                        requestSelection(template.id)
                    }
                }))
        }
        let starterActions: [TranscriberAction] = starters.map { definition in
            TranscriberAction(
                id: "open-\(definition.id)", title: definition.title, symbol: definition.icon,
                isChosen: currentTemplateID == definition.id,
                badges: definition.id == defaultID
                    ? [TranscriberActionBadge(text: TemplatesCopy.Page.defaultBadge)] : [],
                subtitle: definition.id == defaultID ? TemplatesCopy.Page.defaultForNewMeetings : nil) {
                if isNewDraft {
                    startDraft(from: definition)
                } else {
                    requestSelection(definition.id)
                }
            }
        }
        sections.append(TranscriberActionSection(id: "starters", title: TemplatesCopy.Page.starters, actions: starterActions))
        var actions: [TranscriberAction] = [
            TranscriberAction(id: "new", title: TemplatesCopy.newTemplate, symbol: "plus",
                              shortcut: TemplatesShortcuts.newTemplate) { beginNewTemplate() },
            TranscriberAction(id: "duplicate", title: TemplatesCopy.duplicate, symbol: "plus.square.on.square",
                              shortcut: TemplatesShortcuts.duplicate,
                              isEnabled: currentTemplateID != nil) {
                if let currentTemplateID { requestDuplicate(currentTemplateID) }
            },
            TranscriberAction(id: "change-icon", title: TemplatesCopy.Page.changeIcon, symbol: "person.crop.circle",
                              isEnabled: draft != nil) { showIconPicker = true },
            TranscriberAction(id: "move-up", title: TemplatesCopy.Page.moveUp, symbol: "arrow.up",
                              isEnabled: canMoveCurrentTemplate(.up)) {
                if let currentTemplateID { moveTemplate(id: currentTemplateID, direction: .up) }
            },
            TranscriberAction(id: "move-down", title: TemplatesCopy.Page.moveDown, symbol: "arrow.down",
                              isEnabled: canMoveCurrentTemplate(.down)) {
                if let currentTemplateID { moveTemplate(id: currentTemplateID, direction: .down) }
            },
        ]
        if isNewDraft {
            // A new draft begins from any template in the library, as the form under the name
            // does: the starters first, then the person's own templates.
            actions.append(TranscriberAction(
                id: "start-from", title: TemplatesCopy.Page.startFromStarter, symbol: "plus",
                children: startFromSections()))
        }
        sections.append(TranscriberActionSection(id: "template-actions", actions: actions))
        if let id = draft?.id, let template = customTemplates.first(where: { $0.id == id }) {
            sections.append(TranscriberActionSection(id: "template-delete", actions: [
                TranscriberAction(id: "delete", title: TemplatesCopy.deleteEllipsis, symbol: "trash",
                                  role: .destructive, isEnabled: !isDirty) {
                    templateToDelete = template
                },
            ]))
        }
        return sections
    }

    private var currentTemplateID: String? {
        draft?.id ?? selection
    }

    private func canMoveCurrentTemplate(_ direction: MeetingTemplatesPageLogic.MoveDirection) -> Bool {
        guard !isDirty, let currentTemplateID,
              let index = customTemplates.firstIndex(where: { $0.id == currentTemplateID }) else { return false }
        return MeetingTemplatesPageLogic.destinationIndex(
            from: index, direction: direction, count: customTemplates.count) != nil
    }

    @ViewBuilder
    private func defaultSwitchControl(width: CGFloat) -> some View {
        if let starter = selectedDefinition, draft == nil {
            HStack(spacing: TranscriberTheme.spacing8) {
                if !TranscriberPageGrid.isBelow(520, width: width) {
                    Text(MeetingTemplatesPageLogic.defaultSwitchTitle)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .transcriberCut(MeetingTemplatesPageLogic.defaultSwitchTitle)
                }
                Toggle(MeetingTemplatesPageLogic.defaultSwitchTitle, isOn: Binding(
                    get: { defaultID == starter.id },
                    set: { on in
                        controller.updateDefaultMeetingTemplate(
                            id: on ? starter.id : MeetingTemplates.autoID)
                    }))
                    .labelsHidden()
                    .toggleStyle(.transcriberSwitch)
                    .controlSize(.small)
            }
            .transcriberHelp(MeetingTemplatesPageLogic.defaultSwitchHelp)
            .accessibilityElement(children: .contain)
        } else if let current = draft {
            let storedID = current.id.flatMap { id in
                customTemplates.contains(where: { $0.id == id }) ? id : nil
            }
            let original = storedID == defaultID
            HStack(spacing: TranscriberTheme.spacing8) {
                if !TranscriberPageGrid.isBelow(520, width: width) {
                    Text(MeetingTemplatesPageLogic.defaultSwitchTitle)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .transcriberCut(MeetingTemplatesPageLogic.defaultSwitchTitle)
                }
                Toggle(MeetingTemplatesPageLogic.defaultSwitchTitle, isOn: Binding(
                    get: { draftDefault ?? original },
                    set: { draftDefault = $0 == original ? nil : $0 }))
                    .labelsHidden()
                    .toggleStyle(.transcriberSwitch)
                    .controlSize(.small)
            }
            .transcriberHelp(MeetingTemplatesPageLogic.defaultSwitchHelp)
            .accessibilityElement(children: .contain)
        }
    }

    private var duplicateBarButton: some View {
        Button {
            if let currentTemplateID { requestDuplicate(currentTemplateID) }
        } label: {
            TranscriberIcon(.copy, size: TranscriberTheme.glyphSmall)
                .frame(width: rem(TranscriberControlSize.regular.height),
                       height: rem(TranscriberControlSize.regular.height))
                .contentShape(Rectangle())
        }
        .buttonStyle(.transcriberIcon(size: .regular, tone: .secondary))
        .disabled(currentTemplateID == nil)
        .transcriberHelp(TemplatesCopy.duplicate)
        .accessibilityLabel(TemplatesCopy.duplicate)
    }

    private var newTemplateBarButton: some View {
        Button {
            beginNewTemplate()
        } label: {
            TranscriberIcon(.plus, size: TranscriberTheme.glyphSmall)
                .frame(width: rem(TranscriberControlSize.regular.height),
                       height: rem(TranscriberControlSize.regular.height))
                .contentShape(Rectangle())
        }
        .buttonStyle(.transcriberIcon(size: .regular, tone: .secondary))
        .transcriberHelp(TemplatesCopy.newTemplate)
        .accessibilityLabel(TemplatesCopy.newTemplate)
    }

    // MARK: Workspace and text column

    /// Writes a chosen block list width in unzoomed points on its release or arrow step.
    private func commitBlocksPanelWidth(_ width: CGFloat) {
        blocksPanelPreview = nil
        guard renderState == nil else { return }
        TranscriberPanelWidthStore.live.setWidth(width, panel: TranscriberPanelWidthID.templatesBlocks)
    }

    /// Writes a chosen example width in unzoomed points on its release or arrow step.
    private func commitExamplePanelWidth(_ width: CGFloat) {
        examplePanelPreview = nil
        guard renderState == nil else { return }
        TranscriberPanelWidthStore.live.setWidth(width, panel: TranscriberPanelWidthID.templatesExample)
    }

    /// Forgets the chosen block list width, so it follows the window again.
    private func resetBlocksPanelWidth() {
        blocksPanelPreview = nil
        guard renderState == nil else { return }
        TranscriberPanelWidthStore.live.clear(panel: TranscriberPanelWidthID.templatesBlocks)
    }

    /// Forgets the chosen example width, so it follows the window again.
    private func resetExamplePanelWidth() {
        examplePanelPreview = nil
        guard renderState == nil else { return }
        TranscriberPanelWidthStore.live.clear(panel: TranscriberPanelWidthID.templatesExample)
    }

    @ViewBuilder
    private func blocksWorkspaceView(width: CGFloat) -> some View {
        if let current = draft {
            let layout = TemplateBlocksLogic.hasLayout(skeleton: current.skeleton)
            TemplateBlocksWorkspace(
                source: layout ? draftBinding.skeleton : draftBinding.prompt,
                prompt: draftBinding.prompt,
                hasLayout: layout,
                isReadOnly: false,
                pageWidth: width,
                mode: .constant(.blocks),
                exampleChoice: exampleChoiceBinding,
                savedMeetings: savedExampleMeetings,
                exampleOverride: exampleOverride,
                chosenMeeting: chosenExampleMeeting,
                pictureTopHovered: renderState?.hoveredTopChips ?? false,
                state: blocksState,
                storedBlocksWidth: storedBlocksPanelWidth,
                storedExampleWidth: storedExamplePanelWidth,
                previewBlocksWidth: blocksPanelPreview,
                previewExampleWidth: examplePanelPreview,
                previewHeldY: panelHeldY,
                onPreviewBlocksWidth: { blocksPanelPreview = $0 },
                onPreviewExampleWidth: { examplePanelPreview = $0 },
                onCommitBlocksWidth: commitBlocksPanelWidth,
                onCommitExampleWidth: commitExamplePanelWidth,
                onResetBlocksWidth: resetBlocksPanelWidth,
                onResetExampleWidth: resetExamplePanelWidth,
                onRemoveBlock: { text, index, fromSkeleton in
                    removedBlockBackup = RemovedBlock(text: text, index: index, fromSkeleton: fromSkeleton)
                }
            )
        } else if let starter = selectedDefinition {
            TemplateBlocksWorkspace(
                source: .constant(starter.skeleton ?? starter.promptBody),
                prompt: .constant(starter.promptBody),
                hasLayout: TemplateBlocksLogic.hasLayout(skeleton: starter.skeleton ?? ""),
                isReadOnly: true,
                pageWidth: width,
                mode: .constant(.blocks),
                exampleChoice: exampleChoiceBinding,
                savedMeetings: savedExampleMeetings,
                exampleOverride: exampleOverride,
                chosenMeeting: chosenExampleMeeting,
                pictureTopHovered: renderState?.hoveredTopChips ?? false,
                state: blocksState,
                storedBlocksWidth: storedBlocksPanelWidth,
                storedExampleWidth: storedExamplePanelWidth,
                previewBlocksWidth: blocksPanelPreview,
                previewExampleWidth: examplePanelPreview,
                previewHeldY: panelHeldY,
                onPreviewBlocksWidth: { blocksPanelPreview = $0 },
                onPreviewExampleWidth: { examplePanelPreview = $0 },
                onCommitBlocksWidth: commitBlocksPanelWidth,
                onCommitExampleWidth: commitExamplePanelWidth,
                onResetBlocksWidth: resetBlocksPanelWidth,
                onResetExampleWidth: resetExamplePanelWidth,
                onRemoveBlock: { _, _, _ in }
            )
        }
    }

    /// The live example beside either face, from the same choice and draft.
    private var examplePanelView: some View {
        TemplateBlockExamplePanel(
            source: currentBlocksSource?.text ?? "",
            choice: exampleChoice,
            savedMeetings: savedExampleMeetings,
            overrideMeeting: exampleOverride,
            chosenMeeting: chosenExampleMeeting,
            chosenBlockIndex: blocksState.chosenBlockIndex,
            onChoice: { exampleChoiceBinding.wrappedValue = $0 }
        )
    }

    /// The stored text as its two editors, the heading helper and what is sent to the model.
    /// The example stays beside it, folded behind its button at a narrow width as in Blocks.
    private func textColumn(width: CGFloat) -> some View {
        let panels = TemplateBlocksLogic.panels(width: width, mode: .text)
        return HStack(alignment: .top, spacing: 0) {
            if !panels.showsExampleInline && blocksState.showsFoldedExample {
                examplePanelView
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
            ScrollView {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing32) {
                    if let current = draft {
                        let check = MeetingTemplatesPageLogic.validateSave(
                            name: current.name, prompt: current.prompt, skeleton: current.skeleton)
                        instructionsEditor(
                            current: current,
                            normalizedSkeleton: check.normalizedSkeleton,
                            headingSkeleton: MeetingTemplatesPageLogic.skeletonFromPromptHeadings(current.prompt))
                        layoutEditor(
                            current: current,
                            diagnostics: check.skeletonDiagnostics,
                            normalizedSkeleton: check.normalizedSkeleton
                        )
                        .zIndex(TranscriberLayer.raised.zIndex)
                        instructionTailView(current)
                    } else if let starter = selectedDefinition {
                        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                            TranscriberFormSectionHeader(TemplatesCopy.Page.instructions)
                            starterInstructions(starter.promptBody)
                        }
                        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                            if let skeleton = starter.skeleton,
                               TemplateBlocksLogic.hasLayout(skeleton: skeleton) {
                                starterLayout(skeleton, id: starter.id)
                            } else {
                                TranscriberFormSectionHeader(
                                    TemplatesCopy.Page.outputLayout,
                                    help: TemplatesCopy.Page.noLayoutHelp(starter.title))
                            }
                        }
                        .zIndex(TranscriberLayer.raised.zIndex)
                        instructionTailView(MeetingTemplatesPageLogic.Draft(starter: starter))
                    }
                }
                .frame(maxWidth: TranscriberTheme.editorColumnMaxWidth, alignment: .leading)
                .padding(.horizontal, TranscriberTheme.spacing20)
                .padding(.top, TranscriberTheme.spacing16)
                .padding(.bottom, TranscriberTheme.spacing24)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { documentArea = $0 }
            .frame(maxWidth: .infinity, alignment: .topLeading)
                if panels.showsExampleInline {
                    examplePanelView
                        .frame(width: TemplatePanelLayout.drawnWidth(
                            TemplatePanelLayout.fit(pageWidth: width, storedBlocks: nil,
                                                    storedExample: examplePanelPreview ?? storedExamplePanelWidth,
                                                    showsPalette: false, showsExampleInline: true).example,
                            factor: TranscriberTheme.zoom.factor),
                               alignment: .leading)
                        .background(TranscriberTheme.backgroundRaised)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        // The edge stands on the boundary of the editor and the example, so its grip zone
        // takes no width from the fit the readouts name.
        .overlay(alignment: .topLeading) {
            if panels.showsExampleInline, width > 0 {
                ZStack(alignment: .topLeading) {
                    // The boundary rule stands inside the width the fit names, at the trailing edge
                    // of the editor, under the edge that stands on the same boundary.
                    Rectangle()
                        .fill(TranscriberTheme.listHairline)
                        .frame(width: TranscriberTheme.hairline)
                        .frame(maxHeight: .infinity)
                        .offset(x: width - TemplatePanelLayout.drawnWidth(
                            TemplatePanelLayout.fit(pageWidth: width, storedBlocks: nil,
                                                    storedExample: examplePanelPreview ?? storedExamplePanelWidth,
                                                    showsPalette: false, showsExampleInline: true).example,
                            factor: TranscriberTheme.zoom.factor)
                            - TranscriberTheme.hairline)
                        .allowsHitTesting(false)
                    textExampleDivider(width: width, panels: panels)
                        .offset(x: width - TemplatePanelLayout.drawnWidth(
                            TemplatePanelLayout.fit(pageWidth: width, storedBlocks: nil,
                                                    storedExample: examplePanelPreview ?? storedExamplePanelWidth,
                                                    showsPalette: false, showsExampleInline: true).example,
                            factor: TranscriberTheme.zoom.factor)
                            - rem(TranscriberPaneDividerMetrics.verticalEdgeWidth) / 2)
                }
            }
        }
    }

    /// The edge between the text editor and the example, sharing the chosen example width
    /// with the blocks face. The block list stands folded in this face, so only this edge
    /// shows here.
    private func textExampleDivider(width: CGFloat, panels: TemplateBlocksLogic.Panels) -> some View {
        let factor = TranscriberTheme.zoom.factor
        let page = width / factor
        let fit = TemplatePanelLayout.fit(pageWidth: width, storedBlocks: nil,
                                          storedExample: examplePanelPreview ?? storedExamplePanelWidth,
                                          showsPalette: false, showsExampleInline: panels.showsExampleInline,
                                          factor: factor)
        return TranscriberPanelWidthDivider(
            value: TemplatePanelLayout.drawnWidth(fit.example, factor: factor),
            minimum: TemplatePanelLayout.drawnWidth(TemplatePanelLayout.exampleLeast, factor: factor),
            maximum: TemplatePanelLayout.drawnWidth(
                TemplatePanelLayout.exampleMaximum(pageWidth: width, blocks: 0, factor: factor), factor: factor),
            standard: TemplatePanelLayout.drawnWidth(TemplatePanelLayout.standardExample(pageUnzoomed: page), factor: factor),
            side: .trailing,
            label: TemplatesCopy.Page.examplePanelWidth,
            previewValue: examplePanelPreview == nil ? nil
                : TemplatePanelLayout.drawnWidth(fit.example, factor: factor),
            heldLabel: { shown in
                TemplatePanelLayout.exampleReadout(editor: page - shown / factor, example: shown / factor)
            },
            previewHeldY: panelHeldY.map { rem($0) },
            onPreview: { examplePanelPreview = $0.map { $0 / factor } },
            onCommit: { commitExamplePanelWidth($0 / factor) },
            onReset: resetExamplePanelWidth)
            .frame(maxHeight: .infinity)
    }

    /// Reads the recent meetings of this Mac once, off the main thread, for the example
    /// menu. Only the words the menu shows are kept. The notes of a meeting are read
    /// when the person chooses it, never for the meetings nobody picks.
    private func loadSavedExampleMeetings() {
        guard renderState == nil, savedExampleMeetings.isEmpty else { return }
        let databaseURL = controller.dictationStore.resolvedDatabaseURL
        Task { @MainActor in
            let records = await Task.detached(priority: .userInitiated) {
                (try? DictationStore(databaseURL: databaseURL).recentMeetings(limit: 10)) ?? []
            }.value
            let mapped = records.map { record -> TemplateBlockExampleMeeting in
                TemplateBlockExampleMeeting(
                    id: record.id, title: record.title,
                    dateLabel: TemplateBlocksLogic.savedDateLabel(startTime: record.startTime),
                    lengthLabel: TemplateBlocksLogic.lengthLabel(seconds: record.durationSeconds),
                    notes: "")
            }
            if savedExampleMeetings.isEmpty { savedExampleMeetings = mapped }
        }
    }


    // MARK: - 5. ACTION PANEL

    /// The Command-K panel: the selected template's actions first, then the page's own.
    private func actionSections() -> [TranscriberActionSection] {
        var sections: [TranscriberActionSection] = []
        if draft == nil, let starter = starters.first(where: { $0.id == selection }) {
            var actions = [
                TranscriberAction(id: "duplicate", title: TemplatesCopy.Page.duplicateToEdit, symbol: "plus.square.on.square",
                             shortcut: TemplatesShortcuts.duplicate) { requestDuplicate(starter.id) },
            ]
            if defaultID != starter.id {
                actions.append(TranscriberAction(id: "set-default", title: TemplatesCopy.Page.setAsDefault, symbol: "star") {
                    controller.updateDefaultMeetingTemplate(id: starter.id)
                })
            }
            sections.append(TranscriberActionSection(id: "starter", title: starter.title, actions: actions))
        } else if let id = draft?.id, let template = customTemplates.first(where: { $0.id == id }) {
            let index = customTemplates.firstIndex(where: { $0.id == id })
            var actions: [TranscriberAction] = []
            if isDirty {
                actions.append(TranscriberAction(id: "save", title: TemplatesCopy.save, symbol: "checkmark", shortcut: TemplatesShortcuts.save, isEnabled: canCommit) { persistDraft() })
            }
            if defaultID != id {
                actions.append(TranscriberAction(id: "set-default", title: TemplatesCopy.Page.setAsDefault, symbol: "star") {
                    controller.updateDefaultMeetingTemplate(id: id)
                })
            }
            actions.append(TranscriberAction(id: "duplicate", title: TemplatesCopy.duplicate, symbol: "plus.square.on.square",
                                        shortcut: TemplatesShortcuts.duplicate) { requestDuplicate(id) })
            actions.append(TranscriberAction(id: "change-icon", title: TemplatesCopy.Page.changeIcon, symbol: "person.crop.circle") {
                showIconPicker = true
            })
            actions.append(TranscriberAction(id: "move-up", title: TemplatesCopy.Page.moveUp, symbol: "arrow.up",
                                        isEnabled: !isDirty && index != 0) {
                moveTemplate(id: id, direction: .up)
            })
            actions.append(TranscriberAction(id: "move-down", title: TemplatesCopy.Page.moveDown, symbol: "arrow.down",
                                        isEnabled: !isDirty && index != customTemplates.count - 1) {
                moveTemplate(id: id, direction: .down)
            })
            sections.append(TranscriberActionSection(id: "template", title: template.name, actions: actions))
            sections.append(TranscriberActionSection(id: "template-delete", actions: [
                TranscriberAction(id: "delete", title: TemplatesCopy.deleteEllipsis, symbol: "trash",
                             shortcut: TemplatesShortcuts.delete, role: .destructive,
                             isEnabled: !isDirty) {
                    templateToDelete = template
                },
            ]))
        } else if isNewDraft {
            sections.append(TranscriberActionSection(id: "draft", title: TemplatesCopy.newTemplate, actions: [
                TranscriberAction(id: "save", title: TemplatesCopy.save, symbol: "checkmark", shortcut: TemplatesShortcuts.save, isEnabled: canCommit) { persistDraft() },
                TranscriberAction(id: "cancel", title: TemplatesCopy.cancel, symbol: "xmark") { _ = cancelOrLeave() },
                TranscriberAction(id: "change-icon", title: TemplatesCopy.Page.changeIcon, symbol: "person.crop.circle") {
                    showIconPicker = true
                },
                TranscriberAction(id: "start-from", title: TemplatesCopy.Page.startFromStarter, symbol: "plus",
                                  children: startFromSections()),
            ]))
        }
        sections.append(TranscriberActionSection(id: "page", title: TemplatesCopy.templates, actions: [
            MeetingsActivityActions.ask(scope: .meetings) { controller.showMeetingChatWindow() },
            TranscriberAction(id: "new", title: TemplatesCopy.newTemplate, symbol: "plus",
                         shortcut: TemplatesShortcuts.newTemplate) { beginNewTemplate() },
            TranscriberAction(id: "import", title: isImporting ? TemplatesCopy.importing : TemplatesCopy.Page.importTemplatesAction, symbol: "square.and.arrow.down",
                         shortcut: TemplatesShortcuts.importFile, isEnabled: !isImporting) { importTemplates() },
            TranscriberAction(id: "export", title: TemplatesCopy.Page.exportTemplatesAction, symbol: "square.and.arrow.up",
                         shortcut: TemplatesShortcuts.exportFile,
                         isEnabled: !customTemplates.isEmpty) { exportTemplates() },
        ]))
        sections.append(contentsOf: DashboardSidebarCommand.panelSections(dashboardSidebar, setUpAgain: { controller.showOnboardingAgain() }))
        return sections
    }

    private func togglePanel() {
        if panel.isOpen {
            panel.close()
        } else {
            // The panel's Save row has to see the composed text.
            takeComposedText()
            panel.open()
        }
    }

    private func runPanelAction(_ action: TranscriberAction) {
        guard let action = panel.run(action) else { return }
        action.perform()
    }

    private func panelOverlay(_ root: [TranscriberActionSection]) -> some View {
        ZStack(alignment: TranscriberActionBarPlacement.header.panelAlignment) {
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture { panel.close() }
                .accessibilityHidden(true)
            TranscriberActionPanel(
                pageTitle: panel.pageTitle,
                sections: panel.visibleSections(root: root),
                selectedID: panel.selectedID(root: root),
                query: $panel.query,
                listedSections: panel.currentSections(root: root),
                onRun: runPanelAction
            )
            .transcriberActionPanelInset()
        }
    }

    /// What an import or export did, on the page's one notice: in the failure tone when something
    /// went wrong and quiet otherwise.
    private func bannerView(_ banner: TemplatesBannerMessage) -> some View {
        TranscriberNotice(style: banner.isError ? .failure : .info, presentation: .panel,
                          message: banner.message, dismissHelp: TemplatesCopy.Page.dismissMessage,
                          onDismiss: { self.banner = nil })
    }

    // MARK: - 6. LIST COLUMN

    /// The width the template list stands at in drawn points for a page width: its held or
    /// stored width inside its limits, else the standard. The list always stands, so it
    /// keeps its least width even when the page that holds it is at its smallest.
    private func libraryDrawnWidth(pageWidth: CGFloat, factor: CGFloat) -> CGFloat {
        let unzoomed = TranscriberPanelWidthLogic.resolved(
            stored: libraryPanelPreview ?? storedLibraryPanelWidth,
            standard: TemplatePanelLayout.libraryStandard,
            minimum: TemplatePanelLayout.libraryLeast,
            maximum: TemplatePanelLayout.libraryMost)
        return TemplatePanelLayout.drawnWidth(unzoomed, factor: factor)
    }

    /// Writes a chosen library width in unzoomed points on its release or arrow step.
    private func commitLibraryPanelWidth(_ width: CGFloat) {
        libraryPanelPreview = nil
        guard renderState == nil else { return }
        TranscriberPanelWidthStore.live.setWidth(width, panel: TranscriberPanelWidthID.templatesLibrary)
    }

    /// Forgets the chosen library width, so it follows the standard again.
    private func resetLibraryPanelWidth() {
        libraryPanelPreview = nil
        guard renderState == nil else { return }
        TranscriberPanelWidthStore.live.clear(panel: TranscriberPanelWidthID.templatesLibrary)
    }

    /// The template list at the left of the page. It always stands and its right edge pulls
    /// through the shared divider. New template leads, then the offered unsaved draft, then
    /// Yours with Meeting and Daily first, then Built in.
    private func libraryColumn(pageWidth: CGFloat, libraryWidth: CGFloat, showsDivider: Bool = true) -> some View {
        let factor = TranscriberTheme.zoom.factor
        let page = pageWidth / factor
        let maximum = max(TemplatePanelLayout.libraryLeast,
                          min(TemplatePanelLayout.libraryMost, page - TemplatePanelLayout.editorLeast))
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Button { beginNewTemplate() } label: {
                    HStack(spacing: TranscriberTheme.spacing6) {
                        TranscriberIcon(.plus, size: TranscriberTheme.glyphSmall)
                        Text(TemplatesCopy.newTemplate)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.transcriber(.secondary, size: .regular))
                .accessibilityLabel(TemplatesCopy.newTemplate)
                .padding(.horizontal, TranscriberTheme.spacing8)
                .frame(height: rem(TemplatesViewMetrics.libraryHeaderHeight))

                if let kept = keptDraftOffer {
                    libraryDraftOffer(kept)
                    Rectangle()
                        .fill(TranscriberTheme.listHairline)
                        .frame(height: TranscriberTheme.hairline)
                        // The room under the rule belongs to the heading below it, so
                        // the heading keeps more room over it than under it.
                        .padding(.top, TranscriberTheme.spacing16)
                }

                libraryGroupLabel(TemplatesCopy.Page.yours)
                ForEach(Array(libraryTemplates.enumerated()), id: \.element.id) { _, template in
                    libraryRow(
                        id: template.id, name: template.name,
                        blocks: TemplateBlocksLogic.blockCountText(
                            TemplateBlockDocument(source: template.skeleton ?? template.prompt).blocks.count),
                        isDefault: template.id == defaultID)
                }

                libraryGroupLabel(TemplatesCopy.Page.builtIn)
                    .padding(.top, TranscriberTheme.spacing8)
                ForEach(Array(starters.enumerated()), id: \.element.id) { _, starter in
                    libraryRow(
                        id: starter.id, name: starter.title,
                        blocks: TemplateBlocksLogic.blockCountText(
                            TemplateBlockDocument(source: starter.skeleton ?? starter.promptBody).blocks.count),
                        isDefault: starter.id == defaultID)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, TranscriberTheme.spacing8)
            .padding(.bottom, TranscriberTheme.spacing12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .frame(width: libraryWidth)
        .frame(maxHeight: .infinity)
        .overlay(alignment: .trailing) {
            if showsDivider {
                Rectangle()
                    .fill(TranscriberTheme.listHairline)
                    .frame(width: TranscriberTheme.hairline)
                    .frame(maxHeight: .infinity)
                    .allowsHitTesting(false)
            }
        }
        .overlay(alignment: .trailing) {
            if showsDivider {
            TranscriberPanelWidthDivider(
                value: libraryWidth,
                minimum: TemplatePanelLayout.drawnWidth(TemplatePanelLayout.libraryLeast, factor: factor),
                maximum: TemplatePanelLayout.drawnWidth(maximum, factor: factor),
                standard: TemplatePanelLayout.drawnWidth(TemplatePanelLayout.libraryStandard, factor: factor),
                side: .leading,
                label: TemplatesCopy.Page.libraryPanelWidth,
                previewValue: libraryPanelPreview == nil ? nil : libraryWidth,
                heldLabel: { shown in
                    TemplatePanelLayout.libraryReadout(library: shown / factor, rest: page - shown / factor)
                },
                previewHeldY: nil,
                onPreview: { libraryPanelPreview = $0.map { $0 / factor } },
                onCommit: { commitLibraryPanelWidth($0 / factor) },
                onReset: resetLibraryPanelWidth)
                .frame(maxHeight: .infinity)
                .offset(x: rem(TranscriberPaneDividerMetrics.verticalEdgeWidth) / 2)
            }
        }
    }

    private func libraryGroupLabel(_ title: String) -> some View {
        Text(title)
            .font(TranscriberTheme.calloutSemibold())
            .foregroundStyle(TranscriberTheme.textSecondary)
            .padding(.horizontal, TranscriberTheme.spacing10)
            .padding(.top, TranscriberTheme.spacing8)
            .padding(.bottom, TranscriberTheme.spacing6)
            .accessibilityAddTraits(.isHeader)
    }

    /// One row of the template list: the name, its block count and the Default badge. The
    /// chosen row stands on the selected plate.
    private func libraryRow(id: String, name: String, blocks: String, isDefault: Bool) -> some View {
        let chosen = currentTemplateID == id
        return Button { requestSelection(id) } label: {
            HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                    Text(name)
                        .font(chosen ? TranscriberTheme.calloutSemibold() : TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .transcriberCut(name)
                        .transcriberHelp(name)
                    Text(blocks)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .transcriberCut(blocks)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if isDefault {
                    Text(TemplatesCopy.Page.defaultBadge)
                        .font(TranscriberTheme.captionSemibold())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .padding(.horizontal, TranscriberTheme.spacing6)
                        .padding(.vertical, TranscriberTheme.spacing2)
                        .overlay {
                            RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                                .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
                        }
                }
            }
            .padding(.horizontal, TranscriberTheme.spacing10)
            .frame(height: rem(TemplatesViewMetrics.libraryRowHeight))
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(chosen ? TranscriberTheme.surfaceSelected
                        : (hoveredLibraryRowID == id ? TranscriberTheme.backgroundHover : Color.clear),
                        in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
            .contentShape(Rectangle())
        }
        .onHover { hovering in
            hoveredLibraryRowID = hovering ? id : (hoveredLibraryRowID == id ? nil : hoveredLibraryRowID)
        }
        .buttonStyle(.transcriber(.quiet, size: .regular, usesDefaultHeight: false))
        .focused($listRowFocus, equals: id)
        .accessibilityLabel(name)
        // The count under the name stands in the value, so a voice hears it after the name.
        .accessibilityValue(isDefault ? "\(blocks), \(TemplatesCopy.Page.defaultForNewMeetings)" : blocks)
        .accessibilityAddTraits(chosen ? [.isSelected] : [])
    }

    /// The offered unsaved draft. Continue opens it. Discard asks first, on the row itself.
    private func libraryDraftOffer(_ kept: TemplatesDraftKeeper.KeptDraft) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing6) {
            Text(TemplatesCopy.Page.unsavedDraft)
                .font(TranscriberTheme.calloutSemibold())
                .foregroundStyle(TranscriberTheme.textSecondary)
                .accessibilityAddTraits(.isHeader)
            if confirmingDiscardDraft {
                Text(TemplatesCopy.Page.discardDraftQuestion)
                    .font(TranscriberTheme.calloutSemibold())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(TemplatesCopy.Page.discardDraftDetail)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: TranscriberTheme.spacing8) {
                    Button(role: .destructive) { discardKeptDraftOffer() } label: {
                        TranscriberButtonLabel(TemplatesCopy.Page.discardDraft)
                    }
                    .buttonStyle(.transcriber(.destructive, size: .compact))
                    Button { confirmingDiscardDraft = false } label: {
                        TranscriberButtonLabel(TemplatesCopy.cancel)
                    }
                    .buttonStyle(.transcriber(.quiet, size: .compact))
                }
            } else {
                HStack(spacing: TranscriberTheme.spacing8) {
                    Button { continueKeptDraft() } label: {
                        TranscriberButtonLabel(TemplatesCopy.Page.continueDraft)
                    }
                    .buttonStyle(.transcriber(.quiet, size: .regular))
                    Button { confirmingDiscardDraft = true } label: {
                        TranscriberButtonLabel(TemplatesCopy.Page.discardDraft)
                    }
                    .buttonStyle(.transcriber(.quiet, size: .regular))
                }
            }
        }
        .padding(.horizontal, TranscriberTheme.spacing10)
        .padding(.top, TranscriberTheme.spacing8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(TemplatesCopy.Page.unsavedDraft)
    }

    // MARK: - 7. DETAIL PANE

    /// The compact Back control, shared by the narrow detail header row.
    private var backButton: some View {
        Button { requestBack() } label: {
            HStack(spacing: TranscriberTheme.spacing4) {
                TranscriberIcon(.caretLeft, size: TranscriberTheme.glyphSmall)
                Text(TemplatesCopy.templates)
                    .transcriberCut(TemplatesCopy.templates)
                    .fixedSize()
            }
            .fixedSize()
            .font(TranscriberControlSize.regular.font())
            .foregroundStyle(TranscriberTheme.textSecondary)
            .padding(.horizontal, TranscriberTheme.spacing4)
        }
        .buttonStyle(.transcriber(.quiet, size: .regular))
        .accessibilityLabel(TemplatesCopy.Page.backToTemplates)
    }

    /// Leaving the narrow detail with unsaved changes asks before discarding them.
    private func requestBack() {
        takeComposedText()
        guard isDirty else {
            performBack()
            return
        }
        pendingAction = .backToList
    }

    private func performBack() {
        narrowShowsDetail = false
        let target = MeetingTemplatesPageLogic.focusAfterBack(selectedID: selection, order: orderedIDs)
        DispatchQueue.main.async {
            listRowFocus = target
        }
    }

    /// With no custom template the pane invites the first one, and otherwise asks for a pick. Its
    /// middle stands where the approved empty board draws it.
    private var noSelectionState: some View {
        emptyBlock()
            .transcriberEmptyPlacement(centre: MeetingTemplatesPageLogic.emptyCentre)
    }

    private func emptyBlock(showsGlyph: Bool = true) -> some View {
        Group {
            if customTemplates.isEmpty {
                TranscriberEmptyState(
                    symbol: "doc.text",
                    title: MeetingTemplatesPageLogic.firstTemplate.title,
                    detail: MeetingTemplatesPageLogic.firstTemplate.detail,
                    showsGlyph: showsGlyph
                ) {
                    Button { beginNewTemplate() } label: { TranscriberButtonLabel(TemplatesCopy.newTemplate) }
                        .buttonStyle(.transcriber(.primary, size: .regular))
                }
            } else {
                TranscriberEmptyState(
                    symbol: "doc.text",
                    title: TemplatesCopy.Page.noSelectionTitle,
                    detail: TemplatesCopy.Page.noSelectionDetail
                )
            }
        }
    }

    @ViewBuilder
    private func starterLayout(_ skeleton: String, id: String) -> some View {
        let readable = TemplateLayoutText.canEditAsDocument(skeleton)
        let title = TranscriberFormSectionHeader(TemplatesCopy.Page.outputLayout, note: TemplatesCopy.Page.optional)
        ViewThatFits(in: .horizontal) {
            HStack(spacing: TranscriberTheme.spacing8) {
                title
                Spacer(minLength: TranscriberTheme.spacing8)
                if readable { rawLayoutButton }
            }
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                title
                if readable {
                    rawLayoutButton
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
            }
        }
        if showsRawLayout || !readable {
            TranscriberLineNumberedEditor(text: .constant(skeleton), isEditable: false,
                                          accessibilityLabel: TemplatesCopy.Page.outputLayout,
                                          placeholderInks: MeetingTemplatesPageLogic.placeholderInks)
        } else {
            TemplateLayoutBox(text: skeleton, documentID: "starter-\(id)", isReadOnly: true,
                              renderState: renderState?.editor, menuArea: documentArea)
        }
    }

    /// A starter's instructions in the well of a custom template, with the editor's inset, type
    /// and line spacing and the heading marks kept as text, so the page reads the same before and
    /// after Duplicate to edit. It carries no accessibility label, because a label on static text
    /// replaces what VoiceOver reads, and the section header above already names it.
    private func starterInstructions(_ text: String) -> some View {
        Text(MeetingTemplatesPageLogic.starterInstructionsAttributed(text))
            .font(TranscriberTheme.body())
            .lineSpacing(TemplatesViewMetrics.instructionsLineSpacing)
            .foregroundStyle(TranscriberTheme.textPrimary)
            .textSelection(.enabled)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, minHeight: MeetingTemplatesPageLogic.instructionsMinHeight(text: text),
                   alignment: .topLeading)
            .padding(.horizontal, TranscriberTheme.spacing12 + TemplatesViewMetrics.textEditorLinePadding)
            .padding(.vertical, TranscriberTheme.spacing12)
            .transcriberTextArea(fill: TranscriberTheme.backgroundRaised)
    }

    // MARK: - 8. EDITOR

    private func titleErrorText(_ message: String) -> some View {
        Text(message)
            .font(TranscriberTheme.caption())
            .foregroundStyle(TranscriberTheme.destructiveText)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// The rows of the Start from a starter menu: the starters, then the custom templates.
    private func startFromSections() -> [TranscriberActionSection] {
        var sections = [
            TranscriberActionSection(id: "starters", title: TemplatesCopy.Page.starters, actions: starters.map { definition in
                TranscriberAction(id: "start-\(definition.id)", title: definition.title, symbol: definition.icon) {
                    startDraft(from: definition)
                }
            }),
        ]
        if !customTemplates.isEmpty {
            sections.append(TranscriberActionSection(id: "custom", title: TemplatesCopy.custom, actions: customTemplates.map { template in
                TranscriberAction(id: "start-\(template.id)", title: template.name,
                             symbol: MeetingTemplates.normalizedCustomIcon(named: template.icon)) {
                    startDraft(from: MeetingTemplates.customDefinition(from: template))
                }
            }))
        }
        return sections
    }

    /// The typed name, held to one line. A line break moves on to the instructions, as Return
    /// does.
    private var nameBinding: Binding<String> {
        Binding(
            get: { draft?.name ?? "" },
            set: { typed in
                let name = MeetingTemplatesPageLogic.singleLineName(typed)
                draft?.name = name
                if typed.contains(where: \.isNewline) { promptFocused = true }
            }
        )
    }

    /// The icon grid on the floating Menu panel surface, below the icon button.
    private func presentIconPicker() {
        TranscriberCustomPanelHost.shared.present(width: TemplatesViewMetrics.iconPanelWidth,
                                             anchor: iconAnchor.listAnchor(),
                                             parent: iconAnchor.window,
                                             onDismiss: { showIconPicker = false }) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                TranscriberPopoverTitle(title: TemplatesCopy.icon, detail: selectedIconLabel(draftBinding.wrappedValue.icon))
                iconPicker(draftBinding.icon)
            }
            .padding(TranscriberTheme.spacing12)
            .frame(width: rem(TemplatesViewMetrics.iconPanelWidth))
            .accessibilityElement(children: .contain)
            .accessibilityLabel(TemplatesCopy.Page.iconPicker)
        }
    }

    @ViewBuilder
    private func instructionsEditor(
        current: MeetingTemplatesPageLogic.Draft,
        normalizedSkeleton: String?,
        headingSkeleton: String?
    ) -> some View {
        let trimmedPrompt = current.prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        let headingCount = MeetingTemplatesPageLogic.promptHeadings(current.prompt).count
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            TranscriberFormSectionHeader(TemplatesCopy.Page.instructions)
                .transcriberHelp(MeetingTemplatesPageLogic.instructionsHelp(hasLayout: normalizedSkeleton != nil))
            TextEditor(text: draftBinding.prompt)
                .font(TranscriberTheme.body())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .scrollContentBackground(.hidden)
                .lineSpacing(TemplatesViewMetrics.instructionsLineSpacing)
                .focused($promptFocused)
                .frame(minHeight: MeetingTemplatesPageLogic.instructionsMinHeight(text: current.prompt))
                .padding(.horizontal, TranscriberTheme.spacing12)
                .padding(.vertical, TranscriberTheme.spacing12)
                .transcriberTextArea(
                    isFocused: promptFocused,
                    isInvalid: showContentError && trimmedPrompt.isEmpty && normalizedSkeleton == nil,
                    fill: TranscriberTheme.backgroundRaised
                )
                .accessibilityLabel(TemplatesCopy.Page.instructions)
                .background {
                    TemplatesPromptEditorAnchor(handle: promptEditorHandle)
                        .accessibilityHidden(true)
                }
            if trimmedPrompt.isEmpty && normalizedSkeleton != nil {
                Text(TemplatesCopy.Page.noInstructions)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textSecondary)
            }
            if showContentError && trimmedPrompt.isEmpty && normalizedSkeleton == nil {
                Text(MeetingTemplatesPageLogic.contentErrorMessage)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.destructiveText)
            }
            if normalizedSkeleton == nil, !keepsInstructionsOnly, let headingSkeleton {
                let note = MeetingTemplatesPageLogic.headingHelperNote(
                    headingCount: headingCount,
                    withoutPlaceholder: MeetingTemplatesPageLogic.sectionsWithoutModelPlaceholder(current.prompt)
                )
                TranscriberCallout(TranscriberCallout.lead(note.lead, note.rest), tone: .suggestion) {
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: TranscriberTheme.spacing8) { headingHelperButtons }
                        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) { headingHelperButtons }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var headingHelperButtons: some View {
        Button {
            writeLayout { skeleton in
                // The helper was drawn from the instructions before a composition landed in
                // them, so the layout is made from the flushed instructions rather than from
                // the text the callout was drawn with.
                MeetingTemplatesPageLogic.skeletonFromPromptHeadings(draft?.prompt ?? "") ?? skeleton
            }
        } label: {
            TranscriberButtonLabel(TemplatesCopy.Page.createLayoutFromHeadings)
        }
        .buttonStyle(.transcriber(.secondary, size: .regular))
        Button {
            keepsInstructionsOnly = true
        } label: {
            TranscriberButtonLabel(TemplatesCopy.Page.keepInstructionsOnly)
        }
        .buttonStyle(.transcriber(.quiet, size: .regular))
    }

    @ViewBuilder
    private func layoutEditor(
        current: MeetingTemplatesPageLogic.Draft,
        diagnostics: [MeetingTemplateSkeletonDiagnostic],
        normalizedSkeleton: String?
    ) -> some View {
        let errorLine = diagnostics.first.flatMap {
            MeetingTemplatesPageLogic.diagnosticLine(for: $0, in: current.skeleton)?.line
        }
        let readable = TemplateLayoutText.canEditAsDocument(current.skeleton)
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            // The heading stands with the first row of its editor: where that row cannot fit
            // whole under it, the heading fades with it instead of standing over a cut well.
            layoutHeader(hasLayout: normalizedSkeleton != nil, readable: readable)
                .modifier(SidebarWholeRow(room: TranscriberTheme.spacing12
                    + rem(NotesEditorMetrics.documentTopGap) + TranscriberLineNumberedEditor.linePitch))

            if let first = diagnostics.first {
                let notice = MeetingTemplatesPageLogic.validationNotice(
                    for: first,
                    line: errorLine,
                    errorCount: diagnostics.count
                )
                TranscriberNotice(
                    style: .failure,
                    presentation: .panel,
                    title: notice.title,
                    message: notice.message,
                    actionTitle: notice.actionTitle,
                    action: {
                        writeLayout { skeleton in
                            // The notice was drawn from the text before a composition landed in it,
                            // so the repair reads the error afresh from the flushed text instead of
                            // applying the range the notice was drawn with.
                            guard let flushed = draft else { return skeleton }
                            let check = MeetingTemplatesPageLogic.validateSave(
                                name: flushed.name, prompt: flushed.prompt, skeleton: skeleton)
                            guard let first = check.skeletonDiagnostics.first else { return skeleton }
                            return MeetingTemplatesPageLogic.removingOffendingLine(for: first, in: skeleton)
                        }
                    },
                    titleTakesInk: true
                )
            }

            let showsText = showsRawLayout || !readable
            let keepsBoth = keptLayoutEditors == draftDocumentID
            ZStack(alignment: .topLeading) {
                if readable, !showsText || keepsBoth {
                    let document = draftDocumentID
                    // Out of sight it keeps its own text, so it takes in nothing until it returns.
                    let shown = showsText ? layoutHandle.session?.document.serialized() : nil
                    TemplateLayoutBox(text: shown ?? current.skeleton, documentID: document.uuidString,
                                      isInvalid: !diagnostics.isEmpty, errorLine: errorLine, handle: layoutHandle,
                                      renderState: renderState?.editor, menuArea: documentArea) { text in
                        // An editor on its way out must not write into the next template.
                        if draftDocumentID == document { draft?.skeleton = text }
                    }
                    .modifier(TemplatesKeptEditor(isShown: !showsText))
                }
                if showsText || keepsBoth {
                    rawLayoutEditor(errorLine: errorLine, hasLayout: normalizedSkeleton != nil)
                        .modifier(TemplatesKeptEditor(isShown: showsText))
                }
            }
            .zIndex(TranscriberLayer.raised.zIndex)

            if let caption = readable ? MeetingTemplatesPageLogic.layoutCaption(normalizedSkeleton)
                : MeetingTemplatesPageLogic.textOnlyNote {
                Text(caption)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// The section title with the text view as a quiet second choice and Insert placeholder. Where
    /// one line cannot hold them the buttons stand under the title and keep the wells' right edge.
    private func layoutHeader(hasLayout: Bool, readable: Bool) -> some View {
        let title = TranscriberFormSectionHeader(TemplatesCopy.Page.outputLayout, note: TemplatesCopy.Page.optional)
            .transcriberHelp(MeetingTemplatesPageLogic.layoutHelp(hasLayout: hasLayout))
        let insert = TranscriberMenuTrigger(
            itemID: "template-placeholder",
            title: TemplatesCopy.Page.insertPlaceholder,
            sections: [TemplateLayoutText.placeholderSection(id: "placeholders", idPrefix: "") { insertPlaceholder($0) }],
            onOpen: { captureEditorSelection() },
            kind: .secondary,
            alignsTrailing: true
        ) {
            TranscriberButtonLabel(TemplatesCopy.Page.insertPlaceholder, leading: .plus, trailing: .caretDown)
                .frame(minHeight: rem(TranscriberControlSize.regular.height))
        }
        .fixedSize()
        return ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                title
                Spacer(minLength: TranscriberTheme.spacing8)
                if readable { rawLayoutButton }
                insert
            }
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                title
                HStack(spacing: TranscriberTheme.spacing8) {
                    Spacer(minLength: 0)
                    if readable { rawLayoutButton }
                    insert
                }
            }
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                title
                VStack(alignment: .trailing, spacing: TranscriberTheme.spacing8) {
                    if readable { rawLayoutButton }
                    insert
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
    }

    /// The layout as the text it is stored as, and back.
    private var rawLayoutButton: some View {
        Button {
            switchLayoutView()
        } label: {
            TranscriberButtonLabel(showsRawLayout ? MeetingTemplatesPageLogic.showAsDocumentTitle
                                   : MeetingTemplatesPageLogic.showAsTextTitle)
                .foregroundStyle(TranscriberTheme.textSecondary)
        }
        .buttonStyle(.transcriber(.quiet, size: .regular))
        .fixedSize()
    }

    /// Shows the layout in its other editor. Both stay as they are, and the one that held the
    /// keyboard hands it over.
    private func switchLayoutView() {
        takeComposedText()
        let toText = !showsRawLayout
        skeletonFocusRequest = 0
        guard let current = draft else {
            // A starter is read, so nothing has to be kept.
            showsRawLayout = toText
            return
        }
        let document = layoutHandle.session
        let text = layoutEditorHandle.textView
        let window = document?.controller.textView.window ?? text?.window
        let leaving: NSTextView? = toText ? document?.controller.textView : text
        let responder = window?.firstResponder
        var holdsKeyboard = leaving != nil && responder === leaving
        if toText, let document {
            // The document editor also holds the keyboard through a field of its own, the link
            // field above all, whose editor stands in the overlay this switch hides as well.
            // Typing must never reach an editor nobody can see.
            let inDocument = (responder as? NSView).map { $0.isDescendant(of: document.controller.scrollView) } ?? false
            // An open link entry holds the keyboard even when another field has the caret. Closing
            // it focuses the document, so the handoff below must reach the editor that stays shown.
            holdsKeyboard = inDocument || document.linkEntryRequested
            if document.linkEntryRequested {
                // The link field stands in the editor this switch hides, so it closes with it and
                // no Return reaches the hidden document.
                document.cancelLinkEntry()
            }
        }
        if holdsKeyboard { window?.makeFirstResponder(nil) }
        if !toText { document?.showLayout(current.skeleton) }
        // A hidden view takes no key, pointer or VoiceOver.
        document?.controller.scrollView.isHidden = toText
        text?.superview?.isHidden = !toText
        keptLayoutEditors = draftDocumentID
        showsRawLayout = toText
        // The document takes the keyboard on this switch when nothing else holds it. The
        // text editor takes it only from the document that held it.
        guard holdsKeyboard || !toText else { return }
        if toText {
            withLayoutEditor(showing: current.skeleton) { _ in }
        } else {
            focusShownDocumentEditor()
        }
    }

    /// Gives the keyboard to the document editor once it is the one shown. A kept editor that a
    /// Cancel unmounted has no session until the switch mounts it, so the session is read after
    /// the state change rather than captured before it, and a field the person clicked into while
    /// it mounted is never taken back.
    private func focusShownDocumentEditor() {
        let document = draftDocumentID
        Task { @MainActor in
            for _ in 0..<10 {
                try? await Task.sleep(for: .milliseconds(20))
                guard draftDocumentID == document, draft != nil, !showsRawEditor else { return }
                guard let session = layoutHandle.session,
                      let window = session.controller.textView.window else { continue }
                let responder = window.firstResponder
                guard responder == nil || responder === window else { return }
                session.controller.takeKeyboard()
                return
            }
        }
    }

    private func rawLayoutEditor(errorLine: Int?, hasLayout: Bool) -> some View {
        TranscriberLineNumberedEditor(
            text: draftBinding.skeleton,
            highlightedLine: errorLine,
            minHeight: rem(hasLayout ? TemplatesViewMetrics.rawLayoutMinHeight
                           : TemplatesViewMetrics.rawEmptyLayoutMinHeight),
            placeholder: MeetingTemplatesPageLogic.emptyLayoutHint,
            accessibilityLabel: TemplatesCopy.Page.outputLayout,
            focusRequest: skeletonFocusRequest,
            documentID: draftDocumentID.uuidString,
            placeholderInks: MeetingTemplatesPageLogic.placeholderInks
        )
        .background {
            TemplatesLayoutEditorAnchor(handle: layoutEditorHandle)
                .accessibilityHidden(true)
        }
        .onReceive(NotificationCenter.default.publisher(for: NSTextView.didChangeSelectionNotification).filter { note in
            // A selection change during an outside write is that write's own shift, not a move. It is
            // told apart while it is posted, because the action below can run after the write ended.
            (note.object as? TranscriberOutsideTextReporting)?.appliesOutsideText != true
        }) { note in
            // Followed on every change, because a resize can replace the text view at any time.
            guard let changed = note.object as? NSTextView else { return }
            // A move the person made in the layout editor re-arms a caret a write forgot.
            if layoutEditorHandle.caretForgotten, changed === layoutEditorHandle.textView {
                layoutEditorHandle.caretForgotten = false
            }
            if changed === layoutEditorHandle.selectionSource {
                layoutEditorHandle.savedSelection = changed.selectedRange()
            } else {
                captureEditorSelection()
            }
        }
    }

    /// The exact text the model gets for this draft, behind its disclosure in Text mode.
    private func instructionTailView(_ current: MeetingTemplatesPageLogic.Draft) -> some View {
        let fixture = MeetingTemplatesPageLogic.fixture(id: previewFixtureID)
        let tailText = MeetingTemplateSkeleton.instructionTail(
            prompt: current.prompt,
            skeleton: MeetingTemplatesPageLogic.normalizedSkeletonText(current.skeleton),
            fixture: fixture
        )
        return DisclosureGroup(TemplatesCopy.Page.whatIsSent, isExpanded: $showInstructionTail) {
            Text(tailText)
                .font(TranscriberTheme.font(size: TemplatesViewMetrics.templateCodeSize, design: .monospaced))
                .foregroundStyle(TranscriberTheme.textSecondary)
                .textSelection(.enabled)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(TranscriberTheme.spacing12)
                .transcriberTextArea()
                .padding(.top, TranscriberTheme.spacing6)
        }
        .disclosureGroupStyle(TranscriberDisclosureStyle(metric: { rem($0) }))
        .font(TranscriberTheme.caption())
        .foregroundStyle(TranscriberTheme.textSecondary)
    }

    @ViewBuilder
    private func iconPicker(_ selection: Binding<String>) -> some View {
        let columns = [
            GridItem(.adaptive(minimum: rem(TemplatesViewMetrics.iconCellSide),
                               maximum: rem(TemplatesViewMetrics.iconCellSide)),
                     spacing: TranscriberTheme.spacing6),
        ]
        let currentIcon = selection.wrappedValue
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            LazyVGrid(columns: columns, alignment: .leading, spacing: TranscriberTheme.spacing6) {
                ForEach(MeetingTemplates.customIconOptions) { icon in
                    Button {
                        selection.wrappedValue = icon.symbolName
                    } label: {
                        TranscriberStoredIcon(symbol: icon.symbolName, size: TranscriberTheme.glyphMedium)
                            .foregroundStyle(
                                currentIcon == icon.symbolName
                                    ? TranscriberTheme.accentText
                                    : TranscriberTheme.textSecondary
                            )
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.transcriber(currentIcon == icon.symbolName ? .tinted : .raised, size: .regular,
                                              bordered: true))
                    .transcriberHelp(icon.label)
                    .accessibilityLabel(icon.label)
                    .accessibilityAddTraits(currentIcon == icon.symbolName ? .isSelected : [])
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func selectedIconLabel(_ icon: String) -> String {
        MeetingTemplates.customIconOptions.first(where: { $0.symbolName == icon })?.label ?? TemplatesCopy.custom
    }

    private func kindLabel(_ kind: MeetingTemplateKind) -> String {
        switch kind {
        case .auto: return TemplatesCopy.Page.autoKind
        case .builtin: return TemplatesCopy.Page.builtInKind
        case .custom: return TemplatesCopy.custom
        }
    }

    // MARK: - 9. ACTIONS AND STATE

    private func applyRenderStateIfNeeded() {
        guard let renderState else { return }
        if let renderDraft = renderState.draft {
            selection = renderState.selection ?? renderDraft.id
            draft = renderDraft
            storedTemplate = customTemplates.first { $0.id == renderDraft.id }
            narrowShowsDetail = true
        } else if let selection = renderState.selection {
            applySelection(selection)
        }
        if let previewFixtureID = renderState.previewFixtureID {
            self.previewFixtureID = previewFixtureID
        }
        if let blocksMode = renderState.blocksMode { self.blocksMode = blocksMode }
        if let exampleChoice = renderState.exampleChoice { self.exampleChoice = exampleChoice }
        exampleOverride = renderState.exampleOverride
        blocksState.chosenBlockIndex = renderState.chosenBlockIndex
        blocksState.hoveredBlockIndex = renderState.hoveredBlockIndex
        blocksState.openInsertIndex = renderState.openInsertIndex
        blocksState.insertMenuSelectedID = renderState.insertMenuSelectedID
        blocksState.showsFoldedExample = renderState.showsFoldedExample
        blocksPanelPreview = renderState.previewBlocksWidth
        examplePanelPreview = renderState.previewExampleWidth
        libraryPanelPreview = renderState.previewLibraryWidth
        keptDraftOffer = renderState.keptDraft
        confirmingDiscardDraft = renderState.confirmsKeptDraftDiscard
        hoveredLibraryRowID = renderState.hoveredLibraryRowID
        if renderState.showsBlockRemovedUndo {
            removedBlockBackup = RemovedBlock(text: "", index: 0, fromSkeleton: true)
        }
        panelHeldY = renderState.previewHeldY
        if let dragCardIndex = renderState.dragCardIndex {
            blocksState.dragCardIndex = dragCardIndex
            blocksState.dragOrigin = renderState.dragOrigin ?? .zero
            blocksState.dragTranslation = renderState.dragTranslation
            blocksState.dragInsertionIndex = renderState.dragInsertionIndex
        }
        showsRawLayout = renderState.showsRawLayout
        if renderState.showInstructionTail {
            showInstructionTail = true
        }
        if let pendingSelection = renderState.pendingSelection {
            pendingAction = .select(pendingSelection)
        }
        dropTargetID = renderState.dropTarget
        banner = renderState.notice.map { TemplatesBannerMessage(message: $0.message, isError: $0.isError) }
        isImporting = renderState.isImporting
        saveError = renderState.saveError
        showNameError = renderState.showsNameError
        if renderState.staysOnList { narrowShowsDetail = false }
        if renderState.opensActions { panel.open() }
        if renderState.opensIconPicker {
            // The grid opens on the icon button, which stands in its window a turn later.
            DispatchQueue.main.async { showIconPicker = true }
        }
        switch renderState.focus {
        case .title: DispatchQueue.main.async { nameFocused = true }
        case .instructions: DispatchQueue.main.async { promptFocused = true }
        case .layout: skeletonFocusRequest += 1
        case nil: break
        }
    }

    /// The file state of the open draft, including the stored template Save may replace.
    private var currentKeptDraft: TemplatesDraftKeeper.KeptDraft? {
        guard let draft else { return nil }
        return TemplatesDraftKeeper.KeptDraft(
            selection: selection, id: draft.id, name: draft.name, prompt: draft.prompt,
            icon: draft.icon, skeleton: draft.skeleton, draftDefault: draftDefault,
            showsRawLayout: showsRawLayout, narrowShowsDetail: narrowShowsDetail,
            stored: storedTemplate
        )
    }

    /// Flushes an unsaved draft on a way out or at termination. A clean page leaves an existing
    /// kept file alone, because only Save, Cancel, Discard or a clean edit clears it. Leaving the
    /// page hands the write to the queue without waiting. Termination waits for it.
    private func keepDraftOnTheWayOut(waitsForWrite: Bool) {
        guard renderState == nil else { return }
        takeComposedText()
        let databaseURL = controller.dictationStore.resolvedDatabaseURL
        guard isDirty, let kept = currentKeptDraft else { return }
        draftKeeper.keep(kept, beside: databaseURL)
        if waitsForWrite {
            draftKeeper.flush(beside: databaseURL)
        } else {
            draftKeeper.flushWithoutWaiting(beside: databaseURL)
        }
    }

    private func clearKeptDraft() {
        guard renderState == nil else { return }
        draftKeeper.clearWithoutWaiting(beside: controller.dictationStore.resolvedDatabaseURL)
    }

    /// Offers the kept draft in the list without opening it. The page opens on the default
    /// template, and the unsaved draft stands beside it until the person chooses.
    private func offerKeptDraftIfNeeded() {
        guard renderState == nil else { return }
        keptDraftOffer = draftKeeper.restore(beside: controller.dictationStore.resolvedDatabaseURL)
    }

    /// Opens the default template when the page first stands with nothing open, so the
    /// library always has a chosen row. A chosen template from elsewhere wins in onAppear.
    private func openInitialTemplateIfNeeded() {
        guard renderState == nil, selection == nil, draft == nil else { return }
        let target = MeetingTemplatesPageLogic.initialSelection(
            defaultID: defaultID, customIDs: customTemplates.map(\.id), starterIDs: starters.map(\.id))
        applySelection(target)
    }

    /// Continues the offered draft. A stored template that changed or went away stays
    /// untouched, and the kept text opens as a new unsaved template with a free name.
    private func continueKeptDraft() {
        guard let kept = keptDraftOffer else { return }
        keptDraftOffer = nil
        confirmingDiscardDraft = false
        restoreKeptDraft(kept)
    }

    /// Discards the offered draft after the row asked first. Stored templates stay as they are.
    private func discardKeptDraftOffer() {
        confirmingDiscardDraft = false
        keptDraftOffer = nil
        clearKeptDraft()
    }

    /// Shows the kept draft without consuming its file. A stored template that changed or went
    /// away stays untouched, and the kept text opens as a new unsaved template with a free name.
    private func restoreKeptDraft(_ kept: TemplatesDraftKeeper.KeptDraft) {
        let restoration = TemplatesDraftRestoreLogic.result(for: kept, templates: customTemplates)
        selection = restoration.selection
        storedTemplate = restoration.stored
        draftDefault = restoration.isConflict ? (kept.draftDefault == true ? true : nil) : kept.draftDefault
        showsRawLayout = kept.showsRawLayout
        narrowShowsDetail = kept.narrowShowsDetail
        draftDocumentID = UUID()
        layoutEditorHandle.savedSelection = nil
        keepsInstructionsOnly = false
        draft = restoration.draft
        if restoration.isConflict {
            banner = TemplatesBannerMessage(message: MeetingTemplatesPageLogic.keptDraftConflictMessage,
                                            isError: false)
        }
        showNameError = false
        showContentError = false
        saveError = nil
    }

    /// Takes text an input method is still composing into the draft. Everything that reads the
    /// draft, writes it from outside or leaves it runs this first, since that text is not in it yet.
    private func takeComposedText() {
        // The plain text and instructions editors reach the draft through a binding, which a
        // pending composition does not reach by itself, and a pressed button holds the keyboard
        // by the time its action runs. Both editors are therefore read directly, from the
        // editor itself.
        takeComposedText(from: layoutEditorHandle.textView, field: \.skeleton, shown: showsRawEditor)
        // Both faces stand in the page, so the instructions editor is the marked one in its area.
        let markedPrompt = TemplatesLayoutEditorHandle.textView(
            inAreaOf: promptEditorHandle.anchor) { $0.hasMarkedText() }
        takeComposedText(from: markedPrompt ?? promptEditorHandle.textView, field: \.prompt, shown: true)
        let layout = layoutHandle.session?.controller
        let window = layout?.textView.window ?? layoutEditorHandle.textView?.window ?? NSApp.keyWindow
        // The name and any other field hand their text on when told of a change.
        if let editor = window?.firstResponder as? NSTextView, editor !== layout?.textView, editor.hasMarkedText() {
            editor.unmarkText()
            editor.didChangeText()
        }
        layout?.takeRemainingText()
    }

    /// Commits the composition an editor still holds and writes the editor's own text into the
    /// draft field it feeds, so the draft holds the words before anything reads them. An editor
    /// that is not the shown one for its field keeps a stale text and is left alone.
    ///
    /// The draft gets the words first. An editor of the system puts the text of its binding back
    /// as soon as nothing is marked any more, and the words would be gone with it.
    private func takeComposedText(from editor: NSTextView?,
                                  field: WritableKeyPath<MeetingTemplatesPageLogic.Draft, String>,
                                  shown: Bool) {
        guard shown, let editor, editor.hasMarkedText() else { return }
        let text = editor.string
        func write() {
            guard var current = draft, current[keyPath: field] != text else { return }
            current[keyPath: field] = text
            draft = current
        }
        write()
        editor.unmarkText()
        editor.didChangeText()
        write()
    }

    private func requestSelection(_ id: String) {
        takeComposedText()
        if isDirty {
            pendingAction = .select(id)
            return
        }
        applySelection(id)
    }

    private func applySelection(_ id: String) {
        // A jump into one document never takes the keyboard in the next one.
        skeletonFocusRequest = 0
        draftDefault = nil
        layoutEditorHandle.savedSelection = nil
        selection = id
        keepsInstructionsOnly = false
        showsRawLayout = false
        showNameError = false
        showContentError = false
        saveError = nil
        // Opening the template that is already open is the same document.
        if draft?.id != id { draftDocumentID = UUID() }
        if let custom = customTemplates.first(where: { $0.id == id }) {
            draft = MeetingTemplatesPageLogic.Draft(template: custom)
            storedTemplate = custom
        } else {
            draft = nil
            storedTemplate = nil
        }
        narrowShowsDetail = true
        blocksMode = .blocks
        blocksState.reset()
        editingName = false
        removedBlockBackup = nil
    }

    private func beginNewTemplate() {
        takeComposedText()
        if isDirty {
            pendingAction = .newDraft
            return
        }
        startNewDraft()
    }

    private func startNewDraft() {
        skeletonFocusRequest = 0
        draftDefault = nil
        layoutEditorHandle.savedSelection = nil
        selection = nil
        keepsInstructionsOnly = false
        showsRawLayout = false
        draftDocumentID = UUID()
        draft = MeetingTemplatesPageLogic.Draft()
        storedTemplate = nil
        showNameError = false
        showContentError = false
        saveError = nil
        narrowShowsDetail = true
        blocksMode = .blocks
        blocksState.reset()
        editingName = false
        removedBlockBackup = nil
    }

    private func requestDuplicate(_ id: String) {
        takeComposedText()
        if isDirty {
            pendingAction = .duplicate(id)
            return
        }
        beginDuplicate(id: id)
    }

    private func beginDuplicate(id: String) {
        draftDefault = nil
        layoutEditorHandle.savedSelection = nil
        showsRawLayout = false
        let source: MeetingTemplatesPageLogic.Draft
        if let starter = starters.first(where: { $0.id == id }) {
            source = MeetingTemplatesPageLogic.Draft(starter: starter)
        } else if let custom = customTemplates.first(where: { $0.id == id }) {
            source = MeetingTemplatesPageLogic.Draft(
                id: nil,
                name: custom.name,
                prompt: custom.prompt,
                icon: custom.icon,
                skeleton: custom.skeleton ?? ""
            )
        } else {
            return
        }
        let unique = MeetingTemplatesPageLogic.duplicatedName(
            for: source.name,
            existingNames: customTemplates.map(\.name)
        )
        selection = nil
        draftDocumentID = UUID()
        draft = MeetingTemplatesPageLogic.Draft(
            id: nil,
            name: unique,
            prompt: source.prompt,
            icon: source.icon,
            skeleton: source.skeleton
        )
        storedTemplate = nil
        showNameError = false
        showContentError = false
        saveError = nil
        narrowShowsDetail = true
        blocksMode = .blocks
        blocksState.reset()
        editingName = false
        removedBlockBackup = nil
    }

    private func startDraft(from definition: MeetingTemplateDefinition) {
        takeComposedText()
        // Another text is another document, so Undo never brings the replaced one back into it.
        draftDocumentID = UUID()
        draftDefault = nil
        layoutEditorHandle.savedSelection = nil
        showsRawLayout = false
        let unique = MeetingTemplatesPageLogic.duplicatedName(
            for: definition.title,
            existingNames: customTemplates.map(\.name)
        )
        selection = nil
        draft = MeetingTemplatesPageLogic.Draft(
            id: nil,
            name: unique,
            prompt: definition.promptBody,
            icon: definition.icon,
            skeleton: definition.skeleton ?? ""
        )
        storedTemplate = nil
        showNameError = false
        showContentError = false
        saveError = nil
        narrowShowsDetail = true
        blocksMode = .blocks
        blocksState.reset()
        editingName = false
        removedBlockBackup = nil
    }

    private func run(_ action: PendingAction) {
        switch action {
        case .select(let id):
            applySelection(id)
        case .newDraft:
            startNewDraft()
        case .duplicate(let id):
            beginDuplicate(id: id)
        case .backToList:
            revertDraft()
            performBack()
        }
    }

    private func persistDraft() {
        takeComposedText()
        guard isDirty, let current = draft else { return }
        let check = MeetingTemplatesPageLogic.validateSave(
            name: current.name,
            prompt: current.prompt,
            skeleton: current.skeleton
        )
        showNameError = check.nameError
        showContentError = check.contentError
        guard check.canSave else {
            AccessibilityNotification.Announcement(TemplatesCopy.Page.cannotSaveYet).post()
            return
        }
        let trimmedName = current.name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPrompt = current.prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        let savedID: String
        if let id = current.id {
            guard MeetingTemplatesPageLogic.storedTemplateIsCurrent(
                id: id, baseline: storedTemplate, templates: customTemplates
            ) else {
                detachDraftFromStoredTemplate()
                return
            }
            let saved = controller.updateCustomMeetingTemplate(
                id: id,
                name: trimmedName,
                prompt: trimmedPrompt,
                icon: current.icon,
                skeleton: check.normalizedSkeleton,
                makeDefault: draftDefault
            )
            guard saved else {
                saveError = TemplatesCopy.Page.saveFailed
                return
            }
            savedID = id
        } else {
            guard let newID = controller.createCustomMeetingTemplate(
                name: trimmedName,
                prompt: trimmedPrompt,
                icon: current.icon,
                skeleton: check.normalizedSkeleton,
                makeDefault: draftDefault
            ) else {
                saveError = TemplatesCopy.Page.saveFailed
                return
            }
            savedID = newID
        }
        let savedTemplate = customTemplates.first(where: { $0.id == savedID }) ?? CustomMeetingTemplate(
            id: savedID,
            name: trimmedName,
            prompt: trimmedPrompt,
            icon: current.icon,
            skeleton: check.normalizedSkeleton
        )
        draftDefault = nil
        selection = savedID
        let savedDraft = MeetingTemplatesPageLogic.Draft(template: savedTemplate)
        storedTemplate = savedTemplate
        if savedDraft.skeleton != current.skeleton {
            // The remembered caret moves with the trimmed text. The text view is about to get that
            // text from outside, so its own selection counts again only once it has the keyboard.
            layoutEditorHandle.savedSelection = layoutEditorHandle.savedSelection.flatMap {
                MeetingTemplatesPageLogic.selectionAfterTrim($0, from: current.skeleton, to: savedDraft.skeleton)
            }
            layoutEditorHandle.selectionSource = nil
            // A document that is out of sight takes the saved text as one undo step on its return.
            if !showsRawEditor { layoutHandle.session?.adoptSavedLayout(savedDraft.skeleton) }
            // A plain text editor that holds the keyboard stays on screen, so its caret is put
            // back where the text it kept now stands.
            if let editor = layoutEditorHandle.textView, editor.window?.firstResponder === editor {
                restoreEditorSelection(showing: savedDraft.skeleton)
            }
        }
        draft = savedDraft
        clearKeptDraft()
        saveError = nil
        showNameError = false
        showContentError = false
        nameFocused = false
        AccessibilityNotification.Announcement(TemplatesCopy.Page.templateSaved).post()
    }

    /// Keeps edited text when its stored template changed, without binding Save to the old id.
    private func detachDraftFromStoredTemplate() {
        guard var current = draft else { return }
        current.id = nil
        current.name = MeetingTemplatesPageLogic.availableName(
            for: current.name, existingNames: customTemplates.map(\.name)
        )
        draft = current
        storedTemplate = nil
        selection = nil
        draftDefault = draftDefault == true ? true : nil
        draftDocumentID = UUID()
        keptLayoutEditors = nil
        layoutEditorHandle.savedSelection = nil
        banner = TemplatesBannerMessage(message: MeetingTemplatesPageLogic.keptDraftConflictMessage,
                                        isError: false)
        saveError = nil
    }

    /// Escape and Cancel, in the bar and in the Actions panel, one step at a time. While the leave
    /// guard shows, all of them cancel the leaving and keep the draft, so only Discard changes
    /// loses it there. Answers false when
    /// there is nothing to cancel or leave, so an Escape goes on to the window.
    private func cancelOrLeave() -> Bool {
        takeComposedText()
        if pendingAction != nil {
            keepEditing()
            return true
        }
        switch escapeAction {
        case .discardDraft: cancelDraft()
        case .leaveDetail: performBack()
        case .none: return false
        }
        return true
    }

    /// Puts the saved template back, or closes a draft that was never saved. Closing one leaves
    /// nothing to show beside the list, so a one-column page returns to the list.
    private func cancelDraft() {
        clearKeptDraft()
        let closesNewDraft = isNewDraft
        revertDraft()
        if closesNewDraft {
            if isSingleColumn { performBack() } else { narrowShowsDetail = false }
        }
    }

    /// The draft as saved, or none when it was never saved, with its error marks cleared and the
    /// layout caret forgotten, since that one belongs to the discarded text.
    private func revertDraft() {
        draftDefault = nil
        keptLayoutEditors = nil
        layoutEditorHandle.savedSelection = nil
        layoutEditorHandle.selectionSource = nil
        if let editor = layoutEditorHandle.textView, editor.window?.firstResponder === editor {
            editor.window?.makeFirstResponder(nil)
        }
        if let id = draft?.id, let custom = customTemplates.first(where: { $0.id == id }) {
            draft = MeetingTemplatesPageLogic.Draft(template: custom)
            storedTemplate = custom
        } else {
            draft = nil
            storedTemplate = nil
        }
        showNameError = false
        showContentError = false
        saveError = nil
        nameFocused = false
    }

    private func confirmDelete() {
        guard let template = templateToDelete else { return }
        let previousCustomIDs = customTemplates.map(\.id)
        let remainingCustomIDs = customTemplates.filter { $0.id != template.id }.map(\.id)
        let selectedWasDeleted = selection == template.id || draft?.id == template.id
        controller.deleteCustomMeetingTemplate(id: template.id)
        templateToDelete = nil
        guard selectedWasDeleted else { return }
        let next = MeetingTemplatesPageLogic.reconciledSelection(
            selectedID: selection ?? template.id,
            previousOrder: previousCustomIDs,
            newOrder: remainingCustomIDs,
            starterIDs: starters.map(\.id)
        ) ?? MeetingTemplates.autoID
        applySelection(next)
    }

    private func moveTemplate(id: String, direction: MeetingTemplatesPageLogic.MoveDirection) {
        guard !isDirty else { return }
        _ = controller.moveCustomMeetingTemplate(id: id, direction: direction)
    }

    private func reconcileSelection(previousCustomIDs: [String], currentCustomIDs: [String]) {
        guard !isDirty else { return }
        guard let currentID = draft?.id ?? (selection.flatMap { previousCustomIDs.contains($0) ? $0 : nil }),
              !currentCustomIDs.contains(currentID) else { return }
        let next = MeetingTemplatesPageLogic.reconciledSelection(
            selectedID: currentID,
            previousOrder: previousCustomIDs,
            newOrder: currentCustomIDs,
            starterIDs: starters.map(\.id)
        ) ?? MeetingTemplates.autoID
        applySelection(next)
    }

    /// A clean draft follows the stored template when another surface changes it. A dirty draft
    /// keeps its words and its conflict guard on Save.
    private func refreshCleanDraft(from templates: [CustomMeetingTemplate]) {
        guard !isDirty, let current = draft, let id = current.id,
              let stored = templates.first(where: { $0.id == id }),
              stored != storedTemplate else { return }
        draft = MeetingTemplatesPageLogic.Draft(template: stored)
        storedTemplate = stored
        draftDefault = nil
        removedBlockBackup = nil
    }

    private func handleKey(
        _ command: TranscriberListCommand,
        focus: TranscriberKeyRouting.Focus,
        root: [TranscriberActionSection]
    ) -> Bool {
        if TranscriberContextMenuCoordinator.isAnyOpen { return false }
        if panel.isOpen { return handlePanelKey(command, root: root) }
        // Escape first cancels the drag, changing nothing.
        if case .escape = command, blocksState.isDraggingBlock {
            blocksState.cancelDrag()
            return true
        }
        if pendingAction != nil {
            // The guard takes Escape and Return as Keep editing, and only the header's own keys
            // still reach the page.
            switch command {
            case .escape, .activate: return cancelOrLeave()
            case .shortcut(let shortcut) where TemplatesShortcuts.header.contains(shortcut): break
            default: return false
            }
        }
        if case .shortcut(let shortcut) = command, shortcut == TemplatesShortcuts.ask {
            controller.showMeetingChatWindow()
            return true
        }
        switch command {
        case .moveUp:
            guard focus == .none else { return false }
            if let next = TranscriberListSelection.moved(selection ?? draft?.id, in: orderedIDs, by: -1) {
                requestSelection(next)
            }
            return true
        case .moveDown:
            guard focus == .none else { return false }
            if let next = TranscriberListSelection.moved(selection ?? draft?.id, in: orderedIDs, by: 1) {
                requestSelection(next)
            }
            return true
        case .activate:
            guard focus == .none, primaryAction != nil else { return false }
            runPrimary()
            return true
        case .escape:
            return cancelOrLeave()
        case .itemMenu:
            guard focus == .none, hasOpenTemplate else { return false }
            return TranscriberMenuTriggerRegistry.shared.open(
                matching: { $0 == "template-name-menu" }, in: NSApp.keyWindow)
        case .shortcut(let shortcut):
            if shortcut == TemplatesShortcuts.save, draft != nil {
                // Composed text may be the only change there is.
                takeComposedText()
                if canCommit { persistDraft() }
                return true
            }
            if shortcut == TemplatesShortcuts.actions {
                // With words of the layout selected the key opens the link field, as in the notes.
                if let session = layoutHandle.session, !showsRawEditor, session.controller.holdsSelectedText {
                    session.run(.mark(.link))
                    return true
                }
                togglePanel()
                return true
            }
            guard focus == .none,
                  let action = TranscriberActionPanelLogic.action(for: shortcut, in: root) else { return false }
            action.perform()
            return true
        }
    }

    private func handlePanelKey(_ command: TranscriberListCommand, root: [TranscriberActionSection]) -> Bool {
        switch command {
        case .moveUp, .moveDown:
            panel.move(by: command == .moveUp ? -1 : 1, root: root)
            return true
        case .activate:
            let current = panel.selectedID(root: root)
            if let action = TranscriberActionPanelLogic.flattened(panel.visibleSections(root: root)).first(where: { $0.id == current }) {
                runPanelAction(action)
            }
            return true
        case .escape:
            panel.back()
            return true
        case .itemMenu:
            return false
        case .shortcut(let shortcut):
            if shortcut == TemplatesShortcuts.actions {
                panel.close()
                return true
            }
            guard let action = TranscriberActionPanelLogic.action(for: shortcut, in: panel.currentSections(root: root)) else {
                return false
            }
            runPanelAction(action)
            return true
        }
    }

    /// The bar's primary button and Return in the list run the same action.
    private func runPrimary() {
        switch primaryAction {
        case .save:
            persistDraft()
        case .edit:
            narrowShowsDetail = true
            editingName = true
            nameFocused = true
        case .duplicate:
            if let selection { requestDuplicate(selection) }
        case .goToError:
            goToError()
        case nil:
            break
        }
    }

    /// Jumps to the first problem the header counts: the name, then Instructions, then the first
    /// invalid layout line.
    private func goToError() {
        takeComposedText()
        guard let current = draft,
              let target = MeetingTemplatesPageLogic.errorTargets(for: current).first else { return }
        switch target {
        case .name: showNameError = true
        case .instructions: showContentError = true
        case .layout: break
        }
        // The instructions and the layout stand as editors in Text mode, so the jump lands there.
        if target != .name, blocksMode == .blocks, blocksUnavailableReason == nil {
            blocksMode = .text
        }
        focusError(target)
    }

    /// Puts the keyboard in the field at fault. In the layout it also puts the caret on the
    /// offending token.
    private func focusError(_ target: MeetingTemplatesPageLogic.ErrorTarget) {
        guard let current = draft else { return }
        switch target {
        case .name:
            DispatchQueue.main.async {
                editingName = true
                nameFocused = true
            }
            AccessibilityNotification.Announcement(MeetingTemplatesPageLogic.nameErrorMessage).post()
        case .instructions:
            DispatchQueue.main.async { promptFocused = true }
            AccessibilityNotification.Announcement(MeetingTemplatesPageLogic.contentErrorMessage).post()
        case .layout:
            let check = MeetingTemplatesPageLogic.validateSave(name: current.name, prompt: current.prompt,
                                                               skeleton: current.skeleton)
            guard let first = check.skeletonDiagnostics.first,
                  let info = MeetingTemplatesPageLogic.diagnosticLine(for: first, in: current.skeleton) else { return }
            if showsRawEditor {
                // Remembered first, so a placeholder chosen next goes where the jump put the caret.
                layoutEditorHandle.savedSelection = MeetingTemplatesPageLogic.utf16SelectionRange(for: first.range,
                                                                                                  in: current.skeleton)
                skeletonFocusRequest += 1
                restoreEditorSelection()
            } else {
                // A diagnostic that names no token, such as a layout over the size limit, still
                // moves the caret to the place it counts and scrolls there.
                let fallback = MeetingTemplatesPageLogic.utf16SelectionRange(for: first.range, in: current.skeleton)
                layoutHandle.session?.controller.selectFirstBrokenPlaceholder(fallback: fallback)
            }
            AccessibilityNotification.Announcement(TemplatesCopy.Page.lineNumber(info.line)).post()
        }
    }

    /// Whether the open draft's layout stands in the plain text editor.
    private var showsRawEditor: Bool {
        guard let draft else { return false }
        return showsRawLayout || !TemplateLayoutText.canEditAsDocument(draft.skeleton)
    }

    /// Other text for the layout from a button of the page, made from the text it holds once the
    /// composed text is in. In the document it is one undo step.
    private func writeLayout(_ replacement: (String) -> String) {
        takeComposedText()
        guard let current = draft else { return }
        let text = replacement(current.skeleton)
        // The remembered offset counts the former text, so a write of the layout anew drops it.
        layoutEditorHandle.savedSelection = nil
        if !showsRawEditor, let session = layoutHandle.session {
            session.replaceLayout(with: text)
        } else {
            // The write shifts the caret in the plain text editor, and a shift is not a move the
            // person made, so the caret stays forgotten until the person moves it.
            layoutEditorHandle.selectionSource = nil
            layoutEditorHandle.caretForgotten = true
            draft?.skeleton = text
        }
    }

    private func insertPlaceholder(_ placeholder: MeetingTemplatePlaceholder) {
        takeComposedText()
        if showsRawEditor {
            insertRawPlaceholder(placeholder.token)
        } else {
            layoutHandle.session?.insertPlaceholder(placeholder)
        }
    }

    /// Types a placeholder into the plain text editor where its caret was when the menu opened and
    /// gives the editor the keyboard, so Command-Z takes the token out again as a step of its
    /// own. With no remembered caret the token goes on its own line at the end. The draft is
    /// written from outside only when the editor cannot be reached, which its undo never sees.
    private func insertRawPlaceholder(_ token: String) {
        guard let current = draft else { return }
        let length = (current.skeleton as NSString).length
        var range = NSRange(location: length, length: 0)
        var typed = (MeetingTemplatesPageLogic.appendingPlaceholder(token, to: current.skeleton) as NSString)
            .substring(from: length)
        if let saved = layoutEditorHandle.savedSelection,
           MeetingTemplatesPageLogic.insertingPlaceholder(token, into: current.skeleton, at: saved) != nil {
            range = saved
            typed = token
        }
        layoutEditorHandle.savedSelection = NSRange(location: range.location + (typed as NSString).length, length: 0)
        if let editor = layoutEditorHandle.textView, editor.string == current.skeleton {
            layoutEditorHandle.selectionSource = editor
            editor.window?.makeFirstResponder(editor)
            editor.breakUndoCoalescing()
            editor.insertText(typed, replacementRange: range)
            editor.breakUndoCoalescing()
        } else {
            var updated = current
            updated.skeleton = (current.skeleton as NSString).replacingCharacters(in: range, with: typed)
            draft = updated
            restoreEditorSelection()
        }
    }

    /// Remembers the plain text editor's selection, for Insert placeholder. The text view keeps
    /// its selection after it gives up the keyboard and moves it with every edit, so it is read afresh once that text view has held the caret for this draft.
    /// A text view that never did, as one built anew by a resize, leaves what is remembered alone.
    private func captureEditorSelection() {
        guard let editor = layoutEditorHandle.textView,
              editor === layoutEditorHandle.selectionSource || editor.window?.firstResponder === editor else { return }
        // A write of the layout anew left its own caret behind; it counts again only once the
        // person moved the caret, which the selection notification handler notes.
        guard !layoutEditorHandle.caretForgotten else { return }
        layoutEditorHandle.selectionSource = editor
        layoutEditorHandle.savedSelection = editor.selectedRange()
    }

    /// Puts the remembered selection back and gives the layout editor the keyboard. With nothing
    /// remembered it does neither, or a new text view's own selection would count as the caret.
    private func restoreEditorSelection(showing text: String? = nil) {
        guard let current = draft, let range = layoutEditorHandle.savedSelection else { return }
        withLayoutEditor(showing: text ?? current.skeleton) { editor in
            let length = (editor.string as NSString).length
            let location = min(max(range.location, 0), length)
            layoutEditorHandle.selectionSource = editor
            editor.setSelectedRange(NSRange(location: location, length: min(range.length, length - location)))
        }
    }

    /// Gives the keyboard to the layout editor that shows `text`, then runs `body` on it. An
    /// editor that was just rebuilt takes a few turns until the handle can find it.
    private func withLayoutEditor(showing text: String, _ body: @escaping @MainActor (NSTextView) -> Void) {
        let document = draftDocumentID
        Task { @MainActor in
            for _ in 0..<10 {
                try? await Task.sleep(for: .milliseconds(20))
                // Another template may show the same text, and its caret is not ours to move. The
                // plain text editor counts only while it is the one shown for this draft, never a
                // kept copy a switch left behind.
                guard MeetingTemplatesPageLogic.mayReachShownTextEditor(capturedDocumentID: document,
                                                                       draftDocumentID: draftDocumentID,
                                                                       hasDraft: draft != nil,
                                                                       showsRawEditor: showsRawEditor)
                else { return }
                guard let editor = layoutEditorHandle.textView, !editor.isHiddenOrHasHiddenAncestor else { continue }
                // The text of an editor on screen follows its draft a turn later.
                guard editor.string == text else { continue }
                editor.window?.makeFirstResponder(editor)
                body(editor)
                return
            }
        }
    }

    // MARK: - 10. IMPORT AND EXPORT

    private func importTemplates() {
        takeComposedText()
        let panel = NSOpenPanel()
        panel.title = TemplatesCopy.importTemplatesTitle(AppIdentity.displayName)
        panel.message = TemplatesCopy.chooseJSONTemplateFile
        panel.prompt = TemplatesCopy.importAction
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canCreateDirectories = false
        presentFilePanel(panel) { url in
            isImporting = true
            let task = controller.importTemplates(from: url) { message in
                let mapped = MeetingTemplatesPageLogic.importBanner(for: message)
                banner = TemplatesBannerMessage(message: mapped.message, isError: mapped.isError)
                isImporting = false
            }
            if task == nil {
                isImporting = false
                banner = TemplatesBannerMessage(message: TemplatesCopy.Page.importAlreadyRunning, isError: true)
            }
        }
    }

    private func exportTemplates() {
        let panel = NSSavePanel()
        panel.title = TemplatesCopy.exportTemplatesTitle(AppIdentity.displayName)
        panel.prompt = TemplatesCopy.exportAction
        panel.nameFieldStringValue = "transcriber-templates.json"
        panel.allowedContentTypes = [.json]
        panel.canCreateDirectories = true
        presentFilePanel(panel) { url in
            controller.exportTemplates(to: url) { message in
                let mapped = MeetingTemplatesPageLogic.importBanner(for: message)
                banner = TemplatesBannerMessage(message: mapped.message, isError: mapped.isError)
            }
        }
    }

    private func presentFilePanel(_ panel: NSSavePanel, onPick: @escaping (URL) -> Void) {
        NSApp.activate()
        if let window = NSApp.keyWindow ?? NSApp.mainWindow {
            panel.beginSheetModal(for: window) { response in
                guard response == .OK, let url = panel.url else { return }
                onPick(url)
            }
        } else {
            panel.begin { response in
                guard response == .OK, let url = panel.url else { return }
                onPick(url)
            }
        }
    }
}

// MARK: - 10b. MARGIN SCROLL
/// Fits a scrolling list to the last row that stands whole above its fade and cue band. The
/// measured row ends include headings and one-line rows, so the cut does not assume they all
/// have the two-line height. Before the first measurement, the shared row height gives the estimate.
enum TemplatesMarginScrollLogic {
    static func fittedHeight(contentHeight: CGFloat, rowEnds: [CGFloat], availableHeight: CGFloat,
                             rowHeight: CGFloat, cueHeight: CGFloat) -> CGFloat {
        let roundingSlack: CGFloat = 0.5
        guard availableHeight > 0 else { return 0 }
        guard contentHeight > availableHeight + roundingSlack else { return availableHeight }
        let reserved = cueHeight * 2
        let viewport = max(availableHeight - reserved, 0)
        let last: CGFloat?
        if rowEnds.isEmpty {
            guard rowHeight > 0 else { return availableHeight }
            let rows = (viewport / rowHeight).rounded(.down)
            last = rows > 0 ? rows * rowHeight : nil
        } else {
            last = rowEnds.filter { $0 > 0 && $0 <= viewport + roundingSlack }.max()
        }
        guard let last else { return availableHeight }
        return min(last + reserved, availableHeight)
    }
}

private let templatesListContentSpace = "templatesListContent"

private struct TemplatesListRowFramesKey: EnvironmentKey {
    static let defaultValue: Binding<[UUID: CGRect]> = .constant([:])
}

extension EnvironmentValues {
    fileprivate var templatesListRowFrames: Binding<[UUID: CGRect]> {
        get { self[TemplatesListRowFramesKey.self] }
        set { self[TemplatesListRowFramesKey.self] = newValue }
    }
}

/// Keeps the shared whole-row behaviour and reports the row's place in the unscrolled content.
private struct TemplatesWholeRow: ViewModifier {
    var room: CGFloat = 0
    @Environment(\.templatesListRowFrames) private var frames
    @State private var rowID = UUID()

    func body(content: Content) -> some View {
        content
            .modifier(SidebarWholeRow(room: room))
            .onGeometryChange(for: CGRect.self) { proxy in
                var frame = proxy.frame(in: .named(templatesListContentSpace))
                frame.size.height += room
                return frame
            } action: { frame in
                frames.wrappedValue[rowID] = frame
            }
            .onDisappear { frames.wrappedValue.removeValue(forKey: rowID) }
    }
}

/// A scroll view whose bar stands in the margin beside its content, so the content keeps one
/// right edge with the rows above it, whether or not it scrolls.
private struct TemplatesMarginScroll<Content: View>: View {
    let margin: CGFloat
    /// A list of rows rests on whole rows under a fade, with "More below" in its own band.
    var isList = false
    /// The invitation scrolls as one block instead of ending at a template row.
    var snapsToWholeRows = true
    @ViewBuilder let content: () -> Content
    @State private var contentHeight: CGFloat = 0
    @State private var rowFrames: [UUID: CGRect] = [:]

    var body: some View {
        GeometryReader { proxy in
            let room = TranscriberInlineTableLayout.scrollerRoom(scrollerStyle: NSScroller.preferredScrollerStyle)
            let width = MeetingTemplatesPageLogic.scrollContentWidth(proxy.size.width, margin: margin,
                                                                     scrollerRoom: room)
            let rowHeight = rem(MeetingTemplatesPageLogic.rowHeight(hasSubtitle: true))
            let cueHeight = TranscriberTheme.spacing24
            let height = isList && snapsToWholeRows
                ? TemplatesMarginScrollLogic.fittedHeight(
                    contentHeight: contentHeight,
                    rowEnds: rowFrames.values.map(\.maxY),
                    availableHeight: proxy.size.height,
                    rowHeight: rowHeight,
                    cueHeight: cueHeight)
                : proxy.size.height
            // The scroll view reaches a ring's width further left and pads its content back, so
            // the focus ring of a field on the content's edge is not cut.
            Group {
                if isList {
                    SidebarFadingScroll(surface: TranscriberTheme.backgroundBase,
                                        cue: .words(leadingInset: TemplatesViewMetrics.moreBelowInset),
                                        keepsSystemScroller: true,
                                        cuesAbove: snapsToWholeRows,
                                        fadesOnlyCutRows: snapsToWholeRows) {
                        listed(width: width)
                    }
                } else {
                    ScrollView {
                        placed(width: width)
                    }
                }
            }
            .frame(width: proxy.size.width + margin + TemplatesViewMetrics.ringRoom, height: height)
            .offset(x: -TemplatesViewMetrics.ringRoom)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }

    private func listed(width: CGFloat) -> some View {
        placed(width: width)
            .coordinateSpace(.named(templatesListContentSpace))
            .environment(\.templatesListRowFrames, $rowFrames)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { contentHeight = $0 }
    }

    private func placed(width: CGFloat) -> some View {
        content()
            .frame(width: width, alignment: .leading)
            .padding(.leading, TemplatesViewMetrics.ringRoom)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// The notice of an open starter. A starter reports no state, so no hue inks it: the raised fill
/// in a strong edge, with a warning triangle that says the template cannot be edited.
private struct TemplatesStarterNotice: View {
    let title: String
    let message: String

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: TranscriberTheme.cornerPanel)
        HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing8) {
            TranscriberIcon(.warning, size: TranscriberTheme.glyphSmall, weight: .state)
                .foregroundStyle(TranscriberTheme.textSecondary)
                .alignmentGuide(.firstTextBaseline) { $0[.bottom] - TranscriberTheme.spacing3 }
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                Text(title)
                    .font(TranscriberTheme.captionSemibold())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(message)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(TranscriberTheme.spacing12)
        .background(TranscriberTheme.backgroundRaised, in: shape)
        .overlay {
            shape.strokeBorder(TranscriberTheme.borderStrong, lineWidth: TranscriberTheme.hairline)
                .allowsHitTesting(false)
        }
    }
}

private extension View {
    /// The focus ring of a list row, inside its plate. The plate starts on the scroll view's left
    /// edge, which would cut the system's outer ring.
    func templatesRowFocusRing(isFocused: Bool) -> some View {
        focusEffectDisabled()
            .transcriberFocusRing(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSelection),
                                  isFocused: isFocused, placement: .inside)
    }
}

/// Back on the leading side and the two ways to add a template on the trailing side, on one line
/// where both fit and on two where they do not. It reports one height for the shape it draws, so
/// the document under it starts right below what stands there.
private struct TemplatesNarrowHeaderLayout: Layout {
    let rowHeight: CGFloat
    let spacing: CGFloat

    private func wraps(_ sizes: [CGSize], width: CGFloat) -> Bool {
        sizes.reduce(spacing) { $0 + $1.width } > width
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        guard sizes.count == 2 else { return .zero }
        let natural = sizes[0].width + spacing + sizes[1].width
        let offered = proposal.width.flatMap { $0.isFinite ? $0 : nil } ?? natural
        let width = max(offered, sizes.map(\.width).max() ?? 0)
        let height = wraps(sizes, width: width) ? rowHeight + spacing + sizes[1].height : rowHeight
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        guard sizes.count == 2 else { return }
        let firstLine = bounds.minY + rowHeight / 2
        subviews[0].place(at: CGPoint(x: bounds.minX, y: firstLine), anchor: .leading, proposal: .unspecified)
        let groupLine = wraps(sizes, width: bounds.width)
            ? bounds.minY + rowHeight + spacing + sizes[1].height / 2
            : firstLine
        subviews[1].place(at: CGPoint(x: bounds.maxX, y: groupLine), anchor: .trailing, proposal: .unspecified)
    }
}

// MARK: - 10c. LAYOUT DOCUMENT
/// An editor of the layout that stays while the other one shows. It takes no room and no events.
private struct TemplatesKeptEditor: ViewModifier {
    let isShown: Bool

    func body(content: Content) -> some View {
        content
            .frame(height: isShown ? nil : 0, alignment: .top)
            .opacity(isShown ? 1 : 0)
            .allowsHitTesting(isShown)
            .accessibilityHidden(!isShown)
    }
}

/// The output layout as the document it makes, in the notes block editor. The box keeps the room
/// for the plus and the grip left of a line, and is as high as the text.
struct TemplateLayoutBox: View {
    let text: String
    /// Names the template, so each one gets an editor and an undo history of its own.
    let documentID: String
    var isReadOnly = false
    var isInvalid = false
    /// The source line the error notice names, whose number takes the error ink.
    var errorLine: Int? = nil
    var handle: NotesEditorHandle? = nil
    var renderState: NotesEditorRenderState? = nil
    let menuArea: CGRect
    var onChange: (String) -> Void = { _ in }

    @State private var width: CGFloat = 0
    /// Reaches the editor of a box whose owner passed no handle, for its line numbers.
    @State private var ownHandle = NotesEditorHandle()
    /// The editor on screen, which the line numbers follow.
    @State private var session: NotesBlockEditorSession?

    var body: some View {
        let editorHandle = handle ?? ownHandle
        let numberInset = TranscriberTheme.spacing4
        let numberWidth = TranscriberLineNumberedEditor.numberWidth(
            lineCount: TranscriberLineNumberedEditorLogic.lineCount(in: text))
        // The numbers stand left of the room for the plus and the grip.
        let leading = numberInset + numberWidth + rem(NotesEditorMetrics.handleOffset)
        // The editor keeps a top gap that is taken back outside it. Its formatting bar may rise
        // that far above the text, so it stands over a selection from the second line on and below
        // one on the first line only.
        let barRoom = NotesEditorMetrics.documentTopGap
        let trailing = TranscriberTheme.spacing12
        let shape = RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
        VStack(alignment: .leading, spacing: 0) {
            if width > 0 {
                NotesBlockEditor(
                    markdown: text,
                    columnWidth: max(width - leading - trailing, 0),
                    hidesChapterLines: false,
                    handle: editorHandle,
                    topGap: barRoom,
                    leadingRoom: NotesEditorMetrics.handleOffset,
                    renderState: renderState,
                    layout: NotesLayoutDocument(isReadOnly: isReadOnly,
                                                emptyHint: MeetingTemplatesPageLogic.emptyLayoutHint,
                                                menuArea: menuArea),
                    onMarkdownChange: onChange
                )
                // The editor hands its session over as it appears, which this reads a turn later.
                .onAppear { DispatchQueue.main.async { session = editorHandle.session } }
                .id(documentID)
                .overlay(alignment: .topLeading) {
                    if let session {
                        TemplateLayoutLineNumbers(session: session, errorLine: errorLine,
                                                  width: numberWidth)
                            .offset(x: -(numberWidth + rem(NotesEditorMetrics.handleOffset)))
                    }
                }
                .padding(.top, -rem(barRoom))
                .padding(.leading, leading)
                .padding(.trailing, trailing)
            }
        }
        // The text takes its width from the box, so it may not widen the box in return: insets at a
        // zoom step add up to a hair more than the width, and the two would answer each other forever.
        .frame(minWidth: 0, maxWidth: .infinity, minHeight: TemplatesViewMetrics.layoutShortest, alignment: .topLeading)
        .padding(.vertical, TranscriberTheme.spacing12)
        // Drawn behind, not clipped, so a menu or the formatting bar can reach past the edge.
        .background {
            shape.fill(TranscriberTheme.backgroundDeep)
                .overlay {
                    if isInvalid, let handle {
                        NotesTemplateBrokenLineBand(handle: handle, text: text)
                    }
                }
                .overlay {
                    if let edge = TranscriberFieldStyle.edge(chrome: .boxed, isFocused: false, isInvalid: isInvalid) {
                        shape.strokeBorder(edge.color, lineWidth: edge.width)
                    }
                }
                .overlay {
                    if let session, !isReadOnly {
                        TemplateLayoutFocusRing(session: session, shape: shape)
                    }
                }
        }
        .onGeometryChange(for: CGFloat.self, of: { $0.size.width }) { width = $0 }
    }
}

/// The ring of a layout box whose editor holds the keyboard, drawn around the whole well as the
/// plain text editor draws its own.
private struct TemplateLayoutFocusRing: View {
    @ObservedObject var session: NotesBlockEditorSession
    let shape: RoundedRectangle

    var body: some View {
        // Only the real keyboard rings it, so a forced focus on another control of the page does not.
        if session.holdsKeyboard {
            Color.clear
                .transcriberFocusRing(shape, isFocused: true)
                .allowsHitTesting(false)
        }
    }
}

/// Places the numbers of blank lines between the numbers of written lines. A written line keeps
/// the middle of its own frame, so its number stands beside its own words. A blank line takes a
/// number only where a full line pitch fits between it and the number above and between it and
/// the number below. The trailing empty line has no written text to stand beside.
enum TemplateLayoutLineNumberLogic {
    struct Row: Identifiable, Equatable {
        let id: Int
        let middle: CGFloat
    }

    static func rows(found: [Row], written: [String], linePitch: CGFloat,
                     trailingEmptyLine: Bool) -> [Row] {
        var numbered: [Row] = []
        for row in found {
            let isTrailingEmpty = trailingEmptyLine && row.id == found.last?.id
                && written.indices.contains(row.id - 1)
                && written[row.id - 1].allSatisfy(\.isWhitespace)
            if isTrailingEmpty { continue }
            if let last = numbered.last, row.id > last.id + 1, linePitch > 0 {
                for line in (last.id + 1)..<row.id
                where line <= written.count && written[line - 1].allSatisfy(\.isWhitespace) {
                    let middle = last.middle + linePitch * CGFloat(line - last.id)
                    guard middle + linePitch <= row.middle else { break }
                    numbered.append(Row(id: line, middle: middle))
                }
            }
            numbered.append(row)
        }
        return numbered
    }
}

/// The source line numbers of a layout drawn as a document, each beside the first row of its line,
/// as the plain text editor numbers the same lines.
struct TemplateLayoutLineNumbers: View {
    @ObservedObject var session: NotesBlockEditorSession
    let errorLine: Int?
    let width: CGFloat

    var rows: [TemplateLayoutLineNumberLogic.Row] {
        let controller = session.controller
        let document = controller.document
        let sources = document.blocks.map { $0.serializedSource(lineEnding: document.lineEnding) }
        let starts = TranscriberLineNumberedEditorLogic.startLines(prefix: document.prefix, parts: sources,
                                                                   gaps: document.gaps)
        let shown = controller.textView.string as NSString
        // The block frames stand in the space of the scroll view, shifted up by what it scrolled
        // past. A frame read from the text stands in the text itself, so it takes the same shift
        // here, and both stand where the words stand on screen. The room above the first line
        // already stands inside that shift as the inset of the scroll view.
        let scrolledPast = controller.textView.scrolledPast
        var found: [TemplateLayoutLineNumberLogic.Row] = []
        for (index, block) in document.blocks.enumerated() {
            let first: CGFloat?
            if controller.drawnBlockIDs.contains(block.id) {
                first = controller.firstLineMiddle(block.id)
            } else if let range = controller.displayRange(for: block.id), range.length > 0,
                      let frame = controller.frame(of: NSRange(location: range.location, length: 1)) {
                first = frame.midY - scrolledPast
            } else {
                first = controller.firstLineMiddle(block.id)
            }
            guard let first else { continue }
            found.append(TemplateLayoutLineNumberLogic.Row(id: starts[index], middle: first))
            // A block of several lines is numbered line by line while it shows each of them. A drawn
            // one, such as a table, has the number of its first line.
            guard !controller.drawnBlockIDs.contains(block.id),
                  let range = controller.displayRange(for: block.id), NSMaxRange(range) <= shown.length
            else { continue }
            let lines = shown.substring(with: range).trimmingCharacters(in: .newlines)
                .split(omittingEmptySubsequences: false, whereSeparator: \.isNewline)
            let written = sources[index].trimmingCharacters(in: .newlines)
                .split(omittingEmptySubsequences: false, whereSeparator: \.isNewline)
            guard lines.count > 1, lines.count == written.count else { continue }
            var location = range.location
            for (offset, line) in lines.enumerated() {
                if offset > 0, !line.isEmpty,
                   let frame = controller.frame(of: NSRange(location: location, length: 1)) {
                    found.append(TemplateLayoutLineNumberLogic.Row(id: starts[index] + offset,
                                                                   middle: frame.midY - scrolledPast))
                }
                location += line.utf16.count + 1
            }
        }
        let writtenText = document.serialized()
        let written = writtenText.components(separatedBy: "\n")
        return TemplateLayoutLineNumberLogic.rows(
            found: found,
            written: written,
            linePitch: TranscriberLineNumberedEditor.linePitch,
            trailingEmptyLine: written.last?.allSatisfy(\.isWhitespace) ?? false)
    }

    var body: some View {
        // The frames are published after each layout, so a change of them draws the numbers again.
        let height = session.blockFrames.isEmpty ? 0 : TranscriberLineNumberedEditor.linePitch
        ZStack(alignment: .topLeading) {
            if height > 0 {
                ForEach(rows) { row in
                    TranscriberLineNumber(line: row.id, width: width, isError: row.id == errorLine)
                        .frame(height: height)
                        .offset(y: row.middle - height / 2)
                }
            }
        }
        .frame(width: width, alignment: .topLeading)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: - 11. LAYOUT EDITOR ACCESS
/// Reaches the native text view of the plain text layout editor from outside the editor, which hands
/// out no reference. Only an edit made through the text view joins its undo.
@MainActor
private final class TemplatesLayoutEditorHandle {
    /// A view behind the editor, which marks the area its text view lies in.
    weak var anchor: NSView?
    /// True after a button wrote the layout anew, until the person moves the caret in the
    /// editor. The caret the write left behind is not read back as a move the person made.
    var caretForgotten = false
    /// The selection the editor last held for the open draft, nil while it never had the caret.
    /// Kept here and not in view state, because the text view can report it during a view update.
    var savedSelection: NSRange? {
        didSet { if savedSelection == nil { selectionSource = nil } }
    }
    /// The text view that holds the remembered selection. Another one starts with a selection
    /// nobody made, so it counts only once it has the keyboard or was given the remembered one.
    weak var selectionSource: NSTextView?

    /// The document editor of the same layout stands in the same place while both are kept, so
    /// only the plain text editor's own kind of text view counts.
    var textView: NSTextView? { Self.textView(inAreaOf: anchor) { $0 is TranscriberOutsideTextReporting } }

    /// The editable text view whose host frame stands in the area an anchor marks, so a field's
    /// own editor is found through the area rather than held onto directly.
    static func textView(inAreaOf anchor: NSView?, where fits: (NSTextView) -> Bool = { _ in true }) -> NSTextView? {
        guard let anchor, let content = anchor.window?.contentView else { return nil }
        let area = anchor.convert(anchor.bounds, to: nil)
        func find(_ view: NSView) -> NSTextView? {
            if let text = view as? NSTextView, text.isEditable, !text.isFieldEditor, fits(text) {
                // The plain text editor has no scroll view of its own, so the one around it is the page's.
                let host: NSView = text is TranscriberOutsideTextReporting ? text : text.enclosingScrollView ?? text
                let frame = host.convert(host.bounds, to: nil)
                if area.contains(NSPoint(x: frame.midX, y: frame.midY)) { return text }
            }
            for child in view.subviews {
                if let found = find(child) { return found }
            }
            return nil
        }
        return find(content)
    }
}

private struct TemplatesLayoutEditorAnchor: NSViewRepresentable {
    let handle: TemplatesLayoutEditorHandle

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        handle.anchor = view
        return view
    }

    func updateNSView(_ view: NSView, context: Context) {
        handle.anchor = view
    }
}

/// Finds the instructions editor's text view through the area its anchor marks, so a composition
/// in the instructions is read into the draft from the editor itself.
@MainActor
private final class TemplatesPromptEditorHandle {
    weak var anchor: NSView?

    var textView: NSTextView? { TemplatesLayoutEditorHandle.textView(inAreaOf: anchor) }
}

private struct TemplatesPromptEditorAnchor: NSViewRepresentable {
    let handle: TemplatesPromptEditorHandle

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        handle.anchor = view
        return view
    }

    func updateNSView(_ view: NSView, context: Context) {
        handle.anchor = view
    }
}

// MARK: - 12. SCREENSHOT RENDER STATE
/// The state the screenshot reference opens the Templates page in, such as a selected template,
/// an edited draft or a chosen sample meeting. The app never sets one.
struct TemplatesPageRenderState: Equatable {
    enum Field: Equatable { case title, instructions, layout }

    var selection: String?
    var draft: MeetingTemplatesPageLogic.Draft?
    var previewFixtureID: String?
    var showInstructionTail = false
    /// The layout as its stored text instead of the document.
    var showsRawLayout = false
    /// What the document editor of the layout shows, such as a hovered line or an open menu.
    var editor: NotesEditorRenderState? = nil
    /// The field that holds the caret when the page opens.
    var focus: Field? = nil
    /// A row the operator asked to open over a dirty draft, so the leave guard shows.
    var pendingSelection: String? = nil
    /// Rows drawn as if the pointer or the keyboard were on them, by template id.
    var rowStates: [String: TranscriberPictureState] = [:]
    /// The row a dragged one would land in front of.
    var dropTarget: String? = nil
    var notice: MeetingTemplatesPageLogic.ImportBanner? = nil
    var isImporting = false
    var saveError: String? = nil
    var showsNameError = false
    var opensActions = false
    var opensIconPicker = false
    /// Keeps the one-column page on its list, where an open template would replace it.
    var staysOnList = false
    /// The face of the draft the blocks workspace shows.
    var blocksMode: TemplateBlocksMode? = nil
    /// Where the live example takes its lines from.
    var exampleChoice: TemplateBlockExampleChoice? = nil
    /// The meeting the example draws in place of a picked one, with its invented notes.
    var exampleOverride: TemplateBlockExampleMeeting? = nil
    /// The card the caret chose, by its place among the blocks.
    var chosenBlockIndex: Int? = nil
    /// The block the pointer stands on in a picture, whose plate and actions show.
    var hoveredBlockIndex: Int? = nil
    /// Where the insert menu between blocks stands open in a picture.
    var openInsertIndex: Int? = nil
    /// The insert menu row a picture holds selected, by its action id, or nil for the first.
    var insertMenuSelectedID: String? = nil
    /// A card being dragged, drawn as if the grip held it.
    var dragCardIndex: Int? = nil
    /// True in a picture where the offered draft asks before it is discarded.
    var confirmsKeptDraftDiscard = false
    /// The list row the pointer stands on in a picture, by template id.
    var hoveredLibraryRowID: String? = nil
    /// True in a picture where the head of the note stands hovered.
    var hoveredTopChips = false
    /// True in a picture where a removed block offers its Undo.
    var showsBlockRemovedUndo = false
    var dragInsertionIndex: Int? = nil
    /// Where the dragged ghost starts, in workspace points, and how far the pointer carried it.
    var dragOrigin: CGPoint? = nil
    var dragTranslation: CGSize = .zero
    /// True while a folded page shows the example in the editor place.
    var showsFoldedExample = false
    /// The width in unzoomed points a held block edge stands at, or nil while it stands free.
    var previewBlocksWidth: CGFloat? = nil
    /// The width in unzoomed points a held example edge stands at, or nil while it stands free.
    var previewExampleWidth: CGFloat? = nil
    /// The width in unzoomed points a held library edge stands at, or nil while it stands free.
    var previewLibraryWidth: CGFloat? = nil
    /// The unsaved draft the list offers in a picture.
    var keptDraft: TemplatesDraftKeeper.KeptDraft? = nil
    /// The height from the top of a held edge where the pointer stands in a picture, in
    /// unzoomed points, or nil while no edge stands held in the picture.
    var previewHeldY: CGFloat? = nil
}

private struct TemplatesPageRenderStateKey: EnvironmentKey {
    static let defaultValue: TemplatesPageRenderState? = nil
}

extension EnvironmentValues {
    var templatesPageRenderState: TemplatesPageRenderState? {
        get { self[TemplatesPageRenderStateKey.self] }
        set { self[TemplatesPageRenderStateKey.self] = newValue }
    }
}

// MARK: - XCODE PREVIEW
#if DEBUG
#Preview("Templates", traits: .fixedLayout(width: 1225, height: 800)) {
    let library = SampleLibrary.preview { library in
        SampleLibrary.installCustomTemplates(in: library.controller)
    }
    return TemplatesPage(appState: library.controller.appState, controller: library.controller)
        .environment(\.templatesPageRenderState, TemplatesPageRenderState(selection: SampleLibrary.structuredTemplateID))
}
#endif

// MARK: - 13. TEMPLATES VIEW METRICS
/// Local lengths and text sizes for the templates list, editor and sample result. The theme applies the
/// window zoom when it builds a font or reads a length.
private enum TemplatesViewMetrics {
    static let templateCodeSize: CGFloat = TranscriberStep.text12
    /// The size the bar sets its draft name, status and error count in.
    static let barCaptionSize: CGFloat = TranscriberStep.text12
    /// The icon grid's popover, in unzoomed points as the panel host reads it.
    static let iconPanelWidth: CGFloat = 280
    static let iconCellSide: CGFloat = 36
    /// The least height under the starters that holds the invitation with 48 above it.
    static var invitationRoom: CGFloat { rem(220) }
    /// The least height of the plain text layout, with a layout and without one.
    static let rawLayoutMinHeight: CGFloat = 170
    static let rawEmptyLayoutMinHeight: CGFloat = 60
    /// The room the system text view keeps inside its own edge, which does not follow the zoom.
    static let textEditorLinePadding: CGFloat = 5
    /// What the outside focus ring takes around a field.
    static var ringRoom: CGFloat { TranscriberTheme.focusRingGap + TranscriberTheme.focusRingWidth }
    /// Puts "More below" on the text line of the headings and plates of the list, past the room
    /// its scroll view takes for the ring.
    static var moreBelowInset: CGFloat { ringRoom + TranscriberTheme.spacing10 }

    /// The first row of the list and of the detail, so New and the kind of the open template stand
    /// on one line.
    static var firstRowHeight: CGFloat { rem(TranscriberControlSize.regular.height) }
    /// Where the title's text starts inside its field. The lines under it start there too.
    static var titleTextInset: CGFloat { TranscriberTheme.spacing8 + TranscriberTheme.focusRingGap }
    static var defaultSwitchTextSpacing: CGFloat { rem(2) }
    /// The icon button and the title share one height, so the name sits centred on the icon.
    static var titleIconSize: CGFloat { rem(36) }
    static var titleFieldHeight: CGFloat { rem(44) }
    /// Above and below the title's text, so its first line sits on the icon's centre.
    static var titleVerticalPadding: CGFloat { rem(7) }
    static var titleIconTopInset: CGFloat { (titleFieldHeight - titleIconSize) / 2 }
    static var instructionsLineSpacing: CGFloat { rem(TranscriberStep.space4) }
    /// The least height of the layout document, which holds the two lines of the empty hint.
    static var layoutShortest: CGFloat { rem(56) }
    /// The height the New template row takes at the head of the list, in unzoomed points.
    static let libraryHeaderHeight: CGFloat = 56
    /// The height one row of the list takes, in unzoomed points.
    static let libraryRowHeight: CGFloat = 52
}

// MARK: - 14. KEPT DRAFT
/// An unsaved Templates draft in memory and beside the library. Changes write on one background
/// queue after a short pause, with a two second bound while typing continues. A way out hands the
/// newest write to the queue without waiting, and app termination waits for it. Restoration
/// leaves the file in place, so a crash while the restored draft is open still leaves it on disk.
/// Save, Cancel, Discard and a clean edit clear it. No navigation asks a question that could hold
/// up a recording or a call notice.
@MainActor @Observable
final class TemplatesDraftKeeper {
    static let shared = TemplatesDraftKeeper()
    static let writeDebounce: TimeInterval = 0.15
    static let maximumWriteDelay: TimeInterval = 2

    /// The draft and the stored template it began from.
    struct KeptDraft: Equatable, Codable, Sendable {
        var selection: String?
        var id: String?
        var name: String
        var prompt: String
        var icon: String
        var skeleton: String
        var draftDefault: Bool?
        var showsRawLayout: Bool
        var narrowShowsDetail: Bool
        var stored: CustomMeetingTemplate? = nil

        var draft: MeetingTemplatesPageLogic.Draft {
            MeetingTemplatesPageLogic.Draft(id: id, name: name, prompt: prompt,
                                            icon: icon, skeleton: skeleton)
        }
    }

    /// File access is injectable so a test can fail one write without touching a real library.
    struct Operations: @unchecked Sendable {
        let read: (URL) throws -> Data
        let write: (Data, URL) throws -> Void
        let remove: (URL) throws -> Void
        let move: (URL, URL) throws -> Void
        let exists: (URL) -> Bool
        let setPermissions: (URL) throws -> Void

        init(
            read: @escaping (URL) throws -> Data = { try Data(contentsOf: $0) },
            write: @escaping (Data, URL) throws -> Void = { data, url in
                try data.write(to: url, options: .atomic)
            },
            remove: @escaping (URL) throws -> Void = { try FileManager.default.removeItem(at: $0) },
            move: @escaping (URL, URL) throws -> Void = {
                try FileManager.default.moveItem(at: $0, to: $1)
            },
            exists: @escaping (URL) -> Bool = { FileManager.default.fileExists(atPath: $0.path) },
            setPermissions: @escaping (URL) throws -> Void = {
                try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: $0.path)
            }
        ) {
            self.read = read
            self.write = write
            self.remove = remove
            self.move = move
            self.exists = exists
            self.setPermissions = setPermissions
        }
    }

    /// What one write or removal did. A damaged file that moved aside is reported beside the
    /// result, because the work goes on at the freed name and can still succeed or fail.
    struct FileOutcome {
        var moved: ReadFailure?
        var error: Error?
    }

    /// An unreadable file and the dated copy that holds its bytes, when the move succeeded.
    struct ReadFailure: Error {
        let file: URL
        let movedTo: URL?
        let readError: Error
        let moveError: Error?
    }

    @ObservationIgnored private let store: Store
    @ObservationIgnored private var revision = 0
    /// The newest draft in memory, which remains here when a write fails.
    private(set) var kept: KeptDraft?
    /// The quiet page notice for a failed read, move, write or removal. The next success clears it.
    private(set) var notice: String?
    /// The dated copies of damaged files. Only the person closes their notice, since it is the one
    /// place that names where that text went.
    private(set) var movedFiles: [URL] = []

    var movedNotice: String? {
        guard let last = movedFiles.last else { return nil }
        guard movedFiles.count > 1 else {
            return TemplatesCopy.DraftKeeper.movedOne(last.path)
        }
        let earlier = movedFiles.dropLast().map(\.path).joined(separator: ", ")
        return TemplatesCopy.DraftKeeper.movedMany(earlier: earlier, last: last.path)
    }

    func dismissMovedNotice() {
        movedFiles = []
    }

    init(
        debounce: TimeInterval = TemplatesDraftKeeper.writeDebounce,
        maximumDelay: TimeInterval = TemplatesDraftKeeper.maximumWriteDelay,
        operations: Operations = Operations(),
        quarantine: ((URL) -> URL)? = nil,
        terminationCenter: NotificationCenter = .default
    ) {
        store = Store(
            operations: operations,
            quarantine: quarantine ?? { datedKeptDraftFile(for: $0) },
            debounce: debounce,
            maximumDelay: maximumDelay
        )
        // A page that closed just before the app quits no longer hears the quit, and its last write
        // may still run. No queue is named, so the wait happens inside the notification.
        terminationCenter.addObserver(
            forName: NSApplication.willTerminateNotification, object: nil, queue: nil
        ) { [weak store] _ in store?.waitForFileWork() }
    }

    /// Keeps the newest draft and schedules its write behind every older write.
    func keep(_ draft: KeptDraft, beside databaseURL: URL) {
        kept = draft
        revision += 1
        let current = revision
        store.schedule(draft, beside: databaseURL, revision: current) { [weak self] revision, outcome in
            Task { @MainActor in
                self?.finishWrite(revision: revision, outcome: outcome)
            }
        }
    }

    /// Writes the newest draft now and waits until every older file operation has finished.
    @discardableResult
    func flush(beside databaseURL: URL) -> Bool {
        guard let kept else { return true }
        revision += 1
        let current = revision
        let outcome = store.flush(kept, beside: databaseURL)
        finishWrite(revision: current, outcome: outcome)
        return outcome.error == nil
    }

    /// Writes the newest draft now without waiting, so a way out never blocks its thread. The
    /// outcome reaches the page notices when the queue finishes the write.
    func flushWithoutWaiting(beside databaseURL: URL) {
        guard let kept else { return }
        revision += 1
        let current = revision
        store.flush(kept, beside: databaseURL) { [weak self] outcome in
            Task { @MainActor in
                self?.finishWrite(revision: current, outcome: outcome)
            }
        }
    }

    /// Clears memory and the file after Save, Cancel, Discard or a return to the stored text.
    func clear(beside databaseURL: URL) {
        kept = nil
        revision += 1
        let current = revision
        let outcome = store.clear(beside: databaseURL)
        finishWrite(revision: current, outcome: outcome, clearing: true)
    }

    /// Clears memory now and the file on the queue without waiting. A later keep queues behind
    /// this clear on the same queue, so the earlier clear never removes the newer draft.
    func clearWithoutWaiting(beside databaseURL: URL) {
        kept = nil
        revision += 1
        let current = revision
        store.clear(beside: databaseURL) { [weak self] outcome in
            Task { @MainActor in
                self?.finishWrite(revision: current, outcome: outcome, clearing: true)
            }
        }
    }

    /// Reads the kept draft without consuming it. An unreadable file moves aside before any new
    /// write can take its name, and a failed move leaves the original bytes untouched.
    func restore(beside databaseURL: URL) -> KeptDraft? {
        if let kept {
            do {
                _ = try store.read(beside: databaseURL)
            } catch {
                noteFailedRead(error)
            }
            return kept
        }
        do {
            let found = try store.read(beside: databaseURL)
            kept = found
            return found
        } catch {
            noteFailedRead(error)
            return nil
        }
    }

    private func noteFailedRead(_ error: Error) {
        if let failure = error as? ReadFailure, failure.movedTo != nil {
            noteMoved(failure)
        } else {
            log(error)
            notice = message(for: error, clearing: true)
        }
    }

    private func noteMoved(_ failure: ReadFailure) {
        guard let movedTo = failure.movedTo else { return }
        log(failure)
        movedFiles.append(movedTo)
    }

    private func finishWrite(revision: Int, outcome: FileOutcome, clearing: Bool = false) {
        // A newer change makes the result stale, but never the place of a moved file.
        if let moved = outcome.moved { noteMoved(moved) }
        guard revision == self.revision else { return }
        if let error = outcome.error {
            log(error)
            notice = message(for: error, clearing: clearing)
        } else {
            notice = nil
        }
    }

    private func message(for error: Error, clearing: Bool) -> String {
        if let failure = error as? ReadFailure {
            let blocked = TemplatesCopy.DraftKeeper.blocked(failure.file.path)
            return clearing ? blocked : blocked
                + TemplatesCopy.DraftKeeper.blockedCurrentSuffix
        }
        return clearing
            ? TemplatesCopy.DraftKeeper.removalFailed
            : TemplatesCopy.DraftKeeper.writeFailed
    }

    private func log(_ error: Error) {
        fputs("[transcriber-native] kept template draft file failed: \(ContentPrivacy.shared.logDescription(error))\n", stderr)
    }

    /// One serial queue owns the pending draft, both timers and every file operation.
    private final class Store: @unchecked Sendable {
        typealias Completion = (Int, FileOutcome) -> Void

        struct Pending {
            let draft: KeptDraft
            let databaseURL: URL
            let revision: Int
            let completion: Completion
        }

        /// A box that carries the outcome of one flush back across the queue boundary.
        private final class OutcomeBox: @unchecked Sendable {
            var outcome = FileOutcome()
        }

        /// A box that carries the outcome of one read back across the queue boundary.
        private final class ReadOutcomeBox: @unchecked Sendable {
            var result: Result<KeptDraft?, Error> = .success(nil)
        }

        private let queue = DispatchQueue(label: "com.skilled.transcriber.templates-draft-keeper")
        private let operations: Operations
        private let quarantine: (URL) -> URL
        private let debounce: TimeInterval
        private let maximumDelay: TimeInterval
        private var pending: Pending?
        private var debounceItem: DispatchWorkItem?
        private var maximumItem: DispatchWorkItem?

        init(operations: Operations, quarantine: @escaping (URL) -> URL,
             debounce: TimeInterval, maximumDelay: TimeInterval) {
            self.operations = operations
            self.quarantine = quarantine
            self.debounce = debounce
            self.maximumDelay = maximumDelay
        }

        func waitForFileWork() {
            queue.sync {}
        }

        func schedule(_ draft: KeptDraft, beside databaseURL: URL, revision: Int,
                      completion: @escaping Completion) {
            queue.async {
                let startsMaximumDelay = self.pending == nil
                self.pending = Pending(draft: draft, databaseURL: databaseURL,
                                       revision: revision, completion: completion)
                self.debounceItem?.cancel()
                let debounce = DispatchWorkItem { [weak self] in self?.writePending() }
                self.debounceItem = debounce
                self.queue.asyncAfter(deadline: .now() + self.debounce, execute: debounce)
                if startsMaximumDelay {
                    self.maximumItem?.cancel()
                    let maximum = DispatchWorkItem { [weak self] in self?.writePending() }
                    self.maximumItem = maximum
                    self.queue.asyncAfter(deadline: .now() + self.maximumDelay, execute: maximum)
                }
            }
        }

        func flush(_ draft: KeptDraft, beside databaseURL: URL, completion: @escaping (FileOutcome) -> Void) {
            queue.async {
                self.cancelTimers()
                self.pending = nil
                completion(self.write(draft, beside: databaseURL))
            }
        }

        /// Waits until the write finishes, for a termination that must leave the file on disk.
        func flush(_ draft: KeptDraft, beside databaseURL: URL) -> FileOutcome {
            // The wait hands the work to the queue and blocks here, so no file operation runs on
            // the caller's thread.
            let box = OutcomeBox()
            let done = DispatchSemaphore(value: 0)
            flush(draft, beside: databaseURL) { outcome in
                box.outcome = outcome
                done.signal()
            }
            done.wait()
            return box.outcome
        }

        func clear(beside databaseURL: URL, completion: @escaping (FileOutcome) -> Void) {
            queue.async {
                self.cancelTimers()
                self.pending = nil
                let url = self.file(beside: databaseURL)
                guard self.operations.exists(url) else {
                    completion(FileOutcome())
                    return
                }
                if let damaged = self.preserveIfDamaged(url) {
                    completion(damaged)
                    return
                }
                do {
                    try self.operations.remove(url)
                    completion(FileOutcome())
                } catch {
                    completion(FileOutcome(error: error))
                }
            }
        }

        /// Waits until the removal finishes, for a caller that needs the outcome on return.
        func clear(beside databaseURL: URL) -> FileOutcome {
            // The wait hands the work to the queue and blocks here, so no file operation runs on
            // the caller's thread.
            let box = OutcomeBox()
            let done = DispatchSemaphore(value: 0)
            clear(beside: databaseURL) { outcome in
                box.outcome = outcome
                done.signal()
            }
            done.wait()
            return box.outcome
        }

        func read(beside databaseURL: URL, completion: @escaping (Result<KeptDraft?, Error>) -> Void) {
            queue.async {
                let url = self.file(beside: databaseURL)
                guard self.operations.exists(url) else {
                    completion(.success(nil))
                    return
                }
                do {
                    completion(.success(try self.decode(url)))
                } catch {
                    completion(.failure(self.preserve(url, readError: error)))
                }
            }
        }

        /// Waits until the read finishes, for a caller that needs the draft on return. The read
        /// still queues behind every older file operation, so it never overtakes a write.
        func read(beside databaseURL: URL) throws -> KeptDraft? {
            // The wait hands the work to the queue and blocks here, so no file operation runs on
            // the caller's thread.
            let box = ReadOutcomeBox()
            let done = DispatchSemaphore(value: 0)
            read(beside: databaseURL) { result in
                box.result = result
                done.signal()
            }
            done.wait()
            return try box.result.get()
        }

        private func writePending() {
            guard let pending else { return }
            self.pending = nil
            cancelTimers()
            let outcome = write(pending.draft, beside: pending.databaseURL)
            pending.completion(pending.revision, outcome)
        }

        private func cancelTimers() {
            debounceItem?.cancel()
            maximumItem?.cancel()
            debounceItem = nil
            maximumItem = nil
        }

        /// Writes the draft. A damaged file under its name moves aside first and the write goes on,
        /// so a quit at that moment keeps both texts. Only a failed move stops it.
        private func write(_ draft: KeptDraft, beside databaseURL: URL) -> FileOutcome {
            let url = file(beside: databaseURL)
            var outcome = FileOutcome()
            if operations.exists(url), let damaged = preserveIfDamaged(url) {
                guard damaged.error == nil else { return damaged }
                outcome = damaged
            }
            do {
                try operations.write(JSONEncoder().encode(draft), url)
                try operations.setPermissions(url)
            } catch {
                outcome.error = error
            }
            return outcome
        }

        /// Nothing for a readable file. A damaged one moves aside, and the error says it could not.
        private func preserveIfDamaged(_ url: URL) -> FileOutcome? {
            do {
                _ = try decode(url)
                return nil
            } catch {
                let failure = preserve(url, readError: error)
                return failure.movedTo == nil ? FileOutcome(error: failure) : FileOutcome(moved: failure)
            }
        }

        private func decode(_ url: URL) throws -> KeptDraft {
            try JSONDecoder().decode(KeptDraft.self, from: operations.read(url))
        }

        private func preserve(_ url: URL, readError: Error) -> ReadFailure {
            let destination = quarantine(url)
            do {
                try operations.move(url, destination)
                return ReadFailure(file: url, movedTo: destination, readError: readError, moveError: nil)
            } catch {
                return ReadFailure(file: url, movedTo: nil, readError: readError, moveError: error)
            }
        }

        private func file(beside databaseURL: URL) -> URL {
            databaseURL.deletingLastPathComponent().appendingPathComponent("templates-unsaved-draft.json")
        }
    }
}

/// The stored-template check behind restoring a kept draft.
enum TemplatesDraftRestoreLogic {
    struct Restoration: Equatable {
        let draft: MeetingTemplatesPageLogic.Draft
        let stored: CustomMeetingTemplate?
        let selection: String?
        let isConflict: Bool
    }

    static func result(for kept: TemplatesDraftKeeper.KeptDraft,
                       templates: [CustomMeetingTemplate]) -> Restoration {
        let draft = kept.draft
        guard let id = draft.id else {
            return Restoration(draft: draft, stored: nil, selection: kept.selection, isConflict: false)
        }
        if let template = templates.first(where: { $0.id == id }), template == kept.stored {
            return Restoration(draft: draft, stored: template, selection: kept.selection, isConflict: false)
        }
        var detached = draft
        detached.id = nil
        detached.name = MeetingTemplatesPageLogic.availableName(
            for: detached.name, existingNames: templates.map(\.name)
        )
        return Restoration(draft: detached, stored: nil, selection: nil, isConflict: true)
    }
}

private func datedKeptDraftFile(for url: URL) -> URL {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.calendar = Calendar(identifier: .gregorian)
    formatter.timeZone = TimeZone(secondsFromGMT: 0)
    formatter.dateFormat = "yyyy-MM-dd-HH-mm-ss"
    let name = "templates-unsaved-draft-\(formatter.string(from: Date()))-\(UUID().uuidString).json"
    return url.deletingLastPathComponent().appendingPathComponent(name)
}
