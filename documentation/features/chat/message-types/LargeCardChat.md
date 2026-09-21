# LargeCardChat

Renders a large card container with nested child components arranged vertically.

**Location:** `lib/src/features/chat/ui/messages/LargeCardChat/`

**messageType key:** `"largeCard"`

- `children` — List of component config Maps to render as nested widgets
- Component references resolved via `buildComponent()` (supports `${...}` templates)
- Children rendered in Column with CrossAxisAlignment.start
- **Widget/Builder/Card split:** LargeCardChat + LargeCardChatBuilder only (no separate card)
- **Gotcha:** Requires non-null children array; empty children renders as null
