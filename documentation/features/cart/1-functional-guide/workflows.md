# Workflows

← [Functional guide](README.md) · [Documentation hub](../../README.md)

Real user journeys through Cart.

---

## Add Item (Simple Product, No Batches)

1. User taps "Add to Cart" button on menu item
2. `ShowOptionsSheetAction` opens OptionsSheet modal
3. User selects variant options (e.g., size, toppings)
4. OptionsSheet calculates `COMPUTED_PRICE` (base + add-ons)
5. User sets quantity (default 1) and taps "Add"
6. `ShowOptionsSheetAction._commitIncrementBatch()` calls `IncrementCartAction` for each unit
7. Cart line key built: `itemId_sortedOptionIds`
8. `IncrementCartAction` creates or increments line in `productCartMap`
9. `CartUtil.persistCartAfterChange()` flushes cart → order base data
10. If `${cart.created}` is false, creates order; if true, updates order

---

## Add Item (Product with Batches)

Same as above, but after options are selected:
1. `ShowOptionsSheetAction` detects `product.HAS_BATCHES == true`
2. Closes OptionsSheet, opens `ShowBatchSelectionSheetAction` modal
3. `ShowBatchSelectionSheetAction` fetches batches from `/gl` inventory API
4. User picks batch and confirms
5. For each unit of qty, `IncrementCartAction` is called with batch ID/code baked in
6. Cart line key: `itemId_sortedOptionIds_batchId`
7. Persist to order base data (create or update)

---

## Review Order

1. User taps "Review Order" button
2. `ReviewCartAction` polls for `${cart.created} == true` (1s intervals, max ~5s)
3. Once created, runs `${cart.review}` action (typically shows order summary)
4. Sets `${cart.editable} = false`
5. Page transitions to read-only summary or checkout UI

---

## Edit Order (Go Back)

1. User taps "Edit Order" during review
2. `EditCartAction` sets `${cart.editable} = true`
3. Reconstructs `productCartMap` from order base data items
4. Returns to add/remove/adjust mode
5. Changes persist back to order via same create/update flow

---

## Remove Item

1. User taps delete on cart line in OptionsSheet or summary
2. `DecrementCartAction` is called once for each unit to remove
3. Qty decremented; line deleted if qty reaches zero
4. Persist to order base data
