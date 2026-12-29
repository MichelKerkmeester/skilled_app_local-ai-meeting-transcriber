// ───────────────────────────────────────────────────────────────
// MODULE: Interface Finder Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Opens every surface in a hidden window with invented data, reads the Debug-only facts the
// shared parts report, measures the seven interface rules and writes weighted findings.
#if DEBUG
import AppKit
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

// MARK: - 1. RECORDS
struct FinderFinding: Codable, Hashable {
    var id: String
    var page: String
    var element: String
    var rule: Int
    var check: String
    var measured: String
    var state: String
    var picture: String
    var weight: String
    var elements: [String]
}

struct FinderRawFinding: Hashable {
    var rule: Int
    var check: String
    var cause: String
    var page: String
    var element: String
    var measured: String
    var state: String
    var picture: String
    var weight: String
}

struct FinderException: Codable, Hashable {
    var check: String?
    var page: String?
    var element: String?
    var rule: Int?
    var reason: String
}

struct FinderNode: Hashable {
    var label: String
    var value: String
    var help: String
    var role: String
    var identifier: String?
    var hint: String?
    var frame: CGRect?
    var isFocused: Bool
}

struct FinderClickResult: Hashable {
    var element: String
    var label: String
    var typingAfterOnePress: Bool
    var responder: String
}

struct FinderObservation {
    var surface: String
    var page: String
    var width: CGFloat
    var height: CGFloat
    var zoom: Int
    var state: String
    var facts: [InterfaceFactRecord]
    var nodes: [FinderNode]
    var clickResults: [FinderClickResult]
    var focusFacts: [InterfaceFactRecord]
    var picture: String
}

struct FinderDebugNode: Codable {
    var label: String
    var value: String
    var help: String
    var role: String
    var identifier: String?
    var frame: String?
}

struct FinderDebugObservation: Codable {
    var surface: String
    var page: String
    var state: String
    var width: Double
    var height: Double
    var zoom: Int
    var facts: [InterfaceFactRecord]
    var nodes: [FinderDebugNode]
}

struct FinderReport: Codable {
    var generated: String
    var mode: String
    var durationSeconds: Double
    var pageSeconds: [String: Double]
    var matrixRows: Int
    var matrixChoice: String
    var findings: [FinderFinding]
    var reach: [String]
    var unreachable: [String]
    var staleExceptions: [String]
}

// MARK: - 2. MATRIX
struct FinderMatrixRow: Hashable, Codable {
    var week: String
    var privacy: String
    var features: String
    var panel: String
    var width: Int
    var zoom: Int
    var state: String { "w=\(week) p=\(privacy) f=\(features) pn=\(panel) \(width)@\(zoom)" }
}

enum FinderMatrix {
    static let weeks = ["empty", "full"]
    static let privacies = ["on", "off"]
    static let featuresSet = ["on", "off"]
    static let panels = ["open", "closed"]
    static let sizes = [1024, 1440, 1920, 2560]
    static let zooms = [100, 150]

    static let base = FinderMatrixRow(week: "full", privacy: "off", features: "on",
                                      panel: "closed", width: 1440, zoom: 100)

    /// A deterministic greedy covering array over the six dimensions. Every pair of values from
    /// any two dimensions meets in at least one row, while the full product stays untouched.
    static func pairwiseRows() -> [FinderMatrixRow] {
        let candidates: [FinderMatrixRow] = weeks.flatMap { week in
            privacies.flatMap { privacy in
                featuresSet.flatMap { features in
                    panels.flatMap { panel in
                        sizes.flatMap { width in
                            zooms.map { zoom in
                                FinderMatrixRow(week: week, privacy: privacy, features: features,
                                                panel: panel, width: width, zoom: zoom)
                            }
                        }
                    }
                }
            }
        }
        func pairs(of row: FinderMatrixRow) -> Set<String> {
            var set = Set<String>()
            let values = [row.week, row.privacy, row.features, row.panel,
                          String(row.width), String(row.zoom)]
            for i in 0..<values.count {
                for j in (i + 1)..<values.count {
                    set.insert("\(i)=\(values[i])|\(j)=\(values[j])")
                }
            }
            return set
        }
        let rowPairs = candidates.map(pairs(of:))
        let allPairs = rowPairs.reduce(into: Set<String>()) { $0.formUnion($1) }
        var uncovered = allPairs
        var chosen: [FinderMatrixRow] = []
        while !uncovered.isEmpty {
            var best = 0
            var bestGain = -1
            for index in candidates.indices {
                let gain = rowPairs[index].intersection(uncovered).count
                if gain > bestGain {
                    bestGain = gain
                    best = index
                }
            }
            chosen.append(candidates[best])
            uncovered.subtract(rowPairs[best])
        }
        return chosen
    }
}

// MARK: - 3. CHECKS
enum FinderChecks {
    static let rowRoles: Set<String> = ["button", "field", "searchField", "menuRow"]
    static let sizeRoles: Set<String> = ["buttonLabel", "field", "searchField", "segmentLabel",
                                         "menuRowTitle"]
    static let textRoles: Set<String> = ["buttonLabel", "rowTitle", "menuRowTitle", "eventTitle",
                                         "segmentLabel", "row"]

    static func nodeTooltip(for fact: InterfaceFactRecord, nodes: [FinderNode]) -> String? {
        let key = (fact.text ?? "").isEmpty ? fact.element : (fact.text ?? fact.element)
        if !key.isEmpty {
            for node in nodes {
                let help = node.help.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !help.isEmpty else { continue }
                if node.label.contains(key) || node.value.contains(key) || node.help.contains(key) {
                    return help
                }
            }
        }
        let rect = CGRect(x: fact.x, y: fact.y, width: fact.width, height: fact.height)
        for node in nodes {
            let help = node.help.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !help.isEmpty else { continue }
            if let frame = node.frame {
                let overlap = frame.intersection(rect)
                if !overlap.isNull, overlap.width > 1, overlap.height > 1 { return help }
            }
        }
        return nil
    }

    static func markdownMarks(in text: String) -> [String] {
        var marks = Set<String>()
        var inFence = false
        for line in text.components(separatedBy: "\n") {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("```") || trimmed.hasPrefix("~~~") {
                inFence.toggle()
                continue
            }
            if inFence { continue }
            if line.contains("**") { marks.insert("**") }
            if line.contains("__") { marks.insert("__") }
            if line.contains("`") && !line.contains("```") { marks.insert("`") }
            if trimmed.hasPrefix("#") { marks.insert("#") }
        }
        return marks.sorted()
    }

    static func sameRow(_ a: InterfaceFactRecord, _ b: InterfaceFactRecord) -> Bool {
        let verticalOverlap = min(a.y + a.height, b.y + b.height) - max(a.y, b.y)
        guard verticalOverlap / max(1, min(a.height, b.height)) > 0.5 else { return false }
        let centreA = a.y + a.height / 2
        let centreB = b.y + b.height / 2
        guard abs(centreA - centreB) <= 4 else { return false }
        let gap = max(a.x, b.x) - min(a.x + a.width, b.x + b.width)
        return gap > 0 && gap < 40
    }

    /// Side-by-side peers that must share a height and centre line. A small vertical drift only
    /// links two controls when their heights differ, so unrelated rows stacked near each other
    /// never join through a chain.
    static func rowPeer(_ a: InterfaceFactRecord, _ b: InterfaceFactRecord) -> Bool {
        let verticalOverlap = min(a.y + a.height, b.y + b.height) - max(a.y, b.y)
        let minHeight = max(1, min(a.height, b.height))
        guard verticalOverlap > minHeight * 0.4 else { return false }
        let gap = max(a.x, b.x) - min(a.x + a.width, b.x + b.width)
        guard gap > -2, gap < 24 else { return false }
        return verticalOverlap > minHeight * 0.8 || abs(a.height - b.height) > 1
    }

    static func overlaps(_ frame: CGRect?, _ fact: InterfaceFactRecord) -> Bool {
        guard let frame else { return false }
        let rect = CGRect(x: fact.x, y: fact.y, width: fact.width, height: fact.height)
        let overlap = frame.intersection(rect)
        guard !overlap.isNull, overlap.width > 1, overlap.height > 1 else { return false }
        let own = max(1, min(frame.width * frame.height, rect.width * rect.height))
        return overlap.width * overlap.height / own > 0.4
    }

    static func visible(_ fact: InterfaceFactRecord, nodes: [FinderNode]) -> Bool {
        guard fact.width > 1, fact.height > 1 else { return false }
        guard !nodes.isEmpty else { return true }
        switch fact.role {
        case "field", "searchField":
            return nodes.contains {
                ["AXTextField", "AXTextArea", "AXSearchField"].contains($0.role)
                    && overlaps($0.frame, fact)
            }
        case "button", "segmentLabel", "menuRow", "menuRowTitle":
            return nodes.contains { $0.role == "AXButton" && overlaps($0.frame, fact) }
        default:
            return true
        }
    }

