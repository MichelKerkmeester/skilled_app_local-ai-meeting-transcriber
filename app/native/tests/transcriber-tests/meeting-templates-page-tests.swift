// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Templates Page Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import Observation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@Suite("Meeting templates page")
struct MeetingTemplatesPageTests {

    @Test("Templates sidebar destination sits under Library beside Meetings")
    func sidebarDestinationSitsUnderLibrary() throws {
        #expect(DashboardTab(rawValue: "templates") == .templates)
        #expect(DashboardTab.templates.sidebarLabel == "Templates")
        #expect(!DashboardTab.templates.sidebarIcon.isEmpty)
        #expect(SidebarSection.of(.templates) == .library)
        let templates = try #require(SidebarOrder.defaults.firstIndex(of: .templates))
        let meetings = try #require(SidebarOrder.defaults.firstIndex(of: .meetings))
        let people = try #require(SidebarOrder.defaults.firstIndex(of: .people))
        #expect(templates == meetings + 2)
        #expect(people == templates + 1)

        let sections = SidebarOrder.sections(from: "")
        #expect(sections.map(\.section) == [.library, .capture])
        #expect(sections[0].tabs == [.meetings, .calendar, .templates, .people, .dictionary])

        // A saved order from before Templates existed gains it once and keeps the rest.
        let restored = SidebarOrder.tabs(from: "meetingChat,dictations,meetings,dictionary")
        #expect(restored.filter { $0 == .templates }.count == 1)
        #expect(restored.count == SidebarOrder.defaults.count)
        #expect(Array(restored.suffix(3)) == [.insights, .templates, .people])
    }

    @Test("The manager empty state leads with New template and defers Export until a custom template exists")
    func managerEmptyStateAndExportAvailability() {
        #expect(MeetingTemplatesManagerLogic.title == "Meeting templates")
        #expect(MeetingTemplatesManagerLogic.emptyTitle == "Create your first template")
        #expect(MeetingTemplatesManagerLogic.emptyDetail.contains("Reuse instructions in Chat and meeting summaries"))
        #expect(!MeetingTemplatesManagerLogic.emptySymbol.isEmpty)
        // Drawn order keeps Import left and New template right; Tab reaches creation first.
        #expect(MeetingTemplatesManagerLogic.emptyStateVisualOrder == [.importTemplates, .newTemplate])
        #expect(MeetingTemplatesManagerLogic.emptyStateFocusOrder == [.newTemplate, .importTemplates])
        // An empty sheet has only Done in the header, and Export waits for a custom template.
        #expect(MeetingTemplatesManagerLogic.headerActions(hasCustomTemplates: false).isEmpty)
        #expect(!MeetingTemplatesManagerLogic.showsExport(hasCustomTemplates: false))
        #expect(MeetingTemplatesManagerLogic.showsExport(hasCustomTemplates: true))
        #expect(MeetingTemplatesManagerLogic.headerActions(hasCustomTemplates: true) == [.importTemplates, .exportTemplates, .newTemplate])
    }

    @Test("Duplicate naming makes unique copy names")
    func duplicateNamingMakesUniqueCopies() {
        #expect(MeetingTemplatesPageLogic.duplicatedName(for: "Fixture Follow-up", existingNames: []) == "Fixture Follow-up Copy")
        #expect(
            MeetingTemplatesPageLogic.duplicatedName(
                for: "Fixture Follow-up",
                existingNames: ["Fixture Follow-up Copy"]
            ) == "Fixture Follow-up Copy 2"
        )
        #expect(
            MeetingTemplatesPageLogic.duplicatedName(
                for: "Fixture Follow-up",
                existingNames: ["fixture follow-up copy", "Fixture Follow-up Copy 2"]
            ) == "Fixture Follow-up Copy 3"
        )
        #expect(MeetingTemplatesPageLogic.duplicatedName(for: "  ", existingNames: []) == "Template Copy")
    }

    @Test("Reorder moves stay within custom bounds")
    func reorderMovesStayWithinBounds() {
        let items = ["first", "second", "third"]
        #expect(MeetingTemplatesPageLogic.destinationIndex(from: 0, direction: .up, count: 3) == nil)
        #expect(MeetingTemplatesPageLogic.destinationIndex(from: 2, direction: .down, count: 3) == nil)
        #expect(MeetingTemplatesPageLogic.destinationIndex(from: 0, direction: .down, count: 3) == 1)
        #expect(MeetingTemplatesPageLogic.destinationIndex(from: 2, direction: .up, count: 3) == 1)
        #expect(MeetingTemplatesPageLogic.destinationIndex(from: 0, direction: .down, count: 1) == nil)
        #expect(MeetingTemplatesPageLogic.moved(items, at: 0, direction: .down) == ["second", "first", "third"])
        #expect(MeetingTemplatesPageLogic.moved(items, at: 2, direction: .up) == ["first", "third", "second"])
        #expect(MeetingTemplatesPageLogic.moved(items, at: 0, direction: .up) == items)
        #expect(MeetingTemplatesPageLogic.moved(items, at: 2, direction: .down) == items)
    }

    @Test("Dirty guard compares the draft to the stored template")
    func dirtyGuardComparesDraftToStored() {
        let original = MeetingTemplatesPageLogic.Draft(
            id: "custom-1",
            name: "Fixture Follow-up",
            prompt: "Prompt",
            icon: "square.and.pencil",
            skeleton: "# {{title}}"
        )
        #expect(!MeetingTemplatesPageLogic.isDirty(draft: original, original: original))
        var edited = original
        edited.prompt = "Changed"
        #expect(MeetingTemplatesPageLogic.isDirty(draft: edited, original: original))

        let emptyNew = MeetingTemplatesPageLogic.Draft()
        #expect(!MeetingTemplatesPageLogic.isDirty(draft: emptyNew, original: nil))
        var typedNew = emptyNew
        typedNew.name = "New template"
        #expect(MeetingTemplatesPageLogic.isDirty(draft: typedNew, original: nil))
        var iconOnly = emptyNew
        iconOnly.icon = "calendar"
        #expect(MeetingTemplatesPageLogic.isDirty(draft: iconOnly, original: nil))
    }

    @Test("Save validation requires a name and one of prompt or skeleton")
    func saveValidationGatesSave() {
        let empty = MeetingTemplatesPageLogic.validateSave(name: " ", prompt: " ", skeleton: " ")
        #expect(empty.nameError)
        #expect(empty.contentError)
        #expect(!empty.canSave)
        #expect(empty.normalizedSkeleton == nil)

        let promptOnly = MeetingTemplatesPageLogic.validateSave(name: "Fixture", prompt: "Prompt", skeleton: "  \n")
        #expect(promptOnly.canSave)
        #expect(promptOnly.normalizedSkeleton == nil)

        let skeletonOnly = MeetingTemplatesPageLogic.validateSave(name: "Fixture", prompt: " ", skeleton: "# {{title}}\n{{summary}}")
        #expect(skeletonOnly.canSave)
        #expect(!skeletonOnly.contentError)
        #expect(skeletonOnly.normalizedSkeleton == "# {{title}}\n{{summary}}")

        let invalidSkeleton = MeetingTemplatesPageLogic.validateSave(name: "Fixture", prompt: "", skeleton: "# {{owner}}")
        #expect(!invalidSkeleton.canSave)
        #expect(invalidSkeleton.skeletonDiagnostics.count == 1)
        #expect(invalidSkeleton.skeletonDiagnostics[0].isUnknownPlaceholder)

        let typoSkeleton = MeetingTemplatesPageLogic.validateSave(name: "Fixture", prompt: "", skeleton: "# {{titel}}")
        #expect(!typoSkeleton.canSave)
        #expect(typoSkeleton.skeletonDiagnostics.count == 1)
        #expect(typoSkeleton.skeletonDiagnostics[0].message.contains("{{titel}}"))
        #expect(typoSkeleton.skeletonDiagnostics[0].message.contains("Nearest allowed placeholder: {{title}}."))
        #expect(!typoSkeleton.skeletonDiagnostics[0].message.contains("attendees"))
    }

    @Test("Deleting the default resets the default to Auto")
    func deletingDefaultResetsToAuto() {
        #expect(
            MeetingTemplatesPageLogic.defaultTemplateIDAfterDelete(deletedID: "custom-1", currentDefaultID: "custom-1") == MeetingTemplates.autoID
        )
        #expect(
            MeetingTemplatesPageLogic.defaultTemplateIDAfterDelete(deletedID: "custom-2", currentDefaultID: "custom-1") == "custom-1"
        )
    }

    @Test("Selection reconciles to the nearest custom row or the first starter")
    func selectionReconcilesAfterDelete() {
        let starters = ["auto", "one-to-one"]
        #expect(
            MeetingTemplatesPageLogic.reconciledSelection(
                selectedID: "custom-2",
                previousOrder: ["custom-1", "custom-2", "custom-3"],
                newOrder: ["custom-1", "custom-3"],
                starterIDs: starters
            ) == "custom-3"
        )
        #expect(
            MeetingTemplatesPageLogic.reconciledSelection(
                selectedID: "custom-1",
                previousOrder: ["custom-1", "custom-2"],
                newOrder: ["custom-2"],
                starterIDs: starters
            ) == "custom-2"
        )
        #expect(
            MeetingTemplatesPageLogic.reconciledSelection(
                selectedID: "custom-1",
                previousOrder: ["custom-1"],
                newOrder: [],
                starterIDs: starters
            ) == "auto"
        )
        #expect(MeetingTemplatesPageLogic.reconciledSelection(selectedID: nil, previousOrder: [], newOrder: [], starterIDs: starters) == nil)
    }

    @Test("Import banner maps errors and counts to the page banner")
    func importBannerMapsMessages() {
        let imported = MeetingTemplatesPageLogic.importBanner(
            for: "Imported 1 new, updated 1, skipped 0 templates. Replaced the prompt, skeleton, icon or description of: Weekly."
        )
        #expect(!imported.isError)
        #expect(imported.message.hasPrefix("Imported 1 new"))

        let refused = MeetingTemplatesPageLogic.importBanner(
            for: "Could not import the templates. This template file was made with a newer version of Skilled Transcriber (version 3; this app reads up to version 2)."
        )
        #expect(refused.isError)
        #expect(refused.message.contains("newer version"))

        let skipped = MeetingTemplatesPageLogic.importBanner(for: "The selected file did not contain any templates.")
        #expect(!skipped.isError)
    }

    @Test("Fixture preview selection defaults to the planning fixture")
    func fixtureSelectionDefaultsToPlanning() {
        #expect(MeetingTemplatesPageLogic.defaultFixture().title == "Planning session")
        #expect(MeetingTemplatesPageLogic.fixture(id: "fixture-customer-call").title == "Customer call")
        #expect(MeetingTemplatesPageLogic.fixture(id: "missing").id == MeetingTemplatesPageLogic.defaultFixture().id)
    }

    @Test("Skeleton helpers detect placeholders and build from prompt headings")
    func skeletonHelpers() {
        #expect(!MeetingTemplatesPageLogic.skeletonContainsPlaceholder("Plain skeleton"))
        #expect(MeetingTemplatesPageLogic.skeletonContainsPlaceholder("# {{title}}"))
        #expect(!MeetingTemplatesPageLogic.skeletonContainsPlaceholder("{{{{title}}}}"))

        #expect(MeetingTemplatesPageLogic.skeletonFromPromptHeadings("No headings here") == nil)
        let generated = MeetingTemplatesPageLogic.skeletonFromPromptHeadings(
            "## Summary\nA short summary.\n\n## Action Items\n- tasks\n\n## Decisions\n- calls"
        )
        #expect(generated != nil)
        #expect(generated!.contains("## Summary\n{{summary}}"))
        #expect(generated!.contains("## Action Items\n{{action_items}}"))
        #expect(generated!.contains("## Decisions\n{{decisions}}"))
        #expect(MeetingTemplateSkeletonValidator.isValid(generated))
        #expect(MeetingTemplateSkeletonValidator.isValid(MeetingTemplatesPageLogic.starterSkeleton()))
    }

    // Guards a starter whose section lines read as plain body text, so its instructions looked
    // like one flat block.
    @Test("A starter section line stands in the medium body with its marks kept as text")
    func starterInstructionHeadingsStandApart() {
        let attributed = MeetingTemplatesPageLogic.starterInstructionsAttributed(
            "Lead line\n## Summary\nBody line\n### Detail\n##Summary"
        )
        let styled = attributed.runs.filter { $0.font != nil }
            .map { (String(attributed[$0.range].characters), $0.font) }
        #expect(styled.map(\.0) == ["Lead line", "## Summary", "Body line", "### Detail", "##Summary"])
        #expect(styled.map(\.1) == [
            TranscriberTheme.body(), TranscriberTheme.bodyMedium(), TranscriberTheme.body(),
            TranscriberTheme.bodyMedium(), TranscriberTheme.body(),
        ])
    }

    @Test("Page switches to a single column below the narrow threshold")
    func narrowThreshold() {
        #expect(!MeetingTemplatesPageLogic.showsSingleColumn(width: 900))
        #expect(MeetingTemplatesPageLogic.showsSingleColumn(width: 899))
        #expect(!MeetingTemplatesPageLogic.showsSingleColumn(width: 1200))
        #expect(MeetingTemplatesPageLogic.minimumWindowWidth == DashboardWindowLayout.minimumContentWidth)
        #expect(MeetingTemplatesPageLogic.minimumWindowHeight == DashboardWindowLayout.minimumContentHeight)
        #expect(MeetingTemplatesPageLogic.minimumWindowWidth == 520)
        #expect(MeetingTemplatesPageLogic.minimumWindowHeight == 600)
    }

    // Guards a disabled Save that gave no reason: a missing name or text only greyed the button.
    @Test("The header counts a missing name, missing text and each layout error, in jump order")
    func errorTargetsFollowTheFields() {
        typealias Draft = MeetingTemplatesPageLogic.Draft
        #expect(MeetingTemplatesPageLogic.errorTargets(for: Draft()).isEmpty)
        #expect(MeetingTemplatesPageLogic.errorTargets(for: Draft(prompt: "Keep it short.")) == [.name])
        #expect(MeetingTemplatesPageLogic.errorTargets(for: Draft(name: "Fixture")) == [.instructions])
        #expect(MeetingTemplatesPageLogic.errorTargets(for: Draft(skeleton: "{{owner}}")) == [.name, .layout])
        #expect(MeetingTemplatesPageLogic.errorTargets(for: Draft(id: "stored")) == [.name, .instructions])
        #expect(MeetingTemplatesPageLogic.errorTargets(for: Draft(name: "Fixture", skeleton: "{{a}}\n{{b}}"))
            == [.layout, .layout])
    }

    @Test("The error count jumps to the title and names what is missing")
    @MainActor
    func errorCountJumpsToTheTitle() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let draft = MeetingTemplatesPageLogic.Draft(prompt: "Keep it short.")
        let (probe, _) = await draftProbe(library, draft: draft)
        defer { probe.close() }
        #expect(!probe.strings.contains(MeetingTemplatesPageLogic.nameErrorMessage))
        #expect(try #require(probe.node(label: "1 error, go to the first problem")).press())
        await probe.settle(12)
        #expect(probe.strings.contains(MeetingTemplatesPageLogic.nameErrorMessage))
        #expect(TranscriberKeyRouting.focus(of: probe.window.firstResponder) == .singleLineField)
    }

    // Guards a long name cut without dots, two-line rows pressed into 36 points and fields that
    // end before the switch above them once the scroll bar shows.
    @Test("A long name stays one line of text, two-line rows are taller and the bar stands in the margin")
    func templatesEdgesAndRows() {
        #expect(MeetingTemplatesPageLogic.singleLineName("Fixture\nReview\n") == "Fixture Review")
        #expect(MeetingTemplatesPageLogic.rowHeight(hasSubtitle: true) == 44)
        #expect(MeetingTemplatesPageLogic.rowHeight(hasSubtitle: false) == 36)
        #expect(MeetingTemplatesPageLogic.scrollContentWidth(600, margin: 24, scrollerRoom: 17) == 600)
        #expect(MeetingTemplatesPageLogic.scrollContentWidth(246, margin: 12, scrollerRoom: 17) == 241)
        #expect(MeetingTemplatesPageLogic.scrollContentWidth(600, margin: 24, scrollerRoom: 0) == 600)
    }

    @Test("A long templates list ends above its fade and More below band")
    func templatesListFitsWholeRows() {
        let ends: [CGFloat] = [36, 80, 124, 168, 212, 256, 300, 344, 388, 432, 476, 520]
        let height = TemplatesMarginScrollLogic.fittedHeight(
            contentHeight: 1000, rowEnds: ends, availableHeight: 500, rowHeight: 44, cueHeight: 24)
        #expect(height == 480)
        #expect(ends.filter { $0 <= height - 48 }.max() == 432)
        #expect(TemplatesMarginScrollLogic.fittedHeight(
            contentHeight: 400, rowEnds: ends, availableHeight: 500, rowHeight: 44, cueHeight: 24) == 500)
        #expect(TemplatesMarginScrollLogic.fittedHeight(
            contentHeight: 1000, rowEnds: [], availableHeight: 500, rowHeight: 44, cueHeight: 24) == 488)
        // The scaled inputs already include the zoom, so the fit applies no second factor.
        #expect(TemplatesMarginScrollLogic.fittedHeight(
            contentHeight: 1500, rowEnds: [], availableHeight: 750, rowHeight: 66, cueHeight: 36) == 732)
    }

    // Guards a Cancel that looked ready on an unchanged template and did nothing.
    @Test("Cancel rests exactly when Escape has nothing to do and no leave guard is open")
    func cancelFollowsEscape() {
        for dirty in [false, true] {
            for new in [false, true] {
                for narrow in [false, true] {
                    let action = TemplatesEscapeOrder.action(isDirty: dirty, isNewDraft: new, narrowShowsDetail: narrow)
                    #expect(TemplatesEscapeOrder.canCancel(isGuardOpen: false, action: action) == (dirty || new || narrow))
                    #expect(TemplatesEscapeOrder.canCancel(isGuardOpen: true, action: action))
                }
            }
        }
    }

    @Test("A clean saved template shows no Cancel or Save, beside the list or alone")
    @MainActor
    func cleanTemplateDimsCancel() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let stored = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        for width in [CGFloat(1225), 740] {
            let (probe, _) = await draftProbe(library, draft: stored, width: width)
            defer { probe.close() }
            // Nothing was changed and no block is being edited, so the bar keeps only
            // Actions. Command-S and Escape still answer on the page itself.
            #expect(probe.nodes.first { $0.label?.hasPrefix(TemplatesCopy.cancel) == true } == nil, "\(width)")
            #expect(probe.nodes.first { $0.label?.hasPrefix(TemplatesCopy.save) == true } == nil, "\(width)")
            #expect(probe.nodes.first { $0.label?.hasPrefix("Actions") == true } != nil, "\(width)")
        }
    }

    // Guards a list padded twice, which put its plate 30 points in and left the divider floating
    // under the bar.
    @Test("The list stands on the side-list inset beside the editor, and on the gutter alone")
    func listStandsAgainstTheSidebar() {
        let wide = MeetingTemplatesPageLogic.columns(pageWidth: 1225, singleColumn: false, factor: 1)
        #expect(wide.listInset == TranscriberPageGrid.sideListInset)
        #expect(wide.listInset == 12)
        #expect(wide.gutter == 24)
        #expect(wide.columnGap == 24)
        #expect(wide.listWidth == TranscriberBrowserMetrics.places)
        let narrow = MeetingTemplatesPageLogic.columns(pageWidth: 740, singleColumn: true, factor: 1)
        #expect(narrow.listInset == 0)
        #expect(narrow.editorWidth == CGFloat(740 - 48))
    }

    @Test("Templates holds the page grid from the smallest window to the widest, at every zoom")
    func templatesHoldsThePageGrid() {
        let threshold = MeetingTemplatesPageLogic.singleColumnThreshold
        let findings = PageGridSweep.findings(page: "Templates", breakpoints: [threshold]) { window, factor in
            let single = TranscriberPageGrid.isBelow(threshold, width: window, factor: factor)
            let columns = MeetingTemplatesPageLogic.columns(pageWidth: window, singleColumn: single, factor: factor)
            // The margin follows the page width between its limits, so the sweep holds no fixed one.
            #expect(columns.gutter == TranscriberFluidLength.pageGutter.points(width: window, factor: factor))
            return PageGridSweep.Layout(gutter: nil, list: columns.editorWidth,
                                        others: single ? [] : [columns.listWidth])
        }
        #expect(findings.isEmpty, "\(findings)")
    }

    // Guards headings, fixed words and placeholders sharing one ink, so the parts the app fills
    // did not stand out.
    @Test("Known placeholders are marked apart, unknown and unclosed ones as errors, escapes not at all")
    func placeholdersAreMarked() {
        let layout = "# {{title}}\nÄ {{owner}} {{{{summary}}}}\n{{summary}}\n{{deci\nafter"
        let runs = MeetingTemplatesPageLogic.placeholderInks(layout)
        let marked = runs.map { (layout as NSString).substring(with: $0.range) }
        #expect(marked == ["{{title}}", "{{owner}}", "{{summary}}", "{{deci"])
        #expect(runs.map(\.ink) == [.placeholder, .unknown, .placeholder, .unknown])
    }

    @Test("An outside change replaces only what differs, counted as the text view counts")
    func outsideChangeIsOneReplacement() {
        let change = TranscriberLineNumberedEditorLogic.replacement(from: "🙂\n## A\n## B", to: "🙂\n## A\n{{summary}}\n## B")
        #expect(change.range == NSRange(location: 8, length: 0))
        #expect(change.text == "{{summary}}\n")
        let same = TranscriberLineNumberedEditorLogic.replacement(from: "aa", to: "a")
        #expect(same.range == NSRange(location: 1, length: 1))
        #expect(same.text.isEmpty)
    }

    // Guards the native view behind the layout: its inks, the gutter's pitch over 40 lines, and
    // undo for typing and for an inserted placeholder.
    @Test("The plain text editor colours placeholders, keeps 40 lines on the gutter pitch and undoes typing")
    @MainActor
    func layoutEditorInksAndUndo() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let layout = (1...39).map { "Line \($0)" }.joined(separator: "\n") + "\n{{summary}}"
        let draft = MeetingTemplatesPageLogic.Draft(name: "Fixture", skeleton: layout)
        let (probe, editors) = await draftProbe(library, draft: draft, showsRawLayout: true)
        defer { probe.close() }
        let editor = try #require(editors.last)
        let manager = try #require(editor.layoutManager)
        let token = (layout as NSString).range(of: "{{summary}}")
        let marked = manager.temporaryAttribute(.foregroundColor, atCharacterIndex: token.location,
                                                effectiveRange: nil) as? NSColor
        #expect(marked == NSColor(TranscriberTheme.textPrimary))
        #expect(manager.temporaryAttribute(.foregroundColor, atCharacterIndex: 0, effectiveRange: nil) == nil)
        #expect(editor.textStorage?.attribute(.foregroundColor, at: 0, effectiveRange: nil) as? NSColor
            == NSColor(TranscriberTheme.textSecondary))
        let first = manager.lineFragmentRect(forGlyphAt: manager.glyphIndexForCharacter(at: 0), effectiveRange: nil)
        let last = manager.lineFragmentRect(forGlyphAt: manager.glyphIndexForCharacter(at: token.location),
                                            effectiveRange: nil)
        #expect(abs((last.minY - first.minY) - 39 * TranscriberLineNumberedEditor.linePitch) < 1)

        #expect(probe.window.makeFirstResponder(editor))
        editor.setSelectedRange(NSRange(location: 0, length: 0))
        editor.insertText("Note ", replacementRange: NSRange(location: 0, length: 0))
        await probe.settle(8)
        #expect(editor.string == "Note " + layout)
        editor.undoManager?.undo()
        await probe.settle(8)
        #expect(editor.string == layout)
    }

    // Guards numbers that count line breaks while the text wraps: every number under a long line
    // stood too high, and the well cut the last lines.
    @Test("A wrapped line is as high as its rows, and the lines after it keep their own height")
    @MainActor
    func wrappedLinesKeepTheirNumbers() {
        let font = NSFont.monospacedSystemFont(ofSize: 13, weight: .regular)
        let pitch = NSLayoutManager().defaultLineHeight(for: font)
        func heights(_ text: String) -> [CGFloat] {
            let view = NSTextView(frame: NSRect(x: 0, y: 0, width: 240, height: 100))
            _ = view.layoutManager
            view.textContainerInset = .zero
            view.font = font
            view.string = text
            return TranscriberLineNumberedEditorLogic.lineHeights(of: view, pitch: pitch)
        }
        let long = Array(repeating: "words", count: 15).joined(separator: " ")
        let wrapped = heights("First\n\(long)\n\nLast")
        #expect(wrapped.count == 4)
        #expect(abs(wrapped[0] - pitch) < 1)
        #expect(wrapped[1] > pitch * 2)
        #expect(abs(wrapped[2] - pitch) < 1)
        #expect(abs(wrapped[3] - pitch) < 1)
        // One height for each number, also for an empty layout and for a last line without text.
        #expect(heights("") == [pitch])
        #expect(heights("One\n").count == TranscriberLineNumberedEditorLogic.lineCount(in: "One\n"))
    }

    // Guards a blank line that takes no height, which draws its number over the next one.
    @Test("Every blank line keeps its own row and number, in the middle and at the end")
    @MainActor
    func blankLinesKeepTheirNumbers() {
        let font = NSFont.monospacedSystemFont(ofSize: 13, weight: .regular)
        let pitch = NSLayoutManager().defaultLineHeight(for: font)
        let view = NSTextView(frame: NSRect(x: 0, y: 0, width: 240, height: 100))
        _ = view.layoutManager
        view.textContainerInset = .zero
        view.font = font
        view.string = "First\n\n\nLast\n"
        let heights = TranscriberLineNumberedEditorLogic.lineHeights(of: view, pitch: pitch)
        #expect(heights.count == 5)
        #expect(heights.allSatisfy { abs($0 - pitch) < 1 }, "\(heights)")
    }

    // Guards a well that scrolls or cuts inside itself once a line wraps.
    @Test("The plain text editor is as high as its wrapped text")
    @MainActor
    func layoutEditorHoldsAllItsText() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let long = Array(repeating: "words", count: 60).joined(separator: " ")
        let layout = (1...30).map { "Line \($0)" }.joined(separator: "\n") + "\n\(long)\n{{summary}}"
        let (probe, editors) = await draftProbe(library, draft: .init(name: "Long layout", skeleton: layout),
                                                width: 740, showsRawLayout: true)
        defer { probe.close() }
        let editor = try #require(editors.last)
        // No scroll view of its own, so nothing can move the text away from its numbers.
        let host = try #require(editor.superview)
        #expect(editor.enclosingScrollView?.documentView !== editor)
        #expect(editor.frame.origin == .zero)
        #expect(editor.bounds.origin == .zero)
        let needed = TranscriberLineNumberedEditorLogic
            .lineHeights(of: editor, pitch: TranscriberLineNumberedEditor.linePitch).reduce(0, +)
        #expect(needed > 32 * TranscriberLineNumberedEditor.linePitch)
        #expect(host.frame.height >= needed - 1)
        #expect(editor.frame.height >= needed - 1)
        // Typing at the end asks for the caret to be shown, which once moved the text in its frame.
        editor.setSelectedRange(NSRange(location: editor.string.utf16.count, length: 0))
        editor.scrollRangeToVisible(editor.selectedRange())
        await probe.settle(8)
        #expect(editor.frame.origin == .zero)
        #expect(editor.bounds.origin == .zero)
    }

    // Guards a switch of views that dirtied the draft, or rebuilt an editor and lost its caret and
    // undo steps.
    @Test("Showing the layout as text and back keeps every byte, the caret and the undo steps")
    @MainActor
    func switchingTheLayoutViewKeepsBothEditors() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.skeleton = "## Notes\nOwner:"
        let (probe, editors) = await draftProbe(library, draft: draft)
        defer { probe.close() }
        let document = try #require(editors.last as? NotesEditorTextView)
        #expect(probe.window.makeFirstResponder(document))
        document.insertText(" A", replacementRange: NSRange(location: document.string.utf16.count, length: 0))
        document.setSelectedRange(NSRange(location: 3, length: 0))
        await probe.settle(12)

        #expect(try #require(probe.node(label: MeetingTemplatesPageLogic.showAsTextTitle)).press())
        await probe.settle(12)
        // The kept document leaves the shown editors, and the guidance is an editor of its own.
        let text = try #require(self.editors(in: probe.window.contentView).first { $0.string.hasPrefix("## ") })
        #expect(text !== document)
        #expect(text.string == "## Notes\nOwner: A")
        text.insertText("B", replacementRange: NSRange(location: text.string.utf16.count, length: 0))
        await probe.settle(12)

        #expect(try #require(probe.node(label: MeetingTemplatesPageLogic.showAsDocumentTitle)).press())
        await probe.settle(12)
        #expect(self.editors(in: probe.window.contentView).contains { $0 === document })
        #expect(document.string == "Notes\nOwner: AB")
        #expect(document.selectedRange() == NSRange(location: 3, length: 0))
        document.undo(nil)
        #expect(document.string == "Notes\nOwner: A")
        document.undo(nil)
        #expect(document.string == "Notes\nOwner:")
        await probe.settle(12)
        #expect(try #require(probe.node(label: MeetingTemplatesPageLogic.showAsTextTitle)).press())
        await probe.settle(12)
        #expect(text.string == "## Notes\nOwner:")
    }

    // Guards a rewrite: a text the document editor cannot hold must open as text and stay as it is.
    @Test("A layout with old line endings opens as plain text and is never rewritten")
    @MainActor
    func unreadableLayoutOpensAsText() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.skeleton = "## One\r{{summary}}"
        let (probe, editors) = await draftProbe(library, draft: draft)
        defer { probe.close() }
        #expect(editors.contains { $0.string.utf8.elementsEqual(draft.skeleton.utf8) })
        #expect(probe.strings.contains(MeetingTemplatesPageLogic.textOnlyNote))
        #expect(probe.node(label: MeetingTemplatesPageLogic.showAsTextTitle) == nil)
    }

    // Guards text an input method still composes: it is in no draft, so a save, a switch of template
    // or a write from a button could drop it.
    @Test("Command-S on a clean template saves the text still being composed", arguments: [false, true])
    @MainActor
    func saveKeepsComposedText(asText: Bool) async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        let (probe, editors) = await draftProbe(library, draft: draft, showsRawLayout: asText)
        defer { probe.close() }
        let layout = try #require(editors.last)
        compose("にほん", in: layout, window: probe.window)
        try press("s", keyCode: 1, modifiers: .command, in: probe.window)
        await probe.settle(12)
        let saved = library.controller.config.customMeetingTemplates.first { $0.id == draft.id }
        #expect(saved?.skeleton?.hasSuffix("にほん") == true)
        #expect(saved?.skeleton?.hasPrefix("# {{title}}\n\nDate: {{date}}") == true)
    }

    @Test("Leaving a clean template while composing asks first and keeps the text", arguments: [false, true])
    @MainActor
    func leavingKeepsComposedText(asText: Bool) async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        let (probe, editors) = await draftProbe(library, draft: draft, showsRawLayout: asText)
        defer { probe.close() }
        let layout = try #require(editors.last)
        compose("にほん", in: layout, window: probe.window)
        let newTemplate = probe.nodes.first {
            $0.label?.hasPrefix(TemplatesCopy.newTemplate) == true && $0.role == NSAccessibility.Role.button.rawValue
        }
        #expect(try #require(newTemplate).press())
        await probe.settle(12)
        #expect(probe.strings.contains(TemplatesCopy.Page.leaveDraftTitle))
        #expect(layout.string.contains("にほん"))
        #expect(!layout.hasMarkedText())
    }

    @Test("A button that writes the layout keeps the text still being composed", arguments: [true, false])
    @MainActor
    func pageWritesKeepComposedText(switches: Bool) async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.skeleton = "{{owner}}\nKeep"
        let (probe, editors) = await draftProbe(library, draft: draft)
        defer { probe.close() }
        let layout = try #require(editors.last)
        compose("にほん", in: layout, window: probe.window)
        let button = switches ? MeetingTemplatesPageLogic.showAsTextTitle : MeetingTemplatesPageLogic.removeLineTitle
        #expect(try #require(probe.node(label: button)).press())
        await probe.settle(12)
        let shown = try #require(self.editors(in: probe.window.contentView).last)
        #expect(shown.string == (switches ? "{{owner}}\nKeepにほん" : "Keepにほん"))
    }

    @Test("Remove line in the document takes one line, and Undo brings every byte back")
    @MainActor
    func removeLineInTheDocument() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.skeleton = "## Notes\n{{owner}}\n\nOwner: {{date}}  \n"
        let (probe, editors) = await draftProbe(library, draft: draft)
        defer { probe.close() }
        let document = try #require(editors.last as? NotesEditorTextView)
        #expect(try #require(probe.node(label: MeetingTemplatesPageLogic.removeLineTitle)).press())
        await probe.settle(12)
        #expect(try #require(probe.node(label: MeetingTemplatesPageLogic.showAsTextTitle)).press())
        await probe.settle(12)
        let text = try #require(self.editors(in: probe.window.contentView).last)
        #expect(text.string == "## Notes\n\nOwner: {{date}}  \n")
        #expect(try #require(probe.node(label: MeetingTemplatesPageLogic.showAsDocumentTitle)).press())
        await probe.settle(12)
        document.undo(nil)
        await probe.settle(12)
        #expect(try #require(probe.node(label: MeetingTemplatesPageLogic.showAsTextTitle)).press())
        await probe.settle(12)
        #expect(text.string == draft.skeleton)
    }

    @Test("A layout made from headings in the document can be undone")
    @MainActor
    func createLayoutInTheDocument() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.prompt = "## Summary\nKeep it short."
        draft.skeleton = ""
        let (probe, editors) = await draftProbe(library, draft: draft)
        defer { probe.close() }
        let document = try #require(editors.last as? NotesEditorTextView)
        #expect(try #require(probe.node(label: TemplatesCopy.Page.createLayoutFromHeadings)).press())
        await probe.settle(12)
        #expect(document.string.contains("{{summary}}"))
        document.undo(nil)
        #expect(document.string.isEmpty)
    }

    @Test("Command-S in the document saves the trimmed layout and keeps the caret on its character")
    @MainActor
    func saveInTheDocumentKeepsTheCaret() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.skeleton = "\n\nOwner: {{date}}\n"
        let (probe, editors) = await draftProbe(library, draft: draft)
        defer { probe.close() }
        let document = try #require(editors.last)
        #expect(probe.window.makeFirstResponder(document))
        document.setSelectedRange(NSRange(location: (document.string as NSString).range(of: "{{date}}").location,
                                          length: 0))
        try press("s", keyCode: 1, modifiers: .command, in: probe.window)
        await probe.settle(12)
        let saved = library.controller.config.customMeetingTemplates.first { $0.id == draft.id }
        #expect(saved?.skeleton == "Owner: {{date}}")
        #expect(document.string == "Owner: {{date}}")
        #expect(document.selectedRange() == NSRange(location: 7, length: 0))
    }

    @Test("Remove line reads Windows and classic line breaks and never takes the lines after unclosed braces")
    func removeLineKeepsTheOtherLines() throws {
        func repaired(_ layout: String) throws -> String {
            let first = try #require(MeetingTemplateSkeletonParser.parse(layout).diagnostics.first)
            return MeetingTemplatesPageLogic.removingOffendingLine(for: first, in: layout)
        }
        #expect(try repaired("A\r\n{{owner}}\r\nB\r\n") == "A\r\nB\r\n")
        #expect(try repaired("{{owner}}\rKeep") == "Keep")
        #expect(try repaired("A\r{{owner}}\rB") == "A\rB")
        #expect(try repaired("A\r\nOwner: {{owner}}\r\nB") == "A\r\nOwner: \r\nB")
        #expect(try repaired("A\n{{deci\nKeep this\nAnd this") == "A\nKeep this\nAnd this")
        #expect(try repaired("A\nSee {{deci\nKeep this") == "A\nSee \nKeep this")
        #expect(try repaired("A\n{{owner}}") == "A")
        let windows = "A\r\n{{owner}}"
        let first = try #require(MeetingTemplateSkeletonParser.parse(windows).diagnostics.first)
        #expect(MeetingTemplatesPageLogic.diagnosticLine(for: first, in: windows)?.line == 2)
    }

    @Test("Start from a starter begins with an empty undo history")
    @MainActor
    func startingFromAStarterForgetsTheReplacedText() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let starter = try #require(MeetingTemplates.builtIns.first { $0.skeleton?.isEmpty == false })
        let (probe, editors) = await draftProbe(library, draft: .init(), showsRawLayout: true)
        defer { probe.close() }
        defer { TranscriberMenuPanelHost.shared.close(notify: false) }
        let layout = try #require(editors.last)
        #expect(probe.window.makeFirstResponder(layout))
        layout.insertText("Mine", replacementRange: layout.selectedRange())
        await probe.settle(12)
        try await startFromViaActions(probe, name: starter.title)
        #expect(try #require(probe.node(label: "Text")).press())
        await probe.settle(12)
        let shown = try #require(self.editors(in: probe.window.contentView).last)
        #expect(shown.string.contains("{{"))
        #expect(shown.undoManager?.canUndo != true)
    }

    @Test("Command-K opens the link field on selected words of the layout, and else the actions")
    @MainActor
    func commandKLinksSelectedWords() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.skeleton = "Owner list"
        let (probe, editors) = await draftProbe(library, draft: draft)
        defer { probe.close() }
        let layout = try #require(editors.last)
        #expect(probe.window.makeFirstResponder(layout))
        layout.setSelectedRange(NSRange(location: 0, length: 5))
        try press("k", keyCode: 40, modifiers: .command, in: probe.window)
        await probe.settle(12)
        #expect(probe.node(label: NotesCopy.Editor.applyLink) != nil)
        #expect(!probe.strings.contains { $0.hasPrefix("Ask about meetings") })
        try pressEscape(in: probe.window)
        await probe.settle(12)
        layout.setSelectedRange(NSRange(location: 2, length: 0))
        try press("k", keyCode: 40, modifiers: .command, in: probe.window)
        await probe.settle(12)
        #expect(probe.node(label: NotesCopy.Editor.applyLink) == nil)
        // A row of the actions menu names its key beside its title, so the row reads
        // "Ask about meetings, ⌘J". The prefix still names the one row that proves the menu.
        #expect(probe.strings.contains { $0.hasPrefix("Ask about meetings") })
    }

    @Test("Go to error scrolls the page to a placeholder far down a table")
    @MainActor
    func errorJumpScrollsThePage() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.skeleton = (1...40).map { "Line \($0)" }.joined(separator: "\n\n")
            + "\n\n| Owner |\n| --- |\n| {{owner}} |"
        let (probe, editors) = await draftProbe(library, draft: draft)
        defer { probe.close() }
        let document = try #require(editors.last)
        #expect(try #require(probe.node(label: "1 error, go to the first problem")).press())
        await probe.settle(20)
        #expect((document.string as NSString).substring(with: document.selectedRange()) == "{{owner}}")
        let onScreen = document.firstRect(forCharacterRange: document.selectedRange(), actualRange: nil)
        let place = document.convert(probe.window.convertFromScreen(onScreen), from: nil)
        #expect(document.visibleRect.intersects(place))
    }

    // Guards undo across two unsaved drafts: neither has an id, so the editor took the second for
    // the first and Command-Z brought the discarded layout back.
    @Test("A new draft that replaces a discarded one starts with an empty undo history")
    @MainActor
    func undoStaysInsideOneNewDraft() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft()
        draft.skeleton = "## Discarded"
        let (probe, _) = await draftProbe(library, draft: draft)
        defer { probe.close() }
        let newTemplate = probe.nodes.first {
            $0.label?.hasPrefix(TemplatesCopy.newTemplate) == true && $0.role == NSAccessibility.Role.button.rawValue
        }
        #expect(try #require(newTemplate).press())
        await probe.settle(12)
        #expect(try #require(probe.node(label: TemplatesCopy.Page.discardChanges)).press())
        await probe.settle(12)
        #expect(try #require(probe.node(label: "Text")).press())
        await probe.settle(12)
        let layout = try #require(editors(in: probe.window.contentView).last as? NotesEditorTextView)
        #expect(layout.string == "")
        #expect(!layout.canUndo())
    }

    @Test("The single column threshold grows with the zoom")
    func zoomedNarrowThreshold() {
        // A 1225 point window leaves a pane of about 930 points, 620 unzoomed ones at 150 percent.
        #expect(MeetingTemplatesPageLogic.showsSingleColumn(width: 930, factor: 1.5))
        #expect(!MeetingTemplatesPageLogic.showsSingleColumn(width: 930, factor: 1))
        #expect(MeetingTemplatesPageLogic.showsSingleColumn(width: 1349, factor: 1.5))
        #expect(!MeetingTemplatesPageLogic.showsSingleColumn(width: 1350, factor: 1.5))
    }

    @Test("Placeholder fallback puts the token on its own line")
    func placeholderFallbackStartsANewLine() {
        #expect(MeetingTemplatesPageLogic.appendingPlaceholder("{{title}}", to: "") == "{{title}}")
        #expect(MeetingTemplatesPageLogic.appendingPlaceholder("{{summary}}", to: "## Summary\n") == "## Summary\n{{summary}}")
        #expect(MeetingTemplatesPageLogic.appendingPlaceholder("{{summary}}", to: "## Summary") == "## Summary\n{{summary}}")
    }

    @Test("Primary action follows the selection and the draft")
    func primaryActionFollowsSelection() {
        #expect(MeetingTemplatesPageLogic.primaryAction(hasDraft: false, isNewDraft: false, isDirty: false, starterSelected: true) == .duplicate)
        #expect(MeetingTemplatesPageLogic.primaryAction(hasDraft: true, isNewDraft: false, isDirty: false, starterSelected: false) == .edit)
        #expect(MeetingTemplatesPageLogic.primaryAction(hasDraft: true, isNewDraft: false, isDirty: true, starterSelected: false) == .save)
        #expect(MeetingTemplatesPageLogic.primaryAction(hasDraft: true, isNewDraft: true, isDirty: false, starterSelected: false) == .save)
        #expect(MeetingTemplatesPageLogic.primaryAction(hasDraft: false, isNewDraft: false, isDirty: false, starterSelected: false) == nil)
    }
}

