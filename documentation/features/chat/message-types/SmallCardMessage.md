# SmallCardMessage

Simple tap-able card with up to three text lines and action on tap.

**Location:** `lib/src/features/chat/ui/messages/SmallCardMessage/`

**messageType key:** `"smallCard"`

- `line1` — primary text (18px bold)
- `line2` — secondary text (16px medium)
- `line3` — tertiary text (14px regular, lighter color)
- `action` — resolved on tap (only if active=true)
- Each line optional; renders only if non-null
- Tap invokes action with widgetArgs (or empty map if data null)
- **Widget/Builder/Card split:** SmallCardMessage (extends ChatMessageCardList) → buildCard() → SmallCardChat
- **Gotcha:** Tap disabled if active=false; action invoked synchronously; no loading or error feedback
