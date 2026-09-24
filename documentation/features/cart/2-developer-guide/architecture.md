# Architecture

← [Developer guide](README.md) · [Documentation hub](../../README.md)

**Plain English:** [Concepts](../1-functional-guide/concepts.md)

---

## CartCubit

**File:** `lib/src/features/cart/cubit/CartCubit.dart`

Extends `ChatCubit<ChatState>`. Manages cart state and action dispatch.

### Registration

`getAdditionalChatActionProcessors()` registers 12 cart actions by type:
- `cartAction` (router)
- `cartAction_create`, `cartAction_update` (persistence)
- `cartAction_increment`, `cartAction_decrement` (quantity)
- `cartAction_setProductCartMap`, `cartAction_setCartItems` (sync)
- `cartAction_showOptions`, `cartAction_showBatchSelection` (UI sheets)
- `cartAction_review`, `cartAction_editCart`, `cartAction_saveCart` (flow)

`getAdditionalChatBuilders()` registers `CartAddButtonBuilder` for `cartAddButton` component.

### Initialization

`initChat()` copies `uiConfig['cart']` to state (`${cart}`), sets `${cart.enabled} = true` if unset.

### State Root

All cart data lives under `${cart.*}`:
- **Flags:** `enabled`, `created`, `editable`
- **Data:** `productCartMap`, `baseData`, `currentItemId`
- **Config:** `productIdKey`, `productQuantityKey`, `productKeyMapping`, `cartItemsBaseDataKey`
- **Actions:** `create`, `update`, `review`, `fetchOptions`
- **Cache:** Filled by action execution (options per itemId)

---

## Action Dispatch Flow

```
MiCubit.invokeAction(action: {actionType: "cartAction", actionName: "increment", ...})
  ↓
CartAction.execute() → resolves actionName, rewrites to "cartAction_increment"
  ↓
IncrementCartAction.execute()
  ↓ (updates productCartMap)
CartUtil.persistCartAfterChange()
  ↓
SetCartItemsAction (sanitizes options, batches)
  ↓
Syncs to order base data (${cartBaseData})
  ↓
CreateCartAction or UpdateCartAction (if persistOnChange = true)
```

---

## Key Utilities

**CartLineKeyUtil** — Builds composite keys:
```dart
build({itemId: 42, optionIds: [8, 13], batchId: 2024})
// → "42_8_13_b2024"
entriesForItem({productCartMap, itemId, productIdKey})
// → filters to all lines matching item (by key prefix or ID)
```

**CartUtil** — Config and persistence:
```dart
isCartEnabled(cubit)              // checks ${cart.enabled}
persistOnChange(cubit)            // checks ${cart.persistOnChange}
syncOrderBaseData(cubit)          // mirrors ${cartBaseData} → ${cart.baseData}
mirrorCartBaseData(cubit)         // mirrors ${cart.baseData} → ${cartBaseData}
flushCartToOrderBase(cubit, data) // SetCartItemsAction + mirror
persistCartAfterChange(cubit, data) // flush + create/update action
```

**OptionsSheetDataUtil** — Type-safe option API parsing:
```dart
readId(value), readInt/Double/String(value)
isActiveStatus(value)
readOptionGroups(optionData)  // extracts OPTION_GROUPS list
readCombinations(optionData)  // extracts COMBINATIONS list
```
