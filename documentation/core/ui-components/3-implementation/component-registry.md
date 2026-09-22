# Component registry

← [Implementation details](README.md)

## Registration layers

MiFactory maintains **two separate registries** to support old and new component patterns:

### _coreBuilders (deprecated)

Old builder interface. ~20 components still use this; being phased out.

```dart
static const Map<String, IMiWidgetBuilder> _coreBuilders = {
  MiConditionBuilder.componentName: MiConditionBuilder(),
  IMiBottomSheetBuilder.componentName: IMiBottomSheetBuilder(),
  MiDropdownBuilder.componentName: MiDropdownBuilder(),
  MiCheckboxBuilder.componentName: MiCheckboxBuilder(),
  // ... others
};
```

Each builder is a **singleton instance** implementing `IMiWidgetBuilder`. The `build()` method receives the JSON config and returns a Widget.

```dart
abstract class IMiWidgetBuilder {
  Widget? build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  );
}
```

### _coreNewBuilders (modern)

Modern builder pattern. All new components use this.

```dart
static const Map<String, Widget Function(ComponentConfig)> _coreNewBuilders = {
  MiText.componentName: MiText.builder,
  MiButton.componentName: MiButton.builder,
  MiColumn.componentName: MiColumn.builder,
  MiRow.componentName: MiRow.builder,
  PageLayout.componentName: PageLayout.builder,
  MiLargeCard.componentName: MiLargeCard.builder,
  // ... 100+ components
};
```

Each builder is a **static function** (or named constructor) that takes `ComponentConfig` and returns a Widget.

```dart
class MiButton extends MiStatelessWidget {
  const MiButton.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);
      
  static const String componentName = 'button';
}
```

## Lookup and instantiation

When `MiFactory.build()` is called with a JSON component:

```dart
Widget? build(
  Map? component,
  MiCubit cubit,
  [Map? widgetArgs]
) {
  if (component == null) return null;
  
  // 1. Try old builders first
  Widget? widget = _builders[component['component']]
      ?.build(component, this, cubit, widgetArgs ?? {});
  if (widget != null) return widget;
  
  // 2. Try new builders
  Widget Function(ComponentConfig)? builder =
      _newBuilders[component['component']];
  if (builder != null) {
    return builder(ComponentConfig(
      config: component,
      cubit: cubit,
      widgetArgs: widgetArgs,
    ));
  }
  
  // 3. Not found
  return null;
}
```

**Key steps:**
1. Extract `component['component']` — the type string (e.g., `"button"`)
2. Look up in `_builders` (old) or `_newBuilders` (modern)
3. If found, call the builder with config + context
4. If not found, return null (component silently skips)

## addBuilders() and MiFactory.custom()

Apps can register **custom components** at runtime:

```dart
// Add custom builders after factory creation
factory.addBuilders(
  additionalBuilders: {
    'myCustomButton': MyCustomButtonBuilder(),
  },
);

// Or at factory construction
MiFactory.custom(
  additionalBuilders: {...},
  additionalNewBuilders: {...},
);
```

Custom builders are merged into the existing maps. **Later registrations override earlier ones** (standard map merge semantics).

## ComponentConfig structure

The wrapper passed to modern builders:

```dart
class ComponentConfig extends Equatable {
  final Map? config;          // The JSON config map
  final MiCubit? cubit;       // State & action handler access
  final Map? widgetArgs;      // Scoped variables from parent
  
  const ComponentConfig({
    this.config,
    this.cubit,
    this.widgetArgs,
  });
}
```

Modern builders (MiStatelessWidget, MiStatefulWidget) store this and use it to:
- Extract prop values from `config`
- Access cubit methods for state/actions
- Resolve `${}` bindings against `widgetArgs` and state data

## resolve() — handling conditions and lists

Beyond `build()`, MiFactory also has a `resolve()` method for recursive structure traversal:

```dart
dynamic resolve(dynamic component, MiCubit cubit, Map widgetArgs) {
  if (component == null) return null;
  
  // 1. If it's a component map, build it
  if (component is Map && component['component'] != null) {
    return build(component, cubit, widgetArgs);
  }
  
  // 2. If it has a condition, convert to MiCondition and resolve
  if (component is Map && component['condition'] != null) {
    Map newComponent = {
      "component": MiConditionBuilder.componentName,
      "widgetCondition": component,
    };
    return resolve(newComponent, cubit, widgetArgs);
  }
  
  // 3. If it's a list, resolve each item
  if (component is List) {
    return component.map((e) => resolve(e, cubit, widgetArgs)).toList();
  }
  
  // 4. Return raw value
  return component;
}
```

This allows JSON structures like:

```json
[
  { "component": "text", "text": "Item 1" },
  { "condition": "...", "true": {...}, "false": {...} },
  { "component": "divider" }
]
```

All three items are recursively resolved into widgets or conditional blocks.

## Dispatch location

All component types in mEye route through `MiFactory.build()` or `MiFactory.resolve()`. The factory is:
- Instantiated once per app (stored in MiCubit)
- Accessed by all components via `cubit.miFactory`
- Extended by clients via `MiFactory.custom()`

---

**Related:**
- [Architecture](../2-developer-guide/architecture.md) — high-level pipeline
- [Conventions](../2-developer-guide/conventions.md) — how to structure new components