    static func label(for fact: InterfaceFactRecord, nodes: [FinderNode]) -> String {
        let rect = CGRect(x: fact.x, y: fact.y, width: fact.width, height: fact.height)
        for node in nodes {
            let label = node.label.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !label.isEmpty else { continue }
            if let frame = node.frame {
                let overlap = frame.intersection(rect)
                if !overlap.isNull, overlap.width > 1, overlap.height > 1 { return label }
            }
        }
        return fact.element
    }

    static func components(_ facts: [InterfaceFactRecord]) -> [[InterfaceFactRecord]] {
        var parent = Array(facts.indices)
        func find(_ x: Int) -> Int {
            var i = x
            while parent[i] != i { parent[i] = parent[parent[i]]; i = parent[i] }
            return i
        }
        for i in facts.indices {
            for j in facts.indices where j > i && sameRow(facts[i], facts[j]) {
                let a = find(i), b = find(j)
                if a != b { parent[b] = a }
            }
        }
        var groups: [Int: [InterfaceFactRecord]] = [:]
        for i in facts.indices { groups[find(i), default: []].append(facts[i]) }
        return groups.values.filter { $0.count > 1 }
    }

    static func check(_ obs: FinderObservation) -> [FinderRawFinding] {
        let nodes = obs.nodes
        let facts = obs.facts.filter { visible($0, nodes: nodes) }
        var out: [FinderRawFinding] = []
        func add(_ rule: Int, _ check: String, _ cause: String, _ element: String,
                 _ measured: String, weight: String = "P1") {
            out.append(FinderRawFinding(rule: rule, check: check, cause: cause, page: obs.page,
                                        element: element, measured: measured, state: obs.state,
                                        picture: obs.picture, weight: weight))
        }

        // Rule 2: peers in one page share their edges.
        let peopleRegions = facts.filter {
            $0.role == "region" && $0.container == "people.pageContent"
        }
        let searchRows = peopleRegions.filter { $0.element == "people.searchRow" }
        let tableRows = peopleRegions.filter { $0.element == "people.table" }
        if let searchRow = searchRows.first, let table = tableRows.first {
            let searchRight = searchRow.x + searchRow.width
            let tableRight = table.x + table.width
            if searchRight < tableRight - 1 || abs(searchRow.x - table.x) > 1 {
                add(2, "edgesDiffer", "searchRowEdges:people",
                    "People search row ends before the table",
                    "search=\(Int(searchRow.x.rounded()))..\(Int(searchRight.rounded())) "
                        + "table=\(Int(table.x.rounded()))..\(Int(tableRight.rounded()))")
            }
        }
        let search = facts.first { $0.container == "listScreen.search" && $0.width > 1 }
        let content = facts.first { $0.container == "listScreen.content" && $0.width > 1 }
        if let search, let content,
           abs(search.x - content.x) > 1
            || abs((search.x + search.width) - (content.x + content.width)) > 1 {
            add(2, "edgesDiffer", "listScreenSearchContent:\(obs.page)",
                "\(obs.page) search area and content",
                "search=\(Int(search.x)),\(Int(search.x + search.width)) "
                    + "content=\(Int(content.x)),\(Int(content.x + content.width))")
        }

        // Rule 2: neighbours in one row share a height and centre line.
        let controls = facts.filter { rowRoles.contains($0.role) && $0.enabled }
        for i in controls.indices {
            for j in controls.indices where j > i && rowPeer(controls[i], controls[j]) {
                let a = controls[i], b = controls[j]
                let centreA = a.y + a.height / 2
                let centreB = b.y + b.height / 2
                if abs(a.height - b.height) > 1 || abs(centreA - centreB) > 1 {
                    let nameA = label(for: a, nodes: nodes)
                    let nameB = label(for: b, nodes: nodes)
                    add(2, "neighbourHeightOrCentre", "rowHeight:\(obs.page):\(a.row)",
                        "\(nameA), \(nameB)",
                        "heights=\(Int(a.height.rounded())),\(Int(b.height.rounded())) "
                            + "centres=\(Int(centreA.rounded())),\(Int(centreB.rounded()))")
                }
            }
        }

        // Rule 1 and 4: text cut, and cut text without its whole words on hover.
        let cutFacts = facts.filter { fact in
            fact.clipped && fact.neededWidth > fact.givenWidth + 1.5 && fact.enabled
                && textRoles.contains(fact.role)
        }
        for fact in cutFacts {
            var freeRoom = false
            if fact.role == "segmentLabel" {
                freeRoom = true
            } else if fact.role == "eventTitle" {
                let card = facts.first { $0.role == "eventCard" && $0.element == fact.element }
                let available = ((card?.x ?? 0) + (card?.width ?? 0)) - fact.x
                freeRoom = available >= fact.neededWidth + 8
            } else {
                let right = fact.x + fact.width
                let others = facts.filter { other in
                    other.role != fact.role || other.element != fact.element
                }
                let sameBand = others.filter { other in
                    let a = CGRect(x: fact.x, y: fact.y, width: fact.width, height: fact.height)
                    let b = CGRect(x: other.x, y: other.y, width: other.width, height: other.height)
                    let overlap = a.intersection(b)
                    guard !overlap.isNull else { return false }
                    return overlap.height / max(1, min(a.height, b.height)) > 0.5
                }
                let blocker = sameBand.first { other in
                    let left = other.x
                    return left >= right - 2 && left <= right + (fact.neededWidth - fact.givenWidth) + 18
                        && rowRoles.contains(other.role)
                }
                freeRoom = blocker == nil && fact.width > 0
                    && (fact.x + fact.neededWidth > fact.neededWidth)
            }
            if freeRoom {
                add(1, "textCutBesideFreeRoom", "cutText:\(fact.role):\(fact.element)",
                    "\(fact.element) is cut",
                    "needed=\(Int(fact.neededWidth.rounded())) given=\(Int(fact.givenWidth.rounded())) "
                        + "text=\"\(fact.text ?? "")\"")
            }
            let tooltip = nodeTooltip(for: fact, nodes: nodes)
            let full = fact.text ?? fact.element
            let showsFull = tooltip.map { !full.isEmpty && $0.contains(full) } ?? false
            if !showsFull {
                add(4, "cutTextWithoutFullTooltip", "cutTooltip:\(fact.role):\(fact.element)",
                    "\(fact.element) is cut without its full text on hover",
                    "tooltip=\"\(tooltip ?? "")\" full=\"\(full)\"")
            }
        }

        // Rule 1: a menu is no wider than its content needs.
        let panelWidths = facts.compactMap { fact -> Double? in
            guard fact.role == "menuPanel", let detail = fact.detail else { return nil }
            return Double(detail)
        }
        let menuTitles = facts.filter { $0.role == "menuRowTitle" && $0.neededWidth > 0 }
        if let panelWidth = panelWidths.max(), let longest = menuTitles.map(\.neededWidth).max(),
           longest > 0, panelWidth > longest + 160 {
            add(1, "menuWiderThanContent", "menuWidth:\(obs.page)",
                "menu panel is wider than its rows",
                "panel=\(Int(panelWidth.rounded())) longestRow=\(Int(longest.rounded()))")
        }

        // Rule 3: clickable parts show the hand and cover their whole row.
        for fact in facts where fact.enabled && fact.role == "button" && fact.pointer != "hand" {
            add(3, "clickableWithoutHand", "pointer:sharedButton",
                label(for: fact, nodes: nodes), "pointer=\(fact.pointer)")
        }
        for fact in facts where fact.enabled && fact.role == "menuRow" && fact.pointer != "hand" {
            add(3, "clickableWithoutHand", "pointer:menuRow",
                label(for: fact, nodes: nodes), "pointer=\(fact.pointer)")
        }
        for fact in facts where fact.enabled && fact.role == "row"
            && fact.detail == "interactive" && fact.pointer != "hand" {
            add(3, "clickableWithoutHand", "pointer:interactiveRow",
                label(for: fact, nodes: nodes), "pointer=\(fact.pointer)")
        }
        for fact in facts where fact.enabled && fact.role == "row" && fact.detail == "interactive" {
            if fact.reactive.count == 4,
               fact.reactive[3] < fact.height - 1 || fact.reactive[2] < fact.width - 1 {
                add(3, "clickableAreaSmallerThanRow", "reactiveArea:\(fact.element)",
                    fact.element, "row=\(Int(fact.height)) reactive=\(Int(fact.reactive[3]))")
            }
        }
        for result in obs.clickResults where !result.typingAfterOnePress {
            add(3, "clickToTyping", "clickToTyping:\(result.element)",
                result.label, "responder=\(result.responder)")
        }

        // Rule 3: a focus ring stands on the input alone.
        let ringFacts = obs.focusFacts.filter { $0.role == "focusRing" }
        let focusedInputs = obs.focusFacts.filter {
            ($0.role == "field" || $0.role == "searchField") && $0.focused
        }
        for ring in ringFacts {
            let ringRect = CGRect(x: ring.x, y: ring.y, width: ring.width, height: ring.height)
            for field in focusedInputs {
                let fieldRect = CGRect(x: field.x, y: field.y, width: field.width,
                                       height: field.height)
                guard ringRect.contains(CGPoint(x: fieldRect.midX, y: fieldRect.midY)) else { continue }
                if ring.width - field.width > 2.5 || ring.height - field.height > 2.5 {
                    add(3, "ringAroundMoreThanInput", "ringAround:\(field.element)",
                        "focus ring around \(field.element)",
                        "ring=\(Int(ring.width))x\(Int(ring.height)) "
                            + "input=\(Int(field.width))x\(Int(field.height))")
                }
            }
        }

        // Rule 4: icons and icon buttons carry a word or a tooltip.
        for fact in facts where fact.role == "icon" && fact.hasAccessibleLabel {
            let tooltip = nodeTooltip(for: fact, nodes: nodes)
            if tooltip == nil {
                add(4, "iconWithoutWordOrTooltip", "iconTooltip:\(fact.element)",
                    fact.element, "label=\(fact.element) tooltip=none")
            }
        }
        let lettered = CharacterSet.letters
        func hasWord(_ text: String) -> Bool {
            text.unicodeScalars.contains { lettered.contains($0) }
        }
        func coveredByNamedNode(_ node: FinderNode) -> Bool {
            guard let frame = node.frame else { return false }
            return nodes.contains { other in
                guard other.role != "AXButton" || other.frame != frame else { return false }
                let label = other.label.trimmingCharacters(in: .whitespacesAndNewlines)
                let help = other.help.trimmingCharacters(in: .whitespacesAndNewlines)
                guard hasWord(label) || !help.isEmpty, let otherFrame = other.frame else {
                    return false
                }
                let overlap = frame.intersection(otherFrame)
                guard !overlap.isNull else { return false }
                let own = max(1, frame.width * frame.height)
                return overlap.width * overlap.height / own > 0.6
            }
        }
        for node in nodes where node.role == "AXButton" {
            let label = node.label.trimmingCharacters(in: .whitespacesAndNewlines)
            let help = node.help.trimmingCharacters(in: .whitespacesAndNewlines)
            if !hasWord(label) && help.isEmpty {
                if node.frame == nil && (node.identifier ?? "").isEmpty { continue }
                if let frame = node.frame, frame.width < 14 || frame.height < 14 { continue }
                if coveredByNamedNode(node) { continue }
                let identifier = node.identifier?.trimmingCharacters(in: .whitespaces) ?? ""
                let element = identifier.isEmpty ? "icon button" : identifier
                add(4, "iconButtonWithoutWordOrTooltip", "iconButtonWord:\(element)",
                    element, "label=\"\(label)\" tooltip=none")
            }
        }

        // Rule 6: one row, one text size.
        let sized = facts.filter {
            sizeRoles.contains($0.role) && $0.textSize > 0
                && !($0.text ?? "").trimmingCharacters(in: .whitespaces).isEmpty
        }
        for i in sized.indices {
            for j in sized.indices where j > i && sameRow(sized[i], sized[j]) {
                let a = sized[i], b = sized[j]
                if abs(a.textSize - b.textSize) > 0.5 {
                    let nameA = label(for: a, nodes: nodes)
                    let nameB = label(for: b, nodes: nodes)
                    add(6, "rowTextSize", "rowTextSize:\(obs.page):\(a.container ?? "")",
                        "\(nameA)(\(String(format: "%.1f", a.textSize))), "
                            + "\(nameB)(\(String(format: "%.1f", b.textSize)))",
                        "sizes=\(String(format: "%.1f", a.textSize)),"
                            + "\(String(format: "%.1f", b.textSize))")
                }
            }
        }

        // Rule 5: fixed height above a list.
        for fact in facts where fact.role == "fixedHeight" && fact.height > 24 {
            if (fact.text ?? "").trimmingCharacters(in: .whitespaces).isEmpty {
                add(5, "fixedHeightAboveList", "fixedHeight:\(fact.element)",
                    fact.element, "fixedHeight=\(Int(fact.height.rounded()))")
            }
        }

        // Rule 7: gray ink on what a person reads, does or opens.
        for fact in facts where fact.enabled && !fact.ink.isEmpty {
            if InterfaceInkRole.strictSemantics.contains(fact.semantic)
                && InterfaceInkRole.grayRoles.contains(fact.ink) {
                add(7, "grayInk", "grayInk:\(fact.semantic):\(fact.ink)",
                    fact.element,
                    "ink=\(fact.ink) semantic=\(fact.semantic) "
                        + "text=\"\(fact.text ?? fact.element)\"")
            }
        }

        // Stored Markdown marks outside a code block or source editor.
        for node in nodes where node.role != "AXTextArea" {
            let text = [node.label, node.value, node.help].filter { !$0.isEmpty }
                .joined(separator: "\n")
            guard !text.isEmpty else { continue }
            let marks = markdownMarks(in: text)
            if !marks.isEmpty {
                let element = node.identifier ?? String(node.label.prefix(40))
                add(4, "storedMarkdownMarks", "markdown:\(marks.joined())",
                    element.isEmpty ? "visible text" : element,
                    "marks=\(marks.joined(separator: ",")) text=\"\(text.prefix(80))\"")
            }
        }
        return out
    }

