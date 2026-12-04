import Foundation
import VisualPicker

/// Generates the keyword files in `Sources/VisualPicker/Keywords` from Unicode CLDR annotations (emoji) and the word lists
/// in `SymbolKeywords` (SF Symbols).
///
/// Usage, from the repository root:
///
///     swift run --package-path Tools/KeywordGenerator KeywordGenerator <path to CLDR common folder>
///
/// The CLDR folder is the `common` folder of `cldr-common-<version>.zip` from https://cldr.unicode.org.
@main
struct KeywordGenerator {
   static func main() throws {
      let arguments = CommandLine.arguments.dropFirst()
      guard let cldrPath = arguments.first else {
         print("Usage: KeywordGenerator <CLDR common folder> [repository root]")
         exit(1)
      }

      let repositoryRoot = URL(filePath: arguments.dropFirst().first ?? FileManager.default.currentDirectoryPath)
      let generator = Generator(
         cldrFolder: URL(filePath: cldrPath),
         symbolKeywordsFolder: repositoryRoot.appending(path: "Tools/KeywordGenerator/SymbolKeywords"),
         outputFolder: repositoryRoot.appending(path: "Sources/VisualPicker/Keywords")
      )
      try generator.run()
   }
}

/// A language the package ships keywords for.
struct Language {
   /// The ID of the CLDR locale and of the generated file, such as `de` or `en_GB`.
   let id: String
   /// The language this one inherits from, or `nil` for a base language. A regional file stores only differences.
   let parent: String?
}

/// Apple's 55 iOS system languages, expressed as CLDR locales.
let languages: [Language] =
   [
      "ar", "bg", "bn", "ca", "cs", "da", "de", "el", "en", "es", "fi", "fr", "gu", "he", "hi", "hr", "hu", "id", "it", "ja",
      "kk", "kn", "ko", "lt", "ml", "mr", "ms", "nl", "no", "or", "pa", "pl", "pt", "ro", "ru", "sk", "sl", "sv", "ta",
      "te", "th", "tr", "uk", "ur", "vi", "zh", "zh_Hant",
   ].map { Language(id: $0, parent: nil) }
   + [
      Language(id: "en_AU", parent: "en"),
      Language(id: "en_GB", parent: "en"),
      Language(id: "en_IN", parent: "en"),
      Language(id: "es_419", parent: "es"),
      Language(id: "es_US", parent: "es_419"),
      Language(id: "fr_CA", parent: "fr"),
      Language(id: "pt_PT", parent: "pt"),
      Language(id: "zh_Hant_HK", parent: "zh_Hant"),
   ]

struct Generator {
   let cldrFolder: URL
   let symbolKeywordsFolder: URL
   let outputFolder: URL