// MARK: - 13. LIBRARY PAGE BEHAVIOR
extension MeetingTemplatesPageTests {
    @Test("the drawn layout rings its well while the keyboard is in it")
    func drawnLayoutRingsItsWell() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        let view = try String(contentsOf: root.appendingPathComponent("native/sources/native-app/meeting-templates-view.swift"),
                              encoding: .utf8)
        #expect(view.contains("TemplateLayoutFocusRing(session: session, shape: shape)"))
        #expect(view.contains("if session.holdsKeyboard {"))
    }

    @Test("the standing list carries the templates and a starter wears its lock")
    func listAndStarterNoticeFollowTheSharedParts() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        let view = try String(contentsOf: root.appendingPathComponent("native/sources/native-app/meeting-templates-view.swift"),
                              encoding: .utf8)
        #expect(view.contains("TranscriberPageBar(search:"))
        #expect(view.contains("nameMenuSections()"))
        #expect(view.contains("private func libraryColumn("))
        #expect(view.contains("TemplatesCopy.Page.readOnly"))
        #expect(!view.contains("TemplatesStarterNotice(title: notice.title, message: notice.message)"))
    }

    // Guards the empty page: with nothing open the invitation still stands on its board.
    @Test("the empty page keeps its invitation on the board")
    func scrollingInvitationDropsItsGlyph() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        let view = try String(contentsOf: root.appendingPathComponent("native/sources/native-app/meeting-templates-view.swift"),
                              encoding: .utf8)
        #expect(view.contains("noSelectionState"))
        #expect(view.contains("emptyBlock()\n            .transcriberEmptyPlacement"))
        #expect(view.contains("MeetingTemplatesPageLogic.emptyCentre"))
    }

    @Test("the page bar names the open template with its marks")
    func oneColumnHeaderNamesTheKind() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        let view = try String(contentsOf: root.appendingPathComponent("native/sources/native-app/meeting-templates-view.swift"),
                              encoding: .utf8)
        #expect(view.contains("private var nameControl"))
        #expect(view.contains("private var madeWithAILabel"))
        #expect(view.contains("TemplateBlocksLogic.blockCountText"))
    }

    private func invalidSkeleton(lineCount: Int = 11) -> String {
        var lines = ["# {{title}}", "", "Date: {{date}} >> {{attendees}}"]
        for index in 4...lineCount { lines.append("Line \(index)") }
        lines.append("{{owner}}")
        return lines.joined(separator: "\n")
    }

    @Test("An invalid layout names the unknown placeholder with its Remove line repair")
    func validationNamesUnknownPlaceholder() throws {
        let skeleton = "# {{title}}\n\n{{owner}}"
        let check = MeetingTemplatesPageLogic.validateSave(name: "Fixture", prompt: "", skeleton: skeleton)
        let first = try #require(check.skeletonDiagnostics.first)
        let notice = MeetingTemplatesPageLogic.validationNotice(for: first, line: 3)
        #expect(notice.title.hasPrefix(TemplatesCopy.Page.unknownPlaceholder("{{owner}}")))
        #expect(notice.title.hasSuffix(TemplatesCopy.Page.lineNumber(3)))
        #expect(notice.actionTitle == TemplatesCopy.Page.removeLineTitle)
        #expect(notice.message == TemplatesCopy.Page.validationDefaultMessage)
        #expect(MeetingTemplatesPageLogic.validationNotice(for: first, line: 3, errorCount: 3).title
            .hasSuffix(" · " + TemplatesCopy.Page.errorPosition(3)))
        #expect(MeetingTemplatesPageLogic.removeLineTitle == "Remove line")
    }

    // Guards the error edge hidden under the focus edge, and a dimmer edge at rest.
    @Test("The layout editor keeps a boxed field's edge under the shared focus ring")
    func layoutEditorFollowsTheFieldEdges() throws {
        for invalid in [false, true] {
            let edge = TranscriberLineNumberedEditor.edge(isEditable: true, isInvalid: invalid)
            let field = try #require(TranscriberFieldStyle.edge(chrome: .boxed, isFocused: false, isInvalid: invalid))
            #expect(edge.color == field.color)
            #expect(edge.width == field.width)
        }
        #expect(TranscriberLineNumberedEditor.edge(isEditable: true, isInvalid: true).color
            == TranscriberTheme.destructiveText)
        #expect(TranscriberLineNumberedEditor.edge(isEditable: false, isInvalid: false).color
            == TranscriberTheme.surfaceBorder)
    }

    @Test("The offending line is marked with its exact line number and token")
    func validationMarksOffendingLine() throws {
        let skeleton = invalidSkeleton()
        let check = MeetingTemplatesPageLogic.validateSave(name: "Fixture", prompt: "", skeleton: skeleton)
        let first = try #require(check.skeletonDiagnostics.first)
        let info = try #require(MeetingTemplatesPageLogic.diagnosticLine(for: first, in: skeleton))
        #expect(info.line == 12)
        #expect(info.text == "{{owner}}")
        #expect(info.token == "{{owner}}")
        #expect(TranscriberLineNumberedEditorLogic.line(forCharacterOffset: first.range.lowerBound, in: skeleton) == 12)
        #expect(TranscriberLineNumberedEditorLogic.line(at: info.line, in: skeleton) == "{{owner}}")
        #expect(TranscriberLineNumberedEditorLogic.lineCount(in: skeleton) == 12)
        #expect(TranscriberLineNumberedEditorLogic.line(forCharacterOffset: 999, in: skeleton) == nil)
    }

    @Test("While a layout error remains Save is disabled and the footer offers Go to error with Return")
    func footerOffersGoToErrorWhileInvalid() {
        let skeleton = "# {{title}}\n{{owner}}"
        let check = MeetingTemplatesPageLogic.validateSave(name: "Fixture", prompt: "", skeleton: skeleton)
        #expect(!check.canSave)
        #expect(!check.skeletonDiagnostics.isEmpty)
        let action = MeetingTemplatesPageLogic.primaryAction(hasDraft: true, isNewDraft: false, isDirty: true,
                                                            starterSelected: false, hasErrors: true)
        #expect(action == .goToError)
        #expect(action?.title == TemplatesCopy.Page.goToErrorTitle)
        #expect(MeetingTemplatesPageLogic.goToErrorTitle == "Go to error")
        #expect(TranscriberEditSession.draft(isDirty: true, errorCount: check.skeletonDiagnostics.count).errorLabel == "1 error")
        #expect(MeetingTemplatesPageLogic.primaryAction(hasDraft: true, isNewDraft: false, isDirty: true,
                                                       starterSelected: false, hasErrors: false) == .save)
    }

    @Test("Remove line clears only the standalone offending line and preserves the rest of the draft")
    func removeLinePreservesDraft() throws {
        let skeleton = invalidSkeleton()
        let check = MeetingTemplatesPageLogic.validateSave(name: "Fixture", prompt: "Keep this prompt", skeleton: skeleton)
        let first = try #require(check.skeletonDiagnostics.first)
        let repaired = MeetingTemplatesPageLogic.removingOffendingLine(for: first, in: skeleton)
        #expect(!repaired.contains("{{owner}}"))
        #expect(repaired.contains("# {{title}}"))
        #expect(repaired.contains("Line 11"))
        #expect(repaired.hasSuffix("Line 11"))
        #expect(MeetingTemplateSkeletonValidator.validate(repaired).isEmpty)
        // Removing a token from a line that holds other content keeps that line's other text.
        let inline = "# {{owner}}"
        let inlineCheck = MeetingTemplatesPageLogic.validateSave(name: "Fixture", prompt: "", skeleton: inline)
        let inlineFirst = try #require(inlineCheck.skeletonDiagnostics.first)
        let inlineRepaired = MeetingTemplatesPageLogic.removingOffendingLine(for: inlineFirst, in: inline)
        #expect(!inlineRepaired.contains("{{owner}}"))
        #expect(inlineRepaired.contains("#"))
        // The diagnosed occurrence is removed, not an earlier copy inside an escaped literal.
        let duplicated = "# {{{{owner}}}} then {{owner}} and {{owner}}"
        let duplicatedCheck = MeetingTemplatesPageLogic.validateSave(name: "Fixture", prompt: "", skeleton: duplicated)
        let duplicatedFirst = try #require(duplicatedCheck.skeletonDiagnostics.first)
        let duplicatedRepaired = MeetingTemplatesPageLogic.removingOffendingLine(for: duplicatedFirst, in: duplicated)
        #expect(duplicatedRepaired == "# {{{{owner}}}} then  and {{owner}}")
        #expect(MeetingTemplateSkeletonValidator.validate(duplicatedRepaired).count == 1)
        // The draft values themselves are untouched by the pure repair helper.
        let draft = MeetingTemplatesPageLogic.Draft(id: "custom-1", name: "Fixture", prompt: "Keep this prompt",
                                                    icon: MeetingTemplates.customIconFallback,
                                                    skeleton: skeleton)
        #expect(draft.skeleton == skeleton)
        #expect(draft.prompt == "Keep this prompt")
    }

    @Test("The error selection maps character offsets to UTF-16 without splitting non-ASCII text")
    func errorSelectionUsesUTF16Offsets() throws {
        let skeleton = "📝 Café\n{{owner}}\nDone"
        let check = MeetingTemplatesPageLogic.validateSave(name: "Fixture", prompt: "", skeleton: skeleton)
        let first = try #require(check.skeletonDiagnostics.first)
        let range = MeetingTemplatesPageLogic.utf16SelectionRange(for: first.range, in: skeleton)
        #expect((skeleton as NSString).substring(with: range) == "{{owner}}")
        #expect(range.location == (skeleton as NSString).range(of: "{{owner}}").location)
        #expect(range.location != first.range.lowerBound)
        #expect(range.length == (("{{owner}}" as NSString).length))
    }

    @Test("Template list metadata sits below the name instead of squeezing the title")
    func listRowMetadataSitsBelowName() {
        #expect(MeetingTemplatesPageLogic.listMetadata(isDefault: true, hasLayout: true, isStarter: false)
                == TemplatesCopy.Page.defaultForNewMeetings)
        #expect(MeetingTemplatesPageLogic.listMetadata(isDefault: false, hasLayout: true, isStarter: false)
                == TemplatesCopy.Page.customLayout)
        #expect(MeetingTemplatesPageLogic.listMetadata(isDefault: false, hasLayout: false, isStarter: false)
                == TemplatesCopy.Page.instructionsOnly)
        #expect(MeetingTemplatesPageLogic.listMetadata(isDefault: false, hasLayout: true, isStarter: true) == nil)
        #expect(MeetingTemplatesPageLogic.instructionsHelp(hasLayout: true) == TemplatesCopy.Page.instructionsHelpWithLayout)
    }

    @Test("Short instructions take less height than long instructions")
    func shortInstructionsTakeLessHeight() {
        let short = MeetingTemplatesPageLogic.instructionsMinHeight(text: "Short.")
        let long = MeetingTemplatesPageLogic.instructionsMinHeight(
            text: "One line.\nTwo lines.\n" + String(repeating: "word ", count: 120))
        #expect(short < long)
        #expect(short >= rem(72))
        #expect(long <= rem(130))
        #expect(MeetingTemplatesPageLogic.instructionsMinHeight(text: "   ") == rem(72))
        // Four lines are seen whole, each on its own row.
        #expect(MeetingTemplatesPageLogic.instructionsMinHeight(text: "a\nb\nc\nd") == rem(84))
    }

    @Test("The sample result renders the invented sample notes in reading type")
    func sampleResultRendersReadingNotes() {
        let content = MeetingTemplatesPageLogic.sampleNotesContent(fixture: MeetingTemplateSkeleton.fixturePlanningSession)
        #expect(content.title == "Planning session")
        #expect(content.date == "14.10.2026")
        #expect(content.attendees == ["Nila Venn", "Tomi Dax"])
        #expect(content.attendeeLine == "Nila Venn and Tomi Dax")
        #expect(!content.summary.isEmpty)
        #expect(content.decisions.count == 2)
        #expect(content.decisions[0].contains("Launch checklist approved"))
        #expect(content.actionItems.count == 2)
        #expect(content.actionItems[0].owner == "Nila Venn")
        #expect(content.actionItems[0].due != nil)
        #expect(!content.actionItems[0].isChecked)
        #expect(!content.attendeeLine.isEmpty)
    }

    @Test("A sample task reads as a sentence, and one without owner and date draws no chips")
    @MainActor
    func sampleTasksReadAsNotes() {
        for fixture in MeetingTemplateSkeleton.fixtures {
            let items = MeetingTemplatesPageLogic.sampleNotesContent(fixture: fixture).actionItems
            #expect(!items.isEmpty)
            #expect(items.allSatisfy { $0.title.first?.isUppercase == true })
            #expect(items.allSatisfy { TranscriberSampleNotesPreview.showsChips($0) })
        }
        #expect(!TranscriberSampleNotesPreview.showsChips(.init(title: "Book the room", owner: nil, due: nil)))
    }

    // Guards a sample result that drew the same three sections whatever the template said.
    @Test("The sample result draws the layout's sections in its order with their own headings")
    func previewFollowsTheLayout() {
        let layout = "# {{title}}\n\nDate: {{date}}\nAttendees: {{attendees}}\n\n## Next steps\n{{action_items}}\n\n## Choices\n{{decisions}}\nOwner of record: {{title}}\n\n## Parking lot\n"
        let content = MeetingTemplatesPageLogic.previewContent(prompt: "", skeleton: layout,
                                                               fixture: MeetingTemplateSkeleton.fixturePlanningSession)
        #expect(content.sections.map(\.heading) == ["Next steps", "Choices", "Parking lot"])
        #expect(content.sections[0].blocks == [.actionItems(content.actionItems)])
        #expect(content.actionItems.count == 2)
        #expect(content.sections[1].blocks == [.decisions(content.decisions),
                                               .text("Owner of record: Planning session")])
        #expect(content.sections[2].blocks.isEmpty)
        #expect(content.note == nil)
    }

    @Test("The sample result of a starter shows the starter's own sections")
    func previewOfAStarterFollowsItsLayout() throws {
        let starter = try #require(MeetingTemplates.builtIns.first { $0.skeleton?.contains("## Commitments") == true })
        let content = MeetingTemplatesPageLogic.previewContent(prompt: starter.promptBody,
                                                               skeleton: try #require(starter.skeleton),
                                                               fixture: MeetingTemplateSkeleton.fixturePlanningSession)
        #expect(content.sections.compactMap(\.heading).prefix(2) == ["Check-In", "Topics Discussed"])
        #expect(content.sections.compactMap(\.heading).contains("Commitments"))
        #expect(!content.sections.compactMap(\.heading).contains("Summary"))
    }

    @Test("The sample result of instructions alone lists their headings, and a broken layout says so")
    func previewWithoutAUsableLayout() {
        let fixture = MeetingTemplateSkeleton.fixturePlanningSession
        let outline = MeetingTemplatesPageLogic.previewContent(prompt: "## Lantern Budget\n### Path Decision",
                                                               skeleton: "  ", fixture: fixture)
        #expect(outline.sections.map(\.heading) == ["Lantern Budget", "Path Decision"])
        #expect(outline.sections.allSatisfy { $0.blocks.isEmpty })
        #expect(outline.note == MeetingTemplatesPageLogic.outlineIntro(sectionCount: 2))
        let broken = MeetingTemplatesPageLogic.previewContent(prompt: "", skeleton: "## A\n{{owner}}", fixture: fixture)
        #expect(broken.sections.isEmpty)
        #expect(broken.note == TemplatesCopy.Page.brokenLayoutNote)
    }

    // Guards the choice of sample meeting: with one fixed sample a template cannot be judged
    // against another kind of meeting. The default template carries a mark too: its list row
    // value holds the default words, for a custom template and a starter alike.
    @Test("The sample result draws the sample the reader picks, for a custom template and a starter")
    @MainActor
    func previewDrawsThePickedSample() async throws {
        #expect(MeetingTemplateSkeleton.fixtures.map { MeetingTemplatesPageLogic.previewSampleTitle(for: $0.id) }
            == ["Planning session", "Customer call"])
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        for selection in [SampleLibrary.structuredTemplateID, MeetingTemplates.builtIns[0].id] {
            library.controller.updateDefaultMeetingTemplate(id: selection)
            let state = TemplatesPageRenderState(selection: selection)
            let probe = RenderedViewProbe(
                TemplatesPage(appState: library.controller.appState, controller: library.controller)
                    .environment(\.templatesPageRenderState, state),
                width: 1225, height: 900
            )
            defer { probe.close() }
            await probe.settle(12)
            #expect(probe.strings.contains { $0.contains("Example, Planning session") })
            // The default template carries its mark on its row in the standing list.
            let openingName = selection == SampleLibrary.structuredTemplateID
                ? SampleLibrary.structuredTemplate.name : MeetingTemplates.builtIns[0].title
            #expect(probe.nodes.contains {
                $0.label == openingName && $0.value?.contains(TemplatesCopy.Page.defaultForNewMeetings) == true
            })
            #expect(try #require(probe.node(label: "Example meeting, Planning session")).press())
            await probe.settle(12)
            let sourceMenu = try #require(TranscriberMenuPanelHost.shared.window?.contentView)
            #expect(try #require(RenderedAccessibilityNode.all(sourceMenu)
                .first { $0.label == "Customer call" }).press())
            await probe.settle(12)
            #expect(probe.strings.contains { $0.contains("Example, Customer call") })
            #expect(try #require(probe.node(label: "Example meeting, Customer call")).press())
            await probe.settle(12)
            let backMenu = try #require(TranscriberMenuPanelHost.shared.window?.contentView)
            #expect(try #require(RenderedAccessibilityNode.all(backMenu)
                .first { $0.label == "Planning session" }).press())
            await probe.settle(12)
            #expect(probe.strings.contains { $0.contains("Example, Planning session") })
            #expect(!probe.strings.contains { $0.contains("Unsaved") })
            TranscriberMenuPanelHost.shared.close(notify: false)
        }
    }

    // Guards the spoken example: the panel reads as its meeting, and a block with nothing
    // written under it says the model writes it.
    @Test("The example speaks its meeting on the panel that reads it")
    @MainActor
    func previewSpeaksTheSampleNotice() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.skeleton = "## Notes\n"
        let (probe, _) = await draftProbe(library, draft: draft)
        defer { probe.close() }
        let panel = try #require(probe.node(containing: "Example, Planning session"))
        #expect(panel.label?.contains("Planning session") == true)
        #expect(probe.strings.contains(MeetingTemplateSkeleton.modelWritesLine))
    }

    // Guards undo for a token chosen from the menu: written into the draft from outside, Command-Z
    // could not take it out and the editor's older steps pointed at text that had moved.
    @Test("Insert placeholder types into the plain text editor and undo takes it out", arguments: [true, false])
    @MainActor
    func insertPlaceholderCanBeUndone(atCaret: Bool) async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.skeleton = "# Notes\nOwner:"
        let (probe, editors) = await draftProbe(library, draft: draft, showsRawLayout: true)
        defer { probe.close() }
        defer { TranscriberMenuPanelHost.shared.close(notify: false) }
        let layout = try #require(editors.first { $0.string == draft.skeleton })
        if atCaret {
            #expect(probe.window.makeFirstResponder(layout))
            layout.setSelectedRange(NSRange(location: ("# Notes\n" as NSString).length, length: 0))
        }
        let token = MeetingTemplatePlaceholder.title.token
        try await choosePlaceholder(.title, in: probe)
        #expect(layout.string == (atCaret ? "# Notes\n\(token)Owner:" : "# Notes\nOwner:\n\(token)"))
        #expect(probe.window.firstResponder === layout)
        layout.undoManager?.undo()
        await probe.settle(12)
        #expect(layout.string == draft.skeleton)
    }

    // Guards the caret read when the keyboard is elsewhere: the offset kept from an earlier insert
    // no longer fits after more typing and here falls inside the first token, and a caret held
    // before any insert was forgotten, so the token went to the end.
    @Test("Insert placeholder uses the plain text editor's last caret while Instructions has the keyboard",
          arguments: [true, false])
    @MainActor
    func insertPlaceholderFollowsTheLastCaret(afterAnInsert: Bool) async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.skeleton = "# Notes\nOwner:"
        let (probe, editors) = await draftProbe(library, draft: draft, showsRawLayout: true)
        defer { probe.close() }
        defer { TranscriberMenuPanelHost.shared.close(notify: false) }
        let layout = try #require(editors.first { $0.string == draft.skeleton })
        let instructions = try #require(editors.first { $0.string == draft.prompt })
        let token = MeetingTemplatePlaceholder.title.token
        #expect(probe.window.makeFirstResponder(layout))
        if afterAnInsert {
            layout.setSelectedRange(NSRange(location: ("# Notes\n" as NSString).length, length: 0))
            try await choosePlaceholder(.title, in: probe)
        }
        let before = layout.string
        layout.setSelectedRange(NSRange(location: 0, length: 0))
        layout.insertText("Agenda\n", replacementRange: layout.selectedRange())
        await probe.settle(12)
        #expect(probe.window.makeFirstResponder(instructions))
        await probe.settle(12)
        try await choosePlaceholder(.title, in: probe)
        #expect(layout.string == "Agenda\n\(token)" + before)
        #expect(probe.window.firstResponder === layout)
    }

    // Guards the caret and the undo steps over a resize: crossing the one-column width once replaced
    // the text view, and the new one's own selection was read as the last caret.
    @Test("A resize keeps the layout editor, its caret and its undo steps", arguments: [true, false])
    @MainActor
    func resizeKeepsTheLayoutEditor(asText: Bool) async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.skeleton = "Owner:\nDue:"
        let (probe, editors) = await draftProbe(library, draft: draft, showsRawLayout: asText)
        defer { probe.close() }
        defer { TranscriberMenuPanelHost.shared.close(notify: false) }
        let layout = try #require(editors.first { $0.string == draft.skeleton })
        #expect(probe.window.makeFirstResponder(layout))
        layout.setSelectedRange(NSRange(location: ("Owner:\n" as NSString).length, length: 0))
        layout.insertText("Agenda ", replacementRange: layout.selectedRange())
        await probe.settle(12)
        probe.window.setContentSize(NSSize(width: 740, height: 900))
        await probe.settle(12)
        #expect(self.editors(in: probe.window.contentView).contains { $0 === layout })
        try await choosePlaceholder(.title, in: probe)
        #expect(layout.string == "Owner:\nAgenda {{title}}Due:")
    }

    // Guards the caret after a discard: the offset from the discarded text outlived it and here falls
    // inside a token of the saved layout, which the chosen placeholder then broke in two.
    @Test("Insert placeholder forgets the caret of a discarded layout")
    @MainActor
    func insertPlaceholderForgetsTheDiscardedCaret() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let stored = try #require(SampleLibrary.structuredTemplate.skeleton)
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.skeleton = "Agenda for this week\n" + stored
        let (probe, editors) = await draftProbe(library, draft: draft, width: 740, showsRawLayout: true)
        defer { probe.close() }
        defer { TranscriberMenuPanelHost.shared.close(notify: false) }
        let layout = try #require(editors.first { $0.string == draft.skeleton })
        #expect(probe.window.makeFirstResponder(layout))
        layout.setSelectedRange(NSRange(location: (stored as NSString).range(of: "attendees}}").location, length: 0))
        await probe.settle(12)
        #expect(try #require(probe.nodes.first { $0.label?.hasPrefix(TemplatesCopy.cancel) == true }).press())
        await probe.settle(12)
        let shown = try #require(self.editors(in: probe.window.contentView).first { $0.string == stored })
        try await choosePlaceholder(.summary, in: probe)
        #expect(shown.string == MeetingTemplatesPageLogic.appendingPlaceholder("{{summary}}", to: stored))
    }

    // Guards the caret when a button writes the layout after a resize replaced its text view: the old
    // offset then falls inside "{{attendees}}", or right behind the first "#" of the made layout.
    @Test("Insert placeholder forgets the caret when Remove line or Create layout writes the layout",
          arguments: [false, true])
    @MainActor
    func insertPlaceholderForgetsTheCaretOfAReplacedLayout(createsLayout: Bool) async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.prompt = "## Summary\nKeep it short."
        draft.skeleton = createsLayout ? "" : "{{owner}}\nOwner: {{date}} {{attendees}}"
        let (probe, editors) = await draftProbe(library, draft: draft, showsRawLayout: true)
        defer { probe.close() }
        defer { TranscriberMenuPanelHost.shared.close(notify: false) }
        let layout = try #require(editors.first { $0.string == draft.skeleton })
        #expect(probe.window.makeFirstResponder(layout))
        if createsLayout {
            layout.insertText("\n", replacementRange: layout.selectedRange())
        } else {
            layout.setSelectedRange(NSRange(location: (draft.skeleton as NSString).range(of: "{{attendees}}").location,
                                            length: 0))
        }
        await probe.settle(12)
        probe.window.setContentSize(NSSize(width: 740, height: 900))
        await probe.settle(12)
        let button = createsLayout ? TemplatesCopy.Page.createLayoutFromHeadings : MeetingTemplatesPageLogic.removeLineTitle
        #expect(try #require(probe.node(label: button)).press())
        await probe.settle(12)
        let made = try #require(MeetingTemplatesPageLogic.skeletonFromPromptHeadings(draft.prompt))
        let written = createsLayout ? made : "Owner: {{date}} {{attendees}}"
        let shown = try #require(self.editors(in: probe.window.contentView).first { $0.string == written })
        try await choosePlaceholder(.title, in: probe)
        #expect(shown.string == MeetingTemplatesPageLogic.appendingPlaceholder("{{title}}", to: written))
    }

    // Guards the caret over a save: Save trims the blank lines above the layout, so the old offset
    // pointed two characters too far, here into the token behind the caret.
    @Test("Insert placeholder keeps its place when Save trims the layout")
    @MainActor
    func insertPlaceholderFollowsTheTrimOfASave() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.skeleton = "\n\nOwner: {{date}} {{attendees}}\n"
        let (probe, editors) = await draftProbe(library, draft: draft, showsRawLayout: true)
        defer { probe.close() }
        defer { TranscriberMenuPanelHost.shared.close(notify: false) }
        let layout = try #require(editors.first { $0.string == draft.skeleton })
        #expect(probe.window.makeFirstResponder(layout))
        layout.setSelectedRange(NSRange(location: (draft.skeleton as NSString).range(of: "{{attendees}}").location,
                                        length: 0))
        await probe.settle(12)
        #expect(try #require(probe.nodes.first { $0.label?.hasPrefix(TemplatesCopy.save) == true }).press())
        await probe.settle(20)
        #expect(layout.string == "Owner: {{date}} {{attendees}}")
        try await choosePlaceholder(.title, in: probe)
        #expect(layout.string == "Owner: {{date}} {{title}}{{attendees}}")
    }

    @Test("A selection follows the text Save keeps and is dropped in the blank text it takes away")
    func selectionFollowsTheSavedTrim() {
        func moved(_ location: Int, _ length: Int = 0, to trimmed: String = "Owner:") -> NSRange? {
            MeetingTemplatesPageLogic.selectionAfterTrim(NSRange(location: location, length: length),
                                                         from: "\n\nOwner:\n\n", to: trimmed)
        }
        #expect(moved(2) == NSRange(location: 0, length: 0))
        #expect(moved(4, 3) == NSRange(location: 2, length: 3))
        #expect(moved(8) == NSRange(location: 6, length: 0))
        #expect(moved(1) == nil)
        #expect(moved(9) == nil)
        #expect(moved(6, 4) == nil)
        #expect(moved(0, to: "") == nil)
    }

    // Guards the error jump: it did nothing unless the window was key.
    @Test("The error jump selects the offending token, in the document and in the text", arguments: [false, true])
    @MainActor
    func errorJumpSelectsTheToken(asText: Bool) async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.skeleton = "Notes\nOwner: {{owner}}\nDone"
        let (probe, editors) = await draftProbe(library, draft: draft, showsRawLayout: asText)
        defer { probe.close() }
        #expect(try #require(probe.node(label: "1 error, go to the first problem")).press())
        await probe.settle(12)
        let shown = try #require(editors.first { $0.string == draft.skeleton })
        #expect(probe.window.firstResponder === shown)
        #expect(shown.selectedRange() == (draft.skeleton as NSString).range(of: "{{owner}}"))
    }

    @MainActor
    private func choosePlaceholder(_ placeholder: MeetingTemplatePlaceholder,
                                   in probe: RenderedViewProbe<some View>) async throws {
        // No suspension between the two presses, so no other test can replace the shared panel.
        #expect(try #require(probe.node(label: TemplatesCopy.Page.insertPlaceholder)).press())
        let menu = try #require(TranscriberMenuPanelHost.shared.window?.contentView)
        #expect(try #require(RenderedAccessibilityNode.all(menu).first { $0.label == placeholder.readableName }).press())
        await probe.settle(12)
    }

    @Test("The exact model input stays behind the What is sent to the model disclosure")
    func modelInputStaysBehindDisclosure() {
        let draft = MeetingTemplatesPageLogic.Draft(id: "custom-1", name: "Fixture", prompt: "Follow this structure.",
                                                    icon: "doc.text", skeleton: "# {{title}}\n{{summary}}")
        let fixture = MeetingTemplateSkeleton.fixturePlanningSession
        let tail = MeetingTemplateSkeleton.instructionTail(prompt: draft.prompt, skeleton: draft.skeleton, fixture: fixture)
        #expect(tail.contains("Follow this structure."))
        #expect(tail.contains("Use this output skeleton exactly."))
        #expect(tail.contains("{{summary}}"))
        #expect(MeetingTemplateSkeleton.previewSampleNotice.contains("invented meeting"))
        #expect(TemplatesPageRenderState().showInstructionTail == false)
    }

    @Test("The Blocks and Text switch stands in the page bar in one column or beside the list", arguments: [CGFloat(740), 1225])
    @MainActor
    func onePageHasNoModeSwitch(width: CGFloat) async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let (probe, _) = await draftProbe(library, draft: .init(template: SampleLibrary.structuredTemplate),
                                          width: width)
        defer { probe.close() }
        #expect(probe.node(label: TemplatesCopy.edit) == nil)
        #expect(probe.node(label: "Preview") == nil)
        #expect(probe.node(label: TemplatesCopy.Page.backToTemplates) == nil)
        if width < 900 {
            // Folded: the example stands behind its button until it is pressed.
            #expect(!probe.strings.contains { $0.contains("Example, Planning session") })
            #expect(try #require(probe.node(label: TemplatesCopy.Page.example)).press())
            await probe.settle(12)
            #expect(probe.strings.contains { $0.contains("Example, Planning session") })
            #expect(try #require(probe.node(label: TemplatesCopy.Page.example)).press())
            await probe.settle(12)
        } else {
            #expect(probe.strings.contains { $0.contains("Example, Planning session") })
        }
        // The probe opens in Text mode: its editors stand here, and Blocks hides them again.
        #expect(probe.node(label: TemplatesCopy.Page.insertPlaceholder) != nil)
        #expect(try #require(probe.node(label: "Blocks")).press())
        await probe.settle(12)
        #expect(probe.node(label: TemplatesCopy.Page.insertPlaceholder) == nil)
        #expect(try #require(probe.node(label: "Text")).press())
        await probe.settle(12)
        #expect(probe.node(label: TemplatesCopy.Page.insertPlaceholder) != nil)
        // A clean draft keeps no Cancel or Save in either column. One typed word
        // differs from the stored template, and the pair stands in both.
        #expect(!probe.strings.contains { $0.hasPrefix(TemplatesCopy.cancel) })
        #expect(!probe.strings.contains { $0.hasPrefix(TemplatesCopy.save) })
        let instructions = try #require(self.editors(in: probe.window.contentView).first)
        #expect(probe.window.makeFirstResponder(instructions))
        instructions.setSelectedRange(NSRange(location: (instructions.string as NSString).length, length: 0))
        instructions.insertText("x", replacementRange: instructions.selectedRange())
        await probe.settle(12)
        #expect(probe.strings.contains { $0.hasPrefix(TemplatesCopy.cancel) })
        #expect(probe.strings.contains { $0.hasPrefix(TemplatesCopy.save) })
        #expect(MeetingTemplatesPageLogic.showsSingleColumn(width: 899))
        #expect(!MeetingTemplatesPageLogic.showsSingleColumn(width: 900))
    }

    @Test("Edit and sample result share one column no wider than the reading column")
    func oneColumnHoldsTheDocument() {
        for width in [CGFloat(900), 1100, 1225, 1440, 2400] {
            let columns = MeetingTemplatesPageLogic.columns(pageWidth: width, singleColumn: false, factor: 1)
            let room = width - columns.listWidth - TranscriberTheme.hairline - columns.columnGap - columns.gutter
            #expect(columns.editorWidth == min(room, TranscriberPageGrid.readingColumn))
        }
        #expect(MeetingTemplatesPageLogic.columns(pageWidth: 1440, singleColumn: false, factor: 1).editorWidth
            == TranscriberPageGrid.readingColumn)
    }

    // Guards a switch that left a narrow window at 150 percent.
    @Test("The default switch goes under its words only in a narrow column")
    func defaultSwitchStacksWhenNarrow() {
        let narrowest = MeetingTemplatesPageLogic.columns(pageWidth: 417, singleColumn: true, factor: 1.5)
        #expect(MeetingTemplatesPageLogic.stacksDefaultSwitch(columnWidth: narrowest.editorWidth, factor: 1.5))
        let small = MeetingTemplatesPageLogic.columns(pageWidth: 452, singleColumn: true, factor: 1)
        #expect(!MeetingTemplatesPageLogic.stacksDefaultSwitch(columnWidth: small.editorWidth, factor: 1))
    }

    // Guards a list page that swapped New template for Cancel and Save when a row was only picked,
    // and a clean page that showed a resting pair before anything was changed or edited.
    @Test("Cancel and Save stand only once the draft differs, is new, or a block is being edited")
    func listPageKeepsItsMainAction() {
        func shows(dirty: Bool = false, new: Bool = false, editing: Bool = false, list: Bool) -> Bool {
            MeetingTemplatesPageLogic.showsEditSession(hasDraft: true, isDirty: dirty, isNewDraft: new,
                                                       isEditingBlock: editing, isListPage: list)
        }
        #expect(!shows(list: true))
        #expect(shows(dirty: true, list: true))
        #expect(!shows(list: false))
        #expect(shows(editing: true, list: false))
        #expect(!shows(editing: true, list: true))
        #expect(shows(new: true, list: false))
        #expect(!MeetingTemplatesPageLogic.showsEditSession(
            hasDraft: false, isDirty: false, isNewDraft: false, isEditingBlock: false, isListPage: false))
        #expect(MeetingTemplatesPageLogic.barContext(name: "Weekly\nreview") == "Weekly review")
        #expect(MeetingTemplatesPageLogic.barContext(name: "  ") == nil)
    }

    @Test("The list folds away below the width its least list and editor need together")
    func libraryFoldsAtTheSmallestWidths() {
        #expect(MeetingTemplatesPageLogic.showsLibraryColumn(pageWidth: 1225, factor: 1))
        #expect(MeetingTemplatesPageLogic.showsLibraryColumn(pageWidth: 540, factor: 1))
        #expect(!MeetingTemplatesPageLogic.showsLibraryColumn(pageWidth: 539, factor: 1))
        #expect(!MeetingTemplatesPageLogic.showsLibraryColumn(pageWidth: 464, factor: 1))
        #expect(MeetingTemplatesPageLogic.showsLibraryColumn(pageWidth: 810, factor: 1.5))
        #expect(!MeetingTemplatesPageLogic.showsLibraryColumn(pageWidth: 696, factor: 1.5))
    }

    // Guards a header on two lines that left the space of a banner above the name.
    @Test("The name starts right under a header that takes two lines")
    @MainActor
    func wrappedHeaderIsCountedOnce() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let (probe, _) = await draftProbe(library, draft: .init(template: SampleLibrary.structuredTemplate),
                                          width: 240)
        defer { probe.close() }
        // At this width the list folds behind the caret beside the name, so the caret
        // stands in the header line with the name under it.
        let add = try #require(probe.node(label: TemplatesCopy.Page.chooseTemplate))
        let name = try #require(probe.node(containing: TemplatesCopy.templateName))
        let gap = max(add.frame.minY, name.frame.minY) - min(add.frame.maxY, name.frame.maxY)
        #expect(gap <= TranscriberTheme.spacing32 * 2)
    }

    @Test("A changed draft shows one Cancel, the action bar one with its Escape hint")
    @MainActor
    func changedDraftShowsOneCancel() async throws {
        let library = SampleLibrary.preview { library in
            library.controller.updateConfig {
                $0.customMeetingTemplates = [SampleLibrary.structuredTemplate]
                $0.defaultMeetingTemplateID = SampleLibrary.structuredTemplateID
            }
        }
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.name += " edited"
        let state = TemplatesPageRenderState(selection: SampleLibrary.structuredTemplateID, draft: draft)
        let probe = RenderedViewProbe(
            TemplatesPage(appState: library.controller.appState, controller: library.controller)
                .environment(\.templatesPageRenderState, state),
            width: 1225, height: 800
        )
        await probe.settle()
        defer { probe.close() }
        let cancels = probe.nodes.filter { ($0.label ?? "").contains(TemplatesCopy.cancel) }
        #expect(cancels.count == 1)
        #expect(cancels.first?.label?.contains("esc") == true)
        let cancel = try #require(cancels.first)
        #expect(cancel.press())
        await probe.settle(12)
        #expect(!probe.strings.joined(separator: "\n").contains("Unsaved changes"))
    }

    @Test("Escape discards a dirty or new draft before it leaves the narrow detail")
    func escapeOrderDiscardsBeforeLeaving() {
        #expect(TemplatesEscapeOrder.action(isDirty: true, isNewDraft: false, narrowShowsDetail: true) == .discardDraft)
        #expect(TemplatesEscapeOrder.action(isDirty: true, isNewDraft: false, narrowShowsDetail: false) == .discardDraft)
        #expect(TemplatesEscapeOrder.action(isDirty: false, isNewDraft: true, narrowShowsDetail: true) == .discardDraft)
        #expect(TemplatesEscapeOrder.action(isDirty: false, isNewDraft: true, narrowShowsDetail: false) == .discardDraft)
        #expect(TemplatesEscapeOrder.action(isDirty: false, isNewDraft: false, narrowShowsDetail: true) == .leaveDetail)
        #expect(TemplatesEscapeOrder.action(isDirty: false, isNewDraft: false, narrowShowsDetail: false) == .none)
    }

    @Test("Escape closes a new template nobody typed in, as the enabled Cancel does")
    @MainActor
    func escapeClosesCleanNewDraft() async throws {
        let library = SampleLibrary.preview()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let probe = RenderedViewProbe(
            TemplatesPage(appState: library.controller.appState, controller: library.controller),
            width: 1225, height: 800
        )
        await probe.settle()
        defer { probe.close() }
        // The page opens on its default starter, and New template stands once, leading
        // the standing list.
        let invites = probe.nodes.filter { $0.label == TemplatesCopy.newTemplate && $0.role == NSAccessibility.Role.button.rawValue }
        #expect(invites.count == 1)
        #expect(try #require(invites.first).press())
        await probe.settle(12)
        let open = probe.strings.joined(separator: "\n")
        #expect(open.contains(TemplatesCopy.cancel))
        #expect(!open.contains("Unsaved"))
        let escape = try #require(NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: [],
                                                   timestamp: 0, windowNumber: probe.window.windowNumber,
                                                   context: nil, characters: "\u{1b}",
                                                   charactersIgnoringModifiers: "\u{1b}", isARepeat: false,
                                                   keyCode: 53))
        NSApp.sendEvent(escape)
        await probe.settle(12)
        let closed = probe.strings.joined(separator: "\n")
        #expect(!closed.contains(TemplatesCopy.cancel))
        #expect(closed.contains(MeetingTemplatesPageLogic.firstTemplate.title))
    }

    /// The Templates page with one custom template and an open draft, and its two multi-line
    /// editors in page order.
    @MainActor
    private func draftProbe(_ library: SampleLibrary, draft: MeetingTemplatesPageLogic.Draft,
                            width: CGFloat = 1225,
                            showsRawLayout: Bool = false) async -> (RenderedViewProbe<some View>, [NSTextView]) {
        var state = TemplatesPageRenderState(selection: draft.id, draft: draft)
        state.showsRawLayout = showsRawLayout
        state.blocksMode = .text
        let probe = RenderedViewProbe(
            TemplatesPage(appState: library.controller.appState, controller: library.controller)
                .environment(\.templatesPageRenderState, state),
            width: width, height: 900
        )
        await probe.settle(12)
        return (probe, editors(in: probe.window.contentView))
    }

    /// The Templates page with one stored custom template open in Blocks mode.
    @MainActor
    private func blocksPageProbe(_ library: SampleLibrary, templateID: String,
                                 chosenBlockIndex: Int? = nil) async throws -> RenderedViewProbe<some View> {
        let template = try #require(library.controller.appState.config.customMeetingTemplates.first { $0.id == templateID })
        var state = TemplatesPageRenderState(selection: templateID, draft: MeetingTemplatesPageLogic.Draft(template: template))
        state.blocksMode = .blocks
        state.chosenBlockIndex = chosenBlockIndex
        let probe = RenderedViewProbe(
            TemplatesPage(appState: library.controller.appState, controller: library.controller)
                .environment(\.templatesPageRenderState, state),
            width: 1225, height: 900
        )
        await probe.settle(12)
        return probe
    }

    private func keyEvent(_ type: NSEvent.EventType, characters: String, keyCode: UInt16,
                          in window: NSWindow) throws -> NSEvent {
        try #require(NSEvent.keyEvent(
            with: type, location: .zero, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
            windowNumber: window.windowNumber, context: nil, characters: characters,
            charactersIgnoringModifiers: characters, isARepeat: false, keyCode: keyCode))
    }

    /// Opens the template at `name` by pressing its row in the standing list. The caret
    /// beside the name stands only where the list folds away.
    @MainActor
    private func chooseTemplateFromList<Content: View>(_ probe: RenderedViewProbe<Content>,
                                                       name: String) async throws {
        #expect(try #require(probe.node(label: name)).press())
        await probe.settle(12)
    }

    /// Starts a new draft from the template at `name` through Actions and Start from a
    /// starter, as the page bar offers it on a new draft.
    @MainActor
    private func startFromViaActions<Content: View>(_ probe: RenderedViewProbe<Content>,
                                                    name: String) async throws {
        let actions = try #require(probe.nodes.first {
            $0.label?.hasPrefix("Actions") == true && $0.role == NSAccessibility.Role.button.rawValue
        })
        #expect(actions.press())
        await probe.settle(12)
        let startFrom = try #require(probe.nodes.first {
            ($0.label ?? "").contains(TemplatesCopy.Page.startFromStarter)
        })
        #expect(startFrom.press())
        await probe.settle(12)
        // The panel row stands after the list row of the same name in the tree.
        let choice = try #require(probe.nodes.last { ($0.label ?? "") == name })
        #expect(choice.press())
        await probe.settle(12)
    }

    /// Puts marked text in an editor, as an input method does before it commits. At the end of the
    /// editor unless a location is given.
    @MainActor
    private func compose(_ marked: String, in editor: NSTextView, window: NSWindow, at location: Int? = nil) {
        #expect(window.makeFirstResponder(editor))
        editor.setMarkedText(marked, selectedRange: NSRange(location: marked.utf16.count, length: 0),
                             replacementRange: NSRange(location: location ?? editor.string.utf16.count, length: 0))
        #expect(editor.hasMarkedText())
    }

    /// Sends one key to an editor directly, as the layout tests do.
    @MainActor
    private func pressKey(_ characters: String, _ code: UInt16, in view: NSTextView) throws {
        view.keyDown(with: try #require(NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: [], timestamp: 0,
            windowNumber: view.window?.windowNumber ?? 0, context: nil, characters: characters,
            charactersIgnoringModifiers: characters, isARepeat: false, keyCode: code)))
    }

    /// The multi-line editors on screen under a view, in page order.
    @MainActor
    private func editors(in view: NSView?) -> [NSTextView] {
        guard let view, !view.isHidden else { return [] }
        // A kept face that is not shown stands in a view of no height and no opacity, so its
        // editors never count.
        if view.frame.height == 0, view !== view.window?.contentView { return [] }
        var ancestor: NSView? = view
        while let current = ancestor {
            if (current.layer?.opacity ?? 1) == 0 { return [] }
            ancestor = current.superview
        }
        return ((view as? NSTextView).map {
            $0.isEditable && !$0.isFieldEditor && $0.frame.height > 1 ? [$0] : []
        } ?? [])
            + view.subviews.flatMap { editors(in: $0) }
    }

    /// SwiftUI's accessibility nodes answer the enabled selector without declaring the protocol.
    @MainActor
    private func isEnabled(_ element: RenderedAccessibilityNode) -> Bool? {
        let selector = NSSelectorFromString("isAccessibilityEnabled")
        guard element.node.responds(to: selector) else { return nil }
        let method = unsafeBitCast(element.node.method(for: selector),
                                   to: (@convention(c) (AnyObject, Selector) -> Bool).self)
        return method(element.node, selector)
    }

    @MainActor
    private func pressEscape(in window: NSWindow) throws {
        try press("\u{1b}", keyCode: 53, in: window)
    }

    @MainActor
    private func press(_ characters: String, keyCode: UInt16, modifiers: NSEvent.ModifierFlags = [],
                       in window: NSWindow) throws {
        NSApp.sendEvent(try #require(NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: modifiers, timestamp: 0, windowNumber: window.windowNumber,
            context: nil, characters: characters, charactersIgnoringModifiers: characters, isARepeat: false,
            keyCode: keyCode
        )))
    }

    @MainActor
    private func templateLibrary() -> SampleLibrary {
        SampleLibrary.preview { library in
            library.controller.updateConfig {
                $0.customMeetingTemplates = [SampleLibrary.structuredTemplate]
                $0.defaultMeetingTemplateID = SampleLibrary.structuredTemplateID
            }
        }
    }

    @Test("Escape cancels the draft while the caret is in Instructions or Output layout, clean or changed",
          arguments: [0, 1], ["", "Fixture draft"])
    @MainActor
    func escapeCancelsFromTheEditors(editor: Int, name: String) async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft()
        draft.name = name
        let (probe, editors) = await draftProbe(library, draft: draft)
        defer { probe.close() }
        #expect(editors.count == 2)
        #expect(probe.window.makeFirstResponder(try #require(editors.dropFirst(editor).first)))
        #expect(TranscriberKeyRouting.focus(of: probe.window.firstResponder) == .multiLineEditor)
        #expect(probe.strings.contains { $0.hasPrefix(TemplatesCopy.cancel) })
        try pressEscape(in: probe.window)
        await probe.settle(12)
        #expect(!probe.strings.contains { $0.hasPrefix(TemplatesCopy.cancel) })
        #expect(probe.strings.contains(TemplatesCopy.Page.noSelectionTitle))
    }

    @Test("Escape in an editor keeps editing while the leave guard shows")
    @MainActor
    func escapeInAnEditorAnswersTheLeaveGuard() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.name += " edited"
        let (probe, editors) = await draftProbe(library, draft: draft, width: 740)
        defer { probe.close() }
        let newTemplate = probe.nodes.first {
            $0.label?.hasPrefix(TemplatesCopy.newTemplate) == true && $0.role == NSAccessibility.Role.button.rawValue
        }
        #expect(try #require(newTemplate).press())
        await probe.settle(12)
        #expect(probe.strings.contains(TemplatesCopy.Page.leaveDraftTitle))
        #expect(probe.window.makeFirstResponder(try #require(editors.first)))
        try pressEscape(in: probe.window)
        await probe.settle(12)
        #expect(!probe.strings.contains(TemplatesCopy.Page.leaveDraftTitle))
        #expect(probe.strings.contains { $0.contains("Unsaved") })
    }

    /// A changed saved template in one column with the leave guard open.
    @MainActor
    private func guardedProbe(_ library: SampleLibrary) async throws -> RenderedViewProbe<some View> {
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.name += " edited"
        let (probe, _) = await draftProbe(library, draft: draft, width: 740)
        let newTemplate = probe.nodes.first {
            $0.label?.hasPrefix(TemplatesCopy.newTemplate) == true && $0.role == NSAccessibility.Role.button.rawValue
        }
        #expect(try #require(newTemplate).press())
        await probe.settle(12)
        #expect(probe.strings.contains(TemplatesCopy.Page.leaveDraftTitle))
        return probe
    }

    @Test("Cancel under the leave guard keeps the draft as Escape does, and the next one discards it")
    @MainActor
    func cancelAnswersTheLeaveGuard() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let probe = try await guardedProbe(library)
        defer { probe.close() }
        #expect(try #require(probe.nodes.first { $0.label?.hasPrefix(TemplatesCopy.cancel) == true }).press())
        await probe.settle(12)
        #expect(!probe.strings.contains(TemplatesCopy.Page.leaveDraftTitle))
        #expect(probe.strings.contains { $0.contains("Unsaved") })
        #expect(try #require(probe.nodes.first { $0.label?.hasPrefix(TemplatesCopy.cancel) == true }).press())
        await probe.settle(12)
        #expect(!probe.strings.contains { $0.contains("Unsaved") })
    }

    @Test("Cancel in the Actions panel keeps a new draft under the leave guard, and the next one closes it")
    @MainActor
    func panelCancelAnswersTheLeaveGuard() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft()
        draft.name = "Fixture draft"
        let (probe, _) = await draftProbe(library, draft: draft, width: 740)
        defer { probe.close() }
        let newTemplate = probe.nodes.first {
            $0.label?.hasPrefix(TemplatesCopy.newTemplate) == true && $0.role == NSAccessibility.Role.button.rawValue
        }
        #expect(try #require(newTemplate).press())
        await probe.settle(12)
        #expect(probe.strings.contains(TemplatesCopy.Page.leaveDraftTitle))
        func panelCancel() async throws {
            #expect(try #require(probe.nodes.first { $0.label?.hasPrefix("Actions") == true && $0.role == NSAccessibility.Role.button.rawValue }).press())
            await probe.settle(12)
            // The header's Cancel comes first in the tree and names its key; the panel's row has none.
            let rows = probe.nodes.filter { $0.label?.hasPrefix(TemplatesCopy.cancel) == true && $0.role == NSAccessibility.Role.button.rawValue }
            #expect(rows.count == 2)
            #expect(try #require(rows.last).press())
            await probe.settle(12)
        }
        try await panelCancel()
        #expect(!probe.strings.contains(TemplatesCopy.Page.leaveDraftTitle))
        #expect(probe.strings.contains { $0.contains("Unsaved") })
        try await panelCancel()
        #expect(!probe.strings.contains { $0.contains("Unsaved") })
        #expect(probe.strings.contains(TemplatesCopy.Page.noSelectionTitle))
    }

    @Test("Saving under the leave guard closes the guard, from the button and from Command-S", arguments: [true, false])
    @MainActor
    func savingClosesTheLeaveGuard(withKey: Bool) async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let probe = try await guardedProbe(library)
        defer { probe.close() }
        if withKey {
            NSApp.sendEvent(try #require(NSEvent.keyEvent(
                with: .keyDown, location: .zero, modifierFlags: .command, timestamp: 0,
                windowNumber: probe.window.windowNumber, context: nil, characters: "s",
                charactersIgnoringModifiers: "s", isARepeat: false, keyCode: 1
            )))
        } else {
            #expect(try #require(probe.nodes.first { $0.label?.hasPrefix(TemplatesCopy.save) == true }).press())
        }
        await probe.settle(12)
        #expect(!probe.strings.contains(TemplatesCopy.Page.leaveDraftTitle))
        #expect(!probe.strings.contains { $0.contains("Unsaved") })
        let saved = library.controller.appState.config.customMeetingTemplates.first
        #expect(saved?.name == SampleLibrary.structuredTemplate.name + " edited")
    }

    @Test("Cancel puts the saved template back in place of the edited draft")
    @MainActor
    func discardingOnTheWayBackDiscards() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.name += " edited"
        let (probe, _) = await draftProbe(library, draft: draft, width: 740)
        defer { probe.close() }
        #expect(try #require(probe.nodes.first { $0.label?.hasPrefix(TemplatesCopy.cancel) == true }).press())
        await probe.settle(12)
        #expect(!probe.strings.contains(TemplatesCopy.Page.leaveDraftTitle))
        #expect(probe.strings.contains { $0.contains(SampleLibrary.structuredTemplate.name) })
        #expect(!probe.strings.contains { $0.contains("Unsaved") })
        #expect(library.controller.appState.config.customMeetingTemplates.first?.name == SampleLibrary.structuredTemplate.name)
    }

    @Test("In one column, closing a new draft with Escape or Cancel leaves the empty page", arguments: [true, false])
    @MainActor
    func closingANewDraftReturnsToTheNarrowList(withEscape: Bool) async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let (probe, _) = await draftProbe(library, draft: MeetingTemplatesPageLogic.Draft(), width: 740)
        defer { probe.close() }
        // The list stands beside the draft at this width, so its rows stand in for
        // the caret the folded list keeps at the smallest widths.
        #expect(probe.node(label: SampleLibrary.structuredTemplate.name) != nil)
        if withEscape {
            try pressEscape(in: probe.window)
        } else {
            #expect(try #require(probe.nodes.first { $0.label?.hasPrefix(TemplatesCopy.cancel) == true }).press())
        }
        await probe.settle(12)
        #expect(probe.strings.contains(TemplatesCopy.Page.noSelectionTitle))
        #expect(probe.node(label: TemplatesCopy.Page.chooseTemplate) != nil)
    }

    @Test("In one column, Escape on an unchanged template keeps it open and asks nothing")
    @MainActor
    func cancelLeavesAnUnchangedNarrowTemplate() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        let (probe, _) = await draftProbe(library, draft: draft, width: 740)
        defer { probe.close() }
        // A clean draft keeps no Cancel or Save bar, so Escape is the way out that
        // remains, and it leaves the unchanged template open without a question.
        #expect(probe.nodes.first { $0.label?.hasPrefix(TemplatesCopy.cancel) == true } == nil)
        try pressEscape(in: probe.window)
        await probe.settle(12)
        #expect(probe.strings.contains { $0.contains(SampleLibrary.structuredTemplate.name) })
        #expect(!probe.strings.contains { $0.contains("Unsaved") })
        #expect(!probe.strings.contains(TemplatesCopy.Page.leaveDraftTitle))
        #expect(!probe.strings.contains(TemplatesCopy.Page.noSelectionTitle))
    }

    @Test("A multi-line editor gives up Escape only where a page asks for it, and never while text is composed")
    func editorEscapeIsOptIn() {
        let keys = TemplatesEscapeOrder.editorShortcuts
        #expect(TranscriberKeyRouting.command(for: .escape, focus: .multiLineEditor, menuOwnsShortcut: false) == nil)
        #expect(TranscriberKeyRouting.command(for: .escape, focus: .multiLineEditor, menuOwnsShortcut: false,
                                              editorShortcuts: keys) == .escape)
        #expect(TranscriberKeyRouting.command(for: .escape, focus: .multiLineEditor, menuOwnsShortcut: false,
                                              hasMarkedText: true, editorShortcuts: keys) == nil)
        #expect(TranscriberKeyRouting.command(for: .returnKey, focus: .multiLineEditor, menuOwnsShortcut: false,
                                              editorShortcuts: keys) == nil)
    }

    @Test("Escape discards a dirty draft like the header Cancel and clears the Unsaved status")
    @MainActor
    func escapeDiscardsDirtyDraft() async throws {
        let library = SampleLibrary.preview { library in
            library.controller.updateConfig {
                $0.customMeetingTemplates = [SampleLibrary.structuredTemplate]
                $0.defaultMeetingTemplateID = SampleLibrary.structuredTemplateID
            }
        }
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft()
        draft.name = "Fixture draft"
        let probe = RenderedViewProbe(
            TemplatesPage(appState: library.controller.appState, controller: library.controller)
                .environment(\.templatesPageRenderState, TemplatesPageRenderState(draft: draft)),
            width: 1225, height: 800
        )
        await probe.settle()
        defer { probe.close() }
        let before = probe.strings.joined(separator: "\n")
        #expect(before.contains("Unsaved"))
        #expect(before.contains(TemplatesCopy.cancel))
        let escape = try #require(NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: [],
                                                   timestamp: 0, windowNumber: probe.window.windowNumber,
                                                   context: nil, characters: "\u{1b}",
                                                   charactersIgnoringModifiers: "\u{1b}", isARepeat: false,
                                                   keyCode: 53))
        NSApp.sendEvent(escape)
        await probe.settle(12)
        let after = probe.strings.joined(separator: "\n")
        #expect(!after.contains("Unsaved"))
        #expect(after.contains(TemplatesCopy.Page.noSelectionTitle))
    }

    @Test("Back restores focus to the selected list item")
    func backRestoresListFocus() {
        #expect(MeetingTemplatesPageLogic.focusAfterBack(selectedID: "custom-2", order: ["custom-1", "custom-2"]) == "custom-2")
        #expect(MeetingTemplatesPageLogic.focusAfterBack(selectedID: "gone", order: ["custom-1", "custom-2"]) == "custom-1")
        #expect(MeetingTemplatesPageLogic.focusAfterBack(selectedID: nil, order: ["custom-1"]) == "custom-1")
        #expect(MeetingTemplatesPageLogic.focusAfterBack(selectedID: nil, order: []) == nil)
    }

    @Test("The leave guard stands once under the bar")
    @MainActor
    func leaveGuardStandsOnce() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let probe = try await guardedProbe(library)
        defer { probe.close() }
        let titles = probe.nodes.filter {
            $0.role == NSAccessibility.Role.staticText.rawValue
                && ($0.label ?? $0.value ?? "").contains(TemplatesCopy.Page.leaveDraftTitle)
        }
        #expect(titles.count == 1)
    }

    @Test("A clean open draft follows its template when the stored copy changes")
    @MainActor
    func cleanDraftFollowsStoredTemplateChange() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let probe = try await blocksPageProbe(library, templateID: SampleLibrary.structuredTemplateID)
        defer { probe.close() }
        let old = try #require(editors(in: probe.window.contentView).first { $0.accessibilityLabel() == "Instructions" })
        #expect(old.string.contains(SampleLibrary.structuredTemplate.prompt))
        #expect(library.controller.updateCustomMeetingTemplate(
            id: SampleLibrary.structuredTemplateID, name: SampleLibrary.structuredTemplate.name,
            prompt: "Fresh words from the updated template.", icon: SampleLibrary.structuredTemplate.icon))
        await probe.settle(16)
        let updated = try #require(editors(in: probe.window.contentView).first { $0.accessibilityLabel() == "Instructions" })
        #expect(updated.string.contains("Fresh words from the updated template."))
    }

    @Test("Undo of a removed block keeps the words typed after the removal")
    @MainActor
    func undoRemovedBlockKeepsTypedWords() async throws {
        let template = CustomMeetingTemplate(
            id: "fixture-two-block-prompt",
            name: "Two block prompt",
            prompt: "Write a short update.\n\n## Summary\nWrite the overview.\n\n## Next steps\n- [ ] List each task.",
            icon: "doc.text.fill")
        let library = SampleLibrary.preview { library in
            library.controller.updateConfig {
                $0.customMeetingTemplates = [template]
                $0.defaultMeetingTemplateID = template.id
            }
        }
        defer { try? FileManager.default.removeItem(at: library.support) }
        let probe = try await blocksPageProbe(library, templateID: template.id, chosenBlockIndex: 0)
        defer { probe.close() }
        let remove = try #require(probe.nodes.first {
            $0.role == NSAccessibility.Role.button.rawValue && $0.label == "Remove block"
        })
        #expect(remove.press())
        await probe.settle(12)
        let instructions = try #require(editors(in: probe.window.contentView).first { $0.accessibilityLabel() == "Instructions" })
        #expect(probe.window.makeFirstResponder(instructions))
        instructions.setSelectedRange(NSRange(location: (instructions.string as NSString).length, length: 0))
        instructions.insertText(" Added later.", replacementRange: instructions.selectedRange())
        await probe.settle(12)
        let undo = try #require(probe.nodes.first {
            $0.role == NSAccessibility.Role.button.rawValue && $0.label == TemplatesCopy.Page.undo
        })
        #expect(undo.press())
        await probe.settle(12)
        let after = try #require(editors(in: probe.window.contentView).first { $0.accessibilityLabel() == "Instructions" })
        #expect(after.string.contains("Added later."))
        #expect(probe.nodes.contains { ($0.label ?? "").hasPrefix("Summary, ") })
        #expect(probe.nodes.contains { ($0.label ?? "").hasPrefix("Next steps, ") })
    }

    @Test("Each gap between blocks offers an Add a block here button")
    @MainActor
    func insertBetweenBlocksIsAccessible() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let probe = try await blocksPageProbe(library, templateID: SampleLibrary.structuredTemplateID)
        defer { probe.close() }
        let buttons = probe.nodes.filter {
            $0.role == NSAccessibility.Role.button.rawValue && $0.label == "Add a block here"
        }
        #expect(buttons.count == 2)
    }

    @Test("An insert control between blocks opens its menu from the keyboard")
    @MainActor
    func insertBetweenBlocksOpensFromKeyboard() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let probe = try await blocksPageProbe(library, templateID: SampleLibrary.structuredTemplateID)
        defer {
            probe.close()
            TranscriberMenuPanelHost.shared.close(notify: false)
        }
        let button = try #require(probe.node(label: "Add a block here"))
        #expect(button.role == NSAccessibility.Role.button.rawValue)
        probe.window.makeFirstResponder(probe.window.contentView)
        button.focus()
        await probe.settle(8, milliseconds: 25)
        #expect(probe.node(label: "Add a block here")?.isFocused == true)
        for type in [NSEvent.EventType.keyDown, .keyUp] {
            probe.window.sendEvent(try keyEvent(type, characters: "\r", keyCode: 36, in: probe.window))
        }
        await probe.settle(12)
        #expect(TranscriberMenuPanelHost.shared.window != nil)
    }

    @Test("Top of the note opens its editor with Return")
    @MainActor
    func topOfNoteOpensFromKeyboard() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let probe = try await blocksPageProbe(library, templateID: SampleLibrary.structuredTemplateID)
        defer { probe.close() }
        let control = try #require(probe.node(label: "Top of the note"))
        probe.window.makeFirstResponder(probe.window.contentView)
        control.focus()
        await probe.settle(8, milliseconds: 25)
        #expect(probe.node(label: "Top of the note")?.isFocused == true)
        for type in [NSEvent.EventType.keyDown, .keyUp] {
            probe.window.sendEvent(try keyEvent(type, characters: "\r", keyCode: 36, in: probe.window))
        }
        await probe.settle(12, milliseconds: 25)
        let editor = try #require(editors(in: probe.window.contentView).first { $0.accessibilityLabel() == "Top of the note" })
        #expect(probe.window.firstResponder === editor)
    }

    @Test("Top of the note opens its editor from the VoiceOver action")
    @MainActor
    func topOfNoteOpensFromVoiceOver() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let probe = try await blocksPageProbe(library, templateID: SampleLibrary.structuredTemplateID)
        defer { probe.close() }
        let control = try #require(probe.node(label: "Top of the note"))
        #expect(control.press())
        await probe.settle(12, milliseconds: 25)
        let editor = try #require(editors(in: probe.window.contentView).first { $0.accessibilityLabel() == "Top of the note" })
        #expect(probe.window.firstResponder === editor)
    }

    @Test("A wide leave guard stands its buttons on the first line of its text")
    @MainActor
    func leaveGuardButtonsStandOnTheFirstLine() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.name += " edited"
        let (probe, _) = await draftProbe(library, draft: draft)
        defer { probe.close() }
        let newTemplate = probe.nodes.first {
            $0.label?.hasPrefix(TemplatesCopy.newTemplate) == true && $0.role == NSAccessibility.Role.button.rawValue
        }
        #expect(try #require(newTemplate).press())
        await probe.settle(12)
        // The banner itself carries the same words, so the line of text is asked for by its role.
        let title = try #require(probe.nodes.first {
            $0.role == NSAccessibility.Role.staticText.rawValue && $0.text.contains(TemplatesCopy.Page.leaveDraftTitle)
        })
        let keep = try #require(probe.node(label: TemplatesCopy.Page.keepEditing))
        #expect(abs(keep.frame.midY - title.frame.midY) < 4, "\(keep.frame) against \(title.frame)")
    }

    @Test("Leaving a dirty draft in one column shows the inline leave guard before discarding changes")
    @MainActor
    func backGuardsUnsavedChanges() async throws {
        let library = SampleLibrary.preview { library in
            library.controller.updateConfig {
                $0.customMeetingTemplates = [SampleLibrary.structuredTemplate]
                $0.defaultMeetingTemplateID = SampleLibrary.structuredTemplateID
            }
        }
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.name += " edited"
        let state = TemplatesPageRenderState(selection: SampleLibrary.structuredTemplateID, draft: draft)
        let probe = RenderedViewProbe(
            TemplatesPage(appState: library.controller.appState, controller: library.controller)
                .environment(\.templatesPageRenderState, state),
            width: 740, height: 900
        )
        await probe.settle()
        defer { probe.close() }
        let newTemplate = probe.nodes.first {
            $0.label?.hasPrefix(TemplatesCopy.newTemplate) == true && $0.role == NSAccessibility.Role.button.rawValue
        }
        #expect(try #require(newTemplate).press())
        await probe.settle(12)
        let text = probe.strings.joined(separator: "\n")
        #expect(text.contains(TemplatesCopy.Page.leaveDraftTitle))
        #expect(text.contains(MeetingTemplatesPageLogic.leavePrompt(destination: TemplatesCopy.Page.destinationNewTemplate)))
        #expect(text.contains(TemplatesCopy.Page.keepEditing))
        // The list stands beside the draft at this width, with its rows in reach.
        #expect(probe.node(label: SampleLibrary.structuredTemplate.name) != nil)
        #expect(try #require(probe.node(label: TemplatesCopy.Page.discardChanges)).press())
        await probe.settle(12)
        #expect(!probe.strings.contains(TemplatesCopy.Page.leaveDraftTitle))
        #expect(probe.strings.contains { $0.contains("Untitled template") })
    }

    @Test("Instructions-only templates name the sections the model can fill before conversion")
    func instructionsOnlyNamesFillableSectionsBeforeConversion() {
        #expect(MeetingTemplatesPageLogic.modelFilledTitles == ["Summary", "Action items", "Decisions"])
        let note = MeetingTemplatesPageLogic.headingHelperNote(headingCount: 6, withoutPlaceholder: 3)
        #expect(note.rest.hasSuffix(TemplatesCopy.Page.keepInstructionsNoteEnding))
        let prompt = "## Fixture Summary\n### Action Items\n### Discussion Points\n### Decisions Made\n### Quotes"
        #expect(MeetingTemplatesPageLogic.promptHeadings(prompt).count > 0)
        #expect(MeetingTemplatesPageLogic.sectionsWithoutModelPlaceholder(prompt) >= 0)
    }

    @Test("Auto and the other starters wear lock and Read-only by the name, with no notice under the bar")
    @MainActor
    func autoFallbackExplainedOnce() async throws {
        #expect(!MeetingTemplatesPageLogic.autoNote.lead.isEmpty)
        let library = SampleLibrary.preview()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let auto = RenderedViewProbe(
            TemplatesPage(appState: library.controller.appState, controller: library.controller)
                .environment(\.templatesPageRenderState, TemplatesPageRenderState(selection: MeetingTemplates.autoID)),
            width: 1225, height: 800
        )
        await auto.settle()
        defer { auto.close() }
        let autoText = auto.strings.joined(separator: "\n")
        // The notice under the bar stands down. Its read-only cue stands by the name
        // once, and the fallback words stand in no notice on the page.
        #expect(autoText.components(separatedBy: TemplatesCopy.Page.readOnly).count == 2)
        #expect(!autoText.contains(MeetingTemplatesPageLogic.autoNote.lead))
        #expect(!autoText.contains(TemplatesCopy.Page.autoRest))
        let builtin = RenderedViewProbe(
            TemplatesPage(appState: library.controller.appState, controller: library.controller)
                .environment(\.templatesPageRenderState,
                             TemplatesPageRenderState(selection: MeetingTemplates.builtIns[0].id)),
            width: 1225, height: 800
        )
        await builtin.settle()
        defer { builtin.close() }
        let builtinText = builtin.strings.joined(separator: "\n")
        #expect(builtinText.components(separatedBy: TemplatesCopy.Page.readOnly).count == 2)
        #expect(!builtinText.contains(MeetingTemplatesPageLogic.autoNote.lead))
    }

    @Test("A starter's main action is to duplicate it")
    func starterMainActionDuplicates() {
        #expect(MeetingTemplatesPageLogic.primaryAction(hasDraft: false, isNewDraft: false, isDirty: false,
                                                       starterSelected: true) == .duplicate)
        #expect(MeetingTemplatesPageLogic.PrimaryAction.duplicate.title == TemplatesCopy.Page.duplicateToEdit)
    }

    // Guards the same sentence in the well and under it, and two grey lines at once.
    @Test("One line at a time stands under the layout, and none under an empty one")
    func oneCaptionUnderTheLayout() {
        #expect(MeetingTemplatesPageLogic.layoutCaption(nil) == nil)
        #expect(MeetingTemplatesPageLogic.layoutCaption("## Notes") == TemplatesCopy.Page.noPlaceholdersNote)
        #expect(MeetingTemplatesPageLogic.layoutCaption("## Notes\n{{summary}}")
            == MeetingTemplatesPageLogic.layoutFootnote)
    }

    @Test("Auto and the other starters speak through one notice, each in its own words")
    func startersShareOneNotice() {
        #expect(MeetingTemplatesPageLogic.openStarterNotice(isAuto: true).title == MeetingTemplatesPageLogic.autoNote.lead)
        #expect(MeetingTemplatesPageLogic.openStarterNotice(isAuto: false).title == TemplatesCopy.Page.starterNoticeTitle)
        #expect(MeetingTemplatesPageLogic.importTitle(isImporting: true) == TemplatesCopy.importing)
    }

    // Guards the list row: the name stands over its block count, and a voice hears
    // the count and the default mark in the row value. The page bar keeps the name
    // alone, since the list took the count's place.
    @Test("The list row reads its block count under its name")
    @MainActor
    func firstRowsShareOneLine() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let (probe, _) = await draftProbe(library, draft: .init(template: SampleLibrary.structuredTemplate),
                                          width: 1440)
        defer { probe.close() }
        let row = try #require(probe.nodes.first {
            $0.label == SampleLibrary.structuredTemplate.name
                && ($0.value ?? "").contains("3 blocks")
        })
        #expect(row.value?.contains(TemplatesCopy.Page.defaultForNewMeetings) == true)
        let name = try #require(probe.node(containing: TemplatesCopy.templateName))
        #expect(row.frame.minX < name.frame.minX)
    }

    @Test("The list beside the editor is the fluid side column at every zoom")
    func listColumnIsTheSideColumn() {
        for factor in [CGFloat(1), 1.5, 2] {
            for width in [CGFloat(900), 1028, 1243, 2400] {
                let columns = MeetingTemplatesPageLogic.columns(pageWidth: width * factor, singleColumn: false,
                                                                factor: factor)
                #expect(columns.listWidth
                    == TranscriberFluidLength.sideColumn.points(width: width * factor, factor: factor))
            }
        }
        #expect(TranscriberTheme.metrics.editorColumnMaxWidth == 760 * TranscriberTheme.zoom.factor)
    }

    @Test("In a pane of 278 points no part of an open draft stands outside it")
    @MainActor
    func narrowestPaneHoldsThePage() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.name = "Quarterly planning and retrospective review for the whole product team"
        draft.skeleton += "\n{{owner}}"
        let (probe, _) = await draftProbe(library, draft: draft, width: 278)
        defer { probe.close() }
        let pane = probe.window.frame
        // The list is folded behind its name at this width, so New template stands in
        // that menu instead of as a button in the pane.
        var parts = [TemplatesCopy.Page.chooseTemplate, "Text", TemplatesCopy.Page.insertPlaceholder,
                     MeetingTemplatesPageLogic.defaultSwitchTitle].map { label in (label, probe.node(label: label)) }
        parts.append((TemplatesCopy.templateName, probe.node(containing: TemplatesCopy.templateName)))
        parts += [TemplatesCopy.cancel, TemplatesCopy.save, "Actions"].map { word in
            (word, probe.nodes.first { $0.label?.hasPrefix(word) == true })
        }
        for (name, part) in parts {
            let node = try #require(part, "\(name) is not drawn")
            #expect(node.frame.minX >= pane.minX - 1 && node.frame.maxX <= pane.maxX + 1,
                    "\(name) stands at \(node.frame) in \(pane)")
        }
    }

    @Test("The bar names the draft only where the name fits, and keeps Editing beside a clean one")
    func barNameFitsThePane() {
        let long = "Quarterly planning and retrospective review for the whole product team"
        func context(_ name: String, width: CGFloat, isDirty: Bool) -> String? {
            MeetingTemplatesPageLogic.barContext(name: name, paneWidth: width, isDirty: isDirty, errorCount: 1)
        }
        #expect(context("Weekly", width: 1225, isDirty: true) == "Weekly")
        #expect(context(long, width: 278, isDirty: true) == nil)
        #expect(context(long, width: 278, isDirty: false) == "")
        #expect(context("  ", width: 278, isDirty: false) == nil)
        // A pane that is not measured yet takes the name.
        #expect(context(long, width: 0, isDirty: true) == long)
    }

    @Test("One column with no custom template invites the first one", arguments: [CGFloat(900), 420])
    @MainActor
    func emptyOneColumnInvites(height: CGFloat) async throws {
        let library = SampleLibrary.preview { library in
            library.controller.updateConfig { $0.customMeetingTemplates = [] }
        }
        defer { try? FileManager.default.removeItem(at: library.support) }
        let probe = RenderedViewProbe(
            TemplatesPage(appState: library.controller.appState, controller: library.controller,
                          draftKeeper: TemplatesDraftKeeper()),
            width: 763, height: height
        )
        await probe.settle(12)
        defer { probe.close() }
        // The page opens on its default starter. Closing a new draft leaves the
        // empty page, which invites the first template in one column.
        let newTemplate = try #require(probe.nodes.first {
            $0.label == TemplatesCopy.newTemplate && $0.role == NSAccessibility.Role.button.rawValue
        })
        #expect(newTemplate.press())
        await probe.settle(12)
        try pressEscape(in: probe.window)
        await probe.settle(12)
        let title = try #require(probe.node(containing: MeetingTemplatesPageLogic.firstTemplate.title))
        #expect(title.frame.minY >= probe.window.frame.minY)
        #expect(probe.node(label: TemplatesCopy.Page.chooseTemplate) != nil)
    }

    @Test("Import stands in Actions and the templates in the standing list")
    @MainActor
    func listHeadKeepsItsName() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        defer { TranscriberMenuPanelHost.shared.close(notify: false) }
        let (probe, _) = await draftProbe(library, draft: .init(template: SampleLibrary.structuredTemplate),
                                          width: 1440)
        defer { probe.close() }
        #expect(probe.node(label: TemplatesCopy.importEllipsis) == nil)
        // The templates stand as rows in the list, and the default one carries its
        // mark in its row value. No caret beside the name stands at this width.
        #expect(probe.node(label: TemplatesCopy.Page.chooseTemplate) == nil)
        #expect(probe.nodes.contains {
            $0.label == SampleLibrary.structuredTemplate.name
                && $0.value?.contains(TemplatesCopy.Page.defaultForNewMeetings) == true
        })
        let actions = try #require(probe.nodes.first {
            $0.label?.hasPrefix("Actions") == true && $0.role == NSAccessibility.Role.button.rawValue
        })
        #expect(actions.press())
        await probe.settle(12)
        #expect(probe.strings.contains { $0.contains(TemplatesCopy.Page.importTemplatesAction) })
    }

    @Test("A layout drawn as a document numbers its blocks by their source lines")
    func blocksStartOnTheirSourceLines() {
        let layout = "# {{title}}\n\nDate: {{date}}\nAttendees: {{attendees}}\n\n## Summary\n{{summary}}\n"
        let document = NotesBlockDocument.parse(layout)
        let sources = document.blocks.map { $0.serializedSource(lineEnding: document.lineEnding) }
        let starts = TranscriberLineNumberedEditorLogic.startLines(prefix: document.prefix, parts: sources,
                                                                   gaps: document.gaps)
        #expect(starts.first == 1)
        #expect(starts == starts.sorted())
        for (start, source) in zip(starts, sources) {
            let line = TranscriberLineNumberedEditorLogic.line(at: start, in: layout) ?? ""
            #expect(source.hasPrefix(line), "line \(start) is \(line) for \(source)")
        }
        #expect(TranscriberLineNumberedEditorLogic.startLines(prefix: "", parts: ["a\r\n", "b"], gaps: ["\r\n"])
            == [1, 3])
    }

    @Test("Written layout numbers keep the middle of their own line")
    func writtenLayoutNumbersKeepTheirOwnMiddle() {
        typealias Row = TemplateLayoutLineNumberLogic.Row
        let found = [Row(id: 1, middle: 10), Row(id: 2, middle: 15), Row(id: 4, middle: 50)]
        let rows = TemplateLayoutLineNumberLogic.rows(
            found: found,
            written: ["A", "{{owner}}", "", "B"],
            linePitch: 20,
            trailingEmptyLine: false)
        // The crowded second number keeps its own middle, five points under the first. The blank
        // third line takes no number, since a full pitch fits over it but not under it.
        #expect(rows == [Row(id: 1, middle: 10), Row(id: 2, middle: 15), Row(id: 4, middle: 50)])
    }

    @Test("Blank layout numbers inserted in a wide gap crowd neither neighbour")
    func insertedBlankNumbersCrowdNeitherNeighbour() {
        typealias Row = TemplateLayoutLineNumberLogic.Row
        let found = [Row(id: 1, middle: 10), Row(id: 5, middle: 95)]
        let rows = TemplateLayoutLineNumberLogic.rows(
            found: found,
            written: ["A", "", "", "", "B"],
            linePitch: 20,
            trailingEmptyLine: false)
        #expect(rows.map(\.id) == [1, 2, 3, 4, 5])
        for (placed, next) in zip(rows, rows.dropFirst()) {
            #expect(next.middle - placed.middle >= 20)
        }
    }

    @Test("A blank layout line in a tight gap takes no number")
    func blankLayoutLineInATightGapTakesNoNumber() {
        typealias Row = TemplateLayoutLineNumberLogic.Row
        // The gap holds less than two pitches, as a heading over a paragraph does: a full pitch
        // fits over the blank second line but not under it, so it takes no number, and the
        // written third line keeps its own middle.
        let found = [Row(id: 1, middle: 10), Row(id: 3, middle: 44)]
        let rows = TemplateLayoutLineNumberLogic.rows(
            found: found,
            written: ["A", "", "B"],
            linePitch: 20,
            trailingEmptyLine: false)
        #expect(rows == [Row(id: 1, middle: 10), Row(id: 3, middle: 44)])
    }

    @Test("A whitespace last layout line takes no number without a final newline")
    func whitespaceLastLineTakesNoNumber() {
        typealias Row = TemplateLayoutLineNumberLogic.Row
        let found = [Row(id: 1, middle: 10), Row(id: 3, middle: 50), Row(id: 4, middle: 70)]
        let rows = TemplateLayoutLineNumberLogic.rows(
            found: found,
            written: ["A", "", "B", "   "],
            linePitch: 20,
            trailingEmptyLine: true)
        #expect(rows.map(\.id) == [1, 2, 3])
        #expect(rows.map(\.middle) == [10, 30, 50])
    }

    @Test("Blank layout numbers share a gap only when every interval has a full line pitch")
    func blankLayoutNumbersShareEnoughRoom() {
        typealias Row = TemplateLayoutLineNumberLogic.Row
        let found = [Row(id: 1, middle: 10), Row(id: 4, middle: 70)]
        let rows = TemplateLayoutLineNumberLogic.rows(
            found: found,
            written: ["A", "", "", "B"],
            linePitch: 20,
            trailingEmptyLine: false)
        #expect(rows.map(\.id) == [1, 2, 3, 4])
        #expect(rows.map(\.middle) == [10, 30, 50, 70])
    }

    @Test("The trailing empty layout line takes no number")
    func trailingEmptyLayoutLineTakesNoNumber() {
        typealias Row = TemplateLayoutLineNumberLogic.Row
        let found = [Row(id: 1, middle: 10), Row(id: 3, middle: 50), Row(id: 4, middle: 70)]
        let rows = TemplateLayoutLineNumberLogic.rows(
            found: found,
            written: ["A", "", "B", ""],
            linePitch: 20,
            trailingEmptyLine: true)
        #expect(rows.map(\.id) == [1, 2, 3])
        #expect(rows.map(\.middle) == [10, 30, 50])
        let withoutEmptyRow = TemplateLayoutLineNumberLogic.rows(
            found: Array(found.prefix(2)),
            written: ["A", "", "B", ""],
            linePitch: 20,
            trailingEmptyLine: true)
        #expect(withoutEmptyRow.map(\.id) == [1, 2, 3])
        #expect(withoutEmptyRow.map(\.middle) == [10, 30, 50])
    }

    // Guards each layout number against its own line in a hosted editor: a first line and a
    // later line in its block read their middles from two spaces, and the room above the first
    // line counts once in the space both stand in.
    @Test("Each layout number stands on the middle of its own line in the hosted editor")
    @MainActor
    func layoutNumbersStandOnTheirLines() async throws {
        let layout = SampleLibrary.structuredTemplate.skeleton ?? ""
        let handle = NotesEditorHandle()
        let probe = RenderedViewProbe(
            TemplateLayoutBox(text: layout, documentID: "fixture-layout-numbers", handle: handle, menuArea: .zero)
                .frame(maxHeight: .infinity, alignment: .top),
            width: 1000, height: 800)
        await probe.settle(12)
        defer { probe.close() }
        let session = try #require(handle.session)
        let controller = session.controller
        controller.textView.layoutSubtreeIfNeeded()
        controller.measureBlockFrames()
        let rows = TemplateLayoutLineNumbers(session: session, errorLine: nil, width: 20).rows
        // The display place of each source line, walked block by block as the editor shows it.
        let document = controller.document
        let sources = document.blocks.map { $0.serializedSource(lineEnding: document.lineEnding) }
        let starts = TranscriberLineNumberedEditorLogic.startLines(prefix: document.prefix, parts: sources,
                                                                   gaps: document.gaps)
        let shown = controller.textView.string as NSString
        var place: [Int: Int] = [:]
        for (index, block) in document.blocks.enumerated() {
            guard let range = controller.displayRange(for: block.id), range.length > 0,
                  NSMaxRange(range) <= shown.length else { continue }
            let lines = shown.substring(with: range).trimmingCharacters(in: .newlines)
                .split(omittingEmptySubsequences: false, whereSeparator: \.isNewline)
            var location = range.location
            for (offset, line) in lines.enumerated() {
                place[starts[index] + offset] = location
                location += line.utf16.count + 1
            }
        }
        let written = layout.components(separatedBy: "\n")
        #expect(written.last?.isEmpty == true)
        for row in rows where written.indices.contains(row.id - 1)
            && !written[row.id - 1].allSatisfy(\.isWhitespace) {
            let location = try #require(place[row.id], "no place for line \(row.id)")
            let frame = try #require(controller.frame(of: NSRange(location: location, length: 1)),
                                     "no frame for line \(row.id)")
            let lineMiddle = controller.textView.convert(frame, to: controller.scrollView).midY
            #expect(abs(row.middle - lineMiddle) <= 1, "line \(row.id) number \(row.middle) line \(lineMiddle)")
        }
        // Every written line carries a number, and the trailing empty line carries none.
        for (index, line) in written.enumerated() where !line.allSatisfy(\.isWhitespace) {
            #expect(rows.contains { $0.id == index + 1 }, "line \(index + 1) has no number")
        }
        #expect(!rows.contains { $0.id == written.count })
    }

    /// Guards against layout numbers read from the squeezed source lines of drawn blocks, a
    /// bar New template that rests quiet beside the filled invitation, an Actions trigger that
    /// keeps its resting face while its panel stands open, and a layout heading that stands
    /// over a cut well in a short window.
    @Test("The layout numbers, the bar and its heading use the repaired wiring")
    func layoutPageWiringUsesTheRepairedRules() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        let view = try String(contentsOf: root.appendingPathComponent("native/sources/native-app/meeting-templates-view.swift"),
                              encoding: .utf8)
        #expect(view.contains("controller.firstLineMiddle(block.id)"))
        #expect(!view.contains("controller.blockFirstLines[block.id]"))
        #expect(view.contains("frame.midY - scrolledPast"))
        #expect(view.contains(".offset(y: row.middle - height / 2)"))
        #expect(!view.contains("topInset + row.middle"))
        #expect(view.contains("trailingEmptyLine: written.last?.allSatisfy(\\.isWhitespace) ?? false"))
        #expect(view.contains("primaryProminence: invitesFirstTemplate ? .filled : .quiet"))
        #expect(view.contains("actionsOpen: panel.isOpen"))
        #expect(view.contains(".modifier(SidebarWholeRow(room: TranscriberTheme.spacing12"))
        #expect(view.contains("rem(NotesEditorMetrics.documentTopGap) + TranscriberLineNumberedEditor.linePitch"))
        let settings = try String(contentsOf: root.appendingPathComponent("native/sources/native-app/settings-page.swift"),
                                  encoding: .utf8)
        #expect(settings.contains("actionsOpen: panel.isOpen"))
    }

    @Test("The formatting bar of a layout stands over a selection from the second line on, and under the first")
    func layoutBarSparesTheNextLine() {
        let first = CGRect(x: 0, y: 4, width: 80, height: 20)
        let second = CGRect(x: 0, y: 30, width: 80, height: 20)
        let third = CGRect(x: 0, y: 56, width: 80, height: 20)
        let gap = NotesEditorMetrics.documentTopGap
        #expect(NotesEditorLayout.barTop(selection: first, topGap: gap, nextRow: second) >= second.maxY)
        let over = NotesEditorLayout.barTop(selection: second, topGap: gap, nextRow: third)
        #expect(over + rem(NotesEditorMetrics.toolbarHeight) <= second.minY)
    }

    @Test("Two headings with one the model fills name the other one without a count")
    func headingNoteNamesTheOtherSection() {
        let prompt = "## Lantern Budget\nKeep each point short.\n\n### Path Decision\nSay who decided."
        #expect(MeetingTemplatesPageLogic.promptHeadingOutline(prompt).count == 2)
        let without = MeetingTemplatesPageLogic.sectionsWithoutModelPlaceholder(prompt)
        #expect(without == 1)
    }

    @Test("The import notice counts what the import did")
    func importNoticeCountsTheResult() {
        #expect(TranscriberController.importSummary(added: 1, updated: 1, skipped: 0)
            == "Imported 1 new, updated 1, skipped 0 templates.")
    }

    @Test("A sample task with an owner and no date keeps no date column")
    @MainActor
    func ownerWithoutADateHugsItsName() {
        #expect(TranscriberSampleNotesPreview.hugsOwner(.init(title: "Task", owner: "Nila Venn", due: nil)))
        #expect(!TranscriberSampleNotesPreview.hugsOwner(.init(title: "Task", owner: "Nila Venn", due: "17 Oct")))
        #expect(!TranscriberSampleNotesPreview.hugsOwner(.init(title: "Task", owner: nil, due: nil)))
    }

    @Test("A scroll bar that always shows stands beside the rows of the list, never on a plate")
    func listScrollBarStandsInTheMargin() {
        let margin = TranscriberPageGrid.sideListInset
        let bar: CGFloat = 16
        let width: CGFloat = 260
        let content = MeetingTemplatesPageLogic.scrollContentWidth(width, margin: margin, scrollerRoom: bar)
        // The scroll view ends a margin beyond the column's content, and the bar lies at its end.
        #expect(width + margin - bar >= content)
    }
}

