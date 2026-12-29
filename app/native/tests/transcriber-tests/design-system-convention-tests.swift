// ───────────────────────────────────────────────────────────────
// MODULE: Design System Convention Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
@testable import TranscriberApp

/// The design-system convention suite. Look-alike recipes, private style declarations and
/// unstyled string buttons are hard failures. The tier rule and the double-scaling rule are
/// read by scripts/checks/check_design_source.py in seconds, at every join and on GitHub.
@Suite("Design system conventions")
struct DesignSystemConventionTests {
    /// The same exempt prefixes the UI polish suite uses, plus the design-system files themselves.
    static let exemptPrefixes: [String] = [
        "notch-", "accessibility-permission-guide", "computer-use-question.swift",
        "control-styles.swift", "theme.swift",
        "accent-palette.swift", "floating-",
        "dictation-indicator", "recording-indicator", "insights-share-view.swift",
    ]

    /// Main-window files whose name starts with an exempt prefix. They draw in a page, so they
    /// stay in the scan.
    static let scannedDespitePrefix: Set<String> = [
        "recording-indicator-picker.swift", "recording-indicator-style-picker.swift",
        "floating-glass-button-style.swift",
    ]

    static var repo: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
    }

    static var sources: URL { repo.appendingPathComponent("native/sources/native-app") }

    /// The design-system tier folders share the main-window scan, so a component moved into the
    /// design system stays in the recipe checks.
    static let designSystemTierPrefixes: [String] = [
        "design-system/atoms/", "design-system/molecules/", "design-system/organisms/",
    ]

    private static func isMainWindowSource(_ path: String) -> Bool {
        guard path.hasSuffix(".swift") else { return false }
        if path.hasPrefix("design-system/"),
           !designSystemTierPrefixes.contains(where: { path.hasPrefix($0) }) {
            return false
        }
        let name = (path as NSString).lastPathComponent
        return scannedDespitePrefix.contains(name) || !exemptPrefixes.contains { name.hasPrefix($0) }
    }

    static func mainWindowSources() throws -> [String: String] {
        try allSources().filter { isMainWindowSource($0.key) }
    }

    // MARK: - Look-alike recipes

    static func windowLines(around lineIndex: Int, in lines: [String], before: Int, after: Int) -> [String] {
        let lower = max(0, lineIndex - before)
        let upper = min(lines.count, lineIndex + after + 1)
        return Array(lines[lower..<upper])
    }

    static func badgeRecipeSites(in sources: [String: String]) -> [(file: String, line: Int)] {
        var sites: [(String, Int)] = []
        for (file, text) in sources.sorted(by: { $0.key < $1.key }) {
            let lines = text.components(separatedBy: "\n")
            for (index, line) in lines.enumerated() where line.contains("surfacePrimary") {
                let window = windowLines(around: index, in: lines, before: 8, after: 8).joined(separator: "\n")
                let wider = windowLines(around: index, in: lines, before: 12, after: 24).joined(separator: "\n")
                guard window.contains("cornerRadius: TranscriberTheme.cornerSmall"),
                      window.contains("font(size: 11") else { continue }
                if wider.contains("Button(action") || wider.contains("buttonStyle") || wider.contains("onHover") { continue }
                sites.append((file, index + 1))
            }
        }
        return sites
    }

    static func cardRecipeSites(in sources: [String: String]) -> [(file: String, line: Int)] {
        var sites: [(String, Int)] = []
        let largeRadius = try? NSRegularExpression(pattern: #"cornerRadius:\s*rem\((1[4-9]|[2-9][0-9])\)"#)
        for (file, text) in sources.sorted(by: { $0.key < $1.key }) {
            if file == "custom-panel.swift" { continue }
            let lines = text.components(separatedBy: "\n")
            for (index, line) in lines.enumerated() where line.contains("backgroundRaised") {
                let window = windowLines(around: index, in: lines, before: 6, after: 10).joined(separator: "\n")
                guard window.contains("strokeBorder") || window.contains(".stroke(") else { continue }
                let hasLarge = window.contains("cornerLarge")
                    || (largeRadius?.firstMatch(in: window, range: NSRange(window.startIndex..., in: window)) != nil)
                guard hasLarge, !window.contains("floats") else { continue }
                sites.append((file, index + 1))
            }
        }
        return sites
    }

    static func privateStyleSites(in sources: [String: String]) -> [(file: String, line: Int)] {
        var sites: [(String, Int)] = []
        guard let regex = try? NSRegularExpression(pattern: #"struct\s+\w+\s*:\s*(Primitive)?(ButtonStyle|ToggleStyle)"#) else { return [] }
        for (file, text) in sources.sorted(by: { $0.key < $1.key }) {
            for (index, line) in text.components(separatedBy: "\n").enumerated() {
                if regex.firstMatch(in: line, range: NSRange(line.startIndex..., in: line)) != nil {
                    sites.append((file, index + 1))
                }
            }
        }
        return sites
    }

    // MARK: - Unstyled buttons

    /// The lines where a button drawn from a bare string names no style, so it takes the system's
    /// look and the system's size at every zoom. The button's expression is its line, the lines
    /// indented under it and the braces that close its closures.
    static func unstyledStringButtons(in source: String) -> [Int] {
        let lines = source.components(separatedBy: "\n")
        func indent(_ line: String) -> Int { line.prefix { $0 == " " }.count }
        return lines.indices.filter { index in
            // Only the system's own button: a helper named after one, as `formButton`, sets its style.
            guard lines[index].range(of: #"\bButton\(""#, options: .regularExpression) != nil else { return false }
            let own = indent(lines[index])
            var expression = lines[index]
            for line in lines[(index + 1)...] {
                let closes = line.trimmingCharacters(in: .whitespaces).hasPrefix("}")
                guard indent(line) > own || (closes && indent(line) == own) else { break }
                expression += "\n" + line
            }
            return !expression.contains(".buttonStyle(")
        }.map { $0 + 1 }
    }

    // MARK: - Tests

    @Test("no private button or toggle style lives outside the design system")
    func noPrivateStyles() throws {
        let sources = try Self.mainWindowSources()
        let all = try Self.allSources().filter { !$0.key.hasPrefix("design-system/") }
        let sites = Self.privateStyleSites(in: all)
        #expect(sites.isEmpty, "\(sites.map { "\($0.file):\($0.line)" }.joined(separator: ", "))")
        #expect(!sources.isEmpty)
    }

    @Test("a planted card recipe fails the convention")
    func cardRecipeCaught() throws {
        let planted = ["planted.swift": """
        struct Planted: View {
            var body: some View {
                Text("Card")
                    .padding(16)
                    .background(TranscriberTheme.backgroundRaised, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerLarge))
                    .overlay { RoundedRectangle(cornerRadius: TranscriberTheme.cornerLarge).strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1) }
            }
        }
        """]
        #expect(!Self.cardRecipeSites(in: planted).isEmpty)
        let pageSources = try Self.mainWindowSources().filter { !$0.key.hasPrefix("design-system/") }
        let live = Self.cardRecipeSites(in: pageSources)
        #expect(live.isEmpty, "\(live.map { "\($0.file):\($0.line)" }.joined(separator: ", "))")
    }

    @Test("a planted badge recipe fails the convention")
    func badgeRecipeCaught() throws {
        let planted = ["planted.swift": """
        struct PlantedBadge: View {
            var body: some View {
                HStack(spacing: 3) {
                    Text("Active").font(TranscriberTheme.font(size: 11, weight: .medium))
                }
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(TranscriberTheme.surfacePrimary, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
            }
        }
        """]
        #expect(!Self.badgeRecipeSites(in: planted).isEmpty)
        let pageSources = try Self.mainWindowSources().filter { !$0.key.hasPrefix("design-system/") }
        let live = Self.badgeRecipeSites(in: pageSources)
        #expect(live.isEmpty, "\(live.map { "\($0.file):\($0.line)" }.joined(separator: ", "))")
    }

    @Test("App formatting draws no button in the system's own look")
    func appFormattingButtonsAreStyled() throws {
        let source = try #require(try Self.allSources()["dictation-formatting-settings-view.swift"])
        let unstyled = Self.unstyledStringButtons(in: source)
        #expect(unstyled.isEmpty, "unstyled buttons on lines \(unstyled)")
        let planted = """
        HStack {
            Button("Add app…") { add() }
                .fixedSize()
            Button("Skip") { skip() }
                .buttonStyle(.transcriber(.quiet))
            formButton("Remove") { remove() }
        }
        """
        #expect(Self.unstyledStringButtons(in: planted) == [2])
    }

    private static let allSourcesCache: Result<[String: String], Error> = Result {
        let paths = try FileManager.default.subpathsOfDirectory(atPath: sources.path).filter { $0.hasSuffix(".swift") }.sorted()
        var result: [String: String] = [:]
        for path in paths { result[path] = try String(contentsOf: sources.appendingPathComponent(path), encoding: .utf8) }
        return result
    }

    static func allSources() throws -> [String: String] {
        try allSourcesCache.get()
    }
}
