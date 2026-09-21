# Conventions

← [Developer guide](README.md)

## Folder structure

Each component lives in its own folder under `lib/src/core/uiComponents/`:

```
uiComponents/
├── MiButton/
│   ├── MiButton.dart          (main widget class)
│   └── MiButton**/             (optional: nested components like MiMicButton/)
├── MiTextFormField/
│   └── MiTextFormField.dart
├── MiLargeCard/
│   └── MiLargeCard.dart
└── ... (100+ components)
```

**One folder per component type.** Nested components (e.g., MiMicButton under MiButton) get their own subfolder.

## File naming

**Main widget file:** `<ComponentName>.dart` (PascalCase, matches component name).

**Builder file (old pattern, deprecated):** `<ComponentName>Builder.dart` for components implementing `IMiWidgetBuilder`.

**Exports:** Import builders in `MiFactory.dart` directly from component files.

## Component class structure

All modern components (since ~2024) follow this pattern:

```dart
// File: MiButton.dart
class MiButton extends MiStatelessWidget {
  // 1. Define Param fields for all props
  final Param<dynamic, dynamic> action = const Param('actionName');
  final Param<dynamic, dynamic> label = const Param('label');
  final Param<Color, String> borderColor = const Param('borderColor');
  
  // 2. Declare JSON component key
  static const String componentName = 'button';
  @override
  String get getComponentName => componentName;
  
  // 3. Main constructor
  const MiButton({
    super.key,
    required super.componentConfig,
  });
  
  // 4. Builder constructor (called by MiFactory)
  const MiButton.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);
  
  // 5. (Optional) Internal constructor for programmatic use
  MiButton.internal({
    MiCubit? cubit,
    Map? widgetArgs,
    dynamic label,
    // ... all Params as named args
  }) : super(
    componentConfig: ComponentConfig(
      cubit: cubit,
      widgetArgs: widgetArgs,
      config: { 'label': label, ... },
    ),
  );
  
  // 6. Implement buildWidget() to render
  @override
  Widget buildWidget(BuildContext context) {
    var resolvedLabel = resolveParam(label);
    var resolvedBorder = resolveParam(borderColor);
    return Container(...);
  }
}
```

## Param field patterns

All props must be declared as `Param` fields with:
- **Key name:** Matches JSON field name (e.g., `'actionName'` for `"actionName"` in JSON)
- **Type pair:** `Param<T, E>` where `T` is the resolved Dart type, `E` is the JSON type (usually String or dynamic)
- **Optional helper:** Converts E → T (e.g., `DoubleHelper.get`, `ColorHelper.get`, `EdgeInsetsHelper.get`)
- **Optional defaults:** Applied when JSON omits the prop

```dart
// Simple string prop
final Param<String, String> label = const Param('label');

// Prop with type conversion
final Param<double, num> borderRadius = 
    const Param('borderRadius', helper: DoubleHelper.get);

// Prop with color resolution
final Param<Color, String> borderColor = const Param('borderColor');
// resolveParam(borderColor) calls resolveColor() automatically for Color type

// Prop with default
final Param<bool, bool> enabled = const Param('enabled', defaultValue: true);

// Non-nullable (requiresBuild = true for nested components)
final Param<Widget, Map> child = 
    const Param('child', nullable: false, requiresBuild: true);
```

## Building nested components

When a prop is itself a component (widget), use `buildComponent()` or `IMiWidgetBuilder.applyDefault()`:

```dart
@override
Widget buildWidget(BuildContext context) {
  // Build a nested component from a config
  Widget? label = buildComponent(getRawValue(labelConfig));
  
  // Or auto-wrap a string
  Map? textConfig = IMiWidgetBuilder.applyDefault(
    item: label,
    componentName: MiText.componentName,
    defaults: { 'size': 16, 'color': 'primary' },
  );
  Widget? renderedLabel = buildComponent(textConfig);
  
  return Column(children: [renderedLabel, ...]);
}
```

## Action handling

Components that accept actions (buttons, inputs, etc.) should:
1. Define a `Param` for the action: `final Param<dynamic, dynamic> action = const Param('actionName');`
2. Resolve it: `var resolvedAction = resolveParam(action);`
3. Fire it on user interaction:
   ```dart
   cubit?.invokeAction(
     action: resolvedAction,
     widgetArgs: widgetArgs,  // Pass scoped vars to the action handler
   );
   ```

## Registration checklist

When adding a new component:
1. Create `lib/src/core/uiComponents/MiMyComponent/MiMyComponent.dart`
2. Extend `MiStatelessWidget` or `MiStatefulWidget`
3. Define all props as `Param` fields
4. Implement `buildWidget()` to render Flutter UI
5. Add to `MiFactory._coreNewBuilders` map:
   ```dart
   MiMyComponent.componentName: MiMyComponent.builder,
   ```
6. Add to category documentation (e.g., `base-and-buttons.md`)
7. Add test coverage in `test/` (see `test/AGENTS.md` for patterns)

---

## Related docs

- [Extending](extending.md) — step-by-step walkthrough
- [component-registry.md](../3-implementation/component-registry.md) — how registration works internally
