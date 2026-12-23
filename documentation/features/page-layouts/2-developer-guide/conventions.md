# Conventions

## File structure

Each layout lives in its own folder under `lib/src/features/<layoutType>/`:

```
lib/src/features/default/
  ├── ui/
  │   ├── DefaultPageLayout/
  │   │   ├── DefaultPageLayout.dart
  │   │   └── DefaultPageLayoutBuilder.dart
  │   └── MiHeader/
  │       ├── MiHeader.dart
  │       └── MiHeaderBuilder.dart
  └── ListProcessor.dart

lib/src/features/list/
  └── ui/
      ├── ListPageLayout/
      │   └── ListPageLayout.dart
      └── NestedListPageLayout/
          └── NestedListPageLayout.dart

# Domain layouts live outside mEye, e.g. in the misrut_commerce package:
lib/src/ordering/
  ├── ui/
  │   ├── OrderingPageLayout.dart
  │   └── OrderingPage.dart
  └── cubit/
      └── OrderingCubit.dart
```

## Class naming

- Layout class: `<Type>PageLayout` (e.g., `DefaultPageLayout`, `ListPageLayout`, `OrderingPageLayout`)
- Builder class (optional): `<Type>PageLayoutBuilder` (for deferred component creation)
- Cubit (if custom): `<Type>Cubit` (e.g., `OrderingCubit`, `GLCubit`)
- Factory constants: `componentName` and `typeValue` (e.g., `"orderingPageLayout"` and `"ordering"`)

## Registration

All layout classes are registered in `MiFactory` (or a factory mixin) with:
- `componentName` — full identifier (e.g., `"orderingPageLayout"`)
- `typeValue` — short variant (e.g., `"ordering"`), used in page.json

## Param system

Each layout declares its config fields as `Param<T, S>` class members:

```dart
final Param<List, String> listKey = const Param('listKey');
final Param<Map, Map> card = const Param('card');
final Param<Widget, Map> header = const Param('header', requiresBuild: true);
```

- First type `T` is the resolved type (Widget, List, etc.)
- Second type `S` is the config input type (Map, String, etc.)
- `requiresBuild: true` means the value is built via `buildComponent()`
- `defaultValue` and `helper` functions adapt S → T

## Scope and widgetArgs

When rendering nested structures (nested lists, cards), each level receives `widgetArgs` scoped to its context:

```dart
// Outer level: widgetArgs = page-level data
// In card template: widgetArgs = listKey[index]
// In nested card: widgetArgs = innerListKey[item_index]
```

All `${...}` and `@{...}` expressions in the card resolve within the scoped widgetArgs.

## Responsive breakpoints

Layouts use `ResponsiveBuilder.getLayoutType(width)` to classify breakpoints:
- `LayoutType.compact` ≤ 599dp (mobile)
- `LayoutType.medium` 600–839dp (tablet)
- `LayoutType.expanded` 840–1199dp (large tablet)
- `LayoutType.large` ≥ 1200dp (desktop)
- `LayoutType.extraLarge` ≥ 1600dp (wide desktop)

`OrderingPageLayout` and `PurchaseOrderingPageLayout` use these to decide: side pane (tablet+) or bottom sheet (mobile).
