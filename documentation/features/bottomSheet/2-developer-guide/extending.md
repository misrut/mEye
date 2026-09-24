# Bottom Sheet — Extending with New Sheet Types

The bottom sheet system is designed as an open extension point. Adding a new sheet type requires:

1. Create a new builder class.
2. Register it in the factory.
3. Add the type to the dispatcher.

## Step-by-step: Add a custom sheet type

### 1. Define the new builder class

Create `lib/src/features/bottomSheet/ui/MiCustomBottomSheet/MiCustomBottomSheetBuilder.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:meye/src/core/models/ParamDeprecated.dart';
import 'package:meye/src/core/helpers/DoubleHelper.dart';

import 'MiCustomBottomSheet.dart';

class MiCustomBottomSheetBuilder implements IMiWidgetBuilder {
  static const componentName = 'customBottomSheet';
  static const typeValue = 'customBottomSheet';

  const MiCustomBottomSheetBuilder();

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiCustomBottomSheet(
      cubit: cubit,
      widgetArgs: widgetArgs,
      customParam: ParamDeprecated.nullable<String, String>(
          component['customParam']),
      childComponent: ParamDeprecated.nullable<Map, Map>(
          component['childComponent']),
    );
  }
}
```

### 2. Create the widget class

Create `lib/src/features/bottomSheet/ui/MiCustomBottomSheet/MiCustomBottomSheet.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:meye/src/core/models/ParamDeprecated.dart';
import 'package:meye/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';

class MiCustomBottomSheet extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<String, String>? customParam;
  final ParamDeprecated<Map, Map>? childComponent;

  const MiCustomBottomSheet({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required this.customParam,
    required this.childComponent,
  });

  @override
  Widget buildWidget(BuildContext context) {
    // Custom layout logic here
    return Column(
      children: [
        Text('Custom param: ${resolveParam(customParam)}'),
        cubit?.miFactory.build(childComponent?.value, cubit!, widgetArgs) ??
            const SizedBox.shrink(),
      ],
    );
  }
}
```

### 3. Update the dispatcher

Edit `lib/src/features/bottomSheet/ui/IMiBottomSheet/IMiBottomSheetBuilder.dart`:

```dart
@override
Widget build(
  Map component,
  MiFactory factory,
  MiCubit cubit,
  Map widgetArgs,
) {
  switch (component[typeKey]) {
    case MiListBottomSheetBuilder.typeValue:
      component['component'] = MiListBottomSheetBuilder.componentName;
      return factory.resolve(component, cubit, widgetArgs);
    case MiDefaultBottomSheetBuilder.typeValue:
      component['component'] = MiDefaultBottomSheetBuilder.componentName;
      return factory.resolve(component, cubit, widgetArgs);
    case MiSelectFromListBottomSheetBuilder.typeValue:
      component['component'] = MiSelectFromListBottomSheetBuilder.componentName;
      return factory.resolve(component, cubit, widgetArgs);
    case MiCustomBottomSheetBuilder.typeValue:  // Add this
      component['component'] = MiCustomBottomSheetBuilder.componentName;
      return factory.resolve(component, cubit, widgetArgs);
    default:
      return const SizedBox.shrink();
  }
}
```

### 4. Register in the factory

In your host app's MiFactory setup (typically in `main.dart` or an `init()` method):

```dart
miFactory.register(
  componentName: MiCustomBottomSheetBuilder.componentName,
  builder: MiCustomBottomSheetBuilder(),
);
```

Ensure `MiBottomSheetBuilder` (the dispatcher) is already registered:

```dart
miFactory.register(
  componentName: IMiBottomSheetBuilder.componentName,
  builder: IMiBottomSheetBuilder(),
);
```

### 5. Use in page JSON

```json
{
  "actionType": "showBottomSheet",
  "bottomSheet": {
    "component": "MiBottomSheet",
    "bottomSheetType": "customBottomSheet",
    "customParam": "Hello Custom Sheet",
    "childComponent": {
      "component": "text",
      "text": "Child content"
    }
  }
}
```

## Extension checklist

- [ ] New builder class implements `IMiWidgetBuilder`.
- [ ] Define static `componentName` (used in factory registration) and `typeValue` (used in dispatcher).
- [ ] New widget class extends `MiStatelessWidgetDeprecated` or similar base.
- [ ] Add case in `IMiBottomSheetBuilder.build()` switch statement.
- [ ] Call `component['component'] = YourBuilder.componentName` before `factory.resolve()`.
- [ ] Register new builder in `MiFactory` during app initialization.
- [ ] Test with both compact and large layouts (responsiveness is automatic).

## Design principles

- **Type-driven dispatch:** New types are added as cases in the switch statement; no inheritance hierarchy needed.
- **Builder pattern:** Each sheet type is a separate builder; UI logic stays localized.
- **Silent fail:** Unknown types return `SizedBox.shrink()` instead of throwing — consider logging if needed.
- **Responsive by default:** `ShowBottomSheet` handles responsive display; individual builders focus on content layout.
