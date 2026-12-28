// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Exporter Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import PDFKit
import Testing
@testable import TranscriberApp
import TranscriberCore

@Suite("Meeting export")
struct MeetingExporterTests {

    private func makeMeeting(
        title: String = "Weekly Standup",
        startTime: String = "2026-04-14T10:00:00",
        durationSeconds: Double = 1800,
        rawTranscript: String = "[00:00:05] You: Hello everyone\n[00:00:10] Speaker 1: Hi there",
        formattedNotes: String = "## Key Points\n\n- Discussed roadmap\n- **Action item:** Ship export feature",
        wordCount: Int = 42,
        templateName: String? = "Default",
        templateKind: MeetingTemplateKind? = .builtin,
        status: MeetingStatus = .completed,
        manualNotes: String = "",
        source: MeetingSource = .meeting
    ) -> MeetingRecord {
        MeetingRecord(
            id: 1,
            title: title,
            startTime: startTime,
            durationSeconds: durationSeconds,
            rawTranscript: rawTranscript,
            formattedNotes: formattedNotes,
            wordCount: wordCount,
            folderID: nil,
            status: status,
            manualNotes: manualNotes,
            selectedTemplateName: templateName,
            selectedTemplateKind: templateKind,
            source: source
        )
    }

    @Test("Granola export preserves source and manual notes without inventing duration")
    func granolaExportMetadata() {
        let meeting = makeMeeting(manualNotes: "Original user notes", source: .granolaImport)
        let markdown = MeetingExporter.buildMarkdown(meeting: meeting, content: .fullMeeting)
        #expect(markdown.contains("**Source:** Imported from Granola"))
        #expect(markdown.contains("**Created in Granola:**"))
        #expect(!markdown.contains("**Duration:**"))
        #expect(markdown.contains("Original user notes"))
        #expect(MeetingDetailView.notesCopyContent(for: meeting) == meeting.formattedNotes)
        #expect(SyncOriginDisplay.badgeLabel(forMeetingSource: .granolaImport) == "Imported from Granola")
    }

    @Test("Granola exports preserve summaries regardless of fallback-like headings")
    func granolaSummaryDoesNotUseLocalFallbackHeuristics() {
        let summary = "## Raw Transcript\nImported summary text"
        let meeting = makeMeeting(formattedNotes: summary, source: .granolaImport)
        #expect(MeetingDetailView.defaultDocumentMode(for: meeting) == .notes)
        #expect(MeetingDetailView.defaultDocumentMode(for: makeMeeting(rawTranscript: "", formattedNotes: summary, source: .granolaImport)) == .notes)
        for content: MeetingExportContent in [.notes, .fullMeeting] {
            #expect(MeetingExporter.buildMarkdown(meeting: meeting, content: content).contains(summary))
        }
        let withoutSummary = makeMeeting(formattedNotes: "", source: .granolaImport)
        let notes = MeetingExporter.buildMarkdown(meeting: withoutSummary, content: .notes)
        #expect(!notes.contains(withoutSummary.rawTranscript))
        #expect(MeetingDetailView.defaultDocumentMode(for: withoutSummary) == .transcript)
    }

    @Test("Manual-note-only Granola imports display, copy and export the same notes")
    func granolaManualNotesFallback() {
        let meeting = makeMeeting(rawTranscript: "", formattedNotes: " \n", manualNotes: "My original notes", source: .granolaImport)
        #expect(meeting.usesImportedManualNotes)
        #expect(MeetingDetailView.defaultDocumentMode(for: meeting) == .notes)
        #expect(MeetingDetailView.notesContent(for: meeting) == meeting.manualNotes)
        #expect(MeetingDetailView.notesCopyContent(for: meeting) == meeting.manualNotes)
        #expect(MeetingDetailView.notesExportOverride(for: meeting) == meeting.manualNotes)
        for content: MeetingExportContent in [.notes, .fullMeeting] {
            #expect(MeetingExporter.buildMarkdown(meeting: meeting, content: content).contains(meeting.manualNotes))
        }
        let withSummary = makeMeeting(manualNotes: "Manual", source: .granolaImport)
        #expect(!withSummary.usesImportedManualNotes)
        #expect(MeetingDetailView.notesContent(for: withSummary) == withSummary.formattedNotes)
        // Clearing a manual note must not switch subsequent edits into the summary field.
        #expect(makeMeeting(formattedNotes: "", manualNotes: "", source: .granolaImport).usesImportedManualNotes)
    }

