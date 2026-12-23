# ActionMessage

Renders a grid of action buttons in a 2-column layout within a chat message.

**Location:** `lib/src/features/chat/ui/messages/ActionMessage/`

- `data` or `actions` — list of action objects to render as buttons
- `label` — button text displayed on each ActionCard
- `large`, `center` — layout styling flags
- `maxLines`, `textStyle` — text rendering options
- **Split:** ActionMessage (widget) + ActionMessageBuilder (builder) + ActionCard (card variant)
- **Gotcha:** `CUSTOM_ACTION_BUTTON` flag auto-set on actions to distinguish from data items
