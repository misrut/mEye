# Bottom Sheet Feature

Load when: editing bottom-sheet types (lib/src/features/bottomSheet/).

Multi-type bottom sheet system using a plugin dispatch pattern via `IMiBottomSheetBuilder`. Routes `MiBottomSheet` config by `bottomSheetType` to one of 3 registered sheet types: Default, List, SelectFromList.

## Conventions

**IMiBottomSheetBuilder dispatcher pattern:**
- Implements `IMiWidgetBuilder` with componentName `"MiBottomSheet"`
- Routes based on `component['bottomSheetType']` via switch statement
- Each case remaps `component['component']` to the target builder's componentName and calls `factory.resolve()`
- Default returns `SizedBox.shrink()` (silent no-op if type unknown)

**3 existing sheet types:**
- `MiDefaultBottomSheetBuilder` — componentName: `"defaultBottomSheet"`, typeValue: `"defaultBottomSheet"`
- `MiListBottomSheetBuilder` — componentName: `"listBottomSheet"`, typeValue: `"listBottomSheet"`
- `MiSelectFromListBottomSheetBuilder` — componentName: `"selectFromListBottomSheet"`, typeValue: `"selectFromListBottomSheet"`

Each type implements `IMiWidgetBuilder` with static `componentName` and `typeValue` constants.

## Sync-set

**When you add a new bottom-sheet type, verify then update:**

1. Verify interface: open `lib/src/features/bottomSheet/ui/IMiBottomSheet/IMiBottomSheetBuilder.dart`, check how existing types implement the builder (see MiDefaultBottomSheetBuilder.dart for the pattern: static `componentName` and `typeValue`)
2. Verify registration: add a case to IMiBottomSheetBuilder's switch statement (line 21–34) with your new typeValue, remapping `component['component']` to your builder's componentName
3. Document: add entry to documentation/features/misc-ui.md (Bottom Sheets section) with componentName, typeValue, and params

Grep IMiBottomSheetBuilder.dart for the exact switch structure before adding your case.

## Reference docs

documentation/features/misc-ui.md — specs for all sheet types and ShowBottomSheet action.
