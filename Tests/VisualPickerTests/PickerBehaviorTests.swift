import SwiftUI
import Testing

@testable import VisualPicker

struct PickerBehaviorTests {
   @Test
   func openingStartsWithAnEmptySearch() {
      var presentation = PickerPresentation()
      presentation.open()
      presentation.searchText = "pfeil kreis"
      presentation.close()

      presentation.open()

      #expect(presentation.isPresented)
      #expect(presentation.searchText.isEmpty)
   }

   @Test
   func gridMarksOnlyTheSelectedOption() {
      typealias Picker = VisualPicker<VisualSet.SFSymbol>

      #expect(Picker.isSelected(.airplane, selection: .airplane))
      #expect(Picker.isSelected(.book, selection: .airplane) == false)
      #expect(Picker.isSelected(.airplane, selection: nil) == false)
   }

   /// The consumer's font reaches catalog options, as it reaches custom options.
   @MainActor
   @Test
   func catalogOptionsFollowTheEnvironmentFont() throws {
      let defaultSymbol = try #require(renderedSize(of: VisualSet.SFSymbol.book.view))
      let largeSymbol = try #require(renderedSize(of: VisualSet.SFSymbol.book.view.font(.system(size: 96))))
      #expect(largeSymbol.height > defaultSymbol.height * 2)

      let defaultEmoji = try #require(renderedSize(of: VisualSet.Emoji.airplane.view))
      let largeEmoji = try #require(renderedSize(of: VisualSet.Emoji.airplane.view.font(.system(size: 64))))
      #expect(largeEmoji.height > defaultEmoji.height * 2)
   }

   /// Without a font from the environment, catalog options keep the large default size of the grid.
   @MainActor
   @Test
   func catalogOptionsUseTitle3WithoutAnEnvironmentFont() throws {
      let symbol = try #require(renderedSize(of: VisualSet.SFSymbol.book.view))
      let title3 = try #require(renderedSize(of: Image(systemName: "book").font(.title3)))
      #expect(symbol == title3)
   }
}

@MainActor
private func renderedSize(of view: some View) -> CGSize? {
   let renderer = ImageRenderer(content: view)
   renderer.scale = 1
   guard let image = renderer.cgImage else { return nil }
   return CGSize(width: image.width, height: image.height)
}