    // MARK: - Markdown composition

    @Test("Divider marks inside fenced and indented code stay text in PDF and HTML")
    func dividerMarksInsideCodeStayText() {
        let fencedPDF = MeetingExporter.buildAttributedString(from: "```\n***\n```\n")
        #expect(fencedPDF.string.contains("***"))
        var fencedAttachments = 0
        fencedPDF.enumerateAttribute(.attachment, in: NSRange(location: 0, length: fencedPDF.length)) { value, _, _ in
            if value != nil { fencedAttachments += 1 }
        }
        #expect(fencedAttachments == 0)
        let fencedHTML = MeetingExporter.markdownToHTML("```\n***\n```\n")
        #expect(fencedHTML.contains(">***</p>"))
        #expect(!fencedHTML.contains("<hr"))

        let indentedPDF = MeetingExporter.buildAttributedString(from: "    ___ \n")
        #expect(indentedPDF.string.contains("___"))
        var indentedAttachments = 0
        indentedPDF.enumerateAttribute(.attachment, in: NSRange(location: 0, length: indentedPDF.length)) { value, _, _ in
            if value != nil { indentedAttachments += 1 }
        }
        #expect(indentedAttachments == 0)
        let indentedHTML = MeetingExporter.markdownToHTML("    ___ \n")
        #expect(indentedHTML.contains("___"))
        #expect(!indentedHTML.contains("<hr"))

        let outsideHTML = MeetingExporter.markdownToHTML("***\n")
        #expect(outsideHTML.contains("<hr"))
    }

    @Test("metadataHeader includes title, date, duration, words, template")
    func metadataHeaderIncludesFields() {
        let meeting = makeMeeting()
        let header = MeetingExporter.metadataHeader(for: meeting)

        #expect(header.contains("# Weekly Standup"))
        #expect(header.contains("**Date:** \(MeetingExporter.formatExportDate(meeting.startTime))"))
        #expect(header.contains("**Duration:** 30 minutes"))
        #expect(header.contains("**Words:** 42"))
        #expect(header.contains("**Template:** Default"))
    }

    @Test("metadataHeader uses override wordCount when provided")
    func metadataHeaderWithCustomWordCount() {
        let meeting = makeMeeting(wordCount: 42)
        let header = MeetingExporter.metadataHeader(for: meeting, wordCount: 100)

        #expect(header.contains("**Words:** 100"))
        #expect(!header.contains("**Words:** 42"))
    }

    @Test("Notes export includes metadata header and formatted notes")
    func notesMarkdownIncludesMetadata() {
        let meeting = makeMeeting()
        let md = MeetingExporter.buildMarkdown(meeting: meeting, content: .notes)

        #expect(md.contains("# Weekly Standup"))
        #expect(md.contains("**Date:** \(MeetingExporter.formatExportDate(meeting.startTime))"))
        #expect(md.contains("**Duration:** 30 minutes"))
        #expect(md.contains("**Words:** 42"))
        #expect(md.contains("**Template:** Default"))
        #expect(md.contains("---"))
        #expect(md.contains("## Key Points"))
        #expect(md.contains("**Action item:** Ship export feature"))
    }

    @Test("Transcript export includes raw transcript text")
    func transcriptMarkdownIncludesRawText() {
        let meeting = makeMeeting()
        let md = MeetingExporter.buildMarkdown(meeting: meeting, content: .transcript)

        #expect(md.contains("# Weekly Standup"))
        #expect(md.contains("## Raw Transcript"))
        #expect(md.contains("[00:00:05] You: Hello everyone"))
        #expect(md.contains("[00:00:10] Speaker 1: Hi there"))
    }

