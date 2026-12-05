// A form with three pickers: the built-in SF Symbols and emoji catalogs, and a custom set of fruit options.
import SwiftUI
import VisualPicker

struct DemoForm: View {
   @State private var symbol: VisualSet.SFSymbol?
   @State private var emoji: VisualSet.Emoji?
   @State private var fruit: Fruit?

   var body: some View {
      NavigationStack {
         Form {
            Section("Built-in Catalogs") {
               VisualPicker(title: "Symbol", options: .sfSymbols, selection: self.$symbol)
               VisualPicker(title: "Emoji", options: .emoji, selection: self.$emoji)
            }

            Section("Your Own Options") {
               VisualPicker(title: "Fruit", options: Fruit.all, selection: self.$fruit)
            }

            if let symbol {
               Section("Selected Symbol") {
                  LabeledContent("Name", value: symbol.rawValue)
                  symbol.view
                     .font(.system(size: 72))
                     .frame(maxWidth: .infinity, minHeight: 100)
                     .accessibilityHidden(true)
               }
            }
         }
         .navigationTitle("VisualPicker")
      }
   }
}

#Preview {
   DemoForm()
}
