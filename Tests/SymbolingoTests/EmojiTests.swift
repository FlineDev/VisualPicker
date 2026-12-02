import Foundation
import Testing

@testable import Symbolingo

struct EmojiTests {
   /// Keeps the example in the documentation of `searchTerms` true.
   @Test
   func searchTermsMatchTheDocumentationExample() {
      #expect(Emoji.airplane.searchTerms == ["airplane", "vehicle", "transportation", "flight", "fly"])
   }

   @Test
   func everyEmojiHasSearchTerms() {
      #expect(Emoji.allCases.count == 1868)
      for emoji in Emoji.allCases {
         #expect(!emoji.searchTerms.isEmpty, "\(emoji) has no search terms")
      }
   }

   @Test
   func stringLiteralCreatesTheMatchingEmoji() {
      let medal: Emoji = "🥇"
      #expect(medal == .firstPlaceMedal)

      let unknown: Emoji = "not an emoji"
      #expect(unknown == .exclamationQuestionMark)
   }

   @Test
   func searchFindsEmojiByTheirTerms() {
      let english = Locale(identifier: "en")
      let results = Emoji.allCases.filtered(by: "rocket", locale: english)
      #expect(results.contains(.rocket))
      #expect(!results.contains(.airplane))
   }
}
