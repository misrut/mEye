# OrderSummaryMessage

Shows order summary with itemized cart, prices, discounts, charges, and totals.

**Location:** `lib/src/features/chat/ui/messages/OrderSummaryMessage/`

**messageType key:** `"orderSummary"`

- `data` — Map with cart summary: `PRODUCTS` (list of items), `SUBTOTAL`, `DISCOUNT_TOTAL`, `CHARGE_TOTAL`, `TOTAL`, `DISCOUNTS` (list), `CHARGES` (list)
- Merges cart state (`${cart}`) with summary; items editable if `cart.editable: true` and message active
- Edit/Save button (top right) toggles cart edit mode; save button disabled while calculating
- Items show name, options, combos, prices (with listing price strikethrough if discounted)
- Collapsible "View/Hide Details" for discount/charge breakdown
- **Widget/Builder/Card split:** OrderSummaryMessage (extends Message) → overrides buildCards() → OrderSummaryCardBody
- **Gotcha:** Editable state requires active=true and cart data; increment/decrement via cartAction invokes; line item matching by CUST_ORDER_DETAILS_ID or item/options signature
