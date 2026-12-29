// ───────────────────────────────────────────────────────────────
// MODULE: Interface Finder Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Opens every surface in a hidden window with invented data, reads the Debug-only facts the
// shared parts report, measures the seven interface rules and writes weighted findings.
#if DEBUG
import AppKit
import CoreText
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
    var isEnabled: Bool = true
    var customActions: [String] = []
    var visible: Bool = true
}

struct FinderClickResult: Hashable {
    var element: String
    var label: String
    var typingAfterOnePress: Bool
    var responder: String
}

/// One visible text measured from its node, its fact and the drawn picture.
struct FinderMeasuredText: Hashable {
    var text: String
    var fullText: String
    var frame: CGRect
    var nodeRole: String
    var factRole: String?
    var element: String
    var semantic: String
    var factSemantic: String?
    var factStep: TranscriberTextStep?
    var measuredStep: TranscriberTextStep?
    var measuredStepConfidence: Double
    var ink: String
    var inkHex: String
    var inkNearest: String
    var inkDistance: Double
    var inkConfidence: Double
    var cut: Bool
    var enabled: Bool
    var inInteractive: Bool
    var primaryInContainer: Bool
    var inCombinedGroup: Bool
    var isPlaceholder: Bool
    var sourceFact: Bool
    var lineCount: Int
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
    var pointers: [InterfacePointerRecord] = []
    var cuts: [InterfaceCutRecord] = []
    var measuredTexts: [FinderMeasuredText] = []
    var menuIdealWidth: Double? = nil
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
    var cuts: [InterfaceCutRecord] = []
    var pointers: [InterfacePointerRecord] = []
}

struct FinderDebugText: Codable {
    var surface: String
    var state: String
    var text: String
    var fullText: String
    var role: String
    var factRole: String?
    var sourceFact: Bool
    var inInteractive: Bool
    var semantic: String
    var factSemantic: String?
    var ink: String
    var inkHex: String
    var inkConfidence: Double
    var measuredStep: String?
    var stepConfidence: Double
    var cut: Bool
    var enabled: Bool
    var frame: String
}

struct FinderRunFailure: Error, CustomStringConvertible {
    let description: String
    init(_ description: String) { self.description = description }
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
    var scrollObservations: Int = 0
    var menuObservations: Int = 0
    var clickObservations: Int = 0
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

// MARK: - 2b. DRAWN PICTURE MEASUREMENT
/// The pixels of one snapshot in row-major RGBA with the view's top-left at row zero.
struct FinderBitmap {
    let width: Int
    let height: Int
    let viewWidth: CGFloat
    let viewHeight: CGFloat
    let pixels: [UInt8]

    init?(rep: NSBitmapImageRep, viewWidth: CGFloat, viewHeight: CGFloat) {
        guard let cg = rep.cgImage else { return nil }
        let w = cg.width
        let h = cg.height
        guard w > 0, h > 0 else { return nil }
        var bytes = [UInt8](repeating: 0, count: w * h * 4)
        bytes.withUnsafeMutableBytes { raw in
            guard let base = raw.baseAddress,
                  let context = CGContext(data: base, width: w, height: h, bitsPerComponent: 8,
                                          bytesPerRow: w * 4,
                                          space: CGColorSpaceCreateDeviceRGB(),
                                          bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue
                                              | CGImageAlphaInfo.premultipliedLast.rawValue) else { return }
            context.interpolationQuality = .none
            context.draw(cg, in: CGRect(x: 0, y: 0, width: w, height: h))
        }
        self.width = w
        self.height = h
        self.viewWidth = viewWidth
        self.viewHeight = viewHeight
        self.pixels = bytes
    }

    var scaleX: CGFloat { CGFloat(width) / max(1, viewWidth) }
    var scaleY: CGFloat { CGFloat(height) / max(1, viewHeight) }

    func rgba(x: Int, y: Int) -> (r: Double, g: Double, b: Double) {
        let index = (y * width + x) * 4
        return (Double(pixels[index]), Double(pixels[index + 1]), Double(pixels[index + 2]))
    }
}

struct FinderInkSample {
    var background: (r: Double, g: Double, b: Double)
    var foreground: (r: Double, g: Double, b: Double)
    var ink: String
    var inkHex: String
    var nearest: String
    var nearestDistance: Double
    var isGray: Bool
    var confidence: Double
    var foregroundCount: Int
    var foregroundBox: CGRect
    var lineHeight: CGFloat
    var lineWidth: CGFloat
    var lineCount: Int
}

enum FinderInkLogic {
    static func luminance(_ c: (r: Double, g: Double, b: Double)) -> Double {
        func channel(_ value: Double) -> Double {
            let v = max(0, min(1, value / 255))
            return v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b)
    }

    static func contrast(_ a: (r: Double, g: Double, b: Double),
                         _ b: (r: Double, g: Double, b: Double)) -> Double {
        let la = luminance(a)
        let lb = luminance(b)
        return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)
    }

    static func isGray(ink: String) -> Bool {
        ["tertiary", "label", "secondary", "gray", "onLightGray"].contains(ink)
    }

    /// Reads the ink and the glyph box of one text frame from the drawn pixels. The background is
    /// the most common colour in the frame and the foreground the pixels farthest from it, so the
    /// same rule reads dark plates, raised or selected plates and a light plate alike.
    static func sample(frame: CGRect, in bitmap: FinderBitmap) -> FinderInkSample? {
        let sx = bitmap.scaleX
        let sy = bitmap.scaleY
        let raw = CGRect(x: frame.minX * sx, y: frame.minY * sy,
                         width: max(1, frame.width * sx), height: max(1, frame.height * sy))
        let insetX = raw.width > 8 ? 1.0 : 0
        let insetY = raw.height > 6 ? 1.0 : 0
        let region = raw.insetBy(dx: insetX, dy: insetY).intersection(
            CGRect(x: 0, y: 0, width: bitmap.width, height: bitmap.height))
        guard region.width >= 1, region.height >= 1 else { return nil }
        let minX = max(0, Int(region.minX.rounded(.down)))
        let maxX = min(bitmap.width - 1, Int(region.maxX.rounded(.up)) - 1)
        let minY = max(0, Int(region.minY.rounded(.down)))
        let maxY = min(bitmap.height - 1, Int(region.maxY.rounded(.up)) - 1)
        guard minX <= maxX, minY <= maxY else { return nil }
        let stepX = sx >= 1.5 && (maxX - minX) > 8 ? 2 : 1
        let stepY = sy >= 1.5 && (maxY - minY) > 8 ? 2 : 1
        let width = bitmap.width
        var counts = [Int32](repeating: 0, count: 4096)
        var sumR = [Int32](repeating: 0, count: 4096)
        var sumG = [Int32](repeating: 0, count: 4096)
        var sumB = [Int32](repeating: 0, count: 4096)
        bitmap.pixels.withUnsafeBufferPointer { buffer in
            guard let base = buffer.baseAddress else { return }
            var y = minY
            while y <= maxY {
                var x = minX
                while x <= maxX {
                    let i = (y * width + x) * 4
                    let r = Int(base[i])
                    let g = Int(base[i + 1])
                    let b = Int(base[i + 2])
                    let key = ((r >> 4) << 8) | ((g >> 4) << 4) | (b >> 4)
                    counts[key] += 1
                    sumR[key] += Int32(r)
                    sumG[key] += Int32(g)
                    sumB[key] += Int32(b)
                    x += stepX
                }
                y += stepY
            }
        }
        var modeKey = 0
        var modeCount: Int32 = -1
        for key in 0..<4096 where counts[key] > modeCount {
            modeKey = key
            modeCount = counts[key]
        }
        guard modeCount > 0 else { return nil }
        let modePixels = Double(modeCount)
        let background = (r: Double(sumR[modeKey]) / modePixels,
                          g: Double(sumG[modeKey]) / modePixels,
                          b: Double(sumB[modeKey]) / modePixels)
        var maxDist2 = 0.0
        bitmap.pixels.withUnsafeBufferPointer { buffer in
            guard let base = buffer.baseAddress else { return }
            var y = minY
            while y <= maxY {
                var x = minX
                while x <= maxX {
                    let i = (y * width + x) * 4
                    let dr = Double(base[i]) - background.r
                    let dg = Double(base[i + 1]) - background.g
                    let db = Double(base[i + 2]) - background.b
                    let d2 = dr * dr + dg * dg + db * db
                    if d2 > maxDist2 { maxDist2 = d2 }
                    x += stepX
                }
                y += stepY
            }
        }
        guard maxDist2 > 324 else { return nil }
        let maxDistance = sqrt(maxDist2)
        let threshold = max(24.0, maxDistance * 0.82)
        let threshold2 = threshold * threshold
        var sumFR = 0.0
        var sumFG = 0.0
        var sumFB = 0.0
        var weightSum = 0.0
        var count = 0
        var boxMinX = Int.max
        var boxMinY = Int.max
        var boxMaxX = Int.min
        var boxMaxY = Int.min
        var rowEdges: [Int: (minX: Int, maxX: Int, count: Int)] = [:]
        bitmap.pixels.withUnsafeBufferPointer { buffer in
            guard let base = buffer.baseAddress else { return }
            var y = minY
            while y <= maxY {
                var x = minX
                while x <= maxX {
                    let i = (y * width + x) * 4
                    let r = Double(base[i])
                    let g = Double(base[i + 1])
                    let b = Double(base[i + 2])
                    let dr = r - background.r
                    let dg = g - background.g
                    let db = b - background.b
                    let d2 = dr * dr + dg * dg + db * db
                    if d2 >= threshold2 {
                        let distance = sqrt(d2)
                        let w = distance - threshold + 1
                        let weight = w * w
                        sumFR += r * weight
                        sumFG += g * weight
                        sumFB += b * weight
                        weightSum += weight
                        count += 1
                        boxMinX = min(boxMinX, x)
                        boxMaxX = max(boxMaxX, x)
                        boxMinY = min(boxMinY, y)
                        boxMaxY = max(boxMaxY, y)
                        var row = rowEdges[y] ?? (Int.max, Int.min, 0)
                        row.minX = min(row.minX, x)
                        row.maxX = max(row.maxX, x)
                        row.count += 1
                        rowEdges[y] = row
                    }
                    x += stepX
                }
                y += stepY
            }
        }
        guard count > 0, weightSum > 0 else { return nil }
        let foreground = (r: sumFR / weightSum, g: sumFG / weightSum, b: sumFB / weightSum)
        let fgInt = (Int(foreground.r.rounded()), Int(foreground.g.rounded()),
                     Int(foreground.b.rounded()))
        let chroma = max(fgInt.0, fgInt.1, fgInt.2) - min(fgInt.0, fgInt.1, fgInt.2)
        let nearest = InterfaceInkRole.nearest(r: fgInt.0, g: fgInt.1, b: fgInt.2)
        let ratio = contrast(foreground, background)
        let lightOnDark = luminance(foreground) >= luminance(background)
        let ink: String
        if chroma > 18 {
            ink = "chromatic"
        } else if lightOnDark {
            if ratio >= 11 {
                ink = nearest.distance <= 40 ? nearest.role : "offwhite"
            } else if ratio >= 1.5 {
                ink = nearest.distance <= 40 ? nearest.role : "gray"
            } else {
                ink = "faint"
            }
        } else {
            ink = ratio >= 11 ? "onLightPrimary" : "onLightGray"
        }
        let gray = chroma <= 18 && isGray(ink: ink)
        let countConfidence = min(1.0, Double(count) / 18.0)
        let distanceConfidence: Double
        if chroma > 18 || !lightOnDark {
            distanceConfidence = 1
        } else {
            distanceConfidence = nearest.distance <= 24 ? 1 : max(0, 1 - (nearest.distance - 24) / 90)
        }
        let contrastConfidence = min(1.0, max(0, maxDistance - 18) / 64)
        let confidence = max(0, min(1, countConfidence * distanceConfidence * contrastConfidence))
        let hex = String(format: "#%02X%02X%02X", fgInt.0, fgInt.1, fgInt.2)
        let box = CGRect(x: CGFloat(boxMinX) / sx, y: CGFloat(boxMinY) / sy,
                         width: CGFloat(boxMaxX - boxMinX + 1) / sx,
                         height: CGFloat(boxMaxY - boxMinY + 1) / sy)
        var bands: [(height: Int, width: Int, count: Int)] = []
        let sortedRows = rowEdges.keys.sorted()
        var bandStart: Int?
        var bandEnd = 0
        var bandMinX = Int.max
        var bandMaxX = Int.min
        var bandCount = 0
        func closeBand(end: Int) {
            guard let start = bandStart else { return }
            bands.append((end - start + 1, bandMaxX - bandMinX + 1, bandCount))
            bandStart = nil
        }
        for row in sortedRows {
            guard let edge = rowEdges[row] else { continue }
            if let start = bandStart, row <= bandEnd + 1 {
                bandEnd = row
                bandMinX = min(bandMinX, edge.minX)
                bandMaxX = max(bandMaxX, edge.maxX)
                bandCount += edge.count
            } else {
                closeBand(end: bandEnd)
                bandStart = row
                bandEnd = row
                bandMinX = edge.minX
                bandMaxX = edge.maxX
                bandCount = edge.count
            }
        }
        closeBand(end: bandEnd)
        let sortedHeights = bands.map { $0.height }.sorted()
        let medianHeight = sortedHeights.isEmpty ? (boxMaxY - boxMinY + 1)
            : sortedHeights[sortedHeights.count / 2]
        let lineWidth = bands.max(by: { $0.count < $1.count })?.width
            ?? (boxMaxX - boxMinX + 1)
        let lineHeightView = CGFloat(medianHeight) / sy
        let lineWidthView = CGFloat(lineWidth) / sx
        return FinderInkSample(background: background, foreground: foreground, ink: ink,
                               inkHex: hex, nearest: nearest.role,
                               nearestDistance: nearest.distance, isGray: gray,
                               confidence: confidence, foregroundCount: count, foregroundBox: box,
                               lineHeight: lineHeightView, lineWidth: lineWidthView,
                               lineCount: bands.count)
    }
}

enum FinderTextMeasurement {
    static let factTextRoles: Set<String> = [
        "buttonLabel", "rowTitle", "menuRowTitle", "searchField", "field", "segmentLabel",
        "eventTitle"
    ]

