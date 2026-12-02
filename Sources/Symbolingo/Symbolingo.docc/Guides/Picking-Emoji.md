# Picking Emoji

Let users choose an emoji right inside a form, on every platform.

@Metadata {
   @PageImage(purpose: icon, source: "Symbolingo")
}

## Overview

The emoji keyboard is not available everywhere: there is none on tvOS and watchOS, and on other platforms users have to know how to open it inside a text field. ``Emoji`` holds 1,868 emoji with their names and related words, ready for a ``SearchableGridPicker``:

```swift
SearchableGridPicker(title: "Emoji", options: Emoji.allCases, selection: self.$emoji)
```

![The emoji picker: a grid of all emoji, then a search for "Car" that shows vehicles.](EmojiSearch)

### The Emoji

The cases cover smileys, people, animals, food, travel, activities, objects, symbols and flags. The raw value of each case is the emoji itself:

```swift
Emoji.rocket.rawValue  // "🚀"
Emoji.allCases.count   // 1868
```

You can also create an emoji from a string literal. An unknown string becomes ``Emoji/exclamationQuestionMark`` (⁉️), so a typo shows up right away:

```swift
let medal: Emoji = "🥇"       // .firstPlaceMedal
let unknown: Emoji = "hello"  // .exclamationQuestionMark
```

To check a string without that fallback, use the failable initializer: `Emoji(rawValue: "🥇")` returns `nil` for an unknown string.

### Search Terms

Each emoji has its name split into words plus related words, so "happy" finds the smiling faces and "car" finds the vehicles:

```swift
Emoji.grinningFace.searchTerms  // ["grinning", "face", "face", "smile", "happy", "joy", ":D", "grin"]
```

### Showing an Emoji

``Emoji/view`` shows the emoji as text in the `title3` font, the size the grid uses. Elsewhere, use the raw value in a `Text` with any font you like:

```swift
Text(emoji.rawValue)
   .font(.system(size: 48))
```

### Storing an Emoji

``Emoji`` is `Codable`, `Hashable` and `Sendable`. It encodes as the emoji character, so a stored value stays readable in JSON and databases.
