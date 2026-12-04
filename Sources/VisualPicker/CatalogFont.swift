import SwiftUI

/// An option from a bundled catalog, which the picker grid always shows in `.title3`.
protocol CatalogOption: VisualPickerOption {}

extension VisualSet.SFSymbol: CatalogOption {}
extension VisualSet.Emoji: CatalogOption {}

/// Shows a catalog option in the font of the environment, or in `.title3` when the environment sets no font.
///
/// `.font(_:)` around an option view changes its size, for example in the picker row or a detail view. The picker grid
/// sets `.title3` itself, see `PickerGridCell`.
struct CatalogFont: ViewModifier {
   @Environment(\.font) private var font

   func body(content: Content) -> some View {
      content.font(self.font ?? .title3)
   }
}