    static func finalize(_ raw: [FinderRawFinding],
                         exceptions: [FinderException]) -> ([FinderFinding], [String], [String]) {
        var used = Set<Int>()
        var kept: [FinderRawFinding] = []
        for finding in raw {
            var excepted = false
            for (index, exception) in exceptions.enumerated() {
                let checkOK = exception.check == nil || exception.check == finding.check
                let pageOK = exception.page == nil || exception.page == finding.page
                let ruleOK = exception.rule == nil || exception.rule == finding.rule
                let elementOK = exception.element == nil
                    || finding.element.contains(exception.element!)
                    || finding.cause.contains(exception.element!)
                if checkOK && pageOK && ruleOK && elementOK {
                    used.insert(index)
                    excepted = true
                    break
                }
            }
            if !excepted { kept.append(finding) }
        }
        let stale = exceptions.enumerated().filter { !used.contains($0.offset) }
            .map { "stale exception: \($0.element.reason)" }
        var groups: [String: [FinderRawFinding]] = [:]
        for finding in kept {
            groups["\(finding.rule)|\(finding.check)|\(finding.cause)", default: []]
                .append(finding)
        }
        let weightRank = ["P0": 0, "P1": 1, "P2": 2]
        let findings: [FinderFinding] = groups.keys.sorted().compactMap { key in
            guard let group = groups[key], let first = group.first else { return nil }
            let pages = Set(group.map(\.page)).sorted()
            let elements = Set(group.map { "\($0.page) · \($0.element)" }).sorted()
            let weight = group.map(\.weight).min { weightRank[$0, default: 3] < weightRank[$1, default: 3] }
                ?? "P1"
            let id = String(key.replacingOccurrences(of: " ", with: "-").prefix(60))
            return FinderFinding(
                id: id, page: pages.joined(separator: ", "), element: first.element,
                rule: first.rule, check: first.check,
                measured: group.count == 1 ? first.measured
                    : "\(first.measured) (+\(group.count - 1) more)",
                state: Set(group.map(\.state)).sorted().joined(separator: "; "),
                picture: group.first { !$0.picture.isEmpty }?.picture ?? "",
                weight: weight, elements: elements)
        }
        return (findings, stale, [])
    }
}

// MARK: - 4. PROBES AND FIXTURES
@MainActor
private enum FinderSupport {
    static func setZoom(_ zoom: Int) {
        let step = TranscriberZoomStep(rawValue: zoom) ?? .percent100
        TranscriberTheme.zoom.set(step)
        TranscriberTheme.zoom.setScale(1)
        UserDefaults.standard.removeObject(forKey: TranscriberZoom.preferenceKey)
    }

    static func nodes(of probe: RenderedViewProbe<AnyView>) -> [FinderNode] {
        probe.nodes.map { node in
            FinderNode(label: node.label ?? "", value: node.value ?? "", help: node.help ?? "",
                       role: node.role ?? "", identifier: node.identifier, hint: node.hint,
                       frame: probe.localFrame(node), isFocused: node.isFocused)
        }
    }

    static func nodes(of probe: MeetingPageProbe) -> [FinderNode] {
        probe.allNodes.map { node in
            let screen = node.frame
            var attrs: CGRect?
            if !screen.isNull, screen.width > 0, screen.height > 0 {
                let local = probe.hostWindow.convertFromScreen(screen)
                attrs = CGRect(x: local.minX, y: probe.hostWindow.frame.height - local.maxY,
                               width: local.width, height: local.height)
            }
            return FinderNode(label: node.label ?? "", value: node.value ?? "",
                              help: node.help ?? "", role: node.role ?? "",
                              identifier: node.identifier, hint: node.hint,
                              frame: attrs, isFocused: node.isFocused)
        }
    }

