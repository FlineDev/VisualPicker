# Keyword Generator

This SwiftPM executable builds the keyword resources that VisualPicker ships. The library product does not depend on the executable.

From the repository root, extract [CLDR 49](https://cldr.unicode.org/index/downloads) and run:

```sh
swift run --package-path Tools/KeywordGenerator KeywordGenerator /path/to/cldr/common
```

The generator reads the `annotations` and `annotationsDerived` folders. It looks up each emoji in the library by its Unicode characters, with or without the emoji variation selector. It writes one keyword file for each of the [iOS system languages](https://www.apple.com/ios/feature-availability/#system-language-system-language): 46 languages (55 locales including regional variants). Each file stores LZFSE-compressed UTF-8 as Base64 text, so an ordinary SwiftPM checkout contains the resources. Regional files contain the entries that differ from their base language.

`SymbolKeywords/Concepts.txt` maps each SF Symbol to related CLDR concepts. The first emoji supplies a direct match. Prefix a concept with `@` to use only its CLDR short name. A dash delegates the direct match to `Direct-*.txt`, where each column holds a language's own labels. Individual language files can add terms and regional names. A term with a leading `-` removes that term from the CLDR terms of the symbol, for words that make a prefix search find an unrelated glyph; the generator fails when such a term matches no CLDR term of the symbol, which catches typos and terms CLDR renamed. The generator fails if any symbol lacks a direct match in a supported language or its parent.

Each decompressed line contains tab-separated fields. The first field is `S` for a symbol or `E` for an emoji. The remaining fields are the option's raw value and its search terms. The Unicode data license is included with the generated resources.
