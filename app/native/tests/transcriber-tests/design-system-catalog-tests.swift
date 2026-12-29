// ───────────────────────────────────────────────────────────────
// MODULE: Design System Catalog Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import ImageIO
import Testing
@testable import TranscriberApp

/// The catalog contract: every shared component has one slug page beside its Swift file in its
/// design-system tier folder, with the required sections of the README template, the three
/// generated blocks, an embedded gallery path and a linked source path. Every page has one
/// manifest record, every picture is indexed and on the contact sheet, and no link dangles.
@Suite("Design system catalog")
struct DesignSystemCatalogTests {
    struct Manifest: Decodable {
        let components: [Component]
    }

    struct PagesManifest: Decodable {
        struct Page: Decodable {
            let folder: String
        }
        let pages: [Page]
    }

    struct Component: Decodable {
        let name: String
        let tier: Int
        let swiftType: String?
        let file: String
        let page: String?
        let gallery: String?
        let readme: String?
        let html: String?
    }

    /// The actual design-system tier of a component, read from the folder that holds its Swift
    /// source, never from the numeric manifest tier.
    enum Tier: String, CaseIterable {
        case atom = "atoms"
        case molecule = "molecules"
        case organism = "organisms"
    }

    struct PageRecord: Equatable {
        let text: String
        let exists: Bool
    }

    struct Snapshot {
        let components: [Component]
        let pages: [String: PageRecord]
        let shots: Set<String>
        let imagesDecodable: [String: Bool]
        let indexText: String
        let contactSheet: String
    }

    /// The template's required sections for a part page. Variants, Sizes, Behaviour and Notes
    /// for engineers are optional and appear only when the part has something to say there.
    static let requiredSections = ["When to use it", "Anatomy", "States", "Keyboard and VoiceOver",
                                   "Properties", "Tokens", "Where it is used"]
    static let optionalSections = ["Variants", "Sizes", "Behaviour", "Notes for engineers"]
    static let blockKinds = ["properties", "tokens", "where-used"]

    static func sectionHeadings(in text: String) -> Set<String> {
        var result = Set<String>()
        for line in text.components(separatedBy: "\n") where line.hasPrefix("## ") {
            result.insert(String(line.dropFirst(3)).trimmingCharacters(in: .whitespaces))
        }
        return result
    }

