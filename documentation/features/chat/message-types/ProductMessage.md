# ProductMessage

Displays product card with image, name, price, description, and cart add/increment buttons.

**Location:** `lib/src/features/chat/ui/messages/ProductMessage/`

**messageType key:** `"product"`

- `data` — Map with: `ITEM_NAME`, `ITEM_PRICE`, `ITEM_LISTING_PRICE`, `ITEM_PHOTO_PATH` (List), `ITEM_DESC`, `ITEM_STATUS`, `CAT_STATUS`, `HAS_OPTIONS`, `COMBO_ITEMS`, `TAG_NAME`, `TAG_COLOUR`
- `showMerchDetails` — bool; shows merchant logo and name row if true
- `showCartButton` — bool; hides cart buttons if false
- Quantity from cart state (not message data); increment/decrement invokes cartAction
- Products with options (HAS_OPTIONS=true) show ManageItemsSheet on decrement if qty > 1
- Out-of-stock shown if ITEM_STATUS or CAT_STATUS = "Inactive"
- **Widget/Builder/Card split:** ProductMessage (extends ChatMessageCardList) → buildCard() → ProductMessageCard
- **Gotcha:** Cart quantity synced from ${cart.productCartMap} keyed by product ID; optional items validated against cart state; redirect link ("ITEM_REDIRECT": "Active") opens external URL instead of cart
