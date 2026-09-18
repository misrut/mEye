# OrderMessage

Displays order status card with ID, merchant, price, and payment link/UPI options.

**Location:** `lib/src/features/chat/ui/messages/OrderMessage/`

**messageType key:** `"order"`

- `data` — Map with: `CUST_ORDER_ID`, `CUSTOM_INVOICE_ID`, `CUST_ORDER_TOTAL_PRICE`, `MERCH_NAME`, `MERCH_PHONE`, `CUST_ORDER_STATUS`, `PAYMENT_STATUS`, `ORDER_PAYMENT_STATUS`, `PAYMENT_LINK`, `UPI_ID`, `PAYMENT_QR`
- Order ID (custom or numeric); total price row; merchant call icon
- Status badge with forward/location icon (conditional on PreBook vs. delivered)
- Conditional "View Payment Options" link triggers action chain (payment link or UPI)
- **Widget/Builder/Card split:** OrderMessage (extends ChatMessageCardList) → buildCard() → OrderCard
- **Gotcha:** Payment UI shows only if status is not PreBook/Delivered and payment is Active/Requested; payment action chain embeds nested addMessage actions
