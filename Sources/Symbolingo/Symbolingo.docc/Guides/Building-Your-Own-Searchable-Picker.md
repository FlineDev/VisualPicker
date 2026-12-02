# Building Your Own Searchable Picker

Make any type searchable and show it in a ``SearchableGridPicker``.

@Metadata {
   @PageImage(purpose: icon, source: "Symbolingo")
}

## Overview

``SFSymbol`` and ``Emoji`` are just two types that conform to ``SearchableOption``. Your own types can conform too, for example your app's custom icons, colors, stickers or avatars.

### Conform to SearchableOption

A searchable option needs three things:
- an `id`, because the protocol inherits from `Identifiable`
- a `view` that the grid shows for the option
- the `searchTerms` that the search matches against

```swift
struct AppIcon: SearchableOption {
   let id: String          // the name of the image in the asset catalog
   let searchTerms: [String]

   var view: some View {
      Image(self.id)
         .resizable()
         .frame(width: 44, height: 44)
         .clipShape(.rect(cornerRadius: 10))
   }
}

extension AppIcon {
   static let all: [AppIcon] = [
      AppIcon(id: "IconClassic", searchTerms: ["classic", "default", "blue"]),
      AppIcon(id: "IconDark", searchTerms: ["dark", "night", "black"]),
      AppIcon(id: "IconRetro", searchTerms: ["retro", "pixel", "old"]),
   ]
}
```

Then pass your options to the picker:

```swift
struct IconSettings: View {
   @State private var icon: AppIcon?

   var body: some View {
      NavigationStack {
         Form {
            SearchableGridPicker(title: "App Icon", options: AppIcon.all, selection: self.$icon)
         }
      }
   }
}
```

### Choose Good Search Terms

The search matches the start of each term, so short and common words work best:
- Describe what the option means, not only what it shows: "favorite" and "rating" for a star.
- Add the words people use for it in everyday language, also synonyms: "trash", "delete" and "bin".
- Write each word as its own term: `["red", "heart"]` finds "red heart" and "heart", `["red heart"]` only finds searches that start with "red".

To add search terms in other languages, implement ``SearchableOption/searchTerms(for:)``, see <doc:Localized-Search>.

### Use the Search Without the Picker

Every ``SearchableOption`` can be searched with `matches(searchText:locale:)`, and every list of them with `filtered(by:locale:)`. This lets you build your own interface, for example a `List` with a search field:

```swift
struct IconList: View {
   @State private var searchText = ""
   @Environment(\.locale) private var locale

   var body: some View {
      List(AppIcon.all.filtered(by: self.searchText, locale: self.locale)) { icon in
         icon.view
      }
      .searchable(text: self.$searchText)
   }
}
```
