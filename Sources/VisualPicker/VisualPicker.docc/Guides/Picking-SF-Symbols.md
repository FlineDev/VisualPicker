# Picking SF Symbols

Let users choose from a curated set of SF Symbols, found by what they mean.

## Overview

SF Symbols has thousands of symbols with technical names like `cloud.heavyrain` or `bubble.middle.bottom`. Users don't know these names, and most of the symbols are variants they never need. ``VisualSet/SFSymbol`` holds 238 commonly used symbols, each with search terms that describe its meaning.

### The Symbols

The cases cover common topics: arrows, communication, documents, health, money, nature, people, sports, transport, weather and more. The raw value of each case is the SF Symbol name:

```swift
VisualSet.SFSymbol.cloudRain.rawValue  // "cloud.rain"
VisualSet.SFSymbol.allCases.count      // 238
```

Use `.sfSymbols` to offer the entire catalog:

```swift
VisualPicker(title: "Symbol", options: .sfSymbols, selection: self.$symbol)
```

Pass an array when you want a smaller list:

```swift
let habitSymbols: [VisualSet.SFSymbol] = [.bedDouble, .book, .brain, .figureWalk, .heart, .leaf, .pills]

VisualPicker(title: "Symbol", options: habitSymbols, selection: self.$symbol)
```

### Search Terms

Each symbol has a few English search terms about its meaning, so "weather" finds the clouds, the umbrella and the tornado, and "money" finds the wallet:

```swift
VisualSet.SFSymbol.airplane.searchTerms  // ["flight", "travel", "plane", "transportation", "journey"]
VisualSet.SFSymbol.allCases.filtered(by: "weather")  // [.cloud, .cloudDrizzle, .cloudFog, …, .umbrella, .wind]
```

### Showing a Symbol

``VisualSet/SFSymbol/view`` shows the symbol as an image in the font of the environment, or in `title3` when the environment sets no font. Apply `.font(_:)` to change its size. A ``VisualPicker`` row follows the app font too; its grid always shows catalog options in `title3`, so an app font never resizes or clips them. With larger Dynamic Type sizes the glyphs and the grid columns grow together, so fewer columns fit. You can also use the raw value with `Image(systemName:)` or `Label(_:systemImage:)`:

```swift
Image(systemName: symbol.rawValue)
   .font(.largeTitle)
   .foregroundStyle(.tint)
```

### Storing a Symbol

``VisualSet/SFSymbol`` is `Codable`, `Hashable` and `Sendable`. It encodes as its symbol name, so a stored value stays readable and keeps working when new cases are added.
