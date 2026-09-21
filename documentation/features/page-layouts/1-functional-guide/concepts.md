# Concepts

## Default Page Layout

A simple single-pane layout: header, body (column of components), footer, buttons, and FAB. No list machinery. Good for dashboards, details pages, or any screen that doesn't scroll a collection.

- Supports pull-to-refresh (mobile) and scroll wrapper (web)
- Header and footer are optional widgets
- Body is a MiColumn (respects layoutConfig for grid alignment)
- Buttons render below body; floating action buttons stack vertically

**Used for:** Auth screens, setup flows, dashboards, single-item views.

---

## List Page Layout

A flat, single-level scrollable list. All items are peers—no grouping. Each item rendered by the same `card` template, scoped to `listKey[index]`.

- Header is pinned at fixed height (default 54dp)
- Body section above the list (for filters, summary)
- List items scroll independently
- Optional search filtering (hides items with `match: false`)
- Empty state with optional custom component or fallback text

**Used for:** Product listings, order history, search results (no grouping needed).

---

## Nested List Page Layout

A two-level hierarchical list: groups (outer) containing items (inner). Each group has a title header and list of items; each item rendered by `card` template, scoped to the group's `innerListKey[item_index]`.

- Outer `listKey` is the groups; each group is a map containing `innerListKey`
- Group headers render group title + optional group buttons (e.g., "Add item")
- Inner items scroll under each group
- Body section above groups (filters, summary)
- Search filtering hides both groups and items matching `match: false`

**Used for:** Categorized inventories, ordered items by section, hierarchical data.

---

## Filter Page Layout

A modal two-pane layout: left pane lists categories; right pane lists options within selected category, with checkboxes. Bottom bar: "Clear filter" and "Apply filter" buttons. Invokes custom actions on apply/clear.

- Selected filters stored per category key: `{categoryKey: [value1, value2, ...]}`
- Option value extracted via `optionValueKey` (fallback: id, value, label, name)
- Left pane width 25% (fixed); right pane 40% height on mobile (sheet), full on tablet+
- Search field optional in options pane

**Used for:** Faceted search, advanced filtering (e.g., by price range, status).

---

## Ordering Page Layout

Extends NestedListPageLayout. Adds a side pane (tablet+) or bottom sheet (mobile) displaying order summary: item count, total, and "Continue" action.

- Inherits all nestedList config (listKey, innerListKey, groupTitle, card, etc.)
- `pageConfig.orderSummaryConfig.body` is a component config for summary content
- `pageConfig.completeAction` is the button action (e.g., "Proceed to Bill")
- Summary pane width adapts per breakpoint (260–380dp)
- Mobile: bottom sheet up to 50% screen height; desktop: fixed right pane

**Used for:** Order management (retail, catering), live order editing with summary.

---

## Purchase Ordering Page Layout

Extends NestedListPageLayout. Reads cart items from cubit state (`cartBaseData.ITEMS`), not from componentConfig. Displays bill summary: batches, quantities, totals. Actions (add/remove batch) invoke custom cart actions.

- Inherits all nestedList config
- **Data source:** `cubit.getData(key: "${cartBaseData.ITEMS}")`—reads cart state directly
- Each item must carry: ITEM_NAME (or CUST_ORDER_DETAIL_ITEM_NAME), QTY, batch info
- Summary pane width 280–400dp per breakpoint
- Mobile: bottom sheet 55% height; desktop: fixed right pane

**Used for:** Purchasing workflows, vendor order entry (reads live cart).

---

## GL (Generic Layout)

A framework feature (not a single page layout) for dynamic page dispatch. Reads `uiConfig` (JSON schema string) at runtime, builds a page tree dynamically, and routes using nested GoRouter configurations. Decouples page creation from compile-time registration.

- Entry point: `GLPage` widget; takes `uiConfig` (JSON string) + `pageArgs`
- Cubit: `GLCubit` (thin; custom actions no-op by default)
- Router: nested GoRouter paths for sub-pages
- Used for: App-driven, data-driven, or server-configured page shapes

**Used for:** Dynamic menus, server-driven UI, no-code page builders.