extension MeetingTemplatesPageTests {

    /// A host that takes the Templates page away and back, as a sidebar row, a Command-K row, a
    /// notice or a closed window does: the page leaves the tree and is built again on return.
    @MainActor
    @Observable
    fileprivate final class PageAwayModel {
        var showsPage = true
    }

    private struct PageAwayHost: View {
        let library: SampleLibrary
        let keeper: TemplatesDraftKeeper
        let model: PageAwayModel

        var body: some View {
            if model.showsPage {
                TemplatesPage(appState: library.controller.appState, controller: library.controller,
                              draftKeeper: keeper)
            } else {
                Text("Another page")
            }
        }
    }

    @Test("A delayed handoff reaches the text editor only while it is the shown editor of the draft")
    func delayedHandoffReachesOnlyTheShownTextEditor() {
        let captured = UUID()
        #expect(MeetingTemplatesPageLogic.mayReachShownTextEditor(capturedDocumentID: captured,
                                                                  draftDocumentID: captured,
                                                                  hasDraft: true, showsRawEditor: true))
        #expect(!MeetingTemplatesPageLogic.mayReachShownTextEditor(capturedDocumentID: captured,
                                                                   draftDocumentID: captured,
                                                                   hasDraft: true, showsRawEditor: false))
        #expect(!MeetingTemplatesPageLogic.mayReachShownTextEditor(capturedDocumentID: captured,
                                                                   draftDocumentID: UUID(),
                                                                   hasDraft: true, showsRawEditor: true))
        #expect(!MeetingTemplatesPageLogic.mayReachShownTextEditor(capturedDocumentID: captured,
                                                                   draftDocumentID: captured,
                                                                   hasDraft: false, showsRawEditor: true))
    }

    // Guards a Remove line that applied the range the notice was drawn with: a composition before
    // the error shifted it, and the repair cut into the composed text and the placeholder.
    @Test("Remove line reads the error afresh once a composition lands before or after it",
          arguments: [false, true], [false, true])
    @MainActor
    func removeLineReadsTheErrorAnewAfterAComposition(asText: Bool, beforeError: Bool) async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.skeleton = "{{owner}}\nKeep"
        let (probe, editors) = await draftProbe(library, draft: draft, showsRawLayout: asText)
        defer { probe.close() }
        let layout = try #require(editors.last)
        compose("にほん", in: layout, window: probe.window, at: beforeError ? 0 : nil)
        #expect(try #require(probe.node(label: MeetingTemplatesPageLogic.removeLineTitle)).press())
        await probe.settle(12)
        let shown = try #require(self.editors(in: probe.window.contentView).last)
        #expect(shown.string == (beforeError ? "にほん\nKeep" : "Keepにほん"))
    }

    // Guards a Create layout from headings that used the instructions as the callout was drawn
    // with: a composition that added a heading was flushed first and never reached the layout.
    @Test("Create layout from headings reads the instructions once the composition has landed")
    @MainActor
    func createLayoutReadsTheFlushedInstructions() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.prompt = "## Summary\nKeep it short."
        draft.skeleton = ""
        let (probe, editors) = await draftProbe(library, draft: draft)
        defer { probe.close() }
        let instructions = try #require(editors.first { $0.string == draft.prompt })
        compose("\n## Next steps", in: instructions, window: probe.window)
        #expect(try #require(probe.node(label: TemplatesCopy.Page.createLayoutFromHeadings)).press())
        await probe.settle(12)
        let flushed = "## Summary\nKeep it short.\n## Next steps"
        let made = try #require(MeetingTemplatesPageLogic.skeletonFromPromptHeadings(flushed))
        #expect(try #require(probe.node(label: MeetingTemplatesPageLogic.showAsTextTitle)).press())
        await probe.settle(12)
        let shown = try #require(self.editors(in: probe.window.contentView).last)
        #expect(shown.string == made)
    }

    // Guards a Show as text that left the keyboard inside the hidden document editor, where
    // typing and Return edited text nobody could see.
    @Test("The link field closes with Escape, and Show as text hands the keyboard to the text editor")
    @MainActor
    func showAsTextAfterTheLinkFieldHandsOverTheKeyboard() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.skeleton = "Owner list"
        let (probe, editors) = await draftProbe(library, draft: draft)
        defer { probe.close() }
        let document = try #require(editors.last as? NotesEditorTextView)
        #expect(probe.window.makeFirstResponder(document))
        document.setSelectedRange(NSRange(location: 0, length: 5))
        try press("k", keyCode: 40, modifiers: .command, in: probe.window)
        await probe.settle(12)
        #expect(probe.node(label: NotesCopy.Editor.applyLink) != nil)
        // The link field owns the keys and the clicks while it is open, so nobody reaches the
        // button behind it before Escape closed it.
        #expect(probe.node(label: MeetingTemplatesPageLogic.showAsTextTitle) == nil)
        try press("\u{1B}", keyCode: 53, in: probe.window)
        await probe.settle(12)
        #expect(probe.node(label: NotesCopy.Editor.applyLink) == nil)
        #expect(probe.window.firstResponder === document)
        #expect(try #require(probe.node(label: MeetingTemplatesPageLogic.showAsTextTitle)).press())
        await probe.settle(12)
        let text = try #require(self.editors(in: probe.window.contentView).last)
        #expect(probe.window.firstResponder === text)
        // A window that is not the key one hands no letters on, so the letter goes in at the editor
        // that holds the keyboard.
        text.insertText("x", replacementRange: NSRange(location: 0, length: 0))
        await probe.settle(12)
        #expect(text.string == "xOwner list")
        #expect(try #require(probe.node(label: MeetingTemplatesPageLogic.showAsDocumentTitle)).press())
        await probe.settle(12)
        let back = try #require(self.editors(in: probe.window.contentView).last as? NotesEditorTextView)
        #expect(back.string == "xOwner list")
    }

    // Guards a Show as document after Cancel that scheduled its focus handoff on the nil session
    // captured before the state change, so no editor ever got the keyboard back.
    @Test("Cancel in text mode unmounts the document editor, and Show as document gives it the keyboard")
    @MainActor
    func cancelInTextModeThenShowAsDocumentGivesTheKeyboardBack() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        let (probe, _) = await draftProbe(library, draft: draft)
        defer { probe.close() }
        #expect(try #require(probe.node(label: MeetingTemplatesPageLogic.showAsTextTitle)).press())
        await probe.settle(12)
        let text = try #require(self.editors(in: probe.window.contentView).last)
        #expect(probe.window.makeFirstResponder(text))
        text.insertText("Mine", replacementRange: NSRange(location: 0, length: 0))
        await probe.settle(12)
        #expect(try #require(probe.nodes.first { $0.label?.hasPrefix(TemplatesCopy.cancel) == true }).press())
        await probe.settle(12)
        #expect(try #require(probe.node(label: MeetingTemplatesPageLogic.showAsDocumentTitle)).press())
        await probe.settle(20)
        let document = try #require(self.editors(in: probe.window.contentView).last as? NotesEditorTextView)
        #expect(probe.window.firstResponder === document)
    }

    // Guards a Go to error that did nothing for a diagnostic with no broken token, such as a
    // layout over the size limit: the caret stayed where it was and the page never scrolled.
    @Test("Go to error moves the caret for a layout over the size limit, which names no token")
    @MainActor
    func goToErrorMovesTheCaretForALayoutOverTheSizeLimit() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate)
        draft.skeleton = String(repeating: "Line\n", count: 4000)
        let (probe, editors) = await draftProbe(library, draft: draft)
        defer { probe.close() }
        let document = try #require(editors.last as? NotesEditorTextView)
        #expect(probe.window.makeFirstResponder(document))
        document.setSelectedRange(NSRange(location: document.string.utf16.count, length: 0))
        #expect(try #require(probe.node(label: "1 error, go to the first problem")).press())
        await probe.settle(20)
        #expect(probe.window.firstResponder === document)
        #expect(document.selectedRange() == NSRange(location: 0, length: 0))
    }

    // Guards the new document identity a starter starts with: with the same bytes in the same
    // editor kind, only a fresh editor can keep the replaced text out of Undo.
    @Test("Start from a starter with the same layout still starts an empty undo history")
    @MainActor
    func startingFromTheSameLayoutForgetsTheReplacedText() async throws {
        let skeleton = "## Notes\nOwner: {{date}}"
        let library = SampleLibrary.preview { library in
            library.controller.updateConfig {
                $0.customMeetingTemplates = [
                    SampleLibrary.structuredTemplate,
                    CustomMeetingTemplate(id: "fixture-same-skeleton", name: "Same skeleton",
                                          prompt: "Prompt", skeleton: skeleton),
                ]
                $0.defaultMeetingTemplateID = SampleLibrary.structuredTemplateID
            }
        }
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft()
        draft.name = "Fixture draft"
        draft.skeleton = skeleton
        let (probe, editors) = await draftProbe(library, draft: draft)
        defer { probe.close() }
        defer { TranscriberMenuPanelHost.shared.close(notify: false) }
        let document = try #require(editors.last as? NotesEditorTextView)
        #expect(probe.window.makeFirstResponder(document))
        document.insertText("Mine ", replacementRange: NSRange(location: 0, length: 0))
        await probe.settle(12)
        #expect(document.canUndo())
        // Delete the typed words again, so the chosen starter holds the very same bytes.
        document.setSelectedRange(NSRange(location: 0, length: 5))
        try pressKey("\u{7f}", 51, in: document)
        await probe.settle(12)
        let rendered = NotesBlockPage(document: NotesBlockDocument.parse(skeleton), presentation: .rendered,
                                      hidesChapterLines: false).shownText
        #expect(document.string == rendered)
        try await startFromViaActions(probe, name: "Same skeleton")
        #expect(try #require(probe.node(label: "Text")).press())
        await probe.settle(12)
        let shown = try #require(self.editors(in: probe.window.contentView).last as? NotesEditorTextView)
        #expect(shown !== document)
        #expect(shown.string == rendered)
        #expect(!shown.canUndo())
        shown.undo(nil)
        await probe.settle(12)
        #expect(shown.string == rendered)
    }

    @Test("Start from an unreadable starter with the same text still clears the text editor history")
    @MainActor
    func startingFromAnUnreadableStarterForgetsTheReplacedText() async throws {
        let skeleton = "## One\r{{summary}}"
        let library = SampleLibrary.preview { library in
            library.controller.updateConfig {
                $0.customMeetingTemplates = [
                    SampleLibrary.structuredTemplate,
                    CustomMeetingTemplate(id: "fixture-unreadable", name: "Unreadable fixture",
                                          prompt: "Prompt", skeleton: skeleton),
                ]
                $0.defaultMeetingTemplateID = SampleLibrary.structuredTemplateID
            }
        }
        defer { try? FileManager.default.removeItem(at: library.support) }
        var draft = MeetingTemplatesPageLogic.Draft()
        draft.name = "Fixture draft"
        draft.skeleton = skeleton
        let (probe, editors) = await draftProbe(library, draft: draft)
        defer { probe.close() }
        defer { TranscriberMenuPanelHost.shared.close(notify: false) }
        // A lone carriage return keeps the layout in the plain text editor.
        let text = try #require(editors.last)
        #expect(text.string == skeleton)
        #expect(probe.window.makeFirstResponder(text))
        text.insertText("Mine", replacementRange: NSRange(location: 0, length: 0))
        await probe.settle(12)
        #expect(text.undoManager?.canUndo == true)
        text.setSelectedRange(NSRange(location: 0, length: 4))
        try pressKey("\u{7f}", 51, in: text)
        await probe.settle(12)
        #expect(text.string == skeleton)
        #expect(text.undoManager?.canUndo == true)
        try await startFromViaActions(probe, name: "Unreadable fixture")
        #expect(try #require(probe.node(label: "Text")).press())
        await probe.settle(12)
        let shown = try #require(self.editors(in: probe.window.contentView).last)
        #expect(shown.string == skeleton)
        #expect(shown.undoManager?.canUndo != true)
    }

    @Test("A new draft starts from a custom template with its instructions and layout")
    @MainActor
    func startingFromACustomTemplateFillsTheNewDraft() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        defer { TranscriberMenuPanelHost.shared.close(notify: false) }
        let (probe, _) = await draftProbe(library, draft: MeetingTemplatesPageLogic.Draft(prompt: "Mine"))
        defer { probe.close() }
        try await startFromViaActions(probe, name: SampleLibrary.structuredTemplate.name)
        #expect(try #require(probe.node(label: "Text")).press())
        await probe.settle(12)
        let editors = self.editors(in: probe.window.contentView)
        #expect(editors.contains { $0.string == SampleLibrary.structuredTemplate.prompt })
        #expect(editors.contains { $0.string.contains("{{summary}}") })
    }

    @Test("Start from a starter stands in Actions only on a new draft")
    @MainActor
    func startFromEntryStandsOnlyOnANewDraft() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        func panelLabels(_ draft: MeetingTemplatesPageLogic.Draft) async throws -> [String] {
            let (probe, _) = await draftProbe(library, draft: draft)
            defer { probe.close() }
            let actions = try #require(probe.nodes.first {
                $0.label?.hasPrefix("Actions") == true && $0.role == NSAccessibility.Role.button.rawValue
            })
            #expect(actions.press())
            await probe.settle(12)
            let labels = probe.nodes.compactMap(\.label)
            return labels
        }
        let newDraftLabels = try await panelLabels(MeetingTemplatesPageLogic.Draft())
        #expect(newDraftLabels.contains { $0.contains(TemplatesCopy.Page.startFromStarter) })
        let storedLabels = try await panelLabels(
            MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate))
        #expect(!storedLabels.contains { $0.contains(TemplatesCopy.Page.startFromStarter) })
    }

    // Guards a way out that dropped the unsaved draft: the page keeps it and shows it again
    // on return, composition included, and no way out asks a question.
    @Test("A way out keeps the draft and file until the next edit and Save")
    @MainActor
    func wayOutKeepsTheUnsavedDraft() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let keeper = TemplatesDraftKeeper(debounce: 0.01)
        let model = PageAwayModel()
        let probe = RenderedViewProbe(PageAwayHost(library: library, keeper: keeper, model: model),
                                      width: 1225, height: 900)
        defer { probe.close() }
        await probe.settle(12)
        try await chooseTemplateFromList(probe, name: SampleLibrary.structuredTemplate.name)
        #expect(try #require(probe.node(label: "Text")).press())
        await probe.settle(12)
        let editors = self.editors(in: probe.window.contentView)
        #expect(editors.count == 2)
        let instructions = try #require(editors.first)
        #expect(probe.window.makeFirstResponder(instructions))
        instructions.setSelectedRange(NSRange(location: instructions.string.utf16.count, length: 0))
        instructions.insertText("Write the summary", replacementRange: instructions.selectedRange())
        await probe.settle(12)
        // The composition stands in the layout editor, whose controller takes it in directly.
        compose("にほん", in: try #require(editors.last), window: probe.window)
        #expect(probe.strings.contains { $0.contains("Unsaved") })
        let expectedPrompt = SampleLibrary.structuredTemplate.prompt + "Write the summary"
        model.showsPage = false
        await probe.settle(12)
        #expect(!probe.strings.contains(TemplatesCopy.Page.leaveDraftTitle))
        let file = library.controller.dictationStore.resolvedDatabaseURL
            .deletingLastPathComponent().appendingPathComponent("templates-unsaved-draft.json")
        #expect(FileManager.default.fileExists(atPath: file.path))
        #expect(keeper.kept?.prompt == expectedPrompt)
        #expect(keeper.kept?.skeleton.contains("にほん") == true)
        #expect(keeper.kept?.stored == SampleLibrary.structuredTemplate)
        model.showsPage = true
        await probe.settle(12)
        // The kept draft stands offered in the list and does not open by itself.
        #expect(probe.strings.contains { $0.contains("Unsaved") })
        #expect(!probe.strings.contains(TemplatesCopy.Page.leaveDraftTitle))
        #expect(keeper.kept?.prompt == expectedPrompt)
        #expect(FileManager.default.fileExists(atPath: file.path))
        #expect(self.editors(in: probe.window.contentView).first?.string != expectedPrompt)
        #expect(try #require(probe.node(label: TemplatesCopy.Page.continueDraft)).press())
        await probe.settle(12)
        #expect(try #require(probe.node(label: "Text")).press())
        await probe.settle(12)
        let returned = self.editors(in: probe.window.contentView)
        #expect(try #require(returned.first).string == expectedPrompt)
        #expect(try #require(returned.last).string.contains("にほん"))

        let returnedInstructions = try #require(returned.first)
        #expect(probe.window.makeFirstResponder(returnedInstructions))
        returnedInstructions.setSelectedRange(NSRange(location: returnedInstructions.string.utf16.count, length: 0))
        returnedInstructions.insertText(" again", replacementRange: returnedInstructions.selectedRange())
        await probe.settle(20)
        let written = try JSONDecoder().decode(TemplatesDraftKeeper.KeptDraft.self,
                                               from: Data(contentsOf: file))
        #expect(written.prompt == expectedPrompt + " again")
        #expect(FileManager.default.fileExists(atPath: file.path))
        #expect(try #require(probe.nodes.first { $0.label?.hasPrefix(TemplatesCopy.save) == true }).press())
        await probe.settle(20)
        #expect(keeper.kept == nil)
        #expect(!FileManager.default.fileExists(atPath: file.path))
        #expect(library.controller.config.customMeetingTemplates.first {
            $0.id == SampleLibrary.structuredTemplateID
        }?.prompt == expectedPrompt + " again")
    }

    @Test("A way out from an unchanged page keeps nothing and asks nothing")
    @MainActor
    func wayOutFromAnUnchangedPageKeepsNothing() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let keeper = TemplatesDraftKeeper()
        let model = PageAwayModel()
        let probe = RenderedViewProbe(PageAwayHost(library: library, keeper: keeper, model: model),
                                      width: 1225, height: 900)
        defer { probe.close() }
        await probe.settle(12)
        try await chooseTemplateFromList(probe, name: SampleLibrary.structuredTemplate.name)
        #expect(!probe.strings.contains { $0.contains("Unsaved") })
        model.showsPage = false
        await probe.settle(12)
        #expect(keeper.kept == nil)
        #expect(!probe.strings.contains(TemplatesCopy.Page.leaveDraftTitle))
        model.showsPage = true
        await probe.settle(12)
        #expect(keeper.kept == nil)
        #expect(!probe.strings.contains { $0.contains("Unsaved") })
        #expect(!probe.strings.contains(TemplatesCopy.Page.leaveDraftTitle))
        // The page opens on its default again, with nothing kept and nothing asked.
        #expect(probe.strings.contains { $0.contains(SampleLibrary.structuredTemplate.name) })
        #expect(!probe.strings.contains(TemplatesCopy.Page.noSelectionTitle))
    }

    @Test("Closing the window keeps the unsaved draft for the window that opens next")
    @MainActor
    func closingTheWindowKeepsTheUnsavedDraft() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let keeper = TemplatesDraftKeeper()
        let first = RenderedViewProbe(TemplatesPage(appState: library.controller.appState,
                                                    controller: library.controller, draftKeeper: keeper),
                                      width: 1225, height: 900)
        await first.settle(12)
        let newTemplate = first.nodes.first {
            $0.label == TemplatesCopy.newTemplate && $0.role == NSAccessibility.Role.button.rawValue
        }
        #expect(try #require(newTemplate).press())
        await first.settle(12)
        let instructions = try #require(self.editors(in: first.window.contentView).first)
        #expect(first.window.makeFirstResponder(instructions))
        instructions.insertText("Write the summary", replacementRange: instructions.selectedRange())
        await first.settle(12)
        first.close()
        #expect(keeper.kept?.prompt == "Write the summary")
        let second = RenderedViewProbe(TemplatesPage(appState: library.controller.appState,
                                                     controller: library.controller, draftKeeper: keeper),
                                       width: 1225, height: 900)
        defer { second.close() }
        await second.settle(12)
        #expect(second.strings.contains { $0.contains("Unsaved") })
        // The next window offers the kept draft in the list. Continuing it opens
        // the draft with its words whole.
        #expect(self.editors(in: second.window.contentView).first?.string != "Write the summary")
        #expect(try #require(second.node(label: TemplatesCopy.Page.continueDraft)).press())
        await second.settle(12)
        #expect(try #require(self.editors(in: second.window.contentView).first).string == "Write the summary")
        #expect(keeper.kept?.prompt == "Write the summary")
        let file = library.controller.dictationStore.resolvedDatabaseURL
            .deletingLastPathComponent().appendingPathComponent("templates-unsaved-draft.json")
        #expect(FileManager.default.fileExists(atPath: file.path))
    }

    @Test("The kept draft waits in a file beside the library and restore does not consume it")
    @MainActor
    func keptDraftWaitsInAFileBesideTheLibrary() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("templates-keeper-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let databaseURL = directory.appendingPathComponent("library.db")
        let file = directory.appendingPathComponent("templates-unsaved-draft.json")
        let draft = TemplatesDraftKeeper.KeptDraft(selection: SampleLibrary.structuredTemplateID,
                                                   id: SampleLibrary.structuredTemplateID,
                                                   name: "Fixture", prompt: "Prompt", icon: "checklist",
                                                   skeleton: "# {{title}}", draftDefault: true,
                                                   showsRawLayout: true, narrowShowsDetail: true,
                                                   stored: SampleLibrary.structuredTemplate)
        let writer = TemplatesDraftKeeper()
        writer.keep(draft, beside: databaseURL)
        #expect(writer.flush(beside: databaseURL))
        #expect(writer.kept == draft)
        #expect(FileManager.default.fileExists(atPath: file.path))
        let reader = TemplatesDraftKeeper()
        #expect(reader.kept == nil)
        #expect(reader.restore(beside: databaseURL) == draft)
        #expect(reader.restore(beside: databaseURL) == draft)
        #expect(reader.kept == draft)
        #expect(FileManager.default.fileExists(atPath: file.path))
        reader.clear(beside: databaseURL)
        #expect(reader.kept == nil)
        #expect(!FileManager.default.fileExists(atPath: file.path))
    }

    @Test("Quit without leaving the page flushes the open draft")
    @MainActor
    func quitWithoutLeavingThePageFlushesTheOpenDraft() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let keeper = TemplatesDraftKeeper()
        let probe = RenderedViewProbe(TemplatesPage(appState: library.controller.appState,
                                                    controller: library.controller, draftKeeper: keeper),
                                      width: 1225, height: 900)
        defer { probe.close() }
        await probe.settle(12)
        let newTemplate = probe.nodes.first {
            $0.label == TemplatesCopy.newTemplate && $0.role == NSAccessibility.Role.button.rawValue
        }
        #expect(try #require(newTemplate).press())
        await probe.settle(12)
        let instructions = try #require(self.editors(in: probe.window.contentView).first)
        #expect(probe.window.makeFirstResponder(instructions))
        instructions.insertText("Quit text", replacementRange: instructions.selectedRange())
        await probe.settle(2)
        NotificationCenter.default.post(name: NSApplication.willTerminateNotification, object: NSApp)
        let file = templatesKeeperFile(beside: library.controller.dictationStore.resolvedDatabaseURL)
        let kept = try JSONDecoder().decode(TemplatesDraftKeeper.KeptDraft.self,
                                            from: Data(contentsOf: file))
        #expect(kept.prompt == "Quit text")
        #expect(kept.stored == nil)
        #expect(keeper.kept?.prompt == "Quit text")
        #expect(probe.strings.contains { $0.contains("Unsaved") })
    }

    @Test("A crash in the middle reads the file as it stands without a way out")
    @MainActor
    func crashInTheMiddleReadsTheFileAsItStands() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let keeper = TemplatesDraftKeeper(debounce: 0.01)
        let probe = RenderedViewProbe(TemplatesPage(appState: library.controller.appState,
                                                    controller: library.controller, draftKeeper: keeper),
                                      width: 1225, height: 900)
        defer { probe.close() }
        await probe.settle(12)
        let newTemplate = probe.nodes.first {
            $0.label == TemplatesCopy.newTemplate && $0.role == NSAccessibility.Role.button.rawValue
        }
        #expect(try #require(newTemplate).press())
        await probe.settle(12)
        let instructions = try #require(self.editors(in: probe.window.contentView).first)
        #expect(probe.window.makeFirstResponder(instructions))
        instructions.insertText("Crash text", replacementRange: instructions.selectedRange())
        let file = templatesKeeperFile(beside: library.controller.dictationStore.resolvedDatabaseURL)
        var written: TemplatesDraftKeeper.KeptDraft?
        for _ in 0..<100 {
            if let data = try? Data(contentsOf: file),
               let decoded = try? JSONDecoder().decode(TemplatesDraftKeeper.KeptDraft.self, from: data) {
                written = decoded
                break
            }
            try await Task.sleep(for: .milliseconds(10))
        }
        let found = try #require(written)
        #expect(found.prompt == "Crash text")
        #expect(probe.strings.contains { $0.contains("Unsaved") })
        let relaunched = TemplatesDraftKeeper()
        #expect(relaunched.restore(beside: library.controller.dictationStore.resolvedDatabaseURL) == found)
        #expect(FileManager.default.fileExists(atPath: file.path))
    }

    @Test("Continuous changes reach the file at the maximum delay")
    @MainActor
    func continuousChangesReachTheFileAtTheMaximumDelay() async throws {
        let directory = try templatesKeeperDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let databaseURL = directory.appendingPathComponent("library.db")
        let file = templatesKeeperFile(beside: databaseURL)
        let keeper = TemplatesDraftKeeper(debounce: 1, maximumDelay: 0.1)
        var draft = fixtureKeptDraft(name: "Draft 0")
        keeper.keep(draft, beside: databaseURL)
        for index in 1...6 {
            try await Task.sleep(for: .milliseconds(30))
            draft.name = "Draft \(index)"
            keeper.keep(draft, beside: databaseURL)
        }
        var written: TemplatesDraftKeeper.KeptDraft?
        for _ in 0..<50 {
            if let data = try? Data(contentsOf: file),
               let decoded = try? JSONDecoder().decode(TemplatesDraftKeeper.KeptDraft.self, from: data) {
                written = decoded
                break
            }
            try await Task.sleep(for: .milliseconds(10))
        }
        let found = try #require(written)
        #expect(found.name != "Draft 0")
        #expect(keeper.kept?.name == "Draft 6")
        #expect(TemplatesDraftKeeper.maximumWriteDelay == 2)
        #expect(keeper.flush(beside: databaseURL))
        let flushed = try JSONDecoder().decode(TemplatesDraftKeeper.KeptDraft.self,
                                               from: Data(contentsOf: file))
        #expect(flushed.name == "Draft 6")
    }

    @Test("Two quick writes stay in order off the main thread")
    @MainActor
    func twoQuickWritesStayInOrderOffTheMainThread() async throws {
        let directory = try templatesKeeperDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let databaseURL = directory.appendingPathComponent("library.db")
        let file = templatesKeeperFile(beside: databaseURL)
        let writeProbe = TemplatesKeeperWriteProbe()
        let operations = TemplatesDraftKeeper.Operations(write: { data, url in
            try writeProbe.write(data, to: url, delayFirst: 0.1)
        })
        let keeper = TemplatesDraftKeeper(debounce: 0.01, maximumDelay: 1, operations: operations)
        keeper.keep(fixtureKeptDraft(name: "First"), beside: databaseURL)
        for _ in 0..<100 {
            if writeProbe.startedCount == 1 { break }
            try await Task.sleep(for: .milliseconds(5))
        }
        #expect(writeProbe.startedCount == 1)
        keeper.keep(fixtureKeptDraft(name: "Second"), beside: databaseURL)
        #expect(keeper.flush(beside: databaseURL))
        #expect(writeProbe.names == ["First", "Second"])
        #expect(writeProbe.mainThreadFlags == [false, false])
        let written = try JSONDecoder().decode(TemplatesDraftKeeper.KeptDraft.self,
                                               from: Data(contentsOf: file))
        #expect(written.name == "Second")
    }

    @Test("Leaving the page hands the write to the queue without waiting")
    @MainActor
    func leavingPageHandsTheWriteToTheQueueWithoutWaiting() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let writeProbe = TemplatesKeeperStalledWriteProbe()
        let keeper = TemplatesDraftKeeper(debounce: 60, maximumDelay: 60,
                                          operations: writeProbe.makeOperations())
        let probe = RenderedViewProbe(TemplatesPage(appState: library.controller.appState,
                                                    controller: library.controller, draftKeeper: keeper),
                                      width: 1225, height: 900)
        defer { probe.close() }
        await probe.settle(12)
        let newTemplate = probe.nodes.first {
            $0.label == TemplatesCopy.newTemplate && $0.role == NSAccessibility.Role.button.rawValue
        }
        #expect(try #require(newTemplate).press())
        await probe.settle(12)
        let instructions = try #require(self.editors(in: probe.window.contentView).first)
        #expect(probe.window.makeFirstResponder(instructions))
        instructions.insertText("Write", replacementRange: instructions.selectedRange())
        for _ in 0..<100 {
            if keeper.kept?.prompt == "Write" { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(keeper.kept?.prompt == "Write")
        // A background release bounds the wait, so a way out that blocks fails here, not by hanging.
        writeProbe.releaseAfter(3)
        probe.close()
        for _ in 0..<100 {
            if writeProbe.started { break }
            try await Task.sleep(for: .milliseconds(5))
        }
        #expect(writeProbe.started)
        // The way out returned while the write was still stalled, and the main actor still runs.
        #expect(!writeProbe.released)
        try await Task.sleep(for: .milliseconds(50))
        #expect(!writeProbe.finished)
        writeProbe.release()
        for _ in 0..<100 {
            if writeProbe.finished { break }
            try await Task.sleep(for: .milliseconds(5))
        }
        #expect(writeProbe.finished)
        let file = templatesKeeperFile(beside: library.controller.dictationStore.resolvedDatabaseURL)
        let written = try JSONDecoder().decode(TemplatesDraftKeeper.KeptDraft.self,
                                               from: Data(contentsOf: file))
        #expect(written.prompt == "Write")
    }

    @Test("Quitting right after leaving the page waits for the write that is under way")
    @MainActor
    func terminationWaitsForAWriteTheClosedPageLeft() async throws {
        let directory = try templatesKeeperDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let writeProbe = TemplatesKeeperStalledWriteProbe()
        let center = NotificationCenter()
        let keeper = TemplatesDraftKeeper(debounce: 60, maximumDelay: 60,
                                          operations: writeProbe.makeOperations(), terminationCenter: center)
        let databaseURL = directory.appendingPathComponent("library.db")
        keeper.keep(fixtureKeptDraft(name: "Left"), beside: databaseURL)
        keeper.flushWithoutWaiting(beside: databaseURL)
        writeProbe.releaseAfter(0.3)
        center.post(name: NSApplication.willTerminateNotification, object: nil)
        #expect(writeProbe.finished)
    }

    @Test("Termination still waits for the newest write")
    @MainActor
    func terminationWaitsForTheNewestWrite() async throws {
        let directory = try templatesKeeperDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let databaseURL = directory.appendingPathComponent("library.db")
        let file = templatesKeeperFile(beside: databaseURL)
        let writeProbe = TemplatesKeeperStalledWriteProbe()
        let keeper = TemplatesDraftKeeper(debounce: 60, maximumDelay: 60,
                                          operations: writeProbe.makeOperations())
        let draft = fixtureKeptDraft(name: "Quit")
        keeper.keep(draft, beside: databaseURL)
        writeProbe.releaseAfter(0.3)
        // The waiting flush returns only after the stalled write has finished.
        #expect(keeper.flush(beside: databaseURL))
        #expect(writeProbe.finished)
        let written = try JSONDecoder().decode(TemplatesDraftKeeper.KeptDraft.self,
                                               from: Data(contentsOf: file))
        #expect(written == draft)
    }

    @Test("Clear and read run their file work off the calling thread")
    @MainActor
    func clearAndReadRunTheirFileWorkOffTheCallingThread() throws {
        let directory = try templatesKeeperDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let databaseURL = directory.appendingPathComponent("library.db")
        let file = templatesKeeperFile(beside: databaseURL)
        let threadProbe = TemplatesKeeperThreadProbe()
        let operations = TemplatesDraftKeeper.Operations(
            read: { url in
                threadProbe.recordRead()
                return try Data(contentsOf: url)
            },
            remove: { url in
                threadProbe.recordRemove()
                try FileManager.default.removeItem(at: url)
            }
        )
        let keeper = TemplatesDraftKeeper(operations: operations)
        let draft = fixtureKeptDraft(name: "Threaded")
        try JSONEncoder().encode(draft).write(to: file)
        keeper.clear(beside: databaseURL)
        #expect(threadProbe.removesOnMainThread == [false])
        try JSONEncoder().encode(draft).write(to: file)
        #expect(keeper.restore(beside: databaseURL) == draft)
        // The clear validated the file before removing it, so two reads ran in total.
        #expect(threadProbe.readsOnMainThread.count == 2)
        #expect(threadProbe.readsOnMainThread.allSatisfy { !$0 })
    }

    @Test("A read stays ordered behind a write that is under way")
    @MainActor
    func readStaysOrderedBehindAWriteUnderWay() async throws {
        let directory = try templatesKeeperDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let databaseURL = directory.appendingPathComponent("library.db")
        let file = templatesKeeperFile(beside: databaseURL)
        let older = fixtureKeptDraft(name: "Older")
        try JSONEncoder().encode(older).write(to: file)
        let writeProbe = TemplatesKeeperStalledWriteProbe()
        let keeper = TemplatesDraftKeeper(debounce: 60, maximumDelay: 60,
                                          operations: writeProbe.makeOperations())
        let newer = fixtureKeptDraft(name: "Newer")
        keeper.keep(newer, beside: databaseURL)
        keeper.flushWithoutWaiting(beside: databaseURL)
        for _ in 0..<100 {
            if writeProbe.started { break }
            try await Task.sleep(for: .milliseconds(5))
        }
        #expect(writeProbe.started)
        writeProbe.releaseAfter(0.3)
        let restored = keeper.restore(beside: databaseURL)
        #expect(writeProbe.finished)
        // The write looks at the file it replaces. The read of the restore ran after it and saw
        // the new draft.
        #expect(writeProbe.readNames == ["Older", "Newer"])
        #expect(restored?.name == "Newer")
    }

    @Test("A failed write shows a quiet page notice and the next change recovers")
    @MainActor
    func failedWriteShowsAPageNoticeAndTheNextChangeRecovers() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let writeProbe = TemplatesKeeperWriteProbe()
        writeProbe.shouldFail = true
        let operations = TemplatesDraftKeeper.Operations(write: { data, url in
            try writeProbe.write(data, to: url)
        })
        let keeper = TemplatesDraftKeeper(debounce: 0.01, operations: operations)
        let probe = RenderedViewProbe(TemplatesPage(appState: library.controller.appState,
                                                    controller: library.controller, draftKeeper: keeper),
                                      width: 1225, height: 900)
        defer { probe.close() }
        await probe.settle(12)
        let newTemplate = probe.nodes.first {
            $0.label == TemplatesCopy.newTemplate && $0.role == NSAccessibility.Role.button.rawValue
        }
        #expect(try #require(newTemplate).press())
        await probe.settle(12)
        let instructions = try #require(self.editors(in: probe.window.contentView).first)
        #expect(probe.window.makeFirstResponder(instructions))
        instructions.insertText("Write", replacementRange: instructions.selectedRange())
        for _ in 0..<100 {
            if keeper.notice != nil { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        await probe.settle(2)
        #expect(keeper.kept?.prompt == "Write")
        #expect(keeper.notice == TemplatesCopy.DraftKeeper.writeFailed)
        #expect(probe.strings.contains { $0.contains(TemplatesCopy.DraftKeeper.writeFailed) })
        let file = templatesKeeperFile(beside: library.controller.dictationStore.resolvedDatabaseURL)
        #expect(!FileManager.default.fileExists(atPath: file.path))

        writeProbe.shouldFail = false
        instructions.setSelectedRange(NSRange(location: instructions.string.utf16.count, length: 0))
        instructions.insertText(" again", replacementRange: instructions.selectedRange())
        for _ in 0..<100 {
            if keeper.notice == nil, FileManager.default.fileExists(atPath: file.path) { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        await probe.settle(2)
        #expect(keeper.notice == nil)
        #expect(!probe.strings.contains { $0.contains(TemplatesCopy.DraftKeeper.writeFailed) })
        let written = try JSONDecoder().decode(TemplatesDraftKeeper.KeptDraft.self,
                                               from: Data(contentsOf: file))
        #expect(written.prompt == "Write again")
    }

    @Test("A damaged file moves aside under a dated name and keeps its bytes")
    @MainActor
    func damagedFileMovesAsideUnderADatedName() async throws {
        let directory = try templatesKeeperDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let databaseURL = directory.appendingPathComponent("library.db")
        let file = templatesKeeperFile(beside: databaseURL)
        let damaged = Data("{ not json".utf8)
        try damaged.write(to: file)
        let keeper = TemplatesDraftKeeper()
        #expect(keeper.restore(beside: databaseURL) == nil)
        #expect(!FileManager.default.fileExists(atPath: file.path))
        let names = try FileManager.default.contentsOfDirectory(atPath: directory.path)
        let movedName = try #require(names.first { $0.hasPrefix("templates-unsaved-draft-") })
        #expect(movedName.range(of: #"^templates-unsaved-draft-\d{4}-\d{2}-\d{2}-\d{2}-\d{2}-\d{2}-"#,
                                options: .regularExpression) != nil)
        let moved = directory.appendingPathComponent(movedName)
        #expect(try Data(contentsOf: moved) == damaged)
        #expect(keeper.movedNotice?.contains(moved.path) == true)

        let replacement = fixtureKeptDraft(name: "Replacement")
        keeper.keep(replacement, beside: databaseURL)
        #expect(keeper.flush(beside: databaseURL))
        #expect(try Data(contentsOf: moved) == damaged)
        #expect(try JSONDecoder().decode(TemplatesDraftKeeper.KeptDraft.self,
                                         from: Data(contentsOf: file)) == replacement)
        #expect(keeper.movedNotice?.contains(moved.path) == true)
        keeper.clear(beside: databaseURL)
        #expect(keeper.movedNotice?.contains(moved.path) == true)
        keeper.dismissMovedNotice()
        #expect(keeper.movedNotice == nil)
    }

    @Test("A write over a damaged file moves it aside and still writes the new draft", arguments: [true, false])
    @MainActor
    func writeOverADamagedFileKeepsBothTexts(flushes: Bool) async throws {
        let directory = try templatesKeeperDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let databaseURL = directory.appendingPathComponent("library.db")
        let file = templatesKeeperFile(beside: databaseURL)
        let moved = directory.appendingPathComponent("moved.json")
        let damaged = Data("{ not json".utf8)
        let keeper = TemplatesDraftKeeper(debounce: 0.01, quarantine: { _ in moved })
        #expect(keeper.restore(beside: databaseURL) == nil)
        try damaged.write(to: file)
        let draft = fixtureKeptDraft(name: "Current")
        keeper.keep(draft, beside: databaseURL)
        if flushes {
            #expect(keeper.flush(beside: databaseURL))
        }
        for _ in 0..<200 {
            if keeper.movedNotice != nil { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(try Data(contentsOf: moved) == damaged)
        #expect(try JSONDecoder().decode(TemplatesDraftKeeper.KeptDraft.self,
                                         from: Data(contentsOf: file)) == draft)
        #expect(keeper.movedNotice?.contains(moved.path) == true)
        #expect(keeper.notice == nil)
    }

    @Test("The notice of a moved file outlives a page write and closes by hand")
    @MainActor
    func movedFileNoticeOutlivesAPageWriteAndClosesByHand() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let file = templatesKeeperFile(beside: library.controller.dictationStore.resolvedDatabaseURL)
        try Data("{ not json".utf8).write(to: file)
        let keeper = TemplatesDraftKeeper(debounce: 0.01)
        let probe = RenderedViewProbe(TemplatesPage(appState: library.controller.appState,
                                                    controller: library.controller, draftKeeper: keeper),
                                      width: 1225, height: 900)
        defer { probe.close() }
        await probe.settle(12)
        let path = try #require(keeper.movedFiles.first).path
        let newTemplate = probe.nodes.first {
            $0.label == TemplatesCopy.newTemplate && $0.role == NSAccessibility.Role.button.rawValue
        }
        #expect(try #require(newTemplate).press())
        await probe.settle(12)
        let instructions = try #require(self.editors(in: probe.window.contentView).first)
        #expect(probe.window.makeFirstResponder(instructions))
        instructions.insertText("Write", replacementRange: instructions.selectedRange())
        for _ in 0..<200 {
            if FileManager.default.fileExists(atPath: file.path) { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        await probe.settle(12)
        #expect(FileManager.default.fileExists(atPath: file.path))
        #expect(probe.strings.contains { $0.contains(path) })
        #expect(try #require(probe.node(label: TemplatesCopy.Page.dismissKeptDraft)).press())
        await probe.settle(12)
        #expect(!probe.strings.contains { $0.contains(path) })
        #expect(keeper.movedNotice == nil)
    }

    @Test("A damaged file that cannot move is never overwritten")
    @MainActor
    func damagedFileThatCannotMoveIsNeverOverwritten() throws {
        let directory = try templatesKeeperDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let databaseURL = directory.appendingPathComponent("library.db")
        let file = templatesKeeperFile(beside: databaseURL)
        let damaged = Data("{ not json".utf8)
        try damaged.write(to: file)
        let operations = TemplatesDraftKeeper.Operations(
            move: { _, _ in throw TemplatesKeeperFixtureError.injected }
        )
        let keeper = TemplatesDraftKeeper(operations: operations)
        #expect(keeper.restore(beside: databaseURL) == nil)
        #expect(try Data(contentsOf: file) == damaged)
        #expect(keeper.notice?.contains(file.path) == true)
        let replacement = fixtureKeptDraft(name: "Replacement")
        keeper.keep(replacement, beside: databaseURL)
        #expect(!keeper.flush(beside: databaseURL))
        #expect(keeper.notice?.contains(file.path) == true)
        #expect(keeper.notice?.hasSuffix(TemplatesCopy.DraftKeeper.blockedCurrentSuffix) == true)
        #expect(keeper.kept == replacement)
        #expect(try Data(contentsOf: file) == damaged)
    }

    @Test("Restore detaches newer, renamed, described and deleted stored templates")
    @MainActor
    func restoreDetachesNewerRenamedDescribedAndDeletedTemplates() {
        let stored = SampleLibrary.structuredTemplate
        var edited = MeetingTemplatesPageLogic.Draft(template: stored)
        edited.prompt += " Kept"
        let kept = TemplatesDraftKeeper.KeptDraft(
            selection: stored.id, id: stored.id, name: stored.name, prompt: edited.prompt,
            icon: stored.icon, skeleton: stored.skeleton ?? "", draftDefault: nil,
            showsRawLayout: false, narrowShowsDetail: true, stored: stored
        )
        let unchanged = TemplatesDraftRestoreLogic.result(for: kept, templates: [stored])
        #expect(!unchanged.isConflict)
        #expect(unchanged.draft == edited)
        #expect(unchanged.stored == stored)
        #expect(unchanged.selection == stored.id)

        var newer = stored
        newer.prompt = "Newer stored text"
        let newerResult = TemplatesDraftRestoreLogic.result(for: kept, templates: [newer])
        #expect(newerResult.isConflict)
        #expect(newerResult.draft.id == nil)
        #expect(newerResult.draft.prompt == edited.prompt)
        #expect(newerResult.draft.name == "Structured review Copy")
        #expect(newerResult.stored == nil)

        var renamed = stored
        renamed.name = "Renamed review"
        let renamedResult = TemplatesDraftRestoreLogic.result(for: kept, templates: [renamed])
        #expect(renamedResult.isConflict)
        #expect(renamedResult.draft.id == nil)
        #expect(renamedResult.draft.name == "Structured review")

        var described = stored
        described.summary = "A newer description"
        #expect(TemplatesDraftRestoreLogic.result(for: kept, templates: [described]).isConflict)
        let deleted = TemplatesDraftRestoreLogic.result(for: kept, templates: [])
        #expect(deleted.isConflict)
        #expect(deleted.draft.id == nil)
        #expect(deleted.draft.name == "Structured review")
        #expect(MeetingTemplatesPageLogic.storedTemplateIsCurrent(
            id: stored.id, baseline: stored, templates: [stored]))
        #expect(!MeetingTemplatesPageLogic.storedTemplateIsCurrent(
            id: stored.id, baseline: stored, templates: [newer]))
        #expect(!MeetingTemplatesPageLogic.storedTemplateIsCurrent(
            id: stored.id, baseline: stored, templates: []))
    }

    @Test("Save after a newer stored template creates a new template and keeps the newer one")
    @MainActor
    func saveAfterANewerStoredTemplateCreatesANewTemplate() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let keeper = TemplatesDraftKeeper()
        let stored = SampleLibrary.structuredTemplate
        var edited = MeetingTemplatesPageLogic.Draft(template: stored)
        edited.prompt += " Kept"
        let kept = TemplatesDraftKeeper.KeptDraft(
            selection: stored.id, id: stored.id, name: stored.name, prompt: edited.prompt,
            icon: stored.icon, skeleton: stored.skeleton ?? "", draftDefault: nil,
            showsRawLayout: false, narrowShowsDetail: true, stored: stored
        )
        keeper.keep(kept, beside: library.controller.dictationStore.resolvedDatabaseURL)
        #expect(keeper.flush(beside: library.controller.dictationStore.resolvedDatabaseURL))
        var newer = stored
        newer.prompt = "Newer stored text"
        library.controller.updateConfig { $0.customMeetingTemplates = [newer] }
        let probe = RenderedViewProbe(TemplatesPage(appState: library.controller.appState,
                                                    controller: library.controller, draftKeeper: keeper),
                                      width: 1225, height: 900)
        defer { probe.close() }
        await probe.settle(12)
        // Continuing the offered draft opens it and names the conflict on the page.
        #expect(try #require(probe.node(label: TemplatesCopy.Page.continueDraft)).press())
        await probe.settle(12)
        #expect(probe.strings.contains(MeetingTemplatesPageLogic.keptDraftConflictMessage))
        #expect(probe.strings.contains(TemplatesCopy.newTemplate))
        #expect(try #require(self.editors(in: probe.window.contentView).first).string == edited.prompt)
        let file = templatesKeeperFile(beside: library.controller.dictationStore.resolvedDatabaseURL)
        #expect(FileManager.default.fileExists(atPath: file.path))
        #expect(try #require(probe.nodes.first { $0.label?.hasPrefix(TemplatesCopy.save) == true }).press())
        await probe.settle(20)
        let templates = library.controller.config.customMeetingTemplates
        #expect(templates.count == 2)
        #expect(templates.first { $0.id == stored.id }?.prompt == "Newer stored text")
        #expect(templates.contains {
            $0.id != stored.id && $0.prompt == edited.prompt && $0.name == "Structured review Copy"
        })
        #expect(!FileManager.default.fileExists(atPath: file.path))
    }

    @Test("Save after the stored template changed under an open draft keeps the newer text")
    @MainActor
    func saveAfterTheTemplateChangedUnderAnOpenDraftKeepsTheNewerText() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let probe = try await restoredStoredProbe(library: library, keeper: TemplatesDraftKeeper())
        defer { probe.close() }
        let stored = SampleLibrary.structuredTemplate
        let edited = try #require(self.editors(in: probe.window.contentView).first).string
        var newer = stored
        newer.prompt = "Newer stored text"
        library.controller.updateConfig { $0.customMeetingTemplates = [newer] }
        await probe.settle(12)
        #expect(!probe.strings.contains(MeetingTemplatesPageLogic.keptDraftConflictMessage))
        #expect(try #require(probe.nodes.first { $0.label?.hasPrefix(TemplatesCopy.save) == true }).press())
        await probe.settle(20)
        #expect(library.controller.config.customMeetingTemplates == [newer])
        #expect(probe.strings.contains(MeetingTemplatesPageLogic.keptDraftConflictMessage))
        #expect(try #require(probe.nodes.first { $0.label?.hasPrefix(TemplatesCopy.save) == true }).press())
        await probe.settle(20)
        let templates = library.controller.config.customMeetingTemplates
        #expect(templates.count == 2)
        #expect(templates.first { $0.id == stored.id }?.prompt == "Newer stored text")
        #expect(templates.contains { $0.id != stored.id && $0.prompt == edited })
    }

    @Test("Cancel clears the file of a restored draft that was never saved")
    @MainActor
    func cancelClearsTheFileOfARestoredNewDraft() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let databaseURL = library.controller.dictationStore.resolvedDatabaseURL
        let keeper = TemplatesDraftKeeper()
        let kept = fixtureKeptDraft(name: "Never saved")
        #expect(kept.id == nil)
        keeper.keep(kept, beside: databaseURL)
        #expect(keeper.flush(beside: databaseURL))
        let probe = RenderedViewProbe(TemplatesPage(appState: library.controller.appState,
                                                    controller: library.controller, draftKeeper: keeper),
                                      width: 1225, height: 900)
        defer { probe.close() }
        await probe.settle(12)
        #expect(FileManager.default.fileExists(atPath: templatesKeeperFile(beside: databaseURL).path))
        #expect(try #require(probe.node(label: TemplatesCopy.Page.continueDraft)).press())
        await probe.settle(12)
        #expect(try #require(probe.nodes.first { $0.label?.hasPrefix(TemplatesCopy.cancel) == true }).press())
        await probe.settle(12)
        #expect(keeper.kept == nil)
        #expect(!FileManager.default.fileExists(atPath: templatesKeeperFile(beside: databaseURL).path))
    }

    @Test("Cancel clears the restored draft file")
    @MainActor
    func cancelClearsTheRestoredDraftFile() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let keeper = TemplatesDraftKeeper()
        let probe = try await restoredStoredProbe(library: library, keeper: keeper)
        defer { probe.close() }
        #expect(try #require(probe.nodes.first { $0.label?.hasPrefix(TemplatesCopy.cancel) == true }).press())
        await probe.settle(12)
        #expect(keeper.kept == nil)
        #expect(!FileManager.default.fileExists(
            atPath: templatesKeeperFile(beside: library.controller.dictationStore.resolvedDatabaseURL).path))
    }

    @Test("A sample task of exactly two lines centres its box and chips")
    func sampleTaskBaseline() {
        typealias Preview = TranscriberSampleNotesPreview
        #expect(Preview.rowBaseline(first: 12, last: 12, height: 16) == 12)
        #expect(Preview.rowBaseline(first: 12, last: 28, height: 32) == 20)
        #expect(Preview.rowBaseline(first: 12, last: 32, height: 36) == 22)
        #expect(Preview.rowBaseline(first: 12, last: 44, height: 48) == 12)
        #expect(Preview.rowBaseline(first: 12, last: 60, height: 64) == 12)
    }

    @Test("Discard clears the restored draft file")
    @MainActor
    func discardClearsTheRestoredDraftFile() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let keeper = TemplatesDraftKeeper()
        let probe = try await restoredStoredProbe(library: library, keeper: keeper, width: 740)
        defer { probe.close() }
        #expect(try #require(probe.nodes.first { $0.label?.hasPrefix(TemplatesCopy.cancel) == true }).press())
        await probe.settle(12)
        #expect(keeper.kept == nil)
        #expect(!FileManager.default.fileExists(
            atPath: templatesKeeperFile(beside: library.controller.dictationStore.resolvedDatabaseURL).path))
    }

    @Test("Returning to the stored text clears the kept file")
    @MainActor
    func returningToTheStoredTextClearsTheKeptFile() async throws {
        let library = templateLibrary()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let keeper = TemplatesDraftKeeper()
        let probe = try await restoredStoredProbe(library: library, keeper: keeper)
        defer { probe.close() }
        let instructions = try #require(self.editors(in: probe.window.contentView).first)
        #expect(probe.window.makeFirstResponder(instructions))
        instructions.setSelectedRange(NSRange(location: 0, length: instructions.string.utf16.count))
        instructions.insertText(SampleLibrary.structuredTemplate.prompt,
                                replacementRange: instructions.selectedRange())
        await probe.settle(20)
        #expect(!probe.strings.contains { $0.contains("Unsaved") })
        #expect(keeper.kept == nil)
        #expect(!FileManager.default.fileExists(
            atPath: templatesKeeperFile(beside: library.controller.dictationStore.resolvedDatabaseURL).path))
    }

    @Test("both faces draw the boundary rule inside the width the fit names")
    @MainActor
    func boundaryRulesStandInBothFaces() async throws {
        for mode in [TemplateBlocksMode.blocks, TemplateBlocksMode.text] {
            let library = templateLibrary()
            defer { try? FileManager.default.removeItem(at: library.support) }
            var state = TemplatesPageRenderState(
                selection: SampleLibrary.structuredTemplateID,
                draft: MeetingTemplatesPageLogic.Draft(template: SampleLibrary.structuredTemplate))
            state.blocksMode = mode
            let probe = RenderedViewProbe(
                TemplatesPage(appState: library.controller.appState, controller: library.controller)
                    .environment(\.templatesPageRenderState, state),
                width: 1225, height: 900)
            defer { probe.close() }
            await probe.settle(16)
            let view = try #require(probe.window.contentView)
            view.displayIfNeeded()
            let bitmap = try #require(view.bitmapImageRepForCachingDisplay(in: view.bounds))
            view.cacheDisplay(in: view.bounds, to: bitmap)
            let scale = CGFloat(bitmap.pixelsWide) / view.bounds.width
            func colour(_ pointX: CGFloat, _ pointY: CGFloat) -> NSColor? {
                bitmap.colorAt(x: Int(pointX * scale), y: Int(pointY * scale))?.usingColorSpace(.sRGB)
            }
            // The rule reads against the panels either side of it, so the window's own
            // colour handling cannot hide a drawn rule behind its shifted values.
            func isRule(_ pointX: CGFloat, _ pointY: CGFloat) -> Bool {
                guard let centre = colour(pointX, pointY),
                      let before = colour(pointX - 3, pointY),
                      let after = colour(pointX + 3, pointY) else { return false }
                func standsOff(_ other: NSColor) -> Bool {
                    abs(centre.redComponent - other.redComponent)
                        + abs(centre.greenComponent - other.greenComponent)
                        + abs(centre.blueComponent - other.blueComponent) > 30.0 / 255
                }
                return standsOff(before) && standsOff(after)
            }
            func ruleShare(boundary: CGFloat) -> Double {
                var hits = 0
                var rows = 0
                for pointY in stride(from: 4.0, through: view.bounds.height - 4, by: 3.0) {
                    rows += 1
                    // The edge frame the accessibility tree reports can stand a point
                    // from the drawn rule, so the rule is read in the columns through
                    // the boundary and one point either side of its middle.
                    let columns = [boundary - 1.5, boundary - 0.5, boundary + 0.5]
                    if columns.contains(where: { isRule($0, pointY) }) { hits += 1 }
                }
                return rows > 0 ? Double(hits) / Double(rows) : 0
            }
            func boundary(_ label: String) throws -> CGFloat {
                let node = try #require(probe.nodes.first { $0.label == label },
                                        "the \(label) edge stands in \(mode.title) mode")
                return node.frame.midX - probe.window.frame.minX
            }
            // No palette panel stands beside the editor, so only the example edge
            // runs in both faces. The rule runs the full height inside the panel
            // before that boundary.
            let exampleBoundary = try boundary(TemplatesCopy.Page.examplePanelWidth)
            let exampleShare = ruleShare(boundary: exampleBoundary)
            #expect(exampleShare > 0.75,
                    "the example rule share \(exampleShare) stands at \(exampleBoundary) in \(mode.title) mode")
        }
    }

    @MainActor
    private func restoredStoredProbe(library: SampleLibrary, keeper: TemplatesDraftKeeper,
                                     width: CGFloat = 1225) async throws -> RenderedViewProbe<some View> {
        let stored = SampleLibrary.structuredTemplate
        var edited = MeetingTemplatesPageLogic.Draft(template: stored)
        edited.prompt += " Kept"
        let kept = TemplatesDraftKeeper.KeptDraft(
            selection: stored.id, id: stored.id, name: stored.name, prompt: edited.prompt,
            icon: stored.icon, skeleton: stored.skeleton ?? "", draftDefault: nil,
            showsRawLayout: false, narrowShowsDetail: true, stored: stored
        )
        keeper.keep(kept, beside: library.controller.dictationStore.resolvedDatabaseURL)
        #expect(keeper.flush(beside: library.controller.dictationStore.resolvedDatabaseURL))
        let probe = RenderedViewProbe(TemplatesPage(appState: library.controller.appState,
                                                    controller: library.controller, draftKeeper: keeper),
                                      width: width, height: 900)
        await probe.settle(12)
        #expect(probe.strings.contains { $0.contains("Unsaved") })
        #expect(FileManager.default.fileExists(
            atPath: templatesKeeperFile(beside: library.controller.dictationStore.resolvedDatabaseURL).path))
        // The kept draft stands offered in the list. Continuing it opens the draft
        // these tests then save, cancel or discard.
        #expect(try #require(probe.node(label: TemplatesCopy.Page.continueDraft)).press())
        await probe.settle(12)
        return probe
    }
}

