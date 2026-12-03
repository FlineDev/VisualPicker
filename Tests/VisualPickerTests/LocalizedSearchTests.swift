import Foundation
import Testing

@testable import VisualPicker

@Suite(.serialized)
struct LocalizedSearchTests {
   @Test(arguments: [
      ("de", "weltraum", "kreisdiag"),
      ("ja", "ねこ", "円グラフ"),
      ("ar", "صاروخ", "مخطط دائري"),
      ("ru", "единорог", "круговая диаграмма"),
      ("tr", "pisi", "pasta grafik"),
   ])
   func findsBuiltInEmojiAndSymbols(languageID: String, emojiQuery: String, symbolQuery: String) {
      let emoji: [String: VisualSet.Emoji] = [
         "de": .rocket, "ja": .catFace, "ar": .rocket, "ru": .unicorn, "tr": .catFace,
      ]
      let locale = Locale(identifier: languageID)
      let emojiResults = VisualSet.Emoji.allCases.filtered(by: emojiQuery, locale: locale)
      #expect(emojiResults.contains { $0 == emoji[languageID] })
      #expect(VisualSet.SFSymbol.allCases.filtered(by: symbolQuery, locale: locale).contains(.chartPie))
   }

   @Test
   func distinguishesDrizzleFromHeavyRain() {
      let german = Locale(identifier: "de")
      #expect(VisualSet.SFSymbol.cloudDrizzle.matches(searchText: "niesel", locale: german))
      #expect(VisualSet.SFSymbol.cloudHeavyrain.matches(searchText: "niesel", locale: german) == false)
      #expect(VisualSet.SFSymbol.cloudHeavyrain.matches(searchText: "wolkenbruch", locale: german))
      #expect(VisualSet.SFSymbol.cloudDrizzle.matches(searchText: "wolkenbruch", locale: german) == false)
   }

   @Test
   func distinguishesArrivingFlightsFromDepartures() {
      let german = Locale(identifier: "de")
      #expect(VisualSet.SFSymbol.airplaneArrival.matches(searchText: "landung", locale: german))
      #expect(VisualSet.SFSymbol.airplaneDeparture.matches(searchText: "landung", locale: german) == false)
      #expect(VisualSet.SFSymbol.airplaneDeparture.matches(searchText: "abflug", locale: german))
      #expect(VisualSet.SFSymbol.airplaneArrival.matches(searchText: "abflug", locale: german) == false)
   }

   @Test
   func removesMisleadingRelatedTerms() {
      let arabic = Locale(identifier: "ar")
      let russian = Locale(identifier: "ru")
      #expect(VisualSet.SFSymbol.airplaneArrival.matches(searchText: "وصول", locale: arabic))
      #expect(VisualSet.SFSymbol.airplaneDeparture.matches(searchText: "وصول", locale: arabic) == false)
      #expect(VisualSet.SFSymbol.airplaneArrival.matches(searchText: "посадка", locale: russian))
      #expect(VisualSet.SFSymbol.airplaneDeparture.matches(searchText: "посадка", locale: russian) == false)
      #expect(VisualSet.SFSymbol.chartPie.matches(searchText: "balkendiagramm", locale: Locale(identifier: "de")) == false)
      #expect(VisualSet.SFSymbol.wifi.matches(searchText: "スマホ", locale: Locale(identifier: "ja")) == false)
   }

   @Test
   func japaneseQueriesCanMatchInsideATerm() {
      let japanese = Locale(identifier: "ja")
      #expect(VisualSet.SFSymbol.chartPie.matches(searchText: "グラフ", locale: japanese))
      #expect(VisualSet.SFSymbol.chartPie.matches(searchText: "円ぐらふ", locale: japanese))
      #expect(VisualSet.Emoji.catFace.matches(searchText: "ネコ", locale: japanese))
      #expect(VisualSet.Emoji.catFace.matches(searchText: "猫", locale: japanese))
   }

   @Test
   func usesRegionalTermsAndInheritsBaseEntries() {
      let portugal = Locale(identifier: "pt-PT")
      let brazil = Locale(identifier: "pt-BR")
      #expect(VisualSet.Emoji.bus.matches(searchText: "autocarro", locale: portugal))
      #expect(VisualSet.Emoji.bus.matches(searchText: "autocarro", locale: brazil) == false)
      #expect(VisualSet.Emoji.airplane.matches(searchText: "aviao", locale: portugal))
      #expect(VisualSet.SFSymbol.airplane.matches(searchText: "aviao", locale: portugal))
      #expect(VisualSet.SFSymbol.chartPie.matches(searchText: "grafico de setores", locale: portugal))
      #expect(VisualSet.SFSymbol.iphone.matches(searchText: "telemovel", locale: portugal))
      #expect(VisualSet.SFSymbol.iphone.matches(searchText: "telemovel", locale: brazil) == false)
      #expect(VisualSet.SFSymbol.airplane.matches(searchText: "flieger", locale: Locale(identifier: "de-AT")))
      #expect(VisualSet.Emoji.articulatedLorry.matches(searchText: "tractocamion", locale: Locale(identifier: "es-US")))
      #expect(VisualSet.SFSymbol.chartPie.matches(searchText: "grafico circular", locale: Locale(identifier: "es-US")))
      #expect(VisualSet.SFSymbol.iphone.matches(searchText: "手提電話", locale: Locale(identifier: "zh-HK")))
   }

