# Localized Search

How the search matches options, and how it uses the user's language.

@Metadata {
   @PageImage(purpose: icon, source: "Symbolingo")
}

## Overview

Every ``SearchableGridPicker`` filters its options with the same rules. You can use them on their own too, for example to filter your own list or to build a different picker.

### How Matching Works

The search text is split into words at spaces and line breaks. An option matches when every word is the start of at least one of its search terms:

```swift
SFSymbol.airplane.searchTerms                   // ["flight", "travel", "plane", "transportation", "journey"]
SFSymbol.airplane.matches(searchText: "trav")      // true: "travel" starts with "trav"
SFSymbol.airplane.matches(searchText: "trav pla")  // true: both words start a term
SFSymbol.airplane.matches(searchText: "lane")      // false: only the start of a term counts
SFSymbol.airplane.matches(searchText: "trav boat") // false: "boat" starts no term
```

The comparison ignores case, accents and character width. "cafe" finds "Café", and the full-width "ｃａｆｅ" that some Asian keyboards type finds it too. An empty or blank search text matches every option.

To filter a whole list, use `filtered(by:locale:)`. It keeps the order of the options:

```swift
let results = SFSymbol.allCases.filtered(by: "weather")
```

### The Search Language

The search asks each option for its search terms in the language of the search, through ``SearchableOption/searchTerms(for:)``. ``SearchableGridPicker`` passes the locale of the SwiftUI environment, so the search follows the app's language, also when you set the locale for a part of your app with `.environment(\.locale, …)`. Outside a view, `matches(searchText:locale:)` and `filtered(by:locale:)` use the current locale unless you pass one.

The built-in search terms of ``SFSymbol`` and ``Emoji`` are English for now. Because the search already asks for the terms of the user's language, search terms in more languages can be added in a later version without changes to your code.

### Search Terms in Your Language

For your own options, return the terms of the user's language from ``SearchableOption/searchTerms(for:)``. Keep the English terms too, so users who type English still find the option:

```swift
struct Fruit: SearchableOption {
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
