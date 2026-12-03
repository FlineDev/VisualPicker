# Getting Started

Add VisualPicker to your app and let users pick an SF Symbol or an emoji.

## Overview

VisualPicker works on iOS 18, macOS 15, tvOS 18, visionOS 2 and watchOS 11 or later and has no dependencies.

### Add the Package

Add the package with Swift Package Manager, use the repository and revision supplied for your build, and add its `VisualPicker` product to your target. In Xcode you can do this from *File > Add Package Dependencies…*.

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

The picker opens the grid with a navigation link, so it must be inside a `NavigationStack`. While nothing is selected, the row shows "None", translated into the languages your app supports. When the user taps an option, the picker sets the selection and closes the grid.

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