    static let longName = String(String(repeating: "Quillet partner workshop review ", count: 4)
        .prefix(60))

    static func seedFinderData(_ fixture: Fixture) throws {
        let store = fixture.store
        var folders: [Int64] = []
        for chain in 0..<10 {
            var parent: Int64?
            for depth in 0..<4 {
                let name = (chain == 0 && depth == 0)
                    ? longName
                    : "Folder \(chain + 1).\(depth + 1) \(String(repeating: "n", count: 8 + depth * 5))"
                let id = try store.createFolder(name: name, parentID: parent)
                folders.append(id)
                parent = id
            }
        }
        var meetings: [Int64] = []
        let base = SampleLibrary.base
        for index in 0..<300 {
            let title: String
            switch index % 7 {
            case 0: title = longName
            case 1: title = "Customer discovery call \(index) for the northern region"
            case 2: title = "Quarterly planning \(index) with the partner team"
            case 3: title = "Design review \(index)"
            case 4: title = "Launch retro \(index) across every product group"
            case 5: title = "One to one \(index)"
            default: title = "Weekly sync \(index)"
            }
            let start = base.addingTimeInterval(Double(index - 290) * 3_600 * 7)
            let notes = "## Summary\nThe team reviewed item \(index).\n\n"
                + "- [ ] Follow up point \(index)\n- [x] Done item \(index)"
            let id = try store.insertMeeting(
                title: title, calendarEventID: nil, startTime: start,
                endTime: start.addingTimeInterval(1_800),
                rawTranscript: "This is an invented transcript line for meeting \(index).",
                formattedNotes: notes, micAudioPath: nil, systemAudioPath: nil,
                savedRecordingPath: nil,
                folderID: folders.isEmpty ? nil : folders[index % folders.count])
            meetings.append(id)
            if index < 8 {
                let names = ["Avery Quinn", "Jordan Vale", "", "Sam Ortega"]
                let name = names[index % names.count]
                try? store.attachMeetingParticipant(
                    meetingID: id,
                    participant: MeetingParticipantDraft(
                        participantIdentifier: "finder-\(index)-\(name)",
                        displayName: name,
                        emailAddress: name.isEmpty ? nil : "person\(index)@example.com"))
            }
        }
        fixture.controller.syncAppState()
    }

    static func applyMatrix(_ fixture: Fixture, _ row: FinderMatrixRow) {
        fixture.reset()
        fixture.todayNow = row.week == "empty"
            ? SampleLibrary.base.addingTimeInterval(120 * 86_400) : nil
        fixture.appState.privateMode = row.privacy == "on"
        fixture.openPanel = row.panel == "open" ? .actions : .none
        let on = row.features == "on"
        fixture.controller.updateConfig {
            $0.speakerVoiceMemoryEnabled = on
            $0.speakerAutoNamingEnabled = on
            $0.speakerLiveNamesEnabled = on
            $0.meetingAutoStopEnabled = on
            $0.showMeetingNowOverlay = on
            $0.showScheduledMeetingNotifications = on
            $0.showMeetingDetectionNotification = on
            $0.enableComputerUsePlanner = on
        }
        if row.week == "full" {
            fixture.showDrawingMeetings()
        }
    }
}

@MainActor
private final class FinderFixturePool {
    private var fixtures: [FinderMatrixRow: Fixture] = [:]

    func fixture(for row: FinderMatrixRow) throws -> Fixture {
        if let fixture = fixtures[row] { return fixture }
        let fixture = try Fixture.make()
        try FinderSupport.seedFinderData(fixture)
        fixtures[row] = fixture
        return fixture
    }
}

// MARK: - 5. REACH
struct FinderSurface {
    enum Target {
        case dashboard(String)
        case settings(SettingsTab)
        case shot(String)
    }
    var id: String
    var area: String
    var kind: String
    var target: Target
    var stress: Bool = false
}

@MainActor
enum FinderReach {
    static let pageFolders = ["meetings", "meeting", "calendar", "people", "folders",
                              "dictionary", "templates", "dictations", "insights", "chat",
                              "search", "terminal", "models", "settings", "shortcuts",
                              "about", "onboarding", "recording", "sidebar"]

    static let surfaces: [FinderSurface] = {
        var list: [FinderSurface] = []
        let pageTargets: [(String, String, FinderSurface.Target, Bool)] = [
            ("meetings", "Meetings", .dashboard("meetings"), true),
            ("meeting", "Meeting", .dashboard("meeting"), true),
            ("calendar", "Calendar", .dashboard("calendar"), true),
            ("people", "People", .dashboard("people"), true),
            ("folders", "Folders", .dashboard("folders"), false),
            ("dictionary", "Dictionary", .dashboard("dictionary"), true),
            ("templates", "Templates", .dashboard("templates"), false),
            ("dictations", "Dictations", .dashboard("dictations"), false),
            ("insights", "Insights", .dashboard("insights"), false),
            ("chat", "Chat", .dashboard("chat"), false),
            ("search", "Search", .shot("46-panel-global-search"), false),
            ("terminal", "Terminal", .dashboard("terminal"), false),
            ("models", "Models", .dashboard("models"), false),
            ("settings", "Settings", .settings(.general), false),
            ("shortcuts", "Shortcuts", .dashboard("shortcuts"), false),
            ("about", "About", .dashboard("about"), false),
            ("onboarding", "Onboarding", .shot("36-onboarding-welcome"), false),
            ("recording", "Recording", .shot("07-meeting-recording-side-by-side"), false),
            ("sidebar", "Sidebar", .dashboard("sidebar"), false),
        ]
        for (id, area, target, stress) in pageTargets {
            list.append(FinderSurface(id: id, area: area, kind: "page", target: target,
                                      stress: stress))
        }
        list.append(FinderSurface(id: "meetings:week", area: "Meetings", kind: "state",
                                  target: .dashboard("meetings:week"), stress: true))
        list.append(FinderSurface(id: "meetings:today", area: "Meetings", kind: "state",
                                  target: .dashboard("meetings:today")))
        list.append(FinderSurface(id: "people:details", area: "People", kind: "state",
                                  target: .dashboard("people:details"), stress: true))
        list.append(FinderSurface(id: "people:new", area: "People", kind: "state",
                                  target: .shot("42b-new-contact-long-names")))
        for tab in SettingsTab.allCases {
            list.append(FinderSurface(id: "settings:\(tab.rawValue)", area: "Settings",
                                      kind: "settings", target: .settings(tab)))
        }
        let menus = ["menu-lists", "menu-keyboard", "page-menu", "menu-columns",
                     "menu-actual-size"]
        for name in menus {
            list.append(FinderSurface(id: "menu:\(name)", area: "Menus", kind: "menu",
                                      target: .shot(name)))
        }
        let sheets = ["60-stop-warning", "42b-new-contact-long-names", "44-sheet-granola-import",
                      "41-sheet-cleanup-prompts", "45-sheet-iphone-pairing",
                      "40-sheet-meeting-templates", "43-sheet-speaker-assignment",
                      "47-sheet-speaker-backfill", "63-split-recording",
                      "64-screen-sources-windows"]
        for name in sheets {
            list.append(FinderSurface(id: "sheet:\(name)", area: "Sheets", kind: "sheet",
                                      target: .shot(name)))
        }
        let notch = ["48-notch-quill-listening", "49-notch-live-instruction"]
        for name in notch {
            list.append(FinderSurface(id: "notch:\(name)", area: "Notch", kind: "notch",
                                      target: .shot(name)))
        }
        list.append(FinderSurface(id: "notch:bar", area: "Notch", kind: "notch",
                                  target: .shot("notch-bar-with-panel")))
        let notices = ["58-notice-call-end-countdown", "58b-notice-call-end-countdown-final",
                       "58c-notice-call-end-undo", "58d-notice-call-end-signal-lost"]
        for name in notices {
            list.append(FinderSurface(id: "notice:\(name)", area: "Notices", kind: "notice",
                                      target: .shot(name)))
        }
        let pills = ["23h-sidebar-live-meeting", "51-recording-indicator-styles"]
        for name in pills {
            list.append(FinderSurface(id: "pill:\(name)", area: "Recording pill", kind: "pill",
                                      target: .shot(name)))
        }
        let menuBar = ["status-panel-rest", "status-panel-recording"]
        for name in menuBar {
            list.append(FinderSurface(id: "menubar:\(name)", area: "Menu bar", kind: "menuBar",
                                      target: .shot(name)))
        }
        let onboarding = ["36-onboarding-welcome", "37-onboarding-model",
                          "38-onboarding-shortcut", "39-onboarding-access",
                          "39c-onboarding-done"]
        for name in onboarding {
            list.append(FinderSurface(id: "onboarding:\(name)", area: "Onboarding",
                                      kind: "onboarding", target: .shot(name)))
        }
        return list
    }()

}