private enum TemplatesKeeperFixtureError: Error {
    case injected
}

private func templatesKeeperDirectory() throws -> URL {
    let directory = FileManager.default.temporaryDirectory
        .appendingPathComponent("templates-keeper-\(UUID().uuidString)", isDirectory: true)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    return directory
}

private func templatesKeeperFile(beside databaseURL: URL) -> URL {
    databaseURL.deletingLastPathComponent().appendingPathComponent("templates-unsaved-draft.json")
}

private func fixtureKeptDraft(name: String, prompt: String = "Prompt", id: String? = nil,
                              stored: CustomMeetingTemplate? = nil) -> TemplatesDraftKeeper.KeptDraft {
    TemplatesDraftKeeper.KeptDraft(
        selection: id, id: id, name: name, prompt: prompt, icon: "checklist",
        skeleton: "# {{title}}", draftDefault: nil, showsRawLayout: true,
        narrowShowsDetail: true, stored: stored
    )
}

private final class TemplatesKeeperWriteProbe: @unchecked Sendable {
    private let lock = NSLock()
    private var failed = false
    private var started = 0
    private var writtenNames: [String] = []
    private var writesOnMainThread: [Bool] = []

    var shouldFail: Bool {
        get { lock.withLock { failed } }
        set { lock.withLock { failed = newValue } }
    }

