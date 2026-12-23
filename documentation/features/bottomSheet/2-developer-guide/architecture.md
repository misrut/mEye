# Bottom Sheet — Architecture

## File structure

```
lib/src/features/bottomSheet/
├── actions/
│   └── ShowBottomSheet.dart       # Entry point action
├── ui/
│   ├── IMiBottomSheet/
│   │   ├── IMiBottomSheetBuilder.dart    # Dispatcher
│   │   └── IMiBottomSheet.dart           # Abstract base
│   ├── DefaultBottomSheet.dart/
│   │   ├── MiDefaultBottomSheetBuilder.dart
│   │   └── MiDefaultBottomSheet.dart
│   ├── MiListBottomSheet/
│   │   ├── MiListBottomSheetBuilder.dart
│   │   └── MiListBottomSheet.dart
│   └── MiSelectFromListBottomSheet/
│       ├── MiSelectFromListBottomSheetBuilder.dart
│       └── MiSelectFromListBottomSheet.dart
```

## ShowBottomSheet action

**File:** `actions/ShowBottomSheet.dart`

Reads `action['bottomSheet']` config and displays via `WoltModalSheet.show()`:
- Detects layout type: compact → bottom sheet, large → side sheet.
- Wraps child in `SingleChildScrollView` + `ModalScrollController`.
- White background, rounded corners (Material), enableDrag=true.
- Returns original `data` map (no output mutation).

**Type key:** `"showBottomSheet"`

## IMiBottomSheetBuilder dispatcher

**File:** `ui/IMiBottomSheet/IMiBottomSheetBuilder.dart`

Router component that dispatches based on `bottomSheetType`:

```dart
switch (component[typeKey]) {
  case MiListBottomSheetBuilder.typeValue:      // "listBottomSheet"
    component['component'] = MiListBottomSheetBuilder.componentName;
    return factory.resolve(component, cubit, widgetArgs);
  case MiDefaultBottomSheetBuilder.typeValue:   // "defaultBottomSheet"
    component['component'] = MiDefaultBottomSheetBuilder.componentName;
    return factory.resolve(component, cubit, widgetArgs);
  case MiSelectFromListBottomSheetBuilder.typeValue:  // "selectFromListBottomSheet"
    component['component'] = MiSelectFromListBottomSheetBuilder.componentName;
    return factory.resolve(component, cubit, widgetArgs);
  default:
    return const SizedBox.shrink();
}
```

- **typeKey:** `"bottomSheetType"`
- **componentName:** `"MiBottomSheet"`
- All three concrete builders are registered in the factory.

## Concrete builders

### MiDefaultBottomSheetBuilder

**Parameters:**
- `childComponent` — nested widget map (required).
- `color`, `width`, `height`, `padding`, `margin`, `alignment` — standard layout params.

Delegates to `MiDefaultBottomSheet` which calls `cubit.miFactory.build(childComponent)` in `buildWidget()`.

### MiListBottomSheetBuilder

**Parameters:**
- `listKey` — state key for the list data.
- `searchable: true/false` — toggle search field.
- `childComponent` — template widget for each item.
- `emptyDisplayText` — message when list is empty.
- `layoutConfig` — layout variant (e.g., "grid").
- `spacing` — gap between items.

Typically renders items in a scrollable column/grid, each built from `childComponent` template.

### MiSelectFromListBottomSheetBuilder

**Parameters:**
- `pageItemsApi` — API call config to fetch available items.
- `pageItemsId`, `pageItemsQuantity` — map keys for item ID/quantity fields.
- `pageItemCardLine1/Line2` — display labels for list items.
- `pageSearchProps` — fields to search against (array).
- `selectedItems` — pre-selected items (initial state).
- `pageSaveApi` — API call on confirm (post selection).
- `pagePopAction` — action to run on close.
- `isRequired: true/false` — validation gate.
- `button` — custom submit button widget.

Fetches items, displays with checkboxes, saves on confirm.

## Responsive behavior

Both `ShowBottomSheet` and `WoltModalSheet` inspect `MediaQuery.sizeOf(context).width`:
- **< 600dp:** `WoltModalType.bottomSheet()` — slides up from bottom.
- **≥ 600dp:** `WoltModalType.sideSheet()` — slides in from side.

No configuration needed; automatic via `ResponsiveBuilder.getLayoutType()`.

## Integration points

- **MiFactory:** Registers `IMiBottomSheetBuilder` and all three concrete builders.
- **MiCubit:** Provides context and theme for color resolution.
- **GoRouter (optional):** If `MiSelectFromListBottomSheet` has `pagePopAction`, it can trigger navigation.
- **Theme:** Colors resolved via `cubit.themeRepository.helper.get()`.
