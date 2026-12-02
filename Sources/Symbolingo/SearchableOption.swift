import Foundation
import SwiftUI

/// A protocol that defines a searchable option to be used in a ``SearchableGridPicker``.
/// Conforming types must provide a unique identifier, a view to represent the option,
/// and a list of search terms that can be used to filter the option.
///
/// - Example:
///   A custom emoji picker where each emoji is represented by a `Text` view and searchable by related terms.
public protocol SearchableOption: Identifiable {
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

extension SearchableOption {
   public func searchTerms(for locale: Locale) -> [String] {
      self.searchTerms
   }

   /// Checks whether this option matches the given search text.
   ///
   /// The search text is split into words. The option matches when every word is the start of one of its search terms.
   /// The comparison ignores case, diacritics and character width, so "cafe" finds "Café". An empty or blank search text
   /// matches every option.
   ///
   /// Example:
   /// ```swift
   /// SFSymbol.airplane.matches(searchText: "trav pla") // => true
   /// SFSymbol.airplane.matches(searchText: "boat") // => false
   /// ```
   ///
   /// - Parameters:
   ///   - searchText: The text the user entered.
   ///   - locale: The locale used for the search terms and the comparison. Defaults to the current locale.
   /// - Returns: `true` if every word of the search text starts one of the search terms.
   public func matches(searchText: String, locale: Locale = .current) -> Bool {
      let words = SearchText.words(of: searchText)
      guard !words.isEmpty else { return true }

      let terms = self.searchTerms(for: locale)
      let localeFoldedTerms = terms.map { SearchText.fold($0, locale: locale) }
      let neutralFoldedTerms = terms.map { SearchText.fold($0, locale: nil) }
      return words.allSatisfy { word in
         let localeFoldedWord = SearchText.fold(word, locale: locale)
         let neutralFoldedWord = SearchText.fold(word, locale: nil)
         return localeFoldedTerms.contains { $0.hasPrefix(localeFoldedWord) }
            || neutralFoldedTerms.contains { $0.hasPrefix(neutralFoldedWord) }
      }
   }
}

extension Sequence where Element: SearchableOption {
   /// Returns the options that match the given search text, keeping their order.
   ///
   /// See ``SearchableOption/matches(searchText:locale:)`` for the matching rules.
   ///
   /// Example:
   /// ```swift
   /// let results = SFSymbol.allCases.filtered(by: "weather")
   /// ```
   public func filtered(by searchText: String, locale: Locale = .current) -> [Element] {
      self.filter { $0.matches(searchText: searchText, locale: locale) }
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

   static func words(of text: String) -> [String] {
      text.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }
   }
}
