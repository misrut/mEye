# Deviations from plan

Known gotchas and real-world workarounds.

← [Implementation](README.md) · [Documentation hub](../../README.md)

---

## Price Override Timing

**Gotcha:** When mapping menu fields to cart, `productKeyMapping` copies `ITEM_PRICE` → `CUST_ORDER_DETAIL_ITEM_PRICE`. But if options have `COMPUTED_PRICE`, this overwrites the mapped price.

**Why:** Options (variants, add-ons) affect unit cost; the computed price is the truth. Menu base price is not used in review/checkout.

**Fix in code:** `IncrementCartAction.applyComputedUnitPriceFromOptions()` is called **after** mapping, ensuring options price takes precedence.

**Implication:** Always include computed price in options API response; UI price displays come from `COMPUTED_PRICE`, not the mapped field.

---

## Qty Delta (Not Direct Set)

**Gotcha:** `ShowOptionsSheetAction._commitIncrementBatch()` calculates delta = targetQty - currentQty, then increments/decrements one-at-a-time. This means qty changes route through separate create/update API calls.

**Why:** Cart persists on every change (if `persistOnChange = true`). Each unit gets its own order update for audit trail and inventory reservation precision.

**Implication:** If user changes qty from 1 → 5 in OptionsSheet, 4 separate increment actions fire. For batch products, each unit may pick a different batch (if availability changes between calls). For high-qty items, consider adding a batch persist or optimizing polling.

---

## Busy-Wait for Cart Creation

**Gotcha:** `CreateCartAction` sets `${cart.created} = true` asynchronously (awaits until flag set). `ReviewCartAction` polls `${cart.created}` with 1s delay in a loop until true (max ~5s).

**Why:** The `${cart.create}` action is app-defined (API call); cart doesn't know when it completes. Polling avoids blocking other UI updates.

**Implication:** If create action is very slow or times out, review is blocked. Recommend 30-60s total timeout in production.

---

## Batch API Access

**Gotcha:** `ShowBatchSelectionSheetAction` calls `/gl` inventory API directly. Requires resolving org/merchant/user IDs from global state or product data. If IDs missing, batch fetch fails silently (returns null).

**Why:** Cart is page-agnostic; doesn't own inventory integration. Page must provide IDs in product or global state.

**Implication:** If batch selection fails, user sees error or empty list. Test inventory access roles and ID resolution before enabling batch products.

---

## Options Cache Lifetime

**Gotcha:** Options are fetched once per itemId and cached in `${menuOptions}`. Cache is never invalidated—if menu changes server-side, app shows stale options until page reloads.

**Why:** Performance; avoids repeated API calls for same item in rapid add flows.

**Implication:** If testing menu changes, manual page refresh needed. For production, consider time-based cache invalidation or refresh-on-demand UI.

---

## Silent No-Ops

**Gotcha:** Missing config (productIdKey, productKeyMapping, etc.) silently returns unchanged data. No error thrown.

**Why:** Graceful degradation; allows pages to render without cart if config is incomplete.

**Implication:** Hard to debug missing config. Always validate page JSON against cart AGENTS.md before deploy. Watch for silent adds/removes that don't persist.

---

## Editable Flag Timing

**Gotcha:** `${cart.editable}` is set false by `ReviewCartAction` AFTER review action completes. If review action is synchronous and transitions to a new route, user may see cart UI briefly enabled.

**Why:** Review action is app-defined; cart can't force state sync before navigation.

**Implication:** Ensure review action routes away before user re-taps "Edit". Or set `editable = false` in review action itself.

---

## cartItemsBaseDataKey Flexibility

**Gotcha:** `${cart.cartItemsBaseDataKey}` is a config string (e.g., `"CUST_ORDER_ITEMS"`), used to read/write items at `${cart.baseData.$cartItemsBaseDataKey}`. Typos silently write to wrong key.

**Why:** Allows different order schemas (e.g., items at `ORDER_LINES` vs `CUST_ORDER_ITEMS`).

**Implication:** Validate key name matches order schema. Test create/update payloads to confirm items in right field.
