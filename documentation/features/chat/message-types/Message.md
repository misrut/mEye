# Message

Plain text message with optional images and action cards.

**Location:** `lib/src/features/chat/ui/messages/Message/`

**messageType key:** `"message"` (default/fallback for untyped messages)

- `text` — message body string
- `images` — List of image Urls or Maps with `{s3Path, s3Url, ...}`
- `profilePhoto` — ignored; sender avatar URL comes from the `chat.defaultSenderAvatarUrl` extension setting (see deviations-from-plan.md)
- `actions` — List of action maps (not rendered in base Message)
- `sentByClient` — bool; determines alignment, bubble color, padding
- `delay` — int; gates load with spinner until message marked `loaded: true`
- `textStyle` — optional text style name (default: 'bodyLarge')
- `maxLines` — line limit (default: 4)
- Grid layout for 2-6 images; single image full width
- **Widget/Builder/Card split:** Message + MessageBuilder only (no separate card; inline UI)
- **Gotcha:** Loads with spinner unless sentByClient=true; image URLs auto-resolved from storage; sendByClient messages right-aligned
