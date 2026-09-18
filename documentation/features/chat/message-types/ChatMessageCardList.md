# ChatMessageCardList

Base widget for messages that render lists of cards or single cards with responsive Wrap layout.

**Location:** `lib/src/features/chat/ui/messages/ChatMessageCardList/`

- `data` — list or single item; if list, each item wrapped in SizedBox with responsive width
- `card` — optional card component config (used when buildCard resolves it)
- Extends Message; handles buildCards() override for list/single rendering
- 1-column default (crossAxisCount = 1) but subclasses can override (ActionMessage: 2 columns)
- Responsive: compact layout full-width, desktop splits 50% per card
- **Split:** ChatMessageCardList (widget) + ChatMessageCardListBuilder (builder)
