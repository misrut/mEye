# Deviations from plan

← [Implementation details](README.md)

Real gotchas, incomplete implementations, and legacy code you may encounter while working with mEye components.

## Deprecated base classes still in use

**MiStatelessWidgetDeprecated** and **MiStatefulWidgetOld** are scheduled for removal by end of February 2025. Several components still extend these:

- **MiQuantityButton** — deprecated base, uses old Param system
- **MiSliderButton** — deprecated base, depends on external `slider_button` plugin (maintenance risk)

**Action:** Plan migration to `MiStatelessWidget` / `MiStatefulWidget` before deadline.

## Builder registry split (two maps)

The factory has **two independent registries** (`_coreBuilders` for old `IMiWidgetBuilder` implementations, `_coreNewBuilders` for modern static builders). This creates:

- **No unified lookup:** You must know which registry a component uses
- **Namespace conflict possible:** An old and new component with the same name would collide (though this hasn't happened)
- **Testing complexity:** Tests must mock both builder types

**Example:** MiConditionBuilder lives in `_coreBuilders` (old interface); MiButton lives in `_coreNewBuilders` (modern). If you search for "condition" or "button" in MiFactory, you must check both maps.

**Future:** All old builders should migrate to modern pattern to unify lookup.

## Legacy commented-out code in MiButtonMenu

**File:** `lib/src/core/uiComponents/MiButtonMenu/MiButtonMenu.dart`

A large `buildWidget()` override is commented out (dead code from an earlier implementation). The current working version is in the parent class. This doesn't break anything but is confusing when reading the source.

**Action:** Remove or document the purpose of the dead code.

## MiConditionBuilder auto-wrapping

The factory auto-converts `{ "condition": "...", "true": {...}, "false": {...} }` into `{ "component": "condition", "widgetCondition": {...} }`:

```dart
if (component is Map && component['condition'] != null) {
  Map newComponent = {
    "component": MiConditionBuilder.componentName,
    "widgetCondition": component,
  };
  return resolve(newComponent, cubit, widgetArgs);
}
```

This means you **can use condition shorthand without naming "component"** — but it's implicit behavior. Pages using shorthand condition syntax rely on this factory-level transformation.

## ImageCarousel and ImagePickerBuilder inconsistency

**MiImageCarousel:**
- Registered in `_coreNewBuilders` as `MiImageCarouselBuilder.componentName`
- Actually named `MiImageCarousalBuilder` (note the spelling: "Carousal" not "Carousel")
- JSON key is `"imageCarousel"` (correct spelling)

**MiImagePicker:**
- Registered in `_coreNewBuilders` as `MiImagePicker.componentName`
- JSON key is `"imagePicker"`

The mismatch (typo in class name but correct JSON key) works but is confusing when searching source code.

## MiTextFormField does not auto-focus

Unlike standard Flutter TextFormField, **MiTextFormField does not support autofocus**. If you need autofocus behavior, you must:
1. Extend MiTextFormField to accept an `autoFocus` Param
2. Pass it to the underlying Flutter TextFormField
3. Register your extension in MiFactory.custom()

## PageLayout variants (many, not fully documented)

The library has **many PageLayout subtypes:**
- `PageLayout` (base)
- `DefaultPageLayout`
- `CardWithBgPageLayout`
- `MapPageLayout`
- `ChatPageLayout`
- `ListPageLayout`
- `NestedListPageLayout`
- `FilterPageLayout`
- `OrderingPageLayout`
- `PurchaseOrderingPageLayout`

Each has its own component, registration, and folder. The [layout-and-navigation.md](../layout-and-navigation.md) category doc lists them, but deep customization requires reading each class's source.

**Finding variants:** Search `lib/src` for `*PageLayout*.dart` to see all variants.

## Theme resolution cascades but doesn't document defaults

When resolving a prop, the cascade is:
1. JSON value
2. Param default
3. Component theme override (from `themeRepository.getComponentTheme()`)
4. null

But **component themes are not documented**. To see what defaults apply, you must:
1. Read the Param field definition (e.g., `Param<String, String> type = const Param('type');`)
2. Check the Param's `defaultValue` (e.g., `defaultValue: "filled"`)
3. Or read the component theme in cubit initialization (likely in app/main or config)

**Future:** Document all component theme defaults in a centralized config file.

## List binding in loop context

When a ListBuilder iterates, it passes `widgetArgs['keys']` to track nesting depth:

```dart
// In MiListView.builder:
Map itemWidgetArgs = {
  'keys': [...(widgetArgs?['keys'] ?? []), 'items'],
  'item': item,
};
```

This is **undocumented and complex**. Child components don't directly use it; WidgetHelper uses it to construct qualified key paths. If you're debugging loop binding issues, check how `keys` is built up the component tree.

## Condition shorthand gotcha

```json
{
  "condition": "${formValid}",
  "true": { "component": "text", "text": "Valid" },
  "false": { "component": "text", "text": "Invalid" }
}
```

The **`condition` field is NOT a binding** — it's treated as-is. If you need to bind a condition, use:

```json
{
  "condition": "formValid",
  "true": { ... },
  "false": { ... }
}
```

(No `${}`). This is counter-intuitive and not clearly documented anywhere.

## ReorderableListView has limited documentation

**MiReorderListBuilder** wraps Flutter's ReorderableListView but the mEye integration (how to hook up reorder callbacks, state updates) is not documented. See the source directly: `lib/src/core/uiComponents/MiReorderList/MiReorderListBuilder.dart`.

## StatefulWidget internal state management

Old components extending **MiStatefulWidgetOld** use `StateVariable<T>` lists to manage internal state:

```dart
List<StateVariable> stateVariables = [];
stateVariables.add(StateVariable('count', 0));

// Later: get('count') and update('count', newValue)
```

This pattern is **verbose and not migrated to modern components**. Don't use it for new code.

---

## Summary: Known issues to watch

| Issue | Workaround | Priority |
|-------|-----------|----------|
| Deprecated base classes still in use | Plan migration before Feb 2025 | High |
| Two builder registries | Check both maps when debugging | Medium |
| MiImageCarousel spelling | Just know the class name has typo | Low |
| Theme defaults not documented | Read source code for each component | Medium |
| Condition shorthand vs. binding confusion | Use `condition: "fieldName"` (no `${}`) | High |
| ReorderList limited docs | Refer to source | Low |
| MiTextFormField no autofocus | Extend if needed | Low |

---

**Related:**
- [component-registry.md](component-registry.md) — understand the registry split
- [Architecture](../2-developer-guide/architecture.md) — how theme resolution works
