import Foundation
import SwiftUI
import Testing

@testable import Symbolingo

struct SearchTests {
   struct Fruit: SearchableOption {
      let id: String
      let searchTerms: [String]
      var localizedTerms: [String: [String]] = [:]

      var view: some View {
         Text(verbatim: self.id)
      }

      func searchTerms(for locale: Locale) -> [String] {
         self.searchTerms + (self.localizedTerms[locale.language.languageCode?.identifier ?? ""] ?? [])
      }
   }

   let english = Locale(identifier: "en")
   let apple = Fruit(id: "🍎", searchTerms: ["apple", "red", "fruit"], localizedTerms: ["de": ["Apfel"]])
   let cafe = Fruit(id: "☕", searchTerms: ["Café", "drink"])

   @Test(arguments: ["", " ", "\n\t "])
   func `blank search text matches everything`(searchText: String) {
      #expect(self.apple.matches(searchText: searchText, locale: self.english))
   }

   @Test
   func `word prefix matches`() {
      #expect(self.apple.matches(searchText: "app", locale: self.english))
      #expect(self.apple.matches(searchText: "fruit", locale: self.english))
      #expect(!self.apple.matches(searchText: "pple", locale: self.english))
   }

   @Test
   func `every word must match`() {
      #expect(self.apple.matches(searchText: "red app", locale: self.english))
      #expect(!self.apple.matches(searchText: "red banana", locale: self.english))
   }

   @Test
   func `case diacritics and width are ignored`() {
      #expect(self.cafe.matches(searchText: "CAFE", locale: self.english))
      #expect(self.cafe.matches(searchText: "café", locale: self.english))
      #expect(self.cafe.matches(searchText: "ｃａｆｅ", locale: self.english))
   }

   @Test
   func `english terms with capital I are found in turkish`() {
      let turkish = Locale(identifier: "tr")
      let ufo = Fruit(id: "🛸", searchTerms: ["UFO", "Ice"])
      #expect(ufo.matches(searchText: "ice", locale: turkish))
      #expect(ufo.matches(searchText: "ICE", locale: turkish))
      #expect(ufo.matches(searchText: "ufo", locale: turkish))
   }

   @Test
   func `extra spaces between words are ignored`() {
      #expect(self.apple.matches(searchText: "  red   apple ", locale: self.english))
   }

   @Test
   func `locale specific terms are searched`() {
      #expect(self.apple.matches(searchText: "apf", locale: Locale(identifier: "de")))
      #expect(!self.apple.matches(searchText: "apf", locale: self.english))
   }

   @Test
   func `filtered keeps order and matching options`() {
      let results = [self.cafe, self.apple].filtered(by: "r", locale: self.english)
      #expect(results.map(\.id) == ["🍎"])
      #expect([self.cafe, self.apple].filtered(by: "", locale: self.english).map(\.id) == ["☕", "🍎"])
   }

   @Test
   func `custom options keep prefix matching`() {
      let cat = Fruit(id: "猫", searchTerms: ["黒猫", "ネコ"])
      let japanese = Locale(identifier: "ja")
      #expect(cat.matches(searchText: "黒", locale: japanese))
      #expect(cat.matches(searchText: "猫", locale: japanese) == false)
      #expect(cat.matches(searchText: "ねこ", locale: japanese) == false)
   }
}
