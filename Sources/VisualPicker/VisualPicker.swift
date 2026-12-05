import SwiftUI

/// A form row that lets users pick one option from a searchable grid.
///
/// The row shows the title and the current selection, or the package's "None" label while nothing is selected.
/// Tapping the row pushes a grid of all options with a search field, which starts empty each time. The grid marks the
/// selected option. Tapping an option selects it and closes the grid.
/// The search uses the SwiftUI environment locale and follows ``VisualPickerOption/matches(searchText:locale:)``.
///
/// Place the picker inside a `NavigationStack`.
///
/// Example:
/// ```swift
/// struct CategoryForm: View {
///    @State private var symbol: VisualSet.SFSymbol?
///
///    var body: some View {
///       NavigationStack {
///          Form {
///             VisualPicker(title: "Symbol", options: .sfSymbols, selection: self.$symbol)
///          }
///       }
///    }
/// }
/// ```
public struct VisualPicker<Option: VisualPickerOption>: View {
   let title: LocalizedStringKey
   var options: [Option]

   @Binding var selection: Option?

   @State var presentation = PickerPresentation()

   @Environment(\.locale) private var locale

   /// Filters the available options based on the entered search text.
   /// If the search text is empty, all options are displayed.
   var filteredOptions: [Option] {
      self.options.filtered(by: self.presentation.searchText, locale: self.locale)
   }

   /// The text shown in place of the selected option while nothing is selected.
   static var noSelectionText: Text {
      Text("None", bundle: .module)
   }

   /// Initializes a `VisualPicker` with a title, a list of options, and a binding to the selection.
   ///
   /// - Parameters:
   ///   - title: A localized string key to represent the title of the picker.
   ///   - options: An array of options conforming to `VisualPickerOption`.
   ///   - selection: A binding to the selected option. The selection will be updated when the user selects an option.
   public init(title: LocalizedStringKey, options: [Option], selection: Binding<Option?>) {
      self.title = title
      self.options = options
      self._selection = selection
   }

   /// Creates a picker from a bundled catalog. The catalog and the selection must use the same option type.
   ///
   /// - Parameters:
   ///   - title: The localized title shown in the form and grid.
   ///   - options: A bundled catalog, such as `.emoji` or `.sfSymbols`.
   ///   - selection: The binding updated when the user selects an option.
   public init(title: LocalizedStringKey, options: VisualSet.Options<Option>, selection: Binding<Option?>) {
      self.init(title: title, options: options.items, selection: selection)
   }

   /// The row with the title and the selection, which opens the searchable grid when tapped.
   public var body: some View {
      PickerRow(title: self.title, selection: self.selection) {
         self.presentation.open()
      }
      .navigationDestination(isPresented: self.$presentation.isPresented) {
         let filteredOptions = self.filteredOptions

         Group {
            if filteredOptions.isEmpty {
               ContentUnavailableView.search(text: self.presentation.searchText)
                  .frame(maxHeight: .infinity, alignment: .center)
            } else {
               PickerGrid(options: filteredOptions, selection: self.selection) { option in
                  self.selection = option
                  self.presentation.close()
               }
            }
         }
         .navigationTitle(self.title)
         #if os(macOS) || os(tvOS)
            .searchable(text: self.$presentation.searchText)
         #elseif os(iOS)
            .searchable(text: self.$presentation.searchText, placement: .navigationBarDrawer(displayMode: .always))
         #else
            .searchable(text: self.$presentation.searchText, placement: .navigationBarDrawer)
         #endif
      }
   }
}

extension VisualPicker {
   /// Whether the option is the current selection, which the grid marks.
   nonisolated static func isSelected(_ option: Option, selection: Option?) -> Bool {
      selection.map { $0.id == option.id } ?? false
   }
}

/// The scrolling grid of options. It opens scrolled so the selection is in the middle, and its columns grow with
/// Dynamic Type so options never overlap or clip.
struct PickerGrid<Option: VisualPickerOption>: View {
   let options: [Option]
   let selection: Option?
   let pick: (Option) -> Void

   /// The scroll position, which starts at the selection, so the first frame already shows the rows around it.
   @State private var position: ScrollPosition

   /// The point size of `.title3` at the current Dynamic Type size, the font of catalog options in the grid.
   @ScaledMetric(relativeTo: .title3) private var glyphSize = PickerGridLayout.title3PointSize

   /// Whether the options are SF Symbols or emoji, whose cells all share one height.
   private let showsCatalog = Option.self is any CatalogOption.Type

   init(options: [Option], selection: Option?, pick: @escaping (Option) -> Void) {
      self.options = options
      self.selection = selection
      self.pick = pick
      self._position = State(initialValue: Self.initialPosition(in: options, selection: selection))
   }

