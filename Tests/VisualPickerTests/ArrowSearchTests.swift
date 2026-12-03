import Foundation
import Testing
import VisualPicker

struct ArrowSearchTests {
   @Test(arguments: [
      ("unten", VisualSet.SFSymbol.arrowDownCircle, VisualSet.SFSymbol.arrowDownSquare),
      ("links", .arrowLeftCircle, .arrowLeftSquare),
      ("rechts", .arrowRightCircle, .arrowRightSquare),
      ("oben", .arrowUpCircle, .arrowUpSquare),
   ])
   func findsOnlyTheRequestedArrowShape(direction: String, circle: VisualSet.SFSymbol, square: VisualSet.SFSymbol) {
      let german = Locale(identifier: "de")
      let circleQuery = "pfeil \(direction) kreis"
      let squareQuery = "pfeil \(direction) quadrat"

      #expect(circle.matches(searchText: circleQuery, locale: german))
      #expect(square.matches(searchText: squareQuery, locale: german))
      #expect(circle.matches(searchText: squareQuery, locale: german) == false)
      #expect(square.matches(searchText: circleQuery, locale: german) == false)
      #expect(circle.matches(searchText: direction, locale: german))
      #expect(square.matches(searchText: direction, locale: german))
   }

   @Test
   func findsOnlyTheRequestedArrowShapeInJapanese() {
      let japanese = Locale(identifier: "ja")
      let circle = VisualSet.SFSymbol.arrowRightCircle
      let square = VisualSet.SFSymbol.arrowRightSquare

      #expect(circle.matches(searchText: "右矢印 円", locale: japanese))
      #expect(square.matches(searchText: "右矢印 四角", locale: japanese))
      #expect(circle.matches(searchText: "右矢印 四角", locale: japanese) == false)
      #expect(square.matches(searchText: "右矢印 円", locale: japanese) == false)
      #expect(circle.matches(searchText: "right circle", locale: japanese))
      #expect(square.matches(searchText: "right square", locale: japanese))
   }
}
