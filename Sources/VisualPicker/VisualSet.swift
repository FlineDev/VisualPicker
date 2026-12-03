/// The catalogs of visual options bundled with VisualPicker.
public enum VisualSet {
   /// A preset catalog whose items have the same type as the picker selection.
   public struct Options<Option: VisualPickerOption> {
      let items: [Option]

      fileprivate init(items: [Option]) {
         self.items = items
      }
   }
}

extension VisualSet.Options where Option == VisualSet.Emoji {
   /// All the emoji in the bundled catalog.
   public static var emoji: Self { Self(items: VisualSet.Emoji.allCases) }
}

extension VisualSet.Options where Option == VisualSet.SFSymbol {
   /// All the SF Symbols in the bundled catalog.
   public static var sfSymbols: Self { Self(items: VisualSet.SFSymbol.allCases) }
}
