<img src="https://raw.githubusercontent.com/FlineDev/Symbolingo/main/Images/Symbolingo.png" width="256" />

[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2FFlineDev%2FSymbolingo%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/FlineDev/Symbolingo)
[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2FFlineDev%2FSymbolingo%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/FlineDev/Symbolingo)

# Symbolingo

Search SF Symbols and emoji in every language your app speaks.

## Overview

Many apps let users give a category, a list or a habit its own icon. Building that picker is more work than it looks:
- SF Symbols have technical names like `cloud.heavyrain`, which users never type
- An emoji keyboard is not available on every platform, and not inside a form
- Users search in their own language, not in English

Symbolingo gives you a ready-made picker for SwiftUI, two curated sets of options with search terms, and a search that ignores case, accents and character width. Built-in options have search terms for all 57 iOS language variants. It has no dependencies and supports iOS 18, macOS 15, tvOS 18, visionOS 2 and watchOS 11 or later.

## Getting Started

Add the package with Swift Package Manager:

```swift
.package(url: "https://github.com/FlineDev/Symbolingo.git", from: "1.0.0")
```

Then add `Symbolingo` to your target's dependencies. In Xcode, use *File > Add Package Dependencies…* and enter the URL above.

```swift
import SwiftUI
import Symbolingo

struct CategoryForm: View {
   @State private var symbol: SFSymbol?
   @State private var emoji: Emoji?

   var body: some View {
      NavigationStack {
         Form {
            SearchableGridPicker(title: "Symbol", options: SFSymbol.allCases, selection: self.$symbol)
            SearchableGridPicker(title: "Emoji", options: Emoji.allCases, selection: self.$emoji)
         }
      }
   }
}
```

The picker shows the current selection as a row in your form. Tapping it opens a grid with a search field. It opens the grid with a navigation link, so place it inside a `NavigationStack`.

[Read more about Getting Started →](https://swiftpackageindex.com/FlineDev/Symbolingo/documentation/symbolingo/getting-started)

## Features

### Picking SF Symbols

`SFSymbol` holds 238 commonly used SF Symbols, from `airplane` to `zzz`. Each one comes with search terms that describe what it means, not what it is called, so "weather" finds the clouds, the umbrella and the tornado:

```swift
SFSymbol.cloudRain.searchTerms  // ["rain", "weather", "cloud", "shower"]
SFSymbol.cloudRain.rawValue     // "cloud.rain", the name for Image(systemName:)
```

`SFSymbol` is `Codable`, so you can store the selection directly in your model.

[Read more about Picking SF Symbols →](https://swiftpackageindex.com/FlineDev/Symbolingo/documentation/symbolingo/picking-sf-symbols)

### Picking Emoji

`Emoji` holds 1,868 emoji with their names and related words. You can also create one from a string literal:

```swift
let medal: Emoji = "🥇"   // .firstPlaceMedal
Emoji.rocket.searchTerms  // ["rocket", "launch", "ship", …, "space", "fly"]
```

<img src="https://raw.githubusercontent.com/FlineDev/Symbolingo/main/Sources/Symbolingo/Symbolingo.docc/Resources/EmojiSearch.gif" width="320" />

[Read more about Picking Emoji →](https://swiftpackageindex.com/FlineDev/Symbolingo/documentation/symbolingo/picking-emoji)

### Searching

The search splits the text into words. An option matches when every word is the start of one of its search terms, so "trav pla" finds the airplane symbol. Case, accents and character width do not matter, so "cafe" also finds "Café". You can use the same search without the picker:

```swift
let results = SFSymbol.allCases.filtered(by: "weather")
let isMatch = Emoji.rocket.matches(searchText: "spa")  // true
```

The picker searches in the SwiftUI environment locale and in English. For example, "kreisdiag" finds the pie chart symbol in German, and "ねこ" finds the cat face emoji in Japanese. Regional terms such as "autocarro" for Portuguese in Portugal work too.

[Read more about Localized Search →](https://swiftpackageindex.com/FlineDev/Symbolingo/documentation/symbolingo/localized-search)

### Your Own Searchable Options

Conform any type to `SearchableOption` to show it in a `SearchableGridPicker`:

```swift
struct Fruit: SearchableOption {
   let id: String
   let searchTerms: [String]

   var view: some View {
      Text(self.id).font(.title3)
   }
}

SearchableGridPicker(
   title: "Fruit",
   options: [Fruit(id: "🍎", searchTerms: ["apple", "red"]), Fruit(id: "🍌", searchTerms: ["banana", "yellow"])],
   selection: self.$fruit
)
```

[Read more about Building Your Own Searchable Picker →](https://swiftpackageindex.com/FlineDev/Symbolingo/documentation/symbolingo/building-your-own-searchable-picker)

## Documentation

Learn how to make the most of Symbolingo in the documentation, with guides for each feature:

[📖 Open Symbolingo Documentation](https://swiftpackageindex.com/FlineDev/Symbolingo/documentation/symbolingo)

## Contributing

Contributions are welcome, especially better search terms and more symbols or emoji. See the [keyword generator](Tools/KeywordGenerator/README.md) to update the bundled search terms.

Please feel free to submit a Pull Request. For bigger changes, please open an issue first to discuss what you would like to change.

## License

Symbolingo is available under the MIT license. See [LICENSE](LICENSE) for details.
