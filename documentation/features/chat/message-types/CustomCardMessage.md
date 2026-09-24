# CustomCardMessage

Wraps arbitrary child components in a card container with optional tap action and active/inactive styling.

**Location:** `lib/src/features/chat/ui/messages/CustomCardMessage/`

- `childComponent` — Widget to render inside card body
- `data`, `action` — passed to action on tap (optional; may be null)
- `active` — controls tap interactivity; GestureDetector disabled when inactive
- **Split:** CustomCardChat (widget) + CustomCardChatBuilder (builder)
- Extends ChatMessageCard; buildCardBody wraps child in GestureDetector
