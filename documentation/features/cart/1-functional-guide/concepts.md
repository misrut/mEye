# Concepts

← [Functional guide](README.md) · [Documentation hub](../../README.md)

Terms and structures used throughout Cart.

---

## Cart State

The **cart** is live state in the cubit: `${cart.*}`. Holds configuration, flags, and the product map.

- `${cart.enabled}` — cart is active (set by `initChat()`)
- `${cart.created}` — order has been created server-side; blocks review until true
- `${cart.editable}` — user can still add/remove items (false in review mode)
- `${cart.productCartMap}` — keyed map of cart lines (see below)
- `${cart.baseData}` — mirror of order record (synced from root `${cartBaseData}`)

---

## Cart Line

A **cart line** represents one purchasable instance: product + options + batch + quantity.

```
"ITEM_42_8_13_b2024" => {
  "CUST_ORDER_DETAIL_ITEM_ID": "42",
  "CUST_ORDER_DETAIL_QTY": "3",
  "CUST_ORDER_DETAIL_ITEM_PRICE": "12.50",
  "CUST_ORDER_DETAIL_SELECTED_OPTIONS": {
    "COMBINATION_ID": "99",
    "SELECTIONS": [{GROUP_ID: 1, OPTION_ID: 8}, {GROUP_ID: 2, OPTION_ID: 13}],
    "COMPUTED_PRICE": "12.50"
  },
  "CUST_ORDER_DETAIL_BATCH_ID": "2024",
  "CUST_ORDER_DETAIL_BATCH_CODE": "LOT-2024-001",
  "CUST_ORDER_DETAIL_CART_LINE_KEY": "ITEM_42_8_13_b2024"
}
```

Key is built by `CartLineKeyUtil.build()`: `itemId_optionIds_batchId`.

---

## Product Mapping

**productKeyMapping** translates menu fields to cart fields:
```
{
  "ITEM_ID": "CUST_ORDER_DETAIL_ITEM_ID",
  "ITEM_PRICE": "CUST_ORDER_DETAIL_ITEM_PRICE",
  "ITEM_NAME": "CUST_ORDER_DETAIL_ITEM_NAME"
}
```

When incrementing, menu fields are renamed; options-computed price overrides mapped price.

---

## Batch and Options

- **Batch** — inventory lot with id and code (e.g. `BATCH_ID=2024`, `BATCH_CODE=LOT-2024-001`)
- **Options** — variant selections (group + option IDs) with computed price and add-on totals
- **Combination** — validated pairing of option selections; used for pricing and menu configuration

---

## Order Base Data

The **order** record that cart syncs to:
```
${cartBaseData} = {
  "CUST_ORDER_ID": "order-123",
  "CUST_ORDER_ITEMS": [
    { ...cart line 1... },
    { ...cart line 2... }
  ],
  ...other order fields...
}
```

Updated by `SetCartItemsAction` and persisted via `${cart.create}` or `${cart.update}` actions.
