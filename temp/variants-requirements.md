# Variants / Options — Requirements

> Status: DRAFT — pending review
> Scope: Customer app ordering page (`custApp-ordering.json` + mEye SDK cart layer)

---

## 1. Overview

When a menu item has `HAS_OPTIONS = 1`, tapping the `CartAddButton` "Add" button must open an **Options Bottom Sheet** instead of immediately calling `cartAction_increment`. The user selects variants/addons, the price is computed client-side, and then the cart increment fires with the enriched item data.

The same item can be added multiple times with **different option configurations** — each configuration is a separate line item in the order. Tapping "+" again on an item that already has at least one configuration in the cart triggers a **"Repeat or New?" Bottom Sheet**.

Items without options (`HAS_OPTIONS = 0` or field absent) are completely unaffected.

---

## 2. New API

### `menuOption.getByItemId`

**Called:** When the Options Bottom Sheet opens.

**Request:**
```
POST /gl
{
  "workflow": "menuOption",
  "action": "getByItemId",
  "ITEM_ID": <number>
}
```

**Response — `DATA`:**
```json
{
  "OPTION_GROUPS": [
    {
      "GROUP_ID": 10,
      "GROUP_NAME": "Size",
      "GROUP_TYPE": "variant",       // "variant" | "addon"
      "IS_REQUIRED": 1,              // 1 = required, 0 = optional
      "MIN_SELECT": 1,
      "MAX_SELECT": 1,
      "DISPLAY_ORDER": 1,
      "GROUP_STATUS": "Active",
      "OPTIONS": [
        {
          "OPTION_ID": 101,
          "OPTION_NAME": "Regular",
          "OPTION_PRICE": 199,        // absolute base price for variant; delta for addon
          "OPTION_DISPLAY_ORDER": 1,
          "OPTION_STATUS": "Active"
        }
      ]
    }
  ],
  "COMBINATIONS": [
    // Empty [] when only 1 variant group (or no variants).
    // Populated when 2+ variant groups exist.
    {
      "COMBINATION_ID": 501,
      "OPTION_IDS": [301, 311],      // may arrive as JSON string — parse if needed
      "PRICE": 250,
      "STATUS": "Active"
    }
  ]
}
```

**Caching:** Cache the response in `state.data` under `${menuOptions.${ITEM_ID}}` for the session so re-opening the sheet doesn't re-fetch.

---

## 3. Updated API Payloads

### `order.create` and `order.update` — ITEMS with options

No new endpoint. Items **with** options must include two additional fields:

| Field | Notes |
|---|---|
| `CUST_ORDER_DETAIL_ITEM_PRICE` | Must be the **computed unit price** (variant base + addons total), not the raw `ITEM_PRICE` from the menu |
| `CUST_ORDER_DETAIL_SELECTED_OPTIONS` | Object (see shape below). Omit entirely for plain items (no change to existing behavior) |

**`CUST_ORDER_DETAIL_SELECTED_OPTIONS` shape:**
```json
{
  "COMBINATION_ID": 503,              // only when COMBINATIONS is non-empty; else omit
  "SELECTIONS": [
    {
      "GROUP_ID": 30,
      "GROUP_NAME": "Size",
      "GROUP_TYPE": "variant",
      "OPTION_ID": 302,
      "OPTION_NAME": "Large"
      // no OPTION_PRICE for variants (it's in VARIANT_PRICE / COMBINATIONS)
    },
    {
      "GROUP_ID": 32,
      "GROUP_NAME": "Toppings",
      "GROUP_TYPE": "addon",
      "OPTION_ID": 320,
      "OPTION_NAME": "Jalapeños",
      "OPTION_PRICE": 15              // addon delta price included
    }
  ],
  "VARIANT_PRICE": 320,               // base from combination or selected variant OPTION_PRICE
  "ADDONS_TOTAL": 15,                 // sum of selected addon OPTION_PRICEs
  "COMPUTED_PRICE": 335               // VARIANT_PRICE + ADDONS_TOTAL — this equals CUST_ORDER_DETAIL_ITEM_PRICE
}
```

### `order.review` / `order.reviewNew`

The existing JSON uses `order.review`. The backend has a newer `order.reviewNew` that returns richer line-item data including `CUST_ORDER_DETAIL_SELECTED_OPTIONS` per product row and proper charge/discount breakdowns. **For this feature, we continue using `order.review` unless the `orderSummary` widget needs to display per-line option details — that migration is a follow-up.**

