# Architecture

## Extension hierarchy

All layouts inherit from `PageLayout` (abstract base in `core/uiComponents/PageLayout/PageLayout.dart`). The base defines:

- `buildPageLayout(context, state)` — main layout builder
- `responsiveWrapper(context, page)` — wraps the page for responsive behavior (web scroll, tablet pane, etc.)
- `buildPopups(context, state, constraints)` — optional modals/sheets
- `pageStateHandler(context, state, page)` — optional state-driven wrapping
- `Param<T, S>()` system — typed, resolvable config fields

### Flat hierarchy

**DefaultPageLayout** and **ListPageLayout** extend PageLayout directly with minimal override.

### Nested list specialization

**NestedListPageLayout** extends PageLayout and adds two-level list machinery:
- Outer loop: `listKey` → groups
- Inner loop: each group's `innerListKey` → items
- Group headers with `groupTitle`, `groupButtons`
- Per-item `card` template with scoped `widgetArgs`

### Semantic extensions

**OrderingPageLayout** and **PurchaseOrderingPageLayout** both extend **NestedListPageLayout**, not PageLayout:

```dart
class OrderingPageLayout extends NestedListPageLayout { ... }
class PurchaseOrderingPageLayout extends NestedListPageLayout { ... }
```

They override:
- `bottomPadding` — sheet/pane height per breakpoint
- `responsiveWrapper()` — adds side pane (tablet+) or bottom sheet (mobile)
- `buildPopups()` — sheet rendering on mobile

**OrderingPageLayout** reads summary from `pageConfig.orderSummaryConfig.body` (JSON-driven component).
**PurchaseOrderingPageLayout** reads summary from `cubit.getData(key: "${cartBaseData.ITEMS}")` (cart state directly).

### GL feature (router layer)

GL is a separate feature (`lib/src/features/gl/`), not a page layout per se. It provides:
- **GLPage** — entry point, accepts `uiConfig` (JSON string)
- **GLCubit** — thin cubit (custom actions no-op)
- **router/router.dart** — nested GoRouter paths for dynamic dispatch
- **GLState** — minimal state

GL sits above the page-layout system: it parses JSON at runtime and can instantiate any page layout dynamically.

## Key override points

| Point | Default | OrderingPageLayout | PurchaseOrderingPageLayout |
|-------|---------|-------------------|---------------------------|
| `bottomPadding` | 0 | 600 (mobile), 40 (desktop) | 360 (mobile), 40 (desktop) |
| `responsiveWrapper()` | identity | side pane (tablet+) or sheet (mobile) | side pane (tablet+) or sheet (mobile) |
| `buildPopups()` | empty | mobile bottom sheet | mobile bottom sheet |
| Summary data | N/A | pageConfig.orderSummaryConfig.body | cubit state (cartBaseData.ITEMS) |

## Config inheritance

Both **OrderingPageLayout** and **PurchaseOrderingPageLayout** inherit all NestedListPageLayout params:
- `listKey`, `innerListKey`, `groupTitle`, `groupButtons`
- `card` (item template)
- `header`, `headerHeight`, `body`, `bodySpacing`, `footer`
- `canRefresh`, `popRoute`, `floatingActionButton`, `bottomBar`

And add:
- `pageConfig` — layout-specific config (optional)
- `bgColor` — overridden default to `"white"`
