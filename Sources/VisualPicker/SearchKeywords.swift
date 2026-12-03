import Foundation
import Synchronization

/// Looks up the search keywords in the user's language for the built-in symbols and emoji.
///
/// The keywords live in one compressed file per language in the package's `Keywords` resource folder. A file is read
/// only when a search in its language needs it, and only once: the parsed and folded keywords stay in memory.
///
/// Regional files such as `en_GB` or `pt_PT` hold only the entries that differ from their parent language. The search
/// always includes the English keywords, so entries a language lacks are still found by their English words.
enum SearchKeywords {
   /// The kind of a built-in option, which tells apart the two sections of a keyword file.
   enum Kind: Sendable {
      case symbol
      case emoji
   }

   /// The language every search includes and every other language falls back to.
   static let englishID = "en"

   /// Extra keywords for the SF Symbol with the given name: the English ones plus those of the locale's language.
   static func keywords(forSymbolNamed symbolName: String, locale: Locale) -> [String] {
      self.index(for: locale).rawKeywords(for: symbolName, kind: .symbol)
   }

   /// Extra keywords for the given emoji: the English ones plus those of the locale's language.
   static func keywords(forEmoji emoji: String, locale: Locale) -> [String] {
      self.index(for: locale).rawKeywords(for: emoji, kind: .emoji)
   }

   /// The keyword index for the language of the given locale, loading its files on first use.
   static func index(for locale: Locale) -> KeywordIndex {
      let chain = self.chain(for: locale, available: self.availableFiles)
      let indexID = chain.joined(separator: ">")
      return self.state.withLock { state in
         if let index = state.indexes[indexID] {
            return index
         }

         let english = self.layer(for: [Self.englishID], state: &state)
         let local = chain == [Self.englishID] ? KeywordLayer() : self.layer(for: chain, state: &state)
         let index = KeywordIndex(
            english: english, local: local, foldingLocale: Locale(identifier: chain.first ?? Self.englishID))
         state.indexes[indexID] = index
         return index
      }
   }

   /// How often the keyword file with the given ID was read from disk. Used by tests to check that files load once.
   static func loadCount(ofFile fileID: String) -> Int {
      self.state.withLock { $0.loadCounts[fileID, default: 0] }
   }

   /// The keyword files to read for a locale, from the base language to the most specific region.
   ///
   /// Returns an empty list for languages without keywords; the search then uses the English keywords only.
   ///
   /// Examples: `de_AT` → `["de"]`, `en_GB` → `["en", "en_GB"]`, `es_MX` → `["es", "es_419"]`,
   /// `pt_PT` → `["pt", "pt_PT"]`, `zh_TW` → `["zh_Hant"]`, `zh_HK` → `["zh_Hant", "zh_Hant_HK"]`.
   static func chain(for locale: Locale, available: Set<String>) -> [String] {
      guard var code = locale.language.languageCode?.identifier.lowercased() else { return [] }
      if ["nb", "nn"].contains(code) {
         code = "no"
      }
      let region = (locale.region ?? locale.language.region)?.identifier.uppercased()

      var chain: [String]
      switch code {
      case "zh":
         let script =
            locale.language.script?.identifier
            ?? Locale.Language(identifier: locale.language.maximalIdentifier).script?.identifier
         if script == "Hant" {
            chain = ["zh_Hant"]
            if region == "HK" || region == "MO" {
               chain.append("zh_Hant_HK")
            }
         } else {
            chain = ["zh"]
         }

      case "en":
         chain = ["en"]
         let americanRegions: Set = ["US", "AS", "GU", "MH", "MP", "PR", "UM", "VI"]
         if let region, !americanRegions.contains(region) {
            chain.append("en_\(region)")
         }

      case "es":
         chain = ["es"]
         let spainRegions: Set = ["ES", "EA", "IC", "GQ", "PH"]
         if let region, !spainRegions.contains(region) {
            chain += ["es_419", "es_\(region)"]
         }

      case "pt":
         chain = ["pt"]
         if let region, region != "BR" {
            chain.append("pt_PT")
         }

      default:
         chain = [code]
         if let region {
            chain.append("\(code)_\(region)")
         }
      }

      guard let base = chain.first, available.contains(base) else { return [] }
      var seen: Set<String> = []
      return chain.filter { available.contains($0) && seen.insert($0).inserted }
   }

   // MARK: - Loading

   private struct State: Sendable {
      var files: [String: KeywordLayer] = [:]
      var indexes: [String: KeywordIndex] = [:]
      var loadCounts: [String: Int] = [:]
   }

   private static let state = Mutex(State())

   private static let fileExtension = "keywords"
   private static let folderName = "Keywords"

   /// The IDs of all keyword files in the package, such as `de` or `en_GB`.
   static let availableFiles: Set<String> = {
      let urls = Bundle.module.urls(forResourcesWithExtension: Self.fileExtension, subdirectory: Self.folderName) ?? []
      return Set(urls.map { $0.deletingPathExtension().lastPathComponent })
   }()

