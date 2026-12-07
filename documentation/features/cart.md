# Cart Feature

Shopping cart system for order management: tracks items, quantities, options, and batch selections. Integrates with JSON-driven UI via `CartCubit` (extends `ChatCubit`), which registers cart-specific actions and the `cartAddButton` component for menu product ordering flows.

## Actions

### CartAction

Router for cart operations; dispatches by `actionName` to sub-actions (e.g., `cartAction_create`).

**Location:** `lib/src/features/cart/actions/CartAction.dart`

**actionType key:** `"cartAction"`

- `actionName` — sub-action to invoke (create, update, review, increment, decrement, etc.)
- Remaps to `cartAction_{actionName}` before resolution
- **Gotcha:** actionName must match a registered sub-action or throws

### CreateCartAction

Create new cart / order via `${cart.create}` action; optionally prompt for unique identifier.

**Location:** `lib/src/features/cart/actions/CreateCartAction.dart`

**actionType key:** `"cartAction_create"`

- `${cart.create}` — action to execute for creation
- `${cart.captureUniqueIdentifier}` — optional field key for user input (shows popup if not filled)
- `${cart.captureUniqueIdentifierPopup}` — popup config for identifier prompt
- Sets `${cart.created} = true` on success
- **Gotcha:** awaits until created flag set (busy-waits with 1s delay)

### UpdateCartAction

Update existing cart / order via `${cart.update}` action.

**Location:** `lib/src/features/cart/actions/UpdateCartAction.dart`

**actionType key:** `"cartAction_update"`

- `${cart.update}` — action to execute for update
- No params; resolves and executes the configured update action

### ReviewCartAction

Transition to review mode; polls for cart creation, then runs `${cart.review}` action.

**Location:** `lib/src/features/cart/actions/ReviewCartAction.dart`

**actionType key:** `"cartAction_review"`

- `${cart.review}` — action to execute in review (display summary, finalize order)
- Sets `${cart.editable} = false` after review action completes
- **Gotcha:** blocks until `${cart.created} = true` (busy-waits 1s intervals)

### SaveCartAction

Save cart and transition to review; calls `cartAction_review` internally.

**Location:** `lib/src/features/cart/actions/SaveCartAction.dart`

**actionType key:** `"cartAction_saveCart"`

- No direct params; delegates to review action
- Convenience wrapper for save-then-review flow

### IncrementCartAction

Add one unit of a product to cart, applying options and batch ID if present.

**Location:** `lib/src/features/cart/actions/IncrementCartAction.dart`

**actionType key:** `"cartAction_increment"`

- `product` — product map from menu data, or an existing cart line (has `productIdKey`; copied as is, see `toCartLine`). Without an item id no line is added
- `cartLineKey` — optional composite key for options (if not set, uses `productIdKey`)
- `${cart.productKeyMapping}` — menu→cart field mapping (e.g., ITEM_PRICE → CUST_ORDER_DETAIL_ITEM_PRICE)
- `${cart.productIdKey}`, `${cart.productQuantityKey}` — cart field names
- Extracts `COMPUTED_PRICE` from options to override unit price
- Calls `CartUtil.persistCartAfterChange()` after increment
- **Gotcha:** maps options' computed price onto unit price field (replaces mapped value)

### DecrementCartAction

Remove one unit of a product from cart; deletes line if quantity reaches zero.

**Location:** `lib/src/features/cart/actions/DecrementCartAction.dart`

**actionType key:** `"cartAction_decrement"`

- `product` — product reference
- `cartLineKey` — composite key (if set) or productIdKey lookup
- `${cart.productCartMap}` — cart state; modified in-place
- Removes line entirely when qty hits 0
- Calls `CartUtil.persistCartAfterChange()` after decrement
- **Gotcha:** silent no-op if qty already 0

### SetProductCartMapAction

Reconstruct cart map from serialized items list; builds composite keys for items with options.

**Location:** `lib/src/features/cart/actions/SetProductCartMapAction.dart`

**actionType key:** `"cartAction_setProductCartMap"`

- `${cart.cartItemsBaseDataKey}` — key to list of cart items in order base data
- `${cart.productIdKey}` — field name for product ID
- Parses JSON-encoded `CUST_ORDER_DETAIL_SELECTED_OPTIONS` if needed
- Builds `CartLineKeyUtil.build()` key for items with option selections
- Stores result in `${cart.productCartMap}`

### SetCartItemsAction

Sync cart to order base data; sanitizes options and batch IDs, stores as list.

**Location:** `lib/src/features/cart/actions/SetCartItemsAction.dart`

