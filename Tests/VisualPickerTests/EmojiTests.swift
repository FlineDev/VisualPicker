import Foundation
import Testing

@testable import VisualPicker

struct EmojiTests {
   /// Keeps the example in the documentation of `searchTerms` true.
   @Test
   func searchTermsMatchTheDocumentationExample() {
      #expect(VisualSet.Emoji.airplane.searchTerms == ["airplane", "vehicle", "transportation", "flight", "fly"])
   }

   @Test
   func everyEmojiHasSearchTerms() {
      #expect(VisualSet.Emoji.allCases.count == 1868)
      for emoji in VisualSet.Emoji.allCases {
         #expect(!emoji.searchTerms.isEmpty, "\(emoji) has no search terms")
      }
   }

   @Test
   func stringLiteralCreatesTheMatchingEmoji() {
      let medal: VisualSet.Emoji = "🥇"
      #expect(medal == .firstPlaceMedal)

      let unknown: VisualSet.Emoji = "not an emoji"
      #expect(unknown == .exclamationQuestionMark)
   }

   @Test
   func searchFindsEmojiByTheirTerms() {
      let english = Locale(identifier: "en")
      let results = VisualSet.Emoji.allCases.filtered(by: "rocket", locale: english)
      #expect(results.contains(.rocket))
      #expect(!results.contains(.airplane))
   }
}
