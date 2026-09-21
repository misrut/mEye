# ImageMessage

Displays images (single URL or list) in a rounded card with network image loading.

**Location:** `lib/src/features/chat/ui/messages/ImageMessage/`

- `imageUrl` — string or list of image URLs; uses first item if list
- Empty URLs render as null (no card shown)
- Container 412x412 max, FittedBox covers aspect
- **Split:** ImageMessage (widget) + ImageMessageBuilder (builder) + ImageCard (card)
- Extends ChatMessageCardList; overrides buildCards() to render single ImageCard
