# Page Layouts

Top-level page `component` values that serve as the main container for a page. Each layout is registered directly in `MiFactory` under its own `componentName`, making it available as a `component` type in page.json. See `documentation/json-authoring-guide.md` and `documentation/architecture.md` for the broader dispatch mechanism and component architecture.

## Default Page Layout

Simple single-pane layout with optional header, body, footer, buttons, floating action buttons, and bottom navigation.

**Location:** `lib/src/features/default/ui/DefaultPageLayout/DefaultPageLayout.dart`

**componentName:** `"defaultPageLayout"` | **typeValue:** `"default"`

### JSON Keys

- `header` — widget map; rendered at top with padding
- `body` — list of components; wrapped in a column with configurable spacing
- `bodySpacing` — spacing between body items (default: 20)
- `footer` — widget map; rendered below body
- `canRefresh` — boolean; enables liquid pull-to-refresh on mobile (native refresh indicator on list layouts)
- `layoutConfig` — layout grid configuration for body column (e.g., `"3-1"`); passed to MiColumn
- `buttons` — list of button widgets; rendered below body content
- `floatingActionButton` — single action button map or list of maps; supports `actionName`, `icon`, `color`, `size`
- `popRoute` — route string; when back is pressed, navigates to this route instead of popping
- `bottomBar` — widget map; rendered above system nav area
- `bgColor` — background color name/code
- `padding` — EdgeInsets list (default: `[20, 0, 20, 0]` for horizontal padding)

**Gotcha:** `canRefresh: true` calls `cubit.invokeAction({action: "refresh"})` on pull; hook a refresh handler in your cubit if needed.

---

## List Page Layout

Single-level flat list with header, optional body section, search, and per-item card template.

**Location:** `lib/src/features/list/ui/ListPageLayout/ListPageLayout.dart`

**componentName:** `"listPageLayout"` | **typeValue:** `"list"`

### JSON Keys

- `header` — widget map; rendered at fixed height (see `headerHeight`)
- `headerHeight` — fixed header height in dp (default: 54)
- `body` — list of components; section above the items list (e.g., filters, summary)
- `bodySpacing` — spacing between body items (default: 20)
- `footer` — widget map; rendered below list
- `canRefresh` — boolean; enables native RefreshIndicator
- `layoutConfig` — grid layout for body section only (e.g., `"3-1"`)
- `buttons` — list of widgets (not commonly used in list layouts)
- `floatingActionButton` — action button map or list
- `popRoute` — route to navigate to on back press
- `bottomBar` — widget map; bottom nav bar
- `listKey` — state key resolving to a list; each item rendered via `card` template
- `card` — component config map; template for each list item; `widgetArgs` scoped to `listKey[index]`
- `spacing` — inter-item spacing (not used directly; see `layoutConfig`)
- `searchable` — boolean; if true, items with `match: false` are hidden (for search filtering)
- `emptyDisplayComponent` — widget map; shown when list is empty
- `emptyDisplayText` — fallback text if no empty component provided
- `bgColor` — background color

**Gotcha:** Unlike NestedListPageLayout, this is a single flat list. No grouping; each item is rendered independently from `listKey`.

---

## Nested List Page Layout

