# ``Symbolingo``

Let users pick SF Symbols and emoji by searching for what they mean.

@Metadata {
   @PageImage(purpose: icon, source: "Symbolingo")
}

## Overview

Many apps let users give a category, a list or a habit its own icon. Building that picker is more work than it looks:
- SF Symbols have technical names like `cloud.heavyrain`, which users never type
- An emoji keyboard is not available on every platform, and not inside a form
- Users search in their own language, not in English

Symbolingo gives you a ready-made picker for SwiftUI, two curated sets of options with search terms, and a search that ignores case, accents and character width. The built-in search terms are English for now, and the search is ready for terms in more languages. It has no dependencies.

```swift
SearchableGridPicker(title: "Symbol", options: SFSymbol.allCases, selection: self.$symbol)
```

## Guides

@Links(visualStyle: detailedGrid) {
   - <doc:Getting-Started>
   - <doc:Picking-SF-Symbols>
   - <doc:Picking-Emoji>
   - <doc:Localized-Search>
   - <doc:Building-Your-Own-Searchable-Picker>
}

## Topics

### Essentials

- <doc:Getting-Started>
- ``SearchableGridPicker``

### Built-in Options

- <doc:Picking-SF-Symbols>
- <doc:Picking-Emoji>
- ``SFSymbol``
- ``Emoji``

### Searching

- <doc:Localized-Search>
- <doc:Building-Your-Own-Searchable-Picker>
- ``SearchableOption``