   func run() throws {
      let symbolNames = VisualSet.SFSymbol.allCases.map(\.rawValue)
      let knownNames = Set(symbolNames)
      let emoji = VisualSet.Emoji.allCases.map(\.rawValue)

      let internationalEnglish = try self.annotations(for: "en_001")
      let concepts = try Self.readConcepts(
         at: self.symbolKeywordsFolder.appending(path: "Concepts.txt"),
         knownNames: knownNames
      )
      let translations = try Self.readTranslations(in: self.symbolKeywordsFolder, knownNames: knownNames)

      var resolvedAnnotations: [String: Annotations] = [:]
      var resolvedEmoji: [String: [String: [String]]] = [:]
      var resolvedSymbols: [String: [String: [String]]] = [:]
      var resolvedLabels: [String: [String: [String]]] = [:]
      var report: [(id: String, plain: Int, bundled: Int, symbols: Int, emoji: Int)] = []
      var problems: [String] = []
      var output: [String: Data] = [:]

      for language in languages {
         // VisualSet.Emoji: CLDR, resolved through the parent languages.
         var annotations = try self.annotations(for: language.id)
         if language.parent == "en" {
            annotations = internationalEnglish.overridden(by: annotations)
         }
         if let parent = language.parent, let parentAnnotations = resolvedAnnotations[parent] {
            annotations = parentAnnotations.overridden(by: annotations)
         }
         resolvedAnnotations[language.id] = annotations
         var emojiEntries: [String: [String]] = [:]
         for character in emoji {
            if let keywords = annotations.keywords(for: character) {
               emojiEntries[character] = keywords
            }
         }
         resolvedEmoji[language.id] = emojiEntries

         var symbolEntries: [String: [String]] = [:]
         let symbolFile = self.symbolKeywordsFolder.appending(path: "\(language.id).txt")
         let parentID = language.parent ?? ""
         let ownExtra = try Self.readSymbolKeywords(at: symbolFile, problems: &problems, knownNames: knownNames)
         let labelsByName = (resolvedLabels[parentID] ?? [:])
            .merging(translations[language.id] ?? [:]) { _, localized in localized }
            .merging(ownExtra) { inherited, specific in
               language.parent == nil ? inherited + specific : specific
            }
         resolvedLabels[language.id] = labelsByName

         for name in symbolNames {
            let keys = concepts[name, default: []]
            let listed = labelsByName[name, default: []]
            let conceptTerms = keys.map { $0 == "-" ? [] : annotations.terms(for: $0) }
            let resolved = Self.symbolTerms(listed: listed, conceptTerms: conceptTerms)
            guard resolved.hasDirectMatch else {
               problems.append("\(language.id): \(name) has no direct localized keyword")
               continue
            }
            for removal in resolved.unmatchedRemovals {
               problems.append("\(language.id): \(name) removes -\(removal), which matches no CLDR term")
            }
            symbolEntries[name] = resolved.terms
         }
         resolvedSymbols[language.id] = symbolEntries

         // Write only what differs from the parent.
         let parentSymbols = language.parent.flatMap { resolvedSymbols[$0] } ?? [:]
         let parentEmoji = language.parent.flatMap { resolvedEmoji[$0] } ?? [:]
         var lines: [String] = []
         for name in symbolNames {
            if let keywords = symbolEntries[name], keywords != parentSymbols[name] {
               lines.append((["S", name] + keywords).joined(separator: "\t"))
            }
         }
         for character in emoji {
            if let keywords = emojiEntries[character], keywords != parentEmoji[character] {
               lines.append((["E", character] + keywords).joined(separator: "\t"))
            }
         }

         let plain = Data((lines.joined(separator: "\n") + "\n").utf8)
         let compressed = try (plain as NSData).compressed(using: .lzfse) as Data
         let bundled = compressed.base64EncodedData()
         output[language.id] = bundled

         let symbolLines = lines.filter { $0.hasPrefix("S\t") }.count
         report.append((language.id, plain.count, bundled.count, symbolLines, lines.count - symbolLines))
      }

      if !problems.isEmpty {
         print("\nProblems:")
         problems.forEach { print("- \($0)") }
         exit(2)
      }

      try FileManager.default.createDirectory(at: self.outputFolder, withIntermediateDirectories: true)
      for (id, bundled) in output {
         try bundled.write(to: self.outputFolder.appending(path: "\(id).keywords"), options: .atomic)
      }

      print("file\tplain bytes\tbundled bytes\tsymbol entries\temoji entries")
      for row in report {
         print("\(row.id)\t\(row.plain)\t\(row.bundled)\t\(row.symbols)\t\(row.emoji)")
      }
      print("total\t\(report.map(\.plain).reduce(0, +))\t\(report.map(\.bundled).reduce(0, +))")

      for language in languages where language.parent == nil {
         let covered = resolvedEmoji[language.id]?.count ?? 0
         if covered < emoji.count {
            print("\(language.id): CLDR covers \(covered) of \(emoji.count) emoji, the rest falls back to English")
         }
      }

   }

   /// The search terms of one symbol in one language.
   struct SymbolTerms: Equatable {
      /// The listed labels, then the CLDR terms, without duplicates and without removed terms.
      var terms: [String]
      /// Whether a listed label or the first concept gives the symbol a direct match.
      var hasDirectMatch: Bool
      /// The `-` terms that match none of the CLDR terms, such as a typo or a term CLDR renamed.
      var unmatchedRemovals: [String]
   }

   /// Combines the listed words of a symbol with the CLDR terms of its concepts. A listed word with a leading `-`
   /// removes that term from the CLDR terms; letter case does not matter.
   static func symbolTerms(listed: [String], conceptTerms: [[String]]) -> SymbolTerms {
      let removals = listed.filter { $0.hasPrefix("-") }.map { String($0.dropFirst()) }
      let removed = Set(removals.map { $0.lowercased() })
      let labels = listed.filter { !$0.hasPrefix("-") }
      let cldrTerms = Set(conceptTerms.joined().map { $0.lowercased() })

      var seen: Set<String> = []
      let terms = (labels + conceptTerms.joined()).filter {
         !removed.contains($0.lowercased()) && seen.insert($0.lowercased()).inserted
      }
      return SymbolTerms(
         terms: terms,
         hasDirectMatch: !labels.isEmpty || conceptTerms.first?.isEmpty == false,
         unmatchedRemovals: removals.filter { !cldrTerms.contains($0.lowercased()) }
      )
   }

