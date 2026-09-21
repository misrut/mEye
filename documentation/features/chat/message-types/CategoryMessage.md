# CategoryMessage

Displays merchant and category info (logo, merchant name, category name) in a compact card.

**Location:** `lib/src/features\chat\ui\messages\CategoryMessage/`

- `data` — map with `MERCH_NAME`, `MERCH_LOGO_PATH`, `CAT_NAME`
- Logo rendered as 28x28 circular image with white background; falls back to no logo if missing
- **Split:** CategoryMessage (widget) + CategoryMessageBuilder (builder) + CategoryCard (card)
- Extends ChatMessageCardList; handles list or single data
