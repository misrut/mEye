# Extending the component library

← [Developer guide](README.md)

**Step-by-step: Add a new UI component to mEye.**

Suppose you need a custom `MiRatingPicker` (5-star rating widget).

## 1. Design the JSON interface

Decide what props your component accepts and what actions it fires.

**Target JSON:**
```json
{
  "component": "ratingPicker",
  "value": "${rating}",
  "maxStars": 5,
  "color": "primary",
  "actionName": "setRating"
}
```

**Props:**
- `value` — current rating (int 0-5); supports binding `${...}`
- `maxStars` — total stars to display (default 5)
- `color` — star color name (e.g., "primary", "warn")
- `actionName` — action to fire when user taps a star

## 2. Create the component file

Create `lib/src/core/uiComponents/MiRatingPicker/MiRatingPicker.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/core/uiComponents/MiStatelessWidget.dart';

class MiRatingPicker extends MiStatelessWidget {
  // 1. Define Param fields for all props
  final Param<int, int> value = const Param('value', defaultValue: 0);
  final Param<int, int> maxStars = const Param('maxStars', defaultValue: 5);
  final Param<Color, String> color = const Param('color');
  final Param<dynamic, dynamic> action = const Param('actionName');
  
  // 2. Declare component key
  static const String componentName = 'ratingPicker';
  @override
  String get getComponentName => componentName;
  
  // 3. Constructors
  const MiRatingPicker({
    super.key,
    required super.componentConfig,
  });
  
  const MiRatingPicker.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);
  
  MiRatingPicker.internal({
    MiCubit? cubit,
    Map? widgetArgs,
    int? value,
    int? maxStars,
    String? color,
    dynamic actionName,
  }) : super(
    componentConfig: ComponentConfig(
      cubit: cubit,
      widgetArgs: widgetArgs,
      config: {
        'value': value,
        'maxStars': maxStars,
        'color': color,
        'actionName': actionName,
      },
    ),
  );
  
  // 4. Build the widget
  @override
  Widget buildWidget(BuildContext context) {
    var resolvedValue = resolveParam(value);
    var resolvedMaxStars = resolveParam(maxStars);
    var resolvedColor = resolveParam(color);
    var resolvedAction = resolveParam(action);
    
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(resolvedMaxStars ?? 5, (index) {
        bool isFilled = (resolvedValue ?? 0) > index;
        return GestureDetector(
          onTap: () {
            if (resolvedAction != null) {
              cubit?.invokeAction(
                action: resolvedAction,
                widgetArgs: {
                  ...?widgetArgs,
                  'rating': index + 1,
                },
              );
            }
          },
          child: Icon(
            isFilled ? Icons.star : Icons.star_border,
            color: resolveColor(resolvedColor ?? 'primary'),
            size: 24,
          ),
        );
      }),
    );
  }
}
```

## 3. Register with MiFactory

Edit `lib/src/core/MiFactory.dart`:

```dart
import 'package:meye/src/core/uiComponents/MiRatingPicker/MiRatingPicker.dart';

class MiFactory {
  static const Map<String, Widget Function(ComponentConfig)> _coreNewBuilders = {
    // ... existing entries ...
    MiRatingPicker.componentName: MiRatingPicker.builder,
  };
}
```

## 4. Add documentation

Update the category doc file (e.g., `documentation/core/ui-components/media-data-misc.md`) to add an entry for your component:

```markdown
### MiRatingPicker

Interactive 5-star (or N-star) rating picker.

**Location:** `lib/src/core/uiComponents/MiRatingPicker/MiRatingPicker.dart`

**JSON component key:** `"ratingPicker"`

- `value` — current rating (0 to maxStars); supports binding `${...}` to state
- `maxStars` — number of stars to display (default 5)
- `color` — star color name (default "primary")
- `actionName` — action to invoke on star tap; receives `rating` (1-indexed) in widgetArgs
- **Example:** User taps star 3 → fires action with `widgetArgs['rating'] = 3`
```

## 5. Test it

Create `test/src/core/uiComponents/MiRatingPicker/mi_rating_picker_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/uiComponents/MiRatingPicker/MiRatingPicker.dart';

void main() {
  group('MiRatingPicker', () {
    testWidgets('renders stars and fires action on tap', (tester) async {
      // Setup cubit, component config, JSON
      // Build widget
      // Verify star count
      // Tap a star
      // Verify action was invoked
    });
  });
}
```

See `test/AGENTS.md` for test patterns and framework setup.

## 6. Use in a page

In any page.json that includes this component in its builder:

```json
{
  "component": "column",
  "children": [
    {
      "component": "text",
      "text": "Rate this item:"
    },
    {
      "component": "ratingPicker",
      "value": "${currentRating}",
      "maxStars": 5,
      "color": "primary",
      "actionName": "updateRating"
    }
  ]
}
```

When the user taps a star, `updateRating` fires with the chosen rating in `widgetArgs`.

---

## Troubleshooting

**Component not rendering?**
- Check that `componentName` is added to `MiFactory._coreNewBuilders`
- Verify JSON `"component"` field matches exactly (case-sensitive)
- Check that `buildWidget()` returns a non-null Widget

**Props not resolving?**
- Ensure `Param` key matches JSON field name
- Check `cubit.state.data` contains the binding key (e.g., `currentRating` for `${currentRating}`)
- Verify Param type pair `<Dart, JSON>` is correct

**Action not firing?**
- Confirm `actionName` prop is defined and resolved
- Verify action handler is registered in cubit
- Check `widgetArgs` is passed when calling `cubit.invokeAction()`

---

**Related docs:**

- [Conventions](conventions.md) — detailed patterns
- [component-registry.md](../3-implementation/component-registry.md) — how the factory works