    static func lineBounds(_ text: String, font: NSFont) -> CGSize {
        let attributes: [NSAttributedString.Key: Any] = [.font: font]
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attributes))
        let bounds = CTLineGetBoundsWithOptions(line, [.useGlyphPathBounds])
        return CGSize(width: abs(bounds.width), height: abs(bounds.height))
    }

    @MainActor private static var stepCache: [String: (TranscriberTextStep?, Double)] = [:]

    @MainActor
    static func estimateStep(text: String, height: CGFloat, width: CGFloat,
                             usesWidth: Bool = true,
                             zoomFactor: CGFloat) -> (TranscriberTextStep?, Double) {
        guard height > 1, !text.isEmpty else { return (nil, 0) }
        let key = "\(text)|\(Int((height * 2).rounded()))|\(Int((width * 2).rounded()))"
            + "|\(Int((zoomFactor * 100).rounded()))|\(usesWidth)"
        if let cached = stepCache[key] { return cached }
        if stepCache.count > 4_000 { stepCache.removeAll(keepingCapacity: true) }
        var best = (step: TranscriberTextStep?.none, score: Double.greatestFiniteMagnitude)
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return (nil, 0) }
        for step in TranscriberTextStep.allCases {
            let weights: [Font.Weight] = [.regular, .medium, .semibold]
            for weight in weights {
                let font = TranscriberTheme.nativeFont(size: step.points, weight: weight,
                                                       scale: zoomFactor)
                let bounds = lineBounds(trimmed, font: font)
                guard bounds.height > 0.5 else { continue }
                let heightScore = abs(bounds.height - height) / max(1, bounds.height)
                let widthScore = usesWidth
                    ? abs(bounds.width - width) / max(1, bounds.width) : 0
                let score = heightScore + 0.18 * widthScore
                if score < best.score { best = (step, score) }
            }
        }
        let confidence = max(0, min(1, 1 - best.score / 0.45))
        let result = (best.step, confidence)
        stepCache[key] = result
        return result
    }

    static func overlap(_ a: CGRect, _ b: CGRect) -> Double {
        let inter = a.intersection(b)
        guard !inter.isNull else { return 0 }
        let smaller = max(1, min(a.width * a.height, b.width * b.height))
        return Double(inter.width * inter.height / smaller)
    }

    static func contains(_ text: String, _ other: String) -> Bool {
        let a = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let b = other.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !a.isEmpty, !b.isEmpty else { return false }
        return a.contains(b) || b.contains(a)
    }

    static func isInsideInteractive(_ frame: CGRect, nodes: [FinderNode], skip: Int?) -> Bool {
        for (index, node) in nodes.enumerated() where index != skip {
            guard let other = node.frame else { continue }
            guard overlap(frame, other) > 0.75 else { continue }
            if node.role == "AXButton" { return true }
            if node.role == "AXGroup" && !node.label.trimmingCharacters(in: .whitespaces).isEmpty {
                return true
            }
        }
        return false
    }

    static func isInCombinedGroup(_ frame: CGRect, nodes: [FinderNode], skip: Int?) -> Bool {
        for (index, node) in nodes.enumerated() where index != skip {
            guard node.role == "AXGroup", let other = node.frame else { continue }
            let label = node.label.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !label.isEmpty else { continue }
            if overlap(frame, other) > 0.75 { return true }
        }
        return false
    }

    static func enclosingField(_ frame: CGRect, nodes: [FinderNode]) -> FinderNode? {
        nodes.first { node in
            guard ["AXTextField", "AXTextArea", "AXSearchField"].contains(node.role),
                  let field = node.frame else { return false }
            return overlap(frame, field) > 0.55
        }
    }

    @MainActor
    static func measure(nodes: [FinderNode], facts: [InterfaceFactRecord],
                        cuts: [InterfaceCutRecord], bitmap: FinderBitmap,
                        viewWidth: CGFloat, viewHeight: CGFloat, zoomFactor: CGFloat,
                        page: String) -> [FinderMeasuredText] {
        struct Draft {
            var text: String
            var frame: CGRect
            var node: FinderNode?
            var fact: InterfaceFactRecord?
            var combined: Bool
        }
        let visibleNodes = nodes.filter(\.visible)
        var drafts: [Draft] = []
        for fact in facts where factTextRoles.contains(fact.role) {
            guard let text = fact.text, !text.trimmingCharacters(in: .whitespaces).isEmpty else {
                continue
            }
            let frame = CGRect(x: fact.x, y: fact.y, width: fact.width, height: fact.height)
            guard frame.width > 0.5, frame.height > 0.5 else { continue }
            guard frame.midX >= 0, frame.midX <= viewWidth,
                  frame.midY >= 0, frame.midY <= viewHeight else { continue }
            let matches = nodes.compactMap { candidate -> (FinderNode, Double)? in
                guard let nodeFrame = candidate.frame else { return nil }
                let score = overlap(frame, nodeFrame)
                return score > 0.45 ? (candidate, score) : nil
            }
            var node: FinderNode?
            if !matches.isEmpty {
                guard let best = matches.filter({ $0.0.visible }).max(by: { $0.1 < $1.1 })
                else { continue }
                node = best.0
            }
            drafts.append(Draft(text: text, frame: frame, node: node, fact: fact,
                                combined: false))
        }
        for node in visibleNodes {
            let role = node.role
            guard ["AXStaticText", "AXHeading", "AXLink"].contains(role) else { continue }
            let raw = !node.value.isEmpty ? node.value : node.label
            var visible = raw
            // An accessibility label may speak more than the drawn text, such as "Remove " on a
            // chip's close button or "Due " on a date chip. A cut reporter on the same frame
            // gives the drawn words, so prefer them when the spoken label holds them.
            if let frame = node.frame {
                let spoken = cuts.first { record in
                    guard !record.full.isEmpty, visible.contains(record.full) else { return false }
                    let rect = CGRect(x: record.x, y: record.y, width: record.width,
                                      height: record.height)
                    return overlap(frame, rect) > 0.45
                }
                if let spoken { visible = spoken.full }
            }
            if let range = visible.range(of: ", depends on") {
                visible = String(visible[..<range.lowerBound])
            }
            if visible.hasSuffix(", Done") {
                visible = String(visible.dropLast(", Done".count))
            }
            if visible.hasPrefix("Due "), let first = visible.dropFirst(4).first,
               first.isNumber {
                visible = String(visible.dropFirst(4))
            }
            let help = node.help.trimmingCharacters(in: .whitespacesAndNewlines)
            if !help.isEmpty, !help.contains("\n"), visible.hasSuffix(": " + help) {
                visible = help
            }
            let trimmed = visible.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty, let frame = node.frame, frame.width > 0.5, frame.height > 0.5
            else { continue }
            let duplicate = drafts.contains { draft in
                guard contains(draft.text, trimmed) || contains(trimmed, draft.text) else {
                    return false
                }
                let score = overlap(draft.frame, frame)
                if score > 0.55 { return true }
                if draft.fact?.role == "buttonLabel", score > 0.12 { return true }
                if draft.fact?.role == "rowTitle", score > 0.22 { return true }
                if draft.fact?.role == "menuRowTitle", score > 0.22 { return true }
                if draft.fact?.role == "eventTitle", score > 0.22 { return true }
                return false
            }
            if duplicate { continue }
            let combined = isInCombinedGroup(frame, nodes: visibleNodes,
                                             skip: visibleNodes.firstIndex(of: node))
            drafts.append(Draft(text: trimmed, frame: frame, node: node, fact: nil,
                                combined: combined))
        }
        var result: [FinderMeasuredText] = []
        for draft in drafts {
            let frame = draft.frame
            guard let sample = FinderInkLogic.sample(frame: frame, in: bitmap) else { continue }
            let glyphHeight = max(1, sample.lineHeight)
            let glyphWidth = max(1, sample.lineWidth)
            let factStep = draft.fact?.textStep
            let estimate: (TranscriberTextStep?, Double)
            if let factStep {
                estimate = (factStep, 1.0)
            } else {
                estimate = estimateStep(text: draft.text, height: glyphHeight, width: glyphWidth,
                                        usesWidth: !draft.combined, zoomFactor: zoomFactor)
            }
            let measuredStep = estimate.0
            let step = measuredStep ?? factStep
            var cut = false
            if let fact = draft.fact {
                cut = fact.semantic != "hint"
                    && fact.clipped
                    && fact.neededWidth > fact.givenWidth + max(3.0, fact.givenWidth * 0.03)
            }
            var fullText = draft.text
            for record in cuts where overlap(frame, CGRect(x: record.x, y: record.y,
                                                          width: record.width, height: record.height)) > 0.45 {
                let text = draft.text
                guard !record.full.isEmpty,
                      record.full == text || text.contains(record.full)
                        || record.full.contains(text) else { continue }
                if record.isCut { cut = true }
                if record.full.count > fullText.count { fullText = record.full }
                break
            }
            if let node = draft.node, !draft.combined, draft.fact == nil {
                let visible = !node.value.isEmpty ? node.value : node.label
                let fillsWidth = sample.foregroundBox.width
                    >= frame.width - max(4.0, frame.width * 0.04)
                let singleLineHeight = frame.height <= sample.lineHeight * 1.8 + 4
                if sample.lineCount == 1, fillsWidth, singleLineHeight,
                   let stepForCut = step, !fullText.isEmpty {
                    let weightFont = TranscriberTheme.nativeFont(size: stepForCut.points,
                                                                  weight: .regular,
                                                                  scale: zoomFactor)
                    let needed = lineBounds(fullText, font: weightFont).width
                    if needed > frame.width + max(5.0, frame.width * 0.06) { cut = true }
                }
                if node.role == "AXTextField" || node.role == "AXTextArea" {
                    if node.value.isEmpty { cut = false }
                }
            }
            let field = enclosingField(frame, nodes: visibleNodes)
            let trimmedText = draft.text.trimmingCharacters(in: .whitespacesAndNewlines)
            let fieldPlaceholder = field.map { node in
                node.value.isEmpty || node.label.trimmingCharacters(in: .whitespaces) == trimmedText
            } ?? false
            let placeholder = (draft.fact?.semantic == "hint")
                || (fieldPlaceholder
                    && !(draft.node?.role == "AXTextField" || draft.node?.role == "AXTextArea"))
            let inInteractive = (draft.node.map {
                isInsideInteractive(frame, nodes: visibleNodes,
                                    skip: visibleNodes.firstIndex(of: $0))
                    || $0.role == "AXButton"
            } ?? false)
            let semantic: String
            if let fact = draft.fact {
                semantic = fact.semantic
            } else if placeholder {
                semantic = "hint"
            } else if draft.node?.role == "AXButton" {
                semantic = "buttonLabel"
            } else if draft.node?.role == "AXHeading" {
                semantic = "heading"
            } else {
                semantic = "plainText"
            }
            let enabled = draft.fact?.enabled ?? true
            let element: String
            if let identifier = draft.node?.identifier, !identifier.isEmpty {
                element = identifier
            } else if let fact = draft.fact {
                element = fact.element
            } else {
                element = String(draft.text.prefix(40))
            }
            result.append(FinderMeasuredText(
                text: draft.text, fullText: fullText, frame: frame,
                nodeRole: draft.node?.role ?? draft.fact?.role ?? "",
                factRole: draft.fact?.role, element: element, semantic: semantic,
                factSemantic: draft.fact?.semantic, factStep: factStep,
                measuredStep: measuredStep, measuredStepConfidence: estimate.1,
                ink: sample.ink, inkHex: sample.inkHex, inkNearest: sample.nearest,
                inkDistance: sample.nearestDistance, inkConfidence: sample.confidence,
                cut: cut, enabled: enabled, inInteractive: inInteractive,
                primaryInContainer: false, inCombinedGroup: draft.combined,
                isPlaceholder: placeholder, sourceFact: draft.fact != nil,
                lineCount: sample.lineCount))
        }
        let containers: [CGRect] = visibleNodes.compactMap { node in
            guard let frame = node.frame, frame.width > 4, frame.height > 4 else { return nil }
            if node.role == "AXButton" { return frame }
            if node.role == "AXGroup" && !node.label.trimmingCharacters(in: .whitespaces).isEmpty {
                return frame
            }
            return nil
        }
        for index in result.indices where result[index].inInteractive {
            let frame = result[index].frame
            let containing = containers.filter { overlap(frame, $0) > 0.75 }
            guard let container = containing.min(by: {
                ($0.width * $0.height) < ($1.width * $1.height)
            }) else { continue }
            let peers = result.indices.filter { overlap(result[$0].frame, container) > 0.75 }
            let maximum = peers.compactMap { peer -> CGFloat? in
                (result[peer].measuredStep ?? result[peer].factStep)?.points
            }.max() ?? 0
            let own = (result[index].measuredStep ?? result[index].factStep)?.points ?? 0
            result[index].primaryInContainer = own >= maximum - 0.6
        }
        return result.sorted {
            if $0.frame.minY != $1.frame.minY { return $0.frame.minY < $1.frame.minY }
            if $0.frame.minX != $1.frame.minX { return $0.frame.minX < $1.frame.minX }
            return $0.text < $1.text
        }
    }
}

// MARK: - 3. CHECKS
enum FinderChecks {
    static let rowRoles: Set<String> = ["button", "field", "searchField", "menuRow"]
    static let sizeRoles: Set<String> = ["buttonLabel", "field", "searchField", "segmentLabel",
                                         "menuRowTitle"]
    static let textRoles: Set<String> = ["buttonLabel", "rowTitle", "menuRowTitle", "eventTitle",
                                         "segmentLabel", "row"]

    /// The normal empty gap between the page head and the first content element of each page,
    /// in plain points at 100 percent. Pages built on the list shell start their content right
    /// under the bar; Insights keeps the shared 12 point top step; pages whose own bar is the
    /// window chrome start at its lower edge. A page that is not listed falls back to zero.
    static let normalGaps: [String: Double] = [
        "meetings": 10, "meetings:week": 10, "meetings:today": 10, "meeting": 0,
        "calendar": 42, "people": 0, "people:details": 0, "folders": 10, "dictionary": 8,
        "templates": 0, "dictations": 10, "insights": 24, "chat": 154, "search": 0,
        "terminal": 0, "models": 28, "settings": 38, "shortcuts": 36, "about": 0,
        "onboarding": 0, "recording": 0, "sidebar": 10, "settings:models": 28,
        "settings:shortcuts": 36
    ]
    static let pagesWithoutPageBar: Set<String> = [
        "meetings", "meetings:week", "meetings:today", "folders", "dictations", "chat",
        "about", "sidebar", "terminal"
    ]

    static func expectedGap(for page: String) -> Double {
        if let direct = normalGaps[page] { return direct }
        if page.hasPrefix("settings:") { return 38 }
        if let prefix = page.split(separator: ":").first.map(String.init),
           let inherited = normalGaps[prefix] { return inherited }
        return 0
    }

