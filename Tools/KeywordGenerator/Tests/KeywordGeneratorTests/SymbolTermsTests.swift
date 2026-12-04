import Testing

@testable import KeywordGenerator

struct SymbolTermsTests {
   @Test
   func removalDropsTheMatchingCLDRTerm() {
      let result = Generator.symbolTerms(listed: ["Schlaf", "-buchstaben"], conceptTerms: [["Zzz", "Buchstaben", "müde"]])

      #expect(result.terms == ["Schlaf", "Zzz", "müde"])
      #expect(result.unmatchedRemovals.isEmpty)
      #expect(result.hasDirectMatch)
   }

   @Test
   func removalThatMatchesNoCLDRTermIsReported() {
      let result = Generator.symbolTerms(listed: ["-Buchstabe"], conceptTerms: [["Zzz", "Buchstaben"]])

      #expect(result.unmatchedRemovals == ["Buchstabe"])
      #expect(result.terms == ["Zzz", "Buchstaben"])
   }

   @Test
   func removalOfAListedLabelOnlyIsReported() {
      let result = Generator.symbolTerms(listed: ["Buch", "-Buch"], conceptTerms: [["Lesen"]])

      #expect(result.unmatchedRemovals == ["Buch"])
   }

   @Test
   func symbolWithoutLabelOrFirstConceptHasNoDirectMatch() {
      let result = Generator.symbolTerms(listed: ["-Buchstaben"], conceptTerms: [[], ["Buchstaben"]])

      #expect(result.hasDirectMatch == false)
   }
}
