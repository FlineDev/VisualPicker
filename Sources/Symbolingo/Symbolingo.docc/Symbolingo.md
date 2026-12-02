# ``Symbolingo``

Search SF Symbols and emoji in every language your app speaks.

## Overview

Symbolingo lets users pick an SF Symbol or an emoji by searching for it. It comes with two ready-made sets of options, ``SFSymbol`` and ``Emoji``, and a ``SearchableGridPicker`` that shows them in a searchable grid.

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

The picker opens its grid with a navigation link, so place it inside a `NavigationStack`.

### How the search works

The search text is split into words. An option matches when every word is the start of one of its search terms, so "trav pla" finds the airplane symbol. Case, diacritics and character width do not matter, so "cafe" also finds "Café".

You can use the same search without the picker, for example in your own list:

```swift
let results = SFSymbol.allCases.filtered(by: "weather")
```

### Your own options

Conform any type to ``SearchableOption`` to show it in a ``SearchableGridPicker``. Provide a view and the search terms. To add terms in other languages, implement ``SearchableOption/searchTerms(for:)``.

## Topics

### Picking an Option

- ``SearchableGridPicker``
- ``SearchableOption``

### Built-in Options

- ``SFSymbol``
- ``Emoji``
