# State and UI

Cart state structure and modal components.

← [Implementation](README.md) · [Documentation hub](../../README.md)

---

## Cart State Shape

All data lives under `${cart.*}` in cubit state:

```json
{
  "cart": {
    "enabled": true,
    "created": false,
    "editable": true,
    "persistOnChange": true,
    "productIdKey": "CUST_ORDER_DETAIL_ITEM_ID",
    "productQuantityKey": "CUST_ORDER_DETAIL_QTY",
    "productKeyMapping": {
      "ITEM_ID": "CUST_ORDER_DETAIL_ITEM_ID",
      "ITEM_PRICE": "CUST_ORDER_DETAIL_ITEM_PRICE",
      "ITEM_NAME": "CUST_ORDER_DETAIL_ITEM_NAME"
    },
    "cartItemsBaseDataKey": "CUST_ORDER_ITEMS",
    "currentItemId": null,
    "productCartMap": {
      "42_8_13": {
        "CUST_ORDER_DETAIL_ITEM_ID": "42",
        "CUST_ORDER_DETAIL_ITEM_NAME": "Burger",
        "CUST_ORDER_DETAIL_QTY": 2,
        "CUST_ORDER_DETAIL_ITEM_PRICE": "12.50",
        "CUST_ORDER_DETAIL_SELECTED_OPTIONS": {
          "COMBINATION_ID": "99",
          "SELECTIONS": [
            {"GROUP_ID": 1, "OPTION_ID": 8},
            {"GROUP_ID": 2, "OPTION_ID": 13}
          ],
          "VARIANT_PRICE": "2.00",
          "ADDONS_TOTAL": "1.50",
          "COMPUTED_PRICE": "12.50"
        },
        "CUST_ORDER_DETAIL_BATCH_ID": "2024",
        "CUST_ORDER_DETAIL_BATCH_CODE": "LOT-2024-001",
        "CUST_ORDER_DETAIL_CART_LINE_KEY": "42_8_13_b2024"
      }
    },
    "baseData": {
      "CUST_ORDER_ID": "order-123",
      "CUST_ORDER_ITEMS": [
        { ...same structure as productCartMap values... }
      ]
    },
    "create": {
      "actionType": "apiCall",
      "endpoint": "/orders/create",
      "method": "POST"
    },
    "update": {
      "actionType": "apiCall",
      "endpoint": "/orders/update",
      "method": "PUT"
    },
    "review": {
      "actionType": "inFlow",
      "nextAction": "viewOrderSummary"
    },
    "fetchOptions": {
      "actionType": "apiCall",
      "endpoint": "/menu/options",
      "data": {"ITEM_ID": null}
    }
  }
}
```

**Root-level mirrored data:**
```json
{
  "menuOptions": {
    "42": {
      "OPTION_GROUPS": [...],
      "COMBINATIONS": [...]
    }
  },
  "cartBaseData": {
    "CUST_ORDER_ID": "order-123",
    "CUST_ORDER_ITEMS": [...]
  }
}
```

---

## OptionsSheet UI Component

**File:** `lib/src/features/cart/ui/OptionsSheet/OptionsSheet.dart`

**Input props:**
- `product` — menu product to configure
- `menuProductIdKey` — field for item id (e.g. `ITEM_ID`)
- `cartQuantityKey` — field for qty in cart (e.g. `CUST_ORDER_DETAIL_QTY`)
- `loadOptions()` — async function to fetch option groups/combinations
- `onIncrementSelection()` — callback when user confirms selections and qty
- `onDecrementLine()` — callback to remove existing line (edit mode)
- `preFilledSelections` — optional map of `{groupId: [optionIds]}`
- `preFilledCartLineKey` — optional existing line key (edit mode)

**Behavior:**
- Loads option groups and combinations via `loadOptions()`
- Renders group radio/checkbox selectors (group type determines single/multi)
- Shows price breakdown: base + variant price + add-ons = computed price
- Qty spinner (default 1)
- "Apply" button → calls `onIncrementSelection()` with:
  ```json
  {
    "selections": [...selection rows...],
    "combinationId": "99",
    "variantPrice": "2.00",
    "addonsTotal": "1.50",
    "computedPrice": "12.50",
    "quantity": 1
  }
  ```
- "Delete" button (only in edit mode) → calls `onDecrementLine(cartLineKey)`

---

## BatchSelectionSheet UI Component

**File:** `lib/src/features/cart/ui/BatchSelectionSheet/BatchSelectionSheet.dart`

**Input props:**
- `batches` — list from inventory API with `BATCH_ID`, `BATCH_CODE`, `QTY_AVAILABLE`, `UNIT_PRICE`
- `onConfirmSelection()` — callback with selected batch and qty
- `defaultQty` — initial qty (default 1)

**Behavior:**
- Renders batch cards (id, code, qty available, price)
- Qty spinner
- "Confirm" button → calls `onConfirmSelection(selectedBatch, qty)`

---

## RepeatOrNewSheet UI Component

**File:** `lib/src/features/cart/ui/OptionsSheet/RepeatOrNewSheet.dart`

**Input props:**
- `itemName` — product name to display
- `existingConfigs` — list of cart lines for this item (with options summaries)
- `onRepeatConfig()` — callback with selected config
- `onAddNew()` — callback to add fresh variant

**Behavior:**
- Lists existing configs with option summary and price
- Tap config → calls `onRepeatConfig(config)`
- "Add New" button → calls `onAddNew()`

---

## CartAddButton UI Component

**File:** `lib/src/features/cart/ui/CartAddButton/CartAddButton.dart`

**Registration:** Registered as `cartAddButton` component via `CartAddButtonBuilder`.

**JSON config:**
```json
{
  "componentName": "cartAddButton",
  "color": "#FF5733",
  "width": 200,
  "height": 50,
  "productData": {"ITEM_ID": "42", "ITEM_NAME": "Burger"},
  "active": true
}
```

**Behavior:**
- Tap → opens ManageItemsSheet modal (or custom sheet per page)
- Disabled if `active == false`
