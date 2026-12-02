import Foundation
import Testing

@testable import Symbolingo

struct SFSymbolTests {
   /// Keeps the example in the documentation of `searchTerms` true.
   @Test
   func searchTermsMatchTheDocumentationExample() {
      #expect(SFSymbol.airplane.searchTerms == ["flight", "travel", "plane", "transportation", "journey"])
   }

   @Test
   func everySymbolHasSearchTerms() {
      #expect(SFSymbol.allCases.count == 238)
      for symbol in SFSymbol.allCases {
         #expect(!symbol.searchTerms.isEmpty, "\(symbol) has no search terms")
      }
   }

   @Test
   func searchFindsSymbolsByTheirTerms() {
      let english = Locale(identifier: "en")
      #expect(SFSymbol.airplane.matches(searchText: "trav pla", locale: english))
      #expect(!SFSymbol.airplane.matches(searchText: "boat", locale: english))
      #expect(SFSymbol.allCases.filtered(by: "weather", locale: english).contains(.cloudRain))
   }

   @Test
   func searchTermsForALocaleStartWithTheEnglishTerms() {
      let symbol = SFSymbol.alarm
      #expect(symbol.searchTerms(for: Locale(identifier: "de")).starts(with: symbol.searchTerms))
   }
}