// MARK: - 6. RUNNER
@MainActor
final class FinderRunner {
    private let pool = FinderFixturePool()
    private var shotsByName: [String: ScreenshotReferenceRenderTests.Shot] = [:]
    private let shotNames: Set<String>
    private let exceptions: [FinderException]

    init() {
        var shots = StateShotCatalog.screens() + StateShotCatalog.components()
        if let empty = try? Fixture.make(empty: true) {
            shots += ScreenCatalog.shots(empty: empty)
        }
        shots += ComponentCatalog.shots()
        for shot in shots { shotsByName[shot.name] = shot }
        shotNames = Set(shotsByName.keys)
        exceptions = Self.loadExceptions()
    }

    static var outputDirectory: URL {
        if let raw = ProcessInfo.processInfo.environment["TRANSCRIBER_FINDER_OUT"], !raw.isEmpty {
            return URL(fileURLWithPath: raw, isDirectory: true)
        }
        return FileManager.default.temporaryDirectory
            .appendingPathComponent("transcriber-finder", isDirectory: true)
    }

    static var exceptionsPath: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("finder-exceptions.json")
    }

    static func loadExceptions() -> [FinderException] {
        guard let data = try? Data(contentsOf: exceptionsPath),
              let list = try? JSONDecoder().decode([FinderException].self, from: data) else {
            return []
        }
        return list
    }

    private func makeDashboardView(_ surface: FinderSurface, target: String,
                                   fixture: Fixture, row: FinderMatrixRow) -> AnyView {
        switch target {
        case "meetings":
            fixture.show(.meetings)
        case "meetings:week":
            fixture.showDrawingMeetings()
        case "meetings:today":
            fixture.showToday()
        case "meeting":
            fixture.open(meeting: fixture.openMeetingID)
        case "calendar":
            fixture.show(.calendar)
        case "people":
            if row.panel == "open" {
                let query = SampleLibrary.people[1]
                if let personID = try? fixture.store.searchMeetingPeople(query: query)
                    .first?.personID {
                    fixture.peopleSelection = PeopleListLogic.personItemID(personID)
                    fixture.peoplePanel = .card
                }
            }
            fixture.show(.people)
        case "people:details":
            let ids = fixture.seedPeopleShot(.panelDrawing, detailsVariant: .panelDrawing)
            fixture.show(.people)
            fixture.peoplePanel = .details
            fixture.peopleSelection = ids["Jordan"].map(PeopleListLogic.personItemID)
            fixture.peopleDetailsEdit = true
        case "folders":
            fixture.show(.meetings)
        case "dictionary":
            fixture.show(.dictionary)
        case "templates":
            fixture.show(.templates)
        case "dictations":
            fixture.show(.dictations)
        case "insights":
            fixture.showInsights(InsightsBoardFixture.wide)
        case "chat":
            fixture.show(.meetingChat)
        case "terminal":
            fixture.show(.terminal)
        case "models":
            fixture.show(.models)
        case "shortcuts":
            fixture.show(.shortcuts)
        case "about":
            fixture.show(.about)
        case "sidebar":
            fixture.show(.meetings)
        case "settings":
            fixture.show(.settings)
            fixture.appState.selectedSettingsTab = .general
        default:
            fixture.show(.meetings)
        }
        return fixture.dashboard
    }

    private func target(for surface: FinderSurface, fixture: Fixture, row: FinderMatrixRow)
        -> (view: AnyView, width: CGFloat, height: CGFloat, zoom: Int)? {
        switch surface.target {
        case .dashboard(let name):
            let view = makeDashboardView(surface, target: name, fixture: fixture, row: row)
            return (view, CGFloat(row.width), 790, row.zoom)
        case .settings(let tab):
            fixture.show(.settings)
            fixture.appState.selectedSettingsTab = tab
            return (fixture.dashboard, CGFloat(row.width), 790, row.zoom)
        case .shot(let name):
            guard let shot = shotsByName[name] else { return nil }
            shot.prepare(fixture)
            let size = shot.terms.size ?? shot.size ?? NSSize(width: 1_225, height: 800)
            return (shot.view(fixture), size.width, size.height, 100)
        }
    }

    private func observe(surface: FinderSurface, row: FinderMatrixRow,
                         fixture: Fixture) async -> FinderObservation? {
        guard let opened = target(for: surface, fixture: fixture, row: row) else { return nil }
        let width = max(320, opened.width)
        let height = max(300, opened.height)
        FinderSupport.setZoom(opened.zoom)
        InterfaceFactCenter.shared.begin(page: surface.id)
        let probe = RenderedViewProbe(opened.view, width: width, height: height)
        await probe.settle(20)
        let facts = probe.facts
        let nodes = FinderSupport.nodes(of: probe)
        var picture = ""
        let raw = FinderChecks.check(FinderObservation(
            surface: surface.id, page: surface.id, width: width, height: height,
            zoom: opened.zoom, state: row.state, facts: facts, nodes: nodes,
            clickResults: [], focusFacts: [], picture: ""))
        if !raw.isEmpty, let image = probe.snapshot(),
           let png = image.representation(using: .png, properties: [:]) {
            let folder = Self.outputDirectory.appendingPathComponent("pictures", isDirectory: true)
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let file = folder.appendingPathComponent(
                "\(surface.id.replacingOccurrences(of: ":", with: "-"))-"
                    + "\(row.width)-\(row.zoom).png")
            try? png.write(to: file)
            picture = "pictures/\(file.lastPathComponent)"
        }
        // Click-to-typing: press each additive action once, then ask who holds the keys.
        var clicks: [FinderClickResult] = []
        if surface.id == "people" || surface.id == "people:details" {
            let additions = ["Add", "Add field", "Add person", "New folder", "New contact"]
            for label in additions {
                guard let node = probe.nodes.first(where: { $0.label == label && $0.role != "AXStaticText" })
                else { continue }
                _ = node.press()
                await probe.settle(12)
                clicks.append(FinderClickResult(element: label, label: label,
                                                typingAfterOnePress: probe.isTypingTarget,
                                                responder: probe.responderName))
            }
        }
        // Focus the first text input and read the ring it draws.
        var focusFacts: [InterfaceFactRecord] = facts
        if let input = probe.nodes.first(where: {
            $0.role == "AXTextField" || $0.role == "AXTextArea"
                || $0.role == "AXSearchField"
        }) {
            input.focus()
            await probe.settle(12)
            focusFacts = probe.facts
        }
        let observation = FinderObservation(
            surface: surface.id, page: surface.id, width: width, height: height,
            zoom: opened.zoom, state: row.state, facts: facts, nodes: nodes,
            clickResults: clicks, focusFacts: focusFacts, picture: picture)
        probe.close()
        InterfaceFactCenter.shared.end()
        return observation
    }

    private func observeMeetingPage(row: FinderMatrixRow) async -> FinderObservation? {
        let width = CGFloat(row.width)
        let height: CGFloat = 790
        FinderSupport.setZoom(row.zoom)
        InterfaceFactCenter.shared.begin(page: "meeting")
        guard let probe = try? await MeetingPageProbe.make(width: width, height: height) else {
            InterfaceFactCenter.shared.end()
            return nil
        }
        await probe.settle(20)
        let facts = probe.facts
        let nodes = FinderSupport.nodes(of: probe)
        var picture = ""
        let raw = FinderChecks.check(FinderObservation(
            surface: "meeting", page: "meeting", width: width, height: height,
            zoom: row.zoom, state: row.state, facts: facts, nodes: nodes,
            clickResults: [], focusFacts: [], picture: ""))
        if !raw.isEmpty, let image = probe.snapshot(),
           let png = image.representation(using: .png, properties: [:]) {
            let folder = Self.outputDirectory.appendingPathComponent("pictures", isDirectory: true)
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let file = folder.appendingPathComponent("meeting-\(row.width)-\(row.zoom).png")
            try? png.write(to: file)
            picture = "pictures/\(file.lastPathComponent)"
        }
        var focusFacts = facts
        if let input = probe.allNodes.first(where: {
            $0.role == "AXTextField" || $0.role == "AXTextArea" || $0.role == "AXSearchField"
        }) {
            input.focus()
            await probe.settle(12)
            focusFacts = probe.facts
        }
        let observation = FinderObservation(
            surface: "meeting", page: "meeting", width: width, height: height,
            zoom: row.zoom, state: row.state, facts: facts, nodes: nodes,
            clickResults: [], focusFacts: focusFacts, picture: picture)
        probe.close()
        InterfaceFactCenter.shared.end()
        return observation
    }

    struct Result {
        var report: FinderReport
        var observations: [FinderObservation]
    }

    func run() async throws -> Result {
        let start = Date()
        let env = ProcessInfo.processInfo.environment
        let onlyPage = env["TRANSCRIBER_FINDER_PAGE"]?.trimmingCharacters(in: .whitespaces)
        let matrix = FinderMatrix.pairwiseRows()
        let matrixNote = "Greedy covering array over week, privacy, features, panel, width and "
            + "zoom: \(matrix.count) rows cover every pair of values at least once; the full "
            + "product would be 128 rows. Stress pages run every row; other surfaces run the "
            + "base row \(FinderMatrix.base.state), and every size and zoom meets on a stress page."
        var selected = FinderReach.surfaces
        if let onlyPage, !onlyPage.isEmpty {
            selected = selected.filter { $0.id == onlyPage }
        }
        let reachableNames = shotNames
        var unfound: [String] = []
        var observations: [FinderObservation] = []
        var pageSeconds: [String: Double] = [:]
        for surface in selected {
            if case .shot(let name) = surface.target, !reachableNames.contains(name) {
                unfound.append("\(surface.id): no shot named \(name) in the picture catalog")
                continue
            }
            let rows = (surface.stress && (onlyPage?.isEmpty ?? true)) ? matrix : [FinderMatrix.base]
            let pageStart = Date()
            for row in rows {
                if surface.id == "meeting" {
                    if let observation = await observeMeetingPage(row: row) {
                        observations.append(observation)
                    }
                    continue
                }
                let fixture: Fixture
                do {
                    if case .shot = surface.target {
                        fixture = try Fixture.make()
                    } else {
                        fixture = try pool.fixture(for: row)
                        FinderSupport.applyMatrix(fixture, row)
                    }
                } catch {
                    unfound.append("\(surface.id): fixture failed: \(error)")
                    continue
                }
                if let observation = await observe(surface: surface, row: row, fixture: fixture) {
                    observations.append(observation)
                }
            }
            pageSeconds[surface.id] = Date().timeIntervalSince(pageStart)
        }
        FinderSupport.setZoom(100)
        let raw = observations.flatMap { observation in
            FinderChecks.check(observation).map { finding -> FinderRawFinding in
                var copy = finding
                if copy.picture.isEmpty { copy.picture = observation.picture }
                return copy
            }
        }
        let applicableExceptions: [FinderException]
        if let onlyPage, !onlyPage.isEmpty {
            applicableExceptions = exceptions.filter { $0.page == nil || $0.page == onlyPage }
        } else {
            applicableExceptions = exceptions
        }
        let (allFindingsUnsorted, stale, _) = FinderChecks.finalize(
            raw, exceptions: applicableExceptions)
        var allFindings = allFindingsUnsorted
        allFindings.sort { ($0.rule, $0.check, $0.page, $0.element)
            < ($1.rule, $1.check, $1.page, $1.element) }
        let report = FinderReport(
            generated: ISO8601DateFormatter().string(from: start),
            mode: (onlyPage?.isEmpty ?? true) ? "full" : "page:\(onlyPage ?? "")",
            durationSeconds: Date().timeIntervalSince(start),
            pageSeconds: pageSeconds,
            matrixRows: matrix.count,
            matrixChoice: matrixNote,
            findings: allFindings,
            reach: FinderReach.surfaces.filter { surface in
                if let onlyPage, !onlyPage.isEmpty { return surface.id == onlyPage }
                return !unfound.contains { $0.hasPrefix(surface.id + ":") }
            }.map(\.id),
            unreachable: unfound,
            staleExceptions: stale)
        return Result(report: report, observations: observations)
    }

    func write(_ result: Result) throws {
        let folder = Self.outputDirectory
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(result.report)
        try data.write(to: folder.appendingPathComponent("findings.json"))
        try markdown(result.report).write(to: folder.appendingPathComponent("findings.md"),
                                          atomically: true, encoding: .utf8)
        if ProcessInfo.processInfo.environment["TRANSCRIBER_FINDER_DEBUG"] == "1" {
            let debug = result.observations.map { obs in
                FinderDebugObservation(
                    surface: obs.surface, page: obs.page, state: obs.state,
                    width: Double(obs.width), height: Double(obs.height), zoom: obs.zoom,
                    facts: obs.facts,
                    nodes: obs.nodes.map { node in
                        FinderDebugNode(
                            label: node.label, value: node.value, help: node.help,
                            role: node.role, identifier: node.identifier,
                            frame: node.frame.map { "\($0)" })
                    })
            }
            let debugData = try encoder.encode(debug)
            try debugData.write(to: folder.appendingPathComponent("facts-debug.json"))
        }
    }

    private func markdown(_ report: FinderReport) -> String {
        var lines = [
            "# Interface finder findings",
            "",
            "Mode: \(report.mode). Duration: \(String(format: "%.1f", report.durationSeconds)) s.",
            report.matrixChoice,
            "",
            "| Weight | Rule | Page | Element | Check | Measured | State | Picture |",
            "| --- | --- | --- | --- | --- | --- | --- | --- |",
        ]
        for finding in report.findings {
            lines.append("| \(finding.weight) | \(finding.rule) | \(finding.page) | "
                + "\(finding.element.replacingOccurrences(of: "|", with: "/")) | "
                + "\(finding.check) | \(finding.measured.replacingOccurrences(of: "|", with: "/"))"
                + " | \(finding.state.replacingOccurrences(of: "|", with: "/")) | "
                + "\(finding.picture) |")
        }
        lines += ["", "## Reach (\(report.reach.count) surfaces)", ""]
        lines += report.reach.map { "- \($0)" }
        lines += ["", "## Unreachable", ""]
        lines += report.unreachable.isEmpty ? ["- none"] : report.unreachable.map { "- \($0)" }
        lines += ["", "## Stale exceptions", ""]
        lines += report.staleExceptions.isEmpty ? ["- none"] : report.staleExceptions.map { "- \($0)" }
        lines.append("")
        return lines.joined(separator: "\n")
    }
}

