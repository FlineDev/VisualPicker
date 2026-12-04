# Picking Emoji

Let users choose an emoji right inside a form, on every platform.

## Overview

The emoji keyboard is not available everywhere: there is none on tvOS, and on other platforms users have to know how to open it inside a text field. ``VisualSet/Emoji`` holds 1,868 emoji with their names and related words, ready for a ``/VisualPicker/VisualPicker``:

```swift
VisualPicker(title: "Emoji", options: .emoji, selection: self.$emoji)
```

### The Emoji

The cases cover smileys, people, animals, food, travel, activities, objects, symbols and flags. The raw value of each case is the emoji itself:

```swift
VisualSet.Emoji.rocket.rawValue  // "🚀"
VisualSet.Emoji.allCases.count   // 1868
```

You can also create an emoji from a string literal. An unknown string becomes ``VisualSet/Emoji/exclamationQuestionMark`` (⁉️), so a typo shows up right away:

```swift
let medal: VisualSet.Emoji = "🥇"       // .firstPlaceMedal
let unknown: VisualSet.Emoji = "hello"  // .exclamationQuestionMark
```

To check a string without that fallback, use the failable initializer: `VisualSet.Emoji(rawValue: "🥇")` returns `nil` for an unknown string.

### Search Terms

Each emoji has its name split into words plus related words, so "happy" finds the smiling faces and "car" finds the vehicles:

```swift
VisualSet.Emoji.grinningFace.searchTerms  // ["grinning", "face", "face", "smile", "happy", "joy", ":D", "grin"]
```

### Showing an Emoji

``VisualSet/Emoji/view`` shows the emoji as text in the font of the environment, or in `title3` when the environment sets no font. Apply `.font(_:)` to change its size. A ``VisualPicker`` row follows the app font too; its grid always shows catalog options in `title3`, so an app font never resizes or clips them. With larger Dynamic Type sizes the glyphs and the grid columns grow together, so fewer columns fit. You can also use the raw value in a `Text`:

```swift
Text(emoji.rawValue)
   .font(.system(size: 48))
```

### Storing an Emoji

``VisualSet/Emoji`` is `Codable`, `Hashable` and `Sendable`. It encodes as the emoji character, so a stored value stays readable in JSON and databases.
