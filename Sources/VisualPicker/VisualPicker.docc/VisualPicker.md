# ``VisualPicker``

Choose one visual item from a collection by searching descriptive keywords.

## Overview

VisualPicker provides a searchable SwiftUI grid for app icons, avatars, media thumbnails, and other visual choices. Its bundled catalogs include localized terms for SF Symbols and emoji. Custom options supply their own tiles and keywords. The package has no external dependencies.

```swift
VisualPicker(title: "Symbol", options: .sfSymbols, selection: self.$symbol)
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
- ``/VisualPicker/VisualPicker``

### Built-in Options

- <doc:Picking-SF-Symbols>
- <doc:Picking-Emoji>
- ``VisualSet``
- ``VisualSet/Options``
- ``VisualSet/SFSymbol``
- ``VisualSet/Emoji``

### Searching

- <doc:Localized-Search>
- <doc:Building-Your-Own-Searchable-Picker>
- ``VisualPickerOption``
