# Sliver App Bar — Developer Guide

Collapsible header widget built on `sliver_app_bar_builder` package. `MiSliverAppBarBuilder` factory constructs `MiSliverAppBar`, which renders a two-tier layout: expanded content (fades with scroll) and pinned bar (title, back button, tabs, trailing actions).

## Architecture at a glance

```
MiSliverAppBarBuilder (factory builder)
  → MiSliverAppBar (stateless widget)
    → SliverAppBarBuilder (from package)
      → Expanded content (fades via expandRatio)
      → Pinned bar (title, buttons, tabs)
```

## Key classes

**MiSliverAppBarBuilder** — Factory builder; extracts title, buttons, components from config.

**MiSliverAppBar** — Stateless widget wrapping `SliverAppBarBuilder` from the `sliver_app_bar_builder` package:
- Renders expanded content via `contentBuilder` callback.
- Renders pinned bar with title, back/trailing buttons.
- Supports tab bar with optional icons and focus states.
- Uses `LayoutBuilder` to measure constraints and apply responsive layout.

## Real code flow

1. `MiSliverAppBarBuilder.build()` reads config: title, backButtonRoute, trailingButtons, expandedComponent, tabBarButtons, pinnedComponent.
2. Resolves trailing buttons as Widget list via `factory.resolve()`.
3. Passes to `MiSliverAppBar`.
4. `MiSliverAppBar.build()` instantiates `SliverAppBarBuilder` with:
   - `barHeight: 60` — pinned bar height.
   - `initialContentHeight: 70` — expanded content height.
   - `floating: true, pinned: true` — bar floats/pins on scroll.
   - `contentBuilder` — custom lambda that builds expanded area.
   - Expanded content includes optional tab buttons (faded by `expandRatio`).
   - Pinned bar (bottom 60dp) contains back button, title, trailing buttons.
5. Title resolved as `MiText` widget with default size 24, weight 600, color "onSurface".
6. Back button appears if `GoRouter.of(context).canPop()` is true.
7. Trailing buttons are rendered in a Row on the right side of pinned bar.

## Expansion mechanics

```dart
Widget contentBuilder(BuildContext context,
    double expandRatio,           // 0 (collapsed) to 1 (expanded)
    double contentHeight,
    EdgeInsets centerPadding,
    bool overlapsContent) {
  return Container(
    height: contentHeight,
    decoration: BoxDecoration(
      color: resolveParam(color) ?? resolveColor('primary99'),
      borderRadius: BorderRadius.vertical(
        bottom: Radius.circular(24 * expandRatio),  // Radius scales with expand
      ),
    ),
    child: Stack(
      children: [
        Opacity(
          opacity: expandRatio * expandRatio * expandRatio,  // Cubic fade
          child: expandedComponent,  // Custom content fades out
        ),
        // ... pinned bar content always visible
      ],
    ),
  );
}
```

- **expandRatio³ opacity:** Smooth cubic fade-out; reaches 0 well before fully collapsed.
- **Border radius animation:** Bottom corners round as header expands.

## Tab bar rendering

Tab buttons are rendered in the expanded area and fade with `expandRatio`:

```dart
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
```

Each tab card is built with focus styling; tapping fires the associated action.

## Gotchas

- **Hardcoded expansion params:** `initialContentHeight: 70`, `barHeight: 60` are not configurable; customize by subclassing or editing source.
- **GoRouter dependency:** Back button visibility requires active GoRouter context.
- **Title resolution:** Title can be string or widget map; if map, wrapped in `MiText` with defaults (size 24, weight 600).
- **No shadow on expanded:** Only pinned bar applies shadow; expanded area is transparent.