---

## 4. Cart Line Identity for Options Items

### Current behavior (no options)
`productCartMap` is keyed by `ITEM_ID` (resolved through `productIdKey` / `productKeyMapping`). One entry per product.

### New behavior (options items)
Each unique combination of an item + its selected options is a **separate cart line**, identified by a `cartLineKey`:

```
cartLineKey = "{ITEM_ID}_{sorted_selected_OPTION_IDs_joined_by_underscore}"
```

Examples:
- Item 48, variant option 101 selected → `"48_101"`
- Item 48, variant 302 + addon 320 selected → `"48_302_320"`
- Item 48, variant 301 + variant 311 + addon 320 → `"48_301_311_320"`

**Rules:**
- Option IDs are always sorted ascending before joining, so the key is stable regardless of selection order.
- Plain items (no options) continue to use `ITEM_ID` as the key — no change.
- The `cartLineKey` is stored inside each `productCartMap` entry under `CUST_ORDER_DETAIL_CART_LINE_KEY` so it can be recovered when rebuilding the map from `ITEMS`.

### productCartMap entry for an options item

```json
{
  "CUST_ORDER_DETAIL_ITEM_ID": 48,
  "CUST_ORDER_DETAIL_ITEM_CODE": "PIZ-01",
  "CUST_ORDER_DETAIL_ITEM_NAME": "Italian Pizza",
  "CUST_ORDER_DETAIL_ITEM_PRICE": 335,
  "CUST_ORDER_DETAIL_QTY": 2,
  "CUST_ORDER_DETAIL_SELECTED_OPTIONS": { ... },
  "CUST_ORDER_DETAIL_CART_LINE_KEY": "48_302_320"
}
```

---

## 5. UX Flows

### 5.1 CartAddButton — display quantity for options items

`getQuantity(product)`:
- If `product['HAS_OPTIONS'] != 1`: existing logic (look up by ITEM_ID in `productCartMap`).
- If `product['HAS_OPTIONS'] == 1`: **sum** `CUST_ORDER_DETAIL_QTY` across all `productCartMap` entries whose `CUST_ORDER_DETAIL_CART_LINE_KEY` starts with `"{ITEM_ID}_"`. This is the total qty shown on the button.

### 5.2 Tapping "+" (Add / increment)

```
HAS_OPTIONS == 1?
│
├── NO → existing cartAction_increment (unchanged)
│
└── YES
      │
      Is there already ≥1 entry for this ITEM_ID in productCartMap?
      │
      ├── NO → open Options Bottom Sheet (fresh, § 6.1)
      │
      └── YES → open "Repeat or New?" Bottom Sheet (§ 6.2)
                  │
                  ├── "Repeat last" → open Options Bottom Sheet (§ 6.1)
                  │     pre-filled with the last-added configuration,
                  │     and qty already incremented by 1 (user just confirms)
                  │
                  └── "Add new customization" → open Options Bottom Sheet (§ 6.1)
                        fresh / blank start
```

"Last added configuration" = the `productCartMap` entry for this ITEM_ID with the **highest** `CUST_ORDER_DETAIL_QTY` (or the most recently inserted one if quantities are equal — implementation choice).

### 5.3 Tapping "−" (decrement)

```
HAS_OPTIONS == 1?
│
├── NO → existing cartAction_decrement (unchanged)
│
└── YES
      │
      Exactly 1 entry for this ITEM_ID in productCartMap?
      │
      ├── YES → cartAction_decrement for that cartLineKey
      │          (if qty reaches 0, remove from map — existing behavior)
      │
      └── NO (multiple configurations) → open "Manage Items" Bottom Sheet (§ 6.3)
```

### 5.4 Options selection → confirmed add

On "Add" button tap in the Options Bottom Sheet:

1. Build `selectedOptions` object (shape in § 3).
2. Compute `cartLineKey` from sorted selected OPTION_IDs.
3. Check if `cartLineKey` already exists in `productCartMap`:
   - **Yes** → increment its `CUST_ORDER_DETAIL_QTY` by 1 (same config, repeat).
   - **No** → create new entry at this `cartLineKey` with qty 1.
