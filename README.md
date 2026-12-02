# Symbolingo

Search SF Symbols and emoji in every language your app speaks.

Symbolingo lets users pick an SF Symbol or an emoji by searching for it. It comes with two ready-made sets of options and a SwiftUI picker that shows them in a searchable grid:

- `SFSymbol`: 238 commonly used SF Symbols
- `Emoji`: 1,868 emoji
- `SearchableGridPicker`: a form row that opens a searchable grid of options

Symbolingo has no dependencies and supports iOS 18, macOS 15, tvOS 18, visionOS 2 and watchOS 11 or later.


## Installation

Add the package to your `Package.swift`:

```swift
dependencies: [
   .package(url: "https://github.com/FlineDev/Symbolingo.git", from: "1.0.0"),
]
```

Then add `Symbolingo` to the dependencies of your target. In Xcode, choose File > Add Package Dependencies… and enter the URL above.


## Usage

### Let users pick a symbol or an emoji

```swift
import Symbolingo
import SwiftUI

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

The picker shows the current selection in the form. Tapping it opens a grid with a search field. The picker opens its grid with a navigation link, so place it inside a `NavigationStack`.

### Show a selection

Both option types are `Codable`, so you can store the selection directly. Use `view` to show it:

```swift
struct CategoryRow: View {
   let symbol: SFSymbol
   let emoji: Emoji

   var body: some View {
      HStack {
         self.symbol.view  // the SF Symbol as an image
         Image(systemName: self.symbol.rawValue)  // or use the symbol name yourself
         Text(self.emoji.rawValue)  // the emoji character, for example "🚀"
      }
   }
}
```

### Search without the picker

The search is also available on its own, for example to filter your own list:

```swift
let results = SFSymbol.allCases.filtered(by: "weather")
let matches = Emoji.rocket.matches(searchText: "spa")
```

The search text is split into words. An option matches when every word is the start of one of its search terms, so "trav pla" finds the airplane symbol. Case, diacritics and character width do not matter, so "cafe" also finds "Café".

### Make your own options searchable

Conform any type to `SearchableOption` to show it in a `SearchableGridPicker`:

```swift
struct Fruit: SearchableOption {
   let id: String
   let searchTerms: [String]

   var view: some View {
      Text(self.id).font(.title3)
   }
}

let fruits = [
   Fruit(id: "🍎", searchTerms: ["apple", "red"]),
   Fruit(id: "🍌", searchTerms: ["banana", "yellow"]),
]
```

To add search terms in other languages, implement `searchTerms(for locale: Locale)`. The picker passes the locale of the SwiftUI environment.


## Search languages

The search terms of `SFSymbol` and `Emoji` are English for now. Keywords for the other languages are on their way.


## Documentation

The full documentation is in the DocC catalog of the package. In Xcode, choose Product > Build Documentation.


## License

Symbolingo is available under the MIT license. See [LICENSE](LICENSE) for details.