Two-level hierarchical list: groups (from `listKey`) containing items (from each group's `innerListKey`), with per-group headers and per-item cards.

**Location:** `lib/src/features/list/ui/NestedListPageLayout/NestedListPageLayout.dart`

**componentName:** `"nestedListPageLayout"` | **typeValue:** `"nestedList"`

### JSON Keys

- `header` — widget map; pinned at top
- `headerHeight` — fixed header height (default: 54)
- `body` — list of components; section above groups
- `bodySpacing` — spacing in body section (default: 20)
- `bodyLayoutConfig` — grid layout for body section (default: `"3-1"`)
- `footer` — widget map
- `canRefresh` — boolean; enables RefreshIndicator
- `layoutConfig` — grid layout for **inner** items within each group (e.g., `"3-1"`)
- `buttons` — list of widgets
- `floatingActionButton` — action button map or list
- `popRoute` — back-press route override
- `bottomBar` — widget map; bottom nav
- `listKey` — state key resolving to list of groups; each group is a map containing an `innerListKey` list
- `innerListKey` — key path (e.g., `"${items}"`) pointing to the items list within each group map
- `groupTitle` — text key; rendered as header for each group (resolved with scoped `widgetArgs[group_index]`)
- `groupTitleSize`, `groupTitleWeight`, `groupTitleColor`, `groupTitleStyle`, `groupTitleCasing` — MiText styling for group headers
- `groupButtons` — list of button widgets; rendered beside group title
- `card` — component config map; template for each inner item (scoped to `innerListKey[item_index]`)
- `spacing` — not directly used; see `layoutConfig`
- `innerSpacing` — not directly used; see `layoutConfig`
- `searchable` — boolean; hides items and groups with `match: false`
- `emptyDisplayComponent` — widget map; shown when no groups present
- `bgColor` — background color

**Gotcha:** Critically different from ListPageLayout—this renders TWO levels: outer groups (with `groupTitle` + `groupButtons` headers) and inner items (with `card` template). `listKey` is the groups; `innerListKey` field within each group holds the items. Always scoped properly.

---

## Filter Page Layout

Modal-style two-pane filter picker: left pane lists filter categories, right pane lists options within selected category, with checkboxes and a bottom action bar.

**Location:** `lib/src/features/filter/ui/FilterPageLayout/FilterPageLayout.dart`

**componentName:** `"filterPageLayout"` | **typeValue:** `"filter"`

### JSON Keys

- `header` — widget map; rendered above both panes
- `listKey` — state key resolving to list of categories
- `categoryTitle` — text key; title of each category (resolved with scoped `widgetArgs[category_index]`)
- `innerListKey` — key path (e.g., `"${options}"`) pointing to options list within each category
- `optionTitle` — text key; label for each option (resolved with scoped `widgetArgs[option_index]`)
- `optionValueKey` — key within each option map to use as the selected value (default: `"id"`); fallback order: `id`, `value`, `label`, `name`
- `searchable` — boolean; shows search field in options pane if true
- `selectedFiltersKey` — state key (e.g., `"${filters}"`) tracking selected options as `{categoryKey: [value1, value2, ...]}`
- `clearFilterAction` — action config or action name; invoked when "Clear filter" is tapped
- `applyFilterAction` — action config or action name; invoked when "Apply filter" is tapped

**Gotcha:** Left pane fixed width (25%), right pane 40% height max on mobile (sheet), full height on tablet+. Selected filters stored per category key, not per category index. `selectedFiltersKey` must match actual state key used; dot-separated paths ignored.

---

## Ordering Page Layout

Extends NestedListPageLayout; adds an order summary pane (tablet/desktop) or bottom sheet (mobile) displaying order totals, item count, and a "Complete" action. Used for interactive order management with live summaries.

**Location:** `misrut_commerce` package, `lib/src/ordering/ui/OrderingPageLayout.dart` (not part of mEye; installed through the extension API, see `documentation/core/extension-api.md`)

**componentName:** `"orderingPageLayout"` | **typeValue:** `"ordering"`

### JSON Keys

Inherits all NestedListPageLayout keys plus:

- `pageConfig` — config map with nested structure:
  - `orderSummaryConfig.body` — component config for summary content (displayed in pane/sheet)
  - `completeAction` — action name/config; button action on "Continue"
- `categoryNameKey` — text key; category/section name (context-dependent usage)
- `bgColor` — overridden default to `"white"`

**Gotcha:** `pageConfig` drives the side pane (tablet+) or bottom sheet (mobile) rendering. `orderSummaryConfig.body` is a component config, not a widget; it's built via `buildComponent()`. If `pageConfig` is null or missing, no summary is shown. Bottom padding auto-adjusts per layout type.

---

## Purchase Ordering Page Layout

Extends NestedListPageLayout; adds a bill summary pane reading cart items directly from cubit STATE (`cartBaseData.ITEMS`), not from componentConfig. Displays batch entries, totals, and "Proceed to Bill Details" action.

**Location:** `misrut_commerce` package, `lib/src/purchase_ordering/ui/PurchaseOrderingPageLayout.dart` (not part of mEye; installed through the extension API, see `documentation/core/extension-api.md`)

**componentName:** `"purchaseOrderingPageLayout"` | **typeValue:** `"purchaseOrdering"`

### JSON Keys

Inherits all NestedListPageLayout keys plus:

- `pageConfig` — config map (available but not actively used in current implementation; reserved for future use)
- `bgColor` — overridden default to `"white"`

**Data Source:** Reads `cartBaseData.ITEMS` from `cubit.getData()`, not from state.data or componentConfig. Each item must have fields:
  - `CUST_ORDER_DETAIL_ITEM_NAME` or `ITEM_NAME` — product name
  - `CUST_ORDER_DETAIL_BATCH_CODE` — batch identifier
  - `CUST_ORDER_DETAIL_QTY` or `QTY` — quantity
  - `CUST_ORDER_DETAIL_EXPIRY_DATE` (optional) — expiry date
  - CartLineKeyUtil field — internal line key for tracking

**Gotcha:** Cart state is cubit-managed, not component-config-driven. Changes to cart (add/remove batch) invoke custom actions (`purchaseCartAction_showBatchEntry`, `purchaseCartAction_removeBatchEntry`). Bottom padding 360dp on mobile, 40dp on desktop+.
