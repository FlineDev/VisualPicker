# Search

The picker filters symbols and emoji as the user types. Built-in options use the app's search language and English. Custom options supply their own search terms.

## Picker inputs

The `VisualPicker` product imports as `VisualPicker`. A picker accepts a typed preset (`.emoji` or `.sfSymbols`) or an array of options conforming to `VisualPickerOption`. The selection uses the same item type. Custom options and subsets use the array initializer, including when the array is empty. The bundled item types live under `VisualSet` and keep their stored raw values.

## Behavior

| Situation | Trigger | Result | Test |
|---|---|---|---|
| Blank search | The query contains only whitespace | Every option remains in its original order | `SearchTests.filteredKeepsOrderAndMatchingOptions` |
| Built-in option | The user types a name or related word | The search uses localized terms and English terms | `LocalizedSearchTests.findsBuiltInEmojiAndSymbols` |
| Arrow shape | The query includes an arrow direction and a shape | Localized circle and square terms distinguish the arrow variants | `ArrowSearchTests.findsOnlyTheRequestedArrowShape` |
| Regional language | The locale specifies a supported region | The search applies regional entries over the base language | `LocalizedSearchTests.usesRegionalTermsAndInheritsBaseEntries` |
| English locale without regional terms | The locale is `en-CA` or `en-PH` | The search uses the base English keywords | `LocalizedSearchTests.englishRegionsWithoutDedicatedFilesUseEnglish` |
| Missing keyword or language | The current keyword file has no applicable entry | English terms remain searchable | `LocalizedSearchTests.usesEnglishWhenTheLanguageOrEntryIsMissing` |
| First search in a language | A nonblank query checks a built-in option | The search loads the required keyword files and caches them for later searches | `LocalizedSearchTests.keywordFileLoadsOnlyWhenNeededAndIsReused` |
| Turkish locale | The query contains an English or Turkish term with an I | The search applies the case rules of each set of terms | `LocalizedSearchTests.englishAndTurkishCasingWorkTogether` |
| Custom option | The query checks an app-provided option | Each query word must start a term provided by the option | `SearchTests.customOptionsKeepPrefixMatching` |

## Examples

- With the locale set to German, `niesel` finds the drizzle symbol and `wolkenbruch` finds the heavy rain symbol.
- With the locale set to Japanese, `ねこ` finds the cat face emoji.

## Diagram

```mermaid
sequenceDiagram
    participant Picker
    participant Search
    participant Cache
    participant Bundle

    Picker->>Search: Query and environment locale
    Search->>Cache: Keyword files for the locale and English
    opt A required file is missing from memory
        Cache->>Bundle: Read keyword file
        Bundle-->>Cache: Compressed text
    end
    Cache-->>Search: Keyword index
    Search-->>Picker: Matching options in their original order
```

## Rules and limits

- Each query word must match a search term. Matching ignores case, diacritics and character width. For built-in options, scripts such as Japanese and Chinese also match inside a term, and hiragana can match katakana.
- The package bundles keyword files for all 55 iOS system languages. Searches read only the files for the locale, its parent when applicable, and English.

## Anchors

- `Sources/VisualPicker/VisualSet.swift:VisualSet.Options`
- `Sources/VisualPicker/VisualPicker.swift:VisualPicker`
- `Sources/VisualPicker/VisualPickerOption.swift:SearchQuery`
- `Sources/VisualPicker/SearchKeywords.swift:SearchKeywords`
- `Tests/VisualPickerTests/LocalizedSearchTests.swift:LocalizedSearchTests`
