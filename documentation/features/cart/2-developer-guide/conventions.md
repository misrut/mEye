# Conventions

← [Developer guide](README.md) · [Documentation hub](../../README.md)

Patterns observed in cart action implementation.

---

## State Access Pattern

All actions follow:
```dart
// Read config from cubit/data
String? productIdKey = getValue(
  key: "\${cart.productIdKey}",
  cubit: cubit,
  data: data,
  widgetArgs: {},
);

// Validate required fields
if (productIdKey == null) return data;

// Mutate local variable
Map productCartMap = getValue(...) ?? {};
productCartMap[key] = updatedValue;

// Write back to cubit
updateValue(
  key: "\${cart.productCartMap}",
  value: productCartMap,
  data: data,
  widgetArgs: {},
);

// Persist (delegates to CartUtil or other actions)
return CartUtil.persistCartAfterChange(cubit, data, widgetArgs: widgetArgs);
```

---

## Cart Line Key Building

Always use `CartLineKeyUtil.build()`:
```dart
// With options
String key = CartLineKeyUtil.build(
  itemId: product[productIdKey],
  optionIds: selectionRows.map((r) => r['OPTION_ID']).toList(),
  batchId: product['BATCH_ID']
);

// Assign and store in map
updatedProduct[CartLineKeyUtil.cartLineKeyField] = key;
productCartMap[key] = updatedProduct;
```

---

## Options Handling

**When copying options from menu to cart:**
1. Map menu fields via `productKeyMapping`
2. Preserve `CUST_ORDER_DETAIL_SELECTED_OPTIONS` (options object)
3. **After** mapping, apply computed price:
   ```dart
   IncrementCartAction.applyComputedUnitPriceFromOptions(
     updatedProduct, product
   );
   // Overwrites CUST_ORDER_DETAIL_ITEM_PRICE if COMPUTED_PRICE set
   ```

---

## Batch Handling

**Normalize batch fields** from menu to cart:
```dart
final dynamic batchIdVal = product['BATCH_ID'] ?? product['CUST_ORDER_DETAIL_BATCH_ID'];
if (batchIdVal != null) {
  updatedProduct['CUST_ORDER_DETAIL_BATCH_ID'] = batchIdVal;
}
final dynamic batchCodeVal = product['BATCH_CODE'] ?? product['CUST_ORDER_DETAIL_BATCH_CODE'];
if (batchCodeVal != null) {
  updatedProduct['CUST_ORDER_DETAIL_BATCH_CODE'] = batchCodeVal;
}
```

---

## Quantity Delta Logic

When qty changes (e.g., user adjusts from 2 → 5):
```dart
final targetQty = 5;
final currentQty = _currentLineQty(...);
final delta = targetQty - currentQty;  // 3

if (delta > 0) {
  for (int i = 0; i < delta; i++) {
    await _commitIncrement(...);  // Call 3 times
  }
} else if (delta < 0) {
  for (int i = 0; i < -delta; i++) {
    await _decrementLine(...);    // Call |delta| times
  }
}
```

Each increment/decrement triggers persist, creating separate order updates.

---

## Silent No-Ops

Actions silently return data unchanged if:
- Required config missing (productIdKey, etc.)
- No product in action
- Decrement qty already 0
- Empty cart in edit

No exception thrown; allows graceful degradation.