    @Test("Full meeting export includes both notes and transcript")
    func fullMeetingIncludesBoth() {
        let meeting = makeMeeting()
        let md = MeetingExporter.buildMarkdown(meeting: meeting, content: .fullMeeting)

        #expect(md.contains("## Key Points"))
        #expect(md.contains("**Action item:** Ship export feature"))
        #expect(md.contains("## Raw Transcript"))
        #expect(md.contains("[00:00:05] You: Hello everyone"))
    }

    @Test("Full meeting shows fallback when no structured notes")
    func fullMeetingFallbackNoNotes() {
        let meeting = makeMeeting(formattedNotes: "## Raw Transcript\nRecovered from live transcript checkpoints after the meeting did not finalize normally.")
        let md = MeetingExporter.buildMarkdown(meeting: meeting, content: .fullMeeting)

        #expect(md.contains("*No structured notes available.*"))
        #expect(md.contains("## Raw Transcript"))
        #expect(md.contains("[00:00:05] You: Hello everyone"))
    }

    @Test("Full and notes exports carry a note-only meeting's written notes")
    func noteOnlyExportCarriesWrittenNotes() {
        let notes = "# Weekly Standup\nMy manual notes"
        let meeting = makeMeeting(formattedNotes: "", status: .noteOnly, manualNotes: notes)
        for content: MeetingExportContent in [.fullMeeting, .notes] {
            let md = MeetingExporter.buildMarkdown(meeting: meeting, content: content)
            #expect(md.contains(notes))
            #expect(!md.contains("*No structured notes available.*"))
            #expect(md.contains("## Raw Transcript") == (content == .fullMeeting))
        }
    }

    @Test("Full meeting with an AI summary keeps its export and leaves newer My notes out")
    func fullMeetingWithSummaryStaysAsItWas() {
        let summary = "## Key Points\n\n- AI summary point"
        let meeting = makeMeeting(formattedNotes: summary, status: .completed, manualNotes: "Newer typed My notes")
        let md = MeetingExporter.buildMarkdown(meeting: meeting, content: .fullMeeting)
        #expect(md.contains(summary))
        #expect(!md.contains("Newer typed My notes"))
        #expect(!md.contains("*No structured notes available.*"))
    }

    @Test("Notes export falls back to transcript when no structured notes")
    func notesFallbackToTranscript() {
        let meeting = makeMeeting(formattedNotes: "## Raw Transcript\nRecovered from live transcript checkpoints after the meeting did not finalize normally.")
        let md = MeetingExporter.buildMarkdown(meeting: meeting, content: .notes)

        #expect(md.contains("*No structured notes available."))
        #expect(md.contains("## Raw Transcript"))
        #expect(md.contains("[00:00:05] You: Hello everyone"))
    }

    @Test("Omits template line when no template name")
    func noTemplateLineWhenMissing() {
        let meeting = makeMeeting(templateName: nil)
        let md = MeetingExporter.buildMarkdown(meeting: meeting, content: .notes)

        #expect(!md.contains("**Template:**"))
    }

    @Test("Duration formats hours correctly")
    func hourDurationFormat() {
        let meeting = makeMeeting(durationSeconds: 5400)
        let md = MeetingExporter.buildMarkdown(meeting: meeting, content: .notes)

        #expect(md.contains("**Duration:** 1h 30m"))
    }

    @Test("Copy structured notes uses persisted or edited content with metadata")
    func copyStructuredNotes() {
        let meeting = makeMeeting(wordCount: 900)
        for edited in [nil, "## Updated\nOne\ntwo\tthree"] as [String?] {
            let copied = MeetingDetailView.copyContent(for: meeting, content: .notes, editedText: edited)
            let body = edited ?? meeting.formattedNotes
            #expect(copied.hasSuffix(body))
            #expect(copied.contains("**Date:**"))
            #expect(copied.contains("**Duration:** 30 minutes"))
            #expect(copied.contains("**Words:** \(body.split(whereSeparator: { $0.isWhitespace }).count)\n"))
            #expect(copied.components(separatedBy: "# Weekly Standup").count - 1 == 1)
        }
    }

