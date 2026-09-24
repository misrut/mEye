# Glossary

← [Functional guide](README.md) · [Documentation hub](../../README.md)

---

## Cart

JSON-driven order state container in meye. Holds products, quantities, options, and batch IDs. Syncs to order base data for persistence.

---

## Cart Line

One purchasable unit: product ID + option selections + batch + quantity. Keyed by `CartLineKeyUtil.build()`.

---

## Batch (Lot)

Inventory batch tracked by `BATCH_ID` and `BATCH_CODE`. Products may have multiple batches; user selects one during add.

---

## Product Mapping

Config map that translates menu field names to cart field names (e.g., `ITEM_ID` → `CUST_ORDER_DETAIL_ITEM_ID`).

---

## Option / Variant

Product configuration choice (e.g., size, toppings). Each option has `GROUP_ID` and `OPTION_ID`; selections affect final `COMPUTED_PRICE`.

---

## Combination

Validated pairing of option selections. Used for pricing rules and menu configuration.

---

## Order Base Data

The canonical order record (`${cartBaseData}`). Synced from cart and persisted via create/update actions.

---

## Cart Add Button

JSON-registered UI component (`cartAddButton`) that opens OptionsSheet modal on tap.