    static func nodeTooltip(for fact: InterfaceFactRecord, nodes: [FinderNode]) -> String? {
        let key = (fact.text ?? "").isEmpty ? fact.element : (fact.text ?? fact.element)
        let frame = CGRect(x: fact.x, y: fact.y, width: fact.width, height: fact.height)
        return nodeHelp(for: frame, text: key, nodes: nodes)
    }

    static func nodeHelp(for frame: CGRect, text: String, nodes: [FinderNode]) -> String? {
        if !text.isEmpty {
            for node in nodes {
                let help = node.help.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !help.isEmpty else { continue }
                if node.label.contains(text) || node.value.contains(text) || node.help.contains(text) {
                    return help
                }
            }
        }
        for node in nodes {
            let help = node.help.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !help.isEmpty, let nodeFrame = node.frame else { continue }
            let overlap = nodeFrame.intersection(frame)
            if !overlap.isNull, overlap.width > 1, overlap.height > 1 { return help }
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
        sameRow(CGRect(x: a.x, y: a.y, width: a.width, height: a.height),
                CGRect(x: b.x, y: b.y, width: b.width, height: b.height))
    }

    static func sameRow(_ a: CGRect, _ b: CGRect) -> Bool {
        let verticalOverlap = min(a.maxY, b.maxY) - max(a.minY, b.minY)
        guard verticalOverlap / max(1, min(a.height, b.height)) > 0.5 else { return false }
        let centreA = a.midY
        let centreB = b.midY
        guard abs(centreA - centreB) <= 4 else { return false }
        let gap = max(a.minX, b.minX) - min(a.maxX, b.maxX)
        return gap > 0 && gap < 40
    }

    /// Side-by-side peers that must share a height and centre line. A small vertical drift only
    /// links two controls when their heights differ, so unrelated rows stacked near each other
    /// never join through a chain.
    static func rowPeer(_ a: InterfaceFactRecord, _ b: InterfaceFactRecord) -> Bool {
        rowPeer(CGRect(x: a.x, y: a.y, width: a.width, height: a.height),
                CGRect(x: b.x, y: b.y, width: b.width, height: b.height))
    }

    static func rowPeer(_ a: CGRect, _ b: CGRect) -> Bool {
        let verticalOverlap = min(a.maxY, b.maxY) - max(a.minY, b.minY)
        let minHeight = max(1, min(a.height, b.height))
        guard verticalOverlap > minHeight * 0.75 else { return false }
        let gap = max(a.minX, b.minX) - min(a.maxX, b.maxX)
        guard gap > -2, gap < 24 else { return false }
        return verticalOverlap > minHeight * 0.8 || abs(a.height - b.height) > 1
    }

    static func overlaps(_ frame: CGRect?, _ fact: InterfaceFactRecord) -> Bool {
        guard let frame else { return false }
        let rect = CGRect(x: fact.x, y: fact.y, width: fact.width, height: fact.height)
        return overlap(frame, rect) > 0.4
    }

    static func overlap(_ a: CGRect, _ b: CGRect) -> Double {
        let overlap = a.intersection(b)
        guard !overlap.isNull, overlap.width > 1, overlap.height > 1 else { return 0 }
        let own = max(1, min(a.width * a.height, b.width * b.height))
        return Double(overlap.width * overlap.height / own)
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
            if let frame = node.frame, overlap(frame, rect) > 0.4 { return label }
        }
        if let text = fact.text, !text.isEmpty { return text }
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

    static func pointerMatch(for frame: CGRect,
                             pointers: [InterfacePointerRecord]) -> InterfacePointerRecord? {
        var best: (record: InterfacePointerRecord, score: Double)?
        for pointer in pointers {
            let rect = CGRect(x: pointer.x, y: pointer.y, width: pointer.width,
                              height: pointer.height)
            let score = overlap(frame, rect)
            let containsCentre = rect.insetBy(dx: -1, dy: -1).contains(
                CGPoint(x: frame.midX, y: frame.midY))
            let value = max(score, containsCentre ? 0.45 : 0)
            guard value > 0.4 else { continue }
            if best == nil || value > best!.score || (value == best!.score
                && pointer.kind == "hand" && best!.record.kind != "hand") {
                best = (pointer, value)
            }
        }
        return best?.record
    }

    static func pointerKind(for frame: CGRect, pointers: [InterfacePointerRecord]) -> String {
        pointerMatch(for: frame, pointers: pointers)?.kind ?? "none"
    }

    static func factNode(for fact: InterfaceFactRecord, nodes: [FinderNode]) -> FinderNode? {
        let rect = CGRect(x: fact.x, y: fact.y, width: fact.width, height: fact.height)
        var best: (node: FinderNode, score: Double)?
        for node in nodes {
            guard let frame = node.frame else { continue }
            let score = overlap(frame, rect)
            if score > 0.35, best == nil || score > best!.score { best = (node, score) }
        }
        return best?.node
    }

    static func nearestInkRole(_ sample: String) -> String { sample }

    static func check(_ obs: FinderObservation) -> [FinderRawFinding] {
        let allNodes = obs.nodes
        let nodes = allNodes.filter(\.visible)
        let bounds = CGRect(x: 0, y: 0, width: obs.width, height: obs.height)
        func frameVisible(_ rect: CGRect) -> Bool {
            guard rect.width > 0.5, rect.height > 0.5 else { return true }
            guard bounds.contains(CGPoint(x: rect.midX, y: rect.midY)) else { return false }
            let matches = allNodes.filter { node in
                guard let nf = node.frame else { return false }
                return overlap(rect, nf) > 0.45
            }
            return matches.isEmpty || matches.contains(where: \.visible)
        }
        let allFacts = obs.facts.filter { fact in
            frameVisible(CGRect(x: fact.x, y: fact.y, width: fact.width, height: fact.height))
        }
        let facts = allFacts.filter { visible($0, nodes: nodes) }
        let pointers = obs.pointers
        let measured = obs.measuredTexts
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
        let controls = facts.filter {
            rowRoles.contains($0.role) && $0.enabled && $0.detail != "decorative"
        }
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
        struct CutItem {
            var frame: CGRect
            var full: String
            var needed: Double
            var given: Double
            var lines: Int
            var role: String
            var element: String
            var semantic: String
            var recordHelp: String
            var fact: InterfaceFactRecord?
            var node: FinderNode?
        }
        var cutItems: [CutItem] = []
        for record in obs.cuts where record.isCut {
            let frame = CGRect(x: record.x, y: record.y, width: record.width, height: record.height)
            guard frame.width > 0.5, frame.height > 0.5 else { continue }
            guard frameVisible(frame) else { continue }
            let named = allNodes.filter { node in
                guard let nf = node.frame, overlap(frame, nf) > 0.25 else { return false }
                return !record.full.isEmpty && (node.help.contains(record.full)
                    || node.label.contains(record.full) || node.value.contains(record.full))
            }
            if !named.isEmpty, !named.contains(where: \.visible) { continue }
            let textFacts = facts.filter { fact in
                guard let text = fact.text, !text.isEmpty else { return false }
                return text == record.full || text.contains(record.full)
                    || record.full.contains(text)
            }
            let fact = textFacts.max { a, b in
                overlap(CGRect(x: a.x, y: a.y, width: a.width, height: a.height), frame)
                    < overlap(CGRect(x: b.x, y: b.y, width: b.width, height: b.height), frame)
            }.flatMap { candidate -> InterfaceFactRecord? in
                let rect = CGRect(x: candidate.x, y: candidate.y, width: candidate.width,
                                  height: candidate.height)
                return overlap(rect, frame) > 0.45 ? candidate : nil
            }
            let node = nodes.first { candidate in
                guard let f = candidate.frame else { return false }
                return overlap(f, frame) > 0.3
                    && (candidate.help.contains(record.full) || candidate.label.contains(record.full)
                        || candidate.value.contains(record.full))
            }
            let needed = record.lines == 1 ? max(record.wholeWidth, record.shownWidth)
                : max(record.wholeHeight, record.shownHeight)
            let given = record.lines == 1 ? record.shownWidth : record.shownHeight
            let role = fact?.role ?? "plainText"
            let semantic = fact?.semantic ?? "plainText"
            let nodeIdentifier = node?.identifier ?? ""
            let element = fact?.element ?? (nodeIdentifier.isEmpty
                ? String(record.full.prefix(40)) : nodeIdentifier)
            cutItems.append(CutItem(frame: frame, full: record.full, needed: needed, given: given,
                                    lines: record.lines, role: role, element: element,
                                    semantic: semantic, recordHelp: record.help,
                                    fact: fact, node: node))
        }
        for text in measured where text.cut {
            let duplicate = cutItems.contains { item in
                overlap(item.frame, text.frame) > 0.45
                    && (item.full == text.fullText || item.full.contains(text.text)
                        || text.fullText.contains(item.full))
            }
            if duplicate { continue }
            let frame = text.frame
            let zoom = CGFloat(obs.zoom) / 100
            let step = text.factStep ?? text.measuredStep
            let needed: Double
            if let step {
                let font = TranscriberTheme.nativeFont(size: step.points,
                                                       weight: text.factStep == nil ? .regular : .medium,
                                                       scale: zoom)
                needed = Double(FinderTextMeasurement.lineBounds(text.fullText, font: font).width)
            } else {
                needed = Double(frame.width) + 12
            }
            cutItems.append(CutItem(frame: frame, full: text.fullText,
                                    needed: max(needed, Double(frame.width) + 2),
                                    given: Double(frame.width), lines: 1,
                                    role: text.factRole ?? text.nodeRole,
                                    element: text.element, semantic: text.semantic,
                                    recordHelp: "", fact: nil, node: nil))
        }
        let sized = facts.filter {
            sizeRoles.contains($0.role) && $0.textStep != nil
                && !($0.text ?? "").trimmingCharacters(in: .whitespaces).isEmpty
        }
        var seenCut: [(CGRect, String)] = []
        for item in cutItems {
            if seenCut.contains(where: { overlap($0.0, item.frame) > 0.6 && $0.1 == item.full }) {
                continue
            }
            seenCut.append((item.frame, item.full))
            var freeRoom = false
            if item.role == "segmentLabel" {
                freeRoom = true
            } else if item.role == "eventTitle" {
                let card = facts.first {
                    $0.role == "eventCard" && $0.element == (item.fact?.element ?? item.element)
                }
                let available = ((card?.x ?? 0) + (card?.width ?? 0)) - Double(item.frame.minX)
                freeRoom = available >= item.needed + 8
            } else {
                let right = item.frame.maxX
                let overflow = max(0, item.needed - item.given)
                let zoomScale = Double(obs.zoom) / 100
                let sidebarBound = obs.width >= 800 && item.frame.maxX <= 196 * zoomScale
                let sidebarRoom = sidebarBound
                    ? 196 * zoomScale - Double(item.frame.minX) : .greatestFiniteMagnitude
                let containers = nodes.compactMap { node -> CGRect? in
                    guard let container = node.frame, container.width > 8, container.height > 8
                    else { return nil }
                    if node.role != "AXButton"
                        && !(node.role == "AXGroup"
                            && !node.label.trimmingCharacters(in: .whitespaces).isEmpty) {
                        return nil
                    }
                    guard container.insetBy(dx: -1, dy: -1).contains(
                        CGPoint(x: item.frame.midX, y: item.frame.midY)) else { return nil }
                    return container
                }
                let container = containers.min { ($0.width * $0.height) < ($1.width * $1.height) }
                let containerRoom = container.map {
                    Double($0.maxX - item.frame.minX) - 12
                } ?? .greatestFiniteMagnitude
                let sidebarRow = sidebarBound && item.node?.role == "AXButton"
                    && (item.node?.label.contains(item.full) ?? false)
                if sidebarRow || item.needed > sidebarRoom - 2 || item.needed > containerRoom {
                    freeRoom = false
                } else {
                    var blockers: [CGRect] = []
                    for other in facts {
                        let rect = CGRect(x: other.x, y: other.y, width: other.width,
                                          height: other.height)
                        if overlap(rect, item.frame) > 0.3 { continue }
                        if rowRoles.contains(other.role) || !(other.text ?? "").isEmpty {
                            blockers.append(rect)
                        }
                    }
                    for other in nodes {
                        guard let rect = other.frame, rect.width > 1, rect.height > 1 else { continue }
                        if ["AXGroup", "AXUnknown", "AXScrollArea", "AXScrollBar",
                            "AXValueIndicator", "AXOpaqueProviderGroup"].contains(other.role) {
                            continue
                        }
                        if overlap(rect, item.frame) > 0.25 { continue }
                        blockers.append(rect)
                    }
                    for other in measured where overlap(other.frame, item.frame) < 0.2 {
                        blockers.append(other.frame)
                    }
                    let band = item.frame
                    let blocker = blockers.contains { rect in
                        let shared = band.intersection(rect)
                        guard !shared.isNull,
                              shared.height / max(1, min(band.height, rect.height)) > 0.5
                        else { return false }
                        return rect.minX >= right - 2
                            && rect.minX <= right + CGFloat(overflow) + 18
                    }
                    freeRoom = !blocker && item.given > 0
                }
            }
            if freeRoom && item.full.trimmingCharacters(in: .whitespaces).count > 0 {
                add(1, "textCutBesideFreeRoom", "cutText:\(item.role):\(item.element)",
                    "\(item.element) is cut",
                    "needed=\(Int(item.needed.rounded())) given=\(Int(item.given.rounded())) "
                        + "text=\"\(item.full)\"")
            }
            let tooltipText = nodeHelp(for: item.frame, text: item.full, nodes: nodes)
            let recordShows = !item.recordHelp.isEmpty
                && item.recordHelp.localizedCaseInsensitiveContains(item.full)
            let nodeShows = tooltipText.map {
                !item.full.isEmpty && $0.localizedCaseInsensitiveContains(item.full)
            } ?? false
            if !recordShows && !nodeShows {
                add(4, "cutTextWithoutFullTooltip", "cutTooltip:\(item.role):\(item.element)",
                    "\(item.element) is cut without its full text on hover",
                    "tooltip=\"\(tooltipText ?? "")\" full=\"\(item.full)\"")
            }
        }

        // Rule 1: a menu is no wider than its content needs. The absolute allowance covers the
        // icon column, gaps and key cap; the share rule flags a small panel more than twice its
        // longest row where fixed chrome cannot explain the width.
        let panelWidths = facts.compactMap { fact -> Double? in
            guard fact.role == "menuPanel", let detail = fact.detail else { return nil }
            return Double(detail)
        }
        let menuTitles = facts.filter { $0.role == "menuRowTitle" && $0.neededWidth > 0 }
        let isMenuObservation = obs.menuIdealWidth != nil || obs.nodes.isEmpty
        if isMenuObservation, let panelWidth = panelWidths.max() {
            let longest = menuTitles.map(\.neededWidth).max() ?? 0
            let ideal = obs.menuIdealWidth
            let content = ideal ?? longest
            let scale = Double(obs.zoom) / 100
            let tooWide: Bool
            if let ideal {
                tooWide = ideal > 0
                    && (panelWidth > ideal + 24 * scale || panelWidth > ideal * 1.5)
            } else {
                tooWide = longest > 0
                    && (panelWidth > longest + 160 * scale || panelWidth > longest * 2.5)
            }
            if tooWide {
                add(1, "menuWiderThanContent", "menuWidth:\(obs.page)",
                    "menu panel is wider than its rows",
                    "panel=\(Int(panelWidth.rounded())) content=\(Int(content.rounded())) "
                        + "share=\(Int((content / max(1, panelWidth) * 100).rounded()))%")
            }
        }

        // Rule 3: clickable parts show the hand and cover their whole row.
        for fact in facts where fact.enabled && (fact.role == "button" || fact.role == "menuRow") {
            let rect = CGRect(x: fact.x, y: fact.y, width: fact.width, height: fact.height)
            let match = pointerMatch(for: rect, pointers: pointers)
            if match?.enabled == false { continue }
            let pointer = match?.kind ?? "none"
            if pointer != "hand" {
                add(3, "clickableWithoutHand", "pointer:\(fact.role)",
                    label(for: fact, nodes: nodes), "pointer=\(pointer)")
            }
        }
        for fact in facts where fact.enabled && fact.role == "row"
            && fact.detail == "interactive" {
            let rect = CGRect(x: fact.x, y: fact.y, width: fact.width, height: fact.height)
            let match = pointerMatch(for: rect, pointers: pointers)
            if match?.enabled == false { continue }
            let pointer = match?.kind ?? "none"
            if pointer != "hand" {
                add(3, "clickableWithoutHand", "pointer:interactiveRow",
                    label(for: fact, nodes: nodes), "pointer=\(pointer)")
            }
            let rowRect = rect
            let nodeFrame = factNode(for: fact, nodes: nodes)?.frame
            var reactive = nodeFrame ?? rowRect
            if let pointerRecord = pointers.max(by: { a, b in
                let ra = CGRect(x: a.x, y: a.y, width: a.width, height: a.height)
                let rb = CGRect(x: b.x, y: b.y, width: b.width, height: b.height)
                return overlap(ra, rowRect) < overlap(rb, rowRect)
            }) {
                let pr = CGRect(x: pointerRecord.x, y: pointerRecord.y, width: pointerRecord.width,
                                height: pointerRecord.height)
                if overlap(pr, rowRect) > 0.35, pr.height < reactive.height { reactive = pr }
            }
            if reactive.height < rowRect.height - 1.5 || reactive.width < rowRect.width - 1.5 {
                add(3, "clickableAreaSmallerThanRow", "reactiveArea:\(fact.element)",
                    fact.element,
                    "row=\(Int(rowRect.width))x\(Int(rowRect.height)) "
                        + "reactive=\(Int(reactive.width))x\(Int(reactive.height))")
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
                let factRect = CGRect(x: field.x, y: field.y, width: field.width,
                                      height: field.height)
                let fieldRect = factRect
                guard ringRect.contains(CGPoint(x: fieldRect.midX, y: fieldRect.midY)) else { continue }
                if ring.width - fieldRect.width > 25.0 || ring.height - fieldRect.height > 3.0 {
                    add(3, "ringAroundMoreThanInput", "ringAround:\(field.element)",
                        "focus ring around \(field.element)",
                        "ring=\(Int(ring.width))x\(Int(ring.height)) "
                            + "input=\(Int(fieldRect.width))x\(Int(fieldRect.height))")
                }
            }
        }

        // Rule 4: icons and icon buttons carry a word or a tooltip.
        for fact in facts where fact.role == "icon" && fact.detail == "labelled" {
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

        // Rule 6: one row, one text size. Facts use their named step; a plain text the shared parts
        // never saw joins through its measured step when it stands inside a clickable control.
        struct SizeItem {
            var frame: CGRect
            var step: TranscriberTextStep
            var text: String
            var element: String
            var container: String
        }
        var sizeItems: [SizeItem] = []
        for fact in sized {
            guard let step = fact.textStep else { continue }
            sizeItems.append(SizeItem(
                frame: CGRect(x: fact.x, y: fact.y, width: fact.width, height: fact.height),
                step: step, text: fact.text ?? fact.element, element: fact.element,
                container: fact.container ?? fact.role))
        }
        for text in measured {
            let letters = text.text.unicodeScalars.filter {
                CharacterSet.alphanumerics.contains($0)
            }.count
            guard letters >= 2, text.inInteractive, text.sourceFact == false,
                  !text.inCombinedGroup, let step = text.measuredStep,
                  text.measuredStepConfidence >= 0.45 else { continue }
            let duplicate = sizeItems.contains { item in
                overlap(item.frame, text.frame) > 0.55
            }
            if duplicate { continue }
            sizeItems.append(SizeItem(frame: text.frame, step: step, text: text.text,
                                      element: text.element, container: text.semantic))
        }
        for i in sizeItems.indices {
            for j in sizeItems.indices where j > i
                && sameRow(sizeItems[i].frame, sizeItems[j].frame) {
                let a = sizeItems[i], b = sizeItems[j]
                if abs(a.step.points - b.step.points) > 0.5 {
                    add(6, "rowTextSize", "rowTextSize:\(obs.page):\(a.container)",
                        "\(a.element)(\(a.step.rawValue)), \(b.element)(\(b.step.rawValue))",
                        "sizes=\(a.step.rawValue),\(b.step.rawValue)")
                }
            }
        }

        // Rule 5: an empty fixed height above a list shows as a gap between the page head and
        // the first content element, wider than the page's normal gap.
        let bars = facts.filter { $0.role == "region" && $0.element == "pageBar" }
        let isBaseState = !obs.state.contains("menu=") && !obs.state.contains("click=")
            && !obs.state.contains("scrolled=end")
        let isPageSurface = isBaseState && (
            FinderReach.pageFolders.contains(obs.page)
            || obs.page.split(separator: ":").first.map { FinderReach.pageFolders.contains(String($0)) } == true
            || obs.page.hasPrefix("settings:") || obs.page == "probe")
        if isPageSurface {
            let zoomScale = CGFloat(obs.zoom) / 100
            let bar = bars.max { a, b in
                (a.width * a.height) < (b.width * b.height)
            }
            var headBottom: CGFloat?
            var areaX: CGFloat = 197
            var areaRight: CGFloat = obs.width
            if let bar {
                headBottom = CGFloat(bar.y + bar.height)
                areaX = CGFloat(bar.x)
                areaRight = CGFloat(bar.x + bar.width)
            } else if pagesWithoutPageBar.contains(obs.page) {
                headBottom = 38 * zoomScale
                areaX = obs.width > 600 ? 197 : 0
                areaRight = obs.width
            }
            if let headBottom, headBottom > 0 {
                let headRect = bar.map {
                    CGRect(x: $0.x, y: $0.y, width: $0.width, height: $0.height)
                } ?? CGRect(x: 0, y: 0, width: obs.width, height: headBottom)
                let panelRects = facts.filter { $0.role == "menuPanel" }.map {
                    CGRect(x: $0.x, y: $0.y, width: $0.width, height: $0.height)
                }
                var top = Double.greatestFiniteMagnitude
                var topLabel = ""
                let excludedRoles: Set<String> = [
                    "region", "focusRing", "menuPanel", "menuRow", "menuRowTitle", "icon"
                ]
                for fact in facts {
                    guard !excludedRoles.contains(fact.role) else { continue }
                    let rect = CGRect(x: fact.x, y: fact.y, width: fact.width, height: fact.height)
                    guard rect.minY >= headBottom - 1 else { continue }
                    guard rect.minX < areaRight, rect.maxX > areaX else { continue }
                    guard overlap(rect, headRect) < 0.4 else { continue }
                    if panelRects.contains(where: { overlap(rect, $0) > 0.5 }) { continue }
                    if Double(rect.minY) < top {
                        top = Double(rect.minY)
                        topLabel = fact.text ?? fact.element
                    }
                }
                let textRoles: Set<String> = [
                    "AXStaticText", "AXHeading", "AXTextField", "AXTextArea", "AXSearchField",
                    "AXButton", "AXLink"
                ]
                for node in nodes where textRoles.contains(node.role) {
                    guard let rect = node.frame, rect.width > 1, rect.height > 1 else { continue }
                    guard rect.minY >= headBottom - 1 else { continue }
                    guard rect.minX < areaRight, rect.maxX > areaX else { continue }
                    guard overlap(rect, headRect) < 0.4 else { continue }
                    if panelRects.contains(where: { overlap(rect, $0) > 0.5 }) { continue }
                    if Double(rect.minY) < top {
                        top = Double(rect.minY)
                        topLabel = node.value.isEmpty ? node.label : node.value
                    }
                }
                if top < Double.greatestFiniteMagnitude {
                    let gap = top - Double(headBottom)
                    let expected = expectedGap(for: obs.page) * Double(zoomScale)
                    let emptyState = topLabel.lowercased().contains("nothing on this")
                    if gap > expected + 6 && !emptyState {
                        add(5, "fixedHeightAboveList", "fixedGap:\(obs.page)",
                            "empty space between page head and content",
                            "gap=\(Int(gap.rounded())) normal=\(Int(expected.rounded())) "
                                + "headBottom=\(Int(headBottom.rounded())) contentTop=\(Int(top.rounded()))")
                    }
                }
            }
        }

        // Rule 7: gray ink on what a person reads, does or opens, read from the drawn picture of
        // every visible text rather than from a colour the part promised.
        let grayTextTrimmed = { (value: String) in
            value.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        for text in measured where text.enabled && text.inkConfidence >= 0.6 {
            guard FinderInkLogic.isGray(ink: text.ink), text.ink != "onLightGray" else { continue }
            let trimmed = grayTextTrimmed(text.text)
            if trimmed == "More above" || trimmed == "More below" { continue }
            if !trimmed.unicodeScalars.contains(where: { CharacterSet.alphanumerics.contains($0) }) {
                continue
            }
            if let semantic = text.factSemantic {
                guard InterfaceInkRole.strictSemantics.contains(semantic) else { continue }
                let disabledControl = facts.contains { fact in
                    guard !fact.enabled else { return false }
                    let rect = CGRect(x: fact.x, y: fact.y, width: fact.width,
                                      height: fact.height)
                    return overlap(rect, text.frame) > 0.5
                }
                if disabledControl { continue }
            } else {
                if text.isPlaceholder || text.semantic == "hint" { continue }
                if text.inCombinedGroup { continue }
                let step = text.measuredStep ?? text.factStep
                let strongPlain: Bool
                if text.inInteractive {
                    strongPlain = text.primaryInContainer
                        && (step.map { $0.points >= TranscriberStep.text13 } ?? false)
                } else if text.nodeRole == "AXHeading" {
                    strongPlain = step.map { $0.points >= TranscriberStep.text16 } ?? false
                } else if text.nodeRole == "AXStaticText" {
                    let companion = facts.contains { fact in
                        guard fact.role == "eventCard" || fact.role == "row",
                              fact.text != text.text else { return false }
                        let rect = CGRect(x: fact.x, y: fact.y, width: fact.width,
                                          height: fact.height)
                        return overlap(rect, text.frame) > 0.5
                    }
                    let pageBarCaption = facts.contains { fact in
                        guard fact.role == "region" && fact.element == "pageBar" else {
                            return false
                        }
                        let rect = CGRect(x: fact.x, y: fact.y, width: fact.width,
                                          height: fact.height)
                        return overlap(rect, text.frame) > 0.55
                    }
                    let metadata = trimmed.unicodeScalars.contains {
                        CharacterSet.decimalDigits.contains($0) || $0 == "·"
                    } || trimmed.hasSuffix("…") || trimmed.hasSuffix(".")
                        || trimmed.contains(". ")
                    let allCaps = trimmed.contains(where: { $0.isLowercase }) == false
                    let nearText = measured.contains { other in
                        guard other.text != text.text, !FinderInkLogic.isGray(ink: other.ink),
                              overlap(other.frame, text.frame) < 0.2 else { return false }
                        let sharedX = min(other.frame.maxX, text.frame.maxX)
                            - max(other.frame.minX, text.frame.minX)
                        guard sharedX > 0.3 * min(other.frame.width, text.frame.width)
                        else { return false }
                        let gap = max(other.frame.minY - text.frame.maxY,
                                      text.frame.minY - other.frame.maxY)
                        return gap <= 10
                    } || facts.contains { fact in
                        guard let factText = fact.text, factText != trimmed,
                              fact.semantic != "icon" else { return false }
                        let rect = CGRect(x: fact.x, y: fact.y, width: fact.width,
                                          height: fact.height)
                        let sharedX = min(rect.maxX, text.frame.maxX)
                            - max(rect.minX, text.frame.minX)
                        guard sharedX > 0.3 * min(rect.width, text.frame.width) else {
                            return false
                        }
                        let gap = max(rect.minY - text.frame.maxY,
                                      text.frame.minY - rect.maxY)
                        return gap <= 5
                    }
                    let iconLine = facts.contains { fact in
                        guard fact.role == "icon" else { return false }
                        let rect = CGRect(x: fact.x, y: fact.y, width: fact.width,
                                          height: fact.height)
                        let sharedY = min(rect.maxY, text.frame.maxY)
                            - max(rect.minY, text.frame.minY)
                        let gap = text.frame.minX - rect.maxX
                        return sharedY > 0.3 * min(rect.height, text.frame.height)
                            && gap >= -18 && gap <= 16
                    }
                    let controlLabel = nodes.contains { node in
                        guard let nf = node.frame else { return false }
                        let roles: Set<String> = [
                            "AXTextField", "AXTextArea", "AXSearchField", "AXCheckBox",
                            "AXSwitch", "AXPopUpButton", "AXMenuButton", "AXRadioButton"
                        ]
                        guard roles.contains(node.role) else { return false }
                        let sharedX = min(nf.maxX, text.frame.maxX)
                            - max(nf.minX, text.frame.minX)
                        let sharedY = min(nf.maxY, text.frame.maxY)
                            - max(nf.minY, text.frame.minY)
                        let sideGap = max(nf.minX - text.frame.maxX, 0)
                        if sharedY > 0.3 * min(nf.height, text.frame.height),
                           nf.minX >= text.frame.maxX - 2, sideGap <= 40 { return true }
                        let verticalGap = max(nf.minY - text.frame.maxY,
                                              text.frame.minY - nf.maxY)
                        return sharedX > 0.3 * min(nf.width, text.frame.width)
                            && (sharedY > 0 || verticalGap <= 48)
                    }
                    let doneItem = nodes.contains { node in
                        guard node.role == "AXButton",
                              node.label.contains("Mark as not done"),
                              let nf = node.frame else { return false }
                        let sharedY = min(nf.maxY, text.frame.maxY)
                            - max(nf.minY, text.frame.minY)
                        return sharedY > 0.3 * min(nf.height, text.frame.height)
                    }
                    let grayBlock = measured.contains { other in
                        guard other.text != text.text, FinderInkLogic.isGray(ink: other.ink),
                              overlap(other.frame, text.frame) < 0.2 else { return false }
                        let sharedX = min(other.frame.maxX, text.frame.maxX)
                            - max(other.frame.minX, text.frame.minX)
                        guard sharedX > 0.3 * min(other.frame.width, text.frame.width)
                        else { return false }
                        let gap = max(other.frame.minY - text.frame.maxY,
                                      text.frame.minY - other.frame.maxY)
                        return gap >= 0 && gap <= 24
                    }
                    strongPlain = !companion && !pageBarCaption && !metadata && !allCaps
                        && !nearText && !iconLine && !controlLabel && !doneItem
                        && !grayBlock && (step != nil
                        && step!.points >= TranscriberStep.text13)
                } else {
                    strongPlain = false
                }
                guard strongPlain else { continue }
            }
            add(7, "grayInk", "grayInk:\(text.semantic):\(text.ink)",
                text.element,
                "ink=\(text.ink) hex=\(text.inkHex) confidence=\(String(format: "%.2f", text.inkConfidence)) "
                    + "semantic=\(text.semantic) text=\"\(text.text)\"")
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
            groups["\(finding.page)|\(finding.rule)|\(finding.check)|\(finding.cause)", default: []]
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
            let measured = group.count == 1
                ? first.measured
                : "\(first.measured) · \(group.count) rows"
            return FinderFinding(
                id: id, page: pages.joined(separator: ", "), element: first.element,
                rule: first.rule, check: first.check, measured: measured,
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

    static func nodes(of probe: RenderedViewProbe<AnyView>,
                      detail: Bool = false, strictClip: Bool = false) -> [FinderNode] {
        probe.nodesWithVisibility(strictClip: strictClip).map { entry in
            let node = entry.node
            return FinderNode(
                label: node.label ?? "", value: node.value ?? "", help: node.help ?? "",
                role: node.role ?? "", identifier: node.identifier,
                hint: detail ? node.hint : nil, frame: entry.frame,
                isFocused: detail ? node.isFocused : false,
                isEnabled: detail ? node.isEnabledForAccessibility : true,
                customActions: detail ? node.customActionNames : [], visible: entry.visible)
        }
    }

    static func nodes(of probe: RenderedViewProbe<AnyView>,
                      live: [RenderedAccessibilityNode],
                      detail: Bool = false) -> [FinderNode] {
        live.map { node in
            FinderNode(
                label: node.label ?? "", value: node.value ?? "", help: node.help ?? "",
                role: node.role ?? "", identifier: node.identifier,
                hint: detail ? node.hint : nil, frame: probe.localFrame(node),
                isFocused: detail ? node.isFocused : false,
                isEnabled: detail ? node.isEnabledForAccessibility : true,
                customActions: detail ? node.customActionNames : [])
        }
    }

    static func nodes(of probe: MeetingPageProbe, detail: Bool = false) -> [FinderNode] {
        probe.nodesWithVisibility().map { entry in
            let node = entry.node
            let screen = node.frame
            var attrs: CGRect?
            if !screen.isNull, screen.width > 0, screen.height > 0 {
                let local = probe.hostWindow.convertFromScreen(screen)
                attrs = CGRect(x: local.minX, y: probe.hostWindow.frame.height - local.maxY,
                               width: local.width, height: local.height)
            }
            return FinderNode(
                label: node.label ?? "", value: node.value ?? "", help: node.help ?? "",
                role: node.role ?? "", identifier: node.identifier,
                hint: detail ? node.hint : nil, frame: attrs,
                isFocused: detail ? node.isFocused : false,
                isEnabled: detail ? node.isEnabledForAccessibility : true,
                customActions: detail ? node.customActionNames : [], visible: entry.visible)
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
            $0.showFloatingIndicator = on
            $0.showHotkeyOnFloatingIndicator = on
            $0.enableBufferedLiveDictation = on
            $0.enableNearMatchSuggestions = on
            $0.enableDictionaryCorrectionPrompts = on
            $0.enableAutomaticDiagnosticIssuePrompts = on
            $0.enableScreenContext = on
            $0.enableDictationOCRContext = on
            $0.enableLiveStreamingPartials = on
            $0.enablePostProcessor = on
            $0.enableDoubleTapDictation = on
            $0.diarizeMicrophoneAudio = on
            $0.autoRecordMeetings = on
            $0.pauseMediaDuringDictation = on
            $0.muteSystemAudioDuringDictation = on
            $0.meetingHookEnabled = on
            $0.autoExportMarkdownEnabled = on
            $0.enableComputerUseHotkey = on
            $0.enableMeetingRecordingHotkey = on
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
                      "64b-screen-sources-windows"]
        for name in sheets {
            list.append(FinderSurface(id: "sheet:\(name)", area: "Sheets", kind: "sheet",
                                      target: .shot(name)))
        }
        let notch = ["48-notch-computer-use-listening", "49-notch-live-instruction",
                     "50-notch-live-instruction-review"]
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

    private func makeObservation(page: String, surface: String, row: FinderMatrixRow,
                                 state: String, width: CGFloat, height: CGFloat, zoom: Int,
                                 rep: NSBitmapImageRep?, facts: [InterfaceFactRecord],
                                 nodes: [FinderNode], pointers: [InterfacePointerRecord],
                                 cuts: [InterfaceCutRecord], clickResults: [FinderClickResult],
                                 focusFacts: [InterfaceFactRecord]) -> FinderObservation {
        let zoomFactor = TranscriberTheme.zoom.factor
        // An open action panel is an opaque overlay over the page. Its own rows belong to the
        // separate menu walk; the page behind it is covered where the panel stands.
        let panels = facts.filter { $0.role == "menuPanel" && $0.width > 8 && $0.height > 8 }
            .map { CGRect(x: $0.x, y: $0.y, width: $0.width, height: $0.height) }
        func covered(_ rect: CGRect) -> Bool {
            panels.contains { panel in
                let inColumn = rect.midX >= panel.minX - 1 && rect.midX <= panel.maxX + 1
                return inColumn && rect.midY >= panel.minY - 1
            }
        }
        let keptFacts = panels.isEmpty ? facts : facts.filter { fact in
            !covered(CGRect(x: fact.x, y: fact.y, width: fact.width, height: fact.height))
        }
        let keptNodes = panels.isEmpty ? nodes : nodes.filter { node in
            guard let frame = node.frame else { return true }
            return !covered(frame)
        }
        let keptPointers = panels.isEmpty ? pointers : pointers.filter { pointer in
            !covered(CGRect(x: pointer.x, y: pointer.y, width: pointer.width,
                            height: pointer.height))
        }
        let keptCuts = panels.isEmpty ? cuts : cuts.filter { cut in
            !covered(CGRect(x: cut.x, y: cut.y, width: cut.width, height: cut.height))
        }
        let keptFocus = panels.isEmpty ? focusFacts : focusFacts.filter { fact in
            !covered(CGRect(x: fact.x, y: fact.y, width: fact.width, height: fact.height))
        }
        let measured: [FinderMeasuredText]
        if let rep, let bitmap = FinderBitmap(rep: rep, viewWidth: width, viewHeight: height) {
            measured = FinderTextMeasurement.measure(
                nodes: keptNodes, facts: keptFacts, cuts: keptCuts, bitmap: bitmap,
                viewWidth: width, viewHeight: height, zoomFactor: zoomFactor, page: page)
        } else {
            measured = []
        }
        return FinderObservation(
            surface: surface, page: page, width: width, height: height, zoom: zoom, state: state,
            facts: keptFacts, nodes: keptNodes, clickResults: clickResults, focusFacts: keptFocus,
            picture: "", pointers: keptPointers, cuts: keptCuts, measuredTexts: measured)
    }

    /// Saves the picture of a finding and returns its relative path. The base state keeps the
    /// historical name; an extra state adds a short suffix so its picture cannot overwrite another.
    /// A short state tag for the picture name so two matrix rows at one width and zoom never
    /// overwrite each other's picture. The base row keeps the plain name.
    private func stateSuffix(_ row: FinderMatrixRow) -> String {
        guard row != FinderMatrix.base else { return "" }
        return "w\(row.week)-p\(row.privacy)-f\(row.features)-pn\(row.panel)"
    }

    private func attachPicture(_ observation: inout FinderObservation, rep: NSBitmapImageRep?,
                               suffix: String = "") {
        let raw = FinderChecks.check(observation)
        guard !raw.isEmpty, let rep, let png = rep.representation(using: .png, properties: [:])
        else { return }
        let folder = Self.outputDirectory.appendingPathComponent("pictures", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let base = observation.surface.replacingOccurrences(of: ":", with: "-")
        let tail = suffix.isEmpty ? "" : "-\(suffix)"
        let file = folder.appendingPathComponent(
            "\(base)-\(Int(observation.width))-\(observation.zoom)\(tail).png")
        try? png.write(to: file)
        observation.picture = "pictures/\(file.lastPathComponent)"
    }

    private func observe(surface: FinderSurface, row: FinderMatrixRow,
                         fixture: Fixture, explore: Bool = false,
                         captureScroll: Bool = false) async -> FinderObservation? {
        extraObservations = []
        guard let opened = target(for: surface, fixture: fixture, row: row) else { return nil }
        let width = max(320, opened.width)
        let height = max(300, opened.height)
        FinderSupport.setZoom(opened.zoom)
        InterfaceFactCenter.shared.begin(page: surface.id)
        let probe = RenderedViewProbe(opened.view, width: width, height: height)
        await probe.settle(14)
        let rep = probe.snapshot()
        let facts = probe.facts
        let strictClip = surface.kind != "page" && surface.kind != "state"
            && surface.kind != "settings"
        let nodes = FinderSupport.nodes(of: probe, detail: explore, strictClip: strictClip)
        let pointers = InterfaceFactCenter.shared.pointers
        let cuts = InterfaceFactCenter.shared.cuts
        let stateTag = stateSuffix(row)
        var observation = makeObservation(
            page: surface.id, surface: surface.id, row: row, state: row.state,
            width: width, height: height, zoom: opened.zoom, rep: rep, facts: facts,
            nodes: nodes, pointers: pointers, cuts: cuts, clickResults: [], focusFacts: [])
        attachPicture(&observation, rep: rep, suffix: stateTag)

        // Focus the first text input and read the ring it draws.
        var focusFacts: [InterfaceFactRecord] = facts
        if let input = probe.nodes.first(where: {
            $0.role == "AXTextField" || $0.role == "AXTextArea"
                || $0.role == "AXSearchField"
        }) {
            input.focus()
            await probe.settle(8)
            focusFacts = probe.facts
        }
        observation.focusFacts = focusFacts

        var observations: [FinderObservation] = [observation]

        // Scroll every scroll view to its end once for this surface and read what was below,
        // with the same panel state. The view returns to its top before menu exploration.
        if captureScroll {
            var didScroll = false
            for scroll in probe.scrollViews where scroll.documentView != nil {
                let document = scroll.documentView?.bounds.height ?? 0
                let clip = scroll.contentView.bounds.height
                let maximum = max(0, document - clip)
                if maximum > 1 {
                    scroll.contentView.scroll(to: NSPoint(x: 0, y: maximum))
                    scroll.reflectScrolledClipView(scroll.contentView)
                    didScroll = true
                }
            }
            if didScroll {
                await probe.settle(10)
                let endRep = probe.snapshot()
                var endObservation = makeObservation(
                    page: surface.id, surface: surface.id, row: row,
                    state: "\(row.state) scrolled=end", width: width, height: height,
                    zoom: opened.zoom, rep: endRep, facts: probe.facts,
                    nodes: FinderSupport.nodes(of: probe, strictClip: strictClip),
                    pointers: InterfaceFactCenter.shared.pointers,
                    cuts: InterfaceFactCenter.shared.cuts, clickResults: [],
                    focusFacts: probe.facts)
                let scrollSuffix = stateTag.isEmpty ? "scrolled-end"
                    : "\(stateTag)-scrolled-end"
                attachPicture(&endObservation, rep: endRep, suffix: scrollSuffix)
                observations.append(endObservation)
            }
            for scroll in probe.scrollViews where scroll.documentView != nil {
                scroll.contentView.scroll(to: .zero)
                scroll.reflectScrolledClipView(scroll.contentView)
            }
            if didScroll { await probe.settle(4) }
        }

        if explore {
            let menuObservations = await menuObservations(surface: surface, row: row,
                                                          probe: probe, baseNodes: nodes,
                                                          width: width, height: height,
                                                          zoom: opened.zoom)
            observations.append(contentsOf: menuObservations)
            let clicks = await clickToTypingResults(surface: surface, row: row, fixture: fixture,
                                                    baseNodes: nodes)
            if !clicks.isEmpty {
                for click in clicks {
                    let clickFinding = FinderChecks.check(FinderObservation(
                        surface: surface.id, page: surface.id, width: width, height: height,
                        zoom: opened.zoom, state: row.state, facts: [], nodes: [],
                        clickResults: [click], focusFacts: [], picture: ""))
                    if !clickFinding.isEmpty {
                        observations.append(FinderObservation(
                            surface: surface.id, page: surface.id, width: width, height: height,
                            zoom: opened.zoom, state: "\(row.state) click=\(click.label)",
                            facts: [], nodes: [], clickResults: [click], focusFacts: [],
                            picture: observation.picture))
                    }
                }
            }
        }

        probe.close()
        InterfaceFactCenter.shared.end()
        // The first observation is what the run returns for this row; the extra states are
        // appended by the runner through the `extraObservations` hook.
        extraObservations = Array(observations.dropFirst())
        return observations.first
    }

    private var extraObservations: [FinderObservation] = []

    private struct FinderClickCandidate {
        var label: String
        var element: String
        var identifier: String?
        var frame: CGRect?
        var role: String
        var actionName: String?
    }

    private static let editWords: Set<String> = [
        "add", "new", "edit", "rename", "create", "change", "name", "duplicate"
    ]

    private static func words(in text: String) -> [String] {
        text.lowercased().split { !$0.isLetter }.map(String.init)
    }

    private static func editWord(in text: String) -> String? {
        words(in: text).first { editWords.contains($0) }
    }

    /// Presses every control that can open a field and every editable text action, one at a time,
    /// in a fresh view of the same page. A press counts only when a text field actually appears.
    private func clickToTypingResults(surface: FinderSurface, row: FinderMatrixRow,
                                      fixture: Fixture,
                                      baseNodes: [FinderNode]) async -> [FinderClickResult] {
        let fieldRoles: Set<String> = ["AXTextField", "AXTextArea", "AXSearchField"]
        let baseFields = baseNodes.filter { fieldRoles.contains($0.role) }.count
        var candidates: [FinderClickCandidate] = []
        var seen = Set<String>()
        let hasOwnSidebar = (surface.kind == "page" || surface.kind == "state"
            || surface.kind == "settings") && surface.id != "sidebar" && surface.id != "meeting"
        for node in baseNodes {
            let label = node.label.trimmingCharacters(in: .whitespacesAndNewlines)
            let value = node.value.trimmingCharacters(in: .whitespacesAndNewlines)
            let help = node.help.trimmingCharacters(in: .whitespacesAndNewlines)
            let hint = hintText(node)
            if hasOwnSidebar, let frame = node.frame, frame.maxX <= 197 { continue }
            if node.role == "AXButton" {
                let words = "\(label) \(help) \(hint)"
                let lowered = words.lowercased()
                guard !lowered.contains("opens a menu") else { continue }
                let ignored = ["new feature", "drag to", "sort by", "width", "send question",
                               "copy ", "new tab", "notification", "add app", "choose",
                               "import", "export", "reveal", "select folder", "folder path",
                               "shortcut key", "records a new shortcut"]
                guard !ignored.contains(where: { lowered.contains($0) }) else { continue }
                guard Self.editWord(in: words) != nil else { continue }
                let element = !label.isEmpty ? label : help
                let key = "button|\(element)|\(node.identifier ?? "")"
                guard !seen.contains(key) else { continue }
                seen.insert(key)
                candidates.append(FinderClickCandidate(
                    label: label, element: element, identifier: node.identifier,
                    frame: node.frame, role: node.role, actionName: nil))
            }
            for action in node.customActions where Self.editWord(in: action) != nil {
                let shown = !label.isEmpty ? label : (!value.isEmpty ? value : help)
                let key = "action|\(action)|\(shown)|\(node.identifier ?? "")"
                guard !seen.contains(key) else { continue }
                seen.insert(key)
                candidates.append(FinderClickCandidate(
                    label: shown, element: "\(String(shown.prefix(36))) · \(action)",
                    identifier: node.identifier, frame: node.frame, role: node.role,
                    actionName: action))
            }
        }
        var out: [FinderClickResult] = []
        for candidate in candidates {
            FinderSupport.applyMatrix(fixture, row)
            guard let opened = target(for: surface, fixture: fixture, row: row) else { continue }
            let width = max(320, opened.width)
            let height = max(300, opened.height)
            FinderSupport.setZoom(opened.zoom)
            let probe = RenderedViewProbe(opened.view, width: width, height: height,
                                          actsAsKey: true)
            await probe.settle(4)
            let liveNodes = probe.nodes
            let fresh = FinderSupport.nodes(of: probe, live: liveNodes, detail: true)
            let match = fresh.first { node in
                if let action = candidate.actionName, !node.customActions.contains(action) {
                    return false
                }
                if let identifier = candidate.identifier, !identifier.isEmpty {
                    if node.identifier != identifier { return false }
                }
                if candidate.actionName == nil, !candidate.label.isEmpty {
                    if node.label != candidate.label, !node.label.hasPrefix(candidate.label) {
                        return false
                    }
                }
                if let action = candidate.actionName {
                    return node.label == candidate.label || node.value == candidate.label
                        || candidate.frame.map { frame in
                            node.frame.map { abs($0.midX - frame.midX) < 12
                                && abs($0.midY - frame.midY) < 12 } ?? false
                        } ?? true
                }
                if candidate.actionName == nil, let identifier = candidate.identifier,
                   !identifier.isEmpty { return true }
                if let frame = candidate.frame, let nodeFrame = node.frame {
                    return abs(nodeFrame.midX - frame.midX) < 14
                        && abs(nodeFrame.midY - frame.midY) < 14
                }
                return true
            }
            guard let match, let matchIndex = fresh.firstIndex(of: match),
                  matchIndex < liveNodes.count else {
                probe.close()
                continue
            }
            let live = liveNodes[matchIndex]
            let anchorBefore = fresh.filter {
                ($0.frame?.minX ?? 0) > 190 && !$0.label.isEmpty
            }.map { "\($0.role)|\($0.label)" }
            let executed: Bool
            if let action = candidate.actionName {
                executed = live.runAction(named: action)
            } else {
                executed = live.press()
            }
            await probe.settle(6)
            if executed {
                let after = FinderSupport.nodes(of: probe)
                let anchorsAfter = Set(after.filter {
                    ($0.frame?.minX ?? 0) > 190 && !$0.label.isEmpty
                }.map { "\($0.role)|\($0.label)" })
                let kept = anchorBefore.filter { anchorsAfter.contains($0) }.count
                let samePage = anchorBefore.isEmpty
                    || Double(kept) / Double(anchorBefore.count) >= 0.75
                let fields = after.filter { fieldRoles.contains($0.role) }
                if samePage, fields.count > baseFields {
                    out.append(FinderClickResult(
                        element: candidate.element, label: candidate.label,
                        typingAfterOnePress: probe.isTypingTarget,
                        responder: probe.responderName))
                }
            }
            probe.close()
        }
        return out
    }

    private func hintText(_ node: FinderNode) -> String { node.hint ?? "" }

    private func snapshotWindow(_ window: NSWindow?) -> NSBitmapImageRep? {
        guard let view = window?.contentView, view.bounds.width > 0, view.bounds.height > 0,
              let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return nil }
        view.cacheDisplay(in: view.bounds, to: rep)
        return rep
    }

    private static let menuPanelRoles: Set<String> = [
        "menuPanel", "menuRow", "menuRowTitle", "field", "searchField", "button", "buttonLabel",
        "icon", "focusRing"
    ]

    private func panelFacts(_ facts: [InterfaceFactRecord]) -> [InterfaceFactRecord] {
        let panels = facts.filter { $0.role == "menuPanel" }
        guard let first = panels.first else { return facts.filter {
            Self.menuPanelRoles.contains($0.role)
        } }
        var union = CGRect(x: first.x, y: first.y, width: first.width, height: first.height)
        for panel in panels.dropFirst() {
            union = union.union(CGRect(x: panel.x, y: panel.y, width: panel.width,
                                       height: panel.height))
        }
        let bounds = union.insetBy(dx: -4, dy: -4)
        return facts.filter { fact in
            guard Self.menuPanelRoles.contains(fact.role) else { return false }
            if fact.role == "menuPanel" { return true }
            let rect = CGRect(x: fact.x, y: fact.y, width: fact.width, height: fact.height)
            return rect.intersects(bounds)
        }
    }

    /// Opens every menu trigger, item context menu and picker the page exposes, reads the panel
    /// as the app really builds it, then closes it. The menu window stays hidden while the
    /// finder gate is open, so no live window ever reaches the screen.
    private func menuObservations(surface: FinderSurface, row: FinderMatrixRow,
                                  probe: RenderedViewProbe<AnyView>, baseNodes: [FinderNode],
                                  width: CGFloat, height: CGFloat,
                                  zoom: Int) async -> [FinderObservation] {
        let host = TranscriberMenuPanelHost.shared
        var observations: [FinderObservation] = []
        let pageRect = CGRect(x: 0, y: 0, width: width, height: height)

        struct Trigger {
            var kind: String
            var kindLabel: String
            var identifier: String?
            var label: String
            var frame: CGRect?
            var itemID: String?
        }
        var triggers: [Trigger] = []
        var seenNode = Set<String>()
        let pageHasSidebar = surface.kind == "page" || surface.kind == "state"
            || surface.kind == "settings"
        let menuRoles: Set<String> = ["AXMenuButton", "AXPopUpButton", "AXDisclosureTriangle"]
        for node in baseNodes {
            let help = node.help.trimmingCharacters(in: .whitespacesAndNewlines)
            let hint = hintText(node).trimmingCharacters(in: .whitespacesAndNewlines)
            let isMenu = menuRoles.contains(node.role)
                || help.lowercased().contains("opens a menu")
                || hint.lowercased().contains("opens a menu")
            guard isMenu else { continue }
            guard let frame = node.frame, frame.intersects(pageRect) else { continue }
            if pageHasSidebar, surface.id != "sidebar", frame.midX < 200 { continue }
            let label = !node.label.isEmpty ? node.label : (!help.isEmpty ? help : hint)
            let key = "\(node.identifier ?? "")|\(label)|\(Int(frame.midX))|\(Int(frame.midY))"
            guard !seenNode.contains(key) else { continue }
            seenNode.insert(key)
            triggers.append(Trigger(kind: "node", kindLabel: "trigger", identifier: node.identifier,
                                    label: label, frame: frame, itemID: nil))
        }
        let registry = TranscriberSecondaryClickRegistry.shared
        let windowID = ObjectIdentifier(probe.window)
        var seenItem = Set<String>()
        for registration in registry.registrations
        where registration.windowID == windowID && !registration.itemID.isEmpty {
            guard let frame = registration.currentFrame(), frame.width > 1, frame.height > 1,
                  frame.intersects(pageRect) else { continue }
            if pageHasSidebar, surface.id != "sidebar", frame.midX < 200 { continue }
            let intersectsNodeTrigger = triggers.contains { trigger in
                guard trigger.kind == "node", let nodeFrame = trigger.frame else { return false }
                return FinderChecks.overlap(frame, nodeFrame) > 0.5
            }
            if intersectsNodeTrigger { continue }
            guard !seenItem.contains(registration.itemID) else { continue }
            seenItem.insert(registration.itemID)
            triggers.append(Trigger(kind: "secondary", kindLabel: "context",
                                    identifier: nil, label: registration.itemID, frame: frame,
                                    itemID: registration.itemID))
        }

        var index = 0
        for trigger in triggers {
            host.close(notify: true)
            InterfaceFactCenter.shared.begin(page: surface.id)
            var opened = false
            if trigger.kind == "secondary", let itemID = trigger.itemID {
                opened = registry.trigger(itemID: itemID)
            } else {
                let liveNodes = probe.nodes
                let freshNodes = FinderSupport.nodes(of: probe, live: liveNodes)
                let matchIndex = freshNodes.firstIndex { node in
                    if let identifier = trigger.identifier, !identifier.isEmpty {
                        if node.identifier != identifier { return false }
                    }
                    let label = !node.label.isEmpty ? node.label : node.help
                    if label != trigger.label { return false }
                    if let frame = trigger.frame, let nodeFrame = node.frame {
                        return abs(nodeFrame.midX - frame.midX) < 12
                            && abs(nodeFrame.midY - frame.midY) < 12
                    }
                    return true
                }
                if let matchIndex, matchIndex < liveNodes.count {
                    opened = liveNodes[matchIndex].press()
                }
            }
            if opened {
                await probe.settle(2)
                if !host.isOpen { await probe.settle(2) }
            }
            if host.isOpen {
                let request = host.currentRequest
                let label = request?.title ?? trigger.label
                let panelWindow = host.window
                panelWindow?.contentView?.layoutSubtreeIfNeeded()
                host.currentHostingView?.layoutSubtreeIfNeeded()
                await probe.settle(1)
                let panelView = host.currentHostingView
                let panelWidth = panelView?.bounds.width ?? panelWindow?.contentView?.bounds.width
                    ?? width
                let panelHeight = panelView?.bounds.height ?? panelWindow?.contentView?.bounds.height
                    ?? height
                let facts = panelFacts(InterfaceFactCenter.shared.facts)
                let idealWidth: Double? = request.map {
                    let unzoomed = Double(TranscriberMenuPanelLayout.listWidth(
                        sections: $0.sections, width: $0.width, triggerWidth: $0.triggerWidth,
                        placeholder: $0.variant == .listWithField ? $0.placeholder : nil,
                        footer: $0.footer, footerActions: $0.footerActions,
                        exempt: $0.staysActualSize))
                    return unzoomed * Double(TranscriberTheme.zoom.factor)
                }
                var observation = FinderObservation(
                    surface: surface.id, page: surface.id, width: max(1, panelWidth),
                    height: max(1, panelHeight), zoom: zoom,
                    state: "\(row.state) menu=\(label) [\(trigger.kindLabel)]",
                    facts: facts, nodes: [], clickResults: [], focusFacts: facts, picture: "",
                    pointers: InterfaceFactCenter.shared.pointers,
                    cuts: InterfaceFactCenter.shared.cuts, measuredTexts: [],
                    menuIdealWidth: idealWidth)
                if !FinderChecks.check(observation).isEmpty {
                    let rep = snapshotWindow(panelWindow)
                    attachPicture(&observation, rep: rep, suffix: "menu-\(index)")
                }
                observations.append(observation)
                index += 1
            }
            host.close(notify: true)
            await probe.settle(1)
        }
        host.close(notify: true)
        return observations
    }

    private func observeMeetingPage(surface: FinderSurface, row: FinderMatrixRow,
                                    captureScroll: Bool = false,
                                    explore: Bool = false) async -> FinderObservation? {
        let width = CGFloat(row.width)
        let height: CGFloat = 790
        FinderSupport.setZoom(row.zoom)
        InterfaceFactCenter.shared.begin(page: "meeting")
        guard let probe = try? await MeetingPageProbe.make(width: width, height: height) else {
            InterfaceFactCenter.shared.end()
            return nil
        }
        await probe.settle(14)
        let rep = probe.snapshot()
        let facts = probe.facts
        let nodes = FinderSupport.nodes(of: probe)
        let stateTag = stateSuffix(row)
        var observation = makeObservation(
            page: "meeting", surface: "meeting", row: row, state: row.state,
            width: width, height: height, zoom: row.zoom, rep: rep, facts: facts, nodes: nodes,
            pointers: InterfaceFactCenter.shared.pointers, cuts: InterfaceFactCenter.shared.cuts,
            clickResults: [], focusFacts: [])
        attachPicture(&observation, rep: rep, suffix: stateTag)
        var observations = [observation]
        var focusFacts = facts
        if let input = probe.allNodes.first(where: {
            $0.role == "AXTextField" || $0.role == "AXTextArea" || $0.role == "AXSearchField"
        }) {
            input.focus()
            await probe.settle(8)
            focusFacts = probe.facts
        }
        observation.focusFacts = focusFacts
        observations[0] = observation

        if captureScroll, let scroll = probe.pageScroll, let document = scroll.documentView {
            let maximum = max(0, document.bounds.height - scroll.contentView.bounds.height)
            if maximum > 1 {
                scroll.contentView.scroll(to: NSPoint(x: 0, y: maximum))
                scroll.reflectScrolledClipView(scroll.contentView)
                await probe.settle(10)
                let endRep = probe.snapshot()
                var endObservation = makeObservation(
                    page: "meeting", surface: "meeting", row: row,
                    state: "\(row.state) scrolled=end", width: width, height: height,
                    zoom: row.zoom, rep: endRep, facts: probe.facts,
                    nodes: FinderSupport.nodes(of: probe),
                    pointers: InterfaceFactCenter.shared.pointers,
                    cuts: InterfaceFactCenter.shared.cuts, clickResults: [],
                    focusFacts: probe.facts)
                let scrollSuffix = stateTag.isEmpty ? "scrolled-end"
                    : "\(stateTag)-scrolled-end"
                attachPicture(&endObservation, rep: endRep, suffix: scrollSuffix)
                observations.append(endObservation)
            }
        }
        if explore {
            let menus = await menuObservations(surface: surface, row: row,
                                               probe: probe.renderedProbe, baseNodes: nodes,
                                               width: width, height: height, zoom: row.zoom)
            observations.append(contentsOf: menus)
            if let fixture = try? pool.fixture(for: row) {
                let clicks = await clickToTypingResults(surface: surface, row: row,
                                                        fixture: fixture, baseNodes: nodes)
                for click in clicks {
                    var clickObs = FinderObservation(
                        surface: surface.id, page: surface.id, width: width, height: height,
                        zoom: row.zoom, state: "\(row.state) click=\(click.label)",
                        facts: [], nodes: [], clickResults: [click], focusFacts: [], picture: "")
                    if !FinderChecks.check(clickObs).isEmpty { observations.append(clickObs) }
                }
            }
        }
        probe.close()
        InterfaceFactCenter.shared.end()
        extraObservations = Array(observations.dropFirst())
        return observations.first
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
            let exploreRow = rows.first(where: { $0.panel == "closed" }) ?? rows.first
            var explored = false
            var scrolled = false
            let pageStart = Date()
            for row in rows {
                let exploreKind = surface.kind == "page" || surface.kind == "state"
                    || surface.kind == "settings"
                let explore = exploreKind && !explored && row == exploreRow
                if explore { explored = true }
                let captureScroll = !scrolled && row == exploreRow
                if captureScroll { scrolled = true }
                extraObservations = []
                if surface.id == "meeting" {
                    if let observation = await observeMeetingPage(surface: surface, row: row,
                                                                   captureScroll: captureScroll,
                                                                   explore: explore) {
                        observations.append(observation)
                        observations.append(contentsOf: extraObservations)
                    } else {
                        unfound.append("\(surface.id): could not open")
                    }
                    extraObservations = []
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
                if let observation = await observe(surface: surface, row: row, fixture: fixture,
                                                   explore: explore, captureScroll: captureScroll) {
                    observations.append(observation)
                    observations.append(contentsOf: extraObservations)
                } else {
                    unfound.append("\(surface.id): could not open")
                }
                extraObservations = []
            }
            pageSeconds[surface.id] = Date().timeIntervalSince(pageStart)
        }
        if !unfound.isEmpty {
            throw FinderRunFailure(unfound.joined(separator: "; "))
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
            staleExceptions: stale,
            scrollObservations: observations.filter { $0.state.contains("scrolled=end") }.count,
            menuObservations: observations.filter { $0.state.contains("menu=") }.count,
            clickObservations: observations.filter { $0.state.contains("click=") }.count)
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
                    },
                    cuts: obs.cuts,
                    pointers: obs.pointers)
            }
            let debugData = try encoder.encode(debug)
            try debugData.write(to: folder.appendingPathComponent("facts-debug.json"))
            let textDebug = result.observations.flatMap { obs in
                obs.measuredTexts.map { item in
                    FinderDebugText(
                        surface: obs.surface, state: obs.state, text: item.text,
                        fullText: item.fullText, role: item.nodeRole,
                        factRole: item.factRole, sourceFact: item.sourceFact,
                        inInteractive: item.inInteractive, semantic: item.semantic,
                        factSemantic: item.factSemantic, ink: item.ink, inkHex: item.inkHex,
                        inkConfidence: item.inkConfidence,
                        measuredStep: item.measuredStep?.rawValue,
                        stepConfidence: item.measuredStepConfidence, cut: item.cut,
                        enabled: item.enabled, frame: "\(item.frame)")
                }
            }
            let textData = try encoder.encode(textDebug)
            try textData.write(to: folder.appendingPathComponent("texts-debug.json"))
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
        func makeView() -> AnyView {
            AnyView(Text("Finder fact probe")
                .interfaceFact("rowTitle", element: "probe", text: "Finder fact probe",
                               font: .systemFont(ofSize: 13), textStep: .text13,
                               semantic: "value")
                .frame(width: 240, height: 30))
        }
        let off = RenderedViewProbe(makeView(), width: 300, height: 80)
        await off.settle(4)
        #expect(off.facts.isEmpty)
        off.close()
        InterfaceFactCenter.shared.begin(page: "fact-test")
        let on = RenderedViewProbe(makeView(), width: 300, height: 80)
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

    @Test("pointer and cut text report themselves while the gate is open")
    func pointerAndCutReportThemselves() async {
        FinderSupport.setZoom(100)
        InterfaceFactCenter.shared.end()
        var seenCutLog: [(String, String)] = []
        TranscriberCutTextLog.observer = { seenCutLog.append(($0, $1)) }
        defer { TranscriberCutTextLog.observer = nil }
        InterfaceFactCenter.shared.begin(page: "probe")
        let plain = AnyView(
            Text("A hand spot")
                .frame(width: 60, height: 18)
                .transcriberPointer(.hand))
        let plainProbe = RenderedViewProbe(plain, width: 300, height: 120)
        await plainProbe.settle(8)
        let handPointers = InterfaceFactCenter.shared.pointers
        let plainNodes = FinderSupport.nodes(of: plainProbe)
        plainProbe.close()
        InterfaceFactCenter.shared.end()
        #expect(handPointers.contains { $0.kind == "hand" },
                "plain pointers=\(handPointers.map { "\($0.kind)@\($0.x),\($0.y),\($0.width)x\($0.height)" }) nodes=\(plainNodes.map { "\($0.role):\($0.value):\(String(describing: $0.frame))" })")

        InterfaceFactCenter.shared.begin(page: "probe")
        let cutView = AnyView(
            Text("A cut sentence that needs room")
                .transcriberCut("A cut sentence that needs room")
                .frame(width: 60, height: 18))
        let cutProbe = RenderedViewProbe(cutView, width: 300, height: 120)
        await cutProbe.settle(12)
        let cuts = InterfaceFactCenter.shared.cuts
        let cutNodes = FinderSupport.nodes(of: cutProbe)
        cutProbe.close()
        InterfaceFactCenter.shared.end()
        #expect(cuts.contains { $0.full == "A cut sentence that needs room" && $0.isCut },
                "cuts=\(cuts.map { "\($0.full):\($0.isCut):\($0.shownWidth)/\($0.wholeWidth)" }) log=\(seenCutLog) nodes=\(cutNodes.map { "\($0.role):\($0.value):\(String(describing: $0.frame))" })")
    }

    @Test("each check finds a planted fault of its kind")
    func plantedChecks() {
        func fact(_ role: String, _ element: String, _ x: CGFloat, _ y: CGFloat,
                  _ width: CGFloat, _ height: CGFloat, text: String? = nil,
                  needed: CGFloat? = nil, step: TranscriberTextStep? = nil,
                  semantic: String = "value", row: String = "", container: String? = nil,
                  clipped: Bool = false, enabled: Bool = true,
                  focused: Bool = false, detail: String? = nil) -> InterfaceFactRecord {
            InterfaceFactRecord(
                page: "probe", role: role, element: element, text: text,
                neededWidth: Double(needed ?? text.map { CGFloat($0.count) * 7 } ?? 0),
                givenWidth: Double(width), x: Double(x), y: Double(y),
                width: Double(width), height: Double(height), textStep: step,
                semantic: semantic, row: row, container: container,
                clipped: clipped, focused: focused, enabled: enabled, detail: detail)
        }
        func cut(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat,
                 _ full: String, needed: CGFloat) -> InterfaceCutRecord {
            InterfaceCutRecord(x: Double(x), y: Double(y), width: Double(width),
                               height: Double(height), full: full, lines: 1,
                               shownWidth: Double(width), shownHeight: Double(height),
                               wholeWidth: Double(needed), wholeHeight: Double(height),
                               isCut: true, help: "")
        }
        func text(_ string: String, _ x: CGFloat, _ y: CGFloat, _ width: CGFloat,
                  _ height: CGFloat, ink: String = "primary", semantic: String = "value",
                  factSemantic: String? = nil, step: TranscriberTextStep? = .text13,
                  confidence: Double = 0.9, inInteractive: Bool = false,
                  enabled: Bool = true, placeholder: Bool = false) -> FinderMeasuredText {
            FinderMeasuredText(
                text: string, fullText: string,
                frame: CGRect(x: x, y: y, width: width, height: height),
                nodeRole: "AXStaticText", factRole: "rowTitle", element: string,
                semantic: semantic, factSemantic: factSemantic, factStep: step,
                measuredStep: step, measuredStepConfidence: confidence, ink: ink,
                inkHex: "#8C8D8D", inkNearest: ink, inkDistance: 0,
                inkConfidence: confidence, cut: false, enabled: enabled,
                inInteractive: inInteractive, primaryInContainer: inInteractive,
                inCombinedGroup: false, isPlaceholder: placeholder, sourceFact: false,
                lineCount: 1)
        }
        func observation(facts: [InterfaceFactRecord] = [], nodes: [FinderNode] = [],
                         clicks: [FinderClickResult] = [],
                         focusFacts: [InterfaceFactRecord] = [],
                         pointers: [InterfacePointerRecord] = [],
                         cuts: [InterfaceCutRecord] = [],
                         texts: [FinderMeasuredText] = []) -> FinderObservation {
            FinderObservation(surface: "probe", page: "probe", width: 800, height: 600,
                              zoom: 100, state: "planted", facts: facts, nodes: nodes,
                              clickResults: clicks, focusFacts: focusFacts, picture: "",
                              pointers: pointers, cuts: cuts, measuredTexts: texts)
        }
        func checks(_ obs: FinderObservation) -> Set<String> {
            Set(FinderChecks.check(obs).map(\.check))
        }
        // 1 and 8 text cut beside free room, and without its full text on hover
        let cutFact = fact("rowTitle", "A long meeting name", 20, 20, 80, 20,
                           text: "A long meeting name", step: .text13)
        let cutRecord = cut(20, 20, 80, 20, "A long meeting name", needed: 160)
        #expect(checks(observation(facts: [cutFact], cuts: [cutRecord]))
            .contains("textCutBesideFreeRoom"))
        #expect(checks(observation(facts: [cutFact], cuts: [cutRecord]))
            .contains("cutTextWithoutFullTooltip"))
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
        // 4 clickable without hand, with the pointer read from a pointer record
        #expect(checks(observation(facts: [stop])).contains("clickableWithoutHand"))
        let hand = InterfacePointerRecord(x: 300, y: 10, width: 200, height: 34, kind: "hand",
                                          enabled: true)
        #expect(!checks(observation(facts: [stop], pointers: [hand]))
            .contains("clickableWithoutHand"))
        let arrow = InterfacePointerRecord(x: 300, y: 10, width: 200, height: 34, kind: "arrow",
                                           enabled: true)
        #expect(checks(observation(facts: [stop], pointers: [arrow]))
            .contains("clickableWithoutHand"))
        // 5 click to typing
        let click = FinderClickResult(element: "Add", label: "Add",
                                      typingAfterOnePress: false, responder: "NSWindow")
        #expect(checks(observation(clicks: [click])).contains("clickToTyping"))
        // 6 focus ring around more than the input
        let ring = fact("focusRing", "focus ring", 100, 100, 300, 40, focused: true)
        let field = fact("field", "Job title", 240, 108, 140, 24, step: .text16, focused: true)
        #expect(checks(observation(facts: [field], focusFacts: [ring, field]))
            .contains("ringAroundMoreThanInput"))
        // 7 icon without word or tooltip
        let labelled = fact("icon", "Saved recording", 20, 20, 14, 14,
                            detail: "labelled")
        #expect(checks(observation(facts: [labelled])).contains("iconWithoutWordOrTooltip"))
        // 9 more than one text size in one row
        let small = fact("buttonLabel", "New folder", 100, 20, 90, 28, text: "New folder",
                         step: .text13, semantic: "buttonLabel")
        let large = fact("searchField", "Search meetings", 20, 20, 70, 28,
                         text: "Search", step: .text16)
        #expect(checks(observation(facts: [small, large])).contains("rowTextSize"))
        // 10 fixed height above a list
        let bar = fact("region", "pageBar", 0, 0, 800, 56, semantic: "pageBar",
                       container: "pageContent")
        let firstContent = fact("button", "New folder", 20, 80, 100, 28, step: .text13)
        #expect(checks(observation(facts: [bar, firstContent]))
            .contains("fixedHeightAboveList"))
        // 11 gray ink rule 7
        let gray = text("Jordan Vale", 20, 20, 120, 20, ink: "tertiary", semantic: "value",
                        factSemantic: "value")
        #expect(checks(observation(texts: [gray])).contains("grayInk"))
        // 12 stored Markdown marks
        let markdown = FinderNode(label: "**Decision**", value: "", help: "", role: "AXStaticText",
                                  identifier: nil, hint: nil, frame: nil, isFocused: false)
        #expect(checks(observation(nodes: [markdown])).contains("storedMarkdownMarks"))
        // Menu wider than its content, both by 160 points and by share.
        let panel = fact("menuPanel", "menu panel", 0, 0, 300, 200, detail: "300.00")
        let rowTitle = fact("menuRowTitle", "Filter", 20, 20, 40, 20, text: "Filter",
                            needed: 40, step: .text13)
        #expect(checks(observation(facts: [panel, rowTitle])).contains("menuWiderThanContent"))
        let smallPanel = fact("menuPanel", "small menu", 0, 0, 180, 120, detail: "180.00")
        let smallRow = fact("menuRowTitle", "One", 20, 20, 60, 20, text: "One",
                            needed: 60, step: .text13)
        #expect(checks(observation(facts: [smallPanel, smallRow])).contains("menuWiderThanContent"))
        // Bare icon button node without a word or a tooltip.
        let bare = FinderNode(label: "", value: "", help: "", role: "AXButton",
                              identifier: "meetings.week.fold", hint: nil, frame: nil,
                              isFocused: false)
        #expect(checks(observation(nodes: [bare]))
            .contains("iconButtonWithoutWordOrTooltip"))
        // Interactive row whose reactive area is smaller than the row.
        let row = fact("row", "A row", 20, 20, 300, 44, step: .text13, semantic: "value",
                       row: "listRow", container: "listRow", detail: "interactive")
        let rowPointer = InterfacePointerRecord(x: 20, y: 20, width: 300, height: 44,
                                                kind: "hand", enabled: true)
        let smallNode = FinderNode(label: "A row", value: "", help: "", role: "AXButton",
                                   identifier: nil, hint: nil,
                                   frame: CGRect(x: 20, y: 28, width: 300, height: 28),
                                   isFocused: false)
        #expect(checks(observation(facts: [row], nodes: [smallNode], pointers: [rowPointer]))
            .contains("clickableAreaSmallerThanRow"))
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
            FinderRawFinding(rule: 3, check: "clickableWithoutHand", cause: "pointer:button",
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

    @Test("same cause in many rows groups by shared part and page")
    func grouping() {
        let raw = [
            FinderRawFinding(rule: 3, check: "clickableWithoutHand", cause: "pointer:button",
                             page: "people", element: "Add", measured: "pointer=arrow",
                             state: "base", picture: "", weight: "P1"),
            FinderRawFinding(rule: 3, check: "clickableWithoutHand", cause: "pointer:button",
                             page: "people", element: "New folder", measured: "pointer=arrow",
                             state: "base", picture: "", weight: "P1"),
            FinderRawFinding(rule: 3, check: "clickableWithoutHand", cause: "pointer:button",
                             page: "meetings", element: "New folder", measured: "pointer=arrow",
                             state: "base", picture: "", weight: "P1")
        ]
        let (grouped, stale, _) = FinderChecks.finalize(raw, exceptions: [])
        #expect(grouped.count == 2)
        #expect(grouped.first { $0.page == "people" }?.elements.count == 2)
        #expect(grouped.first { $0.page == "meetings" }?.elements.count == 1)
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
        #expect(!ids.contains("notch:48-notch-quill-listening"))
        #expect(ids.contains("sheet:64b-screen-sources-windows"))
        #expect(!ids.contains("sheet:64-screen-sources-windows"))
    }

    @Test("planted rendered faults are found in a hidden window")
    func plantedRenderedFaults() async {
        FinderSupport.setZoom(100)
        @MainActor func measured(_ probe: RenderedViewProbe<AnyView>, width: CGFloat, height: CGFloat,
                      facts: [InterfaceFactRecord] = [],
                      cuts: [InterfaceCutRecord] = []) -> [FinderMeasuredText] {
            guard let rep = probe.snapshot(),
                  let bitmap = FinderBitmap(rep: rep, viewWidth: width, viewHeight: height)
            else { return [] }
            return FinderTextMeasurement.measure(
                nodes: FinderSupport.nodes(of: probe), facts: facts, cuts: cuts, bitmap: bitmap,
                viewWidth: width, viewHeight: height, zoomFactor: TranscriberTheme.zoom.factor,
                page: "planted")
        }
        let long = "Quarterly partner workshop planning review session for the region"
        InterfaceFactCenter.shared.begin(page: "planted-cut")
        let cutView = AnyView(
            Text(long)
                .font(.system(size: 13))
                .lineLimit(1)
                .frame(width: 90, height: 20)
                .interfaceFact("rowTitle", element: long, text: long,
                               font: .systemFont(ofSize: 13), textStep: .text13,
                               semantic: "value")
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20))
        let cutProbe = RenderedViewProbe(cutView, width: 500, height: 120)
        await cutProbe.settle(10)
        let cutFacts = cutProbe.facts
        let cutObs = FinderObservation(
            surface: "planted-cut", page: "planted-cut", width: 500, height: 120, zoom: 100,
            state: "planted", facts: cutFacts, nodes: FinderSupport.nodes(of: cutProbe),
            clickResults: [], focusFacts: [], picture: "",
            cuts: InterfaceFactCenter.shared.cuts,
            measuredTexts: measured(cutProbe, width: 500, height: 120, facts: cutFacts,
                                    cuts: InterfaceFactCenter.shared.cuts))
        cutProbe.close()
        InterfaceFactCenter.shared.end()
        #expect(FinderChecks.check(cutObs).contains { $0.check == "textCutBesideFreeRoom" })

        InterfaceFactCenter.shared.begin(page: "planted-gray")
        let grayView = AnyView(
            Text("Jordan Vale")
                .font(.system(size: 13))
                .foregroundStyle(TranscriberTheme.textTertiary)
                .interfaceFact("rowTitle", element: "Jordan Vale", text: "Jordan Vale",
                               font: .systemFont(ofSize: 13), textStep: .text13,
                               semantic: "value")
                .padding(20))
        let grayProbe = RenderedViewProbe(grayView, width: 300, height: 80)
        await grayProbe.settle(10)
        let grayFacts = grayProbe.facts
        let grayObs = FinderObservation(
            surface: "planted-gray", page: "planted-gray", width: 300, height: 80, zoom: 100,
            state: "planted", facts: grayFacts, nodes: FinderSupport.nodes(of: grayProbe),
            clickResults: [], focusFacts: [], picture: "",
            measuredTexts: measured(grayProbe, width: 300, height: 80, facts: grayFacts))
        grayProbe.close()
        InterfaceFactCenter.shared.end()
        #expect(grayObs.measuredTexts.contains { $0.text == "Jordan Vale" && $0.inkConfidence > 0.2 })
        #expect(FinderChecks.check(grayObs).contains { $0.check == "grayInk" },
                "gray=\(grayObs.measuredTexts.map { "\($0.text):\($0.ink):\($0.inkConfidence)" })")

        InterfaceFactCenter.shared.begin(page: "planted-markdown")
        let markdownView = AnyView(Text(verbatim: "**Decision**").padding(20))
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

    @Test("ink and size are measured on dark, light, chosen and disabled plates")
    func inkOnPlates() async {
        FinderSupport.setZoom(100)
        @MainActor func sample(_ view: AnyView, width: CGFloat, height: CGFloat) async
            -> [FinderMeasuredText] {
            InterfaceFactCenter.shared.begin(page: "plate")
            let probe = RenderedViewProbe(view, width: width, height: height)
            await probe.settle(10)
            guard let rep = probe.snapshot(),
                  let bitmap = FinderBitmap(rep: rep, viewWidth: width, viewHeight: height)
            else {
                probe.close()
                InterfaceFactCenter.shared.end()
                return []
            }
            let found = FinderTextMeasurement.measure(
                nodes: FinderSupport.nodes(of: probe), facts: [], cuts: [], bitmap: bitmap,
                viewWidth: width, viewHeight: height,
                zoomFactor: TranscriberTheme.zoom.factor, page: "plate")
            probe.close()
            InterfaceFactCenter.shared.end()
            return found
        }
        let dark = await sample(AnyView(
            ZStack {
                TranscriberTheme.backgroundBase
                Text("Dark plate value")
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textPrimary)
            }), width: 320, height: 80)
        let darkText = dark.first { $0.text.contains("Dark plate value") }
        #expect(darkText != nil)
        #expect(darkText?.ink == "primary", "dark ink=\(darkText?.ink ?? "nil") hex=\(darkText?.inkHex ?? "")")
        #expect((darkText?.inkConfidence ?? 0) > 0.3)
        #expect((darkText?.measuredStep?.points ?? 0) >= 12)
        #expect((darkText?.measuredStep?.points ?? 0) <= 14)

        let light = await sample(AnyView(
            ZStack {
                Color.white
                Text("Ink on a light plate")
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(Color.black)
            }), width: 320, height: 80)
        let lightText = light.first { $0.text.contains("Ink on a light plate") }
        #expect(lightText?.ink == "onLightPrimary")
        #expect((lightText?.inkConfidence ?? 0) > 0.3)

        let chosen = await sample(AnyView(
            ZStack {
                TranscriberTheme.surfaceSelected
                Text("Chosen row task")
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textRow)
            }), width: 320, height: 80)
        let chosenText = chosen.first { $0.text.contains("Chosen row task") }
        #expect(chosenText?.inkConfidence ?? 0 > 0.25)
        #expect(chosenText?.ink == "row" || chosenText?.ink == "primary"
            || chosenText?.ink == "offwhite",
            "chosen ink=\(chosenText?.ink ?? "nil") hex=\(chosenText?.inkHex ?? "")")

        let disabled = await sample(AnyView(
            ZStack {
                TranscriberTheme.backgroundBase
                Text("Disabled hint")
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textTertiary)
            }), width: 320, height: 80)
        let disabledText = disabled.first { $0.text.contains("Disabled hint") }
        #expect(disabledText != nil)
        #expect(FinderInkLogic.isGray(ink: disabledText?.ink ?? ""))
        #expect((disabledText?.inkConfidence ?? 0) > 0.2)
        if var gray = disabledText {
            gray.enabled = false
            let obs = FinderObservation(
                surface: "plate", page: "plate", width: 320, height: 80, zoom: 100,
                state: "disabled", facts: [], nodes: [], clickResults: [], focusFacts: [],
                picture: "", measuredTexts: [gray])
            #expect(!FinderChecks.check(obs).contains { $0.check == "grayInk" })
        }
    }

    @Test("full walk writes findings and a reach list", .enabled(if: finderPageWalkEnabled))
    func fullWalk() async throws {
        let runner = FinderRunner()
        let result = try await runner.run()
        try runner.write(result)
        #expect(!result.report.reach.isEmpty)
        #expect(result.report.staleExceptions.isEmpty)
        #expect(result.report.unreachable.isEmpty)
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
                  needed: CGFloat? = nil, step: TranscriberTextStep? = nil,
                  semantic: String = "value", container: String? = nil,
                  clipped: Bool = false, focused: Bool = false,
                  detail: String? = nil) -> InterfaceFactRecord {
            InterfaceFactRecord(
                page: id, role: role, element: element, text: text,
                neededWidth: Double(needed ?? text.map { CGFloat($0.count) * 7 } ?? 0),
                givenWidth: Double(width), x: Double(x), y: Double(y),
                width: Double(width), height: Double(height), textStep: step,
                semantic: semantic, row: "", container: container,
                clipped: clipped, focused: focused, enabled: true, detail: detail)
        }
        func cut(_ fact: InterfaceFactRecord, _ needed: CGFloat) -> InterfaceCutRecord {
            InterfaceCutRecord(x: fact.x, y: fact.y, width: fact.width, height: fact.height,
                               full: fact.text ?? fact.element, lines: 1,
                               shownWidth: fact.width, shownHeight: fact.height,
                               wholeWidth: Double(needed), wholeHeight: fact.height,
                               isCut: true, help: "")
        }
        func run(_ facts: [InterfaceFactRecord], nodes: [FinderNode] = [],
                 clicks: [FinderClickResult] = [],
                 focus: [InterfaceFactRecord] = [],
                 cuts: [InterfaceCutRecord] = [],
                 texts: [FinderMeasuredText] = []) -> Set<String> {
            let obs = FinderObservation(
                surface: id, page: id, width: 1225, height: 800, zoom: 100, state: "base-29f7f2350",
                facts: facts, nodes: nodes, clickResults: clicks, focusFacts: focus, picture: "",
                cuts: cuts, measuredTexts: texts)
            return Set(FinderChecks.check(obs).map(\.check))
        }
        switch id {
        case "K1":
            let day = fact("segmentLabel", "Day", 500, 20, 12, 20, text: "Day", needed: 30,
                           step: .text13, semantic: "chosenTab")
            return run([day], cuts: [cut(day, 30)])
        case "K2":
            let stop = fact("button", "Stop meeting", 300, 10, 200, 34,
                            container: "sidebar.livePill")
            let pill = fact("button", "Meeting pill", 20, 10, 270, 26,
                            container: "sidebar.livePill")
            return run([stop, pill])
        case "K3":
            let panel = fact("menuPanel", "menu panel", 0, 0, 300, 200, detail: "300.00")
            let row = fact("menuRowTitle", "Last 7 days", 20, 20, 70, 20,
                           text: "Last 7 days", needed: 70, step: .text13)
            return run([panel, row])
        case "K4":
            let title = fact("eventTitle", "Quarterly planning with the partner team", 20, 20,
                             60, 20, text: "Quarterly planning with the partner team",
                             needed: 180, step: .text13, semantic: "name")
            let card = fact("eventCard", "Quarterly planning with the partner team", 10, 10,
                            260, 40, text: "Quarterly planning with the partner team",
                            needed: 180, step: .text13, semantic: "name")
            return run([title, card], cuts: [cut(title, 180)])
        case "K5":
            return run([], clicks: [FinderClickResult(element: "Add", label: "Add",
                                                      typingAfterOnePress: false,
                                                      responder: "NSWindow")])
        case "K6":
            let ring = fact("focusRing", "focus ring", 100, 100, 300, 40, focused: true)
            let field = fact("field", "Job title", 240, 108, 140, 24, step: .text16,
                             focused: true)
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
                              text: "New folder", step: .text13, semantic: "buttonLabel")
            let search = fact("searchField", "Search", 20, 20, 70, 28, text: "Search",
                              step: .text16)
            return run([button, search])
        case "K9":
            let bare = FinderNode(label: "", value: "", help: "", role: "AXButton",
                                  identifier: "meetings.week.fold", hint: nil, frame: nil,
                                  isFocused: false)
            return run([], nodes: [bare])
        case "K10":
            let icon = fact("icon", "Saved recording", 20, 20, 14, 14, detail: "labelled")
            return run([icon])
        default:
            return []
        }
    }
}
#endif
