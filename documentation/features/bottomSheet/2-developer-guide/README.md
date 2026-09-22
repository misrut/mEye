# Bottom Sheet — Developer Guide

Pluggable type dispatcher for bottom sheet components. The `IMiBottomSheetBuilder` handles routing to specialized builders (`MiDefaultBottomSheetBuilder`, `MiListBottomSheetBuilder`, `MiSelectFromListBottomSheetBuilder`) based on JSON config.

## Architecture at a glance

```
ShowBottomSheet (action)
  → cubit.miFactory.build(config)
    → IMiBottomSheetBuilder (dispatcher)
      → [routes via bottomSheetType]
        → MiDefaultBottomSheetBuilder
        → MiListBottomSheetBuilder
        → MiSelectFromListBottomSheetBuilder
```

## Key classes

**IMiBottomSheetBuilder** — Routes `bottomSheetType` to the correct builder; reassigns `component['component']` before delegating to `factory.resolve()`.

**MiDefaultBottomSheetBuilder** — Wraps a single child widget; applies theme colors, padding, margins.

**MiListBottomSheetBuilder** — Renders list items from a state key (`listKey`); supports optional search field and empty state display.

**MiSelectFromListBottomSheetBuilder** — Fetches items via API (`pageItemsApi`), renders checkboxes, saves selection via `pageSaveApi`.

**ShowBottomSheet** — Action that invokes `WoltModalSheet.show()` with responsive type detection; wraps child in `SingleChildScrollView` and `ModalScrollController`.

## Real code flow

1. JSON action fires: `{"actionType": "showBottomSheet", "bottomSheet": {...}}`
2. `ShowBottomSheet.execute()` reads `action['bottomSheet']` config.
3. Calls `cubit.miFactory.build(bottomSheet, cubit, widgetArgs)`.
4. Factory detects `component: "MiBottomSheet"`, routes to `IMiBottomSheetBuilder`.
5. Builder reads `bottomSheetType` key, matches against `MiListBottomSheetBuilder.typeValue`, etc.
6. Reassigns `component['component']` to matched builder name (e.g., `"listBottomSheet"`).
7. Calls `factory.resolve(component, cubit, widgetArgs)` to instantiate the concrete builder.
8. `WoltModalSheet.show()` displays the built widget; automatically picks bottom-sheet or side-sheet based on screen size.

## Gotchas

- **Component reassignment:** IMiBottomSheetBuilder must mutate `component['component']` before calling `factory.resolve()` — this tells the factory which concrete builder to invoke.
- **Silent fail on unknown type:** If `bottomSheetType` doesn't match any registered type, returns `SizedBox.shrink()` (no error thrown).
- **Scroll controller:** Content is always wrapped in `SingleChildScrollView` with `ModalScrollController.of(context)` to prevent nested scroll issues.
