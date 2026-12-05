# Localized Search

How the search matches options, and how it uses the user's language.

## Overview

Every ``/VisualPicker/VisualPicker`` filters its options with the same rules. You can use them on their own too, for example to filter your own list or to build a different picker.

### How Matching Works

The search splits the query at whitespace. Every query word must match a search term. In languages that separate words with spaces, a word matches the start of a term:

```swift
VisualSet.SFSymbol.airplane.searchTerms                   // ["flight", "travel", "plane", "transportation", "journey"]
VisualSet.SFSymbol.airplane.matches(searchText: "trav")      // true: "travel" starts with "trav"
VisualSet.SFSymbol.airplane.matches(searchText: "trav pla")  // true: both words start a term
VisualSet.SFSymbol.airplane.matches(searchText: "lane")      // false: only the start of a term counts
VisualSet.SFSymbol.airplane.matches(searchText: "trav boat") // false: "boat" starts no term
```

The comparison ignores case, accents and character width. "cafe" and "ｃａｆｅ" both find "Café". A blank query matches every option. For built-in options, searches in scripts such as Chinese, Japanese and Thai can match inside a term. Hiragana and katakana also match each other.

To filter a whole list, use `filtered(by:locale:)`. It keeps the order of the options:

```swift
let results = VisualSet.SFSymbol.allCases.filtered(by: "weather")
```

### The Search Language

``/VisualPicker/VisualPicker`` passes the locale of the SwiftUI environment, so the search follows the app's language, also when you set the locale for a part of your app with `.environment(\.locale, …)`. Outside a view, `matches(searchText:locale:)` and `filtered(by:locale:)` use the current locale unless you pass one.

Built-in ``VisualSet/SFSymbol`` and ``VisualSet/Emoji`` options have search terms for all iOS system languages: 46 languages (55 locales including regional variants). The search always includes English. Locales such as `en-CA` and `en-PH` use the base English keywords. It uses regional overrides where available, with terms from the base language for entries without an override. If an emoji has no local keywords, it remains searchable in English.

```swift
VisualSet.SFSymbol.chartPie.matches(searchText: "kreisdiag", locale: Locale(identifier: "de")) // true
VisualSet.Emoji.catFace.matches(searchText: "ねこ", locale: Locale(identifier: "ja"))          // true
VisualSet.Emoji.bus.matches(searchText: "autocarro", locale: Locale(identifier: "pt-PT"))      // true
```

Search runs offline. The package loads the keyword files for a language on the first search that needs them, then reuses them. Emoji search terms come from [Unicode CLDR](https://cldr.unicode.org). SF Symbol terms combine curated labels and related concepts.

### Search Terms in Your Language

For your own options, return the terms of the user's language from ``VisualPickerOption/searchTerms(for:)``. Keep the English terms too, so users who type English still find the option:

```swift
struct Fruit: VisualPickerOption {
   let id: String
   let searchTerms: [String]
   let germanSearchTerms: [String]

   var view: some View {
      Text(self.id).font(.title3)
   }

   func searchTerms(for locale: Locale) -> [String] {
      if locale.language.languageCode == .german {
         self.searchTerms + self.germanSearchTerms
      } else {
         self.searchTerms
      }
   }
}
```
