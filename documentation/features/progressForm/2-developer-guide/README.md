# Progress Form — Developer Guide

State-driven multi-step form component. `MiProgressFormBuilder` constructs `MiProgressForm`, which manages section/page indices via cubit state, renders responsive sidebar + body, and handles Next/Previous navigation with action chaining.

## Architecture at a glance

```
MiProgressFormBuilder (factory builder)
  → MiProgressForm (stateless widget)
    → Sidebar (desktop) / Linear Progress (mobile)
    → Body (fields from current page)
    → Navigation Buttons (Next / Previous)
```

## Key classes

**MiProgressFormBuilder** — Factory builder; extracts config and passes to MiProgressForm.

**MiProgressForm** — Stateless widget that:
- Tracks current section/page via state keys (`${sectionIndex}`, `${pageIndex}`).
- Resolves section/page hierarchy.
- Renders sidebar or linear progress based on layout type.
- Builds field grid from current page.
- Manages Next/Previous actions with optional validation.

**MiSliverAppBar / Page header** — Not part of form; typically wraps form in parent.

## Real code flow

1. `MiProgressFormBuilder.build()` reads `sections`, `mainTitle`, `mainSubTitle` from component config.
2. Passes to `MiProgressForm` as `ParamDeprecated` wrappers.
3. `MiProgressForm.buildWidget()` streams cubit state; on each update:
   - Gets current section index from `cubit.getData(sectionIndexKey)`.
   - Gets current page index from `cubit.getData(pageIndexKey)`.
   - Resolves section/page hierarchy (`resolvedSections`, `resolvedPages()`).
   - Renders sidebar (if not compact) with progress indicators.
   - Renders body with fields from current page.
   - Renders Next/Previous buttons at bottom.
4. On Next: Calls `validateForm` action, then `onNext` action (if defined), then updates page/section indices.
5. On Previous: Calls `onPrevious` action (if defined), then decrements indices.
6. Back button (WillPopScope) triggers same behavior as Previous.

## Key state patterns

- **Section index:** Integer stored in cubit state; key `"${sectionIndex}"`.
- **Page index:** Integer stored in cubit state; key `"${pageIndex}"`.
- Both indices are reset/incremented via `updateData` action in action chains.

Example action chain (next button):

```json
{
  "nextButton": {
    "onNext": [
      {
        "actionType": "validateForm"
      },
      {
        "actionType": "customAction"
      },
      {
        "actionType": "updateData",
        "key": "${pageIndex}",
        "value": "<calculated_next_page>"
      }
    ]
  }
}
```

## Responsive layout logic

```dart
switch (layoutType) {
  case LayoutType.compact:
    sidebarWidth = 0;
    bodyWidth = constraints.maxWidth;
    // Linear progress bar rendered at top of body
    break;
  case LayoutType.medium:
    if (!hideSidebar) {
      sidebarWidth = 320;
      bodyWidth = constraints.maxWidth - sidebarWidth;
    }
    break;
  case LayoutType.expanded || LayoutType.large || LayoutType.extraLarge:
    if (!hideSidebar) {
      sidebarWidth = constraints.maxWidth * 0.34;
      bodyWidth = constraints.maxWidth * 0.66;
    }
    break;
}
```

If `hideSidebar: true`, sidebar is skipped at all layout sizes.

## Gotchas

- **No built-in validation:** Form does NOT validate on next-step automatically. Use `validateForm` action in `onNext` chain.
- **State persistence:** Section/page indices stored in cubit state, not form; clearing cubit state resets form progress.
- **Linear progress calculation:** Progress bar shows `(progress + 1) / total` steps across all sections combined.
- **Section/page refs:** Use `${sectionIndex}` and `${pageIndex}` in field configs to bind to current indices; these resolve at render time.
