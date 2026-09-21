# What is Cart?

← [Functional guide](README.md) · [Documentation hub](../../README.md)

The **Cart feature** is a JSON-driven state container and action system that manages product selections, quantities, options (variants, add-ons), and batch assignments during ordering flows.

---

## Core Purpose

Cart holds **mutable order state** as users build their purchase:
- Products added to cart with quantities
- Option selections (e.g., size, toppings) that affect price
- Inventory batch assignments (for batch-tracked products)
- Sync to **order base data** for persistence and checkout

---

## How it Integrates

**Cart is consumed by two page layouts:**

- **Ordering layouts** (`orderingPageLayout`) — browse menu, add items to cart via `cartAddButton`, show cart summary in side pane or bottom sheet
- **Purchase ordering layouts** (`purchaseOrderingPageLayout`) — read cart items from state, display batch codes and expiry dates, let users remove/adjust quantities

Cart **does not own the checkout flow**—it hands off curated order data (`${cart.baseData}`) to create/update actions configured by the page.

---

## Key Deliverable

When an item is added:
1. User selects product and options (via `ShowOptionsSheetAction`)
2. If product has inventory batches, user picks batch (via `ShowBatchSelectionSheetAction`)
3. Cart line is built: `itemId_optionIds_batchId` (composite key)
4. Quantity incremented or new line created
5. Cart flushed to order base data and persisted (create or update order)

The cart state lives in `${cart.*}` (cubit data), mirrored to `${cartBaseData}` for page-level access.
