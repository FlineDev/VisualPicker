# Picker

`VisualPicker` is a form row that pushes a searchable grid. This page covers what the grid shows; [Search](Search.md) covers how the query filters it.

## Behavior

| Situation | Trigger | Result | Test |
|---|---|---|---|
| Opening the grid | The user taps the row | The grid opens with an empty search field and every option | `PickerBehaviorTests.openingStartsWithAnEmptySearch` (the tap on the row itself is checked by hand on the simulator) |
| Reopening with a selection | The grid opens while an option is selected | The grid opens scrolled so the selected option is in the middle, also when it is in the last row | `PickerBehaviorTests.gridScrollsToTheSelectionWhenItShowsIt`, `PickerBehaviorTests.gridOpensPositionedAtTheSelection` (the start position; the scrolling itself is checked on the simulator) |
| Search field on iOS | The grid opens on iOS | The search field shows below the title at once, without pulling the grid down | – (placement only, checked by hand on the simulator) |
| Current selection | The grid shows the selected option | The option sits on an accent-tinted rounded background with an accent border, and VoiceOver reads it as selected | `PickerBehaviorTests.gridMarksOnlyTheSelectedOption`, `PickerBehaviorTests.gridCellDrawsTheSelectionMarker` (VoiceOver trait checked by hand on the simulator) |
| Picking | The user taps an option | The selection changes and the grid closes | – |
| App font on catalog options | The app applies `.font(_:)` around a symbol or emoji view, or around the picker row | The view and the row use that font | `PickerBehaviorTests.catalogOptionsFollowTheEnvironmentFont` (the view only; the row is checked by hand on the simulator) |
| App font in the grid | The app font reaches the grid, for example set on the `NavigationStack` | Symbols and emoji stay at `.title3`, so an app font never makes them wider than their column; custom options follow the app font | `PickerBehaviorTests.gridKeepsCatalogOptionsAtTitle3UnderAnAppFont`, `PickerBehaviorTests.gridLetsCustomOptionsFollowTheAppFont` |
| Larger text | The user picks a larger Dynamic Type size, up to the largest accessibility size | Symbols and emoji grow with `.title3`, and the columns grow with them, so fewer columns fit and no option overlaps a neighbour or is clipped. The selection marker stays inside its cell. Custom options get the same wider columns | `PickerBehaviorTests.gridColumnsGrowWithTheTextSize`, `PickerBehaviorTests.everyCatalogOptionFitsItsColumn` (every symbol and emoji at five text sizes; the screen itself is checked on the simulator at AX5) |
| No app font | No font is set in the environment | Symbols and emoji use `.title3` | `PickerBehaviorTests.catalogOptionsUseTitle3WithoutAnEnvironmentFont` |

## Grid layout

The narrowest column fits the widest catalog option, `person.3`, which is about 2.1 times as wide as its point size, plus a small inset on both sides. `@ScaledMetric(relativeTo: .title3)` scales that point size with Dynamic Type, so the columns grow with the glyphs and fewer of them fit. The column never gets narrower than 44 pt on iPhone, as before. Each cell fills its column, so the selection marker stays inside it.

## Example

An app shows the chosen symbol large in a detail section with `symbol.view.font(.system(size: 96))`. The app also sets `.font(.system(size: 40))` on its `NavigationStack`: the picker row shows the selected symbol in that font, while the grid still shows every symbol in `.title3`.

## Anchors

- `Sources/VisualPicker/VisualPicker.swift:VisualPicker`
- `Sources/VisualPicker/VisualPicker.swift:PickerPresentation`
- `Sources/VisualPicker/VisualPicker.swift:PickerGrid`
- `Sources/VisualPicker/VisualPicker.swift:PickerGridLayout`
- `Sources/VisualPicker/VisualPicker.swift:PickerRow`
- `Sources/VisualPicker/VisualPicker.swift:PickerGridCell`
- `Sources/VisualPicker/CatalogFont.swift:CatalogFont`
- `Sources/VisualPicker/CatalogFont.swift:CatalogOption`
- `Tests/VisualPickerTests/PickerBehaviorTests.swift:PickerBehaviorTests`
