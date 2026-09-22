# AddressMessage

Renders structured address data (type, name, street lines, postal code) in a readable card format.

**Location:** `lib/src/features/chat/ui/messages/AddressMessage/`

- `data` — address map with keys: `ADDR_TYPE`, `ADDR_NAME`, `ADDR_LN_1`, `ADDR_LN_2`, `ADDR_LN_3`, `POSTAL_CODE`
- `action` — optional action on tap
- Missing fields render as SizedBox.shrink (no overflow)
- **Split:** AddressMessage (widget) + AddressMessageBuilder (builder) + AddressMessageCard (card)
- Extends ChatMessageCardList; renders single card per data item