**actionType key:** `"cartAction_setCartItems"`

- `${cart.productCartMap}` — source cart data (values)
- `${cart.cartItemsBaseDataKey}` — target key for cart items list
- Clears empty `CUST_ORDER_DETAIL_SELECTED_OPTIONS` maps
- Normalizes `BATCH_ID` / `BATCH_CODE` to `CUST_ORDER_DETAIL_*` fields
- Stores final list at `${cart.baseData.$cartItemsBaseDataKey}`

### ShowOptionsSheetAction

Open modal sheet for product option selection (variants, add-ons); handles single and batch increments.

**Location:** `lib/src/features/cart/actions/ShowOptionsSheetAction.dart`

**actionType key:** `"cartAction_showOptions"`

- `product` — menu product to configure
- Shows `RepeatOrNewSheet` if product already in cart (choose repeat or new variant)
- Shows `OptionsSheet` for selection UI
- Caches fetched options at `${menuOptions[itemId]}`
- Commits increment via `_commitIncrementBatch()` (qty delta-based) or routes to batch selection if `product.HAS_BATCHES`
- **Gotcha:** qty calc subtracts current quantity; delta 0 silently returns

### ShowBatchSelectionSheetAction

Open modal for batch selection when product has inventory batches.

**Location:** `lib/src/features/cart/actions/ShowBatchSelectionSheetAction.dart`

**actionType key:** `"cartAction_showBatchSelection"`

- `product` — enriched product with options already selected
- Fetches batches via `/gl` inventory API (resolves org/merchant/user IDs from global state or product)
- Shows `BatchSelectionSheet` for selection
- Commits multiple increments (one per unit of requested qty) with batch ID & code baked in
- **Gotcha:** API access check resolves inventory roles; caches response under BATCH_LIST_RESP

### EditCartAction

Re-enable cart editing; reconstructs cart map from summary or base data.

**Location:** `lib/src/features/cart/actions/EditCartAction.dart`

**actionType key:** `"cartAction_editCart"`

- `${cart.editable}` — sets to true
- Calls `SetProductCartMapAction` to rebuild cart map from items
- Falls back to `${cart.summary.PRODUCTS}` if cart items empty
- **Gotcha:** silently uses empty cart if both sources missing

## UI Components

### CartPage

Top-level page widget for cart flows; wraps config in `MiPage<CartCubit>`.

**Location:** `lib/src/features/cart/ui/CartPage.dart`

- Plain widget; hosts `MiPage` with `CartCubit`
- Merges widget uiConfig and pageArgs, passes to page builder
- **Registration:** not JSON-registered; used as route destination

### CartAddButton

Button widget for adding products to cart; triggers option sheet on press.

**Location:** `lib/src/features/cart/ui/CartAddButton/CartAddButton.dart`

- Extends `MiStatelessWidgetDeprecated`
- **Registration:** not directly registered; only instantiated by `CartAddButtonBuilder`
- Shows modal sheet (ManageItemsSheet) on tap

### CartAddButtonBuilder

JSON-registered builder for `cartAddButton` component.

**Location:** `lib/src/features/cart/ui/CartAddButton/CartAddButtonBuilder.dart`

**componentName:** `"cartAddButton"`

- Implements `IMiWidgetBuilder`; builds `CartAddButton` from JSON config
- Registered in `CartCubit.getAdditionalChatBuilders()`
- Params: `color`, `width`, `height`, `padding`, `margin`, `alignment`, `productData`, `active`

### OptionsSheet

Stateful modal for product variants and add-ons selection; builds qty-adjusted cart line key.

**Location:** `lib/src/features/cart/ui/OptionsSheet/OptionsSheet.dart`

- Extends `MiStatefulWidget`; internal Flutter widget (not JSON-registered)
- Loads `OPTION_GROUPS` and `COMBINATIONS` (parses OptionIds from JSON-encoded strings if needed)
- Renders option groups; tracks selections in Map<groupId, List<optionId>>
- Qty spinner; apply / cancel buttons trigger `onIncrementSelection` or `onDecrementLine` callbacks
- **Gotcha:** the confirm button pops the sheet BEFORE awaiting `onIncrementSelection`. For items with both options and batches the callback opens `BatchSelectionSheet`; popping afterwards would close that new sheet before it builds (so `getSaleBatches` is never called) and the item would silently not be added.
- **Registration:** none; shown via `WoltModalSheet` from `ShowOptionsSheetAction`

### BatchSelectionSheet

Stateful modal for selecting inventory batch and quantity.

**Location:** `lib/src/features/cart/ui/BatchSelectionSheet/BatchSelectionSheet.dart`