    var startedCount: Int {
        lock.withLock { started }
    }

    var names: [String] {
        lock.withLock { writtenNames }
    }

    var mainThreadFlags: [Bool] {
        lock.withLock { writesOnMainThread }
    }

    func write(_ data: Data, to url: URL, delayFirst: TimeInterval = 0) throws {
        let attempt = lock.withLock { () -> Int in
            started += 1
            return started
        }
        if shouldFail { throw TemplatesKeeperFixtureError.injected }
        if attempt == 1, delayFirst > 0 { Thread.sleep(forTimeInterval: delayFirst) }
        let draft = try JSONDecoder().decode(TemplatesDraftKeeper.KeptDraft.self, from: data)
        try data.write(to: url, options: .atomic)
        lock.withLock {
            writtenNames.append(draft.name)
            writesOnMainThread.append(Thread.isMainThread)
        }
    }
}

/// A write that stalls on a gate the test holds, so a caller can be observed while the file work
/// is under way. Reads record the name they decoded, to show which write a read saw.
private final class TemplatesKeeperStalledWriteProbe: @unchecked Sendable {
    private let lock = NSLock()
    private let gate = DispatchSemaphore(value: 0)
    private var startedFlag = false
    private var finishedFlag = false
    private var releasedFlag = false
    private var recordedReadNames: [String] = []

