# Chat Feature — conventions & sync-set

Load when: editing the chat feature — ChatCubit/ChatState, chat actions, or any message-type UI component.

## Conventions

Skim **documentation/features/chat/overview.md** and **message-types/index.md** first for the overview. The pattern for chat message types is:

- **[Type].dart** — widget displaying the message
- **[Type]Builder.dart** — builder implementing `IMiWidgetBuilder`, resolves config and instantiates the widget
  - Each builder defines `static const componentName = 'xyz'` (the factory dispatch key)
  - Many also define `static const componentTypeName = 'abc'` (for routing via message/card type dispatch)
- **[Type]Card.dart** (optional) — specialized card-only rendering when the message appears inside a card container

Builders are registered in **ChatCubit.getAdditionalBuilders()** (lib/src/features/chat/cubit/ChatCubit.dart), which also merges `MiExtensionRegistry.current.chatBuilders` from installed extensions. ChatCubit also defines chat-specific actions in **getAdditionalActionProcessors()** (line 91–108). See **documentation/features/chat/cubit-and-actions.md** for action reference and ChatCubit API.

## Dispatch points

Two routers dispatch messages by type:

1. **MessageBuilder.dart** — first consults `MiExtensionRegistry.current.messageTypes[messageType]` (extension-supplied types, e.g. domain types from misrut_commerce), then routes the generic types by `componentTypeName`. Falls back to `Message` widget if no match.

2. **ChatMessageCardBuilder.dart** — first consults `MiExtensionRegistry.current.cardTypes[cardType]`, then routes the generic card types (largeCard, custom, imageUpload) by `componentTypeName`. Returns SizedBox.shrink() if no match.

Reference docs: **documentation/features/chat/overview.md** | **cubit-and-actions.md** | **ui-shell.md** | **message-types/index.md**

## Domain message types live outside mEye

Domain types (product, order, orderSummary, address, category, merchant) are NOT in this folder. Their widgets, builders and cards live in the `misrut_commerce` package (`lib/src/chat_messages/`) and their docs in `misrut-commerce/docs/chat_messages/`. The package supplies them through `MiExtension.messageTypes` (messageType -> componentName), `cardTypes` and `chatBuilders`. mEye must never import misrut_commerce.

Extension setting keys read by the chat UI (`MiExtensionRegistry.setting(key)`, null when unset):
- `chat.defaultSenderAvatarUrl` — Message.dart sender avatar
- `chat.imageBaseUrl` — Message.dart S3 base URL (no trailing slash); the code builds `<base>/<s3Path>`
- `chat.brandSenderName` — ChatHeader.dart brand name that gets the branded title style

## Sync-set — when you add a new chat message type, update ALL of these

**MANDATORY** — keep in lockstep (verify by tracing real files):

- [ ] Generic types only: create **lib/src/features/chat/ui/messages/[Type]/[Type].dart** widget (domain types go in misrut_commerce, see above)
- [ ] Create **lib/src/features/chat/ui/messages/[Type]/[Type]Builder.dart** with:
  - `static const componentName = 'xyz'` (lowercase factory key — e.g., 'productMessage')
  - `static const componentTypeName = 'abc'` (dispatch key — e.g., 'product') if the type needs to be routed by MessageBuilder or ChatMessageCardBuilder
- [ ] Create **[Type]Card.dart** and **[Type]CardBuilder.dart** (optional) if this type needs a card-specific variant (check ImageUploadMessage, LargeCardChat for examples of when cards ARE used)
- [ ] Register **[Type]Builder** in ChatCubit.getAdditionalBuilders() map (lib/src/features/chat/cubit/ChatCubit.dart), or via `MiExtension.chatBuilders` for an extension-owned type
- [ ] If the builder has `componentTypeName` and should dispatch from a message component: add case to **MessageBuilder.dart** switch, or add `messageType -> componentName` to `MiExtension.messageTypes` for an extension-owned type
- [ ] If the builder has `componentTypeName` and should dispatch from a card container: add case to **ChatMessageCardBuilder.dart** switch, or add `cardType -> componentName` to `MiExtension.cardTypes` for an extension-owned type
- [ ] Add documentation row to **documentation/features/chat/message-types/index.md** with Message Type, Purpose columns (generic types only; domain types go in misrut-commerce/docs/chat_messages/)
- [ ] Create **documentation/features/chat/message-types/[Type].md** — reference doc with config fields, props, usage examples (copy structure from existing files like ActionMessage.md)
- [ ] (Chat never adds actions or state keys) — message types are fully data-driven; no ChatCubit method or ChatState field needed per-type
