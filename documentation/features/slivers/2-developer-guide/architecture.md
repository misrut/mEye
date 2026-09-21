# Sliver App Bar — Architecture

## File structure

```
lib/src/features/slivers/
└── MiSliverAppBar/
    ├── MiSliverAppBarBuilder.dart    # Factory builder
    └── MiSliverAppBar.dart           # Widget implementation
```

Only 2 files; all rendering and animation logic is in `MiSliverAppBar`.

## MiSliverAppBarBuilder

**File:** `MiSliverAppBar/MiSliverAppBarBuilder.dart`

Factory builder that extracts config and passes to widget:

```dart
@override
Widget build(Map component, MiFactory factory, MiCubit cubit, Map widgetArgs) {
  return MiSliverAppBar(
    title: ParamDeprecated.nullable<dynamic, dynamic>(component['title']),
    onTapAction: ParamDeprecated.nullable<String, String>(component['profileTapAction']),
    backButtonRoute: ParamDeprecated.nullable<String, String>(component['backButtonRoute']),
    trailingButtons: ParamDeprecated.nullable<List, List>(
        factory.resolve(component['trailingButtons'], cubit, widgetArgs)),
    tabBarButtons: ParamDeprecated.nullable<List, List>(component['tabBarButtons']),
    pinnedComponent: ParamDeprecated.nullable<Widget, Map>(
        factory.resolve(component['pinnedComponent'], cubit, widgetArgs)),
    expandedComponent: ParamDeprecated.nullable<Widget, Map>(
        factory.resolve(component['expandedComponent'], cubit, widgetArgs)),
    // ... layout params
  );
}
```

- **componentName:** `"sliverAppBar"`
- Parses standard layout params (color, width, padding, margin, alignment).
- Resolves `trailingButtons` and component widgets via factory.

## MiSliverAppBar

**File:** `MiSliverAppBar/MiSliverAppBar.dart`

Wraps `SliverAppBarBuilder` from the external `sliver_app_bar_builder` package:

### Build method structure

```dart
@override
Widget build(BuildContext context) {
  var resolvedBackButtonRoute = resolveParam(backButtonRoute);
  var resolvedTrailingButtons = resolveParam(trailingButtons) ?? [];
  var resolvedTabBarButtons = resolveParam(tabBarButtons) ?? [];
  
  bool canPop = GoRouter.of(context).canPop();
  
  // Resolve title as MiText widget with defaults
  Map? titleConfig = IMiWidgetBuilder.applyDefault(
    item: resolveParam(title),
    componentName: MiText.componentName,
    defaults: {
      'size': 24,
      'weight': 600,
      'color': "onSurface",
    },
  );
  Widget? resolvedTitle;
  if (titleConfig != null) {
    resolvedTitle = cubit?.miFactory.build(titleConfig, cubit!, widgetArgs);
  }
  
  return SliverAppBarBuilder(
    barHeight: 60,
    initialContentHeight: 70,
    initialBarHeight: 0,
    backgroundColorAll: Colors.transparent,
    floating: true,
    pinned: true,
    contentBuilder: (context, expandRatio, contentHeight, centerPadding, overlapsContent) {
      // Expanded area with fade + pinned bar
    },
  );
}
```

### Expanded content builder

Renders in response to scroll:

```dart
contentBuilder: (BuildContext context, double expandRatio, ...) {
  return Container(
    height: contentHeight,
    decoration: BoxDecoration(
      color: resolveParam(color) ?? resolveColor('primary99'),
      borderRadius: BorderRadius.vertical(
        bottom: Radius.circular(24 * expandRatio),  // Animates with expand
      ),
      boxShadow: CustomTheme.shadow200,
    ),
    child: Stack(
      children: [
        // Expanded content (fades via expandRatio^3 opacity)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: SizedBox(
            height: contentHeight,
            child: FittedBox(
              fit: BoxFit.fitWidth,
              alignment: Alignment.bottomCenter,
              child: Opacity(
                opacity: expandRatio * expandRatio * expandRatio,  // Cubic fade
                child: SizedBox(
                  child: Row(
                    // Tab buttons
                    children: [
                      for (var i = 0; i < resolvedTabBarButtons.length; i++)
                        Expanded(
                          child: _buildAppBarCard(
                            expandRatio: expandRatio,
                            label: resolvedTabBarButtons[i]['label'],
                            icon: resolvedTabBarButtons[i]['icon'],
                            focus: resolvedTabBarButtons[i]['focus'] ?? false,
                            action: resolvedTabBarButtons[i]['action'],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        // Pinned bar (always visible)
        Container(
          alignment: Alignment.centerLeft,
          height: 60,
          child: Row(
            children: [
              // Back button (if canPop)
              if (canPop)
                GestureDetector(
                  onTap: () => GoRouter.of(context).pop(),
                  child: Icon(...),
                ),
              // Title
              Expanded(
                child: Text(
                  resolvedTitle,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
              ),
              // Trailing buttons
              for (var button in resolvedTrailingButtons)
                button,  // Widget
            ],
          ),
        ),
      ],
    ),
  );
}
```

### Tab card builder

Renders individual tab button:

```dart
Widget _buildAppBarCard({
  required double expandRatio,
  required String label,
  required String icon,
  required bool focus,
  required Map action,
}) {
  return GestureDetector(
    onTap: () => cubit?.invokeAction(action: action, widgetArgs: widgetArgs),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: focus ? resolveColor('primaryContainer') : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          MiIcon.builder(ComponentConfig(
            cubit: cubit,
            config: {'icon': icon, 'color': focus ? 'onPrimaryContainer' : 'outline'},
          )),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(...)),
        ],
      ),
    ),
  );
}
```

## Scroll behavior

The underlying `SliverAppBarBuilder` package handles all scroll mechanics:
- `floating: true` — bar floats back to top when scrolling up.
- `pinned: true` — bar stays pinned at top when scrolling down.
- `expandRatio` parameter auto-calculated as user scrolls.

No custom scroll listener needed.

## Integration points

- **MiFactory:** Registers `MiSliverAppBarBuilder`.
- **MiCubit:** Provides `miFactory`, `themeRepository`, `context`, `invokeAction()`.
- **GoRouter:** Required for back button (`canPop()` check) and navigation.
- **MiText:** Default widget for title if provided as string; other components resolved via factory.
- **Theme:** Colors resolved via `cubit.themeRepository.helper.get()`.