// MARK: - 7. SUITE
private let finderPageWalkEnabled = ProcessInfo.processInfo.environment["TRANSCRIBER_FINDER"] == "1"

@MainActor
@Suite("InterfaceFinderTests", .serialized)
struct InterfaceFinderTests {
    @Test("every pair of matrix values meets at least once")
    func pairwiseMatrix() {
        let rows = FinderMatrix.pairwiseRows()
        #expect(!rows.isEmpty)
        #expect(rows.count < 128)
        let dims: [(Int, [[String]])] = [
            (0, [FinderMatrix.weeks]), (1, [FinderMatrix.privacies]),
            (2, [FinderMatrix.featuresSet]), (3, [FinderMatrix.panels]),
            (4, FinderMatrix.sizes.map { [String($0)] }), (5, FinderMatrix.zooms.map { [String($0)] }),
        ]
        func values(_ row: FinderMatrixRow, _ index: Int) -> String {
            switch index {
            case 0: return row.week
            case 1: return row.privacy
            case 2: return row.features
            case 3: return row.panel
            case 4: return String(row.width)
            default: return String(row.zoom)
            }
        }
        for i in 0..<dims.count {
            for j in (i + 1)..<dims.count {
                for a in dims[i].1.first ?? [] {
                    for b in dims[j].1.first ?? [] {
                        let met = rows.contains { values($0, i) == a && values($0, j) == b }
                        #expect(met, "pair \(i)=\(a), \(j)=\(b) is missing")
                    }
                }
            }
        }
    }

    @Test("the fact layer records only while the finder holds its gate open")
    func factGate() async {
        FinderSupport.setZoom(100)
        InterfaceFactCenter.shared.end()
        let view = Text("Finder fact probe")
            .interfaceFact("rowTitle", element: "probe", text: "Finder fact probe",
                           font: .systemFont(ofSize: 13), textSize: 13,
                           inkColor: TranscriberTheme.textPrimary, semantic: "value")
            .frame(width: 240, height: 30)
        let off = RenderedViewProbe(AnyView(view), width: 300, height: 80)
        await off.settle(4)
        #expect(off.facts.isEmpty)
        off.close()
        InterfaceFactCenter.shared.begin(page: "fact-test")
        let on = RenderedViewProbe(AnyView(view), width: 300, height: 80)
        await on.settle(8)
        #expect(on.facts.contains { $0.role == "rowTitle" && $0.element == "probe" })
        on.close()
        InterfaceFactCenter.shared.end()
    }