   /// The annotations of a CLDR locale (without its parents), from `annotations` and `annotationsDerived`.
   private func annotations(for localeID: String) throws -> Annotations {
      var annotations = Annotations()
      var foundFile = false
      for folder in ["annotations", "annotationsDerived"] {
         let url = self.cldrFolder.appending(path: "\(folder)/\(localeID).xml")
         guard FileManager.default.fileExists(atPath: url.path(percentEncoded: false)) else { continue }
         try annotations.read(url)
         foundFile = true
      }
      guard foundFile else {
         throw DataError(lines: ["CLDR annotations are missing for \(localeID)"])
      }
      return annotations
   }

   private static func readConcepts(at url: URL, knownNames: Set<String>) throws -> [String: [String]] {
      var problems: [String] = []
      let entries = try Self.readSymbolKeywords(at: url, problems: &problems, knownNames: knownNames)
      for name in knownNames.subtracting(entries.keys).sorted() {
         problems.append("Concepts.txt: missing \(name)")
      }
      guard problems.isEmpty else { throw DataError(lines: problems) }
      return entries.mapValues { $0.flatMap { $0.split(separator: " ").map(String.init) } }
   }

   /// Reads the translations in language groups. Each column holds labels for one locale.
   private static func readTranslations(in folder: URL, knownNames: Set<String>) throws -> [String: [String: [String]]] {
      let files = try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
         .filter { $0.pathExtension == "txt" && $0.lastPathComponent.hasPrefix("Direct-") }
         .sorted { $0.lastPathComponent < $1.lastPathComponent }
      var result: [String: [String: [String]]] = [:]
      var problems: [String] = []
      let knownLocales = Set(languages.map(\.id))
      for file in files {
         let text = try String(contentsOf: file, encoding: .utf8)
         let rows = text.split(whereSeparator: \.isNewline).filter { !$0.hasPrefix("#") }
         let ids = rows.first.map { Self.columns(in: $0) } ?? []
         guard ids.first == "symbol", Set(ids.dropFirst()).isSubset(of: knownLocales),
            Set(ids).count == ids.count, ids.count > 1
         else {
            problems.append("\(file.lastPathComponent): invalid locale header")
            continue
         }
         for row in rows.dropFirst() {
            let fields = Self.columns(in: row)
            guard fields.count == ids.count, let name = fields.first, knownNames.contains(name) else {
               problems.append("\(file.lastPathComponent): invalid row for \(fields.first ?? "(empty)")")
               continue
            }
            for (id, value) in zip(ids.dropFirst(), fields.dropFirst()) where !value.isEmpty {
               let terms = value.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
               guard !terms.isEmpty, terms.allSatisfy({ !$0.isEmpty && !$0.contains("\t") }),
                  result[id]?[name] == nil
               else {
                  problems.append("\(file.lastPathComponent): duplicate or invalid terms for \(id)/\(name)")
                  continue
               }
               result[id, default: [:]][name] = terms
            }
         }
      }
      guard problems.isEmpty else { throw DataError(lines: problems) }
      return result
   }

   private static func columns(in row: Substring) -> [String] {
      row.split(separator: "|", omittingEmptySubsequences: false).map { $0.trimmingCharacters(in: .whitespaces) }
   }