   var body: some View {
      let cellHeight = self.showsCatalog ? PickerGridLayout.cellHeight(glyphSize: self.glyphSize) : nil

      return ScrollView {
         LazyVGrid(columns: [GridItem(.adaptive(minimum: PickerGridLayout.minimumColumnWidth(glyphSize: self.glyphSize)))]) {
            ForEach(self.options) { option in
               PickerGridCell(
                  option: option,
                  isSelected: VisualPicker<Option>.isSelected(option, selection: self.selection),
                  height: cellHeight,
               ) {
                  self.pick(option)
               }
               .id(PickerScrollID(option.id))
            }
         }
         .scrollTargetLayout()
         // Padding instead of content margins: horizontal content margins let the position's anchor shift the grid
         // sideways when it centres a cell in the first or last column.
         .padding(.horizontal, Platform.value(default: 10, vision: 25))
      }
      .scrollPosition(self.$position, anchor: .center)
      .task {
         // The lazy grid estimates the height of the rows it has not laid out yet, and the push animation lays the
         // grid out once more. Scrolling to the selection again after that corrects any remaining offset, unless the
         // user has already scrolled.
         guard let target = Self.initialScrollTarget(in: self.options, selection: self.selection) else { return }
         // A cancelled sleep means the grid is already closing, so it must not scroll.
         guard (try? await Task.sleep(for: .milliseconds(400))) != nil, !self.position.isPositionedByUser else { return }
         self.position.scrollTo(id: PickerScrollID(target), anchor: .center)
      }
   }

   /// The option the grid scrolls to when it appears: the selection, if the grid shows it.
   nonisolated static func initialScrollTarget(in options: [Option], selection: Option?) -> Option.ID? {
      guard let selection, options.contains(where: { $0.id == selection.id }) else { return nil }
      return selection.id
   }

   /// The scroll position the grid opens at: the selection in the middle, or the unscrolled top without one.
   ///
   /// Without a selection the position stays empty. Scrolling to the top edge would apply the centre anchor of
   /// `scrollPosition(_:anchor:)` to the horizontal axis as well and shift the grid sideways by its padding.
   nonisolated static func initialPosition(in options: [Option], selection: Option?) -> ScrollPosition {
      guard let target = self.initialScrollTarget(in: options, selection: selection) else {
         return ScrollPosition(idType: PickerScrollID.self)
      }
      return ScrollPosition(id: PickerScrollID(target), anchor: .center)
   }
}

/// The ID of a grid cell for scrolling. `ScrollPosition` needs a `Sendable` ID, which option IDs need not be.
///
/// The grid creates and compares these IDs only on the main actor, so sharing them across actors never happens.
struct PickerScrollID: Hashable, @unchecked Sendable {
   let value: AnyHashable

   init(_ value: some Hashable) {
      self.value = AnyHashable(value)
   }
}

/// The sizes of the grid, derived from the size of the glyphs it shows.
enum PickerGridLayout {
   /// The point size of `.title3` at the default Dynamic Type size, the base that `@ScaledMetric` scales.
   static let title3PointSize: CGFloat = Platform.value(default: 20, mac: 15, vision: 24)

   /// The space above and below an option in its cell.
   static let cellPadding: CGFloat = Platform.value(default: 12, mac: 8)

   /// The smallest space between an option and the left or right edge of its cell. Each cell fills its column, so
   /// the space between two options is twice this plus the column spacing.
   static let glyphInset: CGFloat = 2

   /// The height of a catalog option relative to the point size of its font. Every catalog cell gets the same
   /// height, so the lazy grid knows the height of rows it has not laid out yet and opens exactly at the selection.
   /// The few taller symbols, such as `hands.clap`, reach a little into the padding above and below.
   static let glyphHeightRatio: CGFloat = 1.25

   /// The height of a cell with a catalog option at the given glyph size.
   static func cellHeight(glyphSize: CGFloat) -> CGFloat {
      (glyphSize * self.glyphHeightRatio + 2 * self.cellPadding).rounded(.up)
   }

   /// The narrowest column at the default text size. It keeps the familiar number of columns there.
   static let baseColumnWidth: CGFloat = Platform.value(default: 44, mac: 38, vision: 60)

   /// The width of the widest catalog option relative to the point size of its font. Most symbols and all emoji are
   /// at most about 1.2 times as wide as their point size; the widest symbol, `person.3`, is about 2.1 times as wide.
   static let widestGlyphRatio: CGFloat = 2.15

   /// The narrowest column that fits every catalog option at the given glyph size. Larger text gives wider columns
   /// and so fewer of them.
   static func minimumColumnWidth(glyphSize: CGFloat) -> CGFloat {
      max(self.baseColumnWidth, (glyphSize * self.widestGlyphRatio + 2 * self.glyphInset).rounded(.up))
   }
}