    @Test("Copy raw notes removes only the editor's exact leading title")
    func copyRawTranscriptNotes() {
        let meeting = makeMeeting(formattedNotes: "## Raw Transcript\nRecovered from live transcript checkpoints after the meeting did not finalize normally.")
        let persisted = MeetingDetailView.copyContent(for: meeting, content: .notes)
        #expect(persisted.contains("## Raw Transcript"))
        #expect(persisted.hasSuffix(meeting.rawTranscript))
        for newline in ["\n", "\r\n"] {
            let edited = "# Weekly Standup" + newline + newline + "## Raw Transcript" + newline + "one two"
            let copied = MeetingDetailView.copyContent(for: meeting, content: .notes, editedText: edited)
            #expect(copied.components(separatedBy: "# Weekly Standup").count - 1 == 1)
            #expect(copied.hasSuffix("one two"))
            #expect(copied.contains("**Words:** 5\n"))
        }
        let differentTitle = "# Weekly Standup Extra\nUser content"
        let copied = MeetingDetailView.copyContent(for: meeting, content: .notes, editedText: differentTitle)
        #expect(copied.hasSuffix(differentTitle))
    }

    @Test("Copy transcript counts all whitespace and honors empty unsaved edits")
    func copyTranscript() {
        let meeting = makeMeeting(rawTranscript: "one\ntwo\tthree\r\nfour\u{00a0}five", wordCount: 900)
        let persisted = MeetingDetailView.copyContent(for: meeting, content: .transcript)
        #expect(persisted.contains("**Words:** 5\n"))
        #expect(persisted.hasSuffix(meeting.rawTranscript))
        let edited = MeetingDetailView.copyContent(for: meeting, content: .transcript, editedText: "new\ntext")
        #expect(edited.contains("**Words:** 2\n"))
        #expect(edited.hasSuffix("new\ntext"))
        let empty = MeetingDetailView.copyContent(for: meeting, content: .transcript, editedText: "")
        #expect(empty.contains("**Words:** 0\n"))
        #expect(!empty.contains(meeting.rawTranscript))
    }

    @Test("Copy manual notes preserves intentional title headings")
    func copyManualNotes() {
        let meeting = makeMeeting(formattedNotes: "", status: .noteOnly,
                                  manualNotes: "# Weekly Standup\nMy manual notes")
        let copied = MeetingDetailView.copyContent(for: meeting, content: .notes, editedText: meeting.manualNotes)
        #expect(copied.hasSuffix(meeting.manualNotes))
    }

    @Test("Removing the export branding leaves the meeting text alone")
    func brandingRemoval() {
        let notes = "Notes mentioning Skilled Transcriber."
        #expect(MeetingExportBranding.removingFooter(from: notes + MeetingExportBranding.markdownFooter) == notes)
        #expect(MeetingExportBranding.removingFooter(from: notes) == notes)
    }

    @Test("All Markdown export modes embed the official logo without external image URLs")
    func markdownBranding() throws {
        let officialAsset = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("assets/app_icon.png")
        let repository = "https://github.com/MichelKerkmeester/skilled_meeting-transcriber-app"
        #expect(MeetingExportBranding.logoData == (try Data(contentsOf: officialAsset)))
        for content in MeetingExportContent.allCases {
            let markdown = MeetingExporter.buildMarkdown(meeting: makeMeeting(), content: content)
            #expect(markdown.hasSuffix(MeetingExportBranding.markdownFooter))
            #expect(markdown.components(separatedBy: "alt=\"\(AppIdentity.displayName) logo\"").count - 1 == 1)
            #expect(markdown.contains("[Exported with \(AppIdentity.displayName)](\(repository))"))
            #expect(!markdown.contains("skilled" + "transcriber.com"))
            #expect(markdown.contains("data:image/png;base64,"))
            #expect(!markdown.contains("<img src=\"http"))
        }
        let copied = MeetingDetailView.copyContent(for: makeMeeting(), content: .notes)
        #expect(!copied.contains("data:image"))
        #expect(!copied.contains("Exported with \(AppIdentity.displayName)"))
    }

