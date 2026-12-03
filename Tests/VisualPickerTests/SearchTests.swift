import Foundation
import SwiftUI
import Testing

@testable import VisualPicker

struct SearchTests {
   struct Fruit: VisualPickerOption {
      let id: String
      let searchTerms: [String]
      var localizedTerms: [String: [String]] = [:]

      var view: some View { Text(verbatim: self.id) }

      func searchTerms(for locale: Locale) -> [String] {
         self.searchTerms + (self.localizedTerms[locale.language.languageCode?.identifier ?? ""] ?? [])
      }
   }

   let english = Locale(identifier: "en")
   let apple = Fruit(id: "🍎", searchTerms: ["apple", "red", "fruit"], localizedTerms: ["de": ["Apfel"]])
   let cafe = Fruit(id: "☕", searchTerms: ["Café", "drink"])

   @Test(arguments: ["", " ", "\n\t "])
   func blankSearchTextMatchesEverything(searchText: String) {
      #expect(self.apple.matches(searchText: searchText, locale: self.english))
   }

   @Test
   func wordPrefixMatches() {
      #expect(self.apple.matches(searchText: "app", locale: self.english))
      #expect(self.apple.matches(searchText: "fruit", locale: self.english))
      #expect(!self.apple.matches(searchText: "pple", locale: self.english))
   }

   @Test
   func everyWordMustMatch() {
      #expect(self.apple.matches(searchText: "red app", locale: self.english))
      #expect(!self.apple.matches(searchText: "red banana", locale: self.english))
   }

   @Test
   func caseDiacriticsAndWidthAreIgnored() {
      #expect(self.cafe.matches(searchText: "CAFE", locale: self.english))
      #expect(self.cafe.matches(searchText: "café", locale: self.english))
      #expect(self.cafe.matches(searchText: "ｃａｆｅ", locale: self.english))
   }

   @Test
   func englishTermsWithCapitalIAreFoundInTurkish() {
      let turkish = Locale(identifier: "tr")
      let ufo = Fruit(id: "🛸", searchTerms: ["UFO", "Ice"])
      #expect(ufo.matches(searchText: "ice", locale: turkish))
      #expect(ufo.matches(searchText: "ICE", locale: turkish))
      #expect(ufo.matches(searchText: "ufo", locale: turkish))
   }

   @Test
   func extraSpacesBetweenWordsAreIgnored() {
      #expect(self.apple.matches(searchText: "  red   apple ", locale: self.english))
   }

   @Test
   func localeSpecificTermsAreSearched() {
      #expect(self.apple.matches(searchText: "apf", locale: Locale(identifier: "de")))
      #expect(!self.apple.matches(searchText: "apf", locale: self.english))
   }

   @Test
   func filteredKeepsOrderAndMatchingOptions() {
      let results = [self.cafe, self.apple].filtered(by: "r", locale: self.english)
      #expect(results.map(\.id) == ["🍎"])
      #expect([self.cafe, self.apple].filtered(by: "", locale: self.english).map(\.id) == ["☕", "🍎"])
   }

   @Test
   func customOptionsKeepPrefixMatching() {
      let cat = Fruit(id: "猫", searchTerms: ["黒猫", "ネコ"])
      let japanese = Locale(identifier: "ja")
      #expect(cat.matches(searchText: "黒", locale: japanese))
      #expect(cat.matches(searchText: "猫", locale: japanese) == false)
      #expect(cat.matches(searchText: "ねこ", locale: japanese) == false)
   }
}
