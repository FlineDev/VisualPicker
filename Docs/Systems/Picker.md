# Picker

`VisualPicker` is a form row that pushes a searchable grid. This page covers what the grid shows; [Search](Search.md) covers how the query filters it.

## Behavior

| Situation | Trigger | Result | Test |
|---|---|---|---|
| Opening the grid | The user taps the row | The grid opens with an empty search field and every option | `PickerBehaviorTests.openingStartsWithAnEmptySearch` |
| Search field on iOS | The grid opens on iOS | The search field shows below the title at once, without pulling the grid down | – (placement only, checked in the QA recheck) |
| Current selection | The grid shows the selected option | The option sits on an accent-tinted rounded background with an accent border, and VoiceOver reads it as selected | `PickerBehaviorTests.gridMarksOnlyTheSelectedOption` |
| Picking | The user taps an option | The selection changes and the grid closes | – |
| App font on catalog options | The app applies `.font(_:)` around a symbol or emoji view | The option uses that font | `PickerBehaviorTests.catalogOptionsFollowTheEnvironmentFont` |
| No app font | No font is set in the environment | Symbols and emoji use `.title3` | `PickerBehaviorTests.catalogOptionsUseTitle3WithoutAnEnvironmentFont` |

## Example

An app shows the chosen symbol large in a detail section with `symbol.view.font(.system(size: 96))`. The same view in the grid, where the app sets no font, uses `.title3`.

## Anchors

- `Sources/VisualPicker/VisualPicker.swift:VisualPicker`
- `Sources/VisualPicker/VisualPicker.swift:PickerPresentation`
- `Sources/VisualPicker/CatalogFont.swift:CatalogFont`
- `Tests/VisualPickerTests/PickerBehaviorTests.swift:PickerBehaviorTests`
