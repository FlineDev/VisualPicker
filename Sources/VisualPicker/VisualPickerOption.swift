import Foundation
import SwiftUI

/// A protocol that defines a searchable option to be used in a ``/VisualPicker/VisualPicker``.
/// Conforming types must provide a unique identifier, a view to represent the option,
/// and a list of search terms that can be used to filter the option.
///
/// - Example:
///   A custom emoji picker where each emoji is represented by a `Text` view and searchable by related terms.
public protocol VisualPickerOption: Identifiable {
   associatedtype ContentView: View

   /// The view representing the searchable option.
   var view: ContentView { get }

   /// An array of search terms associated with this option.
   /// These terms will be used to filter the option during a search.
   var searchTerms: [String] { get }

   /// The search terms to match against when the user searches in the given locale.
   ///
   /// The default implementation returns ``searchTerms``. Implement it to add terms in the user's language.
   ///
   /// - Parameter locale: The locale the user searches in.
   /// - Returns: All terms a search in this locale should match against.
   func searchTerms(for locale: Locale) -> [String]
}

extension VisualPickerOption {
   public func searchTerms(for _: Locale) -> [String] {
      self.searchTerms
   }

   /// Checks whether this option matches the given search text.
   ///
   /// The search text is split into words. The option matches when every word is the start of one of its search terms.
   /// The comparison ignores case, diacritics and character width, so "cafe" finds "Café".
   /// For built-in options, searches in scripts such as Chinese, Japanese and Thai can match inside a term.
   /// These searches treat hiragana and katakana as equivalent. Blank search text matches every option.
   ///
   /// Example:
   /// ```swift
   /// VisualSet.SFSymbol.airplane.matches(searchText: "trav pla") // => true
   /// VisualSet.SFSymbol.airplane.matches(searchText: "boat") // => false
   /// VisualSet.SFSymbol.airplane.matches(searchText: "flugz", locale: Locale(identifier: "de")) // => true
   /// ```
   ///
   /// - Parameters:
   ///   - searchText: The text the user entered.
   ///   - locale: The locale used for the search terms and the comparison. Defaults to the current locale.
   /// - Returns: `true` if every query word matches a search term.
   public func matches(searchText: String, locale: Locale = .current) -> Bool {
      SearchQuery(searchText: searchText, locale: locale).matches(self)
   }
}

extension Sequence where Element: VisualPickerOption {
   /// Returns the options that match the given search text, keeping their order.
   ///
   /// See ``VisualPickerOption/matches(searchText:locale:)`` for the matching rules.
   ///
   /// Example:
   /// ```swift
   /// let results = VisualSet.SFSymbol.allCases.filtered(by: "weather")
   /// ```
   public func filtered(by searchText: String, locale: Locale = .current) -> [Element] {
      let query = SearchQuery(searchText: searchText, locale: locale)
      guard !query.isEmpty else { return Array(self) }
      return self.filter { query.matches($0) }
   }
}

/// A search text split into words and folded once, ready to be matched against many options.
final class SearchQuery {
   private struct Word {
      let neutral: String
      let local: String
      let matchesInsideTerms: Bool
   }

   private let words: [Word]
   private let locale: Locale
   private lazy var keywordIndex: KeywordIndex = SearchKeywords.index(for: self.locale)
   private lazy var indexedWords = self.words.map { word in
      Word(
         neutral: SearchText.foldKana(word.neutral),
         local: SearchText.foldKana(word.local),
         matchesInsideTerms: word.matchesInsideTerms,
      )
   }

   init(searchText: String, locale: Locale) {
      self.locale = locale
      self.words = SearchText.words(of: searchText).map { word in
         Word(
            neutral: SearchText.fold(word, locale: nil),
            local: SearchText.fold(word, locale: locale),
            matchesInsideTerms: SearchText.isWrittenWithoutSpaces(word),
         )
      }
   }

   var isEmpty: Bool {
      self.words.isEmpty
   }

   func matches(_ option: some VisualPickerOption) -> Bool {
      guard !self.words.isEmpty else { return true }

      let terms: FoldedTerms
      let words: [Word]
      let matchesInsideTerms: Bool
      if let indexed = option as? any KeywordIndexedOption {
         words = self.indexedWords
         matchesInsideTerms = true
         terms = self.keywordIndex.foldedTerms(
            for: indexed.keywordKey,
            kind: type(of: indexed).keywordKind,
            englishTerms: indexed.searchTerms,
         )
      } else {
         words = self.words
         matchesInsideTerms = false
         let optionTerms = option.searchTerms(for: self.locale)
         terms = FoldedTerms(
            neutral: optionTerms.map { SearchText.fold($0, locale: nil) },
            local: optionTerms.map { SearchText.fold($0, locale: self.locale) },
         )
      }

      return words.allSatisfy { word in
         let inside = matchesInsideTerms && word.matchesInsideTerms
         return Self.contains(word.neutral, in: terms.neutral, inside: inside)
            || Self.contains(word.local, in: terms.local, inside: inside)
      }
   }

   private static func contains(_ word: String, in terms: [String], inside: Bool) -> Bool {
      if inside {
         terms.contains { $0.contains(word) }
      } else {
         terms.contains { $0.hasPrefix(word) }
      }
   }
}

/// Normalizes text for search, so that case, diacritics and character width do not matter.
///
/// Matching compares the text folded with the search locale and, as a fallback, folded without a locale. The fallback
/// is needed because locale-specific case folding changes English terms: in Turkish, "Ice" folds to "ıce" with a dotless
/// "ı", which the typed "ice" would not match.
enum SearchText {
   static func fold(_ text: String, locale: Locale?) -> String {
      text.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: locale)
   }

   static func foldKana(_ text: String) -> String {
      guard text.unicodeScalars.contains(where: { (0x30A1...0x30FA).contains($0.value) }) else { return text }
      return text.applyingTransform(.hiraganaToKatakana, reverse: true) ?? text
   }

   static func words(of text: String) -> [String] {
      text.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }
   }

   /// Splits terms into words, folds them and removes duplicates, keeping the first occurrence.
   static func foldedWords(of terms: [String], locale: Locale?) -> [String] {
      var seen: Set<String> = []
      return terms.flatMap { self.words(of: self.foldKana(self.fold($0, locale: locale))) }
         .filter { seen.insert($0).inserted }
   }

   /// Whether the text contains a character of a script that is written without spaces between words: Chinese,
   /// Japanese, Thai, Lao, Khmer or Myanmar. A typed word in such a script matches anywhere inside a term.
   static func isWrittenWithoutSpaces(_ text: String) -> Bool {
      text.unicodeScalars.contains { scalar in
         switch scalar.value {
         case 0x0E00...0x0EFF, 0x1000...0x109F, 0x1780...0x17FF, 0x3040...0x30FF, 0x31F0...0x31FF, 0x3400...0x4DBF,
            0x4E00...0x9FFF, 0xF900...0xFAFF, 0xFF66...0xFF9F, 0x20000...0x3134F:
            true
         default:
            false
         }
      }
   }
}
