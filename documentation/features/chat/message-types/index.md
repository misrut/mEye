# Chat Message Types

Chat messages render via type-specific UI components. Each message type follows a pattern: **[Type].dart** (widget), **[Type]Builder.dart** (builder), and optionally **[Type]Card.dart** (card variant). Builders resolve message configs and instantiate widgets; cards delegate custom UI to avoid re-implementing base functionality.

| Message Type | Purpose |
|---|---|
| [ActionMessage](./ActionMessage.md) | Action buttons or quick-reply options |
| [ChatMessageCard](./ChatMessageCard.md) | Base card component for message containers |
| [ChatMessageCardList](./ChatMessageCardList.md) | List container rendering items as message cards |
| [CollapsibleGroupMessage](./CollapsibleGroupMessage.md) | Collapsible group of items |
| [CustomCardMessage](./CustomCardMessage.md) | Custom-rendered card UI |
| [ImageMessage](./ImageMessage.md) | Image gallery display |
| [ImageUploadMessage](./ImageUploadMessage.md) | File picker and S3 upload UI |
| [LargeCardChat](./LargeCardChat.md) | Large container with nested child components |
| [Message](./Message.md) | Plain text with optional images and action cards |
| [SmallCardMessage](./SmallCardMessage.md) | Simple 3-line text card with tap action |

Domain types (AddressMessage, CategoryMessage, MerchantMessage, OrderMessage, OrderSummaryMessage, ProductMessage) are not part of mEye. They ship in the `misrut_commerce` package and are registered through `MiExtension.messageTypes`, `cardTypes` and `chatBuilders`. Their docs live in `misrut-commerce/docs/chat_messages/`.
