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
      typealias Grid = PickerGrid<VisualSet.SFSymbol>
      let options: [VisualSet.SFSymbol] = [.airplane, .book, .alarm]

      #expect(Grid.initialScrollTarget(in: options, selection: .alarm) == VisualSet.SFSymbol.alarm.id)
      #expect(Grid.initialScrollTarget(in: options, selection: nil) == nil)
      #expect(Grid.initialScrollTarget(in: [.airplane], selection: .alarm) == nil)
   }

   /// The grid's scroll position starts at the selection, so the lazy grid lays out the selection's rows first.
   @Test
   func gridOpensPositionedAtTheSelection() throws {
      typealias Grid = PickerGrid<VisualSet.SFSymbol>
      let options = VisualSet.SFSymbol.allCases
      let last = try #require(options.last)

      #expect(Grid.initialPosition(in: options, selection: last).viewID(type: PickerScrollID.self) == PickerScrollID(last.id))
      #expect(Grid.initialPosition(in: options, selection: nil).viewID == nil)
      #expect(Grid.initialPosition(in: [.airplane], selection: last).viewID == nil)
   }

   /// Without a selection the grid starts at its natural top-leading offset. A programmatic scroll to the top edge,
   /// combined with the centre anchor of the grid's scroll position, shifted the grid 10 pt to the left.
   @Test
   func gridWithoutSelectionStartsUnscrolled() {
      typealias Grid = PickerGrid<VisualSet.SFSymbol>
      let position = Grid.initialPosition(in: VisualSet.SFSymbol.allCases, selection: nil)

      #expect(position.edge == nil)
      #expect(position.point == nil)
      #expect(position.viewID == nil)
   }

   /// Larger text gives wider columns, so fewer of them fit on the screen.
   @Test
   func gridColumnsGrowWithTheTextSize() {
      let standard = PickerGridLayout.minimumColumnWidth(glyphSize: PickerGridLayout.title3PointSize)
      let largest = PickerGridLayout.minimumColumnWidth(glyphSize: PickerGridLayout.title3PointSize * 2.75)

      #expect(standard >= PickerGridLayout.baseColumnWidth)
      #expect(largest > standard * 2)
   }

   /// Catalog cells share one height, so the lazy grid can place rows it has not laid out yet exactly. That height
   /// holds every option: a few tall symbols may reach into the padding, but at most half of it.
   @MainActor
   @Test
   func catalogCellsShareOneHeight() throws {
      let height = PickerGridLayout.cellHeight(glyphSize: PickerGridLayout.title3PointSize)
      let symbols: [VisualSet.SFSymbol] = [.airplane, .hands, .person3, .wrench]
      let emoji: [VisualSet.Emoji] = [.airplane, .thirdPlaceMedal]
      var heights: Set<CGFloat> = []
      var tooTall: [String] = []
      func check(_ cell: PickerGridCell<some VisualPickerOption>, name: String) throws {
         heights.insert(try #require(renderedSize(of: cell)).height)
         let natural = try #require(renderedSize(of: PickerGridCell(option: cell.option, isSelected: false, height: nil) {})).height
         let glyph = natural - 2 * PickerGridLayout.cellPadding
         if glyph > height - PickerGridLayout.cellPadding { tooTall.append("\(name) \(glyph)") }
      }
      for symbol in symbols {
         try check(PickerGridCell(option: symbol, isSelected: false, height: height) {}, name: symbol.rawValue)
      }
      for emoji in emoji {
         try check(PickerGridCell(option: emoji, isSelected: false, height: height) {}, name: emoji.rawValue)
      }
      #expect(heights.count == 1)
      #expect(tooTall.isEmpty, "more than half into the padding of the cell height \(height): \(tooTall)")
   }

   /// Every catalog option fits the grid column from the default text size up to the largest
   /// accessibility size, so no option overlaps its neighbour or is clipped.
   @MainActor
   @Test(arguments: [1.0, 1.2, 1.55, 2.15, 2.75])
   func everyCatalogOptionFitsItsColumn(textSizeFactor: CGFloat) throws {
      let glyphSize = PickerGridLayout.title3PointSize * textSizeFactor
      let availableWidth = PickerGridLayout.minimumColumnWidth(glyphSize: glyphSize) - 2 * PickerGridLayout.glyphInset

      var tooWide: [String] = []
      for symbol in VisualSet.SFSymbol.allCases {
         let cell = symbol.view.font(.system(size: glyphSize))
         let width = try #require(renderedSize(of: cell)).width
         if width > availableWidth { tooWide.append("\(symbol.rawValue) \(width)") }
      }
      for emoji in VisualSet.Emoji.allCases {
         let cell = emoji.view.font(.system(size: glyphSize))
         let width = try #require(renderedSize(of: cell)).width
         if width > availableWidth { tooWide.append("\(emoji.rawValue) \(width)") }
      }
      #expect(tooWide.isEmpty, "Wider than the \(availableWidth) pt the column leaves: \(tooWide.prefix(10))")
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
