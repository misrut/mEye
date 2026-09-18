# Chat Message Types

Chat messages render via type-specific UI components. Each message type follows a pattern: **[Type].dart** (widget), **[Type]Builder.dart** (builder), and optionally **[Type]Card.dart** (card variant). Builders resolve message configs and instantiate widgets; cards delegate custom UI to avoid re-implementing base functionality.

| Message Type | Purpose |
|---|---|
| [ActionMessage](./ActionMessage.md) | Action buttons or quick-reply options |
| [AddressMessage](./AddressMessage.md) | Delivery/address selection UI |
| [CategoryMessage](./CategoryMessage.md) | Category/menu navigation cards |
| [ChatMessageCard](./ChatMessageCard.md) | Base card component for message containers |
| [ChatMessageCardList](./ChatMessageCardList.md) | List container rendering items as message cards |
| [CollapsibleGroupMessage](./CollapsibleGroupMessage.md) | Collapsible group of items |
| [CustomCardMessage](./CustomCardMessage.md) | Custom-rendered card UI |
| [ImageMessage](./ImageMessage.md) | Image gallery display |
| [ImageUploadMessage](./ImageUploadMessage.md) | File picker and S3 upload UI |
| [LargeCardChat](./LargeCardChat.md) | Large container with nested child components |
| [MerchantMessage](./MerchantMessage.md) | Merchant info card (logo, name, address) |
| [Message](./Message.md) | Plain text with optional images and action cards |
| [OrderMessage](./OrderMessage.md) | Order status and payment options |
| [OrderSummaryMessage](./OrderSummaryMessage.md) | Cart summary with itemization and totals |
| [ProductMessage](./ProductMessage.md) | Product card with image, price, and cart buttons |
| [SmallCardMessage](./SmallCardMessage.md) | Simple 3-line text card with tap action |
