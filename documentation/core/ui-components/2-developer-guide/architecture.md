# Architecture

← [Developer guide](README.md) · [UI Components overview](../INDEX.md)  
**Plain English:** [Concepts](../1-functional-guide/concepts.md)

---

## JSON to widget: the MiFactory pipeline

**MiFactory** (`lib/src/core/MiFactory.dart`) is a registry + dispatcher. It owns two builder maps and a `resolve()` method that turns JSON configs into Flutter widgets.

### Component lookup

```dart
Widget? build(Map? component, MiCubit cubit, [Map? widgetArgs]) {
  Widget? widget = _builders[component['component']]?.build(...);  // Old builders
  if (widget != null) return widget;
  
  Widget Function(ComponentConfig)? builder = _newBuilders[component['component']];
  if (builder != null) return builder(ComponentConfig(...));  // New builders
  
  return null;
}
```

When building `{ "component": "button", "label": "Click" }`:
1. Look up `"button"` in `_coreNewBuilders` → finds `MiButton.builder`
2. Wrap JSON in `ComponentConfig(config: {...}, cubit: cubit, widgetArgs: widgetArgs)`
3. Call `MiButton.builder(componentConfig)` → returns a Flutter widget

### Prop resolution (the resolve pipeline)

Each component defines `Param` fields:

```dart
class MiButton extends MiStatelessWidget {
  final Param<Color, String> borderColor = const Param('borderColor');
  final Param<String, String> type = const Param('type');
  
  @override
  Widget buildWidget(BuildContext context) {
    var resolved = resolveParam(type);  // Calls WidgetHelper.resolveParam()
    // ...
  }
}
```

**WidgetHelper.resolveParam()** does:
1. Extract the raw value from `componentConfig.config['type']`
2. Call `resolve()` to expand `${}` bindings:
   - If value is `"${buttonType}"`, call `DataUtil.getValue()` to look it up in `cubit.state.data`
   - If value is a literal string, return as-is
3. If result is null, check theme defaults
4. If a helper function is defined (e.g., `DoubleHelper.get`), call it to convert type
5. If `T == Color` and result is String, call `resolveColor()` to map color name to Flutter Color
6. Return typed result

### Data binding (${ } expansion)

**DataUtil.getValue()** finds all `${...}` placeholders in a string:

```dart
final RegExp _placeholderPattern = RegExp(r'\${(.*?)}');

// Input: "${user.name}"
// Matches: ["${user.name}"]
// Extracted key: "user.name"
```

Then calls `_getValueByKey()` to resolve the path:
- `"user.name"` → navigate `cubit.state.data['user']['email']`
- `"global.settings.theme"` → look in app-level global data
- `"storage.token"` → read from device storage
- `"root"` → return entire page state
- List indices: `"items[0]"` → cast to list, index with [0]

Supports nested paths with `.` separator and array indexing.

### Nested component building

A prop can be a **string** (auto-wrapped as a Text component) or a **component config** (built recursively).

**IMiWidgetBuilder.applyDefault()** handles this:

```dart
static Map? applyDefault({
  required dynamic item,
  required String componentName,
  required Map defaults,
}) {
  if (item is String) {
    // Wrap string in component config
    return { 'component': componentName, componentName: item, ...defaults };
  } else if (item is Map && item['component'] == componentName) {
    // Merge defaults into existing config
    for (String key in defaults.keys) {
      item[key] ??= defaults[key];
    }
    return item;
  }
  return null;
}
```

Example: MiButton's `label` prop can be:
- A string: `"Click me"` → becomes `{ "component": "text", "text": "Click me", "size": 16 }`
- A Text component: `{ "component": "text", "text": "...", "color": "primary" }` → merged with defaults

## State management integration

MiCubit holds the entire app state. When a component fires an action (via `cubit.invokeAction()`), the handler updates `cubit.state.data`. All listening components (wrapped in `StreamBuilder`) re-render automatically.

**Reactive flow:**
1. User taps a button
2. `MiButton.buildWidget()` calls `cubit.invokeAction(action: 'submitForm')`
3. CubIT handler updates `state.data['formResult'] = {...}`
4. `cubit.stream` emits the new state
5. All `StreamBuilder` wrappers rebuild
6. Components re-run `resolveParam()`, which fetches fresh values from state
7. UI updates reflect new state

See [prop-binding-and-data.md](../3-implementation/prop-binding-and-data.md) for concrete examples.

---

## Related docs

- [Conventions](conventions.md) — folder layout, naming patterns
- [Extending](extending.md) — step-by-step to add a new component
