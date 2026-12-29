// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Links Line
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The other meetings a meeting belongs with, on one quiet line under its date: the meeting it
// follows up, the ones that followed it, and the related meetings while the page has no room for
// the right column that lists them.
import SwiftUI
import TranscriberCore

// MARK: - 1. LINKS

/// The follow-up thread of one meeting, reduced to the titles the line shows.
struct MeetingLinks: Equatable {
    struct Link: Equatable, Identifiable {
        let id: Int64
        let title: String
    }

    var predecessor: Link? = nil
    var successors: [Link] = []
    var threadCount = 0

    /// Whether the line has anything to say. A live page names only the meeting it follows.
    func isEmpty(isLive: Bool, relatedCount: Int) -> Bool {
        if isLive { return predecessor == nil }
        return predecessor == nil && successors.isEmpty && relatedCount == 0
    }

    /// The count is worth its room once the thread holds more than the two meetings the links name.
    var countText: String? {
        threadCount > 2 ? MeetingCopy.Links.threadCount(threadCount) : nil
    }

    static func successorsTitle(_ count: Int) -> String { MeetingCopy.Links.followUpsTitle(count) }
    static func relatedTitle(_ count: Int) -> String { MeetingCopy.Links.relatedTitle(count) }
}

extension MeetingLinks {
    init(_ context: MeetingThreadContext) {
        predecessor = context.predecessor.map { Link(id: $0.id, title: $0.title) }
        successors = context.successors.map { Link(id: $0.id, title: $0.title) }
        threadCount = context.count
    }
}

// MARK: - 2. RELATED MENU

enum MeetingRelatedMenu {
    /// The rail's two groups as menu rows, with the rest behind Show more, a page of its own.
    static func sections(model: ContextRailModel, open: @escaping (Int64) -> Void) -> [TranscriberActionSection] {
        func section(_ group: ContextRailModel.RelatedGroup, prefix: String) -> TranscriberActionSection {
            TranscriberActionSection(id: "\(prefix)-\(group.id)", title: group.title, actions: group.rows.map { row -> TranscriberAction in
                var action = TranscriberAction(id: "\(prefix)-\(row.meetingID)", title: row.title,
                                               symbol: "waveform") { open(row.meetingID) }
                // Under the title, so the day and time never cut it.
                action.subtitle = row.whenLabel.isEmpty ? nil : row.whenLabel
                return action
            })
        }
        let first = ContextRailModel.relatedPageStep
        var sections = model.relatedGroups(limit: first).filter { !$0.rows.isEmpty }.map { section($0, prefix: "related") }
        if model.relatedCount > first {
            let all = model.relatedGroups(limit: model.relatedCount).map { section($0, prefix: "all") }
            sections.append(TranscriberActionSection(id: "related-more", actions: [
                TranscriberAction(id: "related-more", title: MeetingCopy.Links.showMore, symbol: "ellipsis", children: all),
            ]))
        }
        return sections
    }
}

// MARK: - 3. LINE

struct MeetingLinksLine: View {
    let links: MeetingLinks
    /// The related meetings, only while no right column shows them.
    var related: ContextRailModel? = nil
    var isLive = false
    let onOpen: (Int64) -> Void
    let onOpenRelated: (Int64) -> Void

    var body: some View {
        // One row at every width. A tight page shortens the titles and never the words before them,
        // and the size of the thread moves into the help of its links.
        ViewThatFits(in: .horizontal) {
            row(showsThreadCount: true)
            row(showsThreadCount: false)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(MeetingCopy.Links.linkedMeetings)
    }

    private func row(showsThreadCount: Bool) -> some View {
        HStack(spacing: TranscriberTheme.spacing12) {
            thread
            counts(showsThreadCount: showsThreadCount)
        }
    }

    /// Drawn only with a link in it: an empty stack would still take its gap, and the words after it
    /// would leave the left line of the title and the date.
    @ViewBuilder
    private var thread: some View {
        if links.predecessor != nil || (!isLive && !links.successors.isEmpty) {
            HStack(spacing: TranscriberTheme.spacing12) {
                if let predecessor = links.predecessor { link(MeetingCopy.Links.followUpTo, predecessor) }
                if !isLive {
                    if links.successors.count == 1, let next = links.successors.first {
                        link(MeetingCopy.Links.followedBy, next)
                    } else if links.successors.count > 1 {
                        menu(id: "meeting.links.successors", title: MeetingLinks.successorsTitle(links.successors.count),
                             help: MeetingCopy.Links.showFollowUps, sections: [
                                TranscriberActionSection(id: "successors", actions: links.successors.map { next in
                                    TranscriberAction(id: "successor-\(next.id)", title: next.title,
                                                      symbol: "arrow.turn.down.right") {
                                        onOpen(next.id)
                                    }
                                }),
                             ], searches: false)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func counts(showsThreadCount: Bool) -> some View {
        if !isLive, (showsThreadCount && links.countText != nil) || (related?.relatedCount ?? 0) > 0 {
            HStack(spacing: TranscriberTheme.spacing12) {
                if showsThreadCount, let count = links.countText {
                    Text(count)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .transcriberCut(count)
                        .fixedSize()
                }
                if let related, related.relatedCount > 0 {
                    menu(id: "meeting.links.related", title: MeetingLinks.relatedTitle(related.relatedCount),
                         help: MeetingCopy.Links.showRelatedMeetings,
                         sections: MeetingRelatedMenu.sections(model: related, open: onOpenRelated), searches: true)
                }
            }
        }
    }

    private func link(_ words: String, _ target: MeetingLinks.Link) -> some View {
        Button { onOpen(target.id) } label: {
            HStack(spacing: TranscriberTheme.spacing4) {
                Text(words)
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .fixedSize()
                Text(target.title)
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .truncationMode(.tail)
                    .frame(idealWidth: rem(MeetingPageMetrics.linkTitleWidth), alignment: .leading)
            }
            .font(TranscriberTheme.caption())
            .lineLimit(1)
            .frame(minHeight: rem(MeetingPageMetrics.linksLineHeight))
            .contentShape(Rectangle())
        }
        .buttonStyle(.transcriber(.quiet, size: .compact))
        .transcriberHelp(MeetingCopy.Links.openHelp(title: target.title, countText: isLive ? nil : links.countText))
        .accessibilityLabel(MeetingCopy.Links.linkLabel(words: words, title: target.title))
    }

    private func menu(id: String, title: String, help: String, sections: [TranscriberActionSection],
                      searches: Bool) -> some View {
        TranscriberMenuTrigger(itemID: id, title: title, sections: sections, keepsSectionTitles: true,
                               placeholder: MeetingCopy.Links.searchMeetingsPlaceholder, queryLabel: MeetingCopy.Links.searchMeetingsLabel,
                               emptyMessage: MeetingCopy.Links.noMatchingMeetings, help: help,
                               variant: searches ? .listWithField : .list, kind: .quiet) {
            HStack(spacing: TranscriberTheme.spacing4) {
                Text(title)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(title)
                TranscriberTriggerCaret(size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textRow)
            }
            // The side padding sits inside the open plate, so the plate never touches the word or the caret.
            .padding(.horizontal, TranscriberTheme.spacing8)
            .frame(minHeight: rem(MeetingPageMetrics.linksLineHeight))
            .contentShape(Rectangle())
        }
        .fixedSize()
        // The plate hangs outside the text line, so no word moves.
        .padding(.horizontal, -TranscriberTheme.spacing8)
    }
}