    var started: Bool { lock.withLock { startedFlag } }
    var finished: Bool { lock.withLock { finishedFlag } }
    var released: Bool { lock.withLock { releasedFlag } }
    var readNames: [String] { lock.withLock { recordedReadNames } }

    func makeOperations() -> TemplatesDraftKeeper.Operations {
        TemplatesDraftKeeper.Operations(
            read: { [weak self] url in
                let data = try Data(contentsOf: url)
                guard let self else { return data }
                if let draft = try? JSONDecoder().decode(TemplatesDraftKeeper.KeptDraft.self, from: data) {
                    self.lock.withLock { self.recordedReadNames.append(draft.name) }
                }
                return data
            },
            write: { [weak self] data, url in
                guard let self else {
                    try data.write(to: url, options: .atomic)
                    return
                }
                self.lock.withLock { self.startedFlag = true }
                self.gate.wait()
                try data.write(to: url, options: .atomic)
                self.lock.withLock { self.finishedFlag = true }
            }
        )
    }

    func release() {
        lock.withLock { releasedFlag = true }
        gate.signal()
    }

    /// Signals the gate from a background thread after a delay, so a caller that waits on the
    /// write fails its assertion instead of hanging the test.
    func releaseAfter(_ delay: TimeInterval) {
        DispatchQueue.global().async { [weak self] in
            Thread.sleep(forTimeInterval: delay)
            self?.release()
        }
    }
}

/// Records the thread each read and removal ran on, to keep file work off the calling thread.
private final class TemplatesKeeperThreadProbe: @unchecked Sendable {
    private let lock = NSLock()
    private var readFlags: [Bool] = []
    private var removeFlags: [Bool] = []

    var readsOnMainThread: [Bool] { lock.withLock { readFlags } }
    var removesOnMainThread: [Bool] { lock.withLock { removeFlags } }

    func recordRead() {
        lock.withLock { readFlags.append(Thread.isMainThread) }
    }

    func recordRemove() {
        lock.withLock { removeFlags.append(Thread.isMainThread) }
    }
}
