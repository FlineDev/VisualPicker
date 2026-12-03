# VisualPicker

Let people choose one visual item by searching the words they use to describe it. VisualPicker supplies a searchable SwiftUI grid for collections such as app icons, avatars, and media thumbnails. Use the bundled SF Symbols and emoji or provide your own tiles and keywords.

<!-- After recording and inspecting both native flows, lead with side-by-side GIFs at Media/SFSymbolPicker.gif and Media/EmojiPicker.gif. Each should show the starting grid, localized search, recovery from no results, and the selected value back in the form. -->

## Getting Started

Add [VisualPicker](https://github.com/FlineDev/VisualPicker) as a Swift package. To test a private candidate, use `git@github.com:FlineDev/VisualPicker.git` and pin the revision you want to test. Add the `VisualPicker` product from the `visualpicker` package to your target. Place the picker inside a `NavigationStack`:

```swift
import SwiftUI
import VisualPicker

struct CategoryForm: View {
   @State private var symbol: VisualSet.SFSymbol?
   @State private var emoji: VisualSet.Emoji?

   var body: some View {
      NavigationStack {
         Form {
            VisualPicker(title: "Symbol", options: .sfSymbols, selection: $symbol)
            VisualPicker(title: "Emoji", options: .emoji, selection: $emoji)
         }
      }
   }
}
```

Tapping a row opens the grid. Picking a tile updates the optional selection and returns to the form. Clearing the search restores the full collection.

The package has no external dependencies. It requires Swift 6.4 and supports iOS 18, macOS 15, tvOS 18, visionOS 2, and watchOS 11 or later.

## Built-in Catalogs

The package includes 238 SF Symbols, 1,868 emoji, and search keywords for 55 Apple iOS system-language variants. Search uses the SwiftUI environment locale and includes English terms. For example, German `kreisdiag` finds the pie chart, Japanese `ねこ` finds the cat face, and European Portuguese `autocarro` finds the bus.

Both catalog types are `Codable`. A symbol's raw value is its system image name. An emoji's raw value is the emoji string. Pass an array such as `[VisualSet.SFSymbol.star, .heart]` to offer a subset.

## Your Own Visual Options

Conform to `VisualPickerOption` and pass an array of your options. Each option supplies a stable ID, a SwiftUI tile, and search terms.

```swift
struct Fruit: VisualPickerOption {
   let id: String
   let glyph: String
   let searchTerms: [String]

   var view: some View { Text(verbatim: glyph).font(.title) }
}

let fruitOptions = [
   Fruit(id: "apple", glyph: "🍎", searchTerms: ["apple", "red"]),
   Fruit(id: "banana", glyph: "🍌", searchTerms: ["banana", "yellow"]),
]

// Inside a view with an optional Fruit selection:
VisualPicker(title: "Fruit", options: fruitOptions, selection: $fruit)
```

Each query word matches the start of a term. Search ignores case, accents, and character width. Implement `searchTerms(for:)` to add terms for the locale. Include labels in the tile when people need them to identify options. For a GIF or video choice, supply a thumbnail and keywords. Your app handles loading and playback.

## Documentation

The [DocC guides](Sources/VisualPicker/VisualPicker.docc/Guides) cover setup, the catalogs, localized search, and custom options. See the [keyword generator](Tools/KeywordGenerator/README.md) to update the bundled search terms.

## License

VisualPicker is available under the [MIT license](LICENSE). The bundled keyword data includes [Unicode's license](Sources/VisualPicker/Keywords/UnicodeLicense.txt).