4. Dispatch `cartAction_increment` (adapted — passes full enriched product + `cartLineKey`).
5. Close sheet.

---

## 6. Bottom Sheet Specs

### 6.1 Options Bottom Sheet

**Trigger:** First add for an options item, or "Add new" branch of Repeat/New sheet.

**API call on open:**
- Check `${menuOptions.${ITEM_ID}}` in state. If present, use cache. If not, call `menuOption.getByItemId`.

**Layout (top → bottom):**
1. Item name + base `ITEM_PRICE` as "starting from ₹X" (shown while no variant selected).
2. For each `OPTION_GROUP` sorted by `DISPLAY_ORDER`, filtered to `GROUP_STATUS == "Active"`:
   - Group header: `GROUP_NAME` + required badge if `IS_REQUIRED == 1` + selection count hint if `MAX_SELECT > 1`.
   - Options sorted by `OPTION_DISPLAY_ORDER`, filtered to `OPTION_STATUS == "Active"`.
   - **`variant` group:** single-select chip/radio row. If `COMBINATIONS` is empty, show `OPTION_PRICE` on each chip. If `COMBINATIONS` is populated, show no per-option price (price comes from combination lookup).
   - **`addon` group:** multi-select checkbox row. Show `+₹OPTION_PRICE` delta on each option. Enforce `MIN_SELECT` / `MAX_SELECT`.
3. **Price display bar** (sticky at bottom of scroll area):
   - Updates live as user selects options.
   - Shows `₹{COMPUTED_PRICE}` (see § 7).
   - Label: "Total" or blank until all required variants are chosen; show "Select required options" placeholder otherwise.
4. **"Add" CTA button** (full width, primary color):
   - Disabled until all `IS_REQUIRED == 1` groups have a valid selection.
   - Label: "Add  ₹{COMPUTED_PRICE}" once price is known.

**Pre-fill mode (Repeat last):**
- All previously selected options are pre-checked/selected.
- Qty for this configuration is already n (the existing qty) — user tapping Add will increment to n+1.
- The price bar shows the existing computed price.

### 6.2 "Repeat or New?" Bottom Sheet

**Trigger:** Tapping "+" when `HAS_OPTIONS == 1` and ≥1 entry for this ITEM_ID exists.

**Layout:**
1. Title: "Add more {ITEM_NAME}?"
2. For each existing configuration (each `productCartMap` entry for this ITEM_ID):
   - Show selected options summary as a comma-separated string: "Large, Thin Crust, Jalapeños"
   - Show "₹{COMPUTED_PRICE} × {QTY}" on the right.
   - A "Repeat" button → opens Options Bottom Sheet pre-filled with this config.
3. Divider.
4. "Add new customization" option → opens fresh Options Bottom Sheet.
5. "Cancel" / dismiss.

### 6.3 "Manage Items" Bottom Sheet (decrement with multiple configs)

**Trigger:** Tapping "−" when `HAS_OPTIONS == 1` and 2+ configurations exist for this ITEM_ID.

**Layout:**
1. Title: "Remove from cart"
2. For each existing configuration:
   - Options summary string.
   - "₹{COMPUTED_PRICE} × {QTY}"
   - A "-" button → decrements that specific cartLineKey.
3. "Done" / dismiss.

---

## 7. Pricing Logic

### Case A — COMBINATIONS is empty (0 or 1 variant group)

```
VARIANT_PRICE = selected variant option's OPTION_PRICE
                (0 if no variant group exists)
ADDONS_TOTAL  = sum of OPTION_PRICE for each selected addon option
COMPUTED_PRICE = VARIANT_PRICE + ADDONS_TOTAL
```

### Case B — COMBINATIONS is non-empty (2+ variant groups)

```
selected_variant_option_ids = sorted list of OPTION_IDs from all "variant" group selections
matching_combination        = COMBINATIONS entry where OPTION_IDS (parsed) == selected_variant_option_ids
VARIANT_PRICE               = matching_combination.PRICE
ADDONS_TOTAL                = sum of OPTION_PRICE for each selected addon option
COMPUTED_PRICE              = VARIANT_PRICE + ADDONS_TOTAL
COMBINATION_ID              = matching_combination.COMBINATION_ID  (included in SELECTED_OPTIONS)
```

**If no combination matches yet** (user is still selecting): show `₹--` or "Select options" in the price bar. The Add button stays disabled.