   @Test
   func usesEnglishWhenTheLanguageOrEntryIsMissing() {
      let danish = Locale(identifier: "da")
      let unsupported = Locale(identifier: "eo")
      #expect(VisualSet.Emoji.flagAlandIslands.matches(searchText: "aland", locale: danish))
      #expect(VisualSet.Emoji.rocket.matches(searchText: "launch", locale: unsupported))
      #expect(VisualSet.SFSymbol.airplane.matches(searchText: "flight", locale: unsupported))
   }

   @Test
   func englishAndTurkishCasingWorkTogether() {
      let turkish = Locale(identifier: "tr-TR")
      #expect(VisualSet.SFSymbol.location.matches(searchText: "KONUM", locale: turkish))
      #expect(VisualSet.SFSymbol.lightbulb.matches(searchText: "IŞIK", locale: turkish))
      #expect(VisualSet.SFSymbol.lightbulb.matches(searchText: "light", locale: turkish))
   }

   @Test
   func keywordFileLoadsOnlyWhenNeededAndIsReused() {
      let kannada = Locale(identifier: "kn")
      let regional = Locale(identifier: "kn-IN")
      #expect(SearchKeywords.loadCount(ofFile: "kn") == 0)
      #expect(VisualSet.SFSymbol.chartPie.matches(searchText: " ", locale: kannada))
      #expect(SearchKeywords.loadCount(ofFile: "kn") == 0)
      #expect(VisualSet.SFSymbol.chartPie.matches(searchText: "ಪೈ ಚಾರ್ಟ್", locale: kannada))
      #expect(VisualSet.SFSymbol.chartPie.matches(searchText: "ಪೈ ಚಾರ್ಟ್", locale: regional))
      #expect(SearchKeywords.loadCount(ofFile: "kn") == 1)
      #expect(SearchKeywords.loadCount(ofFile: "en") == 1)
   }

   @Test
   func localeIdentifiersSelectTheExpectedParentChains() {
      let available = SearchKeywords.availableFiles
      #expect(
         SearchKeywords.chain(for: Locale(identifier: "es-US"), available: available) == ["es", "es_419", "es_US"]
      )
      #expect(SearchKeywords.chain(for: Locale(identifier: "nb-NO"), available: available) == ["no"])
      #expect(
         SearchKeywords.chain(for: Locale(identifier: "zh-HK"), available: available) == ["zh_Hant", "zh_Hant_HK"]
      )
      #expect(SearchKeywords.chain(for: Locale(identifier: "zh-TW"), available: available) == ["zh_Hant"])
      #expect(SearchKeywords.chain(for: Locale(identifier: "zh-CN"), available: available) == ["zh"])
   }

   @Test(arguments: ["en-CA", "en-PH"])
   func englishRegionsWithoutDedicatedFilesUseEnglish(_ identifier: String) {
      let locale = Locale(identifier: identifier)
      #expect(SearchKeywords.chain(for: locale, available: SearchKeywords.availableFiles) == ["en"])
      #expect(VisualSet.SFSymbol.lightbulb.matches(searchText: "light", locale: locale))
      #expect(VisualSet.Emoji.catFace.matches(searchText: "cat", locale: locale))
   }

   @Test
   func containsExactlyTheIOSSystemLanguageKeywordFiles() {
      let expected: Set = [
         "ar", "bg", "bn", "ca", "cs", "da", "de", "el", "en", "en_AU", "en_GB", "en_IN",
         "es", "es_419", "es_US", "fi", "fr", "fr_CA", "gu", "he", "hi", "hr", "hu", "id", "it", "ja", "kk", "kn",
         "ko", "lt", "ml", "mr", "ms", "nl", "no", "or", "pa", "pl", "pt", "pt_PT", "ro", "ru", "sk", "sl", "sv",
         "ta", "te", "th", "tr", "uk", "ur", "vi", "zh", "zh_Hant", "zh_Hant_HK",
      ]
      #expect(SearchKeywords.availableFiles == expected)
   }
}
