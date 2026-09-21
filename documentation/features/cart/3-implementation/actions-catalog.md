# Actions catalog

All 12 cart actions with real behavior details.

← [Implementation](README.md) · [Documentation hub](../../README.md)

---

## 1. CartAction (Router)

**actionType:** `"cartAction"`

Routes to sub-actions by `actionName`:
```json
{"actionType": "cartAction", "actionName": "increment", "product": {...}}
```

Rewrites to `cartAction_increment` and delegates. No direct config.

---

## 2. CreateCartAction

**actionType:** `"cartAction_create"`

Creates new order via `${cart.create}` action.

**Behavior:**
- Resolves and executes `${cart.create}` (app-defined action)
- Optionally prompts for unique ID via `${cart.captureUniqueIdentifier}` field key
- Shows popup if field not filled: `${cart.captureUniqueIdentifierPopup}` config
- Sets `${cart.created} = true` on success
- **Blocks:** Awaits created flag with 1s delay (busy-wait, ~max 5s)

---

## 3. UpdateCartAction

**actionType:** `"cartAction_update"`

Updates existing order via `${cart.update}` action.

**Behavior:**
- Executes `${cart.update}` (app-defined)
- No params; resolves action and runs
- Called by `CartUtil.persistCartAfterChange()` if `${cart.baseData.CUST_ORDER_ID}` is set

---

## 4. ReviewCartAction

**actionType:** `"cartAction_review"`

Transition to review mode; polls for creation then runs review action.

**Behavior:**
- Polls `${cart.created}` until true (1s intervals)
- Executes `${cart.review}` (display summary, checkout handoff)
- Sets `${cart.editable} = false` after review completes

---

## 5. SaveCartAction

**actionType:** `"cartAction_saveCart"`

Convenience wrapper; delegates to `ReviewCartAction`.

---

## 6. IncrementCartAction

**actionType:** `"cartAction_increment"`

Add one unit of product, applying options and batch mapping.

**Behavior:**
- Reads `product` from action, `${cart.productKeyMapping}`, `${cart.productIdKey}`, `${cart.productQuantityKey}`
- Maps menu fields to cart fields via productKeyMapping
- Handles **two modes:**
  - **If `cartLineKey` set:** Increments existing line or adds new variant
  - **If `cartLineKey` null:** Increments by productIdKey (no options/batches)
- **Critical:** Calls `applyComputedUnitPriceFromOptions()` **after** mapping to override unit price if options have `COMPUTED_PRICE`
- Persists via `CartUtil.persistCartAfterChange()`

---

## 7. DecrementCartAction

**actionType:** `"cartAction_decrement"`

Remove one unit; delete line if qty reaches zero.

**Behavior:**
- Reads `product`, `cartLineKey`, config same as Increment
- Decrements qty by 1
- Removes line entry if qty == 0
- Silent no-op if qty already 0
- Persists via CartUtil

---

## 8. SetProductCartMapAction

**actionType:** `"cartAction_setProductCartMap"`

Reconstruct cart map from order items list (e.g., after reload).

**Behavior:**
- Reads items from `${cart.cartItemsBaseDataKey}` (configurable key)
- For each item, extracts `CUST_ORDER_DETAIL_SELECTED_OPTIONS` (may be JSON-encoded string)
- Builds line key via `CartLineKeyUtil.build()`
- Stores result in `${cart.productCartMap}`
- Used by `EditCartAction` to rebuild editable cart from summary/base data

---

## 9. SetCartItemsAction

**actionType:** `"cartAction_setCartItems"`

Sync cart to order base data; sanitizes options and batch IDs.

**Behavior:**
- Reads `${cart.productCartMap}` (keyed cart lines)
- For each line:
  - Clears empty `CUST_ORDER_DETAIL_SELECTED_OPTIONS` maps → null
  - Normalizes `BATCH_ID` / `BATCH_CODE` to `CUST_ORDER_DETAIL_*` fields
  - Removes old field names
- Stores sanitized list at `${cart.baseData.$cartItemsBaseDataKey}`
- Called by `CartUtil.flushCartToOrderBase()`

---

## 10. ShowOptionsSheetAction

**actionType:** `"cartAction_showOptions"`

Open modal for product option selection (variants, add-ons).

**Behavior:**
- Shows `RepeatOrNewSheet` if product already in cart (existing configs listed)
  - "Add New" → opens OptionsSheet with blank selections
  - "Repeat" → opens OptionsSheet pre-filled with existing config
- Shows `OptionsSheet` modal:
  - Loads options via `${cart.fetchOptions}` action (caches in `${menuOptions}`)
  - User selects option groups, adjusts qty
  - "Apply" → `_commitIncrementBatch()` OR routes to batch selection if `product.HAS_BATCHES`
  - "Delete" → calls `_decrementLine()` for existing line
- **Qty calc:** Delta-based (targetQty - currentQty); silent no-op if delta == 0
- **Prefileed:** Can open with existing line key and selections (edit mode)

---

## 11. ShowBatchSelectionSheetAction

**actionType:** `"cartAction_showBatchSelection"`

Open modal for batch selection when product has inventory batches.

**Behavior:**
- Reads options already selected on `product` (passed from ShowOptionsSheetAction)
- Fetches batches via `/gl` inventory API
  - Resolves org/merchant/user IDs from global state or product data
  - Caches response under `BATCH_LIST_RESP`
- Shows `BatchSelectionSheet` modal:
  - Lists available batches (id, code, qty, price)
  - User picks one and confirms qty
- **Commit:** For each unit of qty, calls `IncrementCartAction` with batch ID/code baked in
  - Cart line key: `itemId_optionIds_batchId` (unique per batch)
- Persist to order base data

---

## 12. EditCartAction

**actionType:** `"cartAction_editCart"`

Re-enable cart editing; reconstruct cart map from order.

**Behavior:**
- Sets `${cart.editable} = true`
- Calls `SetProductCartMapAction` to rebuild `${cart.productCartMap}` from items
- Falls back to `${cart.summary.PRODUCTS}` if cart items empty
- Silent no-op if both sources missing
- Allows user to add/remove items again (then save/review to update order)
