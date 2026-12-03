import Foundation
import Testing

@testable import VisualPicker

struct SFSymbolTests {
   /// Keeps the example in the documentation of `searchTerms` true.
   @Test
   func searchTermsMatchTheDocumentationExample() {
      #expect(VisualSet.SFSymbol.airplane.searchTerms == ["flight", "travel", "plane", "transportation", "journey"])
   }

   @Test
   func everySymbolHasSearchTerms() {
      #expect(VisualSet.SFSymbol.allCases.count == 238)
      for symbol in VisualSet.SFSymbol.allCases {
         #expect(!symbol.searchTerms.isEmpty, "\(symbol) has no search terms")
      }
   }

   @Test
   func searchFindsSymbolsByTheirTerms() {
      let english = Locale(identifier: "en")
      #expect(VisualSet.SFSymbol.airplane.matches(searchText: "trav pla", locale: english))
      #expect(!VisualSet.SFSymbol.airplane.matches(searchText: "boat", locale: english))
      #expect(VisualSet.SFSymbol.allCases.filtered(by: "weather", locale: english).contains(.cloudRain))
   }

   @Test
   func searchTermsForALocaleStartWithTheEnglishTerms() {
      let symbol = VisualSet.SFSymbol.alarm
      #expect(symbol.searchTerms(for: Locale(identifier: "de")).starts(with: symbol.searchTerms))
   }
}
