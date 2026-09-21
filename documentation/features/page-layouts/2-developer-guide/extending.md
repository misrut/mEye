# Extending — adding a new page-layout type

## Steps to add a new layout

### 1. Choose base class

Decide what your layout inherits from:
- **PageLayout** — for new top-level containers (single pane, custom shapes)
- **NestedListPageLayout** — if you need two-level list machinery with grouping

### 2. Create folder and files

```
lib/src/features/<yourType>/
  ├── ui/
  │   └── <YourType>PageLayout.dart
  ├── cubit/
  │   └── <YourType>Cubit.dart  (if custom logic needed)
  └── README.md  (brief; link to docs)
```

### 3. Define the layout class

```dart
import 'package:meye/src/core/uiComponents/PageLayout/PageLayout.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';

class YourTypePageLayout extends PageLayout {
  // Declare params for each JSON config field
  final Param<Widget, Map> header = const Param('header', requiresBuild: true);
  final Param<List, List> body = const Param('body');
  final Param<String, String> customField = const Param('customField');

  static const String componentName = 'yourTypePageLayout';
  static const String typeValue = 'yourType';

  @override
  String get getComponentName => componentName;

  const YourTypePageLayout({
    super.key,
    required super.componentConfig,
  });

  const YourTypePageLayout.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  @override
  Widget buildPageLayout(BuildContext context, MiState state) {
    // Main build logic here
    return MyLayout(...);
  }

  @override
  Widget responsiveWrapper(BuildContext context, Widget page) {
    // Wrap for responsive behavior (web scroll, side panes, etc.)
    return page;  // or custom wrapper
  }
}
```

### 4. Register in MiFactory

Add to the component factory (usually in a central factory file or AGENTS.md):

```dart
// In MiFactory or a mixin:
static const Map<String, WidgetBuilder> components = {
  // ... existing
  'yourTypePageLayout': (config) => YourTypePageLayout(componentConfig: config),
};
```

Document the registration in the `Sync-set` (if using AGENTS.md leaf structure).

### 5. Test the layout

Create a page.json to test:

```json
{
  "pageLayout": "yourTypePageLayout",
  "customField": "test value",
  "header": { "component": "MiText", "text": "My Layout" },
  "body": [
    { "component": "MiText", "text": "Content" }
  ]
}
```

### 6. Document

- High-level concept in `documentation/features/page-layouts/1-functional-guide/concepts.md`
- Add to layout catalog in `documentation/features/page-layouts/3-implementation/layout-catalog.md`
- Note any gotchas in `deviations-from-plan.md`

## Example: extending NestedListPageLayout

If you want a two-level list with custom behavior (like OrderingPageLayout):

```dart
class MyCustomPageLayout extends NestedListPageLayout {
  final Param<Map, Map> myConfig = const Param('myConfig');

  @override
  double get bottomPadding => 200;  // Custom sheet height

  @override
  Widget responsiveWrapper(BuildContext context, Widget page) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (ResponsiveBuilder.getLayoutType(constraints.maxWidth) == LayoutType.compact) {
          return page;  // Mobile: no pane
        }
        // Tablet+: add side pane
        return Row(
          children: [Expanded(child: page), _buildCustomPane()],
        );
      },
    );
  }

  @override
  List<Widget> buildPopups({...}) {
    // Mobile bottom sheet
    return [Align(alignment: Alignment.bottomCenter, child: _buildCustomPane())];
  }

  Widget _buildCustomPane() => Container(...);
}
```

Key points:
- Inherit all params from NestedListPageLayout automatically
- Override `bottomPadding` to adjust sheet/pane sizes
- Use `ResponsiveBuilder.getLayoutType()` to detect breakpoints
- Implement `responsiveWrapper()` for side panes and `buildPopups()` for sheets
