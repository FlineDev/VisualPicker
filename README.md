<img src="https://raw.githubusercontent.com/FlineDev/VisualPicker/main/Images/VisualPicker.png" width="256" />

[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2FFlineDev%2FVisualPicker%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/FlineDev/VisualPicker)

# VisualPicker

Let people choose one visual item by searching the words they use to describe it. VisualPicker supplies a searchable SwiftUI grid for collections such as app icons, avatars, and media thumbnails. Use the bundled SF Symbols and emoji or provide your own tiles and keywords.

<p>
  <img src="https://raw.githubusercontent.com/FlineDev/VisualPicker/main/Images/SFSymbolPicker.gif" width="49%" alt="Picking an SF Symbol: the search pie finds the pie chart, an unknown word shows no results, the chosen symbol appears in the form and is marked when the grid opens again" />
  <img src="https://raw.githubusercontent.com/FlineDev/VisualPicker/main/Images/EmojiPicker.gif" width="49%" alt="Picking an emoji: the search space finds the rocket, an unknown word shows no results, the chosen emoji appears in the form, and the grid opens again scrolled to the marked rocket" />
</p>

## Screenshots

The grid follows the system appearance. Here the search `arrow` narrows it to the matching symbols:

<p>
  <img src="https://raw.githubusercontent.com/FlineDev/VisualPicker/main/Images/GridLight.webp" width="32%" alt="The SF Symbols grid in light mode" />
  <img src="https://raw.githubusercontent.com/FlineDev/VisualPicker/main/Images/GridDark.webp" width="32%" alt="The SF Symbols grid in dark mode" />
</p>
<p>
  <img src="https://raw.githubusercontent.com/FlineDev/VisualPicker/main/Images/SearchLight.webp" width="32%" alt="The search arrow narrows the grid to matching symbols, mostly arrows, light mode" />
  <img src="https://raw.githubusercontent.com/FlineDev/VisualPicker/main/Images/SearchDark.webp" width="32%" alt="The search arrow narrows the grid to matching symbols, mostly arrows, dark mode" />
</p>

## Getting Started

