import SwiftUI

/// Shows a catalog option in the font of the environment, or in `.title3` when the environment sets no font.
///
/// The fallback keeps the grid cells large by default, while `.font(_:)` around an option view still changes its size.
struct CatalogFont: ViewModifier {
   @Environment(\.font) private var font

   func body(content: Content) -> some View {
      content.font(self.font ?? .title3)
   }
}