   /// Reads a word list: one `symbol.name: word, word, …` line per symbol; empty lines and lines starting with `#` are
   /// skipped. A missing file means no words. In a language file, a word with a leading `-` removes that word from the
   /// symbol's CLDR terms.
   static func readSymbolKeywords(at url: URL, problems: inout [String], knownNames: Set<String>) throws -> [String: [String]] {
      guard FileManager.default.fileExists(atPath: url.path(percentEncoded: false)) else { return [:] }

      var entries: [String: [String]] = [:]
      let text = try String(contentsOf: url, encoding: .utf8)
      for (lineIndex, line) in text.components(separatedBy: .newlines).enumerated() {
         let trimmed = line.trimmingCharacters(in: .whitespaces)
         guard !trimmed.isEmpty, !trimmed.hasPrefix("#") else { continue }

         let location = "\(url.lastPathComponent):\(lineIndex + 1)"
         guard let colon = trimmed.firstIndex(of: ":") else {
            problems.append("\(location): no colon")
            continue
         }

         let name = String(trimmed[..<colon]).trimmingCharacters(in: .whitespaces)
         guard knownNames.contains(name) else {
            problems.append("\(location): unknown symbol \(name)")
            continue
         }
         if entries[name] != nil { problems.append("\(location): \(name) appears twice") }

         var seen: Set<String> = []
         let keywords = trimmed[trimmed.index(after: colon)...]
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty && seen.insert($0.lowercased()).inserted }
         guard !keywords.isEmpty, keywords.allSatisfy({ !$0.contains("\t") }) else {
            problems.append("\(location): missing keywords or unexpected tab")
            continue
         }
         entries[name] = keywords
      }
      return entries
   }
}

private struct DataError: LocalizedError {
   let lines: [String]

   var errorDescription: String? { self.lines.joined(separator: "\n") }
}

/// The emoji names and keywords of one CLDR locale.
struct Annotations {
   private var names: [String: String] = [:]
   private var keywords: [String: [String]] = [:]

   private static let missingValues: Set<String> = ["", "↑↑↑", "∅∅∅"]

   func terms(for concept: String) -> [String] {
      guard concept.hasPrefix("@") else { return self.keywords(for: concept) ?? [] }

      let emoji = String(concept.dropFirst())
      return self.names[emoji].map { [$0] } ?? self.names[Self.withoutSelector(emoji)].map { [$0] } ?? []
   }

   private static func withoutSelector(_ emoji: String) -> String {
      String(String.UnicodeScalarView(emoji.unicodeScalars.filter { $0.value != 0xFE0F }))
   }

   /// The name followed by the keywords of an emoji, or `nil` if this locale has none.
   ///
   /// CLDR mostly lists emoji without the variation selector U+FE0F, so the lookup tries both.
   func keywords(for emoji: String) -> [String]? {
      let withoutSelector = Self.withoutSelector(emoji)
      for key in [emoji, withoutSelector] where self.names[key] != nil || self.keywords[key] != nil {
         var seen: Set<String> = []
         let all = [self.names[key]].compactMap { $0 } + (self.keywords[key] ?? [])
         return all.filter { seen.insert($0.lowercased()).inserted }
      }
      return nil
   }

   /// These annotations with every name and keyword list of a more specific locale replacing the one here.
   func overridden(by other: Annotations) -> Annotations {
      var result = self
      result.names.merge(other.names) { _, new in new }
      result.keywords.merge(other.keywords) { _, new in new }
      return result
   }

   mutating func read(_ url: URL) throws {
      let delegate = AnnotationParserDelegate()
      let parser = XMLParser(data: try Data(contentsOf: url))
      parser.delegate = delegate
      guard parser.parse() else { throw parser.parserError ?? CocoaError(.fileReadCorruptFile) }

      for entry in delegate.entries {
         let text = entry.text.trimmingCharacters(in: .whitespacesAndNewlines)
         guard !Self.missingValues.contains(text) else { continue }

         if entry.isName {
            self.names[entry.codePoints] = text
         } else {
            self.keywords[entry.codePoints] = text.split(separator: "|").map {
               $0.trimmingCharacters(in: .whitespaces).replacing("\t", with: " ")
            }
         }
      }
   }
}

private final class AnnotationParserDelegate: NSObject, XMLParserDelegate {
   struct Entry {
      let codePoints: String
      let isName: Bool
      var text: String
   }

   var entries: [Entry] = []
   private var current: Entry?

   func parser(
      _ parser: XMLParser,
      didStartElement elementName: String,
      namespaceURI: String?,
      qualifiedName: String?,
      attributes: [String: String] = [:]
   ) {
      guard elementName == "annotation", let codePoints = attributes["cp"] else { return }
      self.current = Entry(codePoints: codePoints, isName: attributes["type"] == "tts", text: "")
   }

   func parser(_ parser: XMLParser, foundCharacters string: String) {
      self.current?.text += string
   }

   func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName: String?) {
      guard elementName == "annotation", let current else { return }
      self.entries.append(current)
      self.current = nil
   }
}