   /// The keywords of a chain of files, each file replacing the entries of the ones before it.
   private static func layer(for chain: [String], state: inout State) -> KeywordLayer {
      guard let first = chain.first else { return KeywordLayer() }
      var layer = self.loadFile(first, state: &state)
      for fileID in chain.dropFirst() {
         layer.apply(self.loadFile(fileID, state: &state))
      }
      return layer
   }

   private static func loadFile(_ fileID: String, state: inout State) -> KeywordLayer {
      if let file = state.files[fileID] {
         return file
      }

      let file = self.readFile(fileID)
      state.loadCounts[fileID, default: 0] += 1
      state.files[fileID] = file
      return file
   }

   private static func readFile(_ fileID: String) -> KeywordLayer {
      guard
         let url = Bundle.module.url(forResource: fileID, withExtension: fileExtension, subdirectory: folderName),
         let encoded = try? Data(contentsOf: url),
         let compressed = Data(base64Encoded: encoded),
         let data = try? (compressed as NSData).decompressed(using: .lzfse) as Data,
         let text = String(data: data, encoding: .utf8)
      else { return KeywordLayer() }

      return KeywordLayer(fileContents: text)
   }
}

/// The keywords of one language: for each symbol name or emoji, its keywords in the order of the file.
struct KeywordLayer: Sendable {
   var symbols: [String: [String]] = [:]
   var emoji: [String: [String]] = [:]

   init() {}

   /// Parses a keyword file.
   ///
   /// Each line is one entry, its fields separated by tabs: `S` for a symbol or `E` for an emoji, then the symbol name or
   /// the emoji, then its keywords. Keywords may contain spaces.
   init(fileContents: String) {
      for line in fileContents.split(separator: "\n", omittingEmptySubsequences: true) {
         let fields = line.split(separator: "\t", omittingEmptySubsequences: false)
         guard fields.count >= 2 else { continue }

         let key = String(fields[1])
         let keywords = fields.dropFirst(2).map(String.init)
         switch fields[0] {
         case "S": self.symbols[key] = keywords
         case "E": self.emoji[key] = keywords
         default: continue
         }
      }
   }

   /// Replaces the entries of this layer with those of a more specific one.
   mutating func apply(_ other: KeywordLayer) {
      self.symbols.merge(other.symbols) { _, new in new }
      self.emoji.merge(other.emoji) { _, new in new }
   }

   func keywords(for key: String, kind: SearchKeywords.Kind) -> [String] {
      switch kind {
      case .symbol: self.symbols[key] ?? []
      case .emoji: self.emoji[key] ?? []
      }
   }
}

/// The keywords of one search language, ready for matching: the English keywords and the keywords of the language,
/// each already split into words and folded once.
final class KeywordIndex: Sendable {
   private let english: KeywordLayer
   private let local: KeywordLayer
   private static let foldedEnglish = Mutex<[String: [String]]>([:])
   private let foldedLocal = Mutex<[String: [String]]>([:])
   private let foldingLocale: Locale

   init(english: KeywordLayer, local: KeywordLayer, foldingLocale: Locale) {
      self.english = english
      self.local = local
      self.foldingLocale = foldingLocale
   }

   /// The English keywords followed by the keywords of the language, as written in the keyword files.
   func rawKeywords(for key: String, kind: SearchKeywords.Kind) -> [String] {
      self.english.keywords(for: key, kind: kind) + self.local.keywords(for: key, kind: kind)
   }

   /// The folded search words of an option.
   ///
   /// - Parameters:
   ///   - key: The symbol name or emoji.
   ///   - kind: Whether the key is a symbol or an emoji.
   ///   - englishTerms: The option's own English search terms, folded together with the English keywords.
   /// - Returns: The English words folded without a locale, and the words of the search language folded with its locale.
   func foldedTerms(for key: String, kind: SearchKeywords.Kind, englishTerms: @autoclosure () -> [String])
      -> FoldedTerms
   {
      let cacheKey = kind == .symbol ? "S" + key : "E" + key
      let neutral = Self.foldedEnglish.withLock { cache in
         if let terms = cache[cacheKey] {
            return terms
         }
         let terms = SearchText.foldedWords(
            of: englishTerms() + self.english.keywords(for: key, kind: kind), locale: nil)
         cache[cacheKey] = terms
         return terms
      }
      let local = self.foldedLocal.withLock { cache in
         if let terms = cache[cacheKey] {
            return terms
         }
         let terms = SearchText.foldedWords(of: self.local.keywords(for: key, kind: kind), locale: self.foldingLocale)
         cache[cacheKey] = terms
         return terms
      }
      return FoldedTerms(neutral: neutral, local: local)
   }
}

/// The folded search words of one option.
struct FoldedTerms {
   /// Words folded without a locale.
   var neutral: [String]
   /// Words folded with the locale of the search language.
   var local: [String]
}

/// A built-in option whose search terms come from the keyword files, folded once and cached.
protocol KeywordIndexedOption {
   /// The kind of the option in the keyword files.
   static var keywordKind: SearchKeywords.Kind { get }

   /// The key of the option in the keyword files: the symbol name or the emoji.
   var keywordKey: String { get }

   /// The option's own English search terms.
   var searchTerms: [String] { get }
}
