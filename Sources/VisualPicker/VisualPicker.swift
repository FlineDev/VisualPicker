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
      Button {
         self.presentation.open()
      } label: {
         ZStack {
            HStack {
               Text(self.title)
                  .foregroundStyle(Platform.value(default: .primary, mac: .secondary))

               Spacer()

               HStack {
                  if let selection {
                     selection.view.scaleEffect(0.75)
                  } else {
                     Self.noSelectionText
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
      .navigationDestination(isPresented: self.$presentation.isPresented) {
         let filteredOptions = self.filteredOptions

         Group {
            if filteredOptions.isEmpty {
               ContentUnavailableView.search(text: self.presentation.searchText)
                  .frame(maxHeight: .infinity, alignment: .center)
            } else {
               ScrollView {
                  LazyVGrid(columns: [GridItem(.adaptive(minimum: Platform.value(default: 44, mac: 38, vision: 60)))]) {
                     ForEach(filteredOptions) { option in
                        let isSelected = Self.isSelected(option, selection: self.selection)

                        Button {
                           self.selection = option
                           self.presentation.close()
                        } label: {
                           ZStack {
                              option.view
                                 .padding(Platform.value(default: 12, mac: 8))
                                 #if os(visionOS)
                                    .contentShape(.hoverEffect, .rect(cornerRadius: 12))
                                    .hoverEffect()
                                 #endif

                              Color.gray.opacity(0.001)
                           }
                           .background {
                              if isSelected {
                                 SelectionMarker()
                              }
                           }
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(isSelected ? .isSelected : [])
                     }
                  }
               }
               .contentMargins(.horizontal, Platform.value(default: 10, vision: 25), for: .scrollContent)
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