    static var repo: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
    }

    static func manifest() throws -> Manifest {
        try JSONDecoder().decode(Manifest.self, from: Data(contentsOf: repo.appendingPathComponent("design-system/components.json")))
    }

    /// The actual tier of a source path inside the design system, or nil when it lives elsewhere.
    static func actualTier(ofFile file: String) -> Tier? {
        for tier in Tier.allCases where file.hasPrefix("design-system/\(tier.rawValue)/") { return tier }
        return nil
    }

    /// Declared `Transcriber` types per tier, read from the design-system sources.
    static func declaredTypesByTier(_ sources: [String: String]) -> [Tier: Set<String>] {
        var result: [Tier: Set<String>] = [:]
        let pattern = #"^\s*(?:public |internal |fileprivate |private )?(?:final |indirect )?(?:struct|enum|class|actor)\s+(Transcriber\w+)"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.anchorsMatchLines]) else { return result }
        for (path, text) in sources {
            guard let tier = actualTier(ofFile: path) else { continue }
            for match in regex.matches(in: text, range: NSRange(text.startIndex..., in: text)) {
                if let range = Range(match.range(at: 1), in: text) {
                    result[tier, default: []].insert(String(text[range]))
                }
            }
        }
        return result
    }

    static func tierSources() throws -> [String: String] {
        var result: [String: String] = [:]
        let root = repo.appendingPathComponent("native/sources/native-app")
        for tier in Tier.allCases {
            let folder = root.appendingPathComponent("design-system/\(tier.rawValue)")
            for name in (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? [] where name.hasSuffix(".swift") {
                result["design-system/\(tier.rawValue)/\(name)"] = (try? String(contentsOf: folder.appendingPathComponent(name), encoding: .utf8)) ?? ""
            }
        }
        return result
    }

    /// Types from other tiers that one source mentions in code, read with comment-only lines
    /// removed so a doc comment never counts as a dependency.
    static func dependencies(of source: String, ownTier: Tier, typesByTier: [Tier: Set<String>]) -> [Tier: Set<String>] {
        let code = source.components(separatedBy: "\n").filter { !$0.trimmingCharacters(in: .whitespaces).hasPrefix("//") }.joined(separator: "\n")
        var result: [Tier: Set<String>] = [:]
        for (tier, types) in typesByTier where tier != ownTier {
            for type in types where code.range(of: "\\b\(type)\\b", options: .regularExpression) != nil {
                result[tier, default: []].insert(type)
            }
        }
        return result
    }

    /// The whole catalog contract over a snapshot, so fixtures can prove each rejection without
    /// touching the working tree.
    static func audit(_ snapshot: Snapshot) -> [String] {
        var findings: [String] = []
        var seenNames = Set<String>()
        var seenTypes = Set<String>()
        var seenGalleries = Set<String>()
        var seenPages = Set<String>()
        var expectedPages = Set<String>()
        for component in snapshot.components {
            if !seenNames.insert(component.name).inserted { findings.append("duplicate name \(component.name)") }
            if let type = component.swiftType, !seenTypes.insert(type).inserted { findings.append("duplicate Swift type \(type)") }
            if let gallery = component.gallery, !seenGalleries.insert(gallery).inserted {
                findings.append("duplicate placeholder gallery \(gallery)")
            }
            guard let page = component.page else { findings.append("missing page for \(component.name)"); continue }
            let parts = page.split(separator: "/")
            guard parts.count == 3, parts[0] == "design-system",
                  let tier = Tier(rawValue: String(parts[1])),
                  parts[2].hasSuffix(".md"), parts[2] != "README.md" else {
                findings.append("missing or malformed page \(page)")
                continue
            }
            if actualTier(ofFile: component.file) != tier {
                findings.append("\(component.name): page \(page) stands in the wrong tier folder for \(component.file)")
                continue
            }
            let slug = String(parts[2].dropLast(3))
            if !seenPages.insert(slug).inserted { findings.append("duplicate page \(page)") }
            expectedPages.insert(slug)
            guard let record = snapshot.pages[slug], record.exists else {
                findings.append("missing page file \(slug).md")
                continue
            }
            if !record.text.contains("| Fact | Value |") {
                findings.append("\(slug): page lacks the Fact table")
            }
            let sections = sectionHeadings(in: record.text)
            for section in requiredSections where !sections.contains(section) {
                findings.append("\(slug): page lacks section \(section)")
            }
            for kind in blockKinds {
                let start = "<!-- component-pages:\(kind):start -->"
                let end = "<!-- component-pages:\(kind):end -->"
                guard let startRange = record.text.range(of: start),
                      let endRange = record.text.range(of: end, range: startRange.upperBound..<record.text.endIndex) else {
                    findings.append("\(slug): page lacks a \(kind) block")
                    continue
                }
                let body = record.text[startRange.upperBound..<endRange.lowerBound]
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                if body.isEmpty { findings.append("\(slug): page has an empty \(kind) block") }
            }
            guard let gallery = component.gallery else { findings.append("missing gallery for \(component.name)"); continue }
            let sourceName = (component.file as NSString).lastPathComponent
            // The page and its picture stand together in the design system folder, the code beside the app.
            let pngRel = "\(gallery).png"
            if !record.text.contains("](\(pngRel))") {
                findings.append("\(slug): page does not embed \(pngRel)")
            }
            if !record.text.contains("/\(sourceName))") {
                findings.append("\(slug): page does not link \(sourceName)")
            }
            if snapshot.imagesDecodable[gallery] != true { findings.append("\(slug): gallery \(gallery) does not decode") }
            if !snapshot.shots.contains(gallery) { findings.append("\(slug): missing gallery picture \(gallery).png") }
            if !snapshot.indexText.contains("/\(gallery).png)") {
                findings.append("\(slug): gallery \(gallery) is not linked in the index")
            }
            if !snapshot.contactSheet.contains("src=\"dark/\(gallery).png\"") {
                findings.append("\(slug): gallery \(gallery) is not on the contact sheet")
            }
        }
        for slug in snapshot.pages.keys where !expectedPages.contains(slug) {
            findings.append("orphan page \(slug).md")
        }
        for shot in snapshot.shots.sorted() {
            if !snapshot.indexText.contains("/\(shot).png)") { findings.append("orphan picture \(shot).png is not in the index") }
            if !snapshot.contactSheet.contains("src=\"dark/\(shot).png\"") { findings.append("orphan picture \(shot).png is not on the contact sheet") }
        }
        return findings
    }

    static func liveSnapshot() throws -> Snapshot {
        let manifest = try manifest()
        let sourcesRoot = repo.appendingPathComponent("native/sources/native-app")
        var pages: [String: PageRecord] = [:]
        for tier in Tier.allCases {
            let folder = sourcesRoot.appendingPathComponent("design-system/\(tier.rawValue)")
            for name in (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? [] where name.hasSuffix(".md") && name != "README.md" {
                let slug = String(name.dropLast(3))
                let text = try? String(contentsOf: folder.appendingPathComponent(name), encoding: .utf8)
                pages[slug] = PageRecord(text: text ?? "", exists: text != nil)
            }
        }
        let shotsRoot = repo.appendingPathComponent("assets/screenshots/components/dark")
        let shotNames = try FileManager.default.contentsOfDirectory(atPath: shotsRoot.path)
        let shots = Set(shotNames.filter { $0.hasSuffix(".png") }.map { String($0.dropLast(4)) })
        var imagesDecodable: [String: Bool] = [:]
        for shot in shots {
            let url = shotsRoot.appendingPathComponent("\(shot).png")
            if let source = CGImageSourceCreateWithURL(url as CFURL, nil),
               let image = CGImageSourceCreateImageAtIndex(source, 0, nil) {
                imagesDecodable[shot] = image.width > 0 && image.height > 0
            }
        }
        let compRoot = repo.appendingPathComponent("assets/screenshots/components")
        let indexText = try String(contentsOf: compRoot.appendingPathComponent("index.md"), encoding: .utf8)
        let sheet = try String(contentsOf: compRoot.appendingPathComponent("contact-sheet.html"), encoding: .utf8)
        return Snapshot(components: manifest.components, pages: pages, shots: shots,
                        imagesDecodable: imagesDecodable, indexText: indexText, contactSheet: sheet)
    }

    @Test("every component has a page beside its Swift file with the required sections, generated blocks, a resolving gallery embed and source link")
    func catalogIsComplete() throws {
        let findings = Self.audit(try Self.liveSnapshot())
        #expect(findings.isEmpty, "\(findings.joined(separator: "; "))")
    }

    @Test("actual tier follows the atom, molecule or organism folder, not the numeric manifest tier")
    func actualTierFollowsFolder() throws {
        let manifest = try Self.manifest()
        let byName = Dictionary(uniqueKeysWithValues: manifest.components.map { ($0.name, $0) })
        #expect(Self.actualTier(ofFile: try #require(byName["Button"]).file) == .atom)
        #expect(Self.actualTier(ofFile: try #require(byName["Search highlight"]).file) == .molecule)
        #expect(Self.actualTier(ofFile: try #require(byName["Action panel"]).file) == .organism)
        let sparkline = try #require(byName["Sparkline"])
        #expect(sparkline.tier == 2)
        #expect(Self.actualTier(ofFile: sparkline.file) == .molecule)
        for component in manifest.components {
            #expect(Self.actualTier(ofFile: component.file) != nil, "\(component.name) source \(component.file) is outside the design-system tier folders")
        }
        let sources = try Self.tierSources()
        let types = Self.declaredTypesByTier(sources)
        #expect(!types[.atom, default: []].isEmpty)
        #expect(!types[.molecule, default: []].isEmpty)
        #expect(!types[.organism, default: []].isEmpty)
        let search = try String(contentsOf: Self.repo.appendingPathComponent("native/sources/native-app/design-system/molecules/search-highlight.swift"), encoding: .utf8)
        #expect(Self.dependencies(of: search, ownTier: .molecule, typesByTier: types)[.organism, default: []].isEmpty)
        // Fixture: a molecule that names a molecule type reports no organism dependency, and an
        // atom that names a molecule type is classified as depending on that molecule.
        let fixture: [String: String] = [
            "design-system/atoms/fixture-atom.swift": "struct TranscriberFixtureAtom: View { var body: some View { TranscriberFixtureMolecule() } }",
            "design-system/molecules/fixture-molecule.swift": "struct TranscriberFixtureMolecule: View { var body: some View { Text(\"x\") } }",
        ]
        let fixtureTypes = Self.declaredTypesByTier(fixture)
        #expect(Self.dependencies(of: fixture["design-system/atoms/fixture-atom.swift"]!, ownTier: .atom, typesByTier: fixtureTypes)[.molecule] == ["TranscriberFixtureMolecule"])
    }

    @Test("no design-system source depends on a higher tier")
    func dependenciesStayDownward() throws {
        let sources = try Self.tierSources()
        let types = Self.declaredTypesByTier(sources)
        #expect(!types[.atom, default: []].isEmpty)
        #expect(!types[.molecule, default: []].isEmpty)
        #expect(!types[.organism, default: []].isEmpty)
        for (path, source) in sources.sorted(by: { $0.key < $1.key }) {
            guard let tier = Self.actualTier(ofFile: path) else { continue }
            let dependencies = Self.dependencies(of: source, ownTier: tier, typesByTier: types)
            switch tier {
            case .atom:
                #expect(dependencies[.molecule, default: []].isEmpty,
                        "\(path) atom uses molecule types \(dependencies[.molecule, default: []].sorted())")
                #expect(dependencies[.organism, default: []].isEmpty,
                        "\(path) atom uses organism types \(dependencies[.organism, default: []].sorted())")
            case .molecule:
                #expect(dependencies[.organism, default: []].isEmpty,
                        "\(path) molecule uses organism types \(dependencies[.organism, default: []].sorted())")
            case .organism:
                break
            }
        }
    }

    @Test("the catalog rejects missing, malformed, orphan and duplicate pages and pictures")
    func rejectionFixtures() throws {
        func component(page: String = "design-system/atoms/fixture.md",
                       file: String = "design-system/atoms/fixture.swift") -> Component {
            Component(name: "Fixture", tier: 1, swiftType: "TranscriberFixture",
                      file: file, page: page, gallery: "fixture",
                      readme: "README.md#fixture", html: "design-system.html#fixture")
        }
        let pngRel = "fixture.png"
        func pageText() -> String {
            let blocks = Self.blockKinds.map {
                "<!-- component-pages:\($0):start -->\nSample \($0).\n<!-- component-pages:\($0):end -->"
            }.joined(separator: "\n")
            let sections = Self.requiredSections.map { "## \($0)\n\nSample \($0)." }.joined(separator: "\n\n")
            return "# Fixture\n\nA fixture part.\n\n| Fact | Value |\n|---|---|\n| Swift type | `TranscriberFixture` |\n\n"
                + "![Fixture gallery](\(pngRel))\n[Swift](../../../../native/sources/native-app/design-system/atoms/fixture.swift)\n\n" + sections + "\n\n" + blocks + "\n"
        }
        func record(_ text: String? = nil) -> PageRecord {
            PageRecord(text: text ?? pageText(), exists: true)
        }
        func snapshot(pages: [String: PageRecord]? = nil, components: [Component]? = nil,
                      shots: Set<String>? = nil, index: String? = nil, sheet: String? = nil,
                      decodable: [String: Bool]? = nil) -> Snapshot {
            Snapshot(components: components ?? [component()],
                     pages: pages ?? ["fixture": record()],
                     shots: shots ?? ["fixture"],
                     imagesDecodable: decodable ?? ["fixture": true],
                     indexText: index ?? "](./dark/fixture.png)",
                     contactSheet: sheet ?? "src=\"dark/fixture.png\"")
        }
        // A page without the optional sections passes, since the template asks for them only when they say something.
        for optional in Self.optionalSections {
            #expect(!pageText().contains("## \(optional)"), "the base fixture should omit optional section \(optional)")
        }
        #expect(Self.audit(snapshot()).isEmpty)
        // A missing page file.
        #expect(Self.audit(snapshot(pages: [:])).contains { $0.contains("missing page file fixture.md") })
        // A malformed page path and a page in the wrong tier folder.
        #expect(Self.audit(snapshot(components: [component(page: "components/fixture/README.md")]))
            .contains { $0.contains("malformed page") })
        #expect(Self.audit(snapshot(components: [component(page: "design-system/molecules/fixture.md")]))
            .contains { $0.contains("wrong tier folder") })
        // An orphan page.
        #expect(Self.audit(snapshot(pages: ["fixture": record(), "orphan": record()]))
            .contains { $0.contains("orphan page orphan.md") })
        // A missing required section, a missing Fact table, a missing block and an empty block.
        let missingSection = record(pageText().replacingOccurrences(of: "## States", with: "## Looks"))
        #expect(Self.audit(snapshot(pages: ["fixture": missingSection]))
            .contains { $0.contains("page lacks section States") })
        let missingFacts = record(pageText().replacingOccurrences(of: "| Fact | Value |", with: "| Note | Value |"))
        #expect(Self.audit(snapshot(pages: ["fixture": missingFacts]))
            .contains { $0.contains("page lacks the Fact table") })
        let missingBlock = record(pageText().replacingOccurrences(
            of: "<!-- component-pages:tokens:start -->\nSample tokens.\n<!-- component-pages:tokens:end -->",
            with: ""))
        #expect(Self.audit(snapshot(pages: ["fixture": missingBlock]))
            .contains { $0.contains("lacks a tokens block") })
        let emptyBlock = record(pageText().replacingOccurrences(of: "Sample tokens.\n", with: ""))
        #expect(Self.audit(snapshot(pages: ["fixture": emptyBlock]))
            .contains { $0.contains("empty tokens block") })
        // A missing gallery embed and a missing source link.
        let missingEmbed = record(pageText().replacingOccurrences(of: "](\(pngRel))", with: ""))
        #expect(Self.audit(snapshot(pages: ["fixture": missingEmbed]))
            .contains { $0.contains("does not embed") })
        let missingLink = record(pageText().replacingOccurrences(of: "](../../../../native/sources/native-app/design-system/atoms/fixture.swift)", with: ""))
        #expect(Self.audit(snapshot(pages: ["fixture": missingLink]))
            .contains { $0.contains("does not link fixture.swift") })
        // Duplicate placeholder gallery.
        let duplicate = Component(name: "Other", tier: 1, swiftType: "TranscriberOther",
                                  file: "design-system/atoms/fixture.swift",
                                  page: "design-system/atoms/other.md", gallery: "fixture",
                                  readme: "README.md#other", html: "design-system.html#other")
        #expect(Self.audit(snapshot(pages: ["fixture": record(), "other": record()],
                                    components: [component(), duplicate]))
            .contains { $0.contains("duplicate placeholder gallery fixture") })
        // Missing picture in the index and an orphan picture on disk.
        #expect(Self.audit(snapshot(index: "")).contains { $0.contains("is not linked in the index") })
        #expect(Self.audit(snapshot(shots: ["fixture", "unlisted"])).contains { $0.contains("orphan picture unlisted.png") })
        // A gallery that fails to decode.
        #expect(Self.audit(snapshot(decodable: ["fixture": false])).contains { $0.contains("does not decode") })
    }

    @Test("the forced interaction state is read only by design-system chrome and the debug screen")
    func forcedStateIsolation() throws {
        let sources = Self.repo.appendingPathComponent("native/sources/native-app")
        let paths = try FileManager.default.subpathsOfDirectory(atPath: sources.path).filter { $0.hasSuffix(".swift") }
        var readers: [String] = []
        for path in paths {
            let text = try String(contentsOf: sources.appendingPathComponent(path), encoding: .utf8)
            if text.contains("TranscriberForcedInteractionState") || text.contains("transcriberForcedInteractionState") {
                readers.append(path)
            }
        }
        let allowed = readers.filter { !$0.hasPrefix("design-system/") && $0 != "components-screen.swift" }
        #expect(allowed.isEmpty, "forced state read outside the design system and debug screen: \(allowed)")
        #expect(readers.contains("design-system/tokens/forced-state.swift"))
        #expect(readers.contains("display") == false)
        #expect(readers.contains("design-system/atoms/button-style.swift"))
    }

    @Test("the app pages and guides stand in their folders under a short front page")
    func libraryFoldersAndGuides() throws {
        let design = Self.repo.appendingPathComponent("design-system")
        let pagesData = try Data(contentsOf: design.appendingPathComponent("pages/pages.json"))
        let pageFolders = try JSONDecoder().decode(PagesManifest.self, from: pagesData).pages.map(\.folder)
        let expected = ["meetings", "meeting", "calendar", "people", "folders", "dictionary",
                        "templates", "dictations", "insights", "chat", "search", "terminal",
                        "models", "settings", "shortcuts", "about", "onboarding", "recording", "sidebar"]
        #expect(Set(pageFolders) == Set(expected), "pages.json names \(pageFolders.sorted()), expected \(expected.sorted())")
        #expect(pageFolders.count == expected.count, "pages.json names \(pageFolders.count) page folders, expected \(expected.count)")
        for folder in expected {
            let readme = design.appendingPathComponent("pages/\(folder)/README.md")
            #expect(FileManager.default.fileExists(atPath: readme.path), "pages/\(folder)/README.md is missing")
        }
        for guide in ["visual-language.md", "tokens.md", "sizes-and-zoom.md", "icons.md",
                      "controls.md", "brand.md", "constraints.md"] {
            let path = design.appendingPathComponent("guides/\(guide)")
            #expect(FileManager.default.fileExists(atPath: path.path), "guides/\(guide) is missing")
        }
        var front = try String(contentsOf: design.appendingPathComponent("README.md"), encoding: .utf8)
        let start = "<!-- component-pages:manifest-list:start -->"
        let end = "<!-- component-pages:manifest-list:end -->"
        if let startRange = front.range(of: start),
           let endRange = front.range(of: end, range: startRange.upperBound..<front.endIndex) {
            front.removeSubrange(startRange.lowerBound..<endRange.upperBound)
        }
        let words = front.split(whereSeparator: { $0.isWhitespace }).count
        #expect(words < 900, "the design system front page has \(words) words without its generated list, the most is 899")
    }

    @Test("the component index and contact sheet cover every component picture")
    func contactSheetCoversPictures() throws {
        let compDir = Self.repo.appendingPathComponent("assets/screenshots/components")
        let shots = Set(try FileManager.default.contentsOfDirectory(atPath: compDir.appendingPathComponent("dark").path)
            .filter { $0.hasSuffix(".png") }.map { String($0.dropLast(4)) })
        let sheet = try String(contentsOf: compDir.appendingPathComponent("contact-sheet.html"), encoding: .utf8)
        let sheetImages = Set(Self.matches(#"src="dark/([^"]+)\.png""#, in: sheet))
        #expect(sheetImages == shots)
        let index = try String(contentsOf: compDir.appendingPathComponent("index.md"), encoding: .utf8)
        #expect(index.contains("## Tier 1"))
        #expect(index.contains("## Tier 2"))
    }

    static func matches(_ pattern: String, in text: String) -> [String] {
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        return regex.matches(in: text, range: NSRange(text.startIndex..., in: text)).compactMap {
            Range($0.range(at: 1), in: text).map { String(text[$0]) }
        }
    }
}