Add [VisualPicker](https://github.com/FlineDev/VisualPicker) as a Swift package. Add the `VisualPicker` product from the `visualpicker` package to your target. Place the picker inside a `NavigationStack`:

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

Tapping a row opens the grid with the search field already visible. Picking a tile updates the optional selection and returns to the form. When the grid opens again, it marks the current selection. Clearing the search restores the full collection.

To try it first, open `Demo/VisualPickerDemo.xcodeproj` and run the demo app. It shows the symbol, emoji and a custom fruit picker.

The package has no external dependencies. It requires Swift 6.4 and supports iOS 18, macOS 15, tvOS 18, visionOS 2, and watchOS 11 or later.

## Built-in Catalogs

The package includes 238 SF Symbols, 1,868 emoji, and search keywords for 46 languages (55 locales including regional variants), the system languages of iOS. Search uses the SwiftUI environment locale and includes English terms. For example, `pie` finds the pie chart and `rocket` finds 🚀. People can search with their own words in each of these languages.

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

Learn how to make the most of VisualPicker by reading the guides inside the documentation:

[📖 Open VisualPicker Documentation](https://swiftpackageindex.com/FlineDev/VisualPicker/documentation/visualpicker)

The same guides live in this repository as [DocC articles](Sources/VisualPicker/VisualPicker.docc/Guides). They cover setup, the catalogs, localized search, and custom options. See the [keyword generator](Tools/KeywordGenerator/README.md) to update the bundled search terms.

## License

VisualPicker is available under the [MIT license](LICENSE). The bundled keyword data includes [Unicode's license](Sources/VisualPicker/Keywords/UnicodeLicense.txt).


## Showcase

I created this library for my own Indie apps (download & rate them to show your appreciation):

<table>
  <tr>
    <th>App Icon</th>
    <th>App Name & Description</th>
    <th>Supported Platforms</th>
  </tr>
  <tr>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6476773066?pt=549314&ct=github.com&mt=8">
        <img src="https://raw.githubusercontent.com/FlineDev/HandySwiftUI/main/Images/Apps/TranslateKit.webp" width="64" />
      </a>
    </td>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6476773066?pt=549314&ct=github.com&mt=8">
        <strong>TranslateKit: App Localization</strong>
      </a>
      <br />
      AI-powered app localization with unmatched accuracy. Fast & easy: AI & proofreading, 125+ languages, market insights. Budget-friendly, free to try.
    </td>
    <td>Mac</td>
  </tr>
  <tr>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6502914189?pt=549314&ct=github.com&mt=8">
        <img src="https://raw.githubusercontent.com/FlineDev/HandySwiftUI/main/Images/Apps/FreemiumKit.webp" width="64" />
      </a>
    </td>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6502914189?pt=549314&ct=github.com&mt=8">
        <strong>FreemiumKit: In-App Purchases for Indies</strong>
      </a>
      <br />
      Simple In-App Purchases and Subscriptions: Automation, Paywalls, A/B Testing, Live Notifications, PPP, and more.
    </td>
    <td>iPhone, iPad, Mac, Vision</td>
  </tr>
  <tr>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6587583340?pt=549314&ct=github.com&mt=8">
        <img src="https://raw.githubusercontent.com/FlineDev/HandySwiftUI/main/Images/Apps/PleydiaOrganizer.webp" width="64" />
      </a>
    </td>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6587583340?pt=549314&ct=github.com&mt=8">
        <strong>Pleydia Organizer: Movie & Series Renamer</strong>
      </a>
      <br />
      Simple, fast, and smart media management for your Movie, TV Show and Anime collection.
    </td>
    <td>Mac</td>
  </tr>
  <tr>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6472669260?pt=549314&ct=github.com&mt=8">
        <img src="https://raw.githubusercontent.com/FlineDev/HandySwiftUI/main/Images/Apps/CrossCraft.webp" width="64" />
      </a>
    </td>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6472669260?pt=549314&ct=github.com&mt=8">
        <strong>CrossCraft: Custom Crosswords</strong>
      </a>
      <br />
      Create themed & personalized crosswords. Solve them yourself or share them to challenge others.
    </td>
    <td>iPhone, iPad, Mac, Vision</td>
  </tr>
  <tr>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6477829138?pt=549314&ct=github.com&mt=8">
        <img src="https://raw.githubusercontent.com/FlineDev/HandySwiftUI/main/Images/Apps/FocusBeats.webp" width="64" />
      </a>
    </td>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6477829138?pt=549314&ct=github.com&mt=8">
        <strong>FocusBeats: Pomodoro + Music</strong>
      </a>
      <br />
      Deep Focus with proven Pomodoro method & select Apple Music playlists & themes. Automatically pauses music during breaks.
    </td>
    <td>iPhone, iPad, Mac, Vision</td>
  </tr>
  <tr>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6759965691?pt=549314&ct=github.com&mt=8">
        <img src="https://raw.githubusercontent.com/FlineDev/HandySwiftUI/main/Images/Apps/ImmersiveTokyo.webp" width="64" />
      </a>
    </td>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6759965691?pt=549314&ct=github.com&mt=8">
        <strong>Immersive Tokyo: Japan in 3D, Street by Street</strong>
      </a>
      <br />
      Walk the streets of four Tokyo districts in 180° 3D video. Look around, choose where to go next & learn what you see.
    </td>
    <td>Vision</td>
  </tr>
  <tr>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6478062053?pt=549314&ct=github.com&mt=8">
        <img src="https://raw.githubusercontent.com/FlineDev/HandySwiftUI/main/Images/Apps/Posters.webp" width="64" />
      </a>
    </td>
    <td>
      <a href="https://apps.apple.com/app/apple-store/id6478062053?pt=549314&ct=github.com&mt=8">
        <strong>Posters: Discover Movies at Home</strong>
      </a>
      <br />
      Auto-updating & interactive posters for your home with trailers, showtimes, and links to streaming services.
    </td>
    <td>Vision</td>
  </tr>
</table>
