# Deviations from plan

Real quirks and gotchas found during implementation.

## Naming inconsistencies

**Issue:** `OrderingPageLayout` and `PurchaseOrderingPageLayout` are separate classes, but both extend NestedListPageLayout with nearly identical responsive logic (side pane tablet+, bottom sheet mobile). There's duplication in `responsiveWrapper()` and `buildPopups()`.

**Impact:** Maintenance burden if breakpoints or pane widths change. Consider extracting a shared `SummaryPanePageLayout` base class in future.

**Workaround:** Currently, changes to both must be synchronized manually.

---

## State coupling in PurchaseOrderingPageLayout

**Issue:** PurchaseOrderingPageLayout reads cart data directly from `cubit.getData(key: "${cartBaseData.ITEMS}")`. This couples the layout tightly to a specific cubit state shape (cart's `ITEMS` list).

**Impact:** The layout assumes cart state exists and has predictable fields (QTY, ITEM_NAME, batch info). If cart schema changes, layout breaks.

**Workaround:** Document the cart item schema clearly. Consider extracting a cart adapter or mapper to decouple.

---

## PageConfig ambiguity

**Issue:** Both `OrderingPageLayout` and `PurchaseOrderingPageLayout` declare a `pageConfig` param, but only `OrderingPageLayout` uses it (`orderSummaryConfig.body`). In `PurchaseOrderingPageLayout`, `pageConfig` is reserved for future use (unused now).

**Impact:** Confusion: does `pageConfig` mean something? Is it required? Inconsistent across layouts.

**Workaround:** Document that `pageConfig` is layout-specific. In `PurchaseOrderingPageLayout`, ignore it if present.

---

## Bottom padding hard-coded per layout

**Issue:** `OrderingPageLayout.bottomPadding` returns 600 (mobile) or 40 (desktop). `PurchaseOrderingPageLayout.bottomPadding` returns 360 (mobile) or 40 (desktop). These values are not exposed as JSON config; they are class constants.

**Impact:** To adjust sheet heights, you must edit Dart code. No JSON-driven control.

**Workaround:** If height customization needed, add `sheetHeight` or `pageConfig.sheetHeight` as a param.

---

## FilterPageLayout left pane width (25%) is fixed

**Issue:** Left pane width hardcoded as 25% on tablet/desktop. Not configurable via JSON.

**Impact:** Poor UX if categories list needs more/less width.

**Workaround:** Add `categoryPaneWidth` param to allow customization.

---

## Search filtering semantics unclear

**Issue:** Both ListPageLayout and NestedListPageLayout support `searchable: true`, which hides items/groups with `match: false` in state. But the mechanism—who sets `match: false`?—is undocumented in the layout.

**Impact:** Implementers must know to set `match: false` upstream (in repository, action, or cubit).

**Workaround:** Ensure repository/action docs explain how to manage `match` field for search.

---

## GroupButtons rendered without clear interaction model

**Issue:** NestedListPageLayout supports `groupButtons` (rendered beside group title), but no standard action binding. Implementers must wire custom actions.

**Impact:** Non-obvious how to connect group-level actions (e.g., "Add item to this group").

**Workaround:** Document example: group button with custom action passing group index via widgetArgs.

---

## GL feature decoupled from PageLayout system

**Issue:** GL (Generic Layout) feature is separate from the 6 PageLayout types. It does dynamic dispatch at runtime but doesn't inherit PageLayout or integrate tightly.

**Impact:** Two parallel systems: compile-time registration (MiFactory + PageLayout) and runtime JSON-driven (GL). Confusion about which to use when.

**Workaround:** Clarify: GL is for **dynamic** page schemas; PageLayout system is for **pre-registered** layouts. Use GL for server-driven or data-driven UI; use PageLayout system for app-driven canonical pages.