    @Test("the fact layer is compiled out of Release")
    func factLayerDebugOnly() throws {
        let source = try String(contentsOfFile: #filePath, encoding: .utf8)
        _ = source
        let factFile = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .appendingPathComponent("../../sources/native-app/interface-fact.swift")
            .standardizedFileURL
        let text = try String(contentsOf: factFile, encoding: .utf8)
        #expect(text.contains("#if DEBUG"))
        #expect(text.contains("#else"))
        let parts = text.components(separatedBy: "#else")
        #expect(parts.count == 2)
        if parts.count == 2 {
            let release = parts[1]
            #expect(!release.contains("InterfaceFactCenter"))
            #expect(!release.contains("InterfaceFactRecord"))
            #expect(!release.contains("InterfaceFactModifier"))
            #expect(!release.contains("record("))
            #expect(release.contains("self"))
        }
    }

    @Test("each check finds a planted fault of its kind")
    func plantedChecks() {
        func fact(_ role: String, _ element: String, _ x: CGFloat, _ y: CGFloat,
                  _ width: CGFloat, _ height: CGFloat, text: String? = nil,
                  needed: CGFloat? = nil, size: CGFloat = 0, ink: String = "primary",
                  semantic: String = "value", pointer: String = "arrow",
                  row: String = "", container: String? = nil,
                  clipped: Bool = false, enabled: Bool = true,
                  focused: Bool = false, detail: String? = nil) -> InterfaceFactRecord {
            InterfaceFactRecord(
                page: "probe", role: role, element: element, text: text,
                neededWidth: Double(needed ?? text.map { CGFloat($0.count) * 7 } ?? 0),
                givenWidth: Double(width), x: Double(x), y: Double(y),
                width: Double(width), height: Double(height), textSize: Double(size),
                pointer: pointer, reactive: [Double(x), Double(y), Double(width), Double(height)],
                hasWord: true, hasTooltip: false, hasAccessibleLabel: false,
                ink: ink, semantic: semantic, row: row, container: container,
                clipped: clipped, focused: focused, enabled: enabled, detail: detail)
        }
        func observation(facts: [InterfaceFactRecord], nodes: [FinderNode] = [],
                         clicks: [FinderClickResult] = [],
                         focusFacts: [InterfaceFactRecord] = []) -> FinderObservation {
            FinderObservation(surface: "probe", page: "probe", width: 800, height: 600,
                              zoom: 100, state: "planted", facts: facts, nodes: nodes,
                              clickResults: clicks, focusFacts: focusFacts, picture: "")
        }
        func checks(_ obs: FinderObservation) -> Set<String> {
            Set(FinderChecks.check(obs).map(\.check))
        }
        // 1 text cut beside free room
        let cut = fact("rowTitle", "A long meeting name", 20, 20, 80, 20,
                       text: "A long meeting name", needed: 160, clipped: true)
        #expect(checks(observation(facts: [cut])).contains("textCutBesideFreeRoom"))
        // 2 edges differ
        let search = fact("region", "people.searchRow", 10, 0, 500, 40,
                          container: "people.pageContent")
        let table = fact("region", "people.table", 10, 60, 600, 300,
                         container: "people.pageContent")
        #expect(checks(observation(facts: [search, table])).contains("edgesDiffer"))
        // 3 neighbours with another height
        let stop = fact("button", "Stop meeting", 300, 10, 200, 34, row: "pill",
                        container: "sidebar.livePill")
        let pill = fact("button", "Meeting pill", 20, 10, 270, 28, row: "pill",
                        container: "sidebar.livePill")
        #expect(checks(observation(facts: [stop, pill])).contains("neighbourHeightOrCentre"))
        // 4 clickable without hand
        #expect(checks(observation(facts: [stop])).contains("clickableWithoutHand"))
        // 5 click to typing
        let click = FinderClickResult(element: "Add", label: "Add",
                                      typingAfterOnePress: false, responder: "NSWindow")
        #expect(checks(observation(facts: [], clicks: [click])).contains("clickToTyping"))
        // 6 focus ring around more than the input
        let ring = fact("focusRing", "focus ring", 100, 100, 300, 40, focused: true)
        let field = fact("field", "Job title", 240, 108, 140, 24, focused: true)
        #expect(checks(observation(facts: [field], focusFacts: [ring, field]))
            .contains("ringAroundMoreThanInput"))
        // 7 icon without word or tooltip
        var labelled = fact("icon", "Saved recording", 20, 20, 14, 14)
        labelled.hasAccessibleLabel = true
        #expect(checks(observation(facts: [labelled])).contains("iconWithoutWordOrTooltip"))
        // 8 cut text without full text on hover
        #expect(checks(observation(facts: [cut])).contains("cutTextWithoutFullTooltip"))
        // 9 more than one text size in one row
        let small = fact("buttonLabel", "New folder", 100, 20, 90, 28, text: "New folder",
                         size: 12, semantic: "buttonLabel")
        let large = fact("searchField", "Search meetings", 20, 20, 70, 28,
                         text: "Search", size: 14)
        #expect(checks(observation(facts: [small, large])).contains("rowTextSize"))
        // 10 fixed height above a list
        let fixed = fact("fixedHeight", "empty notice", 20, 40, 400, 48)
        #expect(checks(observation(facts: [fixed])).contains("fixedHeightAboveList"))
        // 11 gray ink rule 7
        let gray = fact("rowTitle", "Jordan Vale", 20, 20, 120, 20, text: "Jordan Vale",
                        ink: "tertiary", semantic: "value")
        #expect(checks(observation(facts: [gray])).contains("grayInk"))
        // 12 stored Markdown marks
        let markdown = FinderNode(label: "**Decision**", value: "", help: "", role: "AXStaticText",
                                  identifier: nil, hint: nil, frame: nil, isFocused: false)
        #expect(checks(observation(facts: [], nodes: [markdown])).contains("storedMarkdownMarks"))
        // Menu wider than its content.
        let panel = fact("menuPanel", "menu panel", 0, 0, 300, 200, detail: "300.00")
        let rowTitle = fact("menuRowTitle", "Filter", 20, 20, 40, 20, text: "Filter",
                            needed: 40)
        #expect(checks(observation(facts: [panel, rowTitle])).contains("menuWiderThanContent"))
        // Bare icon button node without a word or a tooltip.
        let bare = FinderNode(label: "", value: "", help: "", role: "AXButton",
                              identifier: "meetings.week.fold", hint: nil, frame: nil,
                              isFocused: false)
        #expect(checks(observation(facts: [], nodes: [bare]))
            .contains("iconButtonWithoutWordOrTooltip"))
    }

    @Test("the ten known faults of 28 December are each caught by a check")
    func knownFaults() {
        let ids = ["K1", "K2", "K3", "K4", "K5", "K6", "K7", "K8", "K9", "K10"]
        let expected: [String: Set<String>] = [
            "K1": ["textCutBesideFreeRoom", "cutTextWithoutFullTooltip"],
            "K2": ["neighbourHeightOrCentre"],
            "K3": ["menuWiderThanContent"],
            "K4": ["textCutBesideFreeRoom", "cutTextWithoutFullTooltip"],
            "K5": ["clickToTyping"],
            "K6": ["ringAroundMoreThanInput"],
            "K7": ["edgesDiffer"],
            "K8": ["rowTextSize"],
            "K9": ["iconButtonWithoutWordOrTooltip", "iconWithoutWordOrTooltip"],
            "K10": ["iconWithoutWordOrTooltip"],
        ]
        for id in ids {
            let found = FinderKnownFaults.finding(for: id)
            #expect(!found.isEmpty, "\(id) is not caught")
            #expect(!found.isDisjoint(with: expected[id] ?? []),
                    "\(id) caught by \(found) not \(expected[id] ?? [])")
        }
    }

    @Test("stale exceptions fail while a matching exception suppresses its finding")
    func exceptions() {
        let raw = [
            FinderRawFinding(rule: 3, check: "clickableWithoutHand", cause: "pointer:sharedButton",
                             page: "people", element: "Add", measured: "pointer=arrow",
                             state: "base", picture: "", weight: "P1")
        ]
        let good = [FinderException(check: "clickableWithoutHand", page: "people",
                                    element: "Add", rule: 3, reason: "covered by shared repair")]
        let (kept, stale, _) = FinderChecks.finalize(raw, exceptions: good)
        #expect(kept.isEmpty)
        #expect(stale.isEmpty)
        let bad = [FinderException(check: "noSuchCheck", page: "people", element: "Add",
                                   rule: 3, reason: "no longer happens")]
        let (keptBad, staleBad, _) = FinderChecks.finalize(raw, exceptions: bad)
        #expect(keptBad.count == 1)
        #expect(staleBad.count == 1)
    }

    @Test("same cause in many places is one finding with a list")
    func grouping() {
        let raw = [
            FinderRawFinding(rule: 3, check: "clickableWithoutHand", cause: "pointer:sharedButton",
                             page: "people", element: "Add", measured: "pointer=arrow",
                             state: "base", picture: "", weight: "P1"),
            FinderRawFinding(rule: 3, check: "clickableWithoutHand", cause: "pointer:sharedButton",
                             page: "meetings", element: "New folder", measured: "pointer=arrow",
                             state: "base", picture: "", weight: "P1")
        ]
        let (grouped, stale, _) = FinderChecks.finalize(raw, exceptions: [])
        #expect(grouped.count == 1)
        #expect(grouped.first?.elements.count == 2)
        #expect(stale.isEmpty)
    }

    @Test("exceptions file is short and reasoned")
    func exceptionFile() throws {
        let list = FinderRunner.loadExceptions()
        for exception in list {
            #expect(exception.reason.count >= 12)
        }
    }

    @Test("the reach list names every page and every surface kind")
    func reachList() throws {
        let ids = Set(FinderReach.surfaces.map(\.id))
        let kinds = Set(FinderReach.surfaces.map(\.kind))
        for kind in ["page", "menu", "sheet", "settings", "notch", "notice", "pill", "menuBar",
                     "onboarding"] {
            #expect(kinds.contains(kind), "no surface of kind \(kind)")
        }
        let pagesURL = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("../../../design-system/pages/pages.json")
            .standardizedFileURL
        let data = try Data(contentsOf: pagesURL)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let pages = json?["pages"] as? [[String: Any]] ?? []
        #expect(!pages.isEmpty)
        for page in pages {
            let folder = page["folder"] as? String ?? ""
            #expect(ids.contains(folder), "page \(folder) is not in the finder reach list")
        }
    }

    @Test("planted rendered faults are found in a hidden window")
    func plantedRenderedFaults() async {
        FinderSupport.setZoom(100)
        let long = "Quarterly partner workshop planning review session for the region"
        let cutView = AnyView(
            Text(long)
                .font(.system(size: 13))
                .lineLimit(1)
                .frame(width: 90, height: 20)
                .interfaceFact("rowTitle", element: long, text: long,
                               font: .systemFont(ofSize: 13), textSize: 13,
                               inkColor: TranscriberTheme.textPrimary, semantic: "value")
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20))
        InterfaceFactCenter.shared.begin(page: "planted-cut")
        let cutProbe = RenderedViewProbe(cutView, width: 500, height: 120)
        await cutProbe.settle(10)
        let cutObs = FinderObservation(
            surface: "planted-cut", page: "planted-cut", width: 500, height: 120, zoom: 100,
            state: "planted", facts: cutProbe.facts, nodes: FinderSupport.nodes(of: cutProbe),
            clickResults: [], focusFacts: [], picture: "")
        cutProbe.close()
        InterfaceFactCenter.shared.end()
        #expect(FinderChecks.check(cutObs).contains { $0.check == "textCutBesideFreeRoom" })

        let grayView = AnyView(
            Text("Jordan Vale")
                .font(.system(size: 13))
                .foregroundStyle(TranscriberTheme.textTertiary)
                .interfaceFact("rowTitle", element: "Jordan Vale", text: "Jordan Vale",
                               font: .systemFont(ofSize: 13), textSize: 13,
                               inkColor: TranscriberTheme.textTertiary, semantic: "value")
                .padding(20))
        InterfaceFactCenter.shared.begin(page: "planted-gray")
        let grayProbe = RenderedViewProbe(grayView, width: 300, height: 80)
        await grayProbe.settle(10)
        let grayObs = FinderObservation(
            surface: "planted-gray", page: "planted-gray", width: 300, height: 80, zoom: 100,
            state: "planted", facts: grayProbe.facts, nodes: FinderSupport.nodes(of: grayProbe),
            clickResults: [], focusFacts: [], picture: "")
        grayProbe.close()
        InterfaceFactCenter.shared.end()
        #expect(FinderChecks.check(grayObs).contains { $0.check == "grayInk" })

        let markdownView = AnyView(Text(verbatim: "**Decision**").padding(20))
        InterfaceFactCenter.shared.begin(page: "planted-markdown")
        let markProbe = RenderedViewProbe(markdownView, width: 300, height: 80)
        await markProbe.settle(10)
        let markObs = FinderObservation(
            surface: "planted-markdown", page: "planted-markdown", width: 300, height: 80,
            zoom: 100, state: "planted", facts: [], nodes: FinderSupport.nodes(of: markProbe),
            clickResults: [], focusFacts: [], picture: "")
        markProbe.close()
        InterfaceFactCenter.shared.end()
        #expect(FinderChecks.check(markObs).contains { $0.check == "storedMarkdownMarks" })
    }

    @Test("full walk writes findings and a reach list", .enabled(if: finderPageWalkEnabled))
    func fullWalk() async throws {
        let runner = FinderRunner()
        let result = try await runner.run()
        try runner.write(result)
        #expect(!result.report.reach.isEmpty)
        #expect(result.report.staleExceptions.isEmpty)
        if let raw = ProcessInfo.processInfo.environment["TRANSCRIBER_FINDER_PAGE"],
           !raw.isEmpty {
            #expect(result.report.reach.contains(raw))
        }
    }
}