- Extends `MiStatefulWidget`; internal Flutter widget
- Loads batch list, renders batch cards (id, code, available qty, price)
- Qty spinner; confirm button triggers `onConfirmSelection(selectedBatch, qty)` callback
- **Registration:** none; shown via `WoltModalSheet` from `ShowBatchSelectionSheetAction`

### RepeatOrNewSheet

Stateful modal shown when product already in cart; choice to repeat last variant or add new.

**Location:** `lib/src/features/cart/ui/OptionsSheet/RepeatOrNewSheet.dart`

- Extends `StatelessWidget`; internal Flutter widget
- Lists existing configs with option summary and price
- Buttons: "Add New" or "Repeat" (with tap-to-select existing)
- **Registration:** none; shown via `WoltModalSheet` from `ShowOptionsSheetAction`

### ManageItemsSheet

(Not yet documented; minimal usage — manage/remove items from cart)

**Location:** `lib/src/features/cart/ui/OptionsSheet/ManageItemsSheet.dart`

- Extends `MiStatefulWidget`; internal Flutter widget
- **Registration:** none

## State Management

### CartCubit

Extends `ChatCubit<ChatState>`; registers 12 cart actions and `CartAddButtonBuilder`.

**Location:** `lib/src/features/cart/cubit/CartCubit.dart`

**Methods:**
- `getAdditionalChatActionProcessors()` — returns map of all 12 `CartAction` subclasses by `actionType`
- `getAdditionalChatBuilders()` — returns `CartAddButtonBuilder` for `"cartAddButton"` component
- `initChat()` — copies `uiConfig['cart']` to state, sets `${cart.enabled} = true` if unset
- `invokeCustomAction()` — no-op (returns data unchanged)
- `defaultErrorAction` — shows error message + suggests "View Menu" / "View Cart" actions

**State keys (all under `${cart.*}`):**
- `.enabled`, `.created`, `.editable` — flags
- `.productCartMap` — keyed map of cart items
- `.baseData.*` — order/base data (nested)
- `.create`, `.update`, `.review` — actions to invoke for each operation
- `.productIdKey`, `.productQuantityKey`, `.productKeyMapping` — cart field config
- `.cartItemsBaseDataKey` — key in baseData for items list
- `.currentItemId` — for options sheet caching
- `${menuOptions}` — options cache (per itemId)

## Utilities

### CartLineKeyUtil

Builds composite keys for cart lines distinguishing products with different options/batches.

**Location:** `lib/src/features/cart/utils/CartLineKeyUtil.dart`

- `build({itemId, optionIds, batchId})` — constructs key as `${itemId}_${sortedOptionIds}_b${batchId}` (batch suffix optional)
- `fromCartEntry(entry)` — extracts `CUST_ORDER_DETAIL_CART_LINE_KEY` field
- `entriesForItem({productCartMap, itemId, productIdKey})` — filters map to lines matching item (by line key prefix or productIdKey)
- **Gotcha:** option IDs auto-sorted and parsed as ints; empty result if no line key set and IDs can't parse

### CartUtil

Config and persistence helpers for cart operations.

**Location:** `lib/src/features/cart/utils/CartUtil.dart`

- `isCartEnabled(cubit)` — checks `${cart.enabled}`
- `persistOnChange(cubit)` — checks `${cart.persistOnChange}` (default true)
- `syncOrderBaseData(cubit, source)` — mirrors order data into `${cart.baseData}` (source from configurable key, e.g. `${cartBaseData}`)
- `mirrorCartBaseData(cubit)` — copies cart base data back to root (`${cartBaseData}`)
- `flushCartToOrderBase()` — calls `SetCartItemsAction`, then mirrors
- `persistCartAfterChange()` — flushes cart; if persistOnChange true, routes to create or update action based on `${cart.baseData.CUST_ORDER_ID}` presence
- **Gotcha:** create/update decisions depend on order ID; null triggers create

### OptionsSheetDataUtil

Typed accessors for menu option API payloads (options groups, combinations).

**Location:** `lib/src/features/cart/utils/OptionsSheetDataUtil.dart`

- `readBool(value)`, `readInt(value, defaultValue)`, `readDouble(value)`, `readString(value)`, `readId(value)` — coerce/default values
- `isActiveStatus(value)` — checks `value == "Active"` (API sends string statuses)
- `readOptionGroups(optionData)` — extracts and filters `OPTION_GROUPS` list
- `readCombinations(optionData)` — extracts and filters `COMBINATIONS` list
- **Gotcha:** API sends integer IDs and status strings; missing status treated as active
