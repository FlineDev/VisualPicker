import Foundation

/// Looks up extra search keywords in the user's language for the built-in symbols and emoji.
///
/// The keywords are added to the English search terms of ``SFSymbol`` and ``Emoji``, so a search in the user's language
/// finds them too. No language has keywords yet, so every lookup returns an empty list.
enum SearchKeywords {
   /// Extra keywords for the SF Symbol with the given name in the given locale.
   static func keywords(forSymbolNamed symbolName: String, locale: Locale) -> [String] {
      []
   }

   /// Extra keywords for the given emoji in the given locale.
   static func keywords(forEmoji emoji: String, locale: Locale) -> [String] {
      []
   }
}