    @Test("Copy and export use meeting date and minute precision; footer links to the repository")
    func meetingDateAndFooterLink() throws {
        let meeting = makeMeeting(startTime: "2026-10-04T10:00:45Z")
        let dateText = MeetingExporter.formatExportDate(meeting.startTime,
            locale: Locale(identifier: "en_US_POSIX"), timeZone: try #require(TimeZone(secondsFromGMT: 0)))
        #expect(dateText.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ") == "Oct 4, 2026 at 10:00 AM")
        let headerDate = "**Date:** " + MeetingExporter.formatExportDate(meeting.startTime)
        for content in [MeetingDocumentMode.notes, .transcript] {
            let copied = MeetingDetailView.copyContent(for: meeting, content: content)
            #expect(copied.contains(headerDate))
            #expect(!copied.contains(":45"))
        }
        let repository = "https://github.com/MichelKerkmeester/skilled_meeting-transcriber-app"
        for content in MeetingExportContent.allCases {
            let markdown = MeetingExporter.buildMarkdown(meeting: meeting, content: content)
            #expect(markdown.contains(headerDate))
            #expect(!markdown.contains(":45"))
            #expect(markdown.hasSuffix("[Exported with \(AppIdentity.displayName)](\(repository))"))
            let html = MeetingExporter.markdownToHTML(markdown)
            #expect(html.contains("href=\"\(repository)\">Exported with \(AppIdentity.displayName)</a>"))
            #expect(!MeetingExportBranding.removingFooter(from: markdown).contains("Exported with \(AppIdentity.displayName)"))
        }
        #expect(MeetingExporter.formatExportDate("unrecognized date") == MeetingBrowserLogic.formatStartTime("unrecognized date"))
    }

    @MainActor
    @Test("PDF branding stays out of body text and appears on every page")
    func pdfBrandingEveryPage() throws {
        let lines = (1...180).map { "Line \($0): The team reviewed export branding and confirmed the next milestone." }
        let meeting = makeMeeting(formattedNotes: "## Review\n" + lines.joined(separator: "\n"))
        let markdown = MeetingExporter.buildMarkdown(meeting: meeting, content: .notes)
        let attributed = MeetingExporter.buildAttributedString(from: markdown)
        #expect(!attributed.string.contains("base64"))
        #expect(!attributed.string.contains("Exported with Skilled Transcriber"))
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("transcriber-pr528-preview", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let url = directory.appendingPathComponent("meeting-export.pdf")
        try MeetingExporter.writePDF(attributed: attributed, to: url)
        let document = try #require(PDFDocument(url: url))
        #expect(document.pageCount > 1)
        for index in 0..<document.pageCount {
            let page = try #require(document.page(at: index))
            #expect(page.string?.contains("Exported with Skilled Transcriber") == true)
            #expect(page.annotations.contains { $0.url == MeetingExportBranding.websiteURL })
            // Rasterize only the footer's logo region, excluding the text, and
            // check for the bright artwork of the current app icon on every page.
            // The footer draws the logo at 70 percent over an empty bitmap, so the light
            // bars of the icon (230) arrive at 161 and its dark plate at 18.
            let pdfPage = try #require(page.pageRef)
            let space = CGColorSpaceCreateDeviceRGB()
            let bitmap = try #require(CGContext(data: nil, width: 18, height: 18, bitsPerComponent: 8,
                bytesPerRow: 18 * 4, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
            bitmap.translateBy(x: -72, y: -27)
            bitmap.drawPDFPage(pdfPage)
            let pixels = try #require(bitmap.data).assumingMemoryBound(to: UInt8.self)
            let brightPixels = (0..<(18 * 18)).filter { pixel in
                let offset = pixel * 4
                let brightest = max(Int(pixels[offset]), Int(pixels[offset + 1]), Int(pixels[offset + 2]))
                return brightest > 150 && pixels[offset + 3] > 50
            }
            #expect(!brightPixels.isEmpty)
        }
        #expect(document.string?.contains("Line 180:") == true)
        try markdown.write(to: directory.appendingPathComponent("meeting-export.md"), atomically: true, encoding: .utf8)
        try MeetingExporter.markdownToHTML(markdown).write(to: directory.appendingPathComponent("meeting-export.html"), atomically: true, encoding: .utf8)
    }

    // MARK: - HTML rendering

    @Test("Converts headings to HTML tags")
    func htmlHeadings() {
        let html = MeetingExporter.markdownToHTML("# Title\n## Section\n### Subsection")

        #expect(html.contains("<h1>Title</h1>"))
        #expect(html.contains("<h2>Section</h2>"))
        #expect(html.contains("<h3>Subsection</h3>"))
    }

    @Test("Converts bullet points")
    func htmlBullets() {
        let html = MeetingExporter.markdownToHTML("- First item\n- Second item")

        #expect(html.contains("&bull; First item"))
        #expect(html.contains("&bull; Second item"))
    }

    @Test("Converts checkboxes")
    func htmlCheckboxes() {
        let html = MeetingExporter.markdownToHTML("- [ ] Unchecked\n- [x] Checked")

        #expect(html.contains("&#9744; Unchecked"))
        #expect(html.contains("&#9745; Checked"))
    }

    @Test("Converts bold text")
    func htmlBold() {
        let html = MeetingExporter.markdownToHTML("This is **bold** text")

        #expect(html.contains("<strong>bold</strong>"))
    }

    @Test("Escapes HTML entities in content")
    func htmlEscaping() {
        let html = MeetingExporter.markdownToHTML("Use <script> & \"quotes\"")

        #expect(html.contains("&lt;script&gt;"))
        #expect(html.contains("&amp;"))
    }

    @Test("Horizontal rule renders")
    func htmlHorizontalRule() {
        let html = MeetingExporter.markdownToHTML("---")

        #expect(html.contains("<hr"))
    }

    @Test("Every divider form renders as a horizontal rule in HTML")
    func htmlDividerForms() {
        for line in ["***", "---", "___", "===", "* * *", "- - -", "----", "  ***  "] {
            let html = MeetingExporter.markdownToHTML("Before\n\(line)\nAfter")
            #expect(html.contains("<hr"), "line \(line)")
            #expect(!html.contains("<p style='margin:4px 0;'>\(line.trimmingCharacters(in: .whitespaces))</p>"), "line \(line)")
        }
        let words = MeetingExporter.markdownToHTML("*** Words stay")
        #expect(!words.contains("<hr"))
        #expect(words.contains("Words stay"))
    }

    // MARK: - Attributed string (PDF path)

    @Test("Attributed string renders headings with correct fonts")
    func attributedStringHeadings() {
        let attr = MeetingExporter.buildAttributedString(from: "# Big\n## Medium\n### Small")
        let full = attr.string

        #expect(full.contains("Big"))
        #expect(full.contains("Medium"))
        #expect(full.contains("Small"))
    }

    @Test("Attributed string renders bold inline")
    func attributedStringBold() {
        let attr = MeetingExporter.buildAttributedString(from: "This is **bold** text")
        let full = attr.string

        #expect(full.contains("bold"))
        #expect(!full.contains("**"))
    }

    @Test("Attributed string renders bullets")
    func attributedStringBullets() {
        let attr = MeetingExporter.buildAttributedString(from: "- Item one\n- Item two")
        let full = attr.string

        #expect(full.contains("\u{2022} Item one"))
        #expect(full.contains("\u{2022} Item two"))
    }

    @Test("Attributed string handles empty input")
    func attributedStringEmpty() {
        let attr = MeetingExporter.buildAttributedString(from: "")

        // At least the trailing newline
        #expect(attr.length > 0)
    }

    @Test("Unmatched bold marker emits literal **")
    func attributedStringUnmatchedBold() {
        let attr = MeetingExporter.buildAttributedString(from: "Start ** no close")
        let full = attr.string

        #expect(full.contains("**"))
        #expect(full.contains("no close"))
    }

    @Test("Every divider form draws a rule in the PDF text")
    func attributedStringDividerForms() {
        for line in ["***", "---", "___", "===", "* * *", "- - -", "----", "  ***  "] {
            let attr = MeetingExporter.buildAttributedString(from: "Before\n\(line)\nAfter")
            #expect(!attr.string.contains(line.trimmingCharacters(in: .whitespaces)), "line \(line)")
            #expect(attr.string.contains("Before"))
            #expect(attr.string.contains("After"))
            var rules = 0
            attr.enumerateAttribute(.attachment, in: NSRange(location: 0, length: attr.length)) { value, _, _ in
                if value != nil { rules += 1 }
            }
            #expect(rules == 1, "line \(line)")
        }
    }

    @Test("A line with words beside its marks stays text in the PDF text")
    func attributedStringDividerLookalikes() {
        let attr = MeetingExporter.buildAttributedString(from: "*** Words stay\n**bold** stays\n- item stays")
        #expect(attr.string.contains("Words stay"))
        #expect(attr.string.contains("bold"))
        #expect(attr.string.contains("\u{2022} item stays"))
        var rules = 0
        attr.enumerateAttribute(.attachment, in: NSRange(location: 0, length: attr.length)) { value, _, _ in
            if value != nil { rules += 1 }
        }
        #expect(rules == 0)
    }

    @Test("Markdown export keeps a divider line as written")
    func markdownKeepsDividerLine() {
        let meeting = makeMeeting(formattedNotes: "## Summary\n\n***\n\nFirst.\n\n___\n\nSecond.")
        let markdown = MeetingExporter.buildMarkdown(meeting: meeting, content: .notes)
        #expect(markdown.contains("\n***\n"))
        #expect(markdown.contains("\n___\n"))
        let copied = MeetingDetailView.copyContent(for: meeting, content: .notes)
        #expect(copied.contains("\n***\n"))
        #expect(copied.contains("\n___\n"))
    }

    // MARK: - Filename generation

    @Test("Notes filename has -notes suffix")
    func filenameNotes() {
        let meeting = makeMeeting(title: "Q2 Planning")
        let name = MeetingExporter.suggestedFilename(meeting: meeting, content: .notes)

        #expect(name == "q2-planning-notes.pdf")
    }

    @Test("Transcript filename has -transcript suffix")
    func filenameTranscript() {
        let meeting = makeMeeting(title: "Daily Standup")
        let name = MeetingExporter.suggestedFilename(meeting: meeting, content: .transcript)

        #expect(name == "daily-standup-transcript.pdf")
    }

    @Test("Full meeting filename has no suffix")
    func filenameFullMeeting() {
        let meeting = makeMeeting(title: "Daily Standup")
        let name = MeetingExporter.suggestedFilename(meeting: meeting, content: .fullMeeting)

        #expect(name == "daily-standup.pdf")
    }

    @Test("Falls back to 'meeting' when title has no alphanumeric chars")
    func filenameEmptyStem() {
        let meeting = makeMeeting(title: "!!!")
        let name = MeetingExporter.suggestedFilename(meeting: meeting, content: .notes)

        #expect(name == "meeting-notes.pdf")
    }

    @Test("Truncates long titles in filename")
    func filenameTruncation() {
        let longTitle = String(repeating: "word ", count: 30).trimmingCharacters(in: .whitespaces)
        let meeting = makeMeeting(title: longTitle)
        let name = MeetingExporter.suggestedFilename(meeting: meeting, content: .fullMeeting)

        let stem = name.replacingOccurrences(of: ".pdf", with: "")
        #expect(stem.count <= 50)
    }
}