---

## 8. Changes to Existing Dart Behavior

### `CartAddButton`

| Change | Detail |
|---|---|
| `getQuantity()` | New branch for `HAS_OPTIONS == 1`: sum qty across all `cartLineKey` entries for this ITEM_ID |
| `onTap "+"` | New branch: if `HAS_OPTIONS == 1`, route to options flow (§ 5.2) instead of direct `cartAction_increment` |
| `onTap "−"` | New branch: if `HAS_OPTIONS == 1` and multiple configs, open Manage Items sheet (§ 6.3) |

### `IncrementCartAction`

| Change | Detail |
|---|---|
| Map key | If action contains `cartLineKey`, use it as the `productCartMap` key. Otherwise fall back to current `ITEM_ID` key (plain items unchanged). |
| Product data | If action contains `selectedOptions`, write `CUST_ORDER_DETAIL_SELECTED_OPTIONS`, `CUST_ORDER_DETAIL_ITEM_PRICE` (computed), and `CUST_ORDER_DETAIL_CART_LINE_KEY` into the map entry before saving. |

### `DecrementCartAction`

| Change | Detail |
|---|---|
| Map key | If action contains `cartLineKey`, use it. Otherwise current `ITEM_ID` key. |

### `SetProductCartMapAction`

| Change | Detail |
|---|---|
| Rebuild key | When iterating `cart.baseData.ITEMS`, if an item has `CUST_ORDER_DETAIL_CART_LINE_KEY`, use that as the map key. Otherwise use `productIdKey` (ITEM_ID). This ensures the map survives a `prebookFlow` re-hydration correctly. |

### `SetCartItemsAction`

No change needed. It already does `productCartMap.values.toList()` — the enriched entries (including `CUST_ORDER_DETAIL_SELECTED_OPTIONS`, `CUST_ORDER_DETAIL_ITEM_PRICE`, `CUST_ORDER_DETAIL_CART_LINE_KEY`) are already in each map value and will be included in `ITEMS`.

---

## 9. JSON Config Changes (`custApp-ordering.json`)

No changes required to the existing action flow (`cart.create`, `cart.update`, `cart.review`). The enriched item data flows through transparently.

The only optional addition is caching the fetched options response:

```json
// Inside the options bottom sheet fetch (new Dart widget — not a JSON action):
// stateKey: "${menuOptions.${ITEM_ID}}"
// innerKey: "${DATA}"
```

This is purely a Dart-side concern; the JSON page config does not need to define a new action for opening the bottom sheet. The `CartAddButton` widget itself decides to open the sheet and makes the API call.

---

## 10. Edge Cases

| Case | Handling |
|---|---|
| `menuOption.getByItemId` fails | Show error snackbar, do not open sheet, do not add to cart |
| User dismisses Options Bottom Sheet without confirming | Cart unchanged |
| User dismisses "Repeat or New?" sheet | Cart unchanged |
| `COMBINATIONS` array arrives as `OPTION_IDS` being a JSON string | Parse with `jsonDecode` before matching |
| All variant options in a group are `OPTION_STATUS == "Inactive"` | Hide the group; if the group was `IS_REQUIRED`, disable Add button and show "Some options unavailable" |
| Combination lookup returns no match (data inconsistency) | Show "Unable to price this selection" and disable Add |
| Same ITEM_ID added as both a plain item (historically, before `HAS_OPTIONS` existed) and options item | Not a valid scenario — `HAS_OPTIONS` is fixed at the item level. Treat any pre-existing plain entry as-is; new taps always go through options flow if `HAS_OPTIONS == 1`. |
| `CUST_ORDER_DETAIL_CART_LINE_KEY` missing from an ITEMS entry after `getOrderDetailsByOrderId` (re-hydrate) | Fall back to keying by ITEM_ID + auto-generating key from `SELECTED_OPTIONS.SELECTIONS` option IDs if present |
| `prebookFlow` re-hydration of an order that has options items | `SetProductCartMapAction` must use the new key logic (§ 8) to correctly reconstruct the `productCartMap` |

---

## 11. Out of Scope (this iteration)

- Switching `order.review` to `order.reviewNew` for richer `orderSummary` display.
- Editing a specific options configuration after it is in the cart (other than +/- qty through the Manage Items sheet).
- Merchant-side option stock management (e.g. an option being sold out).
