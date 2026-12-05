# Getting Started

Add VisualPicker to your app and let users pick an SF Symbol or an emoji.

## Overview

VisualPicker works on iOS 18, macOS 15, tvOS 18, visionOS 2 and watchOS 11 or later and has no dependencies.

### Add the Package

In Xcode, choose *File > Add Package Dependencies…* and enter `git@github.com:FlineDev/VisualPicker.git`. To test a private candidate, select its revision. In a SwiftPM manifest, add the product with `.product(name: "VisualPicker", package: "visualpicker")`.

### Add a Picker to a Form

``/VisualPicker/VisualPicker`` is a row for a `Form`. It shows its title and the current selection. Tapping it opens a grid of all options with a search field:

```swift
import SwiftUI
import VisualPicker

struct CategoryForm: View {
   @State private var name = ""
   @State private var symbol: VisualSet.SFSymbol?

   var body: some View {
      NavigationStack {
         Form {
            TextField("Name", text: self.$name)
            VisualPicker(title: "Symbol", options: .sfSymbols, selection: self.$symbol)
         }
         .navigationTitle("New Category")
      }
   }
}
```

Place the picker inside a `NavigationStack`. Tapping the row pushes the searchable grid onto the stack. When the user taps an option, the picker sets the selection and closes the grid.

While nothing is selected, the row shows "None" using the package's bundled interface strings. The package supplies localized search terms for 46 languages (55 locales including regional variants), one keyword file per locale.

### Store the Selection

``VisualSet/SFSymbol`` and ``VisualSet/Emoji`` are `Codable` and `Hashable`, so you can store them directly, for example in a SwiftData model or in `@AppStorage` through their raw value:

```swift
@AppStorage("categorySymbol") private var symbolName = VisualSet.SFSymbol.star.rawValue

var symbol: VisualSet.SFSymbol? {
   VisualSet.SFSymbol(rawValue: self.symbolName)
}
```

### Show the Selection

Each option has a `view` that the grid uses. You can use it anywhere else too, or build your own view from the raw value:

```swift
struct CategoryRow: View {
   let name: String
   let symbol: VisualSet.SFSymbol

   var body: some View {
      Label(self.name, systemImage: self.symbol.rawValue)
   }
}
```

### Next Steps

- <doc:Picking-SF-Symbols> and <doc:Picking-Emoji> describe the built-in options.
- <doc:Localized-Search> explains how the search matches options.
- <doc:Building-Your-Own-Searchable-Picker> shows how to make your own types searchable.
