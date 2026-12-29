// ───────────────────────────────────────────────────────────────
// MODULE: Folder Drag Rules
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pure rules of dragging a meeting or a folder: which drop place lies under the pointer, what
// a drop there stores, where the line of a new order stands, what a sprung folder does after the
// drag and how far a list scrolls at its edge. Nothing here draws, so a test reaches every rule
// without a window.
import CoreGraphics
import Foundation
import TranscriberCore

// MARK: - 1. PLACES
/// Where a drop place stands. A higher case lies over a lower one: the sidebar can float over the
/// page, and a row of the page over the free room of an empty folder.
enum FolderDragSurface: Int, Comparable {
    case emptyFolder, page, sidebar

    static func < (left: Self, right: Self) -> Bool { left.rawValue < right.rawValue }
}

/// One place a drag can rest on. A nil folder is Unfiled.
struct FolderDropSpot: Hashable {
    let surface: FolderDragSurface
    let folderID: Int64?
    /// Set for a folded sidebar group, which only opens under a resting meeting and takes no drop.
    var sidebarGroup: Int? = nil
}

/// The frame of a drop place on screen.
struct FolderDropZone: Equatable {
    let spot: FolderDropSpot
    let frame: CGRect
}

// MARK: - 2. VERDICT
/// The side of the target on which a moved folder lands.
enum FolderOrderEdge: Equatable {
    case before, after
}

enum FolderDropRefusal: Equatable {
    case alreadyThere, otherLevel, meetingsOnly
}

/// What a drop on a place would do.
enum FolderDropVerdict: Equatable {
    case move(Int64?)
    /// The whole saved order of folders after the drop.
    case order([Int64], FolderOrderEdge)
    case refuse(FolderDropRefusal)
    case ignore

    var stores: Bool {
        switch self {
        case .move, .order: return true
        case .refuse, .ignore: return false
        }
    }
}

// MARK: - 3. RULES
enum FolderDragRules {
    /// The place under the point. Where two lie on each other the upper surface wins. A surface that
    /// covers the point, such as the floating sidebar, keeps the places behind it from taking a drop.
    static func spot(at point: CGPoint, in zones: [FolderDropZone],
                     under cover: FolderDragSurface? = nil) -> FolderDropSpot? {
        zones.filter { zone in zone.frame.contains(point) && cover.map { zone.spot.surface >= $0 } ?? true }
            .max { $0.spot.surface < $1.spot.surface }?.spot
    }

    static func verdict(source: FolderDragSession.Source, spot: FolderDropSpot, folders: [MeetingFolder],
                        meetings: [FolderMeetingRow]) -> FolderDropVerdict {
        if spot.sidebarGroup != nil { return .ignore }
        switch source {
        case .meeting(let id, let from):
            // The free room of an empty folder always names a folder.
            if spot.surface == .emptyFolder && spot.folderID == nil { return .ignore }
            if spot.folderID == from { return .refuse(.alreadyThere) }
            guard meetings.contains(where: { $0.id == id && $0.folderID == from }) else { return .ignore }
            return .move(spot.folderID)
        case .folder(let id):
            guard spot.surface != .emptyFolder else { return .ignore }
            guard let target = spot.folderID else { return .refuse(.meetingsOnly) }
            guard target != id else { return .ignore }
            guard let ids = FolderOrder.moved(id, over: target, in: folders),
                  let start = folders.firstIndex(where: { $0.id == id }),
                  let branch = FolderOrder.branch(target, in: folders) else { return .refuse(.otherLevel) }
            return .order(ids, start < branch.lowerBound ? .after : .before)
        }
    }

    /// Whether a folder the drag opened stays open. It does when the drop went into it or into a
    /// folder inside it. `droppedInto` is nil for a drag that moved no meeting.
    static func keepsOpen(_ sprung: Int64?, droppedInto: Int64??, folders: [MeetingFolder]) -> Bool {
        guard let destination = droppedInto else { return false }
        guard let sprung else { return destination == nil }
        var current = destination
        var seen: Set<Int64> = []
        while let id = current, seen.insert(id).inserted {
            if id == sprung { return true }
            current = folders.first { $0.id == id }?.parentID
        }
        return false
    }

    /// How far a list scrolls in one step while the pointer rests near an edge. `y` counts from the
    /// top of the list. A positive step shows rows further down. The nearer the edge, the faster.
    static func scrollStep(y: CGFloat, height: CGFloat, zone: CGFloat, fastest: CGFloat) -> CGFloat {
        guard zone > 0, height > 0 else { return 0 }
        let band = min(zone, height / 3)
        if y < band { return -fastest * min(1, (band - y) / band) }
        if y > height - band { return fastest * min(1, (y - (height - band)) / band) }
        return 0
    }

    /// The words in the date cells of a lit or refusing row. They are short so they are never cut.
    static func cellWords(_ verdict: FolderDropVerdict) -> String? {
        switch verdict {
        case .move: return "Drop here to move"
        case .refuse(.alreadyThere): return "Already in this folder"
        case .refuse(.otherLevel): return "Same level only"
        case .refuse(.meetingsOnly): return "Meetings only"
        case .order, .ignore: return nil
        }
    }

    /// The whole sentence of a target, for VoiceOver and the plate over the sidebar.
    static func spoken(_ verdict: FolderDropVerdict, spot: FolderDropSpot, folders: [MeetingFolder]) -> String? {
        let name = spot.folderID.flatMap { id in folders.first { $0.id == id }?.name } ?? "Unfiled"
        switch verdict {
        case .move: return "Move to \(name)"
        case .order(_, let edge): return edge == .after ? "Place after \(name)" : "Place before \(name)"
        case .refuse(.alreadyThere): return "Already in this folder"
        case .refuse(.otherLevel): return "Only folders at the same level can swap places"
        case .refuse(.meetingsOnly): return "Only meetings go to Unfiled"
        case .ignore: return nil
        }
    }
}
