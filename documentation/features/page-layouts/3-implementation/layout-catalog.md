# Layout catalog

## DefaultPageLayout

**Files:**
- `lib/src/features/default/ui/DefaultPageLayout/DefaultPageLayout.dart`
- `lib/src/features/default/ui/DefaultPageLayout/DefaultPageLayoutBuilder.dart` (deferred builder)
- `lib/src/features/default/ui/MiHeader/MiHeader.dart` (header widget)

**componentName:** `"defaultPageLayout"` | **typeValue:** `"default"`

**Key params:**
- `header` (Widget) — optional; rendered at top
- `body` (List) — rendered in MiColumn with spacing
- `bodySpacing` (double) — inter-item spacing; default 20
- `footer` (Widget) — optional; below body
- `canRefresh` (bool) — enables LiquidPullToRefresh (mobile) or scroll wrapper (web)
- `layoutConfig` (String) — grid config for body column; default `"3-1"`
- `buttons` (List) — widgets rendered below body
- `floatingActionButton` (Map or List) — single FAB or stack; supports `actionName`, `icon`, `color`, `size`
- `bottomBar` (Widget) — rendered above system nav
- `popRoute` (String) — back-press override route
- `bgColor` (String) — background color name/code

**Quirk:** `canRefresh: true` calls `cubit.invokeAction(action: "refresh")`. Must wire a refresh handler in your cubit.

---

## ListPageLayout

**Files:**
- `lib/src/features/list/ui/ListPageLayout/ListPageLayout.dart`

**componentName:** `"listPageLayout"` | **typeValue:** `"list"`

**Inherits from:** PageLayout

**Key params:**
- `header` (Widget) — pinned at top; fixed height
- `headerHeight` (double) — default 54
- `body` (List) — section above list items
- `bodySpacing` (double) — spacing in body; default 20
- `listKey` (List path, String) — state key for flat list
- `card` (Map) — component config template; scoped to `listKey[index]`
- `searchable` (bool) — if true, hides items with `match: false`
- `emptyDisplayComponent` (Widget) — shown when list empty
- `emptyDisplayText` (String) — fallback text
- `canRefresh` (bool) — enables RefreshIndicator
- `footer` (Widget), `buttons` (List), `floatingActionButton`, `popRoute`, `bottomBar` — same as default

**Quirk:** Flat list only. No grouping; each item from `listKey` is independent.

---

## NestedListPageLayout

**Files:**
- `lib/src/features/list/ui/NestedListPageLayout/NestedListPageLayout.dart`

**componentName:** `"nestedListPageLayout"` | **typeValue:** `"nestedList"`

**Inherits from:** PageLayout

**Key params:**
- `listKey` (List path, String) — outer list of groups
- `innerListKey` (String path) — e.g., `"${items}"`, points to group's sub-items
- `groupTitle` (String) — text key; rendered as group header (resolved with `widgetArgs[group_index]`)
- `groupTitleSize`, `groupTitleWeight`, `groupTitleColor`, `groupTitleStyle`, `groupTitleCasing` — MiText styling
- `groupButtons` (List) — widgets rendered beside group title
- `card` (Map) — component config for each inner item (scoped to `innerListKey[item_index]`)
- `header` (Widget), `headerHeight` (double), `body` (List), `bodySpacing` (double) — same as list
- `bodyLayoutConfig` (String) — grid layout for body section; default `"3-1"`
- `layoutConfig` (String) — grid layout for **inner** items within each group
- `searchable` (bool) — hides items/groups with `match: false`
- `emptyDisplayComponent` (Widget), `footer`, `canRefresh`, `popRoute`, etc. — same as list

**Quirk:** TWO-level structure. Outer loop is `listKey` (groups); inner loop is each group's `innerListKey`. Always scope widgetArgs properly.

---

## FilterPageLayout

**Files:**
- `lib/src/features/filter/ui/FilterPageLayout/FilterPageLayout.dart`

**componentName:** `"filterPageLayout"` | **typeValue:** `"filter"`

**Inherits from:** PageLayout

**Key params:**
- `header` (Widget) — rendered above both panes
- `listKey` (List path, String) — list of filter categories
- `categoryTitle` (String) — text key for category name (scoped to `widgetArgs[category_index]`)
- `innerListKey` (String path) — e.g., `"${options}"`, points to options list in each category
- `optionTitle` (String) — text key for option label (scoped to `widgetArgs[option_index]`)
- `optionValueKey` (String) — key to extract from each option as the selected value; default `"id"` (fallback: value, label, name)
- `selectedFiltersKey` (String) — state key (e.g., `"${filters}"`) tracking selected as `{categoryKey: [value1, value2, ...]}`
- `searchable` (bool) — shows search in options pane
- `clearFilterAction` (String or Map) — custom action on "Clear filter"
- `applyFilterAction` (String or Map) — custom action on "Apply filter"

