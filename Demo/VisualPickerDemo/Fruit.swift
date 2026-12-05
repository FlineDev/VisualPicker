// A custom option type: each fruit supplies a stable ID, a tile and the words people may search for.
import SwiftUI
import VisualPicker

struct Fruit: VisualPickerOption {
   let id: String
   let glyph: String
   let searchTerms: [String]

   var view: some View { Text(verbatim: self.glyph).font(.title) }

   static let all: [Fruit] = [
      Fruit(id: "apple", glyph: "🍎", searchTerms: ["apple", "red"]),
      Fruit(id: "banana", glyph: "🍌", searchTerms: ["banana", "yellow"]),
      Fruit(id: "pear", glyph: "🍐", searchTerms: ["pear", "green"]),
      Fruit(id: "cherries", glyph: "🍒", searchTerms: ["cherries", "red"]),
      Fruit(id: "grapes", glyph: "🍇", searchTerms: ["grapes", "purple"]),
      Fruit(id: "lemon", glyph: "🍋", searchTerms: ["lemon", "yellow", "sour"]),
   ]
}
