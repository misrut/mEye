# ChatMessageCard

Base widget for all message card types; handles styling, borders, shadows, tap actions, and active/inactive states.

**Location:** `lib/src/features/chat/ui/messages/ChatMessageCard/`

- `data` — payload passed to child on tap (optional; may be null)
- `action` — action invoked when card tapped (active state only)
- `active` — controls interactive state and visual styling (colors, borders)
- Subclassed by ActionCard, AddressMessageCard, CategoryCard, CustomCardChat, ImageCard, ProductMessageCard, etc.
- **Gotcha:** IgnorePointer disables tap when not active; tap passes data + widgetArgs to action
