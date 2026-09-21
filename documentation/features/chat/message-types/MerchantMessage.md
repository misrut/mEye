# MerchantMessage

Displays merchant information card with logo, name, and address.

**Location:** `lib/src/features/chat/ui/messages/MerchantMessage/`

**messageType key:** `"merchant"`

- `data` — Map with merchant info: `MERCH_LOGO_PATH`, `MERCH_NAME`, `ADDR_LN_2`, `CITY`, `PRIMARY_ADDRESS`
- `text`, `profilePhoto`, `actions`, `sentByClient`, `delay` — inherited from ChatMessageCardList
- PIN icon toggles active state visually (no action wired)
- Row layout: logo + name/address column + pin icon
- **Widget/Builder/Card split:** MerchantMessage (extends ChatMessageCardList) → buildCard() → MerchantCard
- **Gotcha:** Logo and address fields optional; falls back to PRIMARY_ADDRESS if ADDR_LN_2/CITY absent