/// The form row: the title and the current selection, or the "None" label. Tapping it opens the grid.
///
/// The selection view follows the font of the environment, so `.font(_:)` on the picker changes the row.
struct PickerRow<Option: VisualPickerOption>: View {
   let title: LocalizedStringKey
   let selection: Option?
   let open: () -> Void

   var body: some View {
      Button(action: self.open) {
         ZStack {
            HStack {
               Text(self.title)
                  .foregroundStyle(Platform.value(default: .primary, mac: .secondary))

               Spacer()

               HStack {
                  if let selection = self.selection {
                     selection.view.scaleEffect(0.75)
                  } else {
                     VisualPicker<Option>.noSelectionText
                  }

                  Image(systemName: "chevron.right")
                     .font(.system(size: 13.5).weight(.semibold))
                     .opacity(0.55)
               }
               .foregroundStyle(.secondary)
            }

            Color.gray.opacity(0.001)
         }
      }
      .buttonStyle(.plain)
   }
}

/// One option in the grid: the option view, the selection marker and the tap that picks the option.
///
/// The cell fills the width of its column, so the selection marker never reaches into a neighbouring cell.
///
/// Catalog options (SF Symbols and emoji) always use `.title3` here, so an app font never resizes or clips them in the
/// fixed grid columns. Custom options keep the font of the environment.
struct PickerGridCell<Option: VisualPickerOption>: View {
   let option: Option
   let isSelected: Bool
   /// The fixed height of the cell, or `nil` to size it to the option and its padding.
   var height: CGFloat?
   let pick: () -> Void

   var body: some View {
      Button(action: self.pick) {
         ZStack {
            self.option.view
               .transformEnvironment(\.font) { font in
                  if Option.self is any CatalogOption.Type {
                     font = .title3
                  }
               }
               .padding(.vertical, self.height == nil ? PickerGridLayout.cellPadding : 0)
               .padding(.horizontal, PickerGridLayout.glyphInset)
               .frame(maxWidth: .infinity)
               .frame(height: self.height)
               #if os(visionOS)
                  .contentShape(.hoverEffect, .rect(cornerRadius: 12))
                  .hoverEffect()
               #endif

            Color.gray.opacity(0.001)
         }
         .background {
            if self.isSelected {
               SelectionMarker()
            }
         }
      }
      .buttonStyle(.plain)
      // Apple gives some symbols, such as `checkmark`, the selected trait. Only the current selection keeps it.
      .accessibilityAddTraits(self.isSelected ? .isSelected : [])
      .accessibilityRemoveTraits(self.isSelected ? [] : .isSelected)
   }
}

/// Whether the grid is shown and what the user searches for in it.
struct PickerPresentation {
   var isPresented = false
   var searchText = ""

   /// Shows the grid with an empty search, so it starts with all options.
   mutating func open() {
      self.searchText = ""
      self.isPresented = true
   }

   /// Closes the grid after the user picked an option.
   mutating func close() {
      self.isPresented = false
   }
}

/// The accent-tinted rounded background behind the selected option in the grid.
private struct SelectionMarker: View {
   var body: some View {
      RoundedRectangle(cornerRadius: Platform.value(default: 12, mac: 8), style: .continuous)
         .fill(Color.accentColor.opacity(0.18))
         .strokeBorder(Color.accentColor, lineWidth: 2)
   }
}

#if DEBUG
   struct FakeOption: VisualPickerOption {
      let id = UUID()

      var view: some View {
         Text(verbatim: ["👇", "🚀", "🙏", "🚨", "🤷‍♂️"].randomElement()!)
      }

      var searchTerms: [String] = [
         ["one", "two", "three", "four"].randomElement()!,
         ["hands", "eyes", "ears", "rockets", "legs"].randomElement()!,
      ]
   }

   #Preview(traits: .fixedLayout(width: 500, height: 100)) {
      @Previewable @State var selection: FakeOption?

      NavigationStack {
         Form {
            VisualPicker(
               title: "Pick Emoji",
               options: [
                  FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(),
                  FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(),
                  FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(),
                  FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(),
                  FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(),
                  FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(),
                  FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(),
                  FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(),
                  FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(),
                  FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(),
                  FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(),
                  FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(),
                  FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(),
                  FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(),
                  FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(),
                  FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(), FakeOption(),
               ],
               selection: $selection
            )
         }
         .formStyle(.grouped)
      }
      #if os(visionOS) || os(macOS)
         .frame(minWidth: 600, minHeight: 400)
      #endif
   }
#endif
