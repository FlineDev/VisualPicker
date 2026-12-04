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

   @Test
   func gridScrollsToTheSelectionWhenItShowsIt() {
      typealias Picker = VisualPicker<VisualSet.SFSymbol>
      let options: [VisualSet.SFSymbol] = [.airplane, .book, .alarm]

      #expect(Picker.initialScrollTarget(in: options, selection: .alarm) == VisualSet.SFSymbol.alarm.id)
      #expect(Picker.initialScrollTarget(in: options, selection: nil) == nil)
      #expect(Picker.initialScrollTarget(in: [.airplane], selection: .alarm) == nil)
   }

   /// An app font around the picker never resizes catalog options in the grid, so they fit the fixed columns.
   @MainActor
   @Test
   func gridKeepsCatalogOptionsAtTitle3UnderAnAppFont() throws {
      let symbolCell = PickerGridCell(option: VisualSet.SFSymbol.book, isSelected: false) {}
      let plainSymbol = try #require(renderedSize(of: symbolCell))
      let symbolUnderAppFont = try #require(renderedSize(of: symbolCell.font(.system(size: 40))))
      #expect(symbolUnderAppFont == plainSymbol)

      let emojiCell = PickerGridCell(option: VisualSet.Emoji.airplane, isSelected: false) {}
      let plainEmoji = try #require(renderedSize(of: emojiCell))
      let emojiUnderAppFont = try #require(renderedSize(of: emojiCell.font(.system(size: 40))))
      #expect(emojiUnderAppFont == plainEmoji)
   }

   /// Custom options keep following the app font in the grid.
   @MainActor
   @Test
   func gridLetsCustomOptionsFollowTheAppFont() throws {
      let cell = PickerGridCell(option: TextOption(), isSelected: false) {}
      let plain = try #require(renderedSize(of: cell))
      let underAppFont = try #require(renderedSize(of: cell.font(.system(size: 40))))
      #expect(underAppFont.height > plain.height)
   }

   @MainActor
   @Test
   func gridCellDrawsTheSelectionMarker() throws {
      let selected = try #require(renderedPixels(of: PickerGridCell(option: VisualSet.SFSymbol.book, isSelected: true) {}))
      let unselected = try #require(renderedPixels(of: PickerGridCell(option: VisualSet.SFSymbol.book, isSelected: false) {}))
      #expect(selected != unselected)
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

/// A custom option that shows text in the environment font.
private struct TextOption: VisualPickerOption {
   let id = "text"
   let searchTerms = ["text"]

   var view: some View {
      Text(verbatim: "Aa")
   }
}

@MainActor
private func renderedSize(of view: some View) -> CGSize? {
   let renderer = ImageRenderer(content: view)
   renderer.scale = 1
   guard let image = renderer.cgImage else { return nil }
   return CGSize(width: image.width, height: image.height)
}