// MARK: - 8. KNOWN FAULT FIXTURES
private enum FinderKnownFaults {
    static func finding(for id: String) -> Set<String> {
        func fact(_ role: String, _ element: String, _ x: CGFloat, _ y: CGFloat,
                  _ width: CGFloat, _ height: CGFloat, text: String? = nil,
                  needed: CGFloat? = nil, size: CGFloat = 0, ink: String = "primary",
                  semantic: String = "value", pointer: String = "arrow",
                  container: String? = nil, clipped: Bool = false,
                  hasAccessibleLabel: Bool = false, focused: Bool = false,
                  detail: String? = nil) -> InterfaceFactRecord {
            InterfaceFactRecord(
                page: id, role: role, element: element, text: text,
                neededWidth: Double(needed ?? text.map { CGFloat($0.count) * 7 } ?? 0),
                givenWidth: Double(width), x: Double(x), y: Double(y),
                width: Double(width), height: Double(height), textSize: Double(size),
                pointer: pointer, reactive: [Double(x), Double(y), Double(width), Double(height)],
                hasWord: true, hasTooltip: false, hasAccessibleLabel: hasAccessibleLabel,
                ink: ink, semantic: semantic, row: "", container: container,
                clipped: clipped, focused: focused, enabled: true, detail: detail)
        }
        func run(_ facts: [InterfaceFactRecord], nodes: [FinderNode] = [],
                 clicks: [FinderClickResult] = [],
                 focus: [InterfaceFactRecord] = []) -> Set<String> {
            let obs = FinderObservation(
                surface: id, page: id, width: 1225, height: 800, zoom: 100, state: "base-29f7f2350",
                facts: facts, nodes: nodes, clickResults: clicks, focusFacts: focus, picture: "")
            return Set(FinderChecks.check(obs).map(\.check))
        }
        switch id {
        case "K1":
            let day = fact("segmentLabel", "Day", 500, 20, 12, 20, text: "Day", needed: 30,
                           size: 12, semantic: "chosenTab", clipped: true)
            return run([day])
        case "K2":
            let stop = fact("button", "Stop meeting", 300, 10, 200, 34,
                            container: "sidebar.livePill")
            let pill = fact("button", "Meeting pill", 20, 10, 270, 26,
                            container: "sidebar.livePill")
            return run([stop, pill])
        case "K3":
            let panel = fact("menuPanel", "menu panel", 0, 0, 300, 200, detail: "300.00")
            let row = fact("menuRowTitle", "Last 7 days", 20, 20, 70, 20,
                           text: "Last 7 days", needed: 70)
            return run([panel, row])
        case "K4":
            let title = fact("eventTitle", "Quarterly planning with the partner team", 20, 20,
                             60, 20, text: "Quarterly planning with the partner team",
                             needed: 180, clipped: true)
            let card = fact("eventCard", "Quarterly planning with the partner team", 10, 10,
                            260, 40, text: "Quarterly planning with the partner team",
                            needed: 180, semantic: "name")
            return run([title, card])
        case "K5":
            return run([], clicks: [FinderClickResult(element: "Add", label: "Add",
                                                      typingAfterOnePress: false,
                                                      responder: "NSWindow")])
        case "K6":
            let ring = fact("focusRing", "focus ring", 100, 100, 300, 40, focused: true)
            let field = fact("field", "Job title", 240, 108, 140, 24, focused: true)
            return run([field], focus: [ring, field])
        case "K7":
            return run([
                fact("region", "people.searchRow", 10, 0, 500, 40,
                     container: "people.pageContent"),
                fact("region", "people.table", 10, 60, 600, 300,
                     container: "people.pageContent")
            ])
        case "K8":
            let button = fact("buttonLabel", "New folder", 100, 20, 90, 28,
                              text: "New folder", size: 12, semantic: "buttonLabel")
            let search = fact("searchField", "Search", 20, 20, 70, 28, text: "Search",
                              size: 14)
            return run([button, search])
        case "K9":
            let bare = FinderNode(label: "", value: "", help: "", role: "AXButton",
                                  identifier: "meetings.week.fold", hint: nil, frame: nil,
                                  isFocused: false)
            return run([], nodes: [bare])
        case "K10":
            let icon = fact("icon", "Saved recording", 20, 20, 14, 14,
                            hasAccessibleLabel: true)
            return run([icon])
        default:
            return []
        }
    }
}
#endif