**Layout:** Left pane 25% (fixed), right pane fills; mobile: 40% height sheet, tablet+: full height.

**Quirk:** Selected filters keyed by **category key**, not index. `selectedFiltersKey` must be a simple key (dot-separated paths ignored).

---

## OrderingPageLayout

**Files:**
Lives in the `misrut_commerce` package (not part of mEye), registered through the extension API:
- `lib/src/ordering/ui/OrderingPageLayout.dart`
- `lib/src/ordering/cubit/OrderingCubit.dart`
- `lib/src/ordering/ui/OrderingPage.dart` (page wrapper)

**componentName:** `"orderingPageLayout"` | **typeValue:** `"ordering"`

**Inherits from:** NestedListPageLayout

**Extra params:**
- `pageConfig` (Map) — config for summary rendering:
  - `orderSummaryConfig.body` — component config for summary content
  - `completeAction` — action name/config for "Continue" button
- `categoryNameKey` (String) — context-dependent category name
- `bgColor` (String) — overridden default to `"white"`

**Behavior:**
- Tablet+ (600dp+): side pane (width 260–380dp per breakpoint) with order summary
- Mobile (≤599dp): bottom sheet (up to 50% screen height) with order summary
- Bottom padding auto-adjusts: 600dp (mobile), 40dp (desktop)

**Data source:** `pageConfig.orderSummaryConfig.body` is a component config; built via `buildComponent()`.

**Quirk:** If `pageConfig` or `orderSummaryConfig` is null, no summary pane/sheet rendered. Summary height hard-coded per layout.

---

## PurchaseOrderingPageLayout

**Files:**
Lives in the `misrut_commerce` package (not part of mEye), registered through the extension API:
- `lib/src/purchase_ordering/ui/PurchaseOrderingPageLayout.dart`
- `lib/src/purchase_ordering/cubit/PurchaseOrderingCubit.dart`
- `lib/src/purchase_ordering/ui/BatchEntrySheet.dart`
- `lib/src/purchase_ordering/actions/ShowBatchEntrySheetAction.dart`
- `lib/src/purchase_ordering/ui/PurchaseCartAddButton.dart`

**componentName:** `"purchaseOrderingPageLayout"` | **typeValue:** `"purchaseOrdering"`

**Inherits from:** NestedListPageLayout

**Extra params:**
- `pageConfig` (Map) — reserved for future use; not actively used now
- `bgColor` (String) — overridden default to `"white"`

**Data source:** **Reads cart directly from cubit state**, not from componentConfig:
```dart
List items = cubit?.getData(key: "\${cartBaseData.ITEMS}", widgetArgs: widgetArgs) ?? [];
```

**Cart item fields (required):**
- `ITEM_NAME` or `CUST_ORDER_DETAIL_ITEM_NAME` — product name
- `QTY` or `CUST_ORDER_DETAIL_QTY` — quantity
- `CUST_ORDER_DETAIL_BATCH_CODE` — batch identifier
- `CUST_ORDER_DETAIL_EXPIRY_DATE` (optional) — expiry date
- CartLineKeyUtil field — internal line tracking

**Behavior:**
- Tablet+ (600dp+): side pane (width 280–400dp) with bill summary
- Mobile (≤599dp): bottom sheet (up to 55% screen height) with bill summary
- Bottom padding: 360dp (mobile), 40dp (desktop)

**Custom actions:** `purchaseCartAction_showBatchEntry`, `purchaseCartAction_removeBatchEntry` for cart manipulation.

**Quirk:** Summary reads **cubit state**, not componentConfig. Cart changes are cubit-managed via custom actions. Tightly coupled to cart feature.

---

## GL (Generic Layout) Feature

**Files:**
- `lib/src/features/gl/GLPage.dart` — entry point widget
- `lib/src/features/gl/cubit/GLCubit.dart` — thin cubit (custom actions no-op)
- `lib/src/features/gl/cubit/GLState.dart` — minimal state
- `lib/src/features/gl/router/router.dart` — nested GoRouter configuration
- `lib/src/features/gl/DefaultPage.dart` — fallback page

**Not a PageLayout, but a feature.** Provides dynamic page dispatch at runtime.

**Entry:**
```dart
GLPage(
  uiConfig: jsonString,  // Page JSON as string
  pageArgs: {...},       // Initial args
)
```

**Cubit:** GLCubit inherits MiCubit; custom actions return data unchanged.

**Router:** Nested GoRouter paths enable dynamic sub-page routing.

**Use case:** App-driven UI, data-driven page trees, server-configured schemas.
