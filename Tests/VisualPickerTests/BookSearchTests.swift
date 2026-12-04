import Foundation
import Testing
import VisualPicker

struct BookSearchTests {
   let german = Locale(identifier: "de")

   /// „Buch“ (book) used to find the sleep glyphs through the CLDR term „Buchstaben“ (letters).
   @Test
   func germanBookFindsOnlyBooks() {
      let results = VisualSet.SFSymbol.allCases.filtered(by: "Buch", locale: self.german)
      #expect(results == [.book, .bookCircle])
   }

   @Test
   func sleepGlyphsKeepTheirGermanTerms() {
      for symbol in [VisualSet.SFSymbol.sleep, .zzz] {
         #expect(symbol.matches(searchText: "Schlaf", locale: self.german))
         #expect(symbol.matches(searchText: "müde", locale: self.german))
      }
   }

   /// The circled book glyph shows an open book, so its terms describe an open book.
   @Test
   func circledBookIsAnOpenBook() {
      let terms = VisualSet.SFSymbol.bookCircle.searchTerms(for: self.german)
      #expect(terms.contains("offenes Buch"))
      #expect(terms.contains("geschlossenes Buch") == false)
      #expect(VisualSet.SFSymbol.bookCircle.searchTerms(for: Locale(identifier: "en")).contains("closed book") == false)
   }
}
